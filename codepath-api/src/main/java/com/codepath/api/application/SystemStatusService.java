package com.codepath.api.application;

import com.codepath.ai.application.AiProviderStatusService;
import com.codepath.ai.application.ContentEmbeddingService;
import com.codepath.ai.infrastructure.LiveKitTokenService;
import com.codepath.api.config.CodepathProperties;
import com.codepath.content.application.SearchService;
import com.codepath.judge.application.JudgeService;
import com.codepath.judge.application.JudgeTaskDispatcher;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class SystemStatusService {

    private final JdbcTemplate jdbcTemplate;
    private final AiProviderStatusService aiProviderStatusService;
    private final JudgeTaskDispatcher judgeTaskDispatcher;
    private final JudgeService judgeService;
    private final CodepathProperties properties;
    private final RetentionCleanupService retentionCleanupService;
    private final SearchService searchService;
    private final ContentEmbeddingService contentEmbeddingService;
    private final LiveKitTokenService liveKitTokenService;

    @Value("${codepath.db-type:h2}")
    private String dbType;

    @Value("${spring.datasource.url:}")
    private String datasourceUrl;

    public StatusView status() {
        String dbOk = "unknown";
        try {
            Integer one = jdbcTemplate.queryForObject("SELECT 1", Integer.class);
            dbOk = (one != null && one == 1) ? "up" : "down";
        } catch (Exception e) {
            dbOk = "down:" + e.getMessage();
        }
        return StatusView.builder()
                .database(Map.of(
                        "type", dbType,
                        "status", dbOk,
                        "url", maskUrl(datasourceUrl)
                ))
                .ai(aiProviderStatusService.status())
                .judgeQueue(judgeQueueStats())
                .sandbox(sandboxStats())
                .anonymous(Map.of(
                        "rateLimitEnabled", properties.getAnonymous().isRateLimitEnabled(),
                        "rateLimitPerMinute", properties.getAnonymous().getRateLimitPerMinute()
                ))
                .retention(retentionCleanupService.status())
                .search(searchStatus())
                .livekit(liveKitTokenService.status())
                .build();
    }

    private Map<String, Object> searchStatus() {
        Map<String, Object> m = new LinkedHashMap<>(searchService.searchBackendStatus());
        m.put("embedding", contentEmbeddingService.status());
        return m;
    }

    private Object judgeQueueStats() {
        return judgeTaskDispatcher.stats();
    }

    @Value("${codepath.judge.executor:mock}")
    private String judgeExecutor;

    @Value("${codepath.judge.sandbox.image:codepath/sandbox:0.1}")
    private String sandboxImage;

    private Map<String, Object> sandboxStats() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("executor", judgeService.sandboxName());
        m.put("configured", judgeExecutor);
        m.put("image", sandboxImage);
        m.put("note", "docker".equalsIgnoreCase(judgeExecutor)
                ? "Docker Linux 沙箱：无网络 / 内存与 CPU 限制 / 只读 rootfs"
                : "当前为 mock 模拟；设 CODEPATH_JUDGE_EXECUTOR=docker 启用沙箱");
        return m;
    }

    private static String maskUrl(String url) {
        if (url == null || url.isBlank()) {
            return "";
        }
        return url.replaceAll("password=[^&]*", "password=***");
    }

    @Data
    @Builder
    public static class StatusView {
        private Map<String, Object> database;
        private AiProviderStatusService.StatusView ai;
        private Object judgeQueue;
        private Map<String, Object> sandbox;
        private Map<String, Object> anonymous;
        private RetentionCleanupService.CleanupResult retention;
        private Map<String, Object> search;
        private Map<String, Object> livekit;
    }
}
