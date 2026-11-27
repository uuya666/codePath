package com.codepath.api.controller;

import com.codepath.ai.application.InterviewEventHub;
import com.codepath.ai.application.InterviewService;
import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/interviews")
@RequiredArgsConstructor
public class InterviewController {

    private final InterviewService interviewService;
    private final InterviewEventHub eventHub;

    @PostMapping
    public ApiResponse<InterviewService.SessionView> start(@RequestBody InterviewService.StartRequest req) {
        return ApiResponse.ok(interviewService.start(WebConfig.currentUserId(), req));
    }

    @PostMapping("/{id}/answer")
    public ApiResponse<InterviewService.SessionView> answer(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return ApiResponse.ok(interviewService.answer(
                WebConfig.currentUserId(),
                id,
                body.getOrDefault("answer", ""),
                body.get("audioUri")));
    }

    @PostMapping(path = "/{id}/voice", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<InterviewService.VoiceUploadResult> voice(
            @PathVariable Long id,
            @RequestPart("file") MultipartFile file) throws Exception {
        return ApiResponse.ok(interviewService.uploadVoice(
                WebConfig.currentUserId(),
                id,
                file.getBytes(),
                file.getContentType(),
                file.getOriginalFilename()));
    }

    @PostMapping("/{id}/finish")
    public ApiResponse<InterviewService.SessionView> finish(@PathVariable Long id) {
        return ApiResponse.ok(interviewService.finish(WebConfig.currentUserId(), id));
    }

    @GetMapping("/{id}/report")
    public ApiResponse<InterviewService.ReportView> report(@PathVariable Long id) {
        return ApiResponse.ok(interviewService.getReport(WebConfig.currentUserId(), id));
    }

    @PostMapping("/{id}/export")
    public ApiResponse<InterviewService.ExportResult> export(@PathVariable Long id) {
        return ApiResponse.ok(interviewService.exportReport(WebConfig.currentUserId(), id));
    }

    /** README：AI 以流式方式返回；前端优先 SSE，失败时仍可用同步接口 */
    @GetMapping(path = "/{id}/events", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter events(@PathVariable Long id) {
        interviewService.assertOwned(WebConfig.currentUserId(), id);
        return eventHub.subscribe(id);
    }
}
