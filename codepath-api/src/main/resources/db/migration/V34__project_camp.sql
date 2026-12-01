-- 项目集训营：题库下的项目化刷题路径（阶段 → 任务 → 题目/章节）

CREATE TABLE IF NOT EXISTS project_camp (
    id                BIGINT PRIMARY KEY AUTO_INCREMENT,
    slug              VARCHAR(64)  NOT NULL,
    title             VARCHAR(128) NOT NULL,
    summary           VARCHAR(512) NOT NULL,
    difficulty        VARCHAR(16)  NOT NULL DEFAULT 'EASY',
    category          VARCHAR(64)  NOT NULL DEFAULT 'general',
    estimated_hours   INT          NOT NULL DEFAULT 8,
    sort_order        INT          NOT NULL DEFAULT 0,
    status            VARCHAR(16)  NOT NULL DEFAULT 'PUBLISHED',
    created_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_project_camp_slug UNIQUE (slug)
);

CREATE TABLE IF NOT EXISTS project_camp_stage (
    id           BIGINT PRIMARY KEY AUTO_INCREMENT,
    camp_id      BIGINT       NOT NULL,
    title        VARCHAR(128) NOT NULL,
    summary      VARCHAR(512) NULL,
    sort_order   INT          NOT NULL DEFAULT 0
);

CREATE INDEX idx_camp_stage_camp ON project_camp_stage(camp_id, sort_order);

CREATE TABLE IF NOT EXISTS project_camp_task (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    stage_id        BIGINT       NOT NULL,
    title           VARCHAR(128) NOT NULL,
    task_type       VARCHAR(16)  NOT NULL,
    problem_slug    VARCHAR(64)  NULL,
    course_slug     VARCHAR(64)  NULL,
    lesson_slug     VARCHAR(64)  NULL,
    guide_md        VARCHAR(1024) NULL,
    required_flag   BOOLEAN      NOT NULL DEFAULT TRUE,
    sort_order      INT          NOT NULL DEFAULT 0
);

CREATE INDEX idx_camp_task_stage ON project_camp_task(stage_id, sort_order);

CREATE TABLE IF NOT EXISTS user_camp_progress (
    user_id      BIGINT    NOT NULL,
    camp_id      BIGINT    NOT NULL,
    started_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, camp_id)
);

CREATE TABLE IF NOT EXISTS user_camp_task_done (
    user_id       BIGINT    NOT NULL,
    task_id       BIGINT    NOT NULL,
    completed_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, task_id)
);

-- ① 编程入门集训营
INSERT INTO project_camp (slug, title, summary, difficulty, category, estimated_hours, sort_order, status)
SELECT 'intro-coding-camp', '编程入门集训营',
       '从两数运算到字符串处理，用 4 道演示题建立「读题 → 编码 → 提交」闭环。',
       'EASY', 'basics', 6, 10, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM project_camp WHERE slug = 'intro-coding-camp');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '热身：读写与运算', '先熟悉判题输入输出约定', 1
FROM project_camp c
WHERE c.slug = 'intro-coding-camp'
  AND NOT EXISTS (
      SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '热身：读写与运算'
  );

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '进阶：循环与字符串', '巩固循环与字符串基础', 2
FROM project_camp c
WHERE c.slug = 'intro-coding-camp'
  AND NOT EXISTS (
      SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '进阶：循环与字符串'
  );

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '两数之和（演示）', 'PROBLEM', 'sum-two-numbers',
       '读入两个整数并输出和，熟悉标准输入输出。', TRUE, 1
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'intro-coding-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'sum-two-numbers');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '两数较大值', 'PROBLEM', 'max-of-two',
       '比较两个整数，输出较大值。', TRUE, 2
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'intro-coding-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'max-of-two');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '统计位数', 'PROBLEM', 'count-digits',
       '统计非负整数的十进制位数。', TRUE, 1
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'intro-coding-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'count-digits');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '反转字符串', 'PROBLEM', 'reverse-string',
       '整行反转字符串，注意换行。', TRUE, 2
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'intro-coding-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'reverse-string');

-- ② 循环与规则集训营
INSERT INTO project_camp (slug, title, summary, difficulty, category, estimated_hours, sort_order, status)
SELECT 'loop-rules-camp', '循环与规则集训营',
       '用 FizzBuzz 系列题练习分支、循环与边界，适合校招笔试热身。',
       'MEDIUM', 'algorithm', 8, 20, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM project_camp WHERE slug = 'loop-rules-camp');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '规则题热身', '先过一遍字符串与 FizzBuzz', 1
FROM project_camp c
WHERE c.slug = 'loop-rules-camp'
  AND NOT EXISTS (
      SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '规则题热身'
  );

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '综合演练', '连续完成两道规则输出题', 2
FROM project_camp c
WHERE c.slug = 'loop-rules-camp'
  AND NOT EXISTS (
      SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '综合演练'
  );

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '反转字符串', 'PROBLEM', 'reverse-string',
       '作为循环题热身，先保证字符串读写正确。', TRUE, 1
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'loop-rules-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'reverse-string');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, 'FizzBuzz（演示）', 'PROBLEM', 'fizzbuzz-n',
       '按 3/5/15 规则输出 1..n。', TRUE, 1
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'loop-rules-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'fizzbuzz-n');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, 'FizzBuzz Demo', 'PROBLEM', 'fizzbuzz-demo',
       '巩固同一类规则题的实现细节。', FALSE, 2
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'loop-rules-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'fizzbuzz-demo');

-- ③ Java 后端项目演练（章节 + 刷题）
INSERT INTO project_camp (slug, title, summary, difficulty, category, estimated_hours, sort_order, status)
SELECT 'java-backend-project-camp', 'Java 后端项目演练',
       '阅读分层与事务章节，再用演示题巩固输入输出与基础逻辑，模拟「学一节 → 做一题」。',
       'MEDIUM', 'backend', 12, 30, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM project_camp WHERE slug = 'java-backend-project-camp');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '知识铺垫', '先过面向对象与事务相关章节', 1
FROM project_camp c
WHERE c.slug = 'java-backend-project-camp'
  AND NOT EXISTS (
      SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '知识铺垫'
  );

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '编码闭环', '用题库题目完成提交闭环', 2
FROM project_camp c
WHERE c.slug = 'java-backend-project-camp'
  AND NOT EXISTS (
      SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '编码闭环'
  );

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '阅读：Spring 事务传播与失效', 'LESSON', 'java-backend-basics', 'spring-transaction-pitfalls',
       '了解事务失效常见原因，再回到编码任务。', TRUE, 1
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'java-backend-project-camp' AND s.sort_order = 1
  AND NOT EXISTS (
      SELECT 1 FROM project_camp_task t
      WHERE t.stage_id = s.id AND t.lesson_slug = 'spring-transaction-pitfalls'
  );

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '阅读：线程池与并发工具', 'LESSON', 'java-backend-basics', 'thread-pool-and-concurrency',
       '建立线程池参数与拒绝策略的基本印象。', FALSE, 2
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'java-backend-project-camp' AND s.sort_order = 1
  AND NOT EXISTS (
      SELECT 1 FROM project_camp_task t
      WHERE t.stage_id = s.id AND t.lesson_slug = 'thread-pool-and-concurrency'
  );

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '两数之和（演示）', 'PROBLEM', 'sum-two-numbers',
       '完成一次 AC 提交，验证环境可用。', TRUE, 1
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'java-backend-project-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'sum-two-numbers');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, 'FizzBuzz（演示）', 'PROBLEM', 'fizzbuzz-n',
       '用业务规则题模拟接口分支处理。', TRUE, 2
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'java-backend-project-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'fizzbuzz-n');

INSERT INTO project_camp_task (stage_id, title, task_type, guide_md, required_flag, sort_order)
SELECT s.id, '复盘清单', 'GUIDE',
       '整理：本题输入约定、边界用例、可复用的读写模板；可发帖到社区分享。', TRUE, 3
FROM project_camp_stage s
JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'java-backend-project-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '复盘清单');
