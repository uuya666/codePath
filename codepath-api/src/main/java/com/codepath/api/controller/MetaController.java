package com.codepath.api.controller;

import com.codepath.common.api.ApiResponse;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

/** 对齐 docs/mvp-defaults.yaml 的只读元数据，供前端展示 */
@RestController
@RequestMapping("/api/v1/meta")
public class MetaController {

    @GetMapping("/languages")
    public ApiResponse<?> languages() {
        return ApiResponse.ok(List.of(
                Map.of("id", "java", "runtime", "OpenJDK 17", "label", "Java 17"),
                Map.of("id", "cpp", "runtime", "g++ C++17", "label", "C++17"),
                Map.of("id", "python", "runtime", "CPython 3.11", "label", "Python 3.11")
        ));
    }
}
