package com.codepath.api.controller;

import com.codepath.ai.application.LessonQaService;
import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.content.application.LessonNoteService;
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
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class LessonAssistController {

    private final LessonNoteService lessonNoteService;
    private final LessonQaService lessonQaService;

    @GetMapping("/lessons/{lessonId}/notes")
    public ApiResponse<?> listNotes(@PathVariable Long lessonId) {
        return ApiResponse.ok(lessonNoteService.list(WebConfig.currentUserId(), lessonId));
    }

    @PostMapping("/lessons/{lessonId}/notes")
    public ApiResponse<?> createNote(@PathVariable Long lessonId, @RequestBody Map<String, String> body) {
        return ApiResponse.ok(lessonNoteService.create(
                WebConfig.currentUserId(), lessonId, body.getOrDefault("bodyMd", "")));
    }

    @PutMapping("/notes/{noteId}")
    public ApiResponse<?> updateNote(@PathVariable Long noteId, @RequestBody Map<String, String> body) {
        return ApiResponse.ok(lessonNoteService.update(
                WebConfig.currentUserId(), noteId, body.getOrDefault("bodyMd", "")));
    }

    @DeleteMapping("/notes/{noteId}")
    public ApiResponse<Void> deleteNote(@PathVariable Long noteId) {
        lessonNoteService.delete(WebConfig.currentUserId(), noteId);
        return ApiResponse.ok(null);
    }

    @PostMapping("/lessons/{lessonId}/ask")
    public ApiResponse<?> ask(@PathVariable Long lessonId, @RequestBody Map<String, String> body) {
        return ApiResponse.ok(lessonQaService.ask(
                WebConfig.currentUserId(), lessonId, body.getOrDefault("question", "")));
    }
}
