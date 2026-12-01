package com.codepath.api.controller;

import com.codepath.common.api.ApiResponse;
import com.codepath.judge.sandbox.JudgeLanguages;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** 对齐 docs/mvp-defaults.yaml 的只读元数据，供前端展示 */
@RestController
@RequestMapping("/api/v1/meta")
public class MetaController {

    @GetMapping("/languages")
    public ApiResponse<?> languages() {
        return ApiResponse.ok(JudgeLanguages.META);
    }
}
