package com.codepath.api.controller;

import com.codepath.common.api.ApiResponse;
import com.codepath.content.application.SearchService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/search")
@RequiredArgsConstructor
public class SearchController {

    private final SearchService searchService;

    @GetMapping
    public ApiResponse<?> search(@RequestParam(required = false) String q,
                                 @RequestParam(defaultValue = "10") int limit) {
        return ApiResponse.ok(searchService.search(q, limit));
    }
}
