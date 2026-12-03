package com.codepath.api.controller;

import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.community.application.FeedbackService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/feedback")
@RequiredArgsConstructor
public class FeedbackController {

    private final FeedbackService feedbackService;

    @PostMapping
    public ApiResponse<?> create(@RequestBody Map<String, String> body) {
        return ApiResponse.ok(feedbackService.create(
                WebConfig.currentUserId(),
                body.getOrDefault("category", "OTHER"),
                body.getOrDefault("title", ""),
                body.getOrDefault("body", body.getOrDefault("bodyMd", "")),
                body.get("contact")));
    }

    @GetMapping("/mine")
    public ApiResponse<?> mine() {
        return ApiResponse.ok(feedbackService.listMine(WebConfig.currentUserId()));
    }
}
