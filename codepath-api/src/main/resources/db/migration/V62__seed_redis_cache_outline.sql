-- Redis 缓存入门 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '缓存的基本盘'
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '缓存基础';

UPDATE chapter SET title = '读写模式'
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '实践清单';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '缓存的基本盘', 1 FROM course co
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '缓存的基本盘');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '缓存的基本盘' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '读写模式', 2 FROM course co
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '读写模式');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '读写模式' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '三类缓存故障', 3 FROM course co
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '三类缓存故障');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '三类缓存故障' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '过期与一致性', 4 FROM course co
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '过期与一致性');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '过期与一致性' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '分布式能力', 5 FROM course co
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '分布式能力');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '分布式能力' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '持久化与部署', 6 FROM course co
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '持久化与部署');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '持久化与部署' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '排障与容量', 7 FROM course co
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '排障与容量');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '排障与容量' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '工程化接入', 8 FROM course co
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '工程化接入');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND title = '工程化接入' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-what-and-when', '何时使用缓存', 1,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '缓存的基本盘'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-what-and-when');
UPDATE lesson SET title = '何时使用缓存', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '缓存的基本盘')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-what-and-when';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-data-structures', '五种数据结构与选型', 2,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '缓存的基本盘'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-data-structures');
UPDATE lesson SET title = '五种数据结构与选型', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '缓存的基本盘')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-data-structures';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-key-design', 'key 设计与命名空间', 3,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '缓存的基本盘'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-key-design');
UPDATE lesson SET title = 'key 设计与命名空间', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '缓存的基本盘')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-key-design';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cache-aside-pattern', 'Cache-Aside 模式', 1,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '读写模式'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cache-aside-pattern');
UPDATE lesson SET title = 'Cache-Aside 模式', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '读写模式')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'cache-aside-pattern';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cache-write-strategies', '写缓存：删还是更', 2,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '读写模式'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cache-write-strategies');
UPDATE lesson SET title = '写缓存：删还是更', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '读写模式')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'cache-write-strategies';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cache-warmup', '预热与批量加载', 3,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '读写模式'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cache-warmup');
UPDATE lesson SET title = '预热与批量加载', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '读写模式')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'cache-warmup';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cache-penetration', '穿透：查不存在的数据', 1,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '三类缓存故障'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cache-penetration');
UPDATE lesson SET title = '穿透：查不存在的数据', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '三类缓存故障')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'cache-penetration';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cache-avalanche', '击穿与雪崩', 2,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '三类缓存故障'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cache-avalanche');
UPDATE lesson SET title = '击穿与雪崩', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '三类缓存故障')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'cache-avalanche';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cache-hot-key', '热 key 与大 key', 3,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '三类缓存故障'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cache-hot-key');
UPDATE lesson SET title = '热 key 与大 key', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '三类缓存故障')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'cache-hot-key';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cache-ttl-design', 'TTL 怎么定', 1,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '过期与一致性'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cache-ttl-design');
UPDATE lesson SET title = 'TTL 怎么定', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '过期与一致性')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'cache-ttl-design';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cache-consistency', '双写一致性与延迟双删', 2,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '过期与一致性'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cache-consistency');
UPDATE lesson SET title = '双写一致性与延迟双删', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '过期与一致性')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'cache-consistency';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cache-multi-level', '多级缓存', 3,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '过期与一致性'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cache-multi-level');
UPDATE lesson SET title = '多级缓存', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '过期与一致性')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'cache-multi-level';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-distributed-lock', '分布式锁', 1,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '分布式能力'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-distributed-lock');
UPDATE lesson SET title = '分布式锁', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '分布式能力')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-distributed-lock';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-counter-rate-limit', '计数器与限流', 2,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '分布式能力'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-counter-rate-limit');
UPDATE lesson SET title = '计数器与限流', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '分布式能力')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-counter-rate-limit';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-session', '会话与登录态', 3,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '分布式能力'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-session');
UPDATE lesson SET title = '会话与登录态', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '分布式能力')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-session';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-persistence', 'RDB 与 AOF', 1,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '持久化与部署'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-persistence');
UPDATE lesson SET title = 'RDB 与 AOF', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '持久化与部署')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-persistence';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-cluster', '主从、哨兵与集群', 2,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '持久化与部署'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-cluster');
UPDATE lesson SET title = '主从、哨兵与集群', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '持久化与部署')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-cluster';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-slowlog', '慢日志与阻塞命令', 1,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '排障与容量'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-slowlog');
UPDATE lesson SET title = '慢日志与阻塞命令', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与容量')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-slowlog';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-memory', '内存与淘汰策略', 2,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '排障与容量'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-memory');
UPDATE lesson SET title = '内存与淘汰策略', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与容量')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-memory';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-spring-integration', 'Spring Data Redis 的正确用法', 1,
       'https://redis.io/docs/latest/develop/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化接入'
WHERE co.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-spring-integration');
UPDATE lesson SET title = 'Spring Data Redis 的正确用法', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化接入')
WHERE course_id = (SELECT id FROM course WHERE slug = 'redis-cache-basics') AND slug = 'redis-spring-integration';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '缓存的本质是「用一份可能过期的副本，换掉一次昂贵的计算或查询」。它解决的问题只有两类：读多写少导致的重复查询，以及需要极低延迟的计数和排行。它的代价也只有一个：一致性 —— 你从此要负责回答「这份副本什么时候该作废」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '缓存的本质是「用一份可能过期的副本，换掉一次昂贵的计算或查询」。它解决的问题只有两类：读多写少导致的重复查询，以及需要极低延迟的计数和排行。它的代价也只有一个：一致性 —— 你从此要负责回答「这份副本什么时候该作废」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '最基本的读写与过期',
       '# 写入并带上过期时间：EX 后面是秒
redis-cli SET product:1001 ''{"name":"机械键盘","price":399}'' EX 300

# 读取
redis-cli GET product:1001

# 剩余存活时间，-1 表示永不过期，-2 表示 key 不存在
redis-cli TTL product:1001

# 只在不存时才写，用于缓存空值防穿透
redis-cli SET product:1001 ''__NULL__'' EX 60 NX', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '最基本的读写与过期', body_md = '# 写入并带上过期时间：EX 后面是秒
redis-cli SET product:1001 ''{"name":"机械键盘","price":399}'' EX 300

# 读取
redis-cli GET product:1001

# 剩余存活时间，-1 表示永不过期，-2 表示 key 不存在
redis-cli TTL product:1001

# 只在不存时才写，用于缓存空值防穿透
redis-cli SET product:1001 ''__NULL__'' EX 60 NX'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'TTL 是缓存最重要的一个参数，比缓存本身还重要：没有过期时间的缓存迟早会变成一份谁也说不清来历的脏数据。EX 用秒、PX 用毫秒，生产上更常用毫秒级来做精细控制。把「不存在」也缓存成占位值（比如 __NULL__，TTL 给 60 秒），是防穿透最省事的办法——代价是数据真被创建后，最多有 60 秒读不到。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'TTL 是缓存最重要的一个参数，比缓存本身还重要：没有过期时间的缓存迟早会变成一份谁也说不清来历的脏数据。EX 用秒、PX 用毫秒，生产上更常用毫秒级来做精细控制。把「不存在」也缓存成占位值（比如 __NULL__，TTL 给 60 秒），是防穿透最省事的办法——代价是数据真被创建后，最多有 60 秒读不到。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '什么该缓存、什么不该',
       '| 场景 | 适合缓存 | 理由 |
| --- | --- | --- |
| 商品详情、配置项、字典表 | 适合 | 读远多于写，短暂不一致可接受 |
| 登录态、短信验证码 | 适合 | 天然需要过期，读频繁 |
| 排行榜、计数器 | 适合 | Redis 的有序集合与原子自增正好对口 |
| 库存余量 | 谨慎 | 一致性要求高，要用原子扣减而非读缓存 |
| 账户余额、交易流水 | 不适合 | 必须强一致，缓存只会制造纠纷 |
| 全文检索 | 不适合 | 该用搜索引擎，缓存命中率会很低 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '什么该缓存、什么不该', body_md = '| 场景 | 适合缓存 | 理由 |
| --- | --- | --- |
| 商品详情、配置项、字典表 | 适合 | 读远多于写，短暂不一致可接受 |
| 登录态、短信验证码 | 适合 | 天然需要过期，读频繁 |
| 排行榜、计数器 | 适合 | Redis 的有序集合与原子自增正好对口 |
| 库存余量 | 谨慎 | 一致性要求高，要用原子扣减而非读缓存 |
| 账户余额、交易流水 | 不适合 | 必须强一致，缓存只会制造纠纷 |
| 全文检索 | 不适合 | 该用搜索引擎，缓存命中率会很低 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先量再缓存',
       '加缓存之前先回答三个问题：这个接口的 QPS 是多少、单次查询耗时多少、数据多久变一次。如果 QPS 只有个位数，加缓存带来的复杂度和收益完全不成比例。缓存是性能优化手段里最容易引入 bug 的一种，不要作为「先加上总没坏处」的默认动作。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先量再缓存', body_md = '加缓存之前先回答三个问题：这个接口的 QPS 是多少、单次查询耗时多少、数据多久变一次。如果 QPS 只有个位数，加缓存带来的复杂度和收益完全不成比例。缓存是性能优化手段里最容易引入 bug 的一种，不要作为「先加上总没坏处」的默认动作。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-what-and-when') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Redis 的价值一半在内存速度，一半在数据结构。选对结构能让一条命令替代几十行应用逻辑，选错则会出现「把 JSON 塞进 String，每次读出来反序列化再改再写回」这种既慢又容易并发覆盖的写法。判断依据是：你要对数据做什么操作，而不是数据长什么样。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Redis 的价值一半在内存速度，一半在数据结构。选对结构能让一条命令替代几十行应用逻辑，选错则会出现「把 JSON 塞进 String，每次读出来反序列化再改再写回」这种既慢又容易并发覆盖的写法。判断依据是：你要对数据做什么操作，而不是数据长什么样。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '按操作选结构',
       '# String：整存整取，计数
SET user:1001:name "张三"
INCR article:9001:views

# Hash：一个对象的多个字段，支持只改某个字段
HSET user:1001 name "张三" age 28 city "杭州"
HINCRBY user:1001 age 1

# List：队列、最新 N 条
LPUSH feed:1001 "post-1"
LTRIM feed:1001 0 99          # 只保留最新 100 条

# Set：去重、交并差（共同关注）
SADD article:9001:liked 1001 1002
SINTERSTORE common:1001:1002 article:9001:liked article:9002:liked

# ZSet：排行榜、延迟队列
ZADD rank:score 95 "player-a" 88 "player-b"
ZREVRANGE rank:score 0 9 WITHSCORES', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '按操作选结构', body_md = '# String：整存整取，计数
SET user:1001:name "张三"
INCR article:9001:views

# Hash：一个对象的多个字段，支持只改某个字段
HSET user:1001 name "张三" age 28 city "杭州"
HINCRBY user:1001 age 1

# List：队列、最新 N 条
LPUSH feed:1001 "post-1"
LTRIM feed:1001 0 99          # 只保留最新 100 条

# Set：去重、交并差（共同关注）
SADD article:9001:liked 1001 1002
SINTERSTORE common:1001:1002 article:9001:liked article:9002:liked

# ZSet：排行榜、延迟队列
ZADD rank:score 95 "player-a" 88 "player-b"
ZREVRANGE rank:score 0 9 WITHSCORES'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'Hash 的省内存技巧：字段少（少于 128 个）且值小时，Redis 用 ziplist 编码，比多个 String 省很多内存。但 Hash 有个致命限制——它不能给单个字段设过期时间，只能整个 key 过期。所以「整个对象一起过期」用 Hash，「每个字段寿命不同」只能用独立的 String key。ZSet 除了排行榜，还常被用来做延迟队列：score 存到期时间戳，用 ZRANGEBYSCORE 取到期任务。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Hash 的省内存技巧：字段少（少于 128 个）且值小时，Redis 用 ziplist 编码，比多个 String 省很多内存。但 Hash 有个致命限制——它不能给单个字段设过期时间，只能整个 key 过期。所以「整个对象一起过期」用 Hash，「每个字段寿命不同」只能用独立的 String key。ZSet 除了排行榜，还常被用来做延迟队列：score 存到期时间戳，用 ZRANGEBYSCORE 取到期任务。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '结构选型速查',
       '| 需求 | 结构 | 关键命令 |
| --- | --- | --- |
| 缓存整个对象 | String（JSON） | SET / GET / SETEX |
| 只改对象某个字段 | Hash | HSET / HGET / HINCRBY |
| 计数、限流 | String | INCR / INCRBY / EXPIRE |
| 最新 N 条、简单队列 | List | LPUSH / RPOP / LTRIM |
| 去重、标签、共同好友 | Set | SADD / SINTER / SCARD |
| 排行榜、延迟队列 | ZSet | ZADD / ZREVRANGE / ZRANGEBYSCORE |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '结构选型速查', body_md = '| 需求 | 结构 | 关键命令 |
| --- | --- | --- |
| 缓存整个对象 | String（JSON） | SET / GET / SETEX |
| 只改对象某个字段 | Hash | HSET / HGET / HINCRBY |
| 计数、限流 | String | INCR / INCRBY / EXPIRE |
| 最新 N 条、简单队列 | List | LPUSH / RPOP / LTRIM |
| 去重、标签、共同好友 | Set | SADD / SINTER / SCARD |
| 排行榜、延迟队列 | ZSet | ZADD / ZREVRANGE / ZRANGEBYSCORE |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要用 KEYS 扫库',
       'KEYS pattern 会阻塞整个 Redis（单线程），生产上执行一次可能卡住几秒，所有业务一起超时。要用 SCAN 游标迭代，它分批返回、不阻塞。更好的做法是从设计上避免按模式查 key——维护一个索引 Set，或者用明确的命名空间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要用 KEYS 扫库', body_md = 'KEYS pattern 会阻塞整个 Redis（单线程），生产上执行一次可能卡住几秒，所有业务一起超时。要用 SCAN 游标迭代，它分批返回、不阻塞。更好的做法是从设计上避免按模式查 key——维护一个索引 Set，或者用明确的命名空间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-data-structures') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'key 的设计决定了三件事：能不能一眼看懂、能不能按业务批量清理、集群下会不会倾斜。通用约定是「业务:实体:id[:子维度]」，用冒号分层，全部小写，避免空格与中文。这不是审美问题——线上排查时你要用 SCAN 按前缀找 key，命名混乱就没法查。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'key 的设计决定了三件事：能不能一眼看懂、能不能按业务批量清理、集群下会不会倾斜。通用约定是「业务:实体:id[:子维度]」，用冒号分层，全部小写，避免空格与中文。这不是审美问题——线上排查时你要用 SCAN 按前缀找 key，命名混乱就没法查。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '一套可维护的命名',
       '# 业务前缀 + 实体 + id + 维度
product:detail:1001
product:stock:1001
user:1001:profile
user:1001:session

# 带版本号，方便整体切换数据结构
v2:product:detail:1001

# 集群模式：用花括号把同一业务的 key 固定到同一个槽
cart:{user:1001}:items
cart:{user:1001}:total', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '一套可维护的命名', body_md = '# 业务前缀 + 实体 + id + 维度
product:detail:1001
product:stock:1001
user:1001:profile
user:1001:session

# 带版本号，方便整体切换数据结构
v2:product:detail:1001

# 集群模式：用花括号把同一业务的 key 固定到同一个槽
cart:{user:1001}:items
cart:{user:1001}:total'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '花括号是 Redis Cluster 的 hash tag 语法：只有花括号里的内容参与槽计算，所以 cart:{user:1001}:items 和 cart:{user:1001}:total 一定落在同一个节点上，可以用 MULTI 或 Lua 脚本原子操作它们。不加花括号时，同一用户的购物车可能被分到不同节点，跨节点事务直接不可用。代价是热点集中——如果某个用户特别热，他的所有 key 都在一个节点上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '花括号是 Redis Cluster 的 hash tag 语法：只有花括号里的内容参与槽计算，所以 cart:{user:1001}:items 和 cart:{user:1001}:total 一定落在同一个节点上，可以用 MULTI 或 Lua 脚本原子操作它们。不加花括号时，同一用户的购物车可能被分到不同节点，跨节点事务直接不可用。代价是热点集中——如果某个用户特别热，他的所有 key 都在一个节点上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'key 设计检查项',
       '| 检查项 | 好的做法 | 坏的做法 |
| --- | --- | --- |
| 可读性 | product:detail:1001 | pd1001 |
| 分层 | 冒号分隔，层级固定 | 混用下划线、点、短横线 |
| 长度 | 控制在 100 字节内 | 把整段 JSON 拼进 key |
| 集群 | 需要原子的 key 共享 hash tag | 同业务 key 散落各节点 |
| 生命周期 | 一定设 TTL | 永不过期且无人清理 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'key 设计检查项', body_md = '| 检查项 | 好的做法 | 坏的做法 |
| --- | --- | --- |
| 可读性 | product:detail:1001 | pd1001 |
| 分层 | 冒号分隔，层级固定 | 混用下划线、点、短横线 |
| 长度 | 控制在 100 字节内 | 把整段 JSON 拼进 key |
| 集群 | 需要原子的 key 共享 hash tag | 同业务 key 散落各节点 |
| 生命周期 | 一定设 TTL | 永不过期且无人清理 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'key 太长会浪费内存',
       'Redis 的 key 也是要存的内存，一万个 200 字节的 key 就是 2MB 纯开销。但也不要为了省内存把 key 缩成天书——排查成本远高于那点内存。折中方案是业务前缀用缩写（pd 代替 product），维度名保持可读。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'key 太长会浪费内存', body_md = 'Redis 的 key 也是要存的内存，一万个 200 字节的 key 就是 2MB 纯开销。但也不要为了省内存把 key 缩成天书——排查成本远高于那点内存。折中方案是业务前缀用缩写（pd 代替 product），维度名保持可读。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-key-design') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Cache-Aside（旁路缓存）是最常用的缓存模式：业务代码自己管缓存，读的时候先看缓存、没有再查库并回填，写的时候先改库、再让缓存失效。它的好处是不依赖任何框架魔法，逻辑一目了然；代价是所有读写路径都得自己保证顺序正确。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Cache-Aside（旁路缓存）是最常用的缓存模式：业务代码自己管缓存，读的时候先看缓存、没有再查库并回填，写的时候先改库、再让缓存失效。它的好处是不依赖任何框架魔法，逻辑一目了然；代价是所有读写路径都得自己保证顺序正确。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, 'Cache-Aside 的读写路径',
       'cache-aside-pattern', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = 'Cache-Aside 的读写路径', body_md = 'cache-aside-pattern'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '读路径有三个必须处理的细节。第一，缓存未命中要回源，回源后无论查到什么都要回填——查不到也要写一个短 TTL 的空值占位。第二，回填的 TTL 要加随机抖动，否则一批 key 同时过期会把压力瞬间打回数据库。第三，回源失败不要写缓存，否则一个临时故障会被固化成持续几分钟的错误数据。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '读路径有三个必须处理的细节。第一，缓存未命中要回源，回源后无论查到什么都要回填——查不到也要写一个短 TTL 的空值占位。第二，回填的 TTL 要加随机抖动，否则一批 key 同时过期会把压力瞬间打回数据库。第三，回源失败不要写缓存，否则一个临时故障会被固化成持续几分钟的错误数据。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '四种缓存写策略',
       '| 策略 | 写操作 | 一致性 | 适用 |
| --- | --- | --- | --- |
| Cache-Aside 先写库再删缓存 | 写库 → DEL | 好（窗口极短） | 绝大多数业务 |
| 先删缓存再写库 | DEL → 写库 | 差（并发读会回填旧值） | 不推荐 |
| Write-Through | 写缓存，缓存同步写库 | 好 | 缓存层支持时 |
| Write-Behind | 只写缓存，异步刷库 | 差（可能丢数据） | 高写入、可容忍丢失 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '四种缓存写策略', body_md = '| 策略 | 写操作 | 一致性 | 适用 |
| --- | --- | --- | --- |
| Cache-Aside 先写库再删缓存 | 写库 → DEL | 好（窗口极短） | 绝大多数业务 |
| 先删缓存再写库 | DEL → 写库 | 差（并发读会回填旧值） | 不推荐 |
| Write-Through | 写缓存，缓存同步写库 | 好 | 缓存层支持时 |
| Write-Behind | 只写缓存，异步刷库 | 差（可能丢数据） | 高写入、可容忍丢失 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '顺序不能反',
       '「先写库、再删缓存」是唯一安全的顺序。反过来先删缓存，在删完到写库完成之间，任何一次读请求都会把旧值重新填进缓存，而且这个旧值会一直留到 TTL 到期。这个窗口可能只有几毫秒，但在高并发下必然被踩到。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '顺序不能反', body_md = '「先写库、再删缓存」是唯一安全的顺序。反过来先删缓存，在删完到写库完成之间，任何一次读请求都会把旧值重新填进缓存，而且这个旧值会一直留到 TTL 到期。这个窗口可能只有几毫秒，但在高并发下必然被踩到。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '写操作之后对缓存做「删除」还是「更新」，是个经常被争论的问题。结论很明确：优先删除。原因是更新缓存在并发下会产生覆盖顺序问题：两个线程同时更新，A 先写库、B 后写库，但 B 先更新缓存、A 后更新缓存，最终缓存里是 A 的旧值，而且要等 TTL 才自愈。删除则只有「有值/无值」两态，最坏结果是多一次回源。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '写操作之后对缓存做「删除」还是「更新」，是个经常被争论的问题。结论很明确：优先删除。原因是更新缓存在并发下会产生覆盖顺序问题：两个线程同时更新，A 先写库、B 后写库，但 B 先更新缓存、A 后更新缓存，最终缓存里是 A 的旧值，而且要等 TTL 才自愈。删除则只有「有值/无值」两态，最坏结果是多一次回源。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '先写库、再删缓存的落地写法',
       '@Transactional
public void update(Product product) {
    productRepository.save(product);

    // 事务提交后再删，避免「删了但事务回滚」导致缓存被误清
    TransactionSynchronizationManager.registerSynchronization(
        new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                cache.delete("product:detail:" + product.getId());
            }
        });
}

// 删除失败的兜底：进重试队列，靠 TTL 最终自愈
// 不要 try-catch 后吞掉，至少打一条带 key 的告警日志', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '先写库、再删缓存的落地写法', body_md = '@Transactional
public void update(Product product) {
    productRepository.save(product);

    // 事务提交后再删，避免「删了但事务回滚」导致缓存被误清
    TransactionSynchronizationManager.registerSynchronization(
        new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                cache.delete("product:detail:" + product.getId());
            }
        });
}

// 删除失败的兜底：进重试队列，靠 TTL 最终自愈
// 不要 try-catch 后吞掉，至少打一条带 key 的告警日志'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '「事务提交后再删」这一点经常被忽略。如果直接在事务里删，事务后续回滚了，缓存已经被清掉——这不致命（下次读会回源到正确数据），但会在回滚窗口内产生一批无谓的数据库查询。更重要的是，如果在事务里删完、还没提交时就有并发读请求回源，读到的仍是未提交的旧值，于是旧值又被写回缓存，形成「删了等于没删」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「事务提交后再删」这一点经常被忽略。如果直接在事务里删，事务后续回滚了，缓存已经被清掉——这不致命（下次读会回源到正确数据），但会在回滚窗口内产生一批无谓的数据库查询。更重要的是，如果在事务里删完、还没提交时就有并发读请求回源，读到的仍是未提交的旧值，于是旧值又被写回缓存，形成「删了等于没删」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '删除失败的兜底层次',
       '| 手段 | 效果 | 成本 |
| --- | --- | --- |
| TTL 兜底 | 最多脏到过期 | 零（必须有） |
| 重试队列（MQ / 本地队列） | 秒级修复 | 中 |
| 订阅 binlog（Canal） | 准实时、与业务解耦 | 高 |
| 双删（删-延迟-再删） | 覆盖读回填窗口 | 低，但延迟值难调 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '删除失败的兜底层次', body_md = '| 手段 | 效果 | 成本 |
| --- | --- | --- |
| TTL 兜底 | 最多脏到过期 | 零（必须有） |
| 重试队列（MQ / 本地队列） | 秒级修复 | 中 |
| 订阅 binlog（Canal） | 准实时、与业务解耦 | 高 |
| 双删（删-延迟-再删） | 覆盖读回填窗口 | 低，但延迟值难调 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '延迟双删的延迟怎么定',
       '双删的第二次删除要等「一次读回源 + 写缓存」的最长耗时，通常取 500ms~1s。这个值靠猜，网络抖动时就失效。所以双删只是缓解手段，真正的兜底是 TTL 和 binlog 订阅。不要把它当成强一致方案，它做不到。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '延迟双删的延迟怎么定', body_md = '双删的第二次删除要等「一次读回源 + 写缓存」的最长耗时，通常取 500ms~1s。这个值靠猜，网络抖动时就失效。所以双删只是缓解手段，真正的兜底是 TTL 和 binlog 订阅。不要把它当成强一致方案，它做不到。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-write-strategies') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '冷启动是所有缓存方案共同的痛点：服务刚发布、缓存刚清空，所有请求同时打到数据库，数据库可能直接被打挂——这就是「启动即雪崩」。预热是在流量进来之前把热点数据灌进缓存，让第一批真实请求就能命中。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '冷启动是所有缓存方案共同的痛点：服务刚发布、缓存刚清空，所有请求同时打到数据库，数据库可能直接被打挂——这就是「启动即雪崩」。预热是在流量进来之前把热点数据灌进缓存，让第一批真实请求就能命中。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '启动时预热热点数据',
       '@Component
public class CacheWarmup implements ApplicationRunner {

    private final ProductRepository repository;
    private final StringRedisTemplate redis;

    @Override
    public void run(ApplicationArguments args) {
        // 只预热 Top N，全量预热在百万级数据上会拖慢启动几分钟
        List<Product> hot = repository.findTopSold(500);
        for (Product p : hot) {
            String key = "product:detail:" + p.getId();
            redis.opsForValue().set(key, Json.write(p),
                    Duration.ofMinutes(30 + ThreadLocalRandom.current().nextInt(10)));
        }
        log.info("cache warmup done, {} keys", hot.size());
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '启动时预热热点数据', body_md = '@Component
public class CacheWarmup implements ApplicationRunner {

    private final ProductRepository repository;
    private final StringRedisTemplate redis;

    @Override
    public void run(ApplicationArguments args) {
        // 只预热 Top N，全量预热在百万级数据上会拖慢启动几分钟
        List<Product> hot = repository.findTopSold(500);
        for (Product p : hot) {
            String key = "product:detail:" + p.getId();
            redis.opsForValue().set(key, Json.write(p),
                    Duration.ofMinutes(30 + ThreadLocalRandom.current().nextInt(10)));
        }
        log.info("cache warmup done, {} keys", hot.size());
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '预热的三个要点。第一，只预热真正的热点——按访问日志或销量取 Top N，全量预热既慢又浪费内存。第二，预热要能失败：数据库还没就绪时预热失败不应阻止应用启动，打个 warn 让流量自然回源即可。第三，多个实例同时启动会重复预热，可以用分布式锁让只有一个实例执行，其余跳过。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '预热的三个要点。第一，只预热真正的热点——按访问日志或销量取 Top N，全量预热既慢又浪费内存。第二，预热要能失败：数据库还没就绪时预热失败不应阻止应用启动，打个 warn 让流量自然回源即可。第三，多个实例同时启动会重复预热，可以用分布式锁让只有一个实例执行，其余跳过。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '预热时机',
       '| 时机 | 做法 | 适用 |
| --- | --- | --- |
| 应用启动 | ApplicationRunner 灌 Top N | 数据量小、变更慢 |
| 定时任务 | 每天低峰期刷新 | 榜单、配置类数据 |
| 发布后手动触发 | 管理端按钮调接口 | 大促前、缓存被误清后 |
| 数据变更时 | binlog 或事件驱动更新 | 准实时要求 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '预热时机', body_md = '| 时机 | 做法 | 适用 |
| --- | --- | --- |
| 应用启动 | ApplicationRunner 灌 Top N | 数据量小、变更慢 |
| 定时任务 | 每天低峰期刷新 | 榜单、配置类数据 |
| 发布后手动触发 | 管理端按钮调接口 | 大促前、缓存被误清后 |
| 数据变更时 | binlog 或事件驱动更新 | 准实时要求 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '批量预热用 pipeline',
       '一条一条 SET 五百次就是五百个往返。用 pipeline 把命令攒起来一次发，同样数据量耗时能降到十分之一。几万条以上考虑用 --pipe 模式或直接写 RDB 文件导入。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '批量预热用 pipeline', body_md = '一条一条 SET 五百次就是五百个往返。用 pipeline 把命令攒起来一次发，同样数据量耗时能降到十分之一。几万条以上考虑用 --pipe 模式或直接写 RDB 文件导入。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-warmup') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '穿透指查询一个「数据库里根本不存在」的键。缓存永远不命中，每次请求都穿过缓存打到数据库。正常业务里这不致命，但如果有攻击者用随机 id 刷接口，数据库每秒要处理上万次必然为空的查询。它和击穿的区别是：击穿是「有数据但缓存过期」，穿透是「数据本来就不存在」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '穿透指查询一个「数据库里根本不存在」的键。缓存永远不命中，每次请求都穿过缓存打到数据库。正常业务里这不致命，但如果有攻击者用随机 id 刷接口，数据库每秒要处理上万次必然为空的查询。它和击穿的区别是：击穿是「有数据但缓存过期」，穿透是「数据本来就不存在」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '两种防穿透手段',
       '// 1. 缓存空值：实现最简单，注意 TTL 要短
public Product get(long id) {
    String key = "product:detail:" + id;
    String cached = redis.opsForValue().get(key);
    if (NULL_MARK.equals(cached)) {
        throw new NotFoundException(id);
    }
    if (cached != null) {
        return Json.read(cached, Product.class);
    }

    Product p = repository.findById(id).orElse(null);
    if (p == null) {
        // 空值占位，60 秒；太长会导致新建数据迟迟读不到
        redis.opsForValue().set(key, NULL_MARK, Duration.ofSeconds(60));
        throw new NotFoundException(id);
    }
    redis.opsForValue().set(key, Json.write(p), Duration.ofMinutes(30));
    return p;
}

// 2. 布隆过滤器：在入口处挡掉一定不存在的 key
// if (!bloom.mightContain(id)) throw new NotFoundException(id);', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '两种防穿透手段', body_md = '// 1. 缓存空值：实现最简单，注意 TTL 要短
public Product get(long id) {
    String key = "product:detail:" + id;
    String cached = redis.opsForValue().get(key);
    if (NULL_MARK.equals(cached)) {
        throw new NotFoundException(id);
    }
    if (cached != null) {
        return Json.read(cached, Product.class);
    }

    Product p = repository.findById(id).orElse(null);
    if (p == null) {
        // 空值占位，60 秒；太长会导致新建数据迟迟读不到
        redis.opsForValue().set(key, NULL_MARK, Duration.ofSeconds(60));
        throw new NotFoundException(id);
    }
    redis.opsForValue().set(key, Json.write(p), Duration.ofMinutes(30));
    return p;
}

// 2. 布隆过滤器：在入口处挡掉一定不存在的 key
// if (!bloom.mightContain(id)) throw new NotFoundException(id);'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '布隆过滤器用极小的内存表达「某元素一定不存在 / 可能存在」，所以它只能挡掉一部分请求，但绝不会误杀存在的 id。它的问题是删除困难（标准布隆过滤器不支持删除，要用计数布隆或定期重建），以及需要预热全量 id。实际项目里常把两者结合：布隆挡第一层，空值缓存兜第二层。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '布隆过滤器用极小的内存表达「某元素一定不存在 / 可能存在」，所以它只能挡掉一部分请求，但绝不会误杀存在的 id。它的问题是删除困难（标准布隆过滤器不支持删除，要用计数布隆或定期重建），以及需要预热全量 id。实际项目里常把两者结合：布隆挡第一层，空值缓存兜第二层。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '两种方案对比',
       '| 方案 | 内存成本 | 准确性 | 维护成本 |
| --- | --- | --- | --- |
| 缓存空值 | 每个不存在的 id 一个 key | 精确 | 低，注意 TTL |
| 布隆过滤器 | 极低（百万级约 1MB） | 有假阳性，无假阴性 | 中，需预热与重建 |
| 参数校验 | 零 | 只能挡格式不对的 | 低 |
| 限流 | 零 | 治标不治本 | 低 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两种方案对比', body_md = '| 方案 | 内存成本 | 准确性 | 维护成本 |
| --- | --- | --- | --- |
| 缓存空值 | 每个不存在的 id 一个 key | 精确 | 低，注意 TTL |
| 布隆过滤器 | 极低（百万级约 1MB） | 有假阳性，无假阴性 | 中，需预热与重建 |
| 参数校验 | 零 | 只能挡格式不对的 | 低 |
| 限流 | 零 | 治标不治本 | 低 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '空值缓存的 TTL 别设太长',
       '如果业务会「先查后建」（用户先访问一个即将生成的 id），空值缓存太长会导致新建后读不到。经验值是 30~60 秒，并且在新数据创建时主动删掉对应空值 key。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '空值缓存的 TTL 别设太长', body_md = '如果业务会「先查后建」（用户先访问一个即将生成的 id），空值缓存太长会导致新建后读不到。经验值是 30~60 秒，并且在新数据创建时主动删掉对应空值 key。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-penetration') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '击穿是「单个热点 key 过期瞬间，大量并发请求同时回源」，数据库上出现一个尖峰。雪崩是「大量 key 同一时刻过期」或「缓存整体不可用」，压力从尖峰变成持续洪水。两者的共同点是都会把数据库打死，区别是波及范围。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '击穿是「单个热点 key 过期瞬间，大量并发请求同时回源」，数据库上出现一个尖峰。雪崩是「大量 key 同一时刻过期」或「缓存整体不可用」，压力从尖峰变成持续洪水。两者的共同点是都会把数据库打死，区别是波及范围。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '互斥重建 + 逻辑过期',
       '// 方案一：互斥锁，只让一个线程回源，其余等待
public Product getWithLock(long id) {
    String key = "product:detail:" + id;
    String cached = redis.opsForValue().get(key);
    if (cached != null) return Json.read(cached, Product.class);

    String lockKey = "lock:rebuild:" + id;
    Boolean got = redis.opsForValue().setIfAbsent(lockKey, "1", Duration.ofSeconds(3));
    if (Boolean.TRUE.equals(got)) {
        try {
            Product p = repository.findById(id).orElseThrow();
            redis.opsForValue().set(key, Json.write(p), jitter(Duration.ofMinutes(30)));
            return p;
        } finally {
            redis.delete(lockKey);
        }
    }
    // 没抢到锁：短暂等待后重试读缓存，不要直接回源
    sleep(50);
    return getWithLock(id);
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '互斥重建 + 逻辑过期', body_md = '// 方案一：互斥锁，只让一个线程回源，其余等待
public Product getWithLock(long id) {
    String key = "product:detail:" + id;
    String cached = redis.opsForValue().get(key);
    if (cached != null) return Json.read(cached, Product.class);

    String lockKey = "lock:rebuild:" + id;
    Boolean got = redis.opsForValue().setIfAbsent(lockKey, "1", Duration.ofSeconds(3));
    if (Boolean.TRUE.equals(got)) {
        try {
            Product p = repository.findById(id).orElseThrow();
            redis.opsForValue().set(key, Json.write(p), jitter(Duration.ofMinutes(30)));
            return p;
        } finally {
            redis.delete(lockKey);
        }
    }
    // 没抢到锁：短暂等待后重试读缓存，不要直接回源
    sleep(50);
    return getWithLock(id);
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '互斥锁的代价是「重建期间其他请求要等」，如果回源很慢（比如 3 秒），用户会明显感知卡顿。逻辑过期是另一种思路：缓存里存一个逻辑过期时间，值过期后先返回旧值，同时异步触发重建，用户永远不用等。代价是短期内读到旧数据，适用于「可以容忍秒级延迟但绝不能卡」的场景。雪崩的防法更简单：TTL 加随机抖动，把过期时间打散。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '互斥锁的代价是「重建期间其他请求要等」，如果回源很慢（比如 3 秒），用户会明显感知卡顿。逻辑过期是另一种思路：缓存里存一个逻辑过期时间，值过期后先返回旧值，同时异步触发重建，用户永远不用等。代价是短期内读到旧数据，适用于「可以容忍秒级延迟但绝不能卡」的场景。雪崩的防法更简单：TTL 加随机抖动，把过期时间打散。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三种防护手段',
       '| 手段 | 解决什么 | 代价 |
| --- | --- | --- |
| TTL 随机抖动 | 雪崩（同时过期） | 无 |
| 互斥锁重建 | 击穿（热点 key 并发回源） | 重建期间请求等待 |
| 逻辑过期 + 异步重建 | 击穿，且不阻塞 | 短期读到旧数据 |
| 多级缓存 | 缓存整体不可用 | 架构复杂度 |
| 熔断降级 | 数据库被打挂前止损 | 功能不可用 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种防护手段', body_md = '| 手段 | 解决什么 | 代价 |
| --- | --- | --- |
| TTL 随机抖动 | 雪崩（同时过期） | 无 |
| 互斥锁重建 | 击穿（热点 key 并发回源） | 重建期间请求等待 |
| 逻辑过期 + 异步重建 | 击穿，且不阻塞 | 短期读到旧数据 |
| 多级缓存 | 缓存整体不可用 | 架构复杂度 |
| 熔断降级 | 数据库被打挂前止损 | 功能不可用 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '抖动不要用固定值',
       'TTL 加抖动要加随机数而不是固定偏移（比如统一 30 分钟 ±0 秒等于没加）。常见写法是基础 TTL 加 0~10% 的随机量。如果一批 key 是在同一秒写入的，即使加了抖动，它们的过期时间仍然会集中在同一分钟，考虑写入时间也打散。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '抖动不要用固定值', body_md = 'TTL 加抖动要加随机数而不是固定偏移（比如统一 30 分钟 ±0 秒等于没加）。常见写法是基础 TTL 加 0~10% 的随机量。如果一批 key 是在同一秒写入的，即使加了抖动，它们的过期时间仍然会集中在同一分钟，考虑写入时间也打散。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-avalanche') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '热 key 是「单个 key 的 QPS 高到打满一个 Redis 节点」的情况。Redis 是单线程处理命令，一个 key 每秒几十万次访问，足以让所在节点的其他请求排队。大 key 是「单个 key 的 value 达到几 MB 甚至上百 MB」，读一次要占用网络带宽、写一次要阻塞更久，删除时甚至可能卡住几秒。两者经常结伴出现：热点商品的全量详情就是典型的大 key。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '热 key 是「单个 key 的 QPS 高到打满一个 Redis 节点」的情况。Redis 是单线程处理命令，一个 key 每秒几十万次访问，足以让所在节点的其他请求排队。大 key 是「单个 key 的 value 达到几 MB 甚至上百 MB」，读一次要占用网络带宽、写一次要阻塞更久，删除时甚至可能卡住几秒。两者经常结伴出现：热点商品的全量详情就是典型的大 key。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '发现与拆解',
       '# 找出大 key（生产用 --bigkeys，会抽样扫描，不要在高峰跑）
redis-cli --bigkeys

# 找出热 key：先用 MONITOR 采样（会明显影响性能，只适合短时排查）
redis-cli --hotkeys        # 需要 maxmemory-policy 为 lfu 系列

# 拆解：把一个大 Hash 按字段分片成多个 key
HSET product:detail:1001:base name "机械键盘" price 399
HSET product:detail:1001:stock available 120
HSET product:detail:1001:desc  html "..."

# 热 key 加本地缓存，减少对 Redis 的访问
# Caffeine.newBuilder().maximumSize(1000).expireAfterWrite(5, SECONDS)', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '发现与拆解', body_md = '# 找出大 key（生产用 --bigkeys，会抽样扫描，不要在高峰跑）
redis-cli --bigkeys

# 找出热 key：先用 MONITOR 采样（会明显影响性能，只适合短时排查）
redis-cli --hotkeys        # 需要 maxmemory-policy 为 lfu 系列

# 拆解：把一个大 Hash 按字段分片成多个 key
HSET product:detail:1001:base name "机械键盘" price 399
HSET product:detail:1001:stock available 120
HSET product:detail:1001:desc  html "..."

# 热 key 加本地缓存，减少对 Redis 的访问
# Caffeine.newBuilder().maximumSize(1000).expireAfterWrite(5, SECONDS)'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '热 key 的解法通常分两层：本地缓存挡住绝大部分读（Caffeine 的 5 秒过期已经能削掉 90% 的流量），Redis 只承担穿透到本地之后的请求。代价是本地缓存有 5 秒延迟，多实例之间可能不一致。如果连 5 秒都不能忍，就把热 key 复制成多份（key:1 到 key:10），读时随机选一份，把压力分散到不同节点。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '热 key 的解法通常分两层：本地缓存挡住绝大部分读（Caffeine 的 5 秒过期已经能削掉 90% 的流量），Redis 只承担穿透到本地之后的请求。代价是本地缓存有 5 秒延迟，多实例之间可能不一致。如果连 5 秒都不能忍，就把热 key 复制成多份（key:1 到 key:10），读时随机选一份，把压力分散到不同节点。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '热 key 与大 key 的处理',
       '| 问题 | 判断标准 | 处理 |
| --- | --- | --- |
| 热 key | 单 key QPS 占比超过 10% | 本地缓存、key 分片 |
| 大 key（String） | value > 10KB | 拆字段、压缩、只存必要部分 |
| 大 key（Hash/List） | 元素数 > 5000 | 分片成多个 key |
| 大 key 删除 | DEL 阻塞 | 用 UNLINK 异步删除 |
| 大 key 遍历 | HGETALL 阻塞 | 用 HSCAN 分批 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '热 key 与大 key 的处理', body_md = '| 问题 | 判断标准 | 处理 |
| --- | --- | --- |
| 热 key | 单 key QPS 占比超过 10% | 本地缓存、key 分片 |
| 大 key（String） | value > 10KB | 拆字段、压缩、只存必要部分 |
| 大 key（Hash/List） | 元素数 > 5000 | 分片成多个 key |
| 大 key 删除 | DEL 阻塞 | 用 UNLINK 异步删除 |
| 大 key 遍历 | HGETALL 阻塞 | 用 HSCAN 分批 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '删除大 key 用 UNLINK',
       'DEL 一个百万元素的 Hash 会让 Redis 卡住好几秒，期间所有请求排队。UNLINK 把释放内存的工作放到后台线程，主线程立即返回。这是低版本升级到 4.0 之后最值得改的一个习惯。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '删除大 key 用 UNLINK', body_md = 'DEL 一个百万元素的 Hash 会让 Redis 卡住好几秒，期间所有请求排队。UNLINK 把释放内存的工作放到后台线程，主线程立即返回。这是低版本升级到 4.0 之后最值得改的一个习惯。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-hot-key') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'TTL 的本质是「你愿意容忍多久的脏数据」。定得太长，数据变更后用户长时间看到旧值；定得太短，缓存命中率低，等于白加。合理的起点是「业务能接受的最大延迟」，再根据实际命中率调整——如果命中率低于 80%，说明 TTL 太短或热点太分散。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'TTL 的本质是「你愿意容忍多久的脏数据」。定得太长，数据变更后用户长时间看到旧值；定得太短，缓存命中率低，等于白加。合理的起点是「业务能接受的最大延迟」，再根据实际命中率调整——如果命中率低于 80%，说明 TTL 太短或热点太分散。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '过期策略的几个细节',
       '# 设置 TTL 的三种方式
SET k v EX 300              # 原子：写值同时设过期
SETEX k 300 v               # 等价写法
SET k v                     # 先写
EXPIRE k 300                # 再设过期——两步之间有窗口，进程挂了就永不过期

# 更新值但不重置 TTL（保留原有过期时间）
SET k v KEEPTTL

# 查看过期策略与淘汰情况
redis-cli CONFIG GET maxmemory-policy
redis-cli INFO stats | grep expired', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '过期策略的几个细节', body_md = '# 设置 TTL 的三种方式
SET k v EX 300              # 原子：写值同时设过期
SETEX k 300 v               # 等价写法
SET k v                     # 先写
EXPIRE k 300                # 再设过期——两步之间有窗口，进程挂了就永不过期

# 更新值但不重置 TTL（保留原有过期时间）
SET k v KEEPTTL

# 查看过期策略与淘汰情况
redis-cli CONFIG GET maxmemory-policy
redis-cli INFO stats | grep expired'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '「先 SET 再 EXPIRE」是线上最常见的「永不过期 key」来源：两条命令不是原子的，中间进程崩溃或被 kill，key 就永久留下了。永远用 SET 的 EX/PX 参数一次写完。另一个细节是 KEEPTTL：更新缓存内容时如果不带它，TTL 会被重置为 -1（永不过期），这在高频更新的 key 上会悄悄制造出一批永久 key。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「先 SET 再 EXPIRE」是线上最常见的「永不过期 key」来源：两条命令不是原子的，中间进程崩溃或被 kill，key 就永久留下了。永远用 SET 的 EX/PX 参数一次写完。另一个细节是 KEEPTTL：更新缓存内容时如果不带它，TTL 会被重置为 -1（永不过期），这在高频更新的 key 上会悄悄制造出一批永久 key。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '按数据特性定 TTL',
       '| 数据类型 | 建议 TTL | 理由 |
| --- | --- | --- |
| 配置、字典 | 10~30 分钟 | 变更少，长一点提高命中率 |
| 商品详情 | 5~30 分钟 + 抖动 | 变更中等，可容忍短暂旧值 |
| 用户资料 | 1~5 分钟 | 用户改完想立刻看到 |
| 空值占位 | 30~60 秒 | 太长会影响新建数据可见性 |
| 验证码 | 5 分钟 | 业务规定的有效期 |
| 排行榜 | 1~10 分钟 | 可接受分钟级延迟 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '按数据特性定 TTL', body_md = '| 数据类型 | 建议 TTL | 理由 |
| --- | --- | --- |
| 配置、字典 | 10~30 分钟 | 变更少，长一点提高命中率 |
| 商品详情 | 5~30 分钟 + 抖动 | 变更中等，可容忍短暂旧值 |
| 用户资料 | 1~5 分钟 | 用户改完想立刻看到 |
| 空值占位 | 30~60 秒 | 太长会影响新建数据可见性 |
| 验证码 | 5 分钟 | 业务规定的有效期 |
| 排行榜 | 1~10 分钟 | 可接受分钟级延迟 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '用 TTL 兜底一切',
       '任何缓存都应该有 TTL，哪怕是「永不变更」的字典表。因为一定会有一次写入失败、一次删除遗漏、一次代码 bug 让缓存与数据库脱节，TTL 是唯一不依赖代码正确性的自愈机制。宁可设 24 小时，也不要设成永不过期。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用 TTL 兜底一切', body_md = '任何缓存都应该有 TTL，哪怕是「永不变更」的字典表。因为一定会有一次写入失败、一次删除遗漏、一次代码 bug 让缓存与数据库脱节，TTL 是唯一不依赖代码正确性的自愈机制。宁可设 24 小时，也不要设成永不过期。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-ttl-design') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '缓存与数据库的双写一致性，严格来说在「不使用分布式事务」的前提下做不到强一致，只能做到「最终一致 + 极短的脏读窗口」。所以讨论的重点不是「怎么保证一致」，而是「脏读窗口有多长、业务能不能接受」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '缓存与数据库的双写一致性，严格来说在「不使用分布式事务」的前提下做不到强一致，只能做到「最终一致 + 极短的脏读窗口」。所以讨论的重点不是「怎么保证一致」，而是「脏读窗口有多长、业务能不能接受」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '延迟双删的实现',
       'public void update(Product product) {
    String key = "product:detail:" + product.getId();

    // 第一次删：清掉旧值
    cache.delete(key);

    // 写库（事务内）
    productRepository.save(product);

    // 第二次删：延迟一段时间，覆盖「删后-写库前」被回填的旧值
    scheduler.schedule(() -> cache.delete(key), 500, TimeUnit.MILLISECONDS);
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '延迟双删的实现', body_md = 'public void update(Product product) {
    String key = "product:detail:" + product.getId();

    // 第一次删：清掉旧值
    cache.delete(key);

    // 写库（事务内）
    productRepository.save(product);

    // 第二次删：延迟一段时间，覆盖「删后-写库前」被回填的旧值
    scheduler.schedule(() -> cache.delete(key), 500, TimeUnit.MILLISECONDS);
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '延迟双删能覆盖读回填的窗口，但它有两个硬伤：延迟时间只能猜，而且第二次删除失败就前功尽弃。所以它适合「一致性要求较高、又不想引入 binlog 订阅」的中间场景。如果业务真的不能容忍脏读（比如账户余额），正确做法是不缓存，或者缓存只用于展示、交易链路直接读库。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '延迟双删能覆盖读回填的窗口，但它有两个硬伤：延迟时间只能猜，而且第二次删除失败就前功尽弃。所以它适合「一致性要求较高、又不想引入 binlog 订阅」的中间场景。如果业务真的不能容忍脏读（比如账户余额），正确做法是不缓存，或者缓存只用于展示、交易链路直接读库。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '一致性方案的分级',
       '| 方案 | 脏读窗口 | 复杂度 | 适用 |
| --- | --- | --- | --- |
| 只设 TTL | 最长一个 TTL | 最低 | 展示类数据 |
| 先写库再删缓存 | 毫秒级 | 低 | 绝大多数业务 |
| 延迟双删 | 亚秒级 | 中 | 一致性要求较高 |
| binlog 订阅（Canal） | 百毫秒级 | 高 | 多写入口、跨服务 |
| 不缓存 | 无 | 最低 | 强一致场景 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '一致性方案的分级', body_md = '| 方案 | 脏读窗口 | 复杂度 | 适用 |
| --- | --- | --- | --- |
| 只设 TTL | 最长一个 TTL | 最低 | 展示类数据 |
| 先写库再删缓存 | 毫秒级 | 低 | 绝大多数业务 |
| 延迟双删 | 亚秒级 | 中 | 一致性要求较高 |
| binlog 订阅（Canal） | 百毫秒级 | 高 | 多写入口、跨服务 |
| 不缓存 | 无 | 最低 | 强一致场景 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '强一致就别用缓存',
       '很多人试图用「加锁 + 双删 + 版本号」把缓存做成强一致，最后复杂度爆炸还不可靠。正确的判断是：如果业务不能容忍一次脏读，那它就不该走缓存。缓存是性能工具，不是一致性工具，把它用在不该用的地方，代价是长期维护噩梦。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '强一致就别用缓存', body_md = '很多人试图用「加锁 + 双删 + 版本号」把缓存做成强一致，最后复杂度爆炸还不可靠。正确的判断是：如果业务不能容忍一次脏读，那它就不该走缓存。缓存是性能工具，不是一致性工具，把它用在不该用的地方，代价是长期维护噩梦。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-consistency') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '多级缓存指在应用进程内加一层本地缓存（Caffeine、Guava Cache），Redis 作为第二层。本地缓存的一次读取是纳秒级，完全不走网络，能把 Redis 的 QPS 降一到两个数量级。代价是多实例之间的本地缓存不一致——A 实例更新了数据，B 实例还拿着旧值。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '多级缓存指在应用进程内加一层本地缓存（Caffeine、Guava Cache），Redis 作为第二层。本地缓存的一次读取是纳秒级，完全不走网络，能把 Redis 的 QPS 降一到两个数量级。代价是多实例之间的本地缓存不一致——A 实例更新了数据，B 实例还拿着旧值。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '两级缓存的读路径',
       'public Product get(long id) {
    String key = "product:detail:" + id;

    // L1：本地缓存，5 秒过期，容量上限 1000
    Product local = localCache.getIfPresent(key);
    if (local != null) return local;

    // L2：Redis
    String cached = redis.opsForValue().get(key);
    if (cached != null) {
        Product p = Json.read(cached, Product.class);
        localCache.put(key, p);
        return p;
    }

    // 回源
    Product p = repository.findById(id).orElseThrow();
    redis.opsForValue().set(key, Json.write(p), jitter(Duration.ofMinutes(30)));
    localCache.put(key, p);
    return p;
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '两级缓存的读路径', body_md = 'public Product get(long id) {
    String key = "product:detail:" + id;

    // L1：本地缓存，5 秒过期，容量上限 1000
    Product local = localCache.getIfPresent(key);
    if (local != null) return local;

    // L2：Redis
    String cached = redis.opsForValue().get(key);
    if (cached != null) {
        Product p = Json.read(cached, Product.class);
        localCache.put(key, p);
        return p;
    }

    // 回源
    Product p = repository.findById(id).orElseThrow();
    redis.opsForValue().set(key, Json.write(p), jitter(Duration.ofMinutes(30)));
    localCache.put(key, p);
    return p;
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '本地缓存的三个必须限制：容量上限（不设会 OOM）、过期时间（不设会永久不一致）、以及只缓存「允许短暂不一致」的数据。如果必须让多实例的本地缓存同时失效，可以用 Redis 的 pub/sub 广播失效消息，但消息丢失或延迟依然是可能的，所以过期时间不能省。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '本地缓存的三个必须限制：容量上限（不设会 OOM）、过期时间（不设会永久不一致）、以及只缓存「允许短暂不一致」的数据。如果必须让多实例的本地缓存同时失效，可以用 Redis 的 pub/sub 广播失效消息，但消息丢失或延迟依然是可能的，所以过期时间不能省。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '本地缓存与 Redis 的分工',
       '| 维度 | 本地缓存（Caffeine） | Redis |
| --- | --- | --- |
| 延迟 | 纳秒级 | 亚毫秒级（含网络） |
| 容量 | 受限于 JVM 堆 | 独立进程，可到百 GB |
| 一致性 | 多实例各自为政 | 全局一致 |
| 适用数据 | 极热、可容忍秒级延迟 | 大部分共享数据 |
| 失效 | 各自 TTL，无法精确同步 | DEL 精确失效 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '本地缓存与 Redis 的分工', body_md = '| 维度 | 本地缓存（Caffeine） | Redis |
| --- | --- | --- |
| 延迟 | 纳秒级 | 亚毫秒级（含网络） |
| 容量 | 受限于 JVM 堆 | 独立进程，可到百 GB |
| 一致性 | 多实例各自为政 | 全局一致 |
| 适用数据 | 极热、可容忍秒级延迟 | 大部分共享数据 |
| 失效 | 各自 TTL，无法精确同步 | DEL 精确失效 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '本地缓存只放真正的热数据',
       '本地缓存的价值在于「用极小的容量挡住极高的流量」，所以它只该放 Top 几百的热点。如果把所有数据都往本地缓存放，命中率没提升多少，反而把 JVM 堆吃满，GC 时间上升，整体吞吐下降。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '本地缓存只放真正的热数据', body_md = '本地缓存的价值在于「用极小的容量挡住极高的流量」，所以它只该放 Top 几百的热点。如果把所有数据都往本地缓存放，命中率没提升多少，反而把 JVM 堆吃满，GC 时间上升，整体吞吐下降。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'cache-multi-level') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '分布式锁要满足三条：互斥（同一时刻只有一个持有者）、不死锁（持有者崩溃后能自动释放）、不误删（A 的锁不能被 B 删掉）。Redis 的 SET key value NX PX ttl 一条命令同时满足前两条，value 存一个唯一标识（UUID）来满足第三条。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '分布式锁要满足三条：互斥（同一时刻只有一个持有者）、不死锁（持有者崩溃后能自动释放）、不误删（A 的锁不能被 B 删掉）。Redis 的 SET key value NX PX ttl 一条命令同时满足前两条，value 存一个唯一标识（UUID）来满足第三条。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '加锁与解锁的正确写法',
       'public boolean tryLock(String key, String token, Duration ttl) {
    // NX：不存在才写；PX：毫秒级过期。必须一条命令，分两步会丢原子性
    Boolean ok = redis.opsForValue().setIfAbsent(key, token, ttl);
    return Boolean.TRUE.equals(ok);
}

private static final String UNLOCK_LUA =
        "if redis.call(''get'', KEYS[1]) == ARGV[1] then "
      + "  return redis.call(''del'', KEYS[1]) "
      + "else return 0 end";

public boolean unlock(String key, String token) {
    // 必须比对 token 再删，否则可能删掉别人刚拿到的锁
    Long r = redis.execute(new DefaultRedisScript<>(UNLOCK_LUA, Long.class),
            Collections.singletonList(key), token);
    return r != null && r == 1L;
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '加锁与解锁的正确写法', body_md = 'public boolean tryLock(String key, String token, Duration ttl) {
    // NX：不存在才写；PX：毫秒级过期。必须一条命令，分两步会丢原子性
    Boolean ok = redis.opsForValue().setIfAbsent(key, token, ttl);
    return Boolean.TRUE.equals(ok);
}

private static final String UNLOCK_LUA =
        "if redis.call(''get'', KEYS[1]) == ARGV[1] then "
      + "  return redis.call(''del'', KEYS[1]) "
      + "else return 0 end";

public boolean unlock(String key, String token) {
    // 必须比对 token 再删，否则可能删掉别人刚拿到的锁
    Long r = redis.execute(new DefaultRedisScript<>(UNLOCK_LUA, Long.class),
            Collections.singletonList(key), token);
    return r != null && r == 1L;
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '两个经典陷阱。第一，解锁时「先 GET 比对再 DEL」是两条命令，中间锁可能过期并被别人拿到，结果删掉了别人的锁——必须用 Lua 保证比对与删除的原子性。第二，业务执行时间超过锁的 TTL，锁自动释放后两个线程同时进入临界区，这时需要「看门狗」自动续期（Redisson 内置了这个机制），或者把 TTL 设得远大于最坏执行时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '两个经典陷阱。第一，解锁时「先 GET 比对再 DEL」是两条命令，中间锁可能过期并被别人拿到，结果删掉了别人的锁——必须用 Lua 保证比对与删除的原子性。第二，业务执行时间超过锁的 TTL，锁自动释放后两个线程同时进入临界区，这时需要「看门狗」自动续期（Redisson 内置了这个机制），或者把 TTL 设得远大于最坏执行时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '锁方案的取舍',
       '| 方案 | 可靠性 | 复杂度 | 适用 |
| --- | --- | --- | --- |
| SET NX PX + Lua 解锁 | 单点故障时可能丢锁 | 低 | 一般业务、防重复提交 |
| Redisson（带看门狗） | 同上，但续期省心 | 低（用现成的） | 推荐默认选择 |
| RedLock | 争议大，依赖时钟 | 高 | 不建议用于强一致场景 |
| 数据库唯一索引 | 强（依赖 DB） | 低 | 防重复插入最简单 |
| ZooKeeper / etcd | 强一致 | 高 | 对正确性要求极高的场景 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '锁方案的取舍', body_md = '| 方案 | 可靠性 | 复杂度 | 适用 |
| --- | --- | --- | --- |
| SET NX PX + Lua 解锁 | 单点故障时可能丢锁 | 低 | 一般业务、防重复提交 |
| Redisson（带看门狗） | 同上，但续期省心 | 低（用现成的） | 推荐默认选择 |
| RedLock | 争议大，依赖时钟 | 高 | 不建议用于强一致场景 |
| 数据库唯一索引 | 强（依赖 DB） | 低 | 防重复插入最简单 |
| ZooKeeper / etcd | 强一致 | 高 | 对正确性要求极高的场景 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '能用唯一索引就别用锁',
       '「防止重复提交」这类需求，用数据库唯一索引加 try-catch 更简单可靠：插入成功就是抢到了，失败就返回已处理。分布式锁要处理续期、误删、主从切换丢锁，而唯一索引把这些都交给了数据库。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '能用唯一索引就别用锁', body_md = '「防止重复提交」这类需求，用数据库唯一索引加 try-catch 更简单可靠：插入成功就是抢到了，失败就返回已处理。分布式锁要处理续期、误删、主从切换丢锁，而唯一索引把这些都交给了数据库。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-distributed-lock') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Redis 的 INCR 是原子操作，天然适合计数：接口调用次数、短信发送次数、秒杀库存。限流的核心就是「在时间窗口内计数，超阈值就拒绝」。难点不在计数，而在「窗口怎么划」——固定窗口有临界问题，滑动窗口更准但成本更高。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Redis 的 INCR 是原子操作，天然适合计数：接口调用次数、短信发送次数、秒杀库存。限流的核心就是「在时间窗口内计数，超阈值就拒绝」。难点不在计数，而在「窗口怎么划」——固定窗口有临界问题，滑动窗口更准但成本更高。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三种限流写法',
       '// 1. 固定窗口：简单，但有临界问题（窗口边界两侧各打满一次）
public boolean allowFixed(String userId, int limit) {
    String key = "rl:" + userId + ":" + (System.currentTimeMillis() / 60000);
    Long n = redis.opsForValue().increment(key);
    if (n != null && n == 1L) {
        redis.expire(key, Duration.ofMinutes(2));   // 多留 1 分钟防止边界丢计数
    }
    return n != null && n <= limit;
}

// 2. 滑动窗口：用 ZSet 存请求时间戳，精确但内存开销大
//    ZREMRANGEBYSCORE 清掉窗口外的，ZCARD 统计窗口内的

// 3. 令牌桶：允许突发，用 Lua 脚本保证原子性
//    每秒补充 N 个令牌，桶容量 M，取不到令牌就拒绝', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三种限流写法', body_md = '// 1. 固定窗口：简单，但有临界问题（窗口边界两侧各打满一次）
public boolean allowFixed(String userId, int limit) {
    String key = "rl:" + userId + ":" + (System.currentTimeMillis() / 60000);
    Long n = redis.opsForValue().increment(key);
    if (n != null && n == 1L) {
        redis.expire(key, Duration.ofMinutes(2));   // 多留 1 分钟防止边界丢计数
    }
    return n != null && n <= limit;
}

// 2. 滑动窗口：用 ZSet 存请求时间戳，精确但内存开销大
//    ZREMRANGEBYSCORE 清掉窗口外的，ZCARD 统计窗口内的

// 3. 令牌桶：允许突发，用 Lua 脚本保证原子性
//    每秒补充 N 个令牌，桶容量 M，取不到令牌就拒绝'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '固定窗口的临界问题很典型：限流 100 次/分钟，用户在 12:00:59 打 100 次、12:01:00 再打 100 次，两秒内实际通过了 200 次。如果这是个支付接口，风控就形同虚设。滑动窗口或令牌桶能解决，但要用 Lua 保证「清理 + 计数 + 判断」的原子性，否则并发下计数会不准。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '固定窗口的临界问题很典型：限流 100 次/分钟，用户在 12:00:59 打 100 次、12:01:00 再打 100 次，两秒内实际通过了 200 次。如果这是个支付接口，风控就形同虚设。滑动窗口或令牌桶能解决，但要用 Lua 保证「清理 + 计数 + 判断」的原子性，否则并发下计数会不准。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '限流算法对比',
       '| 算法 | 精度 | 内存 | 允许突发 | 实现难度 |
| --- | --- | --- | --- | --- |
| 固定窗口 | 低（有临界问题） | 一个 key | 边界处会翻倍 | 最简单 |
| 滑动窗口（ZSet） | 高 | 每请求一条记录 | 平滑 | 中 |
| 滑动窗口（分桶） | 中高 | 固定桶数 | 较平滑 | 中 |
| 令牌桶 | 高 | 两个值 | 允许 | 中（Lua） |
| 漏桶 | 高 | 两个值 | 不允许，恒定速率 | 中（Lua） |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '限流算法对比', body_md = '| 算法 | 精度 | 内存 | 允许突发 | 实现难度 |
| --- | --- | --- | --- | --- |
| 固定窗口 | 低（有临界问题） | 一个 key | 边界处会翻倍 | 最简单 |
| 滑动窗口（ZSet） | 高 | 每请求一条记录 | 平滑 | 中 |
| 滑动窗口（分桶） | 中高 | 固定桶数 | 较平滑 | 中 |
| 令牌桶 | 高 | 两个值 | 允许 | 中（Lua） |
| 漏桶 | 高 | 两个值 | 不允许，恒定速率 | 中（Lua） |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'INCR 与 EXPIRE 要一起考虑',
       '先 INCR 再 EXPIRE，如果进程在两者之间挂掉，key 就永不过期，计数会一直累加导致永久限流。正确做法是用 Lua 把两步合成一次，或者用 INCR 后判断返回值是否为 1，为 1 才设过期（这样即使失败，下一次 INCR 仍会尝试设置）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'INCR 与 EXPIRE 要一起考虑', body_md = '先 INCR 再 EXPIRE，如果进程在两者之间挂掉，key 就永不过期，计数会一直累加导致永久限流。正确做法是用 Lua 把两步合成一次，或者用 INCR 后判断返回值是否为 1，为 1 才设过期（这样即使失败，下一次 INCR 仍会尝试设置）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-counter-rate-limit') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '多实例部署时，Session 存在单机内存里会导致「刷新几次就掉登录」。解决办法有三种：Session 共享（存 Redis）、无状态令牌（JWT）、粘性会话（负载均衡按 cookie 转发）。Redis 存 Session 是最常见的一种，因为它能主动失效——用户点「退出登录」时立刻生效，而 JWT 在过期前无法撤销（除非维护黑名单，那又回到了 Redis）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '多实例部署时，Session 存在单机内存里会导致「刷新几次就掉登录」。解决办法有三种：Session 共享（存 Redis）、无状态令牌（JWT）、粘性会话（负载均衡按 cookie 转发）。Redis 存 Session 是最常见的一种，因为它能主动失效——用户点「退出登录」时立刻生效，而 JWT 在过期前无法撤销（除非维护黑名单，那又回到了 Redis）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '登录态的存法',
       '// 登录成功：生成 token，把用户信息存进 Redis
public String login(String username, String password) {
    User user = userService.authenticate(username, password);
    String token = UUID.randomUUID().toString().replace("-", "");

    String key = "session:" + token;
    redis.opsForHash().putAll(key, Map.of(
            "userId", String.valueOf(user.getId()),
            "roles", String.join(",", user.getRoles())));
    redis.expire(key, Duration.ofDays(7));
    return token;
}

// 退出登录：直接删，立即失效
public void logout(String token) {
    redis.delete("session:" + token);
}

// 续期：每次访问刷新 TTL，实现「活跃用户不掉线」
public void touch(String token) {
    redis.expire("session:" + token, Duration.ofDays(7));
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '登录态的存法', body_md = '// 登录成功：生成 token，把用户信息存进 Redis
public String login(String username, String password) {
    User user = userService.authenticate(username, password);
    String token = UUID.randomUUID().toString().replace("-", "");

    String key = "session:" + token;
    redis.opsForHash().putAll(key, Map.of(
            "userId", String.valueOf(user.getId()),
            "roles", String.join(",", user.getRoles())));
    redis.expire(key, Duration.ofDays(7));
    return token;
}

// 退出登录：直接删，立即失效
public void logout(String token) {
    redis.delete("session:" + token);
}

// 续期：每次访问刷新 TTL，实现「活跃用户不掉线」
public void touch(String token) {
    redis.expire("session:" + token, Duration.ofDays(7));
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '续期策略要权衡：每次请求都 EXPIRE 会让 Redis 承担额外的写压力（读多写少变成读写各一次），常见做法是「剩余时间少于一半时才续期」，把写操作降低到原来的几分之一。另一个细节是 token 的生成要足够随机（UUID 或加密安全随机数），不要用 userId 加时间戳，那种 token 可以被猜出来。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '续期策略要权衡：每次请求都 EXPIRE 会让 Redis 承担额外的写压力（读多写少变成读写各一次），常见做法是「剩余时间少于一半时才续期」，把写操作降低到原来的几分之一。另一个细节是 token 的生成要足够随机（UUID 或加密安全随机数），不要用 userId 加时间戳，那种 token 可以被猜出来。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '会话方案对比',
       '| 方案 | 能否主动失效 | 服务端存储 | 适用 |
| --- | --- | --- | --- |
| Redis Session | 能 | 有（每用户一条） | 单体或少量服务 |
| JWT | 不能（除非黑名单） | 无 | 多服务、跨域 |
| 粘性会话 | 能 | 有（单机） | 不推荐，扩缩容会掉线 |
| 数据库会话 | 能 | 有（慢） | 极少使用 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '会话方案对比', body_md = '| 方案 | 能否主动失效 | 服务端存储 | 适用 |
| --- | --- | --- | --- |
| Redis Session | 能 | 有（每用户一条） | 单体或少量服务 |
| JWT | 不能（除非黑名单） | 无 | 多服务、跨域 |
| 粘性会话 | 能 | 有（单机） | 不推荐，扩缩容会掉线 |
| 数据库会话 | 能 | 有（慢） | 极少使用 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别把整个用户对象塞进 Session',
       'Session 里只放 userId 和必要的权限标记，用户详情每次查缓存或库。把整个用户对象（含手机号、地址）塞进去，一旦 Redis 被拖库，泄露面会大得多。而且用户改了资料后，Session 里的副本不会更新。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别把整个用户对象塞进 Session', body_md = 'Session 里只放 userId 和必要的权限标记，用户详情每次查缓存或库。把整个用户对象（含手机号、地址）塞进去，一旦 Redis 被拖库，泄露面会大得多。而且用户改了资料后，Session 里的副本不会更新。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-session') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Redis 是内存数据库，但支持两种持久化：RDB 是把某一时刻的全量数据快照写成二进制文件，AOF 是把每条写命令追加到日志里。两者可以同时开，重启时优先用 AOF 恢复（数据更全）。如果只把 Redis 当缓存用，持久化甚至可以不重要；但如果用它存 Session、队列、计数，就必须认真配。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Redis 是内存数据库，但支持两种持久化：RDB 是把某一时刻的全量数据快照写成二进制文件，AOF 是把每条写命令追加到日志里。两者可以同时开，重启时优先用 AOF 恢复（数据更全）。如果只把 Redis 当缓存用，持久化甚至可以不重要；但如果用它存 Session、队列、计数，就必须认真配。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '关键配置',
       '# RDB：900 秒内至少 1 次修改就快照
save 900 1
save 300 10
save 60 10000
rdbcompression yes

# AOF：每秒刷盘，兼顾性能与安全
appendonly yes
appendfsync everysec      # always 最安全但最慢，no 最快但可能丢 30 秒
auto-aof-rewrite-percentage 100
auto-aof-rewrite-min-size 64mb

# 混合持久化（4.0+）：AOF 重写时用 RDB 格式存前半段，恢复更快
aof-use-rdb-preamble yes', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '关键配置', body_md = '# RDB：900 秒内至少 1 次修改就快照
save 900 1
save 300 10
save 60 10000
rdbcompression yes

# AOF：每秒刷盘，兼顾性能与安全
appendonly yes
appendfsync everysec      # always 最安全但最慢，no 最快但可能丢 30 秒
auto-aof-rewrite-percentage 100
auto-aof-rewrite-min-size 64mb

# 混合持久化（4.0+）：AOF 重写时用 RDB 格式存前半段，恢复更快
aof-use-rdb-preamble yes'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'RDB 的 fork 是性能关键点：快照时会 fork 子进程，采用写时复制（COW），如果这期间写入量大，内存会翻倍甚至更多，可能触发 OOM。所以「内存使用率超过 50% 的实例要谨慎开 RDB」。AOF 的问题是文件会不断变大（虽然是追加），需要定期重写压缩，重写期间同样有 fork 开销。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'RDB 的 fork 是性能关键点：快照时会 fork 子进程，采用写时复制（COW），如果这期间写入量大，内存会翻倍甚至更多，可能触发 OOM。所以「内存使用率超过 50% 的实例要谨慎开 RDB」。AOF 的问题是文件会不断变大（虽然是追加），需要定期重写压缩，重写期间同样有 fork 开销。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'RDB 与 AOF 对比',
       '| 维度 | RDB | AOF |
| --- | --- | --- |
| 文件内容 | 二进制快照 | 命令日志 |
| 恢复速度 | 快 | 慢（要重放命令） |
| 数据丢失 | 可能丢几分钟 | everysec 最多丢 1 秒 |
| 文件体积 | 小 | 大，需重写压缩 |
| 对性能影响 | fork 时抖动明显 | 持续小额开销 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'RDB 与 AOF 对比', body_md = '| 维度 | RDB | AOF |
| --- | --- | --- |
| 文件内容 | 二进制快照 | 命令日志 |
| 恢复速度 | 快 | 慢（要重放命令） |
| 数据丢失 | 可能丢几分钟 | everysec 最多丢 1 秒 |
| 文件体积 | 小 | 大，需重写压缩 |
| 对性能影响 | fork 时抖动明显 | 持续小额开销 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '缓存实例可以关掉持久化',
       '如果 Redis 纯粹做缓存、数据丢了能从数据库重建，关掉持久化能省掉 fork 抖动，延迟更稳定。判断标准是「重启后缓存全空，业务能不能扛住」——能扛就关，但要在架构上准备好缓存雪崩的防护。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '缓存实例可以关掉持久化', body_md = '如果 Redis 纯粹做缓存、数据丢了能从数据库重建，关掉持久化能省掉 fork 抖动，延迟更稳定。判断标准是「重启后缓存全空，业务能不能扛住」——能扛就关，但要在架构上准备好缓存雪崩的防护。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-persistence') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单机 Redis 有两个天花板：内存容量和单线程吞吐。解决路径是三级递进：主从复制解决读扩展与数据备份，哨兵解决主节点故障自动切换，Cluster 解决数据分片与写扩展。不要一上来就上 Cluster——它的运维复杂度明显更高，多数业务用「主从 + 哨兵」就够了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '单机 Redis 有两个天花板：内存容量和单线程吞吐。解决路径是三级递进：主从复制解决读扩展与数据备份，哨兵解决主节点故障自动切换，Cluster 解决数据分片与写扩展。不要一上来就上 Cluster——它的运维复杂度明显更高，多数业务用「主从 + 哨兵」就够了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '三种拓扑',
       '# 主从：从节点只读，主节点写
replicaof 10.0.0.1 6379
replica-read-only yes

# 哨兵：监控主节点，故障时自动提升从节点
sentinel monitor mymaster 10.0.0.1 6379 2
sentinel down-after-milliseconds mymaster 5000
sentinel failover-timeout mymaster 60000

# Cluster：16384 个槽分片，至少 3 主 3 从
cluster-enabled yes
cluster-config-file nodes.conf
redis-cli --cluster create 10.0.0.1:7000 10.0.0.2:7000 10.0.0.3:7000 \
  10.0.0.4:7000 10.0.0.5:7000 10.0.0.6:7000 --cluster-replicas 1', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '三种拓扑', body_md = '# 主从：从节点只读，主节点写
replicaof 10.0.0.1 6379
replica-read-only yes

# 哨兵：监控主节点，故障时自动提升从节点
sentinel monitor mymaster 10.0.0.1 6379 2
sentinel down-after-milliseconds mymaster 5000
sentinel failover-timeout mymaster 60000

# Cluster：16384 个槽分片，至少 3 主 3 从
cluster-enabled yes
cluster-config-file nodes.conf
redis-cli --cluster create 10.0.0.1:7000 10.0.0.2:7000 10.0.0.3:7000 \
  10.0.0.4:7000 10.0.0.5:7000 10.0.0.6:7000 --cluster-replicas 1'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '主从复制是异步的，这意味着主节点挂了可能丢最后一批数据——这对缓存无所谓，对锁和计数器就要注意。哨兵切换有几十秒的不可用窗口（判定下线 + 选举 + 提升），客户端要能容忍。Cluster 的坑在跨槽操作：MGET 多个 key 如果落在不同槽会直接报错，必须用 hash tag 把它们放到同一槽，或者客户端自己做分组。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '主从复制是异步的，这意味着主节点挂了可能丢最后一批数据——这对缓存无所谓，对锁和计数器就要注意。哨兵切换有几十秒的不可用窗口（判定下线 + 选举 + 提升），客户端要能容忍。Cluster 的坑在跨槽操作：MGET 多个 key 如果落在不同槽会直接报错，必须用 hash tag 把它们放到同一槽，或者客户端自己做分组。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '拓扑选型',
       '| 拓扑 | 容量 | 写扩展 | 故障切换 | 复杂度 |
| --- | --- | --- | --- | --- |
| 单机 | 受单机内存 | 无 | 无 | 最低 |
| 主从 | 受单机内存 | 无（只扩读） | 手动 | 低 |
| 主从 + 哨兵 | 受单机内存 | 无 | 自动（数十秒） | 中 |
| Cluster | 横向扩展 | 有 | 自动 | 高 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '拓扑选型', body_md = '| 拓扑 | 容量 | 写扩展 | 故障切换 | 复杂度 |
| --- | --- | --- | --- | --- |
| 单机 | 受单机内存 | 无 | 无 | 最低 |
| 主从 | 受单机内存 | 无（只扩读） | 手动 | 低 |
| 主从 + 哨兵 | 受单机内存 | 无 | 自动（数十秒） | 中 |
| Cluster | 横向扩展 | 有 | 自动 | 高 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'Cluster 下别用多 key 命令',
       'MGET、MSET、SUNION、事务、Lua 脚本都要求 key 在同一槽。迁移到 Cluster 时这类代码会集中报 CROSSSLOT 错误，改造成本高。所以「未来可能要上 Cluster」的项目，一开始就该用 hash tag 规划好 key。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'Cluster 下别用多 key 命令', body_md = 'MGET、MSET、SUNION、事务、Lua 脚本都要求 key 在同一槽。迁移到 Cluster 时这类代码会集中报 CROSSSLOT 错误，改造成本高。所以「未来可能要上 Cluster」的项目，一开始就该用 hash tag 规划好 key。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-cluster') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Redis 是单线程的，一条慢命令会阻塞所有后续请求。所以「慢查询」在这里的含义和 MySQL 不同：不是「这条查询慢」，而是「整个实例被它卡住了」。阈值通常设在 10 毫秒——超过 10ms 的命令就值得看一眼，因为它在高 QPS 下会被放大成灾难。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Redis 是单线程的，一条慢命令会阻塞所有后续请求。所以「慢查询」在这里的含义和 MySQL 不同：不是「这条查询慢」，而是「整个实例被它卡住了」。阈值通常设在 10 毫秒——超过 10ms 的命令就值得看一眼，因为它在高 QPS 下会被放大成灾难。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '慢日志与危险命令',
       '# 慢日志：记录超过 10ms 的命令，最多保留 128 条
CONFIG SET slowlog-log-slower-than 10000
CONFIG SET slowlog-max-len 128
SLOWLOG GET 10

# 实时看命令（只在排查时短开，会显著影响性能）
redis-cli MONITOR | head -100

# 危险命令：生产环境应 rename 屏蔽
rename-command KEYS ""
rename-command FLUSHALL ""
rename-command CONFIG ""', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '慢日志与危险命令', body_md = '# 慢日志：记录超过 10ms 的命令，最多保留 128 条
CONFIG SET slowlog-log-slower-than 10000
CONFIG SET slowlog-max-len 128
SLOWLOG GET 10

# 实时看命令（只在排查时短开，会显著影响性能）
redis-cli MONITOR | head -100

# 危险命令：生产环境应 rename 屏蔽
rename-command KEYS ""
rename-command FLUSHALL ""
rename-command CONFIG ""'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '常见的阻塞来源有一份清单：KEYS（全库扫描）、FLUSHALL/FLUSHDB（清空百万 key 会卡数秒）、HGETALL 大 Hash、SMEMBERS 大 Set、DEL 大 key、以及在大 key 上执行 Lua 脚本。还有一类隐蔽的：大量 key 同时过期，Redis 的主动过期线程忙于清理，主线程也被拖慢。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '常见的阻塞来源有一份清单：KEYS（全库扫描）、FLUSHALL/FLUSHDB（清空百万 key 会卡数秒）、HGETALL 大 Hash、SMEMBERS 大 Set、DEL 大 key、以及在大 key 上执行 Lua 脚本。还有一类隐蔽的：大量 key 同时过期，Redis 的主动过期线程忙于清理，主线程也被拖慢。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常见慢命令与替代',
       '| 慢命令 | 问题 | 替代 |
| --- | --- | --- |
| KEYS pattern | 全库遍历，阻塞 | SCAN 游标 |
| HGETALL | 大 Hash 阻塞 | HSCAN 分批 |
| SMEMBERS | 大 Set 阻塞 | SSCAN 分批 |
| DEL 大 key | 同步释放内存 | UNLINK 异步删除 |
| FLUSHDB | 百万 key 卡数秒 | 分批 DEL 或换实例 |
| SORT | 内存排序 | 用 ZSet 预先排好 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见慢命令与替代', body_md = '| 慢命令 | 问题 | 替代 |
| --- | --- | --- |
| KEYS pattern | 全库遍历，阻塞 | SCAN 游标 |
| HGETALL | 大 Hash 阻塞 | HSCAN 分批 |
| SMEMBERS | 大 Set 阻塞 | SSCAN 分批 |
| DEL 大 key | 同步释放内存 | UNLINK 异步删除 |
| FLUSHDB | 百万 key 卡数秒 | 分批 DEL 或换实例 |
| SORT | 内存排序 | 用 ZSet 预先排好 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先看 latency 再看 slowlog',
       '如果 slowlog 里没有超过阈值的命令，但业务仍说慢，问题可能在网络或客户端连接池。redis-cli --latency 能看到本机到实例的往返延迟，--latency-history 看抖动。延迟毛刺往往来自 fork（RDB 快照）或大 key 删除，这两个 slowlog 都抓不到。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先看 latency 再看 slowlog', body_md = '如果 slowlog 里没有超过阈值的命令，但业务仍说慢，问题可能在网络或客户端连接池。redis-cli --latency 能看到本机到实例的往返延迟，--latency-history 看抖动。延迟毛刺往往来自 fork（RDB 快照）或大 key 删除，这两个 slowlog 都抓不到。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-slowlog') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Redis 的内存上限由 maxmemory 控制，达到上限后按 maxmemory-policy 淘汰数据。如果策略设成 noeviction，写入会直接报 OOM 错误——这在缓存场景是灾难，因为「缓存满了」不应该导致「业务不可用」，应该淘汰旧数据。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Redis 的内存上限由 maxmemory 控制，达到上限后按 maxmemory-policy 淘汰数据。如果策略设成 noeviction，写入会直接报 OOM 错误——这在缓存场景是灾难，因为「缓存满了」不应该导致「业务不可用」，应该淘汰旧数据。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '内存配置与观测',
       '# 上限与策略：缓存场景用 allkeys-lru 或 allkeys-lfu
maxmemory 4gb
maxmemory-policy allkeys-lru

# 采样精度：默认 5，越大越准但越耗 CPU
maxmemory-samples 5

# 观测
INFO memory
# used_memory_human      当前使用
# used_memory_rss        进程占用（含碎片）
# mem_fragmentation_ratio 碎片率，>1.5 考虑重启或整理

redis-cli --memkeys     # 找出占内存最多的 key', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '内存配置与观测', body_md = '# 上限与策略：缓存场景用 allkeys-lru 或 allkeys-lfu
maxmemory 4gb
maxmemory-policy allkeys-lru

# 采样精度：默认 5，越大越准但越耗 CPU
maxmemory-samples 5

# 观测
INFO memory
# used_memory_human      当前使用
# used_memory_rss        进程占用（含碎片）
# mem_fragmentation_ratio 碎片率，>1.5 考虑重启或整理

redis-cli --memkeys     # 找出占内存最多的 key'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '八种淘汰策略可以归成三类：noeviction（不淘汰，写失败）、volatile-*（只淘汰设了过期时间的 key）、allkeys-*（所有 key 都可淘汰），后缀 lru / lfu / random / ttl 决定挑谁。缓存场景几乎都用 allkeys-lru；如果同一实例既存缓存又存队列（不推荐），就只能用 volatile-lru，并确保队列的 key 不设 TTL。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '八种淘汰策略可以归成三类：noeviction（不淘汰，写失败）、volatile-*（只淘汰设了过期时间的 key）、allkeys-*（所有 key 都可淘汰），后缀 lru / lfu / random / ttl 决定挑谁。缓存场景几乎都用 allkeys-lru；如果同一实例既存缓存又存队列（不推荐），就只能用 volatile-lru，并确保队列的 key 不设 TTL。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '淘汰策略怎么选',
       '| 策略 | 淘汰范围 | 挑选依据 | 适用 |
| --- | --- | --- | --- |
| noeviction | 不淘汰 | 写入报错 | 只做数据库用，绝不能存缓存 |
| allkeys-lru | 所有 key | 最久未使用 | 纯缓存，最常见 |
| allkeys-lfu | 所有 key | 使用频率最低 | 有稳定热点、LRU 命中不佳 |
| volatile-lru | 有 TTL 的 | 最久未使用 | 混用实例，缓存部分可淘汰 |
| volatile-ttl | 有 TTL 的 | 剩余时间最短 | 希望优先清掉将过期的 |
| allkeys-random | 所有 key | 随机 | 访问分布均匀时够用 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '淘汰策略怎么选', body_md = '| 策略 | 淘汰范围 | 挑选依据 | 适用 |
| --- | --- | --- | --- |
| noeviction | 不淘汰 | 写入报错 | 只做数据库用，绝不能存缓存 |
| allkeys-lru | 所有 key | 最久未使用 | 纯缓存，最常见 |
| allkeys-lfu | 所有 key | 使用频率最低 | 有稳定热点、LRU 命中不佳 |
| volatile-lru | 有 TTL 的 | 最久未使用 | 混用实例，缓存部分可淘汰 |
| volatile-ttl | 有 TTL 的 | 剩余时间最短 | 希望优先清掉将过期的 |
| allkeys-random | 所有 key | 随机 | 访问分布均匀时够用 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '碎片率高不一定要重启',
       'mem_fragmentation_ratio 长期大于 1.5 说明内存碎片严重，4.0 之后可以用 activedefrag yes 开启在线整理。但整理本身消耗 CPU，更常见的做法是「主从切换」——让从节点变主，然后重启旧主，全程不停服。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '碎片率高不一定要重启', body_md = 'mem_fragmentation_ratio 长期大于 1.5 说明内存碎片严重，4.0 之后可以用 activedefrag yes 开启在线整理。但整理本身消耗 CPU，更常见的做法是「主从切换」——让从节点变主，然后重启旧主，全程不停服。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-memory') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Spring Data Redis 提供 StringRedisTemplate 与 RedisTemplate 两个模板。前者 key 和 value 都是 String，后者默认用 JDK 序列化（存进去是一堆乱码字节，redis-cli 里根本看不懂，跨语言更没法读）。所以绝大多数项目应该直接用 StringRedisTemplate + JSON 序列化，而不是用默认的 RedisTemplate。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Spring Data Redis 提供 StringRedisTemplate 与 RedisTemplate 两个模板。前者 key 和 value 都是 String，后者默认用 JDK 序列化（存进去是一堆乱码字节，redis-cli 里根本看不懂，跨语言更没法读）。所以绝大多数项目应该直接用 StringRedisTemplate + JSON 序列化，而不是用默认的 RedisTemplate。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一套可直接用的配置',
       '@Configuration
public class RedisConfig {

    @Bean
    public RedisTemplate<String, Object> redisTemplate(RedisConnectionFactory factory) {
        RedisTemplate<String, Object> tpl = new RedisTemplate<>();
        tpl.setConnectionFactory(factory);
        tpl.setKeySerializer(new StringRedisSerializer());
        tpl.setHashKeySerializer(new StringRedisSerializer());

        GenericJackson2JsonRedisSerializer json =
                new GenericJackson2JsonRedisSerializer();
        tpl.setValueSerializer(json);
        tpl.setHashValueSerializer(json);
        tpl.afterPropertiesSet();
        return tpl;
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一套可直接用的配置', body_md = '@Configuration
public class RedisConfig {

    @Bean
    public RedisTemplate<String, Object> redisTemplate(RedisConnectionFactory factory) {
        RedisTemplate<String, Object> tpl = new RedisTemplate<>();
        tpl.setConnectionFactory(factory);
        tpl.setKeySerializer(new StringRedisSerializer());
        tpl.setHashKeySerializer(new StringRedisSerializer());

        GenericJackson2JsonRedisSerializer json =
                new GenericJackson2JsonRedisSerializer();
        tpl.setValueSerializer(json);
        tpl.setHashValueSerializer(json);
        tpl.afterPropertiesSet();
        return tpl;
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'JSON 序列化有两个注意点。第一，GenericJackson2JsonRedisSerializer 会在 JSON 里写入 @class 字段，反序列化时依赖它还原类型；如果数据被其他语言写入，反序列化会失败。第二，Java 8 时间类型（LocalDateTime）默认不被支持，需要注册 JavaTimeModule，否则序列化时抛 InvalidDefinitionException。如果对体积敏感，用 Protobuf 或 Kryo 替代 JSON，体积能降一半以上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JSON 序列化有两个注意点。第一，GenericJackson2JsonRedisSerializer 会在 JSON 里写入 @class 字段，反序列化时依赖它还原类型；如果数据被其他语言写入，反序列化会失败。第二，Java 8 时间类型（LocalDateTime）默认不被支持，需要注册 JavaTimeModule，否则序列化时抛 InvalidDefinitionException。如果对体积敏感，用 Protobuf 或 Kryo 替代 JSON，体积能降一半以上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '序列化方式对比',
       '| 方式 | 可读性 | 体积 | 跨语言 | 注意 |
| --- | --- | --- | --- | --- |
| String | 高 | 中 | 是 | 只能存字符串，适合纯缓存 |
| JSON | 高 | 大 | 是 | 需要注册时间模块 |
| JDK 序列化 | 无（二进制） | 大 | 否 | 默认值，应避免 |
| Protobuf | 无 | 小 | 是 | 需要 schema 管理 |
| Kryo | 无 | 最小 | 否 | 需注册类，跨版本兼容差 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '序列化方式对比', body_md = '| 方式 | 可读性 | 体积 | 跨语言 | 注意 |
| --- | --- | --- | --- | --- |
| String | 高 | 中 | 是 | 只能存字符串，适合纯缓存 |
| JSON | 高 | 大 | 是 | 需要注册时间模块 |
| JDK 序列化 | 无（二进制） | 大 | 否 | 默认值，应避免 |
| Protobuf | 无 | 小 | 是 | 需要 schema 管理 |
| Kryo | 无 | 最小 | 否 | 需注册类，跨版本兼容差 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '连接池与超时要显式配',
       'Lettuce 默认是单连接共享，高并发下可能成为瓶颈，需要开 shareNativeConnection 或配连接池。更关键的是超时：默认命令超时可能长达 60 秒，一旦 Redis 抖动，业务线程会全部挂在那里等，线程池瞬间打满。把命令超时设成 500ms~1s，超时就走降级，比「等一个可能永远不会来的响应」好得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '连接池与超时要显式配', body_md = 'Lettuce 默认是单连接共享，高并发下可能成为瓶颈，需要开 shareNativeConnection 或配连接池。更关键的是超时：默认命令超时可能长达 60 秒，一旦 Redis 抖动，业务线程会全部挂在那里等，线程池瞬间打满。把命令超时设成 500ms~1s，超时就走降级，比「等一个可能永远不会来的响应」好得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'redis-cache-basics' AND l.slug = 'redis-spring-integration') AND sort_order > 5;

