package com.codepath.api.controller;

import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.judge.application.ContestService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

@RestController
@RequestMapping("/api/v1/contests")
@RequiredArgsConstructor
public class ContestController {

    private final ContestService contestService;

    @GetMapping
    public ApiResponse<?> list() {
        return ApiResponse.ok(contestService.listVisible());
    }

    @GetMapping("/{slug}")
    public ApiResponse<?> detail(@PathVariable String slug) {
        return ApiResponse.ok(contestService.getBySlug(slug, WebConfig.currentUserId()));
    }

    @PostMapping("/{slug}/register")
    public ApiResponse<?> register(@PathVariable String slug) {
        contestService.register(WebConfig.currentUserId(), slug);
        return ApiResponse.ok(contestService.getBySlug(slug, WebConfig.currentUserId()));
    }

    @GetMapping("/{slug}/standings")
    public ApiResponse<ContestService.StandingsBoard> standings(
            @PathVariable String slug,
            @RequestParam(defaultValue = "50") int limit,
            @RequestParam(defaultValue = "false") boolean live) {
        // live=true 仅管理员可见实时榜（封榜窗口）
        boolean wantLive = live && WebConfig.currentUserIsAdmin();
        return ApiResponse.ok(contestService.standings(slug, limit, wantLive));
    }

    /** 气球 / 封榜 / 榜脏；EventSource 用 ?access_token= */
    @GetMapping(path = "/{slug}/events", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter events(@PathVariable String slug) {
        return contestService.subscribeEvents(slug);
    }
}
