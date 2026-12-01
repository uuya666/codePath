package com.codepath.ai.application;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.annotation.PostConstruct;
import lombok.Builder;
import lombok.Data;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.atomic.AtomicReference;

/**
 * 运行时可改的 AI 模型配置。启动时读环境变量默认值，再叠加 ./data/ai-runtime.json；
 * 用户在设置面板保存后即时生效，无需重启。
 */
@Component
public class AiRuntimeSettings {

    private static final Logger log = LoggerFactory.getLogger(AiRuntimeSettings.class);
    private static final Path STORE = Path.of("data", "ai-runtime.json");

    private final ObjectMapper objectMapper;
    private final AtomicReference<Snapshot> current = new AtomicReference<>();

    private final String defaultBaseUrl;
    private final String defaultApiKey;
    private final String defaultModel;
    private final String enabledFlag;

    public AiRuntimeSettings(
            ObjectMapper objectMapper,
            @Value("${codepath.ai.openai.base-url:https://api.openai.com/v1}") String defaultBaseUrl,
            @Value("${codepath.ai.openai.api-key:}") String defaultApiKey,
            @Value("${codepath.ai.openai.model:gpt-4o-mini}") String defaultModel,
            @Value("${codepath.ai.openai.enabled:}") String enabledFlag) {
        this.objectMapper = objectMapper;
        this.defaultBaseUrl = normalizeBaseUrl(defaultBaseUrl);
        this.defaultApiKey = defaultApiKey == null ? "" : defaultApiKey.trim();
        this.defaultModel = StringUtils.hasText(defaultModel) ? defaultModel.trim() : "gpt-4o-mini";
        this.enabledFlag = enabledFlag == null ? "" : enabledFlag.trim();
    }

    @PostConstruct
    void init() {
        Snapshot snap = new Snapshot(defaultBaseUrl, defaultApiKey, defaultModel, resolveInitialEnabled(defaultApiKey));
        snap = mergeFile(snap);
        current.set(snap);
        log.info("AI runtime settings ready: model={} baseUrl={} key={} enabled={}",
                snap.model(), snap.baseUrl(), maskKey(snap.apiKey()), snap.enabled());
    }

    public Snapshot snapshot() {
        return current.get();
    }

    public boolean isForcedOff() {
        return "false".equalsIgnoreCase(enabledFlag);
    }

    /** 是否具备可调用真实模型的条件（未强制关闭 + 开关开 + 有密钥） */
    public boolean isUsable() {
        if (isForcedOff()) {
            return false;
        }
        Snapshot s = current.get();
        return s != null && s.enabled() && StringUtils.hasText(s.apiKey());
    }

    public View view() {
        Snapshot s = current.get();
        return View.builder()
                .enabled(s.enabled())
                .baseUrl(s.baseUrl())
                .model(s.model())
                .apiKeyConfigured(StringUtils.hasText(s.apiKey()))
                .apiKeyMasked(maskKey(s.apiKey()))
                .forcedOff(isForcedOff())
                .usable(isUsable())
                .hint(hint(s))
                .build();
    }

    public View update(UpdateReq req) {
        if (isForcedOff()) {
            throw new IllegalArgumentException("CODEPATH_OPENAI_ENABLED=false，禁止在运行时启用模型");
        }
        Snapshot prev = current.get();
        String baseUrl = StringUtils.hasText(req.baseUrl())
                ? normalizeBaseUrl(req.baseUrl())
                : prev.baseUrl();
        String model = StringUtils.hasText(req.model()) ? req.model().trim() : prev.model();
        String apiKey = prev.apiKey();
        if (req.apiKey() != null) {
            String incoming = req.apiKey().trim();
            if (incoming.isEmpty()) {
                apiKey = "";
            } else if (!isMaskedForm(incoming, prev.apiKey())) {
                apiKey = incoming;
            }
        }
        boolean enabled = req.enabled() == null ? prev.enabled() : Boolean.TRUE.equals(req.enabled());
        Snapshot next = new Snapshot(baseUrl, apiKey, model, enabled);
        current.set(next);
        persist(next);
        log.info("AI runtime settings updated: model={} baseUrl={} key={} enabled={}",
                next.model(), next.baseUrl(), maskKey(next.apiKey()), next.enabled());
        return view();
    }

    public View clearOverride() {
        Snapshot next = new Snapshot(
                defaultBaseUrl,
                defaultApiKey,
                defaultModel,
                resolveInitialEnabled(defaultApiKey));
        current.set(next);
        try {
            Files.deleteIfExists(STORE);
        } catch (Exception ex) {
            log.warn("failed to delete ai-runtime.json: {}", ex.getMessage());
        }
        return view();
    }

    private boolean resolveInitialEnabled(String apiKey) {
        if ("false".equalsIgnoreCase(enabledFlag)) {
            return false;
        }
        if ("true".equalsIgnoreCase(enabledFlag)) {
            return true;
        }
        return StringUtils.hasText(apiKey);
    }

    private Snapshot mergeFile(Snapshot base) {
        if (!Files.isRegularFile(STORE)) {
            return base;
        }
        try {
            @SuppressWarnings("unchecked")
            Map<String, Object> raw = objectMapper.readValue(STORE.toFile(), Map.class);
            String baseUrl = raw.get("baseUrl") instanceof String s && StringUtils.hasText(s)
                    ? normalizeBaseUrl(s) : base.baseUrl();
            String model = raw.get("model") instanceof String s && StringUtils.hasText(s)
                    ? s.trim() : base.model();
            boolean enabled = raw.get("enabled") instanceof Boolean b ? b : base.enabled();
            // 密钥不再从文件读：只认环境变量与服务端内存，浏览器那边另有本地副本
            Snapshot merged = new Snapshot(baseUrl, base.apiKey(), model, enabled);
            if (raw.get("apiKey") instanceof String legacy && StringUtils.hasText(legacy)) {
                // 老版本落过明文，这里读一次就立刻重写，把它从磁盘上抹掉
                persist(merged);
                log.info("erased legacy plaintext apiKey from {}", STORE);
            }
            return merged;
        } catch (Exception ex) {
            log.warn("failed to read {}: {}", STORE, ex.getMessage());
            return base;
        }
    }

    private void persist(Snapshot snap) {
        try {
            Files.createDirectories(STORE.getParent());
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("baseUrl", snap.baseUrl());
            body.put("model", snap.model());
            // 刻意不落盘 apiKey：它只活在服务端内存与用户浏览器里，重启后由前端补发
            body.put("enabled", snap.enabled());
            objectMapper.writerWithDefaultPrettyPrinter().writeValue(STORE.toFile(), body);
        } catch (Exception ex) {
            log.warn("failed to persist ai-runtime.json: {}", ex.getMessage());
        }
    }

    private static String normalizeBaseUrl(String url) {
        String u = url == null ? "" : url.trim();
        if (!StringUtils.hasText(u)) {
            return "https://api.openai.com/v1";
        }
        while (u.endsWith("/")) {
            u = u.substring(0, u.length() - 1);
        }
        return u;
    }

    private static String maskKey(String key) {
        if (!StringUtils.hasText(key)) {
            return "";
        }
        String k = key.trim();
        if (k.length() <= 8) {
            return "****";
        }
        return k.substring(0, 4) + "••••" + k.substring(k.length() - 4);
    }

    private static boolean isMaskedForm(String incoming, String actual) {
        if (!StringUtils.hasText(actual)) {
            return false;
        }
        return incoming.equals(maskKey(actual)) || incoming.contains("••••") || incoming.contains("****");
    }

    private String hint(Snapshot s) {
        if (isForcedOff()) {
            return "CODEPATH_OPENAI_ENABLED=false，强制模板降级";
        }
        if (!s.enabled()) {
            return "已关闭自定义模型，AI 功能使用模板降级";
        }
        if (!StringUtils.hasText(s.apiKey())) {
            return "未配置 API Key，保存密钥后即可调用真实模型";
        }
        return "真实模型已启用；调用失败会降级模板并写 ai_call_log";
    }

    public record Snapshot(String baseUrl, String apiKey, String model, boolean enabled) {}

    @Data
    @Builder
    public static class View {
        private boolean enabled;
        private String baseUrl;
        private String model;
        private boolean apiKeyConfigured;
        private String apiKeyMasked;
        private boolean forcedOff;
        private boolean usable;
        private String hint;
    }

    public record UpdateReq(Boolean enabled, String baseUrl, String model, String apiKey) {}
}
