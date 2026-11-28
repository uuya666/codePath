package com.codepath.api.controller;

import com.codepath.ai.application.ResumeJdDeepMatchService;
import com.codepath.ai.application.ResumeParseService;
import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.user.application.ResumeJdService;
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
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class ResumeJdController {

    private final ResumeJdService resumeJdService;
    private final ResumeParseService resumeParseService;
    private final ResumeJdDeepMatchService resumeJdDeepMatchService;

    @GetMapping("/resumes")
    public ApiResponse<?> listResumes() {
        return ApiResponse.ok(resumeJdService.listResumes(WebConfig.currentUserId()));
    }

    @PostMapping("/resumes")
    public ApiResponse<?> createResume(@RequestBody Map<String, String> body) {
        return ApiResponse.ok(resumeJdService.saveResume(
                WebConfig.currentUserId(),
                body.getOrDefault("title", ""),
                body.getOrDefault("content", "")));
    }

    @GetMapping("/resumes/{id}")
    public ApiResponse<?> getResume(@PathVariable Long id) {
        return ApiResponse.ok(resumeJdService.getResume(WebConfig.currentUserId(), id));
    }

    @DeleteMapping("/resumes/{id}")
    public ApiResponse<Void> deleteResume(@PathVariable Long id) {
        resumeJdService.deleteResume(WebConfig.currentUserId(), id);
        return ApiResponse.ok(null);
    }

    @PostMapping("/resumes/{id}/parse")
    public ApiResponse<?> parseResume(@PathVariable Long id) {
        return ApiResponse.ok(resumeParseService.parse(WebConfig.currentUserId(), id));
    }

    @GetMapping("/jds")
    public ApiResponse<?> listJds() {
        return ApiResponse.ok(resumeJdService.listJds(WebConfig.currentUserId()));
    }

    @PostMapping("/jds")
    public ApiResponse<?> createJd(@RequestBody Map<String, String> body) {
        return ApiResponse.ok(resumeJdService.saveJd(
                WebConfig.currentUserId(),
                body.getOrDefault("title", ""),
                body.getOrDefault("content", "")));
    }

    @DeleteMapping("/jds/{id}")
    public ApiResponse<Void> deleteJd(@PathVariable Long id) {
        resumeJdService.deleteJd(WebConfig.currentUserId(), id);
        return ApiResponse.ok(null);
    }

    @PostMapping("/resume-jd-match")
    public ApiResponse<?> match(
            @RequestBody Map<String, Long> body,
            @RequestParam(defaultValue = "false") boolean deep) {
        Long userId = WebConfig.currentUserId();
        Long resumeId = body.get("resumeId");
        Long jdId = body.get("jdId");
        if (deep) {
            return ApiResponse.ok(resumeJdDeepMatchService.match(userId, resumeId, jdId));
        }
        return ApiResponse.ok(resumeJdService.match(userId, resumeId, jdId));
    }
}
