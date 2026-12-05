package com.codepath.content.api;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.util.List;

/**
 * 集训营接口请求体。
 *
 * <p>此前 Controller 直接用 {@code Map<String,Object>} 接收 body，既无字段级校验，
 * 也让 {@code assetIds} 的手工 {@code Long.valueOf} 转换在遇到非数字时抛
 * {@code NumberFormatException}（返回 500 而非 400）。这里统一改为带校验的 DTO。
 */
public final class CampDtos {

    private CampDtos() {
    }

    /** 修改自有营：仅标题与简介可改。 */
    @Data
    public static class UpdateCampRequest {
        @Size(max = 120, message = "标题不能超过 120 字")
        private String title;

        @Size(max = 500, message = "简介不能超过 500 字")
        private String summary;
    }

    /** 勾选领取物料。 */
    @Data
    public static class ClaimAssetsRequest {
        @NotEmpty(message = "请至少选择一项物料")
        @Size(max = 50, message = "单次最多领取 50 项物料")
        private List<@NotNull(message = "物料 ID 不能为空") Long> assetIds;
    }

    /** body 形式的完成任务（与路径参数版本等价，供不支持路径参数的客户端使用）。 */
    @Data
    public static class CompleteTaskRequest {
        @NotNull(message = "taskId 必填")
        private Long taskId;
    }

    /** 设置物料人工锁：锁定后刷新不会覆盖人工正文。 */
    @Data
    public static class AssetLockRequest {
        @NotNull(message = "locked 必填")
        private Boolean locked;
    }
}
