package com.codepath.ai.application;

import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AiCallLogService {

    private final JdbcTemplate jdbcTemplate;

    public String newTraceId() {
        return UUID.randomUUID().toString().replace("-", "");
    }

    public void record(AiCallRecord r) {
        jdbcTemplate.update(
                """
                INSERT INTO ai_call_log(trace_id, user_id, session_id, scene, provider, model, template_version,
                  prompt_tokens, completion_tokens, latency_ms, success, schema_ok, degraded, error_message, created_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                """,
                r.getTraceId(),
                r.getUserId(),
                r.getSessionId(),
                r.getScene(),
                r.getProvider(),
                r.getModel(),
                r.getTemplateVersion(),
                r.getPromptTokens(),
                r.getCompletionTokens(),
                r.getLatencyMs(),
                r.isSuccess(),
                r.getSchemaOk(),
                r.isDegraded(),
                r.getErrorMessage(),
                LocalDateTime.now());
    }

    public List<AiCallRecord> recent(int limit) {
        return jdbcTemplate.query(
                """
                SELECT trace_id, user_id, session_id, scene, provider, model, template_version,
                       prompt_tokens, completion_tokens, latency_ms, success, schema_ok, degraded, error_message, created_at
                FROM ai_call_log
                ORDER BY id DESC
                LIMIT ?
                """,
                (rs, i) -> AiCallRecord.builder()
                        .traceId(rs.getString("trace_id"))
                        .userId(rs.getObject("user_id") == null ? null : rs.getLong("user_id"))
                        .sessionId(rs.getObject("session_id") == null ? null : rs.getLong("session_id"))
                        .scene(rs.getString("scene"))
                        .provider(rs.getString("provider"))
                        .model(rs.getString("model"))
                        .templateVersion(rs.getString("template_version"))
                        .promptTokens(rs.getObject("prompt_tokens") == null ? null : rs.getInt("prompt_tokens"))
                        .completionTokens(rs.getObject("completion_tokens") == null ? null : rs.getInt("completion_tokens"))
                        .latencyMs(rs.getInt("latency_ms"))
                        .success(rs.getBoolean("success"))
                        .schemaOk(rs.getObject("schema_ok") == null ? null : rs.getBoolean("schema_ok"))
                        .degraded(rs.getBoolean("degraded"))
                        .errorMessage(rs.getString("error_message"))
                        .createdAt(rs.getTimestamp("created_at").toLocalDateTime().toString())
                        .build(),
                Math.min(Math.max(limit, 1), 200));
    }

    @Data
    @Builder
    public static class AiCallRecord {
        private String traceId;
        private Long userId;
        private Long sessionId;
        private String scene;
        private String provider;
        private String model;
        private String templateVersion;
        private Integer promptTokens;
        private Integer completionTokens;
        private int latencyMs;
        private boolean success;
        private Boolean schemaOk;
        private boolean degraded;
        private String errorMessage;
        private String createdAt;
    }
}
