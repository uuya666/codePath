package com.codepath.api.controller;

import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.content.application.PersonalizedLearningPlanService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/learning-plan")
@RequiredArgsConstructor
public class LearningPlanController {

    private final PersonalizedLearningPlanService personalizedLearningPlanService;

    @GetMapping("/me")
    public ApiResponse<?> me() {
        return ApiResponse.ok(personalizedLearningPlanService.getOrCreate(WebConfig.currentUserId()));
    }

    @PostMapping("/refresh")
    public ApiResponse<?> refresh() {
        return ApiResponse.ok(personalizedLearningPlanService.refresh(WebConfig.currentUserId()));
    }
}
