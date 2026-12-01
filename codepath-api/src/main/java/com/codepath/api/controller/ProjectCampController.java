package com.codepath.api.controller;

import com.codepath.ai.application.ProjectCampCraftService;
import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.content.application.ProjectCampService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/camps")
@RequiredArgsConstructor
public class ProjectCampController {

    private final ProjectCampService projectCampService;
    private final ProjectCampCraftService projectCampCraftService;

    @GetMapping
    public ApiResponse<?> list() {
        return ApiResponse.ok(projectCampService.list(WebConfig.currentUserId()));
    }

    @PostMapping("/generate")
    public ApiResponse<?> generate(@RequestBody ProjectCampCraftService.GenerateRequest body) {
        return ApiResponse.ok(projectCampCraftService.generate(WebConfig.currentUserId(), body));
    }

    @GetMapping("/{slug}")
    public ApiResponse<?> detail(@PathVariable String slug) {
        return ApiResponse.ok(projectCampService.getBySlug(slug, WebConfig.currentUserId()));
    }

    @PostMapping("/{slug}/start")
    public ApiResponse<Void> start(@PathVariable String slug) {
        projectCampService.start(WebConfig.currentUserId(), slug);
        return ApiResponse.ok(null);
    }

    @PutMapping("/{slug}")
    public ApiResponse<?> update(@PathVariable String slug, @RequestBody Map<String, String> body) {
        return ApiResponse.ok(projectCampService.updateOwnedCamp(
                WebConfig.currentUserId(),
                slug,
                body == null ? null : body.get("title"),
                body == null ? null : body.get("summary")));
    }

    @DeleteMapping("/{slug}")
    public ApiResponse<Void> delete(@PathVariable String slug) {
        projectCampService.deleteOwnedCamp(WebConfig.currentUserId(), slug);
        return ApiResponse.ok(null);
    }

    @PostMapping("/{slug}/tasks/{taskId}/complete")
    public ApiResponse<?> completeTask(@PathVariable String slug, @PathVariable Long taskId) {
        projectCampService.completeTask(WebConfig.currentUserId(), slug, taskId);
        return ApiResponse.ok(projectCampService.getBySlug(slug, WebConfig.currentUserId()));
    }

    @PostMapping("/{slug}/tasks/{taskId}/uncomplete")
    public ApiResponse<?> uncompleteTask(@PathVariable String slug, @PathVariable Long taskId) {
        projectCampService.uncompleteTask(WebConfig.currentUserId(), slug, taskId);
        return ApiResponse.ok(projectCampService.getBySlug(slug, WebConfig.currentUserId()));
    }

    @PostMapping("/{slug}/tasks/complete")
    public ApiResponse<?> completeTaskBody(@PathVariable String slug, @RequestBody Map<String, Long> body) {
        Long taskId = body == null ? null : body.get("taskId");
        projectCampService.completeTask(WebConfig.currentUserId(), slug, taskId);
        return ApiResponse.ok(projectCampService.getBySlug(slug, WebConfig.currentUserId()));
    }
}
