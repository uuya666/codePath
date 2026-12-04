package com.codepath.api.application;

import com.codepath.ai.application.AiProviderStatusService;
import com.codepath.ai.application.ContentEmbeddingService;
import com.codepath.ai.infrastructure.LiveKitTokenService;
import com.codepath.api.config.CodepathProperties;
import com.codepath.content.application.SearchService;
import com.codepath.judge.application.JudgeService;
import com.codepath.judge.application.JudgeTaskDispatcher;
import com.codepath.judge.sandbox.JudgeLanguages;
import com.codepath.judge.sandbox.SandboxExecutorConfig;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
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

    @Value("${codepath.judge.executor:auto}")
    private String judgeExecutor;

    @Value("${codepath.judge.sandbox.image:codepath/sandbox:0.1}")
    private String sandboxImage;

    @Value("${codepath.judge.sandbox.cpus:1}")
    private double sandboxCpus;

    @Value("${codepath.judge.sandbox.pids-limit:64}")
    private int sandboxPidsLimit;

    @Value("${codepath.judge.sandbox.tmpfs-size-mb:512}")
    private int sandboxTmpfsMb;

    @Value("${codepath.judge.sandbox.compile-timeout-ms:90000}")
    private long sandboxCompileTimeoutMs;

    private Map<String, Object> sandboxStats() {
        Map<String, Object> m = new LinkedHashMap<>(SandboxExecutorConfig.SandboxRuntimeStatusHolder.asMap());
        m.put("executor", judgeService.sandboxName());
        if (!m.containsKey("configured")) {
            m.put("configured", judgeExecutor);
        }
        if (!m.containsKey("image")) {
            m.put("image", sandboxImage);
        }
        m.put("cpus", sandboxCpus);
        m.put("pidsLimit", sandboxPidsLimit);
        m.put("tmpfsSizeMb", sandboxTmpfsMb);
        m.put("compileTimeoutMs", sandboxCompileTimeoutMs);
        m.put("languages", new ArrayList<>(JudgeLanguages.SUPPORTED));
        String active = String.valueOf(m.getOrDefault("active", judgeService.sandboxName()));
        boolean degraded = Boolean.TRUE.equals(m.get("degraded"));
        if ("docker".equalsIgnoreCase(active) && !degraded) {
            m.put("note", "Docker Linux 沙箱：无网络 / 内存与 CPU 限制 / 只读 rootfs");
        } else if ("local".equalsIgnoreCase(active)) {
            m.put("note", "本机进程执行（开发/演示）：无网络与资源隔离，生产请使用 Docker 沙箱"
                    + (degraded ? "；" + m.getOrDefault("reason", "缺少运行时") : ""));
        } else if (degraded) {
            m.put("note", "已降级 mock：" + m.getOrDefault("reason", "Docker 不可用")
                    + "。构建镜像：deploy/docker/sandbox");
        } else {
            m.put("note", "显式 mock；可用 CODEPATH_JUDGE_EXECUTOR=auto|docker");
        }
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
