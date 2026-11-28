-- 比赛（判题后续 · 报名 + 限时提交 + 得分榜）

CREATE TABLE IF NOT EXISTS contest (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    slug            VARCHAR(128) NOT NULL UNIQUE,
    title           VARCHAR(200) NOT NULL,
    description_md  LONGTEXT     NULL,
    status          VARCHAR(32)  NOT NULL DEFAULT 'DRAFT',
    start_at        TIMESTAMP    NOT NULL,
    end_at          TIMESTAMP    NOT NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS contest_problem (
    contest_id      BIGINT NOT NULL,
    problem_id      BIGINT NOT NULL,
    sort_order      INT    NOT NULL DEFAULT 0,
    score           INT    NOT NULL DEFAULT 100,
    PRIMARY KEY (contest_id, problem_id)
);

CREATE TABLE IF NOT EXISTS contest_registration (
    contest_id      BIGINT NOT NULL,
    user_id         BIGINT NOT NULL,
    registered_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (contest_id, user_id)
);

ALTER TABLE submission ADD COLUMN contest_id BIGINT NULL;
CREATE INDEX idx_submission_contest ON submission(contest_id, user_id, problem_id);
CREATE INDEX idx_contest_status ON contest(status, start_at);

INSERT INTO contest (slug, title, description_md, status, start_at, end_at)
SELECT 'demo-warmup', '演示热身赛',
       '报名后在赛时内提交挂载题目；榜单按得分降序、罚时（分钟）升序。',
       'PUBLISHED',
       TIMESTAMP '2020-01-01 00:00:00',
       TIMESTAMP '2099-12-31 23:59:59'
WHERE NOT EXISTS (SELECT 1 FROM contest WHERE slug = 'demo-warmup');

INSERT INTO contest_problem (contest_id, problem_id, sort_order, score)
SELECT c.id, p.id, CAST(p.id AS INT), 100
FROM contest c
JOIN problem p ON p.status = 'PUBLISHED'
WHERE c.slug = 'demo-warmup'
  AND NOT EXISTS (
      SELECT 1 FROM contest_problem cp WHERE cp.contest_id = c.id AND cp.problem_id = p.id
  );
