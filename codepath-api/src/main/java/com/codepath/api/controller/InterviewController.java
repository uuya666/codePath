package com.codepath.api.controller;

import com.codepath.ai.application.InterviewEventHub;
import com.codepath.ai.application.InterviewRtcService;
import com.codepath.ai.application.InterviewService;
import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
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
    private final InterviewRtcService interviewRtcService;

    @GetMapping
    public ApiResponse<?> list(@RequestParam(defaultValue = "20") int limit) {
        return ApiResponse.ok(interviewService.listSessions(WebConfig.currentUserId(), limit));
    }

    @GetMapping("/{id}")
    public ApiResponse<InterviewService.SessionView> open(@PathVariable Long id) {
        return ApiResponse.ok(interviewService.openSession(WebConfig.currentUserId(), id));
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(@PathVariable Long id) {
        interviewService.deleteOwn(WebConfig.currentUserId(), id);
        return ApiResponse.ok(null);
    }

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

    /** 面试官问题 TTS（mp3）；无云端 TTS 时 204，前端回退浏览器朗读 */
    @GetMapping("/{id}/question-audio")
    public ResponseEntity<byte[]> questionAudio(
            @PathVariable Long id,
            @RequestParam(required = false) String text) {
        return interviewService.synthesizeQuestionAudio(WebConfig.currentUserId(), id, text)
                .map(bytes -> ResponseEntity.ok()
                        .header(HttpHeaders.CACHE_CONTROL, "private, max-age=300")
                        .contentType(MediaType.parseMediaType("audio/mpeg"))
                        .body(bytes))
                .orElseGet(() -> ResponseEntity.status(HttpStatus.NO_CONTENT).build());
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

    /** WebRTC / SFU 状态 */
    @GetMapping("/{id}/rtc")
    public ApiResponse<?> rtcStatus(@PathVariable Long id) {
        return ApiResponse.ok(interviewRtcService.status(WebConfig.currentUserId(), id));
    }

    /** LiveKit 入房 Token（未配置 SFU 时 4xx） */
    @PostMapping("/{id}/rtc/sfu-token")
    public ApiResponse<?> rtcSfuToken(@PathVariable Long id) {
        return ApiResponse.ok(interviewRtcService.issueSfuToken(WebConfig.currentUserId(), id));
    }

    /** 上报 offer/answer/ice/join/leave，经 SSE 事件 rtc 广播（无 SFU 时使用） */
    @PostMapping("/{id}/rtc/signal")
    public ApiResponse<?> rtcSignal(@PathVariable Long id, @RequestBody InterviewRtcService.SignalRequest body) {
        return ApiResponse.ok(interviewRtcService.signal(WebConfig.currentUserId(), id, body));
    }
}
