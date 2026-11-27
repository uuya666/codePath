package com.codepath.api.controller;

import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.community.application.GrowthService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/growth")
@RequiredArgsConstructor
public class GrowthController {

    private final GrowthService growthService;

    @GetMapping("/me")
    public ApiResponse<?> me() {
        return ApiResponse.ok(growthService.profile(WebConfig.currentUserId()));
    }

    @PostMapping("/checkin")
    public ApiResponse<?> checkin() {
        return ApiResponse.ok(growthService.checkin(WebConfig.currentUserId()));
    }

    @GetMapping("/leaderboard")
    public ApiResponse<?> leaderboard(@RequestParam(defaultValue = "points") String type,
                                      @RequestParam(defaultValue = "20") int limit) {
        return ApiResponse.ok(growthService.leaderboard(type, limit));
    }
}
