package com.codepath.api.controller;

import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.community.application.TrainingFeedbackService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/training")
@RequiredArgsConstructor
public class TrainingController {

    private final TrainingFeedbackService trainingFeedbackService;

    @GetMapping("/dashboard")
    public ApiResponse<TrainingFeedbackService.Dashboard> dashboard() {
        return ApiResponse.ok(trainingFeedbackService.dashboard(WebConfig.currentUserId()));
    }

    @GetMapping("/weaknesses")
    public ApiResponse<?> weaknesses() {
        return ApiResponse.ok(trainingFeedbackService.listWeaknesses(WebConfig.currentUserId()));
    }
}
