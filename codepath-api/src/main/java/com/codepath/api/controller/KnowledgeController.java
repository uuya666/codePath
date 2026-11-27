package com.codepath.api.controller;

import com.codepath.common.api.ApiResponse;
import com.codepath.content.application.KnowledgeService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/knowledge-points")
@RequiredArgsConstructor
public class KnowledgeController {

    private final KnowledgeService knowledgeService;

    @GetMapping("/{code}/related")
    public ApiResponse<?> related(@PathVariable String code) {
        return ApiResponse.ok(knowledgeService.relatedByCode(code));
    }
}
