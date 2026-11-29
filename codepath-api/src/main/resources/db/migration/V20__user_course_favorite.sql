-- 用户课程收藏（登录后可跨设备同步）

CREATE TABLE IF NOT EXISTS user_course_favorite (
    user_id     BIGINT       NOT NULL,
    course_slug VARCHAR(128) NOT NULL,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, course_slug)
);

CREATE INDEX idx_user_course_favorite_slug ON user_course_favorite(course_slug);
