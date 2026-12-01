-- SQL 与 JPA 入门 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '关系模型与 SQL'
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND title = '数据访问';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '关系模型与 SQL', 1 FROM course co
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '关系模型与 SQL');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND title = '关系模型与 SQL' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '建表与约束', 2 FROM course co
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '建表与约束');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND title = '建表与约束' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '实体映射', 3 FROM course co
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '实体映射');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND title = '实体映射' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Repository 与查询', 4 FROM course co
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Repository 与查询');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND title = 'Repository 与查询' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '事务与并发', 5 FROM course co
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '事务与并发');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND title = '事务与并发' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '性能与陷阱', 6 FROM course co
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '性能与陷阱');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND title = '性能与陷阱' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '迁移与演进', 7 FROM course co
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '迁移与演进');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND title = '迁移与演进' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '测试与排错', 8 FROM course co
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '测试与排错');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND title = '测试与排错' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-select-where', 'SELECT / WHERE / JOIN 要点', 1,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '关系模型与 SQL'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-select-where');
UPDATE lesson SET title = 'SELECT / WHERE / JOIN 要点', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '关系模型与 SQL')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'sql-select-where';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-join-types', '四种 JOIN 与结果集形状', 2,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '关系模型与 SQL'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-join-types');
UPDATE lesson SET title = '四种 JOIN 与结果集形状', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '关系模型与 SQL')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'sql-join-types';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-aggregate-group', '聚合、分组与 HAVING', 3,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '关系模型与 SQL'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-aggregate-group');
UPDATE lesson SET title = '聚合、分组与 HAVING', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '关系模型与 SQL')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'sql-aggregate-group';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-ddl-constraints', '建表、主键与约束', 1,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '建表与约束'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-ddl-constraints');
UPDATE lesson SET title = '建表、主键与约束', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '建表与约束')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'sql-ddl-constraints';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-index-basics', '索引：什么时候建，什么时候白建', 2,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '建表与约束'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-index-basics');
UPDATE lesson SET title = '索引：什么时候建，什么时候白建', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '建表与约束')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'sql-index-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-entity-mapping', '@Entity 与字段映射', 1,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实体映射'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-entity-mapping');
UPDATE lesson SET title = '@Entity 与字段映射', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '实体映射')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-entity-mapping';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-relations', '一对一、一对多、多对多怎么摆', 2,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实体映射'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-relations');
UPDATE lesson SET title = '一对一、一对多、多对多怎么摆', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '实体映射')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-relations';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-nplusone', '实体映射与 N+1', 3,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实体映射'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-nplusone');
UPDATE lesson SET title = '实体映射与 N+1', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '实体映射')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-nplusone';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-repository', 'Spring Data 方法命名与 @Query', 1,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Repository 与查询'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-repository');
UPDATE lesson SET title = 'Spring Data 方法命名与 @Query', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Repository 与查询')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-repository';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-pagination-sort', '分页、排序与总数', 2,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Repository 与查询'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-pagination-sort');
UPDATE lesson SET title = '分页、排序与总数', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Repository 与查询')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-pagination-sort';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-projection', '投影与只读查询', 3,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Repository 与查询'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-projection');
UPDATE lesson SET title = '投影与只读查询', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Repository 与查询')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-projection';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-transaction-flush', '事务与 flush 时机', 1,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '事务与并发'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-transaction-flush');
UPDATE lesson SET title = '事务与 flush 时机', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '事务与并发')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-transaction-flush';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-locking', '乐观锁与悲观锁', 2,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '事务与并发'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-locking');
UPDATE lesson SET title = '乐观锁与悲观锁', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '事务与并发')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-locking';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-batch-insert', '批量写入', 1,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '性能与陷阱'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-batch-insert');
UPDATE lesson SET title = '批量写入', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '性能与陷阱')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-batch-insert';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-lazy-loading', '懒加载与游离态', 2,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '性能与陷阱'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-lazy-loading');
UPDATE lesson SET title = '懒加载与游离态', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '性能与陷阱')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-lazy-loading';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-slow-query', '慢查询定位', 3,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '性能与陷阱'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-slow-query');
UPDATE lesson SET title = '慢查询定位', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '性能与陷阱')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'sql-slow-query';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-schema-migration', '版本化数据库迁移', 1,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '迁移与演进'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-schema-migration');
UPDATE lesson SET title = '版本化数据库迁移', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '迁移与演进')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'sql-schema-migration';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-online-ddl', '在线改表与兼容性', 2,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '迁移与演进'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-online-ddl');
UPDATE lesson SET title = '在线改表与兼容性', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '迁移与演进')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'sql-online-ddl';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-repository-test', '仓储层测试', 1,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '测试与排错'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-repository-test');
UPDATE lesson SET title = '仓储层测试', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '测试与排错')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'jpa-repository-test';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-debug-logging', 'SQL 日志与参数绑定', 2,
       'https://docs.spring.io/spring-data/jpa/reference/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '测试与排错'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-debug-logging');
UPDATE lesson SET title = 'SQL 日志与参数绑定', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '测试与排错')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sql-jpa-basics') AND slug = 'sql-debug-logging';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'SQL 的书写顺序和执行顺序不是一回事。你写的是 SELECT ... FROM ... WHERE ... GROUP BY ... HAVING ... ORDER BY ... LIMIT，数据库实际按 FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT 执行。这条差异解释了很多「为什么这里不能用别名」的疑问：SELECT 里起的别名，WHERE 阶段还不存在，所以 WHERE 只能用原始列名。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'SQL 的书写顺序和执行顺序不是一回事。你写的是 SELECT ... FROM ... WHERE ... GROUP BY ... HAVING ... ORDER BY ... LIMIT，数据库实际按 FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT 执行。这条差异解释了很多「为什么这里不能用别名」的疑问：SELECT 里起的别名，WHERE 阶段还不存在，所以 WHERE 只能用原始列名。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '一条看得懂执行顺序的查询',
       'SELECT c.id,
       c.name,
       COUNT(o.id)          AS order_count,
       COALESCE(SUM(o.amount), 0) AS total_amount
FROM customer c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE c.status = ''ACTIVE''
  AND c.created_at >= ''2026-01-01''
GROUP BY c.id, c.name
HAVING COUNT(o.id) > 0
ORDER BY total_amount DESC
LIMIT 20;', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '一条看得懂执行顺序的查询', body_md = 'SELECT c.id,
       c.name,
       COUNT(o.id)          AS order_count,
       COALESCE(SUM(o.amount), 0) AS total_amount
FROM customer c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE c.status = ''ACTIVE''
  AND c.created_at >= ''2026-01-01''
GROUP BY c.id, c.name
HAVING COUNT(o.id) > 0
ORDER BY total_amount DESC
LIMIT 20;'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'LEFT JOIN 与 INNER JOIN 的差别只看一件事：左表没有匹配行时，要不要保留。LEFT JOIN 保留，右表字段全为 NULL；INNER JOIN 直接丢掉。两者最容易被误用的是「在 WHERE 里过滤右表」——写成 WHERE o.status = ''PAID'' 会把 LEFT JOIN 退化成 INNER JOIN，因为 NULL 与任何值比较都不成立。要保留左表就必须把条件挪到 ON 里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'LEFT JOIN 与 INNER JOIN 的差别只看一件事：左表没有匹配行时，要不要保留。LEFT JOIN 保留，右表字段全为 NULL；INNER JOIN 直接丢掉。两者最容易被误用的是「在 WHERE 里过滤右表」——写成 WHERE o.status = ''PAID'' 会把 LEFT JOIN 退化成 INNER JOIN，因为 NULL 与任何值比较都不成立。要保留左表就必须把条件挪到 ON 里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'JOIN 之后行数怎么变',
       '| 写法 | 左表无匹配 | 结果行数 | 常见用途 |
| --- | --- | --- | --- |
| INNER JOIN | 丢弃 | 只留匹配 | 需要两边都存在的关联 |
| LEFT JOIN | 保留，右表为 NULL | 至少等于左表行数 | 主表驱动，附属信息可选 |
| RIGHT JOIN | 保留右表 | 至少等于右表行数 | 少用，调换顺序写 LEFT 更易读 |
| FULL JOIN | 两边都保留 | 并集 | 对账、差异比对 |
| CROSS JOIN | 笛卡尔积 | 左 × 右 | 生成日期序列等场景 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'JOIN 之后行数怎么变', body_md = '| 写法 | 左表无匹配 | 结果行数 | 常见用途 |
| --- | --- | --- | --- |
| INNER JOIN | 丢弃 | 只留匹配 | 需要两边都存在的关联 |
| LEFT JOIN | 保留，右表为 NULL | 至少等于左表行数 | 主表驱动，附属信息可选 |
| RIGHT JOIN | 保留右表 | 至少等于右表行数 | 少用，调换顺序写 LEFT 更易读 |
| FULL JOIN | 两边都保留 | 并集 | 对账、差异比对 |
| CROSS JOIN | 笛卡尔积 | 左 × 右 | 生成日期序列等场景 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'JOIN 条件放 ON，过滤条件看语义',
       '判断标准：这个条件是用来「决定怎么关联」还是「决定保留哪些结果」。关联条件（o.customer_id = c.id 且 o.status = PAID）放 ON；对最终结果的过滤（c.status = ACTIVE）放 WHERE。放错了不一定报错，但结果会悄悄不对。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'JOIN 条件放 ON，过滤条件看语义', body_md = '判断标准：这个条件是用来「决定怎么关联」还是「决定保留哪些结果」。关联条件（o.customer_id = c.id 且 o.status = PAID）放 ON；对最终结果的过滤（c.status = ACTIVE）放 WHERE。放错了不一定报错，但结果会悄悄不对。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-select-where') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JOIN 的本质是「按条件把两张表的行配对」，配对不上怎么办由 JOIN 类型决定。把这四种类型想成集合运算，比背语法更容易记住：INNER 是交集，LEFT 是左全集，RIGHT 是右全集，FULL 是并集。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JOIN 的本质是「按条件把两张表的行配对」，配对不上怎么办由 JOIN 类型决定。把这四种类型想成集合运算，比背语法更容易记住：INNER 是交集，LEFT 是左全集，RIGHT 是右全集，FULL 是并集。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, '四种 JOIN 各自保留哪部分行',
       'sql-join-types', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = '四种 JOIN 各自保留哪部分行', body_md = 'sql-join-types'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '实际工作里 80% 的查询是 INNER 和 LEFT，另外 20% 里最常被需要的是「找差异」——用 LEFT JOIN + WHERE 右表主键 IS NULL 找出「有用户但没下过单」，这比 NOT IN 更安全，因为 NOT IN 遇到子查询里的 NULL 会整条返回空结果集（NULL 参与比较的结果是 UNKNOWN，不是 TRUE）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '实际工作里 80% 的查询是 INNER 和 LEFT，另外 20% 里最常被需要的是「找差异」——用 LEFT JOIN + WHERE 右表主键 IS NULL 找出「有用户但没下过单」，这比 NOT IN 更安全，因为 NOT IN 遇到子查询里的 NULL 会整条返回空结果集（NULL 参与比较的结果是 UNKNOWN，不是 TRUE）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三种「找不存在」的写法',
       '| 写法 | 语义 | 注意 |
| --- | --- | --- |
| LEFT JOIN ... IS NULL | 反连接 | 最稳，能走索引 |
| NOT EXISTS | 反连接 | 语义清晰，子查询可关联外层 |
| NOT IN | 反连接 | 子查询结果含 NULL 时整体返回空 |
| 外键约束 | 数据库层保证 | 有约束就不需要查了，但影响写入性能 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种「找不存在」的写法', body_md = '| 写法 | 语义 | 注意 |
| --- | --- | --- |
| LEFT JOIN ... IS NULL | 反连接 | 最稳，能走索引 |
| NOT EXISTS | 反连接 | 语义清晰，子查询可关联外层 |
| NOT IN | 反连接 | 子查询结果含 NULL 时整体返回空 |
| 外键约束 | 数据库层保证 | 有约束就不需要查了，但影响写入性能 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '多表 JOIN 要控制规模',
       '三张表 JOIN 还看得懂，五张就开始出错。判断是否失控的信号：同一个表被 JOIN 两次（往往是自关联查层级）、结果需要 DISTINCT 去重（说明笛卡尔积了）、或者 EXPLAIN 里出现 Using temporary。这时候该考虑拆成多次查询在应用层拼装，数据库不是越少交互越好，可读性也是成本。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '多表 JOIN 要控制规模', body_md = '三张表 JOIN 还看得懂，五张就开始出错。判断是否失控的信号：同一个表被 JOIN 两次（往往是自关联查层级）、结果需要 DISTINCT 去重（说明笛卡尔积了）、或者 EXPLAIN 里出现 Using temporary。这时候该考虑拆成多次查询在应用层拼装，数据库不是越少交互越好，可读性也是成本。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-join-types') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '聚合函数把多行压成一行：COUNT 计数、SUM 求和、AVG 平均、MAX/MIN 取极值。GROUP BY 决定「按什么维度压」，HAVING 在压完之后过滤。这里最经典的错误是「SELECT 了没参与分组的列」——MySQL 默认允许并随机返回一个值，PostgreSQL 直接报错。这种「MySQL 能跑、换库就炸」的写法在生产环境是定时炸弹。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '聚合函数把多行压成一行：COUNT 计数、SUM 求和、AVG 平均、MAX/MIN 取极值。GROUP BY 决定「按什么维度压」，HAVING 在压完之后过滤。这里最经典的错误是「SELECT 了没参与分组的列」——MySQL 默认允许并随机返回一个值，PostgreSQL 直接报错。这种「MySQL 能跑、换库就炸」的写法在生产环境是定时炸弹。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', 'COUNT 的三种写法差别很大',
       '-- COUNT(*)：数行数，包括全 NULL 行
SELECT COUNT(*) FROM orders WHERE status = ''PAID'';

-- COUNT(列)：只数该列非 NULL 的行
SELECT COUNT(coupon_id) FROM orders WHERE status = ''PAID'';

-- COUNT(DISTINCT 列)：去重后计数，常用于「有多少个不同用户下单」
SELECT COUNT(DISTINCT customer_id) FROM orders WHERE status = ''PAID'';

-- 按天统计，注意日期截断写法各库不同
SELECT DATE(created_at) AS d, COUNT(*) AS cnt, SUM(amount) AS amt
FROM orders
WHERE created_at >= ''2026-11-01''
GROUP BY DATE(created_at)
HAVING SUM(amount) > 10000
ORDER BY d;', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = 'COUNT 的三种写法差别很大', body_md = '-- COUNT(*)：数行数，包括全 NULL 行
SELECT COUNT(*) FROM orders WHERE status = ''PAID'';

-- COUNT(列)：只数该列非 NULL 的行
SELECT COUNT(coupon_id) FROM orders WHERE status = ''PAID'';

-- COUNT(DISTINCT 列)：去重后计数，常用于「有多少个不同用户下单」
SELECT COUNT(DISTINCT customer_id) FROM orders WHERE status = ''PAID'';

-- 按天统计，注意日期截断写法各库不同
SELECT DATE(created_at) AS d, COUNT(*) AS cnt, SUM(amount) AS amt
FROM orders
WHERE created_at >= ''2026-11-01''
GROUP BY DATE(created_at)
HAVING SUM(amount) > 10000
ORDER BY d;'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'COUNT(*) 在 InnoDB 里是一次索引扫描，不是「数一遍数据再返回」，所以大表上很慢，这也是分页时「查总数」往往比「查数据」还慢的原因。如果总数只用于展示「约多少条」，可以用近似值或缓存；如果要精确，就把 COUNT 和列表查询分开，不要在主查询里 JOIN 一堆表再 COUNT。另一个细节：COUNT(*) 会选最小的索引扫描，所以建一个窄的二级索引能让 COUNT 快不少。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'COUNT(*) 在 InnoDB 里是一次索引扫描，不是「数一遍数据再返回」，所以大表上很慢，这也是分页时「查总数」往往比「查数据」还慢的原因。如果总数只用于展示「约多少条」，可以用近似值或缓存；如果要精确，就把 COUNT 和列表查询分开，不要在主查询里 JOIN 一堆表再 COUNT。另一个细节：COUNT(*) 会选最小的索引扫描，所以建一个窄的二级索引能让 COUNT 快不少。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'NULL 在聚合里的表现',
       '| 表达式 | 输入含 NULL 时 | 说明 |
| --- | --- | --- |
| COUNT(*) | 照样计数 | 数行，不看列 |
| COUNT(col) | 跳过 NULL 行 | 易与 COUNT(*) 混淆 |
| SUM(col) | 忽略 NULL | 全 NULL 时返回 NULL 而非 0 |
| AVG(col) | 分母不含 NULL | 平均值会被抬高 |
| MAX/MIN | 忽略 NULL | 全 NULL 返回 NULL |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'NULL 在聚合里的表现', body_md = '| 表达式 | 输入含 NULL 时 | 说明 |
| --- | --- | --- |
| COUNT(*) | 照样计数 | 数行，不看列 |
| COUNT(col) | 跳过 NULL 行 | 易与 COUNT(*) 混淆 |
| SUM(col) | 忽略 NULL | 全 NULL 时返回 NULL 而非 0 |
| AVG(col) | 分母不含 NULL | 平均值会被抬高 |
| MAX/MIN | 忽略 NULL | 全 NULL 返回 NULL |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'SUM 结果为 NULL 要兜底',
       '没有数据时 SUM 返回 NULL，直接拿去做加法会污染整列（NULL + 任何数 = NULL）。统计类查询统一用 COALESCE(SUM(x), 0)，前端拿到 0 而不是 null，能省掉一堆判空。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'SUM 结果为 NULL 要兜底', body_md = '没有数据时 SUM 返回 NULL，直接拿去做加法会污染整列（NULL + 任何数 = NULL）。统计类查询统一用 COALESCE(SUM(x), 0)，前端拿到 0 而不是 null，能省掉一堆判空。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-aggregate-group') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '建表时决定的不是「现在存什么」，而是「未来几年数据能长成什么样」。主键、唯一约束、非空、外键、默认值这五样，是把业务规则写进数据库的机会——写在数据库里的规则不会被某个忘记校验的接口绕过。代价是约束检查有性能开销，所以高并发写入的表常常只保留主键与非空，把唯一性交给应用层加分布式锁。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '建表时决定的不是「现在存什么」，而是「未来几年数据能长成什么样」。主键、唯一约束、非空、外键、默认值这五样，是把业务规则写进数据库的机会——写在数据库里的规则不会被某个忘记校验的接口绕过。代价是约束检查有性能开销，所以高并发写入的表常常只保留主键与非空，把唯一性交给应用层加分布式锁。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '一张考虑周全的表',
       'CREATE TABLE orders (
    id            BIGINT       NOT NULL AUTO_INCREMENT,
    order_no      VARCHAR(32)  NOT NULL,
    customer_id   BIGINT       NOT NULL,
    amount        BIGINT       NOT NULL COMMENT ''金额，单位分'',
    status        VARCHAR(16)  NOT NULL DEFAULT ''CREATED'',
    created_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
                               ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uk_order_no (order_no),
    KEY idx_customer_created (customer_id, created_at),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customer (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '一张考虑周全的表', body_md = 'CREATE TABLE orders (
    id            BIGINT       NOT NULL AUTO_INCREMENT,
    order_no      VARCHAR(32)  NOT NULL,
    customer_id   BIGINT       NOT NULL,
    amount        BIGINT       NOT NULL COMMENT ''金额，单位分'',
    status        VARCHAR(16)  NOT NULL DEFAULT ''CREATED'',
    created_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
                               ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uk_order_no (order_no),
    KEY idx_customer_created (customer_id, created_at),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customer (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '几个刻意的选择。金额用 BIGINT 存分而不是 DECIMAL 或 FLOAT：浮点会有精度误差，DECIMAL 在 Java 里要映射 BigDecimal，而「分」是整数，运算不会错。时间用 DATETIME(3) 而不是 TIMESTAMP：TIMESTAMP 有时区转换与 2038 年上限，DATETIME 存的是字面值，跨时区展示交给应用层。字符集用 utf8mb4 而不是 utf8：MySQL 的 utf8 是残缺的三字节版本，存 emoji 会报错。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '几个刻意的选择。金额用 BIGINT 存分而不是 DECIMAL 或 FLOAT：浮点会有精度误差，DECIMAL 在 Java 里要映射 BigDecimal，而「分」是整数，运算不会错。时间用 DATETIME(3) 而不是 TIMESTAMP：TIMESTAMP 有时区转换与 2038 年上限，DATETIME 存的是字面值，跨时区展示交给应用层。字符集用 utf8mb4 而不是 utf8：MySQL 的 utf8 是残缺的三字节版本，存 emoji 会报错。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '约束的取舍',
       '| 约束 | 保证什么 | 代价 | 建议 |
| --- | --- | --- | --- |
| PRIMARY KEY | 唯一且非空，聚簇索引 | 无（必需） | 用自增或雪花 id，别用业务字段 |
| UNIQUE | 唯一性 | 写入时多一次索引检查 | 业务唯一键必加 |
| NOT NULL | 不允许未知 | 无 | 尽量都加，NULL 会让索引与比较变复杂 |
| FOREIGN KEY | 引用完整性 | 写父表要检查子表，高并发下是锁热点 | 金融/核心表加，日志类表可省 |
| CHECK | 值域 | 8.0 前不生效 | 8.0.16 后可用，但应用层校验更灵活 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '约束的取舍', body_md = '| 约束 | 保证什么 | 代价 | 建议 |
| --- | --- | --- | --- |
| PRIMARY KEY | 唯一且非空，聚簇索引 | 无（必需） | 用自增或雪花 id，别用业务字段 |
| UNIQUE | 唯一性 | 写入时多一次索引检查 | 业务唯一键必加 |
| NOT NULL | 不允许未知 | 无 | 尽量都加，NULL 会让索引与比较变复杂 |
| FOREIGN KEY | 引用完整性 | 写父表要检查子表，高并发下是锁热点 | 金融/核心表加，日志类表可省 |
| CHECK | 值域 | 8.0 前不生效 | 8.0.16 后可用，但应用层校验更灵活 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '主键别用业务字段',
       '用身份证号、手机号、订单号做主键，一旦业务规则变了（允许改手机号）就要改主键，而主键是聚簇索引的键，改一次等于重建整张表。正确姿势是自增 id 或雪花 id 做物理主键，业务唯一键做成 UNIQUE 索引。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '主键别用业务字段', body_md = '用身份证号、手机号、订单号做主键，一旦业务规则变了（允许改手机号）就要改主键，而主键是聚簇索引的键，改一次等于重建整张表。正确姿势是自增 id 或雪花 id 做物理主键，业务唯一键做成 UNIQUE 索引。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-ddl-constraints') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '索引是用空间和写入成本换查询速度。B+ 树索引把「按某列找行」从全表扫描变成树高次数的查找，代价是每次 INSERT/UPDATE/DELETE 都要维护索引，且索引占磁盘。所以「给每个查询字段都建索引」是错的，索引应该由真实的慢查询驱动，而不是由字段列表驱动。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '索引是用空间和写入成本换查询速度。B+ 树索引把「按某列找行」从全表扫描变成树高次数的查找，代价是每次 INSERT/UPDATE/DELETE 都要维护索引，且索引占磁盘。所以「给每个查询字段都建索引」是错的，索引应该由真实的慢查询驱动，而不是由字段列表驱动。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '联合索引的列序决定它能不能用上',
       '-- 联合索引按 (a, b, c) 建，能支持：
--   WHERE a=?                 ✓
--   WHERE a=? AND b=?         ✓
--   WHERE a=? AND b=? AND c=? ✓
--   WHERE b=?                 ✗（跳过了最左列 a）
--   WHERE a=? AND c=?         △（只能用到 a，c 用不上，但能走索引下推）
CREATE INDEX idx_abc ON t (a, b, c);

-- 让索引失效的常见写法
SELECT * FROM t WHERE DATE(created_at) = ''2026-12-01'';  -- 函数包住列
SELECT * FROM t WHERE name LIKE ''%键盘'';                -- 前导通配
SELECT * FROM t WHERE status + 1 = 2;                   -- 列参与运算
SELECT * FROM t WHERE phone = 13800000000;              -- 类型不匹配（列是字符串）', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '联合索引的列序决定它能不能用上', body_md = '-- 联合索引按 (a, b, c) 建，能支持：
--   WHERE a=?                 ✓
--   WHERE a=? AND b=?         ✓
--   WHERE a=? AND b=? AND c=? ✓
--   WHERE b=?                 ✗（跳过了最左列 a）
--   WHERE a=? AND c=?         △（只能用到 a，c 用不上，但能走索引下推）
CREATE INDEX idx_abc ON t (a, b, c);

-- 让索引失效的常见写法
SELECT * FROM t WHERE DATE(created_at) = ''2026-12-01'';  -- 函数包住列
SELECT * FROM t WHERE name LIKE ''%键盘'';                -- 前导通配
SELECT * FROM t WHERE status + 1 = 2;                   -- 列参与运算
SELECT * FROM t WHERE phone = 13800000000;              -- 类型不匹配（列是字符串）'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '最左前缀原则不是「必须从第一列开始用」，而是「必须从第一列开始连续使用」。范围查询会截断后面的列：WHERE a > 10 AND b = 1 里 b 用不上索引的有序性，只能靠索引下推做过滤。所以联合索引的列序应该按「等值在前、范围在后、排序列紧跟等值列」来排。覆盖索引（查询的列全在索引里）能避免回表，是最划算的优化之一。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '最左前缀原则不是「必须从第一列开始用」，而是「必须从第一列开始连续使用」。范围查询会截断后面的列：WHERE a > 10 AND b = 1 里 b 用不上索引的有序性，只能靠索引下推做过滤。所以联合索引的列序应该按「等值在前、范围在后、排序列紧跟等值列」来排。覆盖索引（查询的列全在索引里）能避免回表，是最划算的优化之一。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '该建与不该建',
       '| 情况 | 建议 | 理由 |
| --- | --- | --- |
| 高频等值查询的列 | 建 | 命中率高 |
| 范围查询 + 排序 | 建联合索引，范围列放最后 | 避免 filesort |
| 区分度极低的列（性别、状态） | 一般不单独建 | 回表成本高于扫描 |
| 频繁更新的列 | 慎建 | 每次更新都要维护索引 |
| 长文本、大字段 | 不建，或建前缀索引 | 索引体积过大 |
| 已有联合索引的前缀列 | 不重复建 | (a,b) 已覆盖 a 的查询 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '该建与不该建', body_md = '| 情况 | 建议 | 理由 |
| --- | --- | --- |
| 高频等值查询的列 | 建 | 命中率高 |
| 范围查询 + 排序 | 建联合索引，范围列放最后 | 避免 filesort |
| 区分度极低的列（性别、状态） | 一般不单独建 | 回表成本高于扫描 |
| 频繁更新的列 | 慎建 | 每次更新都要维护索引 |
| 长文本、大字段 | 不建，或建前缀索引 | 索引体积过大 |
| 已有联合索引的前缀列 | 不重复建 | (a,b) 已覆盖 a 的查询 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '用 EXPLAIN 而不是猜',
       'EXPLAIN 看三列就够判断：type（ALL 是全表扫描，ref/range 是走索引）、key（实际用了哪个索引，NULL 就是没用上）、rows（预估扫描行数）。再配合 Extra：Using filesort 说明排序没走索引，Using temporary 说明用了临时表。优化前后对比这三项，比「感觉快了」可靠。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用 EXPLAIN 而不是猜', body_md = 'EXPLAIN 看三列就够判断：type（ALL 是全表扫描，ref/range 是走索引）、key（实际用了哪个索引，NULL 就是没用上）、rows（预估扫描行数）。再配合 Extra：Using filesort 说明排序没走索引，Using temporary 说明用了临时表。优化前后对比这三项，比「感觉快了」可靠。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-index-basics') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JPA 实体是「数据库表在内存里的镜像」，但两者不该一比一硬绑。实体的第一职责是被持久化，第二职责才是携带数据，所以它不该直接当接口的返回值（会带来懒加载序列化问题），也不该承载业务方法（会让实体变成上帝对象）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JPA 实体是「数据库表在内存里的镜像」，但两者不该一比一硬绑。实体的第一职责是被持久化，第二职责才是携带数据，所以它不该直接当接口的返回值（会带来懒加载序列化问题），也不该承载业务方法（会让实体变成上帝对象）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一个规矩的实体',
       '@Entity
@Table(name = "orders")
public class Order {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 32)
    private String orderNo;

    @Column(nullable = false)
    private long amount;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 16)
    private OrderStatus status;

    @Version
    private long version;

    protected Order() {
        // JPA 需要无参构造器，用 protected 防止外部乱 new
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一个规矩的实体', body_md = '@Entity
@Table(name = "orders")
public class Order {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 32)
    private String orderNo;

    @Column(nullable = false)
    private long amount;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 16)
    private OrderStatus status;

    @Version
    private long version;

    protected Order() {
        // JPA 需要无参构造器，用 protected 防止外部乱 new
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '枚举映射必须写 EnumType.STRING，默认的 ORDINAL 存的是序号，一旦有人在枚举中间插了一个值，历史数据的含义全部错位，而且不报错。这是 JPA 里最危险的一个默认值。另外 @Version 是乐观锁的钩子，加上它以后每次更新都会带 version 条件，并发修改时抛 OptimisticLockException 而不是静默覆盖。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '枚举映射必须写 EnumType.STRING，默认的 ORDINAL 存的是序号，一旦有人在枚举中间插了一个值，历史数据的含义全部错位，而且不报错。这是 JPA 里最危险的一个默认值。另外 @Version 是乐观锁的钩子，加上它以后每次更新都会带 version 条件，并发修改时抛 OptimisticLockException 而不是静默覆盖。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '字段映射常见坑',
       '| 场景 | 错误写法 | 正确做法 |
| --- | --- | --- |
| 枚举 | 默认 ORDINAL | @Enumerated(EnumType.STRING) |
| 金额 | double / float | long（分）或 BigDecimal |
| 时间 | java.util.Date | Instant / LocalDateTime |
| 大文本 | @Column 不指定 | @Lob 或 columnDefinition = "TEXT" |
| 字段名与关键字冲突 | 直接映射 order | @Column(name = "`order`") 或改名 |
| 布尔 | 用 char(1) 存 Y/N | boolean + 转换器 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '字段映射常见坑', body_md = '| 场景 | 错误写法 | 正确做法 |
| --- | --- | --- |
| 枚举 | 默认 ORDINAL | @Enumerated(EnumType.STRING) |
| 金额 | double / float | long（分）或 BigDecimal |
| 时间 | java.util.Date | Instant / LocalDateTime |
| 大文本 | @Column 不指定 | @Lob 或 columnDefinition = "TEXT" |
| 字段名与关键字冲突 | 直接映射 order | @Column(name = "`order`") 或改名 |
| 布尔 | 用 char(1) 存 Y/N | boolean + 转换器 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别让实体承担 DTO 职责',
       '实体里有懒加载关联，直接序列化成 JSON 会触发 N+1 或 LazyInitializationException；实体里加了 @JsonIgnore 又会污染领域模型。正确做法是查询时用投影或 DTO 构造器表达式，实体只在仓储层内部流转。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别让实体承担 DTO 职责', body_md = '实体里有懒加载关联，直接序列化成 JSON 会触发 N+1 或 LazyInitializationException；实体里加了 @JsonIgnore 又会污染领域模型。正确做法是查询时用投影或 DTO 构造器表达式，实体只在仓储层内部流转。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-entity-mapping') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '关联映射只有三件事要定：谁是关系的维护方（有 @JoinColumn 的一方）、加载策略（懒还是急）、级联行为。默认规则是「多的一方维护外键」，因为外键在多的那一侧。双向关联必须指定 mappedBy，否则 JPA 会以为这是两条独立的关系，建出两张中间表。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '关联映射只有三件事要定：谁是关系的维护方（有 @JoinColumn 的一方）、加载策略（懒还是急）、级联行为。默认规则是「多的一方维护外键」，因为外键在多的那一侧。双向关联必须指定 mappedBy，否则 JPA 会以为这是两条独立的关系，建出两张中间表。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一对多的双向映射',
       '@Entity
public class Order {

    @Id private Long id;

    // 一方用 mappedBy，表示「关系由 OrderItem.order 维护」，自己不产生外键列
    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<OrderItem> items = new ArrayList<>();

    public void addItem(OrderItem item) {
        items.add(item);
        item.setOrder(this);   // 双向关系必须两边都设，否则内存里不一致
    }
}

@Entity
public class OrderItem {

    @Id private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一对多的双向映射', body_md = '@Entity
public class Order {

    @Id private Long id;

    // 一方用 mappedBy，表示「关系由 OrderItem.order 维护」，自己不产生外键列
    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<OrderItem> items = new ArrayList<>();

    public void addItem(OrderItem item) {
        items.add(item);
        item.setOrder(this);   // 双向关系必须两边都设，否则内存里不一致
    }
}

@Entity
public class OrderItem {

    @Id private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '@ManyToOne 默认是 EAGER，@OneToMany 默认是 LAZY——这个不对称的默认值坑了很多人：查一个 OrderItem 会顺带把 Order 查出来，再查 Order 里的 items 又是一批查询。统一改成 LAZY，然后在需要的地方用 JOIN FETCH 或 @EntityGraph 一次性取回，比全局 EAGER 可控得多。多对多要格外小心：中间表在 JPA 里不可见，想给关系加字段（比如「加入时间」）就必须显式建一个中间实体。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '@ManyToOne 默认是 EAGER，@OneToMany 默认是 LAZY——这个不对称的默认值坑了很多人：查一个 OrderItem 会顺带把 Order 查出来，再查 Order 里的 items 又是一批查询。统一改成 LAZY，然后在需要的地方用 JOIN FETCH 或 @EntityGraph 一次性取回，比全局 EAGER 可控得多。多对多要格外小心：中间表在 JPA 里不可见，想给关系加字段（比如「加入时间」）就必须显式建一个中间实体。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '关联类型与默认值',
       '| 注解 | 外键在哪 | 默认加载 | 建议 |
| --- | --- | --- | --- |
| @ManyToOne | 本表 | EAGER | 改 LAZY，用 EntityGraph 按需取 |
| @OneToMany | 对方表 | LAZY | 保持 LAZY，注意集合大小 |
| @OneToOne | 任一侧 | EAGER | 改 LAZY，共享主键更省一次查询 |
| @ManyToMany | 中间表 | LAZY | 尽量避免，改为中间实体 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '关联类型与默认值', body_md = '| 注解 | 外键在哪 | 默认加载 | 建议 |
| --- | --- | --- | --- |
| @ManyToOne | 本表 | EAGER | 改 LAZY，用 EntityGraph 按需取 |
| @OneToMany | 对方表 | LAZY | 保持 LAZY，注意集合大小 |
| @OneToOne | 任一侧 | EAGER | 改 LAZY，共享主键更省一次查询 |
| @ManyToMany | 中间表 | LAZY | 尽量避免，改为中间实体 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '集合不要用 List 配 @OneToMany 去重',
       '一对多用 List 时，Hibernate 删除一个元素再插入会做「全删再全插」，日志里能看到一堆 DELETE。换成 Set 能避免重复插入，但会带来 hashCode 问题（实体未持久化时 id 为 null）。更稳的做法是让子表自己维护关系，父表只读。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '集合不要用 List 配 @OneToMany 去重', body_md = '一对多用 List 时，Hibernate 删除一个元素再插入会做「全删再全插」，日志里能看到一堆 DELETE。换成 Set 能避免重复插入，但会带来 hashCode 问题（实体未持久化时 id 为 null）。更稳的做法是让子表自己维护关系，父表只读。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-relations') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'N+1 是 ORM 最经典的性能问题：查 1 次主表拿到 N 条记录，然后为了每条的关联字段再查 N 次，总共 N+1 次查询。它不会报错，单条数据测试也看不出问题，只有数据量上来才暴露成「列表页要 3 秒」。根因是懒加载：关联对象在被访问时才去查库，而循环访问就把懒加载放大成了 N 次往返。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'N+1 是 ORM 最经典的性能问题：查 1 次主表拿到 N 条记录，然后为了每条的关联字段再查 N 次，总共 N+1 次查询。它不会报错，单条数据测试也看不出问题，只有数据量上来才暴露成「列表页要 3 秒」。根因是懒加载：关联对象在被访问时才去查库，而循环访问就把懒加载放大成了 N 次往返。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三种消除 N+1 的写法',
       '// 1. JOIN FETCH：一条 SQL 把关联一起查出来
//    @Query("select o from Order o join fetch o.items where o.status = :status")
//    List<Order> findWithItems(OrderStatus status);

// 2. @EntityGraph：不改 JPQL，声明式指定要一起取的关联
@EntityGraph(attributePaths = {"items"})
List<Order> findByStatus(OrderStatus status);

// 3. 批量抓取：设置 batch size，把 N 次合并成 N/batch 次
//    spring.jpa.properties.hibernate.default_batch_fetch_size=50

// 反例：循环里访问懒加载集合
for (Order o : orders) {
    total += o.getItems().size();   // 每次都在查库
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三种消除 N+1 的写法', body_md = '// 1. JOIN FETCH：一条 SQL 把关联一起查出来
//    @Query("select o from Order o join fetch o.items where o.status = :status")
//    List<Order> findWithItems(OrderStatus status);

// 2. @EntityGraph：不改 JPQL，声明式指定要一起取的关联
@EntityGraph(attributePaths = {"items"})
List<Order> findByStatus(OrderStatus status);

// 3. 批量抓取：设置 batch size，把 N 次合并成 N/batch 次
//    spring.jpa.properties.hibernate.default_batch_fetch_size=50

// 反例：循环里访问懒加载集合
for (Order o : orders) {
    total += o.getItems().size();   // 每次都在查库
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'JOIN FETCH 配分页是个陷阱：一对多 JOIN 之后行数会翻倍，Hibernate 只能把全部结果查回内存再分页（日志里出现 firstResult/maxResults specified with collection fetch），数据量大时直接 OOM。正确做法是「先分页查主表 id，再用 IN 查关联」，或者用 @BatchSize。另一个判断技巧：打开 SQL 日志，如果看到结构相同、只有参数不同的语句连续重复，基本就是 N+1。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JOIN FETCH 配分页是个陷阱：一对多 JOIN 之后行数会翻倍，Hibernate 只能把全部结果查回内存再分页（日志里出现 firstResult/maxResults specified with collection fetch），数据量大时直接 OOM。正确做法是「先分页查主表 id，再用 IN 查关联」，或者用 @BatchSize。另一个判断技巧：打开 SQL 日志，如果看到结构相同、只有参数不同的语句连续重复，基本就是 N+1。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三种方案的取舍',
       '| 方案 | 查询次数 | 适用 | 限制 |
| --- | --- | --- | --- |
| JOIN FETCH | 1 | 单条详情、关联数据量小 | 不能与分页同用（集合关联） |
| @EntityGraph | 1 | 命名查询、Repository 方法 | 同样受分页限制 |
| batch fetch size | N/batch + 1 | 列表页、关联多 | 仍有多次往返，但可接受 |
| 手动两次查询 | 2 | 复杂场景 | 需要在应用层拼装 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种方案的取舍', body_md = '| 方案 | 查询次数 | 适用 | 限制 |
| --- | --- | --- | --- |
| JOIN FETCH | 1 | 单条详情、关联数据量小 | 不能与分页同用（集合关联） |
| @EntityGraph | 1 | 命名查询、Repository 方法 | 同样受分页限制 |
| batch fetch size | N/batch + 1 | 列表页、关联多 | 仍有多次往返，但可接受 |
| 手动两次查询 | 2 | 复杂场景 | 需要在应用层拼装 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '给 N+1 加一道自动检测',
       '测试环境里用 Hibernate 的 StatementInspector 或 p6spy 统计单次请求的 SQL 条数，超过阈值（比如 20）就打印告警。这比靠人肉 review 有效——N+1 往往是在加了一个 getter 调用之后就悄悄出现的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '给 N+1 加一道自动检测', body_md = '测试环境里用 Hibernate 的 StatementInspector 或 p6spy 统计单次请求的 SQL 条数，超过阈值（比如 20）就打印告警。这比靠人肉 review 有效——N+1 往往是在加了一个 getter 调用之后就悄悄出现的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-nplusone') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Spring Data JPA 最省事的能力是「按方法名生成查询」：findByStatusAndCreatedAtAfter 会被解析成对应的 JPQL。它适合简单条件，条件一多方法名就长得没法读（三四个 And 之后基本在猜）。判断标准是：方法名超过 40 个字符，就该换成 @Query 或 Specification。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Spring Data JPA 最省事的能力是「按方法名生成查询」：findByStatusAndCreatedAtAfter 会被解析成对应的 JPQL。它适合简单条件，条件一多方法名就长得没法读（三四个 And 之后基本在猜）。判断标准是：方法名超过 40 个字符，就该换成 @Query 或 Specification。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三类查询写法',
       'public interface OrderRepository extends JpaRepository<Order, Long> {

    // 1. 方法命名：简单条件用，可读性最好
    List<Order> findByCustomerIdAndStatusOrderByCreatedAtDesc(Long customerId, OrderStatus status);

    // 2. @Query：复杂 SQL，注意用命名参数而不是位置参数
    @Query("select o from Order o where o.amount between :min and :max "
           + "and (:status is null or o.status = :status)")
    Page<Order> search(@Param("min") long min, @Param("max") long max,
                       @Param("status") OrderStatus status, Pageable pageable);

    // 3. 原生 SQL：需要数据库特性时才用，注意它不走实体缓存
    @Query(value = "select * from orders where match(remark) against(:kw)", nativeQuery = true)
    List<Order> fullTextSearch(@Param("kw") String keyword);
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三类查询写法', body_md = 'public interface OrderRepository extends JpaRepository<Order, Long> {

    // 1. 方法命名：简单条件用，可读性最好
    List<Order> findByCustomerIdAndStatusOrderByCreatedAtDesc(Long customerId, OrderStatus status);

    // 2. @Query：复杂 SQL，注意用命名参数而不是位置参数
    @Query("select o from Order o where o.amount between :min and :max "
           + "and (:status is null or o.status = :status)")
    Page<Order> search(@Param("min") long min, @Param("max") long max,
                       @Param("status") OrderStatus status, Pageable pageable);

    // 3. 原生 SQL：需要数据库特性时才用，注意它不走实体缓存
    @Query(value = "select * from orders where match(remark) against(:kw)", nativeQuery = true)
    List<Order> fullTextSearch(@Param("kw") String keyword);
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '方法名解析有几个容易踩的规则：属性名必须和实体字段一致（不是数据库列名）；Or 的优先级和你想的不一样，findByAAndBOrC 会被解析成 (A and B) or C；In 集合为空时会生成 IN () 导致语法错，调用前要判空。@Query 里的「:status is null or 列 = :status」是可选的动态条件写法，但它会让索引失效（优化器无法确定参数），高并发场景要慎用，宁可拆成两个方法。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '方法名解析有几个容易踩的规则：属性名必须和实体字段一致（不是数据库列名）；Or 的优先级和你想的不一样，findByAAndBOrC 会被解析成 (A and B) or C；In 集合为空时会生成 IN () 导致语法错，调用前要判空。@Query 里的「:status is null or 列 = :status」是可选的动态条件写法，但它会让索引失效（优化器无法确定参数），高并发场景要慎用，宁可拆成两个方法。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '方法名前缀',
       '| 前缀 | 作用 | 返回值 |
| --- | --- | --- |
| find / read / get / query | 查询 | List、Optional、Page |
| count | 计数 | long |
| exists | 是否存在 | boolean |
| delete / remove | 删除 | long 或 void |
| 无前缀 + @Modifying | 更新 | int 影响行数 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '方法名前缀', body_md = '| 前缀 | 作用 | 返回值 |
| --- | --- | --- |
| find / read / get / query | 查询 | List、Optional、Page |
| count | 计数 | long |
| exists | 是否存在 | boolean |
| delete / remove | 删除 | long 或 void |
| 无前缀 + @Modifying | 更新 | int 影响行数 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '@Modifying 要配事务',
       '自定义 UPDATE/DELETE 的 @Query 必须加 @Modifying，且调用方法要有 @Transactional，否则抛 TransactionRequiredException。另外加上 clearAutomatically = true，让持久化上下文里的旧实体失效，不然紧接着查出来还是改之前的值。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '@Modifying 要配事务', body_md = '自定义 UPDATE/DELETE 的 @Query 必须加 @Modifying，且调用方法要有 @Transactional，否则抛 TransactionRequiredException。另外加上 clearAutomatically = true，让持久化上下文里的旧实体失效，不然紧接着查出来还是改之前的值。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Spring Data 的分页用 Pageable，返回 Page 对象里同时带数据与总数。它内部会执行两条 SQL：一条查数据（带 LIMIT），一条查总数（COUNT）。这就是为什么「分页接口比列表接口慢」——数据量大的表上，COUNT 往往比查数据本身还贵。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Spring Data 的分页用 Pageable，返回 Page 对象里同时带数据与总数。它内部会执行两条 SQL：一条查数据（带 LIMIT），一条查总数（COUNT）。这就是为什么「分页接口比列表接口慢」——数据量大的表上，COUNT 往往比查数据本身还贵。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '分页的正确用法',
       '// 页码从 0 开始，这是 Spring Data 的约定
Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
Page<Order> result = orderRepository.findByStatus(OrderStatus.PAID, pageable);

// 只需要数据、不需要总数时用 Slice，省掉那条 COUNT
Slice<Order> slice = orderRepository.findByStatus(OrderStatus.PAID, pageable);
boolean hasNext = slice.hasNext();

// 多字段排序：先按状态，再按时间
Sort sort = Sort.by(Sort.Order.asc("status"), Sort.Order.desc("createdAt"));', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '分页的正确用法', body_md = '// 页码从 0 开始，这是 Spring Data 的约定
Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
Page<Order> result = orderRepository.findByStatus(OrderStatus.PAID, pageable);

// 只需要数据、不需要总数时用 Slice，省掉那条 COUNT
Slice<Order> slice = orderRepository.findByStatus(OrderStatus.PAID, pageable);
boolean hasNext = slice.hasNext();

// 多字段排序：先按状态，再按时间
Sort sort = Sort.by(Sort.Order.asc("status"), Sort.Order.desc("createdAt"));'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '三个实践建议。第一，能用 Slice 就别用 Page：列表页大多只需要「有没有下一页」，不需要精确总数，Slice 只查 size+1 条就能判断，成本是 Page 的一半以上。第二，排序字段必须走索引，否则每翻一页都要 filesort 全表。第三，Pageable 的 sort 参数来自前端时一定要白名单校验，属性名会被拼进 SQL。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '三个实践建议。第一，能用 Slice 就别用 Page：列表页大多只需要「有没有下一页」，不需要精确总数，Slice 只查 size+1 条就能判断，成本是 Page 的一半以上。第二，排序字段必须走索引，否则每翻一页都要 filesort 全表。第三，Pageable 的 sort 参数来自前端时一定要白名单校验，属性名会被拼进 SQL。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'Page 与 Slice 的差别',
       '| 返回类型 | 查询次数 | 是否查总数 | 适用 |
| --- | --- | --- | --- |
| Page | 2 | 是 | 需要显示「共 N 条」「共 M 页」 |
| Slice | 1 | 否 | 无限滚动、只判断有没有下一页 |
| List + Pageable | 1 | 否 | 自己控制上限，最轻量 |
| Stream | 1 | 否 | 导出场景，必须限制条数 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'Page 与 Slice 的差别', body_md = '| 返回类型 | 查询次数 | 是否查总数 | 适用 |
| --- | --- | --- | --- |
| Page | 2 | 是 | 需要显示「共 N 条」「共 M 页」 |
| Slice | 1 | 否 | 无限滚动、只判断有没有下一页 |
| List + Pageable | 1 | 否 | 自己控制上限，最轻量 |
| Stream | 1 | 否 | 导出场景，必须限制条数 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '深分页换成游标',
       'offset 越大越慢，因为数据库要扫描并丢弃前面的行。翻到第 1000 页时改成游标分页（WHERE created_at < 上一页最后一条的时间 LIMIT 20），成本恒定。代价是不能跳页，但对「加载更多」的交互完全够用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '深分页换成游标', body_md = 'offset 越大越慢，因为数据库要扫描并丢弃前面的行。翻到第 1000 页时改成游标分页（WHERE created_at < 上一页最后一条的时间 LIMIT 20），成本恒定。代价是不能跳页，但对「加载更多」的交互完全够用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-pagination-sort') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '投影（Projection）指只查出需要的列，而不是把整个实体查回来。两个好处：减少数据传输、避免实体进入持久化上下文（不占一级缓存、不被脏检查）。列表接口只需要 id 和标题时，查出 30 个字段是完全的浪费，还可能导致大字段（TEXT、BLOB）被误加载。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '投影（Projection）指只查出需要的列，而不是把整个实体查回来。两个好处：减少数据传输、避免实体进入持久化上下文（不占一级缓存、不被脏检查）。列表接口只需要 id 和标题时，查出 30 个字段是完全的浪费，还可能导致大字段（TEXT、BLOB）被误加载。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三种投影方式',
       '// 1. 接口投影：只声明 getter，Spring Data 自动生成代理
public interface OrderSummary {
    Long getId();
    String getOrderNo();
    long getAmount();
}

List<OrderSummary> findByStatus(OrderStatus status);

// 2. 构造器表达式：配合 @Query，返回自定义 DTO
@Query("select new com.example.OrderDto(o.id, o.orderNo, o.amount) "
       + "from Order o where o.status = :status")
List<OrderDto> findDtoByStatus(@Param("status") OrderStatus status);

// 3. 只读事务：告诉 Hibernate 不用做脏检查
@Transactional(readOnly = true)
public List<OrderSummary> listPaid() {
    return orderRepository.findByStatus(OrderStatus.PAID);
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三种投影方式', body_md = '// 1. 接口投影：只声明 getter，Spring Data 自动生成代理
public interface OrderSummary {
    Long getId();
    String getOrderNo();
    long getAmount();
}

List<OrderSummary> findByStatus(OrderStatus status);

// 2. 构造器表达式：配合 @Query，返回自定义 DTO
@Query("select new com.example.OrderDto(o.id, o.orderNo, o.amount) "
       + "from Order o where o.status = :status")
List<OrderDto> findDtoByStatus(@Param("status") OrderStatus status);

// 3. 只读事务：告诉 Hibernate 不用做脏检查
@Transactional(readOnly = true)
public List<OrderSummary> listPaid() {
    return orderRepository.findByStatus(OrderStatus.PAID);
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'readOnly = true 不只是个语义标记，它会让 Hibernate 把 FlushMode 设成 MANUAL，跳过脏检查，在批量查询场景能省 10%~30% 的时间。接口投影的代价是它依赖列名对应，改字段名后编译期不报错、运行期返回 null，所以关键查询更推荐构造器表达式（编译期就能发现不匹配）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'readOnly = true 不只是个语义标记，它会让 Hibernate 把 FlushMode 设成 MANUAL，跳过脏检查，在批量查询场景能省 10%~30% 的时间。接口投影的代价是它依赖列名对应，改字段名后编译期不报错、运行期返回 null，所以关键查询更推荐构造器表达式（编译期就能发现不匹配）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '投影方式对比',
       '| 方式 | 类型安全 | 能否用 JPQL | 适用 |
| --- | --- | --- | --- |
| 接口投影 | 弱（运行期绑定） | 可以 | 快速出结果，字段少 |
| 构造器表达式 | 强（编译期检查） | 需要 new | 对外 API 的 DTO |
| 原生 SQL + 接口 | 弱 | 原生 SQL | 复杂统计、多表联合 |
| 实体 | 强 | 可以 | 需要写操作时 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '投影方式对比', body_md = '| 方式 | 类型安全 | 能否用 JPQL | 适用 |
| --- | --- | --- | --- |
| 接口投影 | 弱（运行期绑定） | 可以 | 快速出结果，字段少 |
| 构造器表达式 | 强（编译期检查） | 需要 new | 对外 API 的 DTO |
| 原生 SQL + 接口 | 弱 | 原生 SQL | 复杂统计、多表联合 |
| 实体 | 强 | 可以 | 需要写操作时 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '大字段单独查',
       '表里有 TEXT、JSON、BLOB 这类大字段时，列表查询一定要用投影排除它们。InnoDB 的行溢出虽然把大字段存到外部页，但读取时仍需要额外的页访问。一个 20 行的列表如果每行带 10KB 的详情字段，网线和内存都在为不需要的数据买单。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '大字段单独查', body_md = '表里有 TEXT、JSON、BLOB 这类大字段时，列表查询一定要用投影排除它们。InnoDB 的行溢出虽然把大字段存到外部页，但读取时仍需要额外的页访问。一个 20 行的列表如果每行带 10KB 的详情字段，网线和内存都在为不需要的数据买单。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-projection') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JPA 的写操作不是立刻发 SQL，而是先攒在持久化上下文里，等到 flush 时一起发。flush 发生在三个时机：事务提交前、执行 JPQL/SQL 查询前（为了让你查到刚改的数据）、以及手动调用 flush()。理解这一点能解释很多「为什么 SQL 顺序和我写的不一样」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JPA 的写操作不是立刻发 SQL，而是先攒在持久化上下文里，等到 flush 时一起发。flush 发生在三个时机：事务提交前、执行 JPQL/SQL 查询前（为了让你查到刚改的数据）、以及手动调用 flush()。理解这一点能解释很多「为什么 SQL 顺序和我写的不一样」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', 'flush 与 clear 的区别',
       '@Transactional
public void closeBatch(List<Long> ids) {
    List<Order> orders = orderRepository.findAllById(ids);
    for (Order o : orders) {
        o.close();                 // 只改内存，还没有 UPDATE
    }

    entityManager.flush();         // 此时才发 UPDATE
    entityManager.clear();         // 清空持久化上下文，释放内存

    // 批量任务里 flush + clear 成对出现，避免上下文膨胀成 OOM
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = 'flush 与 clear 的区别', body_md = '@Transactional
public void closeBatch(List<Long> ids) {
    List<Order> orders = orderRepository.findAllById(ids);
    for (Order o : orders) {
        o.close();                 // 只改内存，还没有 UPDATE
    }

    entityManager.flush();         // 此时才发 UPDATE
    entityManager.clear();         // 清空持久化上下文，释放内存

    // 批量任务里 flush + clear 成对出现，避免上下文膨胀成 OOM
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'flush 只保证 SQL 发出去了，不等于提交——事务回滚时这些 SQL 一样会撤销。真正需要「立刻可见」的场景（比如触发器、或者后面要读另一个事务写的数据），才需要 flush。clear 则是把实体从上下文里踢出去，之后的对象变成游离态，再改它不会被持久化，这是批量处理时最容易出错的地方。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'flush 只保证 SQL 发出去了，不等于提交——事务回滚时这些 SQL 一样会撤销。真正需要「立刻可见」的场景（比如触发器、或者后面要读另一个事务写的数据），才需要 flush。clear 则是把实体从上下文里踢出去，之后的对象变成游离态，再改它不会被持久化，这是批量处理时最容易出错的地方。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '几个容易混淆的方法',
       '| 方法 | 作用 | 是否发 SQL | 是否提交 |
| --- | --- | --- | --- |
| flush() | 把上下文同步到数据库 | 是 | 否 |
| clear() | 清空上下文 | 否 | 否 |
| save() | 新增或更新（看 id） | 不一定 | 否 |
| saveAndFlush() | 保存并立即 flush | 是 | 否 |
| commit() | 提交事务 | 是（提交前自动 flush） | 是 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '几个容易混淆的方法', body_md = '| 方法 | 作用 | 是否发 SQL | 是否提交 |
| --- | --- | --- | --- |
| flush() | 把上下文同步到数据库 | 是 | 否 |
| clear() | 清空上下文 | 否 | 否 |
| save() | 新增或更新（看 id） | 不一定 | 否 |
| saveAndFlush() | 保存并立即 flush | 是 | 否 |
| commit() | 提交事务 | 是（提交前自动 flush） | 是 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'save 不保证立即插入',
       '调用 repository.save() 后立刻用原生 SQL 去查，很可能查不到——因为 INSERT 还攒着没发。需要立刻可见就 saveAndFlush。但不要到处 saveAndFlush，它破坏了批量写入的合并优化，一个循环里调用 1000 次就是 1000 次往返。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'save 不保证立即插入', body_md = '调用 repository.save() 后立刻用原生 SQL 去查，很可能查不到——因为 INSERT 还攒着没发。需要立刻可见就 saveAndFlush。但不要到处 saveAndFlush，它破坏了批量写入的合并优化，一个循环里调用 1000 次就是 1000 次往返。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-transaction-flush') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '并发修改同一行数据时，要么「后写的覆盖先写的」（丢失更新），要么加锁。乐观锁假设冲突很少，读的时候不加锁，写的时候检查数据有没有被改过；悲观锁假设冲突很多，读的时候就锁住。互联网业务绝大多数场景适合乐观锁，因为悲观锁的持有时间直接等于事务时长，高并发下会排队。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '并发修改同一行数据时，要么「后写的覆盖先写的」（丢失更新），要么加锁。乐观锁假设冲突很少，读的时候不加锁，写的时候检查数据有没有被改过；悲观锁假设冲突很多，读的时候就锁住。互联网业务绝大多数场景适合乐观锁，因为悲观锁的持有时间直接等于事务时长，高并发下会排队。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '两种锁的写法',
       '// 乐观锁：加 @Version 字段，更新时自动带 where version = ?
@Entity
public class Account {
    @Id private Long id;
    private long balance;
    @Version private long version;
}

// 冲突时抛 OptimisticLockException，由调用方决定重试还是报错
try {
    accountService.deduct(id, cents);
} catch (OptimisticLockingFailureException e) {
    // 重试一次通常就能成功；连续失败说明热点太高
}

// 悲观锁：SELECT ... FOR UPDATE
public interface AccountRepository extends JpaRepository<Account, Long> {
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select a from Account a where a.id = :id")
    Optional<Account> findForUpdate(@Param("id") Long id);
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '两种锁的写法', body_md = '// 乐观锁：加 @Version 字段，更新时自动带 where version = ?
@Entity
public class Account {
    @Id private Long id;
    private long balance;
    @Version private long version;
}

// 冲突时抛 OptimisticLockException，由调用方决定重试还是报错
try {
    accountService.deduct(id, cents);
} catch (OptimisticLockingFailureException e) {
    // 重试一次通常就能成功；连续失败说明热点太高
}

// 悲观锁：SELECT ... FOR UPDATE
public interface AccountRepository extends JpaRepository<Account, Long> {
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select a from Account a where a.id = :id")
    Optional<Account> findForUpdate(@Param("id") Long id);
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '乐观锁的重试要小心：如果重试逻辑在同一个事务里，事务已经标记为 rollback-only，再次执行会抛 UnexpectedRollbackException。正确做法是把「加锁—修改—提交」包在一个内层事务里，外层只负责重试。悲观锁则要注意锁的范围：WHERE 条件没走索引时，FOR UPDATE 会退化成锁全表（InnoDB 在无索引时会锁所有扫描过的行），这是线上事故的常见来源。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '乐观锁的重试要小心：如果重试逻辑在同一个事务里，事务已经标记为 rollback-only，再次执行会抛 UnexpectedRollbackException。正确做法是把「加锁—修改—提交」包在一个内层事务里，外层只负责重试。悲观锁则要注意锁的范围：WHERE 条件没走索引时，FOR UPDATE 会退化成锁全表（InnoDB 在无索引时会锁所有扫描过的行），这是线上事故的常见来源。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '两种锁的取舍',
       '| 维度 | 乐观锁 | 悲观锁 |
| --- | --- | --- |
| 加锁时机 | 提交时检查 | 读取时加锁 |
| 冲突代价 | 抛异常 + 重试 | 等待，可能超时 |
| 适用并发度 | 低冲突、高并发读 | 高冲突、短事务 |
| 实现成本 | 加个 @Version | 需要小心锁范围与顺序 |
| 典型场景 | 用户资料、商品信息 | 库存扣减、账户余额 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两种锁的取舍', body_md = '| 维度 | 乐观锁 | 悲观锁 |
| --- | --- | --- |
| 加锁时机 | 提交时检查 | 读取时加锁 |
| 冲突代价 | 抛异常 + 重试 | 等待，可能超时 |
| 适用并发度 | 低冲突、高并发读 | 高冲突、短事务 |
| 实现成本 | 加个 @Version | 需要小心锁范围与顺序 |
| 典型场景 | 用户资料、商品信息 | 库存扣减、账户余额 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '库存扣减用 SQL 原子操作',
       '扣库存不要「查出来判断再更新」，那中间有窗口。写成一条 SQL：UPDATE stock SET qty = qty - 1 WHERE sku = ? AND qty >= 1，看影响行数是否为 1。这一条语句本身就带锁且原子，比乐观锁重试简单得多，也没有锁范围问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '库存扣减用 SQL 原子操作', body_md = '扣库存不要「查出来判断再更新」，那中间有窗口。写成一条 SQL：UPDATE stock SET qty = qty - 1 WHERE sku = ? AND qty >= 1，看影响行数是否为 1。这一条语句本身就带锁且原子，比乐观锁重试简单得多，也没有锁范围问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-locking') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '循环调用 save() 插入一万条数据，实际会发一万条 INSERT，每条一个网络往返，在远程数据库上光是 RTT 就要几十秒。批量插入的目标是把多行合成一条语句（rewriteBatchedStatements），或者至少减少往返次数。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '循环调用 save() 插入一万条数据，实际会发一万条 INSERT，每条一个网络往返，在远程数据库上光是 RTT 就要几十秒。批量插入的目标是把多行合成一条语句（rewriteBatchedStatements），或者至少减少往返次数。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '批量写入的必要配置',
       'spring:
  jpa:
    properties:
      hibernate:
        jdbc:
          batch_size: 50                  # 攒够 50 条发一次
          batch_versioned_data: true
        order_inserts: true               # 按实体类型排序，同类型才能合并
        order_updates: true
  datasource:
    url: jdbc:mysql://db:3306/app?rewriteBatchedStatements=true', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '批量写入的必要配置', body_md = 'spring:
  jpa:
    properties:
      hibernate:
        jdbc:
          batch_size: 50                  # 攒够 50 条发一次
          batch_versioned_data: true
        order_inserts: true               # 按实体类型排序，同类型才能合并
        order_updates: true
  datasource:
    url: jdbc:mysql://db:3306/app?rewriteBatchedStatements=true'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '四个条件缺一不可：batch_size 打开、order_inserts 打开（否则不同类型的 INSERT 交错，无法合并）、JDBC 参数 rewriteBatchedStatements 打开（MySQL 驱动默认把批量拆成单条）、以及主键策略不能用 IDENTITY——自增主键要求每条 INSERT 立刻返回生成的 id，Hibernate 就无法合并。要用 SEQUENCE 或 TABLE 策略，或者干脆用 JdbcTemplate 手写多值 INSERT。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '四个条件缺一不可：batch_size 打开、order_inserts 打开（否则不同类型的 INSERT 交错，无法合并）、JDBC 参数 rewriteBatchedStatements 打开（MySQL 驱动默认把批量拆成单条）、以及主键策略不能用 IDENTITY——自增主键要求每条 INSERT 立刻返回生成的 id，Hibernate 就无法合并。要用 SEQUENCE 或 TABLE 策略，或者干脆用 JdbcTemplate 手写多值 INSERT。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '批量方案对比',
       '| 方案 | 一万条耗时量级 | 优点 | 限制 |
| --- | --- | --- | --- |
| 循环 save | 数十秒 | 最简单 | 完全不可用 |
| saveAll | 数秒 | 一次调用 | 仍逐条发，除非开了 batch |
| JPA batch | 亚秒级 | 走 ORM，有实体回调 | 不能用 IDENTITY |
| JdbcTemplate 多值 INSERT | 最快 | 可控 | 要手写 SQL 与类型映射 |
| LOAD DATA / 批量导入 | 极快 | 百万级 | 只适合初始化与迁移 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '批量方案对比', body_md = '| 方案 | 一万条耗时量级 | 优点 | 限制 |
| --- | --- | --- | --- |
| 循环 save | 数十秒 | 最简单 | 完全不可用 |
| saveAll | 数秒 | 一次调用 | 仍逐条发，除非开了 batch |
| JPA batch | 亚秒级 | 走 ORM，有实体回调 | 不能用 IDENTITY |
| JdbcTemplate 多值 INSERT | 最快 | 可控 | 要手写 SQL 与类型映射 |
| LOAD DATA / 批量导入 | 极快 | 百万级 | 只适合初始化与迁移 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '批量里别忘了 clear',
       '开了 batch 只是减少往返，一万个实体仍然会全部留在持久化上下文里做脏检查，内存会飙。每处理 500 条就 flush() + clear()，内存占用才能稳定在常量级。漏了这一步的表现是「跑到一半 GC 时间暴涨」或者直接 OOM。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '批量里别忘了 clear', body_md = '开了 batch 只是减少往返，一万个实体仍然会全部留在持久化上下文里做脏检查，内存会飙。每处理 500 条就 flush() + clear()，内存占用才能稳定在常量级。漏了这一步的表现是「跑到一半 GC 时间暴涨」或者直接 OOM。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-batch-insert') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'LazyInitializationException 是 JPA 新手的第一个拦路虎，报错信息是 could not initialize proxy - no Session。原因很直接：事务已经结束、Session 已关闭，此时再去访问懒加载字段，Hibernate 想查库却拿不到连接。它的本质不是「懒加载坏了」，而是「把实体带出了它的生命周期范围」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'LazyInitializationException 是 JPA 新手的第一个拦路虎，报错信息是 could not initialize proxy - no Session。原因很直接：事务已经结束、Session 已关闭，此时再去访问懒加载字段，Hibernate 想查库却拿不到连接。它的本质不是「懒加载坏了」，而是「把实体带出了它的生命周期范围」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三种解法与各自代价',
       '// 解法一：在事务内把需要的数据取完（推荐）
@Transactional(readOnly = true)
public OrderDto detail(Long id) {
    Order o = orderRepository.findWithItems(id);   // JOIN FETCH
    return OrderDto.from(o);                       // 事务内转 DTO
}

// 解法二：Open Session In View（Spring Boot 默认开启）
// spring.jpa.open-in-view=true
// 让 Session 活到响应序列化结束，能跑通，但把数据库连接占到了最后

// 解法三：Hibernate.initialize()（不推荐，等于手动触发 N+1）
// Hibernate.initialize(order.getItems());', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三种解法与各自代价', body_md = '// 解法一：在事务内把需要的数据取完（推荐）
@Transactional(readOnly = true)
public OrderDto detail(Long id) {
    Order o = orderRepository.findWithItems(id);   // JOIN FETCH
    return OrderDto.from(o);                       // 事务内转 DTO
}

// 解法二：Open Session In View（Spring Boot 默认开启）
// spring.jpa.open-in-view=true
// 让 Session 活到响应序列化结束，能跑通，但把数据库连接占到了最后

// 解法三：Hibernate.initialize()（不推荐，等于手动触发 N+1）
// Hibernate.initialize(order.getItems());'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'Open Session In View 是个有争议的默认值。它的好处是「不用管懒加载」，坏处是把数据库连接持有时间从「事务结束」延长到「响应写完」，高并发下连接池会被视图渲染拖死。Spring Boot 官方也建议关掉它，改成在服务层把数据组装完。真正的问题不是懒加载，而是「实体跨越了层边界」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Open Session In View 是个有争议的默认值。它的好处是「不用管懒加载」，坏处是把数据库连接持有时间从「事务结束」延长到「响应写完」，高并发下连接池会被视图渲染拖死。Spring Boot 官方也建议关掉它，改成在服务层把数据组装完。真正的问题不是懒加载，而是「实体跨越了层边界」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '实体状态与行为',
       '| 状态 | 是否在上下文中 | 修改会被保存 | 懒加载可用 |
| --- | --- | --- | --- |
| 瞬时（new 出来） | 否 | 否 | 不适用 |
| 托管（查出来的） | 是 | 是（脏检查） | 是 |
| 游离（事务结束后） | 否 | 否 | 否（抛异常） |
| 删除 | 是（待删） | 不适用 | 是 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '实体状态与行为', body_md = '| 状态 | 是否在上下文中 | 修改会被保存 | 懒加载可用 |
| --- | --- | --- | --- |
| 瞬时（new 出来） | 否 | 否 | 不适用 |
| 托管（查出来的） | 是 | 是（脏检查） | 是 |
| 游离（事务结束后） | 否 | 否 | 否（抛异常） |
| 删除 | 是（待删） | 不适用 | 是 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '关掉 open-in-view 是长期正确',
       'spring.jpa.open-in-view=false 会让一批代码立刻报错——这恰恰说明它们依赖了跨层懒加载。修法是在查询时用 EntityGraph 或 JOIN FETCH 把需要的数据一次取全，在服务层转成 DTO。改完以后连接持有时间明显变短，压测的 P99 会好看很多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '关掉 open-in-view 是长期正确', body_md = 'spring.jpa.open-in-view=false 会让一批代码立刻报错——这恰恰说明它们依赖了跨层懒加载。修法是在查询时用 EntityGraph 或 JOIN FETCH 把需要的数据一次取全，在服务层转成 DTO。改完以后连接持有时间明显变短，压测的 P99 会好看很多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-lazy-loading') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '定位慢查询有一套固定动作：先看慢查询日志找到具体语句，用 EXPLAIN 看执行计划，再判断是全表扫描、索引失效、还是排序/临时表。跳过第一步直接「加索引」是常见的错误——你可能在优化一条一个月才跑一次的报表 SQL，而真正的瓶颈在另一条每秒千次的查询上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '定位慢查询有一套固定动作：先看慢查询日志找到具体语句，用 EXPLAIN 看执行计划，再判断是全表扫描、索引失效、还是排序/临时表。跳过第一步直接「加索引」是常见的错误——你可能在优化一条一个月才跑一次的报表 SQL，而真正的瓶颈在另一条每秒千次的查询上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '开启慢查询日志并分析',
       '-- 开启（生产建议 long_query_time 设 1 秒，临时排查可设 0.1）
SET GLOBAL slow_query_log = ON;
SET GLOBAL long_query_time = 1;
SET GLOBAL log_queries_not_using_indexes = ON;

-- 用 performance_schema 看累计耗时最长的语句
SELECT DIGEST_TEXT, COUNT_STAR, ROUND(SUM_TIMER_WAIT / 1e12, 2) AS total_sec,
       ROUND(AVG_TIMER_WAIT / 1e9, 2) AS avg_ms, SUM_ROWS_EXAMINED
FROM performance_schema.events_statements_summary_by_digest
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 10;

-- 对可疑语句看执行计划
EXPLAIN SELECT * FROM orders WHERE customer_id = 1001 AND status = ''PAID'';', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '开启慢查询日志并分析', body_md = '-- 开启（生产建议 long_query_time 设 1 秒，临时排查可设 0.1）
SET GLOBAL slow_query_log = ON;
SET GLOBAL long_query_time = 1;
SET GLOBAL log_queries_not_using_indexes = ON;

-- 用 performance_schema 看累计耗时最长的语句
SELECT DIGEST_TEXT, COUNT_STAR, ROUND(SUM_TIMER_WAIT / 1e12, 2) AS total_sec,
       ROUND(AVG_TIMER_WAIT / 1e9, 2) AS avg_ms, SUM_ROWS_EXAMINED
FROM performance_schema.events_statements_summary_by_digest
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 10;

-- 对可疑语句看执行计划
EXPLAIN SELECT * FROM orders WHERE customer_id = 1001 AND status = ''PAID'';'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '看 EXPLAIN 主要看四列：type（ALL 全表、index 全索引扫描、range 范围、ref 等值、const 主键或唯一索引）、key（实际使用的索引）、rows（预估扫描行数）、Extra（Using filesort 排序未走索引、Using temporary 用了临时表、Using index 覆盖索引）。目标是让 type 至少到 range，rows 接近实际返回行数。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '看 EXPLAIN 主要看四列：type（ALL 全表、index 全索引扫描、range 范围、ref 等值、const 主键或唯一索引）、key（实际使用的索引）、rows（预估扫描行数）、Extra（Using filesort 排序未走索引、Using temporary 用了临时表、Using index 覆盖索引）。目标是让 type 至少到 range，rows 接近实际返回行数。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常见慢查询成因',
       '| 现象 | 原因 | 处理 |
| --- | --- | --- |
| type=ALL | 无可用索引 | 按查询条件建联合索引 |
| rows 远大于返回行数 | 索引区分度低 | 换更有选择性的列或加列 |
| Using filesort | 排序列不在索引里 | 把排序列放进索引末尾 |
| Using temporary | GROUP BY 或 DISTINCT 无索引 | 建覆盖分组列的索引 |
| 扫描行数不大但仍慢 | 回表太多、锁等待 | 用覆盖索引，查锁等待视图 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见慢查询成因', body_md = '| 现象 | 原因 | 处理 |
| --- | --- | --- |
| type=ALL | 无可用索引 | 按查询条件建联合索引 |
| rows 远大于返回行数 | 索引区分度低 | 换更有选择性的列或加列 |
| Using filesort | 排序列不在索引里 | 把排序列放进索引末尾 |
| Using temporary | GROUP BY 或 DISTINCT 无索引 | 建覆盖分组列的索引 |
| 扫描行数不大但仍慢 | 回表太多、锁等待 | 用覆盖索引，查锁等待视图 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先看锁等待再看执行计划',
       '一条 SQL 慢，可能根本不是执行计划的问题，而是在等锁。information_schema.innodb_trx 里能看到当前事务的等待状态与阻塞源。如果是锁等待，优化索引是次要的，缩短事务、调整加锁顺序才是正解。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先看锁等待再看执行计划', body_md = '一条 SQL 慢，可能根本不是执行计划的问题，而是在等锁。information_schema.innodb_trx 里能看到当前事务的等待状态与阻塞源。如果是锁等待，优化索引是次要的，缩短事务、调整加锁顺序才是正解。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-slow-query') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '表结构变更必须和代码一样纳入版本控制。手工在数据库上执行 ALTER 的问题是：开发环境改了、测试环境忘了、生产环境靠人记，最后谁也不知道某个字段是什么时候加的。迁移工具（Flyway、Liquibase）把每次变更写成一个带序号的脚本，启动时自动检查哪些没执行过，按序执行并记账。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '表结构变更必须和代码一样纳入版本控制。手工在数据库上执行 ALTER 的问题是：开发环境改了、测试环境忘了、生产环境靠人记，最后谁也不知道某个字段是什么时候加的。迁移工具（Flyway、Liquibase）把每次变更写成一个带序号的脚本，启动时自动检查哪些没执行过，按序执行并记账。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '一个迁移脚本的样子',
       '-- V12__add_order_remark.sql
-- 幂等写法：重复执行不报错
ALTER TABLE orders
    ADD COLUMN IF NOT EXISTS remark VARCHAR(255) NULL COMMENT ''订单备注'';

-- 数据回填要和结构变更分开脚本，避免大表在一个事务里锁太久
UPDATE orders SET remark = '''' WHERE remark IS NULL AND id < 100000;

-- 建索引单独一个脚本，方便失败时只重跑这一条
CREATE INDEX IF NOT EXISTS idx_orders_remark ON orders (remark(32));', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '一个迁移脚本的样子', body_md = '-- V12__add_order_remark.sql
-- 幂等写法：重复执行不报错
ALTER TABLE orders
    ADD COLUMN IF NOT EXISTS remark VARCHAR(255) NULL COMMENT ''订单备注'';

-- 数据回填要和结构变更分开脚本，避免大表在一个事务里锁太久
UPDATE orders SET remark = '''' WHERE remark IS NULL AND id < 100000;

-- 建索引单独一个脚本，方便失败时只重跑这一条
CREATE INDEX IF NOT EXISTS idx_orders_remark ON orders (remark(32));'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '三条铁律。第一，已执行的迁移脚本永不修改——改了校验和会对不上，Flyway 直接拒绝启动。要改就新加一个脚本。第二，脚本必须幂等或可重入，因为可能执行到一半失败。第三，结构变更与数据回填分开，大表上一条 UPDATE 几百万行会锁很久，应该分批跑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '三条铁律。第一，已执行的迁移脚本永不修改——改了校验和会对不上，Flyway 直接拒绝启动。要改就新加一个脚本。第二，脚本必须幂等或可重入，因为可能执行到一半失败。第三，结构变更与数据回填分开，大表上一条 UPDATE 几百万行会锁很久，应该分批跑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '迁移工具对比',
       '| 工具 | 脚本形式 | 优点 | 不足 |
| --- | --- | --- | --- |
| Flyway | 纯 SQL（或 Java） | 简单直接、SQL 可控 | 无自动回滚 |
| Liquibase | XML/YAML/JSON/SQL | 支持回滚、跨库方言 | 配置繁琐 |
| JPA ddl-auto | 自动生成 | 零配置 | 生产禁用，会丢数据 |
| 手工脚本 + 记录表 | 任意 | 灵活 | 全靠人，必然出错 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '迁移工具对比', body_md = '| 工具 | 脚本形式 | 优点 | 不足 |
| --- | --- | --- | --- |
| Flyway | 纯 SQL（或 Java） | 简单直接、SQL 可控 | 无自动回滚 |
| Liquibase | XML/YAML/JSON/SQL | 支持回滚、跨库方言 | 配置繁琐 |
| JPA ddl-auto | 自动生成 | 零配置 | 生产禁用，会丢数据 |
| 手工脚本 + 记录表 | 任意 | 灵活 | 全靠人，必然出错 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '生产永远不要用 ddl-auto=update',
       'Hibernate 的自动建表只会加列不会删列、改类型时可能重建表，更危险的是它不会告诉你「这次启动删了一个索引」。生产环境固定用 validate，让启动时检查实体与表结构是否一致，不一致就快速失败。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '生产永远不要用 ddl-auto=update', body_md = 'Hibernate 的自动建表只会加列不会删列、改类型时可能重建表，更危险的是它不会告诉你「这次启动删了一个索引」。生产环境固定用 validate，让启动时检查实体与表结构是否一致，不一致就快速失败。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-schema-migration') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '给一张千万行的表加字段，MySQL 5.6 之后大多数场景能走 Online DDL（不阻塞读写），但「不阻塞」不等于「瞬时」，仍然要拷贝数据或重建索引，期间 IO 与 CPU 会明显上升。高峰期执行这类操作，很容易把数据库压到雪崩。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '给一张千万行的表加字段，MySQL 5.6 之后大多数场景能走 Online DDL（不阻塞读写），但「不阻塞」不等于「瞬时」，仍然要拷贝数据或重建索引，期间 IO 与 CPU 会明显上升。高峰期执行这类操作，很容易把数据库压到雪崩。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '几种改表策略',
       '-- 1. 加可空列：8.0 起是 INSTANT，只改元数据，毫秒级
ALTER TABLE orders ADD COLUMN channel VARCHAR(16) NULL, ALGORITHM = INSTANT;

-- 2. 加索引：INPLACE，不阻塞读写但要扫描全表
ALTER TABLE orders ADD INDEX idx_channel (channel), ALGORITHM = INPLACE, LOCK = NONE;

-- 3. 改列类型/加非空约束：需要 COPY，重建整表，必须找低峰期
ALTER TABLE orders MODIFY COLUMN amount BIGINT NOT NULL;

-- 4. 超大表用 gh-ost / pt-online-schema-change：影子表 + 增量同步
--    gh-ost --host=db --database=app --table=orders --alter="ADD COLUMN ..." --execute', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '几种改表策略', body_md = '-- 1. 加可空列：8.0 起是 INSTANT，只改元数据，毫秒级
ALTER TABLE orders ADD COLUMN channel VARCHAR(16) NULL, ALGORITHM = INSTANT;

-- 2. 加索引：INPLACE，不阻塞读写但要扫描全表
ALTER TABLE orders ADD INDEX idx_channel (channel), ALGORITHM = INPLACE, LOCK = NONE;

-- 3. 改列类型/加非空约束：需要 COPY，重建整表，必须找低峰期
ALTER TABLE orders MODIFY COLUMN amount BIGINT NOT NULL;

-- 4. 超大表用 gh-ost / pt-online-schema-change：影子表 + 增量同步
--    gh-ost --host=db --database=app --table=orders --alter="ADD COLUMN ..." --execute'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '「先加后用、先双写后切换」是零停机的通用套路：加字段时先加可空、给默认值，代码兼容「新字段为空」；等数据回填完，再改成非空。删字段则相反：先让代码不再读写它，观察一段时间确认没有引用，再真正删除。直接改字段类型（比如从 VARCHAR 改成 INT）几乎一定要停机，能避就避。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「先加后用、先双写后切换」是零停机的通用套路：加字段时先加可空、给默认值，代码兼容「新字段为空」；等数据回填完，再改成非空。删字段则相反：先让代码不再读写它，观察一段时间确认没有引用，再真正删除。直接改字段类型（比如从 VARCHAR 改成 INT）几乎一定要停机，能避就避。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'DDL 的三种算法',
       '| 算法 | 是否需要重建表 | 是否阻塞读写 | 典型操作 |
| --- | --- | --- | --- |
| INSTANT | 否（改元数据） | 否 | 8.0 的加列、改默认值 |
| INPLACE | 否（原地重建索引） | 一般不阻塞 | 加索引、改索引、部分改列 |
| COPY | 是（新建表拷数据） | 阻塞写入 | 改列类型、加主键 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'DDL 的三种算法', body_md = '| 算法 | 是否需要重建表 | 是否阻塞读写 | 典型操作 |
| --- | --- | --- | --- |
| INSTANT | 否（改元数据） | 否 | 8.0 的加列、改默认值 |
| INPLACE | 否（原地重建索引） | 一般不阻塞 | 加索引、改索引、部分改列 |
| COPY | 是（新建表拷数据） | 阻塞写入 | 改列类型、加主键 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '改表前先看表多大',
       'information_schema.tables 里的 data_length + index_length 能估出表体积，再结合磁盘写入速度估算耗时。几百 MB 的表可以低峰期直接改；几十 GB 的表必须用 gh-ost 这类工具，并且提前和业务方对齐时间窗。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '改表前先看表多大', body_md = 'information_schema.tables 里的 data_length + index_length 能估出表体积，再结合磁盘写入速度估算耗时。几百 MB 的表可以低峰期直接改；几十 GB 的表必须用 gh-ost 这类工具，并且提前和业务方对齐时间窗。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-online-ddl') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '仓储测试要验证的是「查询写对了没」，不是「框架能不能跑」。所以测试应该覆盖：自定义 JPQL 的语法与参数、复杂条件的边界（空集合、NULL）、以及实体映射是否正确（枚举、时间、关联）。不要为 save/findById 这类继承来的方法写测试，那是框架的责任。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '仓储测试要验证的是「查询写对了没」，不是「框架能不能跑」。所以测试应该覆盖：自定义 JPQL 的语法与参数、复杂条件的边界（空集合、NULL）、以及实体映射是否正确（枚举、时间、关联）。不要为 save/findById 这类继承来的方法写测试，那是框架的责任。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一个仓储测试的骨架',
       '@DataJpaTest
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
class OrderRepositoryTest {

    @Autowired OrderRepository repository;
    @Autowired TestEntityManager em;

    @Test
    void searchIgnoresNullStatus() {
        em.persist(new Order("A", 100, OrderStatus.PAID));
        em.persist(new Order("B", 200, OrderStatus.CREATED));

        Page<Order> page = repository.search(0, 1000, null, PageRequest.of(0, 10));

        assertThat(page.getTotalElements()).isEqualTo(2);
    }

    @Test
    void findByStatusWithEmptyResultReturnsEmptyList() {
        assertThat(repository.findByStatus(OrderStatus.CANCELLED)).isEmpty();
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一个仓储测试的骨架', body_md = '@DataJpaTest
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
class OrderRepositoryTest {

    @Autowired OrderRepository repository;
    @Autowired TestEntityManager em;

    @Test
    void searchIgnoresNullStatus() {
        em.persist(new Order("A", 100, OrderStatus.PAID));
        em.persist(new Order("B", 200, OrderStatus.CREATED));

        Page<Order> page = repository.search(0, 1000, null, PageRequest.of(0, 10));

        assertThat(page.getTotalElements()).isEqualTo(2);
    }

    @Test
    void findByStatusWithEmptyResultReturnsEmptyList() {
        assertThat(repository.findByStatus(OrderStatus.CANCELLED)).isEmpty();
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '@DataJpaTest 默认每个测试方法跑在事务里并回滚，所以测试之间互不影响。但这个默认行为在某些场景会骗你：比如测试一个 REQUIRES_NEW 的方法，内层事务提交了、外层回滚了，数据仍然留在库里；又比如依赖自增 id 的断言，回滚不会重置序列。遇到「单独跑通过、一起跑失败」，先怀疑事务边界。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '@DataJpaTest 默认每个测试方法跑在事务里并回滚，所以测试之间互不影响。但这个默认行为在某些场景会骗你：比如测试一个 REQUIRES_NEW 的方法，内层事务提交了、外层回滚了，数据仍然留在库里；又比如依赖自增 id 的断言，回滚不会重置序列。遇到「单独跑通过、一起跑失败」，先怀疑事务边界。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '测试该覆盖什么',
       '| 内容 | 是否值得测 | 理由 |
| --- | --- | --- |
| 继承的 CRUD | 否 | 框架已保证 |
| 自定义 @Query | 是 | 最容易写错，且编译期不报错 |
| 方法名派生查询 | 是 | 属性名拼错只有运行时才发现 |
| 实体映射 | 是 | 枚举、时间、关联的坑都在这里 |
| 分页与排序 | 是 | 边界（第 0 页、超大 size）容易漏 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '测试该覆盖什么', body_md = '| 内容 | 是否值得测 | 理由 |
| --- | --- | --- |
| 继承的 CRUD | 否 | 框架已保证 |
| 自定义 @Query | 是 | 最容易写错，且编译期不报错 |
| 方法名派生查询 | 是 | 属性名拼错只有运行时才发现 |
| 实体映射 | 是 | 枚举、时间、关联的坑都在这里 |
| 分页与排序 | 是 | 边界（第 0 页、超大 size）容易漏 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '用真实数据库方言跑测试',
       '内存库（H2）与 MySQL 在函数、类型、锁行为上都有差异，测试里能过、生产报语法错的例子不少。有条件就用 Testcontainers 起一个真 MySQL，虽然慢几秒，但能测出方言问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用真实数据库方言跑测试', body_md = '内存库（H2）与 MySQL 在函数、类型、锁行为上都有差异，测试里能过、生产报语法错的例子不少。有条件就用 Testcontainers 起一个真 MySQL，虽然慢几秒，但能测出方言问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'jpa-repository-test') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ORM 的 SQL 日志有两个层次：show-sql 只打印语句，参数是问号；开启 bind 参数打印才能看到实际值。排查问题时没有参数值的 SQL 基本没用——你不知道那个 ? 到底是哪个订单。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'ORM 的 SQL 日志有两个层次：show-sql 只打印语句，参数是问号；开启 bind 参数打印才能看到实际值。排查问题时没有参数值的 SQL 基本没用——你不知道那个 ? 到底是哪个订单。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '打开可用的 SQL 日志',
       'logging:
  level:
    org.hibernate.SQL: debug
    org.hibernate.orm.jdbc.bind: trace     # Boot 3 用这个
    # org.hibernate.type.descriptor.sql: trace   # Boot 2 用这个

# 更省事的方案：用 p6spy 打印「可直接执行的 SQL」
# decorator.datasource.p6spy.enable-logging=true

spring:
  jpa:
    show-sql: false        # 只用它看不到参数，且会走 System.out
    properties:
      hibernate:
        format_sql: true', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '打开可用的 SQL 日志', body_md = 'logging:
  level:
    org.hibernate.SQL: debug
    org.hibernate.orm.jdbc.bind: trace     # Boot 3 用这个
    # org.hibernate.type.descriptor.sql: trace   # Boot 2 用这个

# 更省事的方案：用 p6spy 打印「可直接执行的 SQL」
# decorator.datasource.p6spy.enable-logging=true

spring:
  jpa:
    show-sql: false        # 只用它看不到参数，且会走 System.out
    properties:
      hibernate:
        format_sql: true'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'p6spy 的价值是把 SQL 与参数拼成一条可以直接粘到客户端执行的语句，排查线上问题时效率高得多。但要注意它只应在测试或临时排查时开启，因为字符串拼接有开销，而且日志里会带出用户隐私数据。生产环境的正确做法是「采样记录慢查询 + 参数脱敏」，而不是全量打印。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'p6spy 的价值是把 SQL 与参数拼成一条可以直接粘到客户端执行的语句，排查线上问题时效率高得多。但要注意它只应在测试或临时排查时开启，因为字符串拼接有开销，而且日志里会带出用户隐私数据。生产环境的正确做法是「采样记录慢查询 + 参数脱敏」，而不是全量打印。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '日志方案对比',
       '| 方案 | 看到参数 | 可直接执行 | 开销 |
| --- | --- | --- | --- |
| show-sql | 否 | 否 | 低 |
| hibernate bind trace | 是（分行打印） | 否，要手工拼 | 中 |
| p6spy | 是（拼好的） | 是 | 较高 |
| 数据库慢查询日志 | 部分 | 是 | 数据库侧开销 |
| APM 链路 | 是（脱敏后） | 是 | 需接入 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '日志方案对比', body_md = '| 方案 | 看到参数 | 可直接执行 | 开销 |
| --- | --- | --- | --- |
| show-sql | 否 | 否 | 低 |
| hibernate bind trace | 是（分行打印） | 否，要手工拼 | 中 |
| p6spy | 是（拼好的） | 是 | 较高 |
| 数据库慢查询日志 | 部分 | 是 | 数据库侧开销 |
| APM 链路 | 是（脱敏后） | 是 | 需接入 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '看到 PreparedStatement 不代表用了预编译',
       '日志里每条都是 Preparing / Parameters，说明每次都在重新准备语句，这是最该优化的信号：要么是 SQL 本身在变（拼接表名、动态列），要么是连接池没开 statement cache。真正的预编译会复用执行计划。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '看到 PreparedStatement 不代表用了预编译', body_md = '日志里每条都是 Preparing / Parameters，说明每次都在重新准备语句，这是最该优化的信号：要么是 SQL 本身在变（拼接表名、动态列），要么是连接池没开 statement cache。真正的预编译会复用执行计划。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sql-jpa-basics' AND l.slug = 'sql-debug-logging') AND sort_order > 5;

