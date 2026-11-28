package com.codepath.api.controller;

import com.codepath.admin.application.AdminContentService;
import com.codepath.admin.application.AdminDashboardService;
import com.codepath.admin.application.AuditService;
import com.codepath.admin.application.ContentLinkCheckService;
import com.codepath.ai.application.AiCallLogService;
import com.codepath.ai.application.AiProviderStatusService;
import com.codepath.ai.application.ContentEmbeddingService;
import com.codepath.api.application.RetentionCleanupService;
import com.codepath.api.application.SystemStatusService;
import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.community.application.GrowthService;
import com.codepath.content.application.SearchService;
import com.codepath.judge.application.ContestService;
import lombok.RequiredArgsConstructor;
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
@RequestMapping("/api/v1/admin")
@RequiredArgsConstructor
public class AdminController {

    private final AdminContentService adminContentService;
    private final AdminDashboardService adminDashboardService;
    private final AuditService auditService;
    private final AiCallLogService aiCallLogService;
    private final AiProviderStatusService aiProviderStatusService;
    private final RetentionCleanupService retentionCleanupService;
    private final SystemStatusService systemStatusService;
    private final ContentLinkCheckService contentLinkCheckService;
    private final GrowthService growthService;
    private final SearchService searchService;
    private final ContentEmbeddingService contentEmbeddingService;
    private final ContestService contestService;

    @GetMapping("/dashboard")
    public ApiResponse<?> dashboard() {
        return ApiResponse.ok(adminDashboardService.overview());
    }

    @GetMapping("/categories")
    public ApiResponse<?> categories() {
        return ApiResponse.ok(adminContentService.listCategories());
    }

    @PostMapping("/categories/{id}/visibility")
    public ApiResponse<Void> visibility(@PathVariable Long id, @RequestBody Map<String, Boolean> body) {
        adminContentService.setCategoryVisible(WebConfig.currentUserId(), id, Boolean.TRUE.equals(body.get("visible")));
        return ApiResponse.ok(null);
    }

    @PostMapping("/categories")
    public ApiResponse<Map<String, Long>> createCategory(@RequestBody AdminContentService.CategoryUpsertRequest req) {
        long id = adminContentService.createCategory(WebConfig.currentUserId(), req);
        return ApiResponse.ok(Map.of("id", id));
    }

    @PutMapping("/categories/{id}")
    public ApiResponse<Void> updateCategory(
            @PathVariable Long id, @RequestBody AdminContentService.CategoryUpsertRequest req) {
        adminContentService.updateCategory(WebConfig.currentUserId(), id, req);
        return ApiResponse.ok(null);
    }

    @PostMapping("/categories/{id}/move")
    public ApiResponse<Void> moveCategory(@PathVariable Long id, @RequestBody Map<String, String> body) {
        adminContentService.moveCategory(WebConfig.currentUserId(), id, body.getOrDefault("direction", "down"));
        return ApiResponse.ok(null);
    }

    @GetMapping("/lessons")
    public ApiResponse<?> lessons(@RequestParam(required = false) String status) {
        return ApiResponse.ok(adminContentService.listLessons(status));
    }

    @PostMapping("/lessons")
    public ApiResponse<Map<String, Long>> createDraft(@RequestBody AdminContentService.CreateDraftRequest req) {
        Long id = adminContentService.createDraftLesson(WebConfig.currentUserId(), req);
        return ApiResponse.ok(Map.of("lessonId", id));
    }

    @PostMapping("/lessons/{id}/submit-review")
    public ApiResponse<Void> submitLessonReview(@PathVariable Long id) {
        adminContentService.submitLessonForReview(WebConfig.currentUserId(), id);
        return ApiResponse.ok(null);
    }

    @PostMapping("/lessons/{id}/publish")
    public ApiResponse<Void> publishLesson(@PathVariable Long id, @RequestBody Map<String, String> body) {
        String reviewer = body.getOrDefault("reviewer", "admin");
        adminContentService.publishLesson(WebConfig.currentUserId(), id, reviewer);
        return ApiResponse.ok(null);
    }

    @PostMapping("/lessons/{id}/reject")
    public ApiResponse<Void> rejectLesson(@PathVariable Long id, @RequestBody(required = false) Map<String, String> body) {
        String reason = body == null ? null : body.get("reason");
        adminContentService.rejectLesson(WebConfig.currentUserId(), id, reason);
        return ApiResponse.ok(null);
    }

    @PostMapping("/lessons/{id}/unpublish")
    public ApiResponse<Void> unpublishLesson(@PathVariable Long id) {
        adminContentService.unpublishLesson(WebConfig.currentUserId(), id);
        return ApiResponse.ok(null);
    }

    @GetMapping("/lessons/{id}")
    public ApiResponse<?> lessonDetail(@PathVariable Long id) {
        return ApiResponse.ok(adminContentService.getLessonDetail(id));
    }

    @PutMapping("/lessons/{id}")
    public ApiResponse<Void> updateLesson(@PathVariable Long id, @RequestBody AdminContentService.UpdateLessonRequest req) {
        adminContentService.updateLessonBody(WebConfig.currentUserId(), id, req);
        return ApiResponse.ok(null);
    }

    @GetMapping("/problems")
    public ApiResponse<?> problems(@RequestParam(required = false) String status) {
        return ApiResponse.ok(adminContentService.listProblems(status));
    }

    @PostMapping("/problems")
    public ApiResponse<Map<String, Long>> createProblem(@RequestBody AdminContentService.UpsertProblemRequest req) {
        Long id = adminContentService.createProblem(WebConfig.currentUserId(), req);
        return ApiResponse.ok(Map.of("problemId", id));
    }

    /** 题库 JSON 批量导入（草稿）；body: { mode, problems: [...] } */
    @PostMapping("/problems/import")
    public ApiResponse<?> importProblems(@RequestBody AdminContentService.ImportProblemsRequest req) {
        return ApiResponse.ok(adminContentService.importProblems(WebConfig.currentUserId(), req));
    }

    @PutMapping("/problems/{id}")
    public ApiResponse<Void> updateProblem(@PathVariable Long id, @RequestBody AdminContentService.UpsertProblemRequest req) {
        adminContentService.updateProblem(WebConfig.currentUserId(), id, req);
        return ApiResponse.ok(null);
    }

    @GetMapping("/problems/{id}/test-cases")
    public ApiResponse<?> testCases(@PathVariable Long id) {
        return ApiResponse.ok(adminContentService.listTestCases(id));
    }

    @PostMapping("/problems/{id}/submit-review")
    public ApiResponse<Void> submitProblemReview(@PathVariable Long id) {
        adminContentService.submitProblemForReview(WebConfig.currentUserId(), id);
        return ApiResponse.ok(null);
    }

    @PostMapping("/problems/{id}/publish")
    public ApiResponse<Void> publishProblem(@PathVariable Long id, @RequestBody Map<String, String> body) {
        adminContentService.publishProblem(WebConfig.currentUserId(), id, body.getOrDefault("reviewer", "admin"));
        return ApiResponse.ok(null);
    }

    @PostMapping("/problems/{id}/reject")
    public ApiResponse<Void> rejectProblem(@PathVariable Long id, @RequestBody(required = false) Map<String, String> body) {
        String reason = body == null ? null : body.get("reason");
        adminContentService.rejectProblem(WebConfig.currentUserId(), id, reason);
        return ApiResponse.ok(null);
    }

    @GetMapping("/users")
    public ApiResponse<?> users() {
        return ApiResponse.ok(adminContentService.listUsers());
    }

    @GetMapping("/audit-logs")
    public ApiResponse<?> auditLogs(@RequestParam(defaultValue = "50") int limit) {
        return ApiResponse.ok(auditService.recent(limit));
    }

    @GetMapping("/ai-call-logs")
    public ApiResponse<?> aiCallLogs(@RequestParam(defaultValue = "50") int limit) {
        return ApiResponse.ok(aiCallLogService.recent(limit));
    }

    @GetMapping("/ai-status")
    public ApiResponse<?> aiStatus() {
        return ApiResponse.ok(aiProviderStatusService.status());
    }

    @GetMapping("/retention/status")
    public ApiResponse<?> retentionStatus() {
        return ApiResponse.ok(retentionCleanupService.status());
    }

    @PostMapping("/retention/cleanup")
    public ApiResponse<?> retentionCleanup() {
        return ApiResponse.ok(retentionCleanupService.runCleanup());
    }

    @GetMapping("/system-status")
    public ApiResponse<?> systemStatus() {
        return ApiResponse.ok(systemStatusService.status());
    }

    @PostMapping("/content/link-check")
    public ApiResponse<?> linkCheck(@RequestParam(defaultValue = "80") int limit) {
        return ApiResponse.ok(contentLinkCheckService.runCheck(limit));
    }

    @GetMapping("/content/link-check")
    public ApiResponse<?> linkCheckRecent(@RequestParam(defaultValue = "50") int limit) {
        return ApiResponse.ok(contentLinkCheckService.recent(limit));
    }

    @GetMapping("/growth/actions")
    public ApiResponse<?> growthActions() {
        return ApiResponse.ok(growthService.listActionConfigs());
    }

    @PutMapping("/growth/actions/{actionCode}")
    public ApiResponse<?> updateGrowthAction(@PathVariable String actionCode, @RequestBody Map<String, Object> body) {
        Integer points = body.get("points") == null ? null : ((Number) body.get("points")).intValue();
        Boolean enabled = body.get("enabled") == null ? null : Boolean.valueOf(String.valueOf(body.get("enabled")));
        String label = body.get("label") == null ? null : String.valueOf(body.get("label"));
        String ability = body.get("abilityDimension") == null ? null : String.valueOf(body.get("abilityDimension"));
        GrowthService.ActionConfigView updated = growthService.updateActionConfig(actionCode, points, enabled, label, ability);
        auditService.record(WebConfig.currentUserId(), "GROWTH_CONFIG_UPDATE", "growth_action", null,
                actionCode + " points=" + updated.getPoints() + " enabled=" + updated.isEnabled());
        return ApiResponse.ok(updated);
    }

    @GetMapping("/search/status")
    public ApiResponse<?> searchStatus() {
        return ApiResponse.ok(searchService.searchBackendStatus());
    }

    @PostMapping("/search/reindex")
    public ApiResponse<?> searchReindex() {
        Map<String, Object> result = searchService.reindex();
        auditService.record(WebConfig.currentUserId(), "SEARCH_REINDEX", "elasticsearch", null,
                String.valueOf(result));
        return ApiResponse.ok(result);
    }

    @GetMapping("/search/embeddings/status")
    public ApiResponse<?> embeddingStatus() {
        return ApiResponse.ok(contentEmbeddingService.status());
    }

    @PostMapping("/search/embeddings/reindex")
    public ApiResponse<?> embeddingReindex() {
        Map<String, Object> result = contentEmbeddingService.reindexAll();
        auditService.record(WebConfig.currentUserId(), "EMBEDDING_REINDEX", "content_block_embedding", null,
                String.valueOf(result));
        return ApiResponse.ok(result);
    }

    @GetMapping("/contests")
    public ApiResponse<?> contests() {
        return ApiResponse.ok(contestService.adminList());
    }

    @PostMapping("/contests")
    public ApiResponse<?> createContest(@RequestBody ContestService.CreateContestRequest req) {
        Long id = contestService.adminCreate(req);
        auditService.record(WebConfig.currentUserId(), "CREATE_CONTEST", "Contest", id, req.getSlug());
        return ApiResponse.ok(Map.of("contestId", id));
    }

    @PostMapping("/contests/{id}/publish")
    public ApiResponse<?> publishContest(@PathVariable Long id) {
        contestService.adminPublish(id);
        auditService.record(WebConfig.currentUserId(), "PUBLISH_CONTEST", "Contest", id, null);
        return ApiResponse.ok(null);
    }

    @PutMapping("/contests/{id}/freeze")
    public ApiResponse<?> updateContestFreeze(@PathVariable Long id, @RequestBody Map<String, Integer> body) {
        int minutes = body == null || body.get("freezeMinutesBeforeEnd") == null
                ? 0 : body.get("freezeMinutesBeforeEnd");
        contestService.adminUpdateFreeze(id, minutes);
        auditService.record(WebConfig.currentUserId(), "CONTEST_FREEZE", "Contest", id, String.valueOf(minutes));
        return ApiResponse.ok(null);
    }
}
