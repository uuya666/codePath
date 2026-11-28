-- 章节阅读笔记（README 学习站后续能力）

CREATE TABLE IF NOT EXISTS lesson_note (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    lesson_id       BIGINT       NOT NULL,
    body_md         LONGTEXT     NOT NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_lesson_note_user_lesson ON lesson_note(user_id, lesson_id);
