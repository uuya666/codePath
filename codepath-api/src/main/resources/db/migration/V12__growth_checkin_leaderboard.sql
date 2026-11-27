-- 打卡 / 成长值 / 能力维度 / 排行榜

CREATE TABLE IF NOT EXISTS user_growth (
    user_id         BIGINT PRIMARY KEY,
    total_points    INT          NOT NULL DEFAULT 0,
    checkin_streak  INT          NOT NULL DEFAULT 0,
    last_checkin_date DATE       NULL,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS growth_ledger (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    action_code     VARCHAR(64)  NOT NULL,
    points          INT          NOT NULL,
    ref_type        VARCHAR(32)  NULL,
    ref_id          VARCHAR(64)  NULL,
    remark          VARCHAR(255) NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_growth_ledger_user ON growth_ledger(user_id, id);

CREATE TABLE IF NOT EXISTS user_checkin (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    checkin_date    DATE         NOT NULL,
    points          INT          NOT NULL DEFAULT 5,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_user_checkin UNIQUE (user_id, checkin_date)
);

CREATE TABLE IF NOT EXISTS user_ability (
    user_id         BIGINT       NOT NULL,
    dimension       VARCHAR(32)  NOT NULL,
    score           INT          NOT NULL DEFAULT 0,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, dimension)
);
