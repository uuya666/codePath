package com.codepath.api.controller;

import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.content.application.CourseFavoriteService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/favorites")
@RequiredArgsConstructor
public class FavoriteController {

    private final CourseFavoriteService courseFavoriteService;

    @GetMapping("/courses")
    public ApiResponse<List<String>> listCourses() {
        return ApiResponse.ok(courseFavoriteService.list(WebConfig.currentUserId()));
    }

    @PostMapping("/courses/{slug}")
    public ApiResponse<Void> addCourse(@PathVariable String slug) {
        courseFavoriteService.add(WebConfig.currentUserId(), slug);
        return ApiResponse.ok(null);
    }

    @DeleteMapping("/courses/{slug}")
    public ApiResponse<Void> removeCourse(@PathVariable String slug) {
        courseFavoriteService.remove(WebConfig.currentUserId(), slug);
        return ApiResponse.ok(null);
    }

    @PutMapping("/courses")
    public ApiResponse<List<String>> replaceCourses(@RequestBody Map<String, List<String>> body) {
        List<String> slugs = body == null ? List.of() : body.getOrDefault("slugs", List.of());
        return ApiResponse.ok(courseFavoriteService.replaceAll(WebConfig.currentUserId(), slugs));
    }
}
