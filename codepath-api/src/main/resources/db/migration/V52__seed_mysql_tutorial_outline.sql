-- MySQL 教程大纲补全：8 章 36 节（新增 30 节），按主流教程目录组织
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有的 6 节课时保留 id 与 slug 不变，只调整所属章节与排序

-- —— 1. 复用既有章节：改名并重排 ——
UPDATE chapter SET title = '数据增删改查'
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '表与查询';

UPDATE chapter SET title = '查询进阶'
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '关联与事务';

UPDATE chapter SET title = '安全与工具'
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '账号与运维';

-- —— 2. 章节：补齐 8 章并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '运行与连接', 1 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '运行与连接');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '运行与连接' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '库与表结构', 2 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '库与表结构');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '库与表结构' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数据增删改查', 3 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数据增删改查');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '数据增删改查' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '查询进阶', 4 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '查询进阶');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '查询进阶' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '函数与运算符', 5 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '函数与运算符');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '函数与运算符' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '事务与索引', 6 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '事务与索引');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '事务与索引' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '表维护与数据搬运', 7 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '表维护与数据搬运');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '表维护与数据搬运' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '安全与工具', 8 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '安全与工具');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics') AND title = '安全与工具' AND sort_order <> 8;

-- —— 3. 新增课时 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-cli-manage', 'MySQL 管理与服务运维', 1,
       'https://dev.mysql.com/doc/refman/8.0/en/server-management.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运行与连接'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-cli-manage');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-connect', '客户端连接与连接串', 2,
       'https://dev.mysql.com/doc/refman/8.0/en/connecting.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运行与连接'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-connect');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-db-create', '创建数据库', 1,
       'https://dev.mysql.com/doc/refman/8.0/en/create-database.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '库与表结构'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-db-create');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-db-drop', '删除数据库与危险操作防护', 2,
       'https://dev.mysql.com/doc/refman/8.0/en/drop-database.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '库与表结构'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-db-drop');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-db-use', '选择数据库与跨库访问', 3,
       'https://dev.mysql.com/doc/refman/8.0/en/use.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '库与表结构'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-db-use');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-data-types', '数据类型与选型', 4,
       'https://dev.mysql.com/doc/refman/8.0/en/data-types.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '库与表结构'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-data-types');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-table-drop', '删除数据表与 TRUNCATE', 6,
       'https://dev.mysql.com/doc/refman/8.0/en/drop-table.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '库与表结构'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-table-drop');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-alter', 'ALTER 改表与在线 DDL', 7,
       'https://dev.mysql.com/doc/refman/8.0/en/alter-table.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '库与表结构'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-alter');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-insert', '插入数据与批量写入', 1,
       'https://dev.mysql.com/doc/refman/8.0/en/insert.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据增删改查'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-insert');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-where', 'WHERE 子句与条件写法', 3,
       'https://dev.mysql.com/doc/refman/8.0/en/where-optimization.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据增删改查'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-where');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-update', 'UPDATE 更新与安全边界', 4,
       'https://dev.mysql.com/doc/refman/8.0/en/update.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据增删改查'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-update');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-delete', 'DELETE 与分批清理', 5,
       'https://dev.mysql.com/doc/refman/8.0/en/delete.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据增删改查'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-delete');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-like', 'LIKE 模糊匹配与前缀索引', 1,
       'https://dev.mysql.com/doc/refman/8.0/en/string-comparison-functions.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询进阶'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-like');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-union', 'UNION 与去重代价', 2,
       'https://dev.mysql.com/doc/refman/8.0/en/union.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询进阶'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-union');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-order-by', 'ORDER BY 与排序性能', 3,
       'https://dev.mysql.com/doc/refman/8.0/en/order-by-optimization.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询进阶'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-order-by');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-group-by', '分组、HAVING 与 ONLY_FULL_GROUP_BY', 4,
       'https://dev.mysql.com/doc/refman/8.0/en/group-by-handling.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询进阶'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-group-by');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-null', 'NULL 值与三值逻辑', 6,
       'https://dev.mysql.com/doc/refman/8.0/en/problems-with-null.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询进阶'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-null');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-regexp', 'REGEXP 正则匹配', 7,
       'https://dev.mysql.com/doc/refman/8.0/en/regexp.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询进阶'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-regexp');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-functions', '内置函数速查', 1,
       'https://dev.mysql.com/doc/refman/8.0/en/built-in-function-reference.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与运算符'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-functions');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-operators', '运算符与优先级', 2,
       'https://dev.mysql.com/doc/refman/8.0/en/non-typed-operators.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与运算符'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-operators');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-index-basics', '索引基础与使用时机', 2,
       'https://dev.mysql.com/doc/refman/8.0/en/optimization-indexes.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '事务与索引'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-index-basics');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-temp-table', '临时表与中间结果', 1,
       'https://dev.mysql.com/doc/refman/8.0/en/create-temporary-table.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表维护与数据搬运'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-temp-table');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-table-copy', '复制表结构与数据', 2,
       'https://dev.mysql.com/doc/refman/8.0/en/create-table-select.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表维护与数据搬运'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-table-copy');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-metadata', '元数据与表空间查询', 3,
       'https://dev.mysql.com/doc/refman/8.0/en/information-schema.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表维护与数据搬运'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-metadata');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-sequence', '自增、序列与分布式 ID', 4,
       'https://dev.mysql.com/doc/refman/8.0/en/example-auto-increment.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表维护与数据搬运'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-sequence');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-duplicate-rows', '处理重复数据', 5,
       'https://dev.mysql.com/doc/refman/8.0/en/delete.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表维护与数据搬运'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-duplicate-rows');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-import', '数据导入与校验', 7,
       'https://dev.mysql.com/doc/refman/8.0/en/load-data.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表维护与数据搬运'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-import');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-sql-injection', 'SQL 注入与防护', 1,
       'https://dev.mysql.com/doc/refman/8.0/en/security.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '安全与工具'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-sql-injection');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-command-cheatsheet', '命令与语句速查', 3,
       'https://dev.mysql.com/doc/refman/8.0/en/client-programs.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '安全与工具'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-command-cheatsheet');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-quiz', '自测：MySQL 高频考点', 4,
       'https://dev.mysql.com/doc/refman/8.0/en/optimization.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '安全与工具'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-quiz');

-- —— 4. 既有课时重新定位到新章节 ——
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'mysql-database-basics' AND ch.title = '库与表结构'), sort_order = 5
WHERE slug = 'mysql-table-design' AND course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'mysql-database-basics' AND ch.title = '数据增删改查'), sort_order = 2
WHERE slug = 'mysql-select-basics' AND course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'mysql-database-basics' AND ch.title = '查询进阶'), sort_order = 5
WHERE slug = 'mysql-join-aggregate' AND course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'mysql-database-basics' AND ch.title = '事务与索引'), sort_order = 1
WHERE slug = 'mysql-transaction' AND course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'mysql-database-basics' AND ch.title = '安全与工具'), sort_order = 2
WHERE slug = 'mysql-user-grant' AND course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'mysql-database-basics' AND ch.title = '表维护与数据搬运'), sort_order = 6
WHERE slug = 'mysql-backup-export' AND course_id = (SELECT id FROM course WHERE slug = 'mysql-database-basics');

-- —— 5. 章节内容块 ——
-- 运行与连接 / MySQL 管理与服务运维
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'MySQL 的管理面分三层：服务进程（mysqld）、配置文件（my.cnf / my.ini）、客户端工具（mysql、mysqladmin、mysqldump）。日常最常做的是看服务状态、改参数、翻错误日志。参数分两种生效方式：动态生效的用 SET GLOBAL，重启就丢；缓冲区大小这类必须写进配置文件再重启。', NULL
FROM lesson l WHERE l.slug = 'mysql-cli-manage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '服务、连接与参数',
       '# 服务状态与启停（systemd）
systemctl status mysqld
systemctl restart mysqld

# 登录：-p 后面不要紧跟密码，回车再输
mysql -u root -p -h 127.0.0.1 -P 3306

# 运行期参数：动态生效，重启失效
mysql -u root -p -e "SET GLOBAL max_connections = 500;"
mysql -u root -p -e "SHOW VARIABLES LIKE ''max_conn%'';"

# 要长期生效就写进配置文件，再重启
# /etc/my.cnf
', NULL
FROM lesson l WHERE l.slug = 'mysql-cli-manage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '两个容易踩的点',
       'SET GLOBAL 只对新建立的连接生效，当前连接要 SET SESSION 或重连才看得到；innodb_buffer_pool_size 这类只能改配置文件并重启。生产上改参数前先 SHOW VARIABLES 确认现值，别凭记忆，同名参数在 5.7 与 8.0 的默认值经常不一样。', NULL
FROM lesson l WHERE l.slug = 'mysql-cli-manage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 运行与连接 / 客户端连接与连接串
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '一次连接由五段构成：协议（TCP 或 unix socket）、主机与端口、账号密码、默认库、连接字符集。应用侧的连接串最容易被忽略的是字符集与超时：不声明 utf8mb4 就会在 emoji 上报错；不设 connectTimeout，数据库抖动时业务线程会挂死在建连上。', NULL
FROM lesson l WHERE l.slug = 'mysql-connect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', 'TCP 与 socket 两种连接',
       '# 命令行：走 TCP 与走本地 socket
mysql -h 127.0.0.1 -P 3306 -u app -p shop
mysql -S /var/run/mysqld/mysqld.sock -u app -p shop

# 应用连接串要把字符集、时区、超时都写全（JDBC 示例）
# jdbc:mysql://127.0.0.1:3306/shop?characterEncoding=utf8mb4
#   &serverTimezone=Asia/Shanghai&connectTimeout=3000&socketTimeout=10000

# 看当前是谁、从哪来、默认库
SELECT USER(), CURRENT_USER(), @@hostname, DATABASE();
SHOW PROCESSLIST;
', NULL
FROM lesson l WHERE l.slug = 'mysql-connect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '连接数打满先查泄漏',
       'SHOW PROCESSLIST 里大量 Sleep 且 Time 很大，说明应用拿了连接没还（或忘了关），要修代码而不是把 max_connections 调到几千。另外 JDBC 的 serverTimezone 不写，8.0 驱动会直接抛「The server time zone value is unrecognized」。', NULL
FROM lesson l WHERE l.slug = 'mysql-connect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 库与表结构 / 创建数据库
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'CREATE DATABASE 真正需要显式指定的只有两件事：字符集与排序规则。MySQL 8.0 默认 utf8mb4 / utf8mb4_0900_ai_ci，5.7 默认 latin1，跨版本迁移时不写就等于把中文交给运气。', NULL
FROM lesson l WHERE l.slug = 'mysql-db-create'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '建库与核对',
       '-- 显式声明字符集与排序规则，避免跟随服务器默认值
CREATE DATABASE IF NOT EXISTS shop
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

-- 核对建库语句与服务器默认值
SHOW CREATE DATABASE shop;
SELECT @@character_set_server, @@collation_server;
', NULL
FROM lesson l WHERE l.slug = 'mysql-db-create'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'utf8 不是 utf8mb4',
       'MySQL 的 utf8 最多 3 字节，存不下 emoji 与部分生僻字，官方已标记为废弃；建库建表一律 utf8mb4。排序规则 8.0 用 _0900_ai_ci、5.7 用 _unicode_ci，混用会导致跨库 JOIN 报「Illegal mix of collations」。', NULL
FROM lesson l WHERE l.slug = 'mysql-db-create'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 库与表结构 / 删除数据库与危险操作防护
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'DROP DATABASE 删掉的是整个 schema，连表、视图、存储过程与权限记录一起没，且不进任何回收站。生产上正确的护栏不是「小心一点」，而是权限层禁止 DROP、用改名代替删除、并要求备份可验证。', NULL
FROM lesson l WHERE l.slug = 'mysql-db-drop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '删除与隔离',
       '-- 危险：库和里面所有对象一起消失，无法回滚
DROP DATABASE IF EXISTS shop_bak;

-- 更稳的做法：先摘流量、确认无写入，再改名隔离观察
RENAME TABLE shop_old.orders TO shop_old.orders_20261130;
-- 观察若干天后再删库
DROP DATABASE shop_old;
', NULL
FROM lesson l WHERE l.slug = 'mysql-db-drop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '删库前的三件事',
       '先确认有没有从库在复制、binlog 能否恢复到删除前、备份是否真的能恢复（没演练过的备份不算备份）。DROP 属于 DDL，只能靠备份恢复到新实例，别指望 flashback 工具——它们通常只处理 DML。', NULL
FROM lesson l WHERE l.slug = 'mysql-db-drop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 库与表结构 / 选择数据库与跨库访问
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'USE 只改当前会话的默认库，不影响连接本身，也不影响其他会话。跨库访问用「库名.表名」全限定写法，分库之后做数据校对、灰度迁移时几乎天天要用。', NULL
FROM lesson l WHERE l.slug = 'mysql-db-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '切库与跨库 JOIN',
       'USE shop;
SELECT DATABASE();          -- 当前默认库，没选过返回 NULL

-- 跨库 JOIN：两边都写全限定名
SELECT o.id, u.nick
FROM shop.orders o
JOIN user_center.users u ON u.id = o.user_id
WHERE o.created_at >= ''2026-11-01'';
', NULL
FROM lesson l WHERE l.slug = 'mysql-db-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别依赖当前库',
       '排查事故时「本来只想看测试库，结果 DELETE 打到了生产」，根源就是脚本里 USE 之后没切回来。所有脚本与 SQL 审核规则都要求写全限定表名，不要在交互式窗口里长期停在某个库上做写操作。', NULL
FROM lesson l WHERE l.slug = 'mysql-db-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 库与表结构 / 数据类型与选型
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '选型三原则：范围够用就好、能定长不定长（长度按真实上限给）、金额绝不用浮点。整数按范围选 TINYINT / SMALLINT / INT / BIGINT；字符串区分 CHAR 与 VARCHAR；时间在 DATETIME（不带时区）与 TIMESTAMP（带时区、2038 上限）之间选；金额用 DECIMAL 或以「分」为单位的整数。', NULL
FROM lesson l WHERE l.slug = 'mysql-data-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常用类型对照',
       '| 类型 | 字节 | 适用 | 注意 |
| --- | --- | --- | --- |
| TINYINT | 1 | 状态、布尔 | 别用 ENUM 存会变的值 |
| INT UNSIGNED | 4 | 自增主键 | 上限约 42 亿 |
| BIGINT | 8 | 雪花 ID、时间戳 | 分布式 ID 必须 |
| DECIMAL(12,2) | 变长 | 金额 | 精确，不用 DOUBLE |
| DATETIME | 5 | 业务时间 | 不带时区，跨时区要换算 |
| TIMESTAMP | 4 | 创建/更新时间 | 2038 溢出，随时区变 |
| VARCHAR(64) | 变长 | 名称、标题 | 按实际上限，不要一律 255 |
', NULL
FROM lesson l WHERE l.slug = 'mysql-data-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'VARCHAR(255) 不是安全牌',
       'utf8mb4 下 255 字符的前缀索引就可能顶到 3072 字节上限；更隐蔽的是排序与临时表会按最大长度评估，容易落到磁盘临时表。名称给 64、标题给 128 通常足够；超长正文才用 TEXT，且不要把 TEXT 放进联合索引。', NULL
FROM lesson l WHERE l.slug = 'mysql-data-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 库与表结构 / 删除数据表与 TRUNCATE
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '删数据有三档，语义完全不同：DELETE 逐行删（可回滚、会触发触发器、慢）；TRUNCATE 清空并重建表（DDL、隐式提交、快）；DROP 连结构一起删。选错档位是线上事故的高发点。', NULL
FROM lesson l WHERE l.slug = 'mysql-table-drop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '三档删法',
       '-- 1) 只删部分数据：可回滚，慢，写大量 binlog
DELETE FROM order_log WHERE created_at < ''2026-01-01'';

-- 2) 清空整表：DDL，隐式提交，不可回滚，自增归零
TRUNCATE TABLE order_log;

-- 3) 结构一起删（先备份）
DROP TABLE IF EXISTS order_log_bak;
', NULL
FROM lesson l WHERE l.slug = 'mysql-table-drop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '事务里混用会被一起提交',
       'TRUNCATE 会隐式提交当前事务，事务里先 DELETE 再 TRUNCATE，前面的 DELETE 就回滚不掉了。另外 TRUNCATE 遇到外键引用会直接失败，DROP 则会连带约束，动手前先 SHOW CREATE TABLE 看清外键。', NULL
FROM lesson l WHERE l.slug = 'mysql-table-drop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 库与表结构 / ALTER 改表与在线 DDL
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ALTER TABLE 用来改列、加索引、换引擎。MySQL 8.0 有三种执行算法：INSTANT（只改元数据，秒级）、INPLACE（原地重建索引，不阻塞读写）、COPY（整表重建，代价最大）。加列到末尾、改默认值可以 INSTANT；改列类型、改字符集通常只能 COPY。', NULL
FROM lesson l WHERE l.slug = 'mysql-alter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '三种算法与显式声明',
       '-- 加列：8.0 走 INSTANT，只改元数据
ALTER TABLE orders ADD COLUMN channel VARCHAR(32) NOT NULL DEFAULT ''web'',
  ALGORITHM = INSTANT;

-- 加索引：INPLACE，不阻塞读写但吃 IO
ALTER TABLE orders ADD INDEX idx_user_created (user_id, created_at),
  ALGORITHM = INPLACE, LOCK = NONE;

-- 改列类型：多半 COPY，千万级表要评估窗口
ALTER TABLE orders MODIFY COLUMN remark VARCHAR(500) NOT NULL DEFAULT '''';
', NULL
FROM lesson l WHERE l.slug = 'mysql-alter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '先看能不能 INSTANT',
       '执行时如果报「ALGORITHM=INPLACE is not supported」，说明这次只能 COPY，强写算法反而直接失败。大表改结构前先在从库或影子表上演练，量级过千万就直接上 gh-ost / pt-osc，别在生产窗口赌。', NULL
FROM lesson l WHERE l.slug = 'mysql-alter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 数据增删改查 / 插入数据与批量写入
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单行 INSERT 适合低频写；批量写用多值 INSERT 或 INSERT ... SELECT，把 N 次网络往返压成 1 次。冲突处理有两种常见写法：ON DUPLICATE KEY UPDATE 改成更新，INSERT IGNORE 直接跳过，两者语义差别很大。', NULL
FROM lesson l WHERE l.slug = 'mysql-insert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '批量与冲突处理',
       'INSERT INTO users (id, nick, email, created_at)
VALUES (1, ''ada'', ''ada@example.com'', NOW()),
       (2, ''linus'', ''linus@example.com'', NOW());

-- 唯一键冲突时改为更新（冲突也会消耗自增 id）
INSERT INTO users (email, nick) VALUES (''ada@example.com'', ''Ada L'')
ON DUPLICATE KEY UPDATE nick = VALUES(nick), updated_at = NOW();

-- 明确忽略冲突（会吞掉其它数据错误，慎用）
INSERT IGNORE INTO users (email, nick) VALUES (''ada@example.com'', ''dup'');
', NULL
FROM lesson l WHERE l.slug = 'mysql-insert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '批量大小与 id 空洞',
       '单条批量语句控制在 500 到 1000 行：太大触发 max_allowed_packet，太小则浪费往返。ON DUPLICATE KEY UPDATE 在冲突时同样消耗自增 id 且不回收，高并发下 id 会稀疏，业务不要依赖 id 连续。', NULL
FROM lesson l WHERE l.slug = 'mysql-insert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 数据增删改查 / WHERE 子句与条件写法
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'WHERE 决定扫描范围，是性能的第一道闸门。可用的写法包括比较（=、<>、>）、范围（BETWEEN）、集合（IN）、空值（IS NULL）、逻辑（AND / OR / NOT）与子查询。写法上要遵守一条：不要在列上套函数或做运算。', NULL
FROM lesson l WHERE l.slug = 'mysql-where'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '组合条件',
       'SELECT id, status, amount FROM orders
WHERE status IN (''PAID'', ''SHIPPED'')
  AND amount BETWEEN 100 AND 5000
  AND created_at >= ''2026-11-01 00:00:00''
  AND refund_id IS NULL
  AND (channel = ''web'' OR channel = ''app'')
ORDER BY created_at DESC
LIMIT 20;
', NULL
FROM lesson l WHERE l.slug = 'mysql-where'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '两个必踩的坑',
       'NOT IN 的子查询里只要有 NULL，整个条件就恒为空集，改写成 NOT EXISTS。另一类是隐式失效：DATE(created_at) = 20261101、amount + 0 > 100 都让索引报废，要改写成范围条件。', NULL
FROM lesson l WHERE l.slug = 'mysql-where'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 数据增删改查 / UPDATE 更新与安全边界
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'UPDATE 的事故集中在两处：忘写 WHERE 变成全表更新；多表关联更新没写清 SET 归属。稳妥流程是先 SELECT 出影响范围与行数，再在事务里执行，并给语句加 LIMIT 兜底。', NULL
FROM lesson l WHERE l.slug = 'mysql-update'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '先确认范围再更新',
       '-- 先看范围
SELECT COUNT(*) FROM orders WHERE status = ''PAID'' AND created_at < ''2026-06-01'';

-- 再更新，用 LIMIT 防止一次扫太多
UPDATE orders
SET status = ''CLOSED'', closed_at = NOW()
WHERE status = ''PAID'' AND created_at < ''2026-06-01''
LIMIT 1000;

-- 关联更新：SET 要写清是哪张表的列
UPDATE orders o JOIN users u ON u.id = o.user_id
SET o.level = u.level
WHERE u.level > 0;
', NULL
FROM lesson l WHERE l.slug = 'mysql-update'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'LIMIT 的副作用',
       '加了 LIMIT 意味着可能只更新了一部分，重试前必须能判断「哪些已处理」，通常靠时间窗口或状态位推进。更靠前的护栏是权限与 SQL 审核：直接禁止无 WHERE 的 UPDATE，比事后回滚便宜得多。', NULL
FROM lesson l WHERE l.slug = 'mysql-update'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 数据增删改查 / DELETE 与分批清理
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '大表清理不要用一条 DELETE 删几百万行：长事务、巨大 undo、从库延迟、binlog 暴涨会同时发生。正确做法是按主键或时间窗口分批删，每批 500 到 2000 行，批间留一点间隔让从库追上。', NULL
FROM lesson l WHERE l.slug = 'mysql-delete'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '分批推进',
       '-- 每批只删一小段，ORDER BY id 保证推进方向稳定
DELETE FROM login_log
WHERE created_at < ''2026-01-01''
ORDER BY id
LIMIT 1000;

-- 脚本层循环执行，直到影响行数为 0，批间 sleep 100ms
-- 保留结构、只需清空时改用 TRUNCATE
', NULL
FROM lesson l WHERE l.slug = 'mysql-delete'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '删了不会变小',
       'DELETE 只把页标记为可复用，表文件不会缩小；要回收空间得 OPTIMIZE TABLE（等于重建表，锁与 IO 都重），或者改用分区表按分区 DROP。删完看一眼 SHOW ENGINE INNODB STATUS 的历史链表长度，判断 undo 压力。', NULL
FROM lesson l WHERE l.slug = 'mysql-delete'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 查询进阶 / LIKE 模糊匹配与前缀索引
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'LIKE 只有在前缀确定时才能用索引：LIKE 后跟固定开头可以走索引范围扫描，前导通配符只能全表扫。真正的关键词检索应该用 FULLTEXT 或外部搜索引擎，靠 LIKE 硬扛是最常见的性能债。', NULL
FROM lesson l WHERE l.slug = 'mysql-like'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '能走与不能走索引的写法',
       '-- 走索引：前缀确定
SELECT id, title FROM articles WHERE title LIKE ''MySQL%'';

-- 不走索引：前导通配符
SELECT id FROM articles WHERE title LIKE ''%索引%'';

-- 全文索引（中文需要 ngram 解析器）
ALTER TABLE articles ADD FULLTEXT INDEX ft_title (title) WITH PARSER ngram;
SELECT id, MATCH(title) AGAINST(''索引优化'' IN BOOLEAN MODE) AS score
FROM articles WHERE MATCH(title) AGAINST(''索引优化'' IN BOOLEAN MODE);
', NULL
FROM lesson l WHERE l.slug = 'mysql-like'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '转义与大小写',
       '要查字符串里真的百分号，用 ESCAPE 指定转义符，例如 LIKE ''100!%'' ESCAPE ''!''，比反斜杠可读得多。大小写由排序规则决定：_ci 不区分、_cs 与 _bin 区分，换成 _bin 后同一句查询结果可能完全不同。', NULL
FROM lesson l WHERE l.slug = 'mysql-like'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 查询进阶 / UNION 与去重代价
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'UNION 合并两个结果集并去重，代价是临时表加隐式排序；UNION ALL 只拼接不去重，通常快一个量级。业务允许重复时一律写 UNION ALL，别让优化器替你做没必要的去重。', NULL
FROM lesson l WHERE l.slug = 'mysql-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '合并订单与退款流水',
       'SELECT id, ''order'' AS src FROM orders WHERE created_at >= ''2026-11-01''
UNION ALL
SELECT id, ''refund'' AS src FROM refunds WHERE created_at >= ''2026-11-01''
ORDER BY id DESC
LIMIT 50;
', NULL
FROM lesson l WHERE l.slug = 'mysql-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '列类型由第一段决定',
       '两段 SELECT 的列数必须一致，类型却由第一段推断：第一段是 INT、第二段是 VARCHAR 时会做隐式转换，排序与比较都会错位。需要去重时写清 UNION DISTINCT，让读代码的人知道这里有去重开销。', NULL
FROM lesson l WHERE l.slug = 'mysql-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 查询进阶 / ORDER BY 与排序性能
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '排序只有两条路：按索引顺序读出来（无排序动作），或者 filesort（内存或磁盘排）。要让 ORDER BY 走索引，排序列必须接在 WHERE 等值列后面，组成同一个索引的最左前缀。', NULL
FROM lesson l WHERE l.slug = 'mysql-order-by'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '走索引的排序',
       '-- idx_user_created(user_id, created_at)：等值列 + 排序列刚好衔接
SELECT id, amount FROM orders
WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;

-- 排序方向不一致会让普通索引失效（8.0 可建降序索引对齐）
SELECT id FROM orders ORDER BY user_id ASC, created_at DESC;

-- 看是否出现 Using filesort
EXPLAIN SELECT id FROM orders WHERE status = ''PAID'' ORDER BY amount DESC;
', NULL
FROM lesson l WHERE l.slug = 'mysql-order-by'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'filesort 不等于慢',
       '小结果集在内存里排序很快，只有「Using temporary + Using filesort」同时出现且行数大时才值得优化。ORDER BY RAND() 是全表随机排序，几十万行就能拖垮实例，抽签需求改成「随机起点 + 范围取」。', NULL
FROM lesson l WHERE l.slug = 'mysql-order-by'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 查询进阶 / 分组、HAVING 与 ONLY_FULL_GROUP_BY
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'GROUP BY 按列分组后做聚合（COUNT / SUM / AVG / MAX / MIN）；WHERE 过滤分组前的行，HAVING 过滤分组后的结果。8.0 默认开启 ONLY_FULL_GROUP_BY，SELECT 里出现的非聚合列必须在 GROUP BY 中，否则直接报错。', NULL
FROM lesson l WHERE l.slug = 'mysql-group-by'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '按用户汇总消费',
       'SELECT user_id,
       COUNT(*) AS order_cnt,
       SUM(amount) AS total,
       MAX(created_at) AS last_order
FROM orders
WHERE created_at >= ''2026-01-01''
GROUP BY user_id
HAVING SUM(amount) > 10000
ORDER BY total DESC
LIMIT 20;
', NULL
FROM lesson l WHERE l.slug = 'mysql-group-by'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'COUNT 的三种语义',
       'COUNT(*) 数行、COUNT(col) 跳过 NULL、COUNT(DISTINCT col) 去重，报表口径出错多半混用了这三者。「每组取最新一行」不要用 GROUP BY 加随意选列，改用窗口函数 ROW_NUMBER() 才稳定。', NULL
FROM lesson l WHERE l.slug = 'mysql-group-by'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 查询进阶 / NULL 值与三值逻辑
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'NULL 表示「未知」，任何与 NULL 的比较都返回 UNKNOWN，所以 = NULL 永远不成立，必须用 IS NULL / IS NOT NULL。聚合会跳过 NULL，这正是 COUNT(col) 与 COUNT(*) 结果不同的原因。', NULL
FROM lesson l WHERE l.slug = 'mysql-null'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', 'NULL 的正确写法',
       '-- 错：永远返回空集
SELECT id FROM users WHERE phone = NULL;

-- 对
SELECT id FROM users WHERE phone IS NULL;
SELECT id FROM users WHERE phone IS NOT NULL;

-- NULL 参与运算还是 NULL，用 COALESCE 兜底
SELECT id, COALESCE(phone, ''未填写'') AS phone FROM users;

-- 唯一索引允许多个 NULL 并存
ALTER TABLE users ADD UNIQUE INDEX uk_phone (phone);
', NULL
FROM lesson l WHERE l.slug = 'mysql-null'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '唯一索引的漏网之鱼',
       '唯一索引不做 NULL 约束：多行 phone 为 NULL 都能插入成功，所以「手机号唯一」在允许 NULL 时是假的。另一处是排序：MySQL 认为 NULL 最小，DESC 会把 NULL 排到最后，需要置顶时写 ORDER BY phone IS NULL, phone。', NULL
FROM lesson l WHERE l.slug = 'mysql-null'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 查询进阶 / REGEXP 正则匹配
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'MySQL 8.0 的正则基于 ICU 库，提供 REGEXP_LIKE / REGEXP_REPLACE / REGEXP_SUBSTR 等函数，也支持 REGEXP 运算符做布尔判断。和 LIKE 一样，正则条件无法走索引，只适合已经被其它条件收窄过的小结果集。', NULL
FROM lesson l WHERE l.slug = 'mysql-regexp'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '匹配、提取与替换',
       'SELECT id, email FROM users
WHERE email REGEXP ''^[a-z0-9._%+-]+@example[.](com|cn)$'';

-- 函数式写法，可指定大小写敏感
SELECT REGEXP_LIKE(''Ada@Example.com'', ''^ada'', ''i'') AS hit;

-- 提取与替换
SELECT REGEXP_SUBSTR(''order-20261130-42'', ''[0-9]{8}'') AS d,
       REGEXP_REPLACE(''a  b   c'', '' +'', '' '') AS compact;
', NULL
FROM lesson l WHERE l.slug = 'mysql-regexp'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别在大表上用正则',
       '优化器无法把正则下推到索引，等于逐行匹配，十万行以上就该考虑写入时冗余一个清洗字段并建索引。大小写默认跟随排序规则，要精确控制就显式传第三个参数（i 不敏感、c 敏感）。', NULL
FROM lesson l WHERE l.slug = 'mysql-regexp'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 函数与运算符 / 内置函数速查
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '常用函数分五类：字符串（CONCAT、SUBSTRING、LOCATE、TRIM）、数值（ROUND、CEIL、MOD）、日期（NOW、DATE_FORMAT、DATE_ADD、DATEDIFF）、类型转换（CAST、CONVERT）、以及聚合与窗口函数。把函数套在 WHERE 的列上会导致索引失效，这是最常见的性能反模式。', NULL
FROM lesson l WHERE l.slug = 'mysql-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '常用函数与窗口函数',
       'SELECT CONCAT_WS(''-'', ''2026'', ''11'', ''30'') AS d,
       DATE_FORMAT(NOW(), ''%Y-%m-%d %H:%i'') AS now_str,
       DATEDIFF(''2026-12-01'', ''2026-11-30'') AS days,
       ROUND(19.987, 2) AS r,
       CAST(''42'' AS SIGNED) AS n;

-- 每组取最新一条
SELECT * FROM (
  SELECT id, user_id, amount,
         ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY created_at DESC) AS rn
  FROM orders
) t WHERE rn = 1;
', NULL
FROM lesson l WHERE l.slug = 'mysql-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '时区与类型陷阱',
       'NOW() 受 time_zone 影响，DATETIME 不带时区、TIMESTAMP 会按会话时区转换，跨时区服务要统一连接时区并在应用层换算。另外字符串列与数字比较会隐式转换，WHERE phone = 13800138000 命中不了 varchar 索引，参数类型要和列类型一致。', NULL
FROM lesson l WHERE l.slug = 'mysql-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 函数与运算符 / 运算符与优先级
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '运算符分五组：算术、比较、逻辑、位运算与赋值。真正需要小心的是优先级（AND 高于 OR）和 NULL 安全等值运算符 <=>，后者让「两边都可能是 NULL」的比较也能返回确定结果。', NULL
FROM lesson l WHERE l.slug = 'mysql-operators'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '常见运算符',
       'SELECT 1 = NULL AS r1,        -- NULL，不是 0
       1 <=> NULL AS r2,      -- 0，NULL 安全
       NULL <=> NULL AS r3,   -- 1
       7 DIV 2 AS d, 7 MOD 2 AS m,
       5 & 3 AS bit_and, 5 | 3 AS bit_or;

-- 混合 AND / OR 一定加括号
SELECT id FROM orders
WHERE (status = ''PAID'' OR status = ''SHIPPED'') AND amount > 100;
', NULL
FROM lesson l WHERE l.slug = 'mysql-operators'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '两个反直觉的结果',
       '/ 永远返回小数（5 / 2 = 2.5000），要整除用 DIV。字符串与数字比较会做隐式转换，''abc'' = 0 竟然成立，这也正是「弱类型 + 拼接 SQL」最危险的地方：判断相等时确保两边类型一致。', NULL
FROM lesson l WHERE l.slug = 'mysql-operators'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 事务与索引 / 索引基础与使用时机
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'InnoDB 的索引是 B+ 树：主键是聚簇索引，叶子节点存整行；二级索引的叶子存主键值，所以查二级索引里没有的列要「回表」再查一次主键。建不建索引看两点：列的选择性（区分度）与真实查询模式，不是「字段多就多建」。', NULL
FROM lesson l WHERE l.slug = 'mysql-index-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '单列、联合与覆盖索引',
       '-- 高选择性列：单列索引
ALTER TABLE orders ADD INDEX idx_order_no (order_no);

-- 组合查询：联合索引，注意最左前缀
ALTER TABLE orders ADD INDEX idx_user_status_created (user_id, status, created_at);

-- 覆盖索引：查询列都在索引里，免回表
EXPLAIN SELECT user_id, status FROM orders WHERE user_id = 42;
-- Extra 出现 Using index 即覆盖
', NULL
FROM lesson l WHERE l.slug = 'mysql-index-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '索引的隐性成本',
       '每个二级索引都要在写入时维护，十个索引能让插入慢近一倍。区分度低于 10% 的列（性别、状态）单独建索引几乎没用，放进联合索引的非首列才有价值；长期没被用到的索引用 sys.schema_unused_indexes 找出来删掉。', NULL
FROM lesson l WHERE l.slug = 'mysql-index-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 表维护与数据搬运 / 临时表与中间结果
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'CREATE TEMPORARY TABLE 建的临时表只对当前会话可见，会话结束自动删除；若与普通表同名，临时表会遮蔽普通表。它适合拆分复杂报表与中间结果集，但不要拿来做业务表。', NULL
FROM lesson l WHERE l.slug = 'mysql-temp-table'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '用临时表拆报表',
       'CREATE TEMPORARY TABLE tmp_top_user (
  user_id BIGINT PRIMARY KEY,
  total DECIMAL(12,2)
) ENGINE = InnoDB;

INSERT INTO tmp_top_user
SELECT user_id, SUM(amount) FROM orders GROUP BY user_id;

SELECT t.user_id, u.nick, t.total
FROM tmp_top_user t JOIN users u ON u.id = t.user_id
ORDER BY t.total DESC LIMIT 10;

DROP TEMPORARY TABLE IF EXISTS tmp_top_user;
', NULL
FROM lesson l WHERE l.slug = 'mysql-temp-table'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '连接池里务必显式 DROP',
       '临时表超过 tmp_table_size 就落磁盘，大结果集照样打满 IO；MEMORY 引擎虽快但不支持 TEXT / BLOB，且重启即失。连接池复用连接时，上一条业务残留的临时表会遮蔽真实表，必须显式 DROP TEMPORARY TABLE。', NULL
FROM lesson l WHERE l.slug = 'mysql-temp-table'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 表维护与数据搬运 / 复制表结构与数据
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '复制表有三种粒度：只复制结构（CREATE TABLE ... LIKE）、结构加数据（CREATE TABLE ... AS SELECT）、只往已有表灌数据（INSERT ... SELECT）。三者对索引与约束的处理完全不同，用之前要清楚差别。', NULL
FROM lesson l WHERE l.slug = 'mysql-table-copy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '三种复制方式',
       '-- 只复制结构：索引与约束一起带过来，不含数据
CREATE TABLE orders_20261130 LIKE orders;

-- 结构与数据：不含索引，需要补建
CREATE TABLE orders_copy AS
SELECT * FROM orders WHERE created_at >= ''2026-11-01'';

-- 只灌数据到同构表
INSERT INTO orders_20261130
SELECT * FROM orders WHERE created_at < ''2026-12-01'';

-- 给 CTAS 出来的表补索引
ALTER TABLE orders_copy ADD PRIMARY KEY (id), ADD INDEX idx_user (user_id);
', NULL
FROM lesson l WHERE l.slug = 'mysql-table-copy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'CTAS 不复制主键',
       'CREATE TABLE AS SELECT 不会复制主键、自增属性与索引，复制出来的表没有主键，后续更新会全表扫。CREATE TABLE LIKE 会复制索引但不复制外键。跨实例搬数据用 mysqldump 或 LOAD DATA 比 CTAS 快得多。', NULL
FROM lesson l WHERE l.slug = 'mysql-table-copy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 表维护与数据搬运 / 元数据与表空间查询
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '元数据来自 information_schema（标准视图，看表结构、索引、容量）与 performance_schema（运行时指标，看锁等待、语句耗时）。8.0 内部换成了数据字典，但对外仍以这两个库呈现，排查问题的入口没变。', NULL
FROM lesson l WHERE l.slug = 'mysql-metadata'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '容量、索引与锁等待',
       '-- 各表容量（InnoDB 行数是估算值）
SELECT table_name, table_rows, data_length, index_length
FROM information_schema.tables WHERE table_schema = ''shop''
ORDER BY data_length DESC;

-- 索引清单
SELECT index_name, column_name, non_unique, seq_in_index
FROM information_schema.statistics
WHERE table_schema = ''shop'' AND table_name = ''orders''
ORDER BY index_name, seq_in_index;

-- 当前锁等待
SELECT * FROM performance_schema.data_lock_waits;
', NULL
FROM lesson l WHERE l.slug = 'mysql-metadata'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '行数是估算的',
       'table_rows 是采样估算，误差可能到 40%，要精确数字只能 COUNT(*)，而大表 COUNT(*) 本身就慢。统计口径建议用「近 7 天增量」或单独维护计数表；查元数据也别在高峰期扫全库，会占用表定义锁。', NULL
FROM lesson l WHERE l.slug = 'mysql-metadata'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 表维护与数据搬运 / 自增、序列与分布式 ID
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'MySQL 没有 Oracle 那种独立 SEQUENCE 对象，自增列就是最常用的序列。8.0 把自增计数持久化到 redo 日志，重启后不再回退；但事务回滚、唯一键冲突、批量插入失败依然会消耗号段。分库分表时自增就不够用了。', NULL
FROM lesson l WHERE l.slug = 'mysql-sequence'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '自增与号段模式',
       'CREATE TABLE ticket (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (id)
) ENGINE = InnoDB AUTO_INCREMENT = 1000;

-- 查看与调整起点（8.0 会持久化，重启不回退）
SELECT AUTO_INCREMENT FROM information_schema.tables
WHERE table_schema = ''shop'' AND table_name = ''ticket'';
ALTER TABLE ticket AUTO_INCREMENT = 5000;

-- 号段模式：一次取 1000 个号，在应用内分发
UPDATE id_segment SET max_id = max_id + 1000 WHERE biz = ''order'';
SELECT max_id FROM id_segment WHERE biz = ''order'';
', NULL
FROM lesson l WHERE l.slug = 'mysql-sequence'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别依赖连续性',
       '自增 ID 的连续只是错觉：回滚、冲突、批量截断都会留下空洞，任何用 ID 差值推算业务量的报表都是错的。对外暴露时自增 ID 还会泄露增长速度，通常换成雪花 ID 或加随机前缀。', NULL
FROM lesson l WHERE l.slug = 'mysql-sequence'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 表维护与数据搬运 / 处理重复数据
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '去重分三步：先用 GROUP BY ... HAVING 找出重复组，再定保留规则（最小 id 或最新时间），最后删多余行。删之前一定把待删数据备份成表，并把唯一索引补上，否则过两天重复数据还会回来。', NULL
FROM lesson l WHERE l.slug = 'mysql-duplicate-rows'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '查重、备份、删除、加约束',
       '-- 1) 找出重复
SELECT email, COUNT(*) c FROM users GROUP BY email HAVING c > 1;

-- 2) 把待删数据先落一份备份
CREATE TABLE users_dup_bak AS
SELECT * FROM users u
WHERE EXISTS (SELECT 1 FROM users u2 WHERE u2.email = u.email AND u2.id < u.id);

-- 3) 删除多余行，每组保留最小 id
DELETE u FROM users u
JOIN users u2 ON u2.email = u.email AND u2.id < u.id;

-- 4) 加唯一索引防复发
ALTER TABLE users ADD UNIQUE INDEX uk_email (email);
', NULL
FROM lesson l WHERE l.slug = 'mysql-duplicate-rows'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别用 NOT IN 删重',
       'MySQL 不允许在同一张表上一边查询一边删除（除非套一层派生表），而 NOT IN 遇到 NULL 会一行都不删或删光。更安全的判断是「同组里存在更小的 id」，也就是上面这种自连接写法。', NULL
FROM lesson l WHERE l.slug = 'mysql-duplicate-rows'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 表维护与数据搬运 / 数据导入与校验
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '导入有三条路：LOAD DATA INFILE（最快，服务端直接读文件）、mysqlimport（LOAD DATA 的命令行封装）、以及 source 执行 SQL 文件。速度之外要盯三件事：字符集、字段分隔符、导入后的行数与金额核对。', NULL
FROM lesson l WHERE l.slug = 'mysql-import'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', 'LOAD DATA 与核对',
       'LOAD DATA INFILE ''/var/lib/mysql-files/orders.csv''
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY '','' ENCLOSED BY ''"''
IGNORE 1 LINES
(id, user_id, amount, created_at);

SHOW WARNINGS;

-- 导入后核对条数与金额合计
SELECT COUNT(*), SUM(amount) FROM orders
WHERE created_at >= ''2026-11-01'';
', NULL
FROM lesson l WHERE l.slug = 'mysql-import'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '三个最常见的失败原因',
       '字符集不匹配（报 Incorrect string value）、secure_file_priv 限制了可读目录（报 running with --secure-file-priv）、严格模式下时间格式不合法被拒。导入前可临时 SET foreign_key_checks = 0，导入后再确认自增起点是否正常。', NULL
FROM lesson l WHERE l.slug = 'mysql-import'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 安全与工具 / SQL 注入与防护
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '注入的本质是「数据被解析成了代码」。防护只有一条根本原则：SQL 结构预先编译，参数只走占位符。字符串拼接以后再做过滤、转义都不可靠，因为你要考虑的不只是引号，还有编码、注释符与多语句。', NULL
FROM lesson l WHERE l.slug = 'mysql-sql-injection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '参数化与最小权限',
       '-- 危险：拼接，输入 x'' OR ''1''=''1 即可绕过
-- String sql = "SELECT * FROM users WHERE email = ''" + email + "''";

-- 正确：预编译 + 占位符（Java）
-- PreparedStatement ps = conn.prepareStatement(
--   "SELECT * FROM users WHERE email = ?");
-- ps.setString(1, email);

-- 正确：MyBatis 用 #{email} 占位，不用美元花括号拼接
-- SELECT * FROM users WHERE email = #{email}

-- 权限兜底：应用账号只给必要权限
CREATE USER ''app''@''%'' IDENTIFIED BY ''strong-pass'';
GRANT SELECT, INSERT, UPDATE ON shop.* TO ''app''@''%'';
', NULL
FROM lesson l WHERE l.slug = 'mysql-sql-injection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '三个「防了但没防住」',
       'ORDER BY 后拼列名（占位符不支持标识符，必须白名单校验）、LIKE 的百分号拼接（应写成 CONCAT 包住参数）、IN 列表用字符串拼（要按元素个数拼对应数量的 ?）。另外报错信息不要回显给前端，SQL 报错本身就是注入的探测入口。', NULL
FROM lesson l WHERE l.slug = 'mysql-sql-injection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 安全与工具 / 命令与语句速查
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '日常运维工具分两类：客户端程序（mysql、mysqladmin、mysqldump、mysqlbinlog）与管理 SQL 语句（SHOW、SET、KILL、ANALYZE）。遇到问题先按场景查这张表，比自己拼命令快得多。', NULL
FROM lesson l WHERE l.slug = 'mysql-command-cheatsheet'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常用命令对照',
       '| 场景 | 命令 |
| --- | --- |
| 登录 | mysql -h host -P 3306 -u user -p db |
| 看连接 | SHOW FULL PROCESSLIST; |
| 杀会话 | KILL <id>; KILL QUERY <id>; |
| 看参数 | SHOW VARIABLES LIKE ''innodb%''; |
| 看状态 | SHOW GLOBAL STATUS LIKE ''Threads_connected''; |
| 备份 | mysqldump -u root -p --single-transaction shop > shop.sql |
| 恢复 | mysql -u root -p shop < shop.sql |
| 慢日志 | SHOW VARIABLES LIKE ''slow_query%''; |
| 分析表 | ANALYZE TABLE orders; |
| 在线改表 | ALTER TABLE ... ALGORITHM=INPLACE, LOCK=NONE; |
', NULL
FROM lesson l WHERE l.slug = 'mysql-command-cheatsheet'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '两个读数习惯',
       'KILL 只结束会话，连接池里的物理连接还得靠应用侧捕获异常后重建。SHOW STATUS 里的 Threads_running 长期高于 CPU 核数几倍，基本可以判定有慢查询在堆积，这时先看慢日志再看锁等待，别急着加连接数。', NULL
FROM lesson l WHERE l.slug = 'mysql-command-cheatsheet'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 安全与工具 / 自测：MySQL 高频考点
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '这一节是自测清单，覆盖前面各章最高频的考点。不看笔记能答出八成，日常开发与面试问答就够用了。答不上来的条目顺着目录回去补对应章节，比通读一遍效率高。', NULL
FROM lesson l WHERE l.slug = 'mysql-quiz'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '考点与必须答出的要点',
       '| 考点 | 必须答出的要点 |
| --- | --- |
| 为什么用 B+ 树 | 树矮、叶子链表支持范围扫、单页能放更多键 |
| 最左前缀 | 联合索引 (a,b,c) 支持 a、a,b、a,b,c；单独 b 不行 |
| 回表与覆盖索引 | 二级索引存主键，查非索引列要回表 |
| 隔离级别 | RU / RC / RR / SERIALIZABLE，InnoDB 默认 RR |
| MVCC | undo 链 + read view，RC 每语句、RR 每事务 |
| 间隙锁 | RR 下范围条件加 next-key lock，用来防幻读 |
| COUNT 区别 | 星号数行、列跳过 NULL、DISTINCT 去重 |
| 深分页优化 | 游标（where id > ?）或延迟关联 |
| 慢查询定位 | 慢日志 → EXPLAIN → 锁等待与 IO |
| 注入防护 | 预编译参数化，绝不拼 SQL |
', NULL
FROM lesson l WHERE l.slug = 'mysql-quiz'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '失分点往往在「为什么」',
       '面试里最容易卡住的不是概念，而是原理：为什么 RR 下仍可能出现幻读（当前读与快照读不一致）、为什么索引列上做函数会失效（B+ 树按列值有序，函数之后无序）。回答时配一个能落地的例子，比背定义有效。', NULL
FROM lesson l WHERE l.slug = 'mysql-quiz'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- —— 6. 知识点归属：全部课时挂到 mysql.sql ——
INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l JOIN knowledge_point kp ON kp.code = 'mysql.sql'
WHERE l.slug IN ('mysql-cli-manage', 'mysql-connect', 'mysql-db-create', 'mysql-db-drop', 'mysql-db-use', 'mysql-data-types', 'mysql-table-design', 'mysql-table-drop', 'mysql-alter', 'mysql-insert', 'mysql-select-basics', 'mysql-where', 'mysql-update', 'mysql-delete', 'mysql-like', 'mysql-union', 'mysql-order-by', 'mysql-group-by', 'mysql-join-aggregate', 'mysql-null', 'mysql-regexp', 'mysql-functions', 'mysql-operators', 'mysql-transaction', 'mysql-index-basics', 'mysql-temp-table', 'mysql-table-copy', 'mysql-metadata', 'mysql-sequence', 'mysql-duplicate-rows', 'mysql-backup-export', 'mysql-import', 'mysql-sql-injection', 'mysql-user-grant', 'mysql-command-cheatsheet', 'mysql-quiz')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

-- —— 7. 课程简介与更新时间 ——
UPDATE course SET summary = '从建库、数据类型到增删改查、事务与索引，覆盖 MySQL 8.0 日常开发与运维的全部基础',
       updated_at = CURRENT_TIMESTAMP
WHERE slug = 'mysql-database-basics'
  AND summary = '建表、查询、关联与事务，掌握业务开发每天都会用到的那些 SQL';
