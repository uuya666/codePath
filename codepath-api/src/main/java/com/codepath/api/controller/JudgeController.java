package com.codepath.api.controller;

import com.codepath.ai.application.PracticeAssistService;
import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.community.application.MistakeService;
import com.codepath.judge.api.JudgeDtos;
import com.codepath.judge.application.JudgeService;
import com.codepath.judge.application.JudgeTaskDispatcher;
import com.codepath.judge.application.SubmissionEventHub;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class JudgeController {

    private final JudgeService judgeService;
    private final JudgeTaskDispatcher judgeTaskDispatcher;
    private final MistakeService mistakeService;
    private final SubmissionEventHub eventHub;
    private final PracticeAssistService practiceAssistService;

    @GetMapping("/problems")
    public ApiResponse<List<JudgeDtos.ProblemSummary>> problems(
            @RequestParam(required = false) String difficulty) {
        return ApiResponse.ok(judgeService.listPublished(difficulty));
    }

    @GetMapping("/problems/daily")
    public ApiResponse<JudgeDtos.DailyProblem> dailyProblem() {
        return ApiResponse.ok(judgeService.dailyProblem());
    }

    @GetMapping("/problems/progress")
    public ApiResponse<List<JudgeDtos.ProblemAttempt>> problemProgress() {
        return ApiResponse.ok(judgeService.listAttempts(WebConfig.currentUserId()));
    }

    @GetMapping("/problems/{slug}")
    public ApiResponse<JudgeDtos.ProblemView> problem(@PathVariable String slug) {
        return ApiResponse.ok(judgeService.getProblem(slug));
    }

    @GetMapping("/submissions")
    public ApiResponse<List<JudgeDtos.SubmissionSummary>> mySubmissions(
            @RequestParam(required = false) Long problemId,
            @RequestParam(defaultValue = "20") int limit) {
        return ApiResponse.ok(judgeService.listMine(WebConfig.currentUserId(), problemId, limit));
    }

    /** 练习沙箱：同步运行代码（不落库、不比对题库答案） */
    @PostMapping("/practice/run")
    public ApiResponse<JudgeDtos.PracticeRunResponse> practiceRun(
            @Valid @RequestBody JudgeDtos.PracticeRunRequest req) {
        return ApiResponse.ok(judgeService.practiceRun(req));
    }

    /** 练习沙箱 AI 对话：结合当前代码与运行输出答疑 */
    @PostMapping("/practice/assist")
    public ApiResponse<PracticeAssistService.AssistResult> practiceAssist(
            @RequestBody PracticeAssistService.AssistRequest req) {
        return ApiResponse.ok(practiceAssistService.ask(WebConfig.currentUserId(), req));
    }

    @PostMapping("/submissions")
    public ApiResponse<JudgeDtos.SubmitResponse> submit(@Valid @RequestBody JudgeDtos.SubmitRequest req) {
        Long userId = WebConfig.currentUserId();
        JudgeDtos.SubmitResponse resp = judgeService.submit(userId, req);
        try {
            judgeTaskDispatcher.dispatch(resp.getSubmissionId());
        } catch (IllegalStateException ex) {
            throw new BizException(ErrorCode.BAD_REQUEST, ex.getMessage());
        }
        return ApiResponse.ok(resp);
    }

    @GetMapping("/submissions/{id}")
    public ApiResponse<JudgeDtos.SubmissionStatus> status(@PathVariable("id") Long id) {
        return ApiResponse.ok(judgeService.status(WebConfig.currentUserId(), id));
    }

    /** 删除本人一条提交记录（判题中不允许删） */
    @DeleteMapping("/submissions/{id}")
    public ApiResponse<Void> deleteSubmission(@PathVariable("id") Long id) {
        judgeService.deleteSubmission(WebConfig.currentUserId(), id);
        return ApiResponse.ok(null);
    }

    /**
     * 批量删除本人提交记录。
     * <p>用 POST 而不是 DELETE：DELETE 带 body 在部分代理/网关上会被丢掉。
     * <p>判题中的记录跳过不删，结果里回传 skipped，前端据此提示。
     */
    @PostMapping("/submissions/batch-delete")
    public ApiResponse<JudgeDtos.BatchDeleteResult> deleteSubmissions(
            @RequestBody JudgeDtos.BatchDeleteRequest req) {
        return ApiResponse.ok(judgeService.deleteSubmissions(WebConfig.currentUserId(), req.getIds()));
    }

    /** 优先 SSE 推送判题状态；断线后前端用 GET /submissions/{id} 轮询补查 */
    @GetMapping(path = "/submissions/{id}/events", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter events(@PathVariable("id") Long id) throws IOException {
        JudgeDtos.SubmissionStatus current = judgeService.status(WebConfig.currentUserId(), id);
        SseEmitter emitter = eventHub.subscribe(id);
        emitter.send(SseEmitter.event().name("status").data(current));
        if ("COMPLETED".equals(current.getStatus()) || "SYSTEM_ERROR".equals(current.getStatus())) {
            emitter.complete();
        }
        return emitter;
    }

    @PostMapping("/mistakes")
    public ApiResponse<Void> addMistake(@RequestBody AddMistakeRequest req) {
        mistakeService.addOrUpdate(WebConfig.currentUserId(), req.problemId(), req.submissionId(), req.codeHash());
        return ApiResponse.ok(null);
    }

    @GetMapping("/mistakes")
    public ApiResponse<?> listMistakes() {
        return ApiResponse.ok(mistakeService.list(WebConfig.currentUserId()));
    }

    @DeleteMapping("/mistakes/{id}")
    public ApiResponse<Void> removeMistake(@PathVariable("id") Long id) {
        mistakeService.remove(WebConfig.currentUserId(), id);
        return ApiResponse.ok(null);
    }

    public record AddMistakeRequest(Long problemId, Long submissionId, String codeHash) {}
}
