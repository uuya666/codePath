-- 对象存储键说明：submission.code_object_key 可指向 MinIO；source_code 仍作本地兜底

CREATE TABLE IF NOT EXISTS content_link_check (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    entity_type     VARCHAR(32)  NOT NULL,
    entity_id       BIGINT       NOT NULL,
    url             VARCHAR(1024) NOT NULL,
    http_status     INT          NULL,
    ok              BOOLEAN      NOT NULL DEFAULT FALSE,
    message         VARCHAR(512) NULL,
    checked_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_link_check_entity ON content_link_check(entity_type, entity_id);

CREATE TABLE IF NOT EXISTS user_resume (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    title           VARCHAR(128) NOT NULL,
    content_text    LONGTEXT     NOT NULL,
    object_key      VARCHAR(512) NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_resume_user ON user_resume(user_id, updated_at);

CREATE TABLE IF NOT EXISTS user_jd (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    title           VARCHAR(128) NOT NULL,
    content_text    LONGTEXT     NOT NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_jd_user ON user_jd(user_id, updated_at);

CREATE TABLE IF NOT EXISTS resume_jd_match (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    resume_id       BIGINT       NOT NULL,
    jd_id           BIGINT       NOT NULL,
    score           INT          NOT NULL,
    summary_json    LONGTEXT     NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_match_user ON resume_jd_match(user_id, created_at);
