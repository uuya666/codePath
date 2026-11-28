-- 内容块向量（RAG 语义检索）；无云端 embedding 时用本地哈希向量亦可演示

CREATE TABLE IF NOT EXISTS content_block_embedding (
    block_id        BIGINT PRIMARY KEY,
    lesson_id       BIGINT       NOT NULL,
    course_id       BIGINT       NOT NULL,
    provider        VARCHAR(64)  NOT NULL,
    model           VARCHAR(128) NOT NULL,
    dim             INT          NOT NULL,
    vector_json     LONGTEXT     NOT NULL,
    content_hash    VARCHAR(64)  NOT NULL,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_cbe_course ON content_block_embedding(course_id, lesson_id);
