-- 个性化学习计划快照（按用户路线 / 进度 / 错题 / 薄弱点生成）

CREATE TABLE IF NOT EXISTS user_learning_plan (
    user_id         BIGINT PRIMARY KEY,
    path_id         BIGINT       NULL,
    plan_json       LONGTEXT     NOT NULL,
    generated_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 路线偏好内容域（用于挑选下一节课程）
CREATE TABLE IF NOT EXISTS learning_path_category (
    path_id         BIGINT       NOT NULL,
    category_id     BIGINT       NOT NULL,
    sort_order      INT          NOT NULL DEFAULT 0,
    PRIMARY KEY (path_id, category_id)
);

INSERT INTO learning_path_category(path_id, category_id, sort_order)
SELECT 1, c.id, c.sort_order FROM course_category c
WHERE c.code IN ('backend', 'api', 'middleware', 'interview')
  AND NOT EXISTS (SELECT 1 FROM learning_path_category x WHERE x.path_id = 1 AND x.category_id = c.id);

INSERT INTO learning_path_category(path_id, category_id, sort_order)
SELECT 2, c.id, c.sort_order FROM course_category c
WHERE c.code IN ('frontend', 'api', 'testing')
  AND EXISTS (SELECT 1 FROM learning_path p WHERE p.id = 2)
  AND NOT EXISTS (SELECT 1 FROM learning_path_category x WHERE x.path_id = 2 AND x.category_id = c.id);

INSERT INTO learning_path_category(path_id, category_id, sort_order)
SELECT 3, c.id, c.sort_order FROM course_category c
WHERE c.code IN ('testing', 'api', 'ops')
  AND EXISTS (SELECT 1 FROM learning_path p WHERE p.id = 3)
  AND NOT EXISTS (SELECT 1 FROM learning_path_category x WHERE x.path_id = 3 AND x.category_id = c.id);
