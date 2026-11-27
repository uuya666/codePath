-- README：记录模型、模板版本、token 用量和耗时；可按会话回放

CREATE TABLE IF NOT EXISTS ai_call_log (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    trace_id        VARCHAR(64)  NOT NULL,
    user_id         BIGINT       NULL,
    session_id      BIGINT       NULL,
    scene           VARCHAR(64)  NOT NULL,
    provider        VARCHAR(64)  NOT NULL,
    model           VARCHAR(128) NULL,
    template_version VARCHAR(32) NULL,
    prompt_tokens   INT          NULL,
    completion_tokens INT        NULL,
    latency_ms      INT          NOT NULL,
    success         BOOLEAN      NOT NULL,
    schema_ok       BOOLEAN      NULL,
    degraded        BOOLEAN      NOT NULL DEFAULT FALSE,
    error_message   VARCHAR(512) NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_ai_call_session ON ai_call_log(session_id);
CREATE INDEX idx_ai_call_user ON ai_call_log(user_id, created_at);
CREATE INDEX idx_ai_call_trace ON ai_call_log(trace_id);
