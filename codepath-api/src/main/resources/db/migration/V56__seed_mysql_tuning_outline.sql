-- MySQL 索引与慢查询优化 教程大纲补全：8 章 29 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '锁与并发'
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '常见陷阱';

UPDATE chapter SET title = '慢查询治理'
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '慢查询定位';

-- —— 2. 章节：补齐 8 章并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '索引原理', 1 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '索引原理');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '索引原理' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '索引设计', 2 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '索引设计');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '索引设计' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '执行计划', 3 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '执行计划');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '执行计划' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '查询改写', 4 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '查询改写');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '查询改写' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '锁与并发', 5 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '锁与并发');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '锁与并发' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '慢查询治理', 6 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '慢查询治理');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '慢查询治理' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '表结构与大表', 7 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '表结构与大表');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '表结构与大表' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '参数与实战', 8 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '参数与实战');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND title = '参数与实战' AND sort_order <> 8;

-- —— 3. 课时 ——
-- 索引原理 / B+ 树与聚簇索引
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-btree-cluster', 'B+ 树与聚簇索引', 1,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引原理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-btree-cluster');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引原理'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-btree-cluster'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引原理'));

-- 索引原理 / 索引类型：主键、唯一、前缀、全文
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-index-types', '索引类型：主键、唯一、前缀、全文', 2,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引原理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-index-types');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引原理'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-index-types'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引原理'));

-- 索引原理 / 基数、选择性与该不该建索引
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-index-selectivity', '基数、选择性与该不该建索引', 3,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引原理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-index-selectivity');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引原理'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-index-selectivity'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引原理'));

-- 索引原理 / 页、行格式与索引大小估算
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-page-row-format', '页、行格式与索引大小估算', 4,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引原理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-page-row-format');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引原理'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-page-row-format'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引原理'));

-- 索引设计 / 联合索引与最左前缀
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-composite-index', '联合索引与最左前缀', 1,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引设计'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-composite-index');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引设计'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-composite-index'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引设计'));

-- 索引设计 / 最左前缀与范围条件的中断
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-leftmost-prefix', '最左前缀与范围条件的中断', 2,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引设计'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-leftmost-prefix');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引设计'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-leftmost-prefix'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引设计'));

-- 索引设计 / 覆盖索引与索引下推
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-covering-index', '覆盖索引与索引下推', 3,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引设计'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-covering-index');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引设计'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-covering-index'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引设计'));

-- 索引设计 / 冗余与重复索引治理
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-redundant-index', '冗余与重复索引治理', 4,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引设计'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-redundant-index');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引设计'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-redundant-index'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '索引设计'));

-- 执行计划 / 读懂 EXPLAIN
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-explain', '读懂 EXPLAIN', 1,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '执行计划'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-explain');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '执行计划'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-explain'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '执行计划'));

-- 执行计划 / type、rows 与 Extra 的读法
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-explain-extra', 'type、rows 与 Extra 的读法', 2,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '执行计划'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-explain-extra');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '执行计划'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-explain-extra'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '执行计划'));

-- 执行计划 / 优化器、统计信息与选错索引
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-optimizer-stats', '优化器、统计信息与选错索引', 3,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '执行计划'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-optimizer-stats');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '执行计划'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-optimizer-stats'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '执行计划'));

-- 执行计划 / 索引提示与强制索引的取舍
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-index-hint', '索引提示与强制索引的取舍', 4,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '执行计划'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-index-hint');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '执行计划'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-index-hint'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '执行计划'));

-- 查询改写 / 深分页与覆盖索引
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-deep-paging', '深分页与覆盖索引', 1,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询改写'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-deep-paging');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '查询改写'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-deep-paging'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '查询改写'));

-- 查询改写 / filesort 与临时表
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-sort-filesort', 'filesort 与临时表', 2,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询改写'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-sort-filesort');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '查询改写'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-sort-filesort'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '查询改写'));

-- 查询改写 / 子查询、JOIN 与 EXISTS 改写
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-subquery-rewrite', '子查询、JOIN 与 EXISTS 改写', 3,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询改写'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-subquery-rewrite');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '查询改写'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-subquery-rewrite'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '查询改写'));

-- 查询改写 / count、exists 与分页总数
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-count-paging', 'count、exists 与分页总数', 4,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '查询改写'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-count-paging');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '查询改写'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-count-paging'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '查询改写'));

-- 锁与并发 / 行锁、间隙锁与死锁
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-locks', '行锁、间隙锁与死锁', 1,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '锁与并发'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-locks');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '锁与并发'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-locks'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '锁与并发'));

-- 锁与并发 / 隔离级别与 MVCC
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-mvcc-isolation', '隔离级别与 MVCC', 2,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '锁与并发'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-mvcc-isolation');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '锁与并发'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-mvcc-isolation'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '锁与并发'));

-- 锁与并发 / 死锁：日志、成因与规避
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-deadlock', '死锁：日志、成因与规避', 3,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '锁与并发'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-deadlock');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '锁与并发'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-deadlock'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '锁与并发'));

-- 锁与并发 / 长事务与锁等待治理
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-long-transaction', '长事务与锁等待治理', 4,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '锁与并发'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-long-transaction');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '锁与并发'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-long-transaction'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '锁与并发'));

-- 慢查询治理 / 慢日志与 TopN 归因
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-slowlog', '慢日志与 TopN 归因', 1,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '慢查询治理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-slowlog');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '慢查询治理'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-slowlog'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '慢查询治理'));

-- 慢查询治理 / 慢日志聚合与 TopN 排序
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-slowlog-analysis', '慢日志聚合与 TopN 排序', 2,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '慢查询治理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-slowlog-analysis');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '慢查询治理'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-slowlog-analysis'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '慢查询治理'));

-- 慢查询治理 / performance_schema 与在线监控
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-perf-schema', 'performance_schema 与在线监控', 3,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '慢查询治理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-perf-schema');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '慢查询治理'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-perf-schema'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '慢查询治理'));

-- 慢查询治理 / 压测与优化前后对比
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-benchmark', '压测与优化前后对比', 4,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '慢查询治理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-benchmark');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '慢查询治理'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-benchmark'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '慢查询治理'));

-- 表结构与大表 / 字段类型、字符集与行大小
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-schema-design', '字段类型、字符集与行大小', 1,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表结构与大表'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-schema-design');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '表结构与大表'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-schema-design'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '表结构与大表'));

-- 表结构与大表 / 分区表与历史数据归档
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-partition-archive', '分区表与历史数据归档', 2,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表结构与大表'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-partition-archive');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '表结构与大表'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-partition-archive'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '表结构与大表'));

-- 表结构与大表 / 分库分表的边界与代价
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-sharding-boundary', '分库分表的边界与代价', 3,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表结构与大表'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-sharding-boundary');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '表结构与大表'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-sharding-boundary'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '表结构与大表'));

-- 参数与实战 / InnoDB 关键参数
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-innodb-params', 'InnoDB 关键参数', 1,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数与实战'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-innodb-params');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '参数与实战'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-innodb-params'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '参数与实战'));

-- 参数与实战 / 一次慢查询优化的完整过程
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-tuning-case', '一次慢查询优化的完整过程', 2,
       'https://www.runoob.com/mysql/mysql-index.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数与实战'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-tuning-case');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '参数与实战'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mysql-index-tuning') AND slug = 'mysql-tuning-case'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '参数与实战'));

-- —— 4. 内容块 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'InnoDB 的索引按用途分几类：主键索引（聚簇，叶子存整行）、二级索引（叶子存主键值，回表靠它）、唯一索引（约束 + 索引）、前缀索引（只索引前 N 个字符，省空间）、全文索引（分词检索，不是前缀匹配能替代的）。选型先看查询模式，再看约束需求。', NULL
FROM lesson l WHERE l.slug = 'mysql-index-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '几种索引的建法',
       '-- 前缀索引：只对 url 前 100 字符建索引
ALTER TABLE page_view ADD INDEX idx_url(url(100));

-- 唯一索引既做约束又做索引，NULL 不参与唯一性判断
ALTER TABLE app_user ADD UNIQUE KEY uk_email(email);

-- 全文索引（InnoDB 5.6+ 支持），走 MATCH ... AGAINST
ALTER TABLE article ADD FULLTEXT ft_content(title, body);
SELECT id FROM article WHERE MATCH(title, body) AGAINST(''索引 优化'' IN BOOLEAN MODE);

-- 查看表上所有索引
SHOW INDEX FROM app_user;
', NULL
FROM lesson l WHERE l.slug = 'mysql-index-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '前缀索引拿不到覆盖索引',
       '前缀索引只能用于过滤，不能用于覆盖扫描和排序，因为索引里不是完整值。选择前缀长度用「区分度接近全列」作为标准：SELECT COUNT(DISTINCT LEFT(url,10))/COUNT(*) 逐步逼近 1 即可。', NULL
FROM lesson l WHERE l.slug = 'mysql-index-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '选择性 = 不重复值数 / 总行数，越接近 1 越适合建索引。性别、状态这类只有几个值的列，单列索引区分度太低，优化器可能直接放弃；如果确实要按状态查，用联合索引把高区分度列放前面。索引不是越多越好，每个索引都要在写入时维护。', NULL
FROM lesson l WHERE l.slug = 'mysql-index-selectivity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '估算区分度',
       '-- 基数（cardinality）由统计信息估算，不是精确值
SHOW INDEX FROM orders;

-- 自己算：distinct 比例越接近 1 越好
SELECT COUNT(DISTINCT status) / COUNT(*) AS sel_status,
       COUNT(DISTINCT user_id) / COUNT(*) AS sel_user
FROM orders;

-- 低选择性列做联合索引时放后面
ALTER TABLE orders ADD INDEX idx_user_status(user_id, status);
', NULL
FROM lesson l WHERE l.slug = 'mysql-index-selectivity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '索引的写入成本是实打实的',
       '每多一个索引，插入和更新都要多维护一棵 B+ 树，还会占 buffer pool。订单表这类高频写入的表，索引数量控制在 5 个以内比较稳。上线前用真实数据量测过再建，空表上的执行计划没有参考价值。', NULL
FROM lesson l WHERE l.slug = 'mysql-index-selectivity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'InnoDB 以页（默认 16KB）为单位读写，一次 IO 至少读一页。B+ 树一个非叶子节点能放上千个键，三层就能覆盖千万级数据，这就是「索引层数不随数据量线性增长」的原因。估算索引大小要看键长：varchar(255) 的联合索引比 int 大一个数量级。', NULL
FROM lesson l WHERE l.slug = 'mysql-page-row-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '看真实占用',
       '-- 表和索引的物理大小（MB）
SELECT table_name,
       ROUND(data_length / 1024 / 1024, 1)  AS data_mb,
       ROUND(index_length / 1024 / 1024, 1) AS index_mb
FROM information_schema.TABLES
WHERE table_schema = DATABASE()
ORDER BY index_length DESC;

-- 行格式与页大小
SHOW TABLE STATUS LIKE ''orders'';
', NULL
FROM lesson l WHERE l.slug = 'mysql-page-row-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '大字段会把索引撑爆',
       '给 varchar(512) 建索引，键本身就可能有 2KB，一页只能放几个键，树变高、缓存命中率下降。要么用前缀索引，要么把长文本拆到扩展表。TEXT/BLOB 只能前缀索引或全文索引。', NULL
FROM lesson l WHERE l.slug = 'mysql-page-row-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '联合索引 (a, b, c) 相当于按 a、再按 b、再按 c 排序的目录，所以能用于 a、a+b、a+b+c 的等值过滤；跳过 a 直接用 b 用不上索引。范围条件（>、<、between、like 前缀）会让其后的列失去索引定位能力，但 5.6 之后的索引下推仍能在索引层过滤、减少回表。', NULL
FROM lesson l WHERE l.slug = 'mysql-leftmost-prefix'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '能用与不能用',
       '-- 索引：idx_abc(a, b, c)
SELECT * FROM t WHERE a = 1 AND b = 2 AND c = 3;   -- 三列全用上
SELECT * FROM t WHERE a = 1 AND c = 3;             -- c 用不上（跳过 b）
SELECT * FROM t WHERE b = 2;                       -- 完全用不上
SELECT * FROM t WHERE a = 1 AND b > 2 AND c = 3;   -- c 只能靠索引下推过滤

-- 等值列放前面，范围列放最后
ALTER TABLE t ADD INDEX idx_status_time(status, created_at);
SELECT * FROM t WHERE status = ''PAID'' AND created_at > ''2026-12-01'';
', NULL
FROM lesson l WHERE l.slug = 'mysql-leftmost-prefix'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '范围列后面的等值列不是白写',
       '它仍能在索引里做条件下推（Using index condition），少回表；但 rows 估算不会因此变小，别指望它提速十倍。设计索引时把「等值过滤的列」和「排序的列」分清楚，别一股脑塞进去。', NULL
FROM lesson l WHERE l.slug = 'mysql-leftmost-prefix'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '查询需要的列全在索引里，就不必回表取整行，这叫覆盖索引，执行计划的 Extra 会显示 Using index。它是最便宜的优化手段之一：把常查的几个小字段加进联合索引尾部，就能把「两次 IO」变成「一次」。代价是索引变大、写入更慢。', NULL
FROM lesson l WHERE l.slug = 'mysql-covering-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '让查询走覆盖索引',
       '-- 只查 id、status、created_at 的列表页
ALTER TABLE orders ADD INDEX idx_user_created(user_id, created_at, status);

EXPLAIN SELECT id, created_at, status
FROM orders WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;
-- Extra: Using where; Using index  -> 覆盖索引，不回表

-- 反例：多查一个 amount 就退化
EXPLAIN SELECT id, amount FROM orders WHERE user_id = 42;
-- Extra: NULL  -> 需要回表
', NULL
FROM lesson l WHERE l.slug = 'mysql-covering-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '不要为了覆盖索引加一堆列',
       '把整行都塞进索引等于又存一份表，buffer pool 被挤占后整体变慢。只把列表页真正用到的小字段放进去，大字段（remark、ext_json）永远不要进索引。', NULL
FROM lesson l WHERE l.slug = 'mysql-covering-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '索引 (a) 是索引 (a, b) 的前缀，前者就是冗余的；主键列再建普通索引也是冗余（二级索引本身就带主键）。冗余索引不只浪费空间，还让优化器在多个候选之间犹豫，写入时全都要维护。治理手段是先统计再删，删之前确认没有 FORCE INDEX 依赖它。', NULL
FROM lesson l WHERE l.slug = 'mysql-redundant-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '找出冗余索引',
       '-- 前缀关系的索引（示例：a 与 a,b）
SELECT t.TABLE_NAME, t.INDEX_NAME, t.COLUMN_NAME, t.SEQ_IN_INDEX
FROM information_schema.STATISTICS t
WHERE t.TABLE_SCHEMA = DATABASE()
ORDER BY t.TABLE_NAME, t.INDEX_NAME, t.SEQ_IN_INDEX;

-- 使用情况（performance_schema 需开启）
SELECT object_name, index_name, count_star
FROM performance_schema.table_io_waits_summary_by_index_usage
WHERE object_schema = DATABASE() AND count_star = 0;

-- 删除不再需要的索引
ALTER TABLE orders DROP INDEX idx_user_old;
', NULL
FROM lesson l WHERE l.slug = 'mysql-redundant-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'count_star 为 0 不等于没用',
       '统计是从实例启动开始累计的，刚重启过就全是 0；报表类低频查询也可能恰好没跑到。先观察一个完整业务周期（含月末、大促），再决定删除，并且保留重建语句。', NULL
FROM lesson l WHERE l.slug = 'mysql-redundant-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '看执行计划先看 type（访问方式），从好到坏大致是 system > const > eq_ref > ref > range > index > ALL；再看 rows（预估扫描行数）和 filtered（过滤后剩余比例），三者相乘才是真正要处理的行数。Extra 里 Using filesort、Using temporary 是排序和临时表开销的信号。', NULL
FROM lesson l WHERE l.slug = 'mysql-explain-extra'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '一次典型分析',
       'EXPLAIN SELECT o.id, o.amount
FROM orders o JOIN app_user u ON u.id = o.user_id
WHERE o.status = ''PAID'' AND o.created_at >= ''2026-11-01''
ORDER BY o.created_at DESC
LIMIT 20;

-- 关注点：
-- 1) type=ALL 或 index  -> 全表/全索引扫描
-- 2) rows 很大而返回很少  -> 索引选择性差或条件没走索引
-- 3) Extra: Using filesort   -> 排序没走索引顺序
-- 4) Extra: Using temporary  -> 分组/去重用了临时表

-- 8.0 可以看真实执行代价
EXPLAIN FORMAT=JSON SELECT ...;
', NULL
FROM lesson l WHERE l.slug = 'mysql-explain-extra'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'rows 是估算值',
       '统计信息不准时 rows 可能差几十倍，判断要以实际执行时间为准。EXPLAIN ANALYZE（8.0.18+）会真正执行并给出每步实际行数与耗时，定位「估算 10 行实际扫 100 万行」这类问题最有效。', NULL
FROM lesson l WHERE l.slug = 'mysql-explain-extra'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '优化器基于统计信息（索引基数、数据分布）估算代价，选代价最小的方案。统计信息是采样的，长时间不更新或数据分布剧烈变化时会选错索引；此时先 ANALYZE TABLE 刷新统计，再考虑改写 SQL 或加索引提示，最后才是强制索引。', NULL
FROM lesson l WHERE l.slug = 'mysql-optimizer-stats'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '统计信息与采样',
       '-- 刷新统计信息
ANALYZE TABLE orders;

-- 看统计信息是否新鲜
SELECT table_name, last_update, n_rows
FROM mysql.innodb_table_stats WHERE table_name = ''orders'';

-- 提高采样页数（默认 20 页，大表可以调大）
SET GLOBAL innodb_stats_persistent_sample_pages = 100;

-- 直方图（8.0）：给分布不均的列建，帮助优化器估算
ANALYZE TABLE orders UPDATE HISTOGRAM ON status WITH 64 BUCKETS;
', NULL
FROM lesson l WHERE l.slug = 'mysql-optimizer-stats'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '强制索引是最后手段',
       'FORCE INDEX 会把执行计划钉死，数据分布一变就从「偶尔慢」变成「一直慢」。先 ANALYZE，再考虑改写（把 OR 拆成 UNION、把函数从列上挪走），确实无解再用提示，并在注释里写清原因和复审日期。', NULL
FROM lesson l WHERE l.slug = 'mysql-optimizer-stats'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'MySQL 提供 USE INDEX（建议）、FORCE INDEX（强制）、IGNORE INDEX（忽略）三种提示，写在 FROM 子句的表名之后。它们的语义是「缩小优化器的候选范围」，不是命令它必须走——但实际效果往往就是把计划钉住，所以要配合监控。', NULL
FROM lesson l WHERE l.slug = 'mysql-index-hint'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '提示的写法',
       '-- 建议用哪个（优化器仍可拒绝）
SELECT * FROM orders USE INDEX (idx_user_created)
WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;

-- 强制走它（几乎必然使用）
SELECT * FROM orders FORCE INDEX (idx_user_created)
WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;

-- 忽略某个坏索引
SELECT * FROM orders IGNORE INDEX (idx_status) WHERE status = ''PAID'';
', NULL
FROM lesson l WHERE l.slug = 'mysql-index-hint'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '优先改索引而不是加强制',
       '如果优化器总是选错，往往是索引设计问题：两个索引前缀重叠、或统计信息失真。把冗余索引删掉，比写一堆 FORCE INDEX 更持久。', NULL
FROM lesson l WHERE l.slug = 'mysql-index-hint'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Extra 里的 Using filesort 不代表用了磁盘文件，而是「无法利用索引顺序，需要额外排序」。排序字段有索引且顺序、方向一致时可以省掉排序；否则 MySQL 会把结果放进 sort buffer 排，数据量大就落盘，出现 Using temporary + Using filesort 组合时最慢。', NULL
FROM lesson l WHERE l.slug = 'mysql-sort-filesort'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '让排序走索引',
       '-- 索引 (status, created_at)：等值 + 有序，能省排序
EXPLAIN SELECT id FROM orders
WHERE status = ''PAID'' ORDER BY created_at DESC LIMIT 20;

-- 反例：排序方向与索引不一致，退化为 filesort
-- 索引是 (status, created_at ASC)，这里 DESC, id ASC 混排
SELECT id FROM orders WHERE status = ''PAID''
ORDER BY created_at DESC, id ASC LIMIT 20;

-- 增大排序缓冲（治标）
SET SESSION sort_buffer_size = 4 * 1024 * 1024;
', NULL
FROM lesson l WHERE l.slug = 'mysql-sort-filesort'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'GROUP BY 也常触发临时表',
       '分组列没有合适索引时会建临时表。GROUP BY 后接 ORDER BY NULL 可以省掉隐式排序（旧版本默认会排），但根治还是让分组列落在同一个索引前缀上。', NULL
FROM lesson l WHERE l.slug = 'mysql-sort-filesort'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'IN 子查询在旧版本会被改写成半连接，5.6 之后优化器处理得不错，但相关子查询（子查询引用了外层列）容易被逐行执行。EXISTS 适合「只要存在就停」的场景，JOIN 适合需要子表字段的场景。改写的判断标准只有一个：看 EXPLAIN 的 rows 和实际耗时。', NULL
FROM lesson l WHERE l.slug = 'mysql-subquery-rewrite'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '三种写法对照',
       '-- 相关子查询：外层每行执行一次（数据量大时很慢）
SELECT * FROM orders o
WHERE EXISTS (SELECT 1 FROM payment p WHERE p.order_id = o.id AND p.state = ''OK'');

-- 改写成 JOIN + DISTINCT（有索引时通常更快）
SELECT DISTINCT o.* FROM orders o
JOIN payment p ON p.order_id = o.id AND p.state = ''OK'';

-- 只判断存在性时，EXISTS 比 COUNT 更早短路
SELECT id FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM refund r WHERE r.order_id = o.id);
', NULL
FROM lesson l WHERE l.slug = 'mysql-subquery-rewrite'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'NOT IN 遇到 NULL 会返回空集',
       '子查询结果含 NULL 时，NOT IN 的三值逻辑让整个条件不成立，这是「明明有数据却查不到」的经典原因。改写成 NOT EXISTS 或 LEFT JOIN ... IS NULL，语义更明确。', NULL
FROM lesson l WHERE l.slug = 'mysql-subquery-rewrite'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'COUNT(*) 会选最小的可用索引扫，COUNT(列) 要判断非 NULL 所以更慢；COUNT(1) 与 COUNT(*) 在现代版本等价。分页时「总数」往往比「当页数据」还贵，常见做法是缓存总数、用近似值（EXPLAIN 的 rows）、或改成「是否有下一页」的游标分页。', NULL
FROM lesson l WHERE l.slug = 'mysql-count-paging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '计数与游标分页',
       '-- 只判断有没有下一页，不查总数
SELECT id FROM orders WHERE user_id = 42 AND id < 10000
ORDER BY id DESC LIMIT 21;      -- 取 21 条，多的一条用于判断

-- 需要总数时，尽量走覆盖索引
SELECT COUNT(*) FROM orders WHERE user_id = 42;

-- 近似总数（很快，用于展示「约 1.2 万条」）
EXPLAIN SELECT * FROM orders WHERE user_id = 42;
', NULL
FROM lesson l WHERE l.slug = 'mysql-count-paging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '大偏移分页的本质',
       'LIMIT 100000, 20 要扫描并丢弃 10 万行，翻得越深越慢。用「上一页最后一条的 id 作为游标」可以稳定保持常量级耗时，代价是不能随机跳页，前端要配合改成「加载更多」。', NULL
FROM lesson l WHERE l.slug = 'mysql-count-paging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'InnoDB 默认 REPEATABLE READ，靠 undo log 里的版本链 + 事务的 read view 实现「同一事务内多次读结果一致」，普通 SELECT 不加锁。快照读与当前读要分清：加锁读（FOR UPDATE / LOCK IN SHARE MODE）和 UPDATE/DELETE 读的是最新版本并加锁。', NULL
FROM lesson l WHERE l.slug = 'mysql-mvcc-isolation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '隔离级别与快照读',
       'SELECT @@transaction_isolation;          -- 8.0 的变量名

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

START TRANSACTION;
SELECT balance FROM account WHERE id = 1;        -- 快照读，不加锁
SELECT balance FROM account WHERE id = 1 FOR UPDATE;  -- 当前读，加排他锁
UPDATE account SET balance = balance - 100 WHERE id = 1;
COMMIT;
', NULL
FROM lesson l WHERE l.slug = 'mysql-mvcc-isolation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'RR 下的「幻读」与间隙锁',
       'RR 用间隙锁（gap lock）阻止范围内插入来避免幻读，代价是并发插入被阻塞、更容易死锁。很多互联网业务把隔离级别降到 RC，用更少的间隙锁换并发，前提是业务能接受不可重复读。', NULL
FROM lesson l WHERE l.slug = 'mysql-mvcc-isolation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '死锁是两个事务各持有一把锁并等待对方的锁。InnoDB 会检测并回滚代价较小的一方，报 1213 Deadlock found，应用层必须能重试。用 SHOW ENGINE INNODB STATUS 的 LATEST DETECTED DEADLOCK 段看具体 SQL，比猜有效得多。', NULL
FROM lesson l WHERE l.slug = 'mysql-deadlock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '读死锁日志',
       'SHOW ENGINE INNODB STATUS\G
-- 找 LATEST DETECTED DEADLOCK，里面有两段事务的正在执行的 SQL 与持有的锁

-- 当前锁等待
SELECT * FROM performance_schema.data_lock_waits;
SELECT * FROM performance_schema.data_locks LIMIT 20;

-- 事务与等待
SELECT trx_id, trx_state, trx_started, trx_query
FROM information_schema.innodb_trx;
', NULL
FROM lesson l WHERE l.slug = 'mysql-deadlock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '统一加锁顺序是最有效的规避',
       '批量更新按主键升序处理、事务里先锁同一张表再加另一张，能消除大部分死锁。另外「先查后改」要在一个事务里用 FOR UPDATE 锁住，否则查到的值在更新时早已失效。', NULL
FROM lesson l WHERE l.slug = 'mysql-deadlock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '长事务会持有锁与 undo 版本链，导致锁等待、历史版本膨胀、purge 跟不上。常见来源是「开了事务却把 RPC、文件上传放在里面」，或者框架的 @Transactional 把只读查询也包进去。监控 innodb_trx 里运行超过 N 秒的事务，是性价比最高的治理动作。', NULL
FROM lesson l WHERE l.slug = 'mysql-long-transaction'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '定位长事务',
       'SELECT trx_id, trx_state, trx_started,
       TIMESTAMPDIFF(SECOND, trx_started, NOW()) AS secs,
       trx_rows_locked, trx_rows_modified, trx_query
FROM information_schema.innodb_trx
ORDER BY secs DESC LIMIT 10;

-- 锁等待超时（默认 50 秒，按业务调小更快暴露问题）
SELECT @@innodb_lock_wait_timeout;

-- 必要时终止
KILL 12345;
', NULL
FROM lesson l WHERE l.slug = 'mysql-long-transaction'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '事务里不要做远程调用',
       'HTTP、MQ 发送、文件写入都可能耗时数秒，事务被拉长后锁的范围与时间同步放大。把这些动作移到事务提交之后（事务消息或补偿），是并发能力提升最直接的一步。', NULL
FROM lesson l WHERE l.slug = 'mysql-long-transaction'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '慢日志是原始数据，直接用文本看效率低。按「SQL 模板」聚合（把常量替换成占位符）后再按总耗时排序，才能找出真正拖垮数据库的那几条——单次 2 秒但每天一次的查询，不如每次 50ms 但每秒百次的查询值得优化。', NULL
FROM lesson l WHERE l.slug = 'mysql-slowlog-analysis'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '按模板聚合（示意）',
       '-- 开启慢日志并记录未走索引的语句
SET GLOBAL slow_query_log = ON;
SET GLOBAL long_query_time = 0.2;
SET GLOBAL log_queries_not_using_indexes = ON;

-- 用 performance_schema 直接看聚合结果，省去解析日志
SELECT DIGEST_TEXT, COUNT_STAR,
       ROUND(SUM_TIMER_WAIT / 1e12, 2) AS total_s,
       ROUND(AVG_TIMER_WAIT / 1e9, 2)  AS avg_ms,
       SUM_ROWS_EXAMINED
FROM performance_schema.events_statements_summary_by_digest
ORDER BY SUM_TIMER_WAIT DESC LIMIT 10;
', NULL
FROM lesson l WHERE l.slug = 'mysql-slowlog-analysis'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '按总耗时排序，不按单次耗时',
       '单次慢但调用少的 SQL 优先级低；真正要治的是「总耗时占比高」的那些。同时看 SUM_ROWS_EXAMINED / COUNT_STAR，平均扫描行数几千以上基本就是索引问题。', NULL
FROM lesson l WHERE l.slug = 'mysql-slowlog-analysis'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'performance_schema 是 MySQL 自带的运行时观测库，能看到语句耗时、锁等待、IO、连接数。它开销可控，但默认部分 instrument 是关闭的，需要时再开。配合 Prometheus 的 mysqld_exporter 可以把 QPS、连接数、慢查询、缓冲池命中率做成长期趋势。', NULL
FROM lesson l WHERE l.slug = 'mysql-perf-schema'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '几个日常要看的指标',
       '-- 缓冲池命中率（低于 99% 说明内存不够或有大表扫描）
SHOW GLOBAL STATUS LIKE ''Innodb_buffer_pool_read%'';

-- 连接数与上限
SHOW STATUS LIKE ''Threads_connected'';
SHOW VARIABLES LIKE ''max_connections'';

-- 当前正在执行的语句
SELECT id, user, time, state, LEFT(info, 80) FROM information_schema.processlist
WHERE command <> ''Sleep'' ORDER BY time DESC;

-- 表锁/行锁等待
SHOW STATUS LIKE ''Innodb_row_lock%'';
', NULL
FROM lesson l WHERE l.slug = 'mysql-perf-schema'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '缓冲池命中率不是越高越好',
       '刚重启时命中率一定低，看趋势而不是瞬时值。真正危险的是命中率持续下降伴随磁盘读上升，说明热点数据放不进内存，先查是不是有人跑了大范围扫描。', NULL
FROM lesson l WHERE l.slug = 'mysql-perf-schema'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '优化必须有基线：同样的数据量、同样的参数、同样的 SQL，改前改后各跑一轮。压测工具用 sysbench 或 mysqlslap 都行，关键是固定变量并把结果记下来（QPS、P99、扫描行数），否则「感觉快了」没有意义。', NULL
FROM lesson l WHERE l.slug = 'mysql-benchmark'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '单条 SQL 的对比方法',
       '-- 清空缓存后计时（生产慎用，会污染缓冲池）
-- 推荐在影子库或只读从库上做
SET profiling = 1;
SELECT ... ;
SHOW PROFILES;

-- 8.0 看真实执行统计
EXPLAIN ANALYZE SELECT ...;

-- 强制走不同索引分别计时
SELECT ... FORCE INDEX (idx_a);
SELECT ... FORCE INDEX (idx_b);
', NULL
FROM lesson l WHERE l.slug = 'mysql-benchmark'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '小表上测不出差别',
       '几万行的表全表扫描也很快，索引的收益要在百万行级别才明显。压测数据要接近生产分布（尤其是热点与长尾），用随机生成的数据往往得出错误结论。', NULL
FROM lesson l WHERE l.slug = 'mysql-benchmark'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '字段类型直接影响索引大小和内存占用：能用 INT 就不用 BIGINT，能用 DATETIME 就不用字符串存时间，金额用 DECIMAL 不用 DOUBLE。字符集统一 utf8mb4（utf8 是残缺的三字节实现），排序规则用 utf8mb4_0900_ai_ci。行长超过页的一半会触发行溢出，大字段存到溢出页。', NULL
FROM lesson l WHERE l.slug = 'mysql-schema-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '建表的几个要点',
       'CREATE TABLE orders (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id     BIGINT UNSIGNED NOT NULL,
  amount      DECIMAL(12, 2)  NOT NULL,
  status      VARCHAR(16)     NOT NULL,
  created_at  DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  remark      VARCHAR(500)    NULL,
  PRIMARY KEY (id),
  KEY idx_user_created (user_id, created_at)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
', NULL
FROM lesson l WHERE l.slug = 'mysql-schema-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'NULL 与默认值',
       '索引列尽量 NOT NULL，NULL 会让统计与比较多一层判断，唯一索引也不约束 NULL。字符串默认值不要用空串混淆「没填」与「填了空」，业务语义要能区分。', NULL
FROM lesson l WHERE l.slug = 'mysql-schema-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单表过亿后，先考虑归档（把冷数据搬到历史表/对象存储），再考虑分区（按时间 range 分区，删除整个分区比重 DELETE 快几个数量级），最后才是分库分表。分区表的唯一约束必须包含分区键，跨分区查询会退化成扫描所有分区。', NULL
FROM lesson l WHERE l.slug = 'mysql-partition-archive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '按时间分区',
       'CREATE TABLE access_log (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME NOT NULL,
  path VARCHAR(200) NOT NULL,
  PRIMARY KEY (id, created_at)
) ENGINE = InnoDB
PARTITION BY RANGE (TO_DAYS(created_at)) (
  PARTITION p202611 VALUES LESS THAN (TO_DAYS(''2026-12-01'')),
  PARTITION p202612 VALUES LESS THAN (TO_DAYS(''2027-01-01'')),
  PARTITION pmax    VALUES LESS THAN MAXVALUE
);

-- 删历史数据：直接丢分区
ALTER TABLE access_log DROP PARTITION p202611;
', NULL
FROM lesson l WHERE l.slug = 'mysql-partition-archive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '分区不是性能银弹',
       '查询没带分区键时，分区表反而更慢（要打开所有分区）。分区数量别太多（几百个以上元数据开销明显），且分区键要跟主键组合，否则建表直接失败。', NULL
FROM lesson l WHERE l.slug = 'mysql-partition-archive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '分库分表解决的是单机容量与写入瓶颈，代价是跨分片查询、分布式事务、全局唯一 ID、扩容迁移全部要自己处理。判断标准很朴素：单表数据量过千万、单库写入打满、且已经做过归档与索引优化仍不够，才值得上。多数团队的真实瓶颈是慢 SQL，不是分片。', NULL
FROM lesson l WHERE l.slug = 'mysql-sharding-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '分片键选择要考虑的事',
       '-- 好的分片键：查询必带、分布均匀、不会跨片
-- 用户维度：user_id 取模 / 范围
-- 订单维度：order_id 带用户前缀（雪花 ID 中的 worker 位）

-- 反例：按 created_at 分片，按时间范围查会打散到所有片
-- 反例：按 status 分片，分布极不均匀

-- 分片后仍需要全局唯一：号段模式 / 雪花算法
SELECT MAX(id) FROM order_00;   -- 号段模式下按步长预取
', NULL
FROM lesson l WHERE l.slug = 'mysql-sharding-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '先做读写分离与归档',
       '一主多从能解决读多写少的场景，归档能解决历史数据膨胀，这两件事的成本远低于分片。分片一旦上线，后续每次加字段、改索引、做统计都要在中间件层面重新验证。', NULL
FROM lesson l WHERE l.slug = 'mysql-sharding-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '真正影响性能的参数不多：buffer_pool_size（内存的 60%~75%）、flush_log_at_trx_commit（1 最安全，2 快但可能丢 1 秒）、io_capacity（SSD 上可调大）、innodb_lock_wait_timeout。改参数要一次一个、记录前后指标，别照抄网上的「优化 20 条」。', NULL
FROM lesson l WHERE l.slug = 'mysql-innodb-params'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '查看与调整',
       'SHOW VARIABLES LIKE ''innodb_buffer_pool_size'';
SHOW VARIABLES LIKE ''innodb_flush_log_at_trx_commit'';
SHOW VARIABLES LIKE ''innodb_io_capacity%'';

-- 8.0 支持在线调整缓冲池大小
SET GLOBAL innodb_buffer_pool_size = 8 * 1024 * 1024 * 1024;

-- 连接与线程
SHOW VARIABLES LIKE ''max_connections'';
SHOW VARIABLES LIKE ''thread_cache_size'';
', NULL
FROM lesson l WHERE l.slug = 'mysql-innodb-params'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '先看瓶颈再动参数',
       'CPU 打满、IO 打满、内存不足对应的参数完全不同。默认值在多数云数据库上是经过调优的，盲目调大缓冲池可能让系统 OOM。', NULL
FROM lesson l WHERE l.slug = 'mysql-innodb-params'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '真实优化按这个顺序走：从慢日志/监控确定目标 SQL → EXPLAIN 看访问方式与行数 → 判断是索引缺失、索引失效还是 SQL 写法问题 → 在影子环境验证 → 灰度上线并观察。跳过任何一步都可能「优化」出一个更慢的版本。', NULL
FROM lesson l WHERE l.slug = 'mysql-tuning-case'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '一个典型的过程',
       '-- 问题：订单列表页 3 秒
SELECT * FROM orders
WHERE user_id = 42 AND status IN (''PAID'', ''SHIPPED'')
ORDER BY created_at DESC LIMIT 20;

-- 1) 现状：type=ALL，rows=1200万，Using filesort
EXPLAIN SELECT ...;

-- 2) 加联合索引（等值列在前，排序列在后）
ALTER TABLE orders ADD INDEX idx_user_status_created(user_id, status, created_at);

-- 3) 复查：type=range，rows 降到几百，Extra 里 filesort 消失
EXPLAIN SELECT ...;

-- 4) 如果 select * 太重，改成指定列 + 覆盖索引
SELECT id, status, created_at FROM orders ...;
', NULL
FROM lesson l WHERE l.slug = 'mysql-tuning-case'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '加索引也要看写入影响',
       '高频写入表加索引前先在影子库测 TPS 下降幅度。IN 列表会让排序列失效（多个值相当于多个区间），这种情况下要考虑拆成多次查询再合并，或把状态位设计成能排序的形式。', NULL
FROM lesson l WHERE l.slug = 'mysql-tuning-case'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- —— 5. 知识点归属 ——
INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l JOIN knowledge_point kp ON kp.code = 'mysql.index'
WHERE l.slug IN ('mysql-btree-cluster', 'mysql-index-types', 'mysql-index-selectivity', 'mysql-page-row-format', 'mysql-composite-index', 'mysql-leftmost-prefix', 'mysql-covering-index', 'mysql-redundant-index', 'mysql-explain', 'mysql-explain-extra', 'mysql-optimizer-stats', 'mysql-index-hint', 'mysql-deep-paging', 'mysql-sort-filesort', 'mysql-subquery-rewrite', 'mysql-count-paging', 'mysql-locks', 'mysql-mvcc-isolation', 'mysql-deadlock', 'mysql-long-transaction', 'mysql-slowlog', 'mysql-slowlog-analysis', 'mysql-perf-schema', 'mysql-benchmark', 'mysql-schema-design', 'mysql-partition-archive', 'mysql-sharding-boundary', 'mysql-innodb-params', 'mysql-tuning-case')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

-- —— 6. 课程摘要 ——
UPDATE course SET summary = '从 B+ 树与联合索引讲到执行计划、锁与慢日志，用可复现的方法定位并消除慢查询',
       updated_at = CURRENT_TIMESTAMP
WHERE slug = 'mysql-index-tuning';
