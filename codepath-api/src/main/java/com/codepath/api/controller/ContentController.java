package com.codepath.api.controller;

import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.common.api.PageResult;
import com.codepath.content.api.ContentDtos;
import com.codepath.content.application.ContentService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class ContentController {

    private final ContentService contentService;

    @GetMapping("/categories")
    public ApiResponse<List<ContentDtos.CategoryView>> categories() {
        return ApiResponse.ok(contentService.listCategories());
    }

    @GetMapping("/courses")
    public ApiResponse<PageResult<ContentDtos.CourseCard>> courses(
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String q,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "12") int size) {
        return ApiResponse.ok(contentService.searchCourses(category, q, page, size, WebConfig.currentUserId()));
    }

    @GetMapping("/courses/{courseSlug}/lessons/{lessonSlug}")
    public ApiResponse<ContentDtos.LessonDetail> lesson(
            @PathVariable String courseSlug,
            @PathVariable String lessonSlug) {
        return ApiResponse.ok(contentService.getLesson(courseSlug, lessonSlug, WebConfig.currentUserId()));
    }

    @PostMapping("/progress/complete")
    public ApiResponse<Void> complete(@RequestBody ContentDtos.CompleteLessonRequest req) {
        contentService.completeLesson(WebConfig.currentUserId(), req.getLessonId());
        return ApiResponse.ok(null);
    }
}
