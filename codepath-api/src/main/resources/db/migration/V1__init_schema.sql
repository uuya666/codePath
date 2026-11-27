-- CodePath v0.1 schema
-- 实体边界来自 README「数据与接口边界」

CREATE TABLE IF NOT EXISTS cp_user (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    username        VARCHAR(64)  NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    display_name    VARCHAR(64)  NOT NULL,
    role            VARCHAR(32)  NOT NULL DEFAULT 'USER',
    target_role     VARCHAR(64)  NULL,
    prepare_weeks   INT          NULL,
    learning_path_id BIGINT      NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS learning_path (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    name            VARCHAR(128) NOT NULL,
    target_role     VARCHAR(64)  NOT NULL,
    prepare_weeks   INT          NOT NULL,
    description     VARCHAR(512) NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS course_category (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    code            VARCHAR(32)  NOT NULL UNIQUE,
    name            VARCHAR(64)  NOT NULL,
    sort_order      INT          NOT NULL DEFAULT 0,
    visible         BOOLEAN      NOT NULL DEFAULT TRUE,
    description     VARCHAR(255) NULL
);

CREATE TABLE IF NOT EXISTS course (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    category_id     BIGINT       NOT NULL,
    slug            VARCHAR(128) NOT NULL UNIQUE,
    title           VARCHAR(200) NOT NULL,
    summary         VARCHAR(1000) NULL,
    difficulty      VARCHAR(32)  NOT NULL DEFAULT 'BEGINNER',
    cover_url       VARCHAR(512) NULL,
    status          VARCHAR(32)  NOT NULL DEFAULT 'DRAFT',
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_course_category FOREIGN KEY (category_id) REFERENCES course_category(id)
);

CREATE TABLE IF NOT EXISTS course_tag (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    name            VARCHAR(64)  NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS course_tag_rel (
    course_id       BIGINT NOT NULL,
    tag_id          BIGINT NOT NULL,
    PRIMARY KEY (course_id, tag_id),
    CONSTRAINT fk_ctr_course FOREIGN KEY (course_id) REFERENCES course(id),
    CONSTRAINT fk_ctr_tag FOREIGN KEY (tag_id) REFERENCES course_tag(id)
);

CREATE TABLE IF NOT EXISTS chapter (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    course_id       BIGINT       NOT NULL,
    title           VARCHAR(200) NOT NULL,
    sort_order      INT          NOT NULL DEFAULT 0,
    CONSTRAINT fk_chapter_course FOREIGN KEY (course_id) REFERENCES course(id)
);

CREATE TABLE IF NOT EXISTS lesson (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    chapter_id      BIGINT       NOT NULL,
    course_id       BIGINT       NOT NULL,
    slug            VARCHAR(128) NOT NULL,
    title           VARCHAR(200) NOT NULL,
    sort_order      INT          NOT NULL DEFAULT 0,
    source_url      VARCHAR(512) NULL,
    license_info    VARCHAR(512) NULL,
    content_version VARCHAR(32)  NOT NULL DEFAULT '0.1.0',
    reviewer        VARCHAR(64)  NULL,
    reviewed_at     TIMESTAMP    NULL,
    verified_at     TIMESTAMP    NULL,
    status          VARCHAR(32)  NOT NULL DEFAULT 'DRAFT',
    CONSTRAINT fk_lesson_chapter FOREIGN KEY (chapter_id) REFERENCES chapter(id),
    CONSTRAINT fk_lesson_course FOREIGN KEY (course_id) REFERENCES course(id),
    CONSTRAINT uk_lesson_course_slug UNIQUE (course_id, slug)
);

CREATE TABLE IF NOT EXISTS content_block (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    lesson_id       BIGINT       NOT NULL,
    block_type      VARCHAR(32)  NOT NULL,
    sort_order      INT          NOT NULL DEFAULT 0,
    language        VARCHAR(32)  NULL,
    title           VARCHAR(200) NULL,
    body_md         LONGTEXT         NULL,
    external_url    VARCHAR(512) NULL,
    CONSTRAINT fk_block_lesson FOREIGN KEY (lesson_id) REFERENCES lesson(id)
);

CREATE TABLE IF NOT EXISTS knowledge_point (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    code            VARCHAR(64)  NOT NULL UNIQUE,
    name            VARCHAR(128) NOT NULL,
    category_code   VARCHAR(32)  NULL,
    description     VARCHAR(512) NULL
);

CREATE TABLE IF NOT EXISTS lesson_knowledge (
    lesson_id           BIGINT NOT NULL,
    knowledge_point_id  BIGINT NOT NULL,
    PRIMARY KEY (lesson_id, knowledge_point_id)
);

CREATE TABLE IF NOT EXISTS learning_progress (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    course_id       BIGINT       NOT NULL,
    lesson_id       BIGINT       NOT NULL,
    status          VARCHAR(32)  NOT NULL DEFAULT 'IN_PROGRESS',
    completed_at    TIMESTAMP    NULL,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_progress UNIQUE (user_id, lesson_id)
);

CREATE TABLE IF NOT EXISTS problem (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    slug            VARCHAR(128) NOT NULL UNIQUE,
    title           VARCHAR(200) NOT NULL,
    difficulty      VARCHAR(32)  NOT NULL,
    description_md  LONGTEXT         NOT NULL,
    time_limit_ms   INT          NOT NULL DEFAULT 2000,
    memory_limit_mb INT          NOT NULL DEFAULT 256,
    source_url      VARCHAR(512) NULL,
    license_info    VARCHAR(512) NULL,
    content_version VARCHAR(32)  NOT NULL DEFAULT '0.1.0',
    reviewer        VARCHAR(64)  NULL,
    reviewed_at     TIMESTAMP    NULL,
    status          VARCHAR(32)  NOT NULL DEFAULT 'DRAFT'
);

CREATE TABLE IF NOT EXISTS problem_knowledge (
    problem_id          BIGINT NOT NULL,
    knowledge_point_id  BIGINT NOT NULL,
    PRIMARY KEY (problem_id, knowledge_point_id)
);

CREATE TABLE IF NOT EXISTS lesson_problem (
    lesson_id       BIGINT NOT NULL,
    problem_id      BIGINT NOT NULL,
    PRIMARY KEY (lesson_id, problem_id)
);

CREATE TABLE IF NOT EXISTS test_case (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    problem_id      BIGINT       NOT NULL,
    sort_order      INT          NOT NULL DEFAULT 0,
    input_data      LONGTEXT         NOT NULL,
    expected_output LONGTEXT         NOT NULL,
    is_sample       BOOLEAN      NOT NULL DEFAULT FALSE,
    score_weight    INT          NOT NULL DEFAULT 1,
    version         VARCHAR(32)  NOT NULL DEFAULT '0.1.0'
);

CREATE TABLE IF NOT EXISTS submission (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    problem_id      BIGINT       NOT NULL,
    language        VARCHAR(32)  NOT NULL,
    code_object_key VARCHAR(512) NOT NULL,
    code_hash       VARCHAR(128) NOT NULL,
    status          VARCHAR(32)  NOT NULL DEFAULT 'PENDING',
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS judge_result (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    submission_id   BIGINT       NOT NULL UNIQUE,
    verdict_summary VARCHAR(32)  NULL,
    passed_count    INT          NOT NULL DEFAULT 0,
    total_count     INT          NOT NULL DEFAULT 0,
    max_time_ms     INT          NULL,
    max_memory_kb   INT          NULL,
    system_error    VARCHAR(512) NULL,
    case_results_json LONGTEXT       NULL,
    finished_at     TIMESTAMP    NULL
);

CREATE TABLE IF NOT EXISTS mistake (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    problem_id      BIGINT       NOT NULL,
    last_submission_id BIGINT    NULL,
    last_code_hash  VARCHAR(128) NULL,
    note            VARCHAR(512) NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_mistake UNIQUE (user_id, problem_id)
);

CREATE TABLE IF NOT EXISTS interview_session (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    target_role     VARCHAR(64)  NOT NULL,
    difficulty      VARCHAR(32)  NOT NULL,
    topic           VARCHAR(128) NOT NULL,
    status          VARCHAR(32)  NOT NULL DEFAULT 'ACTIVE',
    plan_json       LONGTEXT         NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    finished_at     TIMESTAMP    NULL
);

CREATE TABLE IF NOT EXISTS interview_message (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    session_id      BIGINT       NOT NULL,
    role            VARCHAR(32)  NOT NULL,
    content         LONGTEXT         NOT NULL,
    knowledge_codes VARCHAR(512) NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS interview_report (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    session_id      BIGINT       NOT NULL UNIQUE,
    user_id         BIGINT       NOT NULL,
    total_score     DECIMAL(5,2) NOT NULL,
    tech_score      DECIMAL(5,2) NOT NULL,
    depth_score     DECIMAL(5,2) NOT NULL,
    followup_score  DECIMAL(5,2) NOT NULL,
    structure_score DECIMAL(5,2) NOT NULL,
    evidence_json   LONGTEXT         NULL,
    suggestions_json LONGTEXT        NULL,
    is_template     BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS weakness (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    knowledge_point_id BIGINT    NOT NULL,
    source_type     VARCHAR(32)  NOT NULL,
    source_id       BIGINT       NOT NULL,
    severity        INT          NOT NULL DEFAULT 1,
    suggestion      VARCHAR(512) NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS audit_log (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    actor_id        BIGINT       NOT NULL,
    action          VARCHAR(64)  NOT NULL,
    target_type     VARCHAR(64)  NOT NULL,
    target_id       BIGINT       NULL,
    detail          VARCHAR(1000) NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_course_category ON course(category_id, status);
CREATE INDEX idx_lesson_course ON lesson(course_id, sort_order);
CREATE INDEX idx_submission_user ON submission(user_id, created_at);
CREATE INDEX idx_mistake_user ON mistake(user_id);
CREATE INDEX idx_interview_user ON interview_session(user_id);
CREATE INDEX idx_weakness_user ON weakness(user_id);
