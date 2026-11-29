package com.codepath.api.controller;

import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.community.application.CommunityPostService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/community")
@RequiredArgsConstructor
public class CommunityController {

    private final CommunityPostService communityPostService;

    @GetMapping("/posts")
    public ApiResponse<?> list(@RequestParam(required = false) String category,
                               @RequestParam(defaultValue = "20") int limit) {
        return ApiResponse.ok(communityPostService.list(category, limit));
    }

    @GetMapping("/posts/{id}")
    public ApiResponse<?> detail(@PathVariable Long id) {
        return ApiResponse.ok(communityPostService.get(id));
    }

    @PostMapping("/posts")
    public ApiResponse<?> create(@RequestBody Map<String, String> body) {
        return ApiResponse.ok(communityPostService.create(
                WebConfig.currentUserId(),
                body.getOrDefault("title", ""),
                body.getOrDefault("body", body.getOrDefault("bodyMd", "")),
                body.get("categoryCode")));
    }

    @PostMapping("/posts/{id}/comments")
    public ApiResponse<?> comment(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return ApiResponse.ok(communityPostService.comment(
                WebConfig.currentUserId(), id, body.getOrDefault("body", "")));
    }

    @DeleteMapping("/posts/{id}")
    public ApiResponse<Void> delete(@PathVariable Long id) {
        communityPostService.deleteOwn(WebConfig.currentUserId(), id);
        return ApiResponse.ok(null);
    }
}
