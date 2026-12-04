-- 学习路线与「路线总览」页对齐：五条主线
--   1 Java 全栈 / 2 前端 / 3 Python 全栈 / 4 Python 爬虫与逆向 / 5 大模型与 AI 智能体
-- 章节大纲由前端 apps/web/src/data/roadmaps.ts 维护（纯展示内容，不进库）；
-- 这里只保证「确认这条路线」能落到一条真实 learning_path 记录上，学习计划仍按 path_category 生成。
-- 原 3 号「测试与质量保障路线」在本产品里并回 1/2 号（测试内容落在两边的 testing 分类课程里），
-- 因此 3 号改为 Python 全栈；已选 3 号的用户重新生成计划即可，不需要数据迁移。

UPDATE learning_path
SET name = 'Java 全栈学习路线',
    target_role = 'Java后端',
    prepare_weeks = 20,
    description = '语言基础 → Web 与数据库 → 主流框架 → 前后端分离与微服务 → 项目实战 → 架构方向'
WHERE id = 1;

UPDATE learning_path
SET name = '前端学习路线',
    target_role = '前端',
    prepare_weeks = 16,
    description = '三件套 → 前端框架 → UI 组件库 → 工程化工具 → 小程序组件库'
WHERE id = 2;

UPDATE learning_path
SET name = 'Python 全栈学习路线',
    target_role = 'Python后端',
    prepare_weeks = 20,
    description = '语法与并发 → 数据结构与算法 → 数据库与 ORM → Web 框架 → 数据与采集 → 架构与项目实战'
WHERE id = 3;

INSERT INTO learning_path (id, name, target_role, prepare_weeks, description)
SELECT 4, 'Python 爬虫与逆向学习路线', '爬虫工程师', 12,
       '抓取基础与工具 → 加解密算法 → 验证码与风控 → 补环境 → 多端逆向'
WHERE NOT EXISTS (SELECT 1 FROM learning_path WHERE id = 4);

INSERT INTO learning_path (id, name, target_role, prepare_weeks, description)
SELECT 5, '大模型与 AI 智能体学习路线', 'AI应用开发', 10,
       'AI 编程模型 → 编程工具 → 原型与项目提示词 → 智能体技术栈'
WHERE NOT EXISTS (SELECT 1 FROM learning_path WHERE id = 5);

-- 路线偏好内容域：决定「下一节课」从哪些分类里挑
DELETE FROM learning_path_category WHERE path_id IN (1, 2, 3, 4, 5);

INSERT INTO learning_path_category (path_id, category_id, sort_order)
SELECT 1, c.id, c.sort_order FROM course_category c
WHERE c.code IN ('backend', 'middleware', 'api', 'interview', 'ops');

INSERT INTO learning_path_category (path_id, category_id, sort_order)
SELECT 2, c.id, c.sort_order FROM course_category c
WHERE c.code IN ('frontend', 'api', 'testing');

INSERT INTO learning_path_category (path_id, category_id, sort_order)
SELECT 3, c.id, c.sort_order FROM course_category c
WHERE c.code IN ('backend', 'middleware', 'api', 'ai', 'ops');

INSERT INTO learning_path_category (path_id, category_id, sort_order)
SELECT 4, c.id, c.sort_order FROM course_category c
WHERE c.code IN ('backend', 'api');

INSERT INTO learning_path_category (path_id, category_id, sort_order)
SELECT 5, c.id, c.sort_order FROM course_category c
WHERE c.code IN ('ai', 'backend', 'api');
