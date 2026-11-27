package com.codepath.api.controller;

import com.codepath.common.api.ApiResponse;
import com.codepath.content.application.LearningPathService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/learning-paths")
@RequiredArgsConstructor
public class LearningPathController {

    private final LearningPathService learningPathService;

    @GetMapping
    public ApiResponse<List<LearningPathService.PathView>> list() {
        return ApiResponse.ok(learningPathService.list());
    }
}
