package com.codepath.api.controller;

import com.codepath.ai.application.ResumeCraftService;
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
import org.springframework.web.bind.annotation.PutMapping;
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
    private final ResumeCraftService resumeCraftService;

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

    @PutMapping("/resumes/{id}")
    public ApiResponse<?> updateResume(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return ApiResponse.ok(resumeJdService.updateResume(
                WebConfig.currentUserId(),
                id,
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

    @PostMapping("/resumes/generate")
    public ApiResponse<?> generateResume(@RequestBody ResumeCraftService.GenerateRequest body) {
        return ApiResponse.ok(resumeCraftService.generate(WebConfig.currentUserId(), body));
    }

    @PostMapping("/resumes/optimize")
    public ApiResponse<?> optimizeResume(@RequestBody ResumeCraftService.OptimizeRequest body) {
        return ApiResponse.ok(resumeCraftService.optimize(WebConfig.currentUserId(), body));
    }

    @PostMapping("/resumes/{id}/optimize")
    public ApiResponse<?> optimizeResumeById(
            @PathVariable Long id,
            @RequestBody(required = false) ResumeCraftService.OptimizeRequest body) {
        ResumeCraftService.OptimizeRequest req = body != null ? body : new ResumeCraftService.OptimizeRequest();
        req.setResumeId(id);
        return ApiResponse.ok(resumeCraftService.optimize(WebConfig.currentUserId(), req));
    }

    @PostMapping("/resumes/polish")
    public ApiResponse<?> polishResume(@RequestBody ResumeCraftService.PolishRequest body) {
        return ApiResponse.ok(resumeCraftService.polish(WebConfig.currentUserId(), body));
    }

    @PostMapping("/resumes/{id}/polish")
    public ApiResponse<?> polishResumeById(
            @PathVariable Long id,
            @RequestBody(required = false) ResumeCraftService.PolishRequest body) {
        ResumeCraftService.PolishRequest req = body != null ? body : new ResumeCraftService.PolishRequest();
        req.setResumeId(id);
        return ApiResponse.ok(resumeCraftService.polish(WebConfig.currentUserId(), req));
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

    @GetMapping("/jds/{id}")
    public ApiResponse<?> getJd(@PathVariable Long id) {
        return ApiResponse.ok(resumeJdService.getJd(WebConfig.currentUserId(), id));
    }

    @PutMapping("/jds/{id}")
    public ApiResponse<?> updateJd(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return ApiResponse.ok(resumeJdService.updateJd(
                WebConfig.currentUserId(),
                id,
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
