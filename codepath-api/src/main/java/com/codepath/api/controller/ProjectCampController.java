package com.codepath.api.controller;

import com.codepath.ai.application.ProjectCampCraftService;
import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.content.api.CampDtos;
import com.codepath.content.application.ProjectCampAssetService;
import com.codepath.content.application.ProjectCampService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.nio.charset.StandardCharsets;
import java.util.List;

/**
 * 项目集训营接口。
 *
 * <p>鉴权约定（见 SecurityConfig）：营列表 / 详情 / 物料列表 / 物料正文预览对匿名开放，
 * 其余写操作均需登录；服务层另有归属校验（他人私有营一律按「不存在」处理）。
 */
@RestController
@RequestMapping("/api/v1/camps")
@RequiredArgsConstructor
public class ProjectCampController {

    private final ProjectCampService projectCampService;
    private final ProjectCampCraftService projectCampCraftService;
    private final ProjectCampAssetService projectCampAssetService;

    /**
     * 营列表。
     *
     * <p>不传分页参数时返回全量数组（兼容旧客户端）；传入 page/size 时返回分页对象。
     *
     * @param category 分类过滤（erp / wms / ai-service / o2o / crm 等）
     * @param source   来源过滤：AI（仅自己的营）/ SEED（官方营）
     */
    @GetMapping
    public ApiResponse<?> list(@RequestParam(required = false) String category,
                               @RequestParam(required = false) String source,
                               @RequestParam(required = false) Integer page,
                               @RequestParam(required = false) Integer size) {
        Long userId = WebConfig.currentUserId();
        ProjectCampService.CampQuery query = ProjectCampService.CampQuery.builder()
                .category(category)
                .source(source)
                .page(page)
                .size(size)
                .build();
        ProjectCampService.CampPage result = projectCampService.list(userId, query);
        // 未请求分页时保持原有数组响应，避免破坏旧客户端
        return ApiResponse.ok(page == null && size == null ? result.getItems() : result);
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
    public ApiResponse<?> update(@PathVariable String slug,
                                 @Valid @RequestBody CampDtos.UpdateCampRequest body) {
        return ApiResponse.ok(projectCampService.updateOwnedCamp(
                WebConfig.currentUserId(),
                slug,
                body == null ? null : body.getTitle(),
                body == null ? null : body.getSummary()));
    }

    @DeleteMapping("/{slug}")
    public ApiResponse<Void> delete(@PathVariable String slug) {
        projectCampService.deleteOwnedCamp(WebConfig.currentUserId(), slug);
        return ApiResponse.ok(null);
    }

    @PostMapping("/{slug}/tasks/{taskId}/complete")
    public ApiResponse<?> completeTask(@PathVariable String slug, @PathVariable Long taskId) {
        Long userId = WebConfig.currentUserId();
        projectCampService.completeTask(userId, slug, taskId);
        return ApiResponse.ok(projectCampService.getBySlug(slug, userId));
    }

    @PostMapping("/{slug}/tasks/{taskId}/uncomplete")
    public ApiResponse<?> uncompleteTask(@PathVariable String slug, @PathVariable Long taskId) {
        Long userId = WebConfig.currentUserId();
        projectCampService.uncompleteTask(userId, slug, taskId);
        return ApiResponse.ok(projectCampService.getBySlug(slug, userId));
    }

    /** body 形式的完成任务（与路径参数版本等价）。 */
    @PostMapping("/{slug}/tasks/complete")
    public ApiResponse<?> completeTaskBody(@PathVariable String slug,
                                           @Valid @RequestBody CampDtos.CompleteTaskRequest body) {
        Long userId = WebConfig.currentUserId();
        projectCampService.completeTask(userId, slug, body.getTaskId());
        return ApiResponse.ok(projectCampService.getBySlug(slug, userId));
    }

    // ============================================================
    // 物料
    // ============================================================

    @GetMapping("/{slug}/assets")
    public ApiResponse<?> listAssets(@PathVariable String slug) {
        return ApiResponse.ok(projectCampAssetService.list(slug, WebConfig.currentUserId()));
    }

    @PostMapping("/{slug}/assets/claim")
    public ApiResponse<?> claimAssets(@PathVariable String slug,
                                      @Valid @RequestBody CampDtos.ClaimAssetsRequest body) {
        return ApiResponse.ok(projectCampAssetService.claim(
                slug, WebConfig.currentUserId(), body.getAssetIds()));
    }

    @GetMapping("/{slug}/assets/{assetId}/content")
    public ApiResponse<?> assetContent(@PathVariable String slug, @PathVariable Long assetId) {
        return ApiResponse.ok(projectCampAssetService.preview(slug, WebConfig.currentUserId(), assetId));
    }

    @GetMapping("/{slug}/assets/bundle")
    public ResponseEntity<byte[]> bundleAssets(@PathVariable String slug,
                                               @RequestParam(name = "ids", required = false) List<Long> ids) {
        ProjectCampAssetService.BundleResult bundle =
                projectCampAssetService.bundle(slug, WebConfig.currentUserId(), ids);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + bundle.getFilename() + "\"")
                .contentType(MediaType.parseMediaType("application/zip"))
                .body(bundle.getBytes());
    }

    @GetMapping("/{slug}/assets/{assetId}/download")
    public ResponseEntity<byte[]> downloadAsset(@PathVariable String slug, @PathVariable Long assetId) {
        ProjectCampAssetService.AssetContent asset =
                projectCampAssetService.download(slug, WebConfig.currentUserId(), assetId);
        byte[] bytes = (asset.getContentMd() == null ? "" : asset.getContentMd())
                .getBytes(StandardCharsets.UTF_8);
        String filename = asset.getFilename() == null ? "asset.md" : asset.getFilename();
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + filename + "\"")
                .contentType(new MediaType("text", "markdown", StandardCharsets.UTF_8))
                .body(bytes);
    }

    /**
     * 刷新自有营物料正文：把版本落后的物料升级到当前生成器版本，已人工加锁的跳过。
     *
     * @return 实际新增或更新的物料条数
     */
    @PostMapping("/{slug}/assets/refresh")
    public ApiResponse<?> refreshAssets(@PathVariable String slug) {
        int changed = projectCampAssetService.refresh(slug, WebConfig.currentUserId());
        return ApiResponse.ok(changed);
    }

    /** 标记/取消物料人工锁：锁定后刷新不会覆盖人工正文。 */
    @PutMapping("/{slug}/assets/{assetId}/lock")
    public ApiResponse<?> lockAsset(@PathVariable String slug,
                                    @PathVariable Long assetId,
                                    @Valid @RequestBody CampDtos.AssetLockRequest body) {
        return ApiResponse.ok(projectCampAssetService.setManualLock(
                slug, WebConfig.currentUserId(), assetId, Boolean.TRUE.equals(body.getLocked())));
    }
}
