-- 高频面试题精选 课时大纲补全：8 章 16 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = 'JVM 虚拟机'
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '怎么用这门课';

UPDATE chapter SET title = 'Java 集合'
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '常考题精选';

UPDATE chapter SET title = '并发编程'
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '网络与基础';

UPDATE chapter SET title = 'MySQL 数据库'
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '数据库';

UPDATE chapter SET title = 'Redis'
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '缓存与消息';

UPDATE chapter SET title = '框架（Spring / MyBatis）'
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = 'Spring 与工程';

UPDATE chapter SET title = '微服务与场景'
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '场景综合';

UPDATE chapter SET title = '消息中间件'
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '自测与延伸';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Java 集合', 1 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Java 集合');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = 'Java 集合' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '并发编程', 2 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '并发编程');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '并发编程' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'JVM 虚拟机', 3 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'JVM 虚拟机');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = 'JVM 虚拟机' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Redis', 4 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Redis');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = 'Redis' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'MySQL 数据库', 5 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'MySQL 数据库');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = 'MySQL 数据库' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '框架（Spring / MyBatis）', 6 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '框架（Spring / MyBatis）');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '框架（Spring / MyBatis）' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '消息中间件', 7 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '消息中间件');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '消息中间件' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '微服务与场景', 8 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '微服务与场景');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '微服务与场景' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'hashmap-basics-qa', 'HashMap 常考问答', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java 集合'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'hashmap-basics-qa');
UPDATE lesson SET title = 'HashMap 常考问答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Java 集合')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'hashmap-basics-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'arraylist-linkedlist-qa', 'List 与集合选型', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java 集合'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'arraylist-linkedlist-qa');
UPDATE lesson SET title = 'List 与集合选型', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Java 集合')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'arraylist-linkedlist-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'os-process-thread-qa', '进程、线程与锁常考问答', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '并发编程'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'os-process-thread-qa');
UPDATE lesson SET title = '进程、线程与锁常考问答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '并发编程')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'os-process-thread-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'threadpool-juc-qa', '线程池与 JUC', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '并发编程'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'threadpool-juc-qa');
UPDATE lesson SET title = '线程池与 JUC', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '并发编程')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'threadpool-juc-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jvm-memory-qa', '内存区域与对象', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JVM 虚拟机'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jvm-memory-qa');
UPDATE lesson SET title = '内存区域与对象', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JVM 虚拟机')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'jvm-memory-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jvm-gc-qa', 'GC 与排查入门', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JVM 虚拟机'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jvm-gc-qa');
UPDATE lesson SET title = 'GC 与排查入门', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JVM 虚拟机')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'jvm-gc-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-interview-qa', '场景与缓存三兄弟', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Redis'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-interview-qa');
UPDATE lesson SET title = '场景与缓存三兄弟', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Redis')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'redis-interview-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-lock-cluster-qa', '分布式锁与集群', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Redis'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-lock-cluster-qa');
UPDATE lesson SET title = '分布式锁与集群', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Redis')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'redis-lock-cluster-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-index-qa', '索引与 SQL 优化', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'MySQL 数据库'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-index-qa');
UPDATE lesson SET title = '索引与 SQL 优化', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'MySQL 数据库')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mysql-index-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-transaction-qa', '事务、MVCC 与日志', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'MySQL 数据库'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-transaction-qa');
UPDATE lesson SET title = '事务、MVCC 与日志', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'MySQL 数据库')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mysql-transaction-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-bean-qa', 'Bean、循环依赖与事务', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '框架（Spring / MyBatis）'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-bean-qa');
UPDATE lesson SET title = 'Bean、循环依赖与事务', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '框架（Spring / MyBatis）')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'spring-bean-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-web-qa', 'Spring MVC 与 MyBatis', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '框架（Spring / MyBatis）'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-web-qa');
UPDATE lesson SET title = 'Spring MVC 与 MyBatis', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '框架（Spring / MyBatis）')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'spring-web-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-interview-qa', '可靠投递与重复消费', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '消息中间件'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-interview-qa');
UPDATE lesson SET title = '可靠投递与重复消费', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '消息中间件')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mq-interview-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-backlog-order-qa', '堆积、顺序与事务消息', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '消息中间件'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-backlog-order-qa');
UPDATE lesson SET title = '堆积、顺序与事务消息', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '消息中间件')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mq-backlog-order-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'tcp-http-qa', 'TCP 与 HTTP 常考问答', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '微服务与场景'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'tcp-http-qa');
UPDATE lesson SET title = 'TCP 与 HTTP 常考问答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '微服务与场景')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'tcp-http-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'microservice-scene-qa', '注册发现、熔断与分布式事务', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '微服务与场景'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'microservice-scene-qa');
UPDATE lesson SET title = '注册发现、熔断与分布式事务', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '微服务与场景')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'microservice-scene-qa';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '说明基本结构、哈希与下标、扩容与负载因子，以及与 ConcurrentHashMap 的差异。数字与阈值以你使用的 JDK 官方文档 / 源码注释为准，避免背二手博客。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '说明基本结构、哈希与下标、扩容与负载因子，以及与 ConcurrentHashMap 的差异。数字与阈值以你使用的 JDK 官方文档 / 源码注释为准，避免背二手博客。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '答题提纲',
       '| 点 | 要点 |
| --- | --- |
| 结构 | 数组 + 链表 / 树 |
| 哈希 | 扰动与桶定位 |
| 扩容 | 容量、负载因子、迁移 |
| 并发 | HashMap 非线程安全；CHM 的并发思路 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '答题提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 结构 | 数组 + 链表 / 树 |
| 哈希 | 扰动与桶定位 |
| 扩容 | 容量、负载因子、迁移 |
| 并发 | HashMap 非线程安全；CHM 的并发思路 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问方向',
       '为何默认负载 0.75？树化阈值？多线程下会出现什么问题？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问方向', body_md = '为何默认负载 0.75？树化阈值？多线程下会出现什么问题？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ArrayList 随机访问与尾部追加常见；LinkedList 适合已持有节点的频繁两端操作。结合 fail-fast、随机访问局部性回答，勿教条「删除就用 LinkedList」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'ArrayList 随机访问与尾部追加常见；LinkedList 适合已持有节点的频繁两端操作。结合 fail-fast、随机访问局部性回答，勿教条「删除就用 LinkedList」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '对比',
       '| | ArrayList | LinkedList |
| --- | --- | --- |
| 随机访问 | 优 | 差 |
| 头尾插 | 尾部摊还 | 优 |
| 内存 | 连续 | 节点开销大 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '对比', body_md = '| | ArrayList | LinkedList |
| --- | --- | --- |
| 随机访问 | 优 | 差 |
| 头尾插 | 尾部摊还 | 优 |
| 内存 | 连续 | 节点开销大 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       'HashSet / TreeMap 何时用？equals 与 hashCode 契约？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = 'HashSet / TreeMap 何时用？equals 与 hashCode 契约？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '对比进程与线程的地址空间与通信；说明 synchronized 与 ReentrantLock 差异；死锁四条件与排查。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '对比进程与线程的地址空间与通信；说明 synchronized 与 ReentrantLock 差异；死锁四条件与排查。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 进程/线程 | 空间、调度、通信 |
| synchronized | 监视器、可重入 |
| ReentrantLock | 显式、可中断/条件队列 |
| 死锁 | 四条件 + 避免/检测 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 进程/线程 | 空间、调度、通信 |
| synchronized | 监视器、可重入 |
| ReentrantLock | 显式、可中断/条件队列 |
| 死锁 | 四条件 + 避免/检测 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问方向',
       'volatile 能保证什么？happens-before？AQS 直觉？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问方向', body_md = 'volatile 能保证什么？happens-before？AQS 直觉？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '讲清核心参数：core / max / 队列 / 拒绝策略 / 工厂。业务线程池不要用 Executors 无界队列默认配置糊弄。CountDownLatch / Future / CompletableFuture 各举一使用场景。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '讲清核心参数：core / max / 队列 / 拒绝策略 / 工厂。业务线程池不要用 Executors 无界队列默认配置糊弄。CountDownLatch / Future / CompletableFuture 各举一使用场景。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '拒绝策略直觉',
       '| 策略 | 行为 |
| --- | --- |
| Abort | 抛异常 |
| CallerRuns | 调用线程跑 |
| Discard | 默默丢 |
| DiscardOldest | 丢队头 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '拒绝策略直觉', body_md = '| 策略 | 行为 |
| --- | --- |
| Abort | 抛异常 |
| CallerRuns | 调用线程跑 |
| Discard | 默默丢 |
| DiscardOldest | 丢队头 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '如何监控队列积压？如何优雅关闭？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '如何监控队列积压？如何优雅关闭？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '分清堆、栈、方法区/元空间、程序计数器、本地方法栈的职责。对象头、对齐、引用类型（强软弱虚）常被追问。以《Java 虚拟机规范》与你用的 HotSpot 文档为准。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '分清堆、栈、方法区/元空间、程序计数器、本地方法栈的职责。对象头、对齐、引用类型（强软弱虚）常被追问。以《Java 虚拟机规范》与你用的 HotSpot 文档为准。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 堆 | 对象实例、GC 主战场 |
| 栈 | 帧、局部变量、栈溢出 |
| 元空间 | 类元数据、本地内存 |
| OOM | 哪一块、如何复现与取证 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 堆 | 对象实例、GC 主战场 |
| 栈 | 帧、局部变量、栈溢出 |
| 元空间 | 类元数据、本地内存 |
| OOM | 哪一块、如何复现与取证 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '堆外内存谁管？直接内存用在哪？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '堆外内存谁管？直接内存用在哪？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '说明可达性分析、常见收集器代际直觉、Minor/Major/Full 的差异。线上：看 GC 日志、线程栈、堆 dump；先止血再根因。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '说明可达性分析、常见收集器代际直觉、Minor/Major/Full 的差异。线上：看 GC 日志、线程栈、堆 dump；先止血再根因。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       'STW 是什么？如何判断频繁 Full GC？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = 'STW 是什么？如何判断频繁 Full GC？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '面试常从项目切入：缓存、分布式锁、计数、Token、延迟队列等。缓存穿透（不存在的数据打穿 DB）、击穿（热点过期）、雪崩（大量同时失效）要能区分并给对策。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '面试常从项目切入：缓存、分布式锁、计数、Token、延迟队列等。缓存穿透（不存在的数据打穿 DB）、击穿（热点过期）、雪崩（大量同时失效）要能区分并给对策。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三兄弟对策直觉',
       '| 问题 | 方向 |
| --- | --- |
| 穿透 | 空值缓存 / 布隆过滤 / 参数校验 |
| 击穿 | 互斥重建 / 逻辑过期 |
| 雪崩 | 过期打散 / 多级 / 限流降级 |
| 双写 | 先更库再删缓存等权衡，讲清窗口 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三兄弟对策直觉', body_md = '| 问题 | 方向 |
| --- | --- |
| 穿透 | 空值缓存 / 布隆过滤 / 参数校验 |
| 击穿 | 互斥重建 / 逻辑过期 |
| 雪崩 | 过期打散 / 多级 / 限流降级 |
| 双写 | 先更库再删缓存等权衡，讲清窗口 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '布隆过滤器：多哈希映射到位图，存在误判；适合拦截明确不存在的 key。持久化：RDB / AOF 取舍；过期：惰性 + 定期；淘汰策略按业务选。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '布隆过滤器：多哈希映射到位图，存在误判；适合拦截明确不存在的 key。持久化：RDB / AOF 取舍；过期：惰性 + 定期；淘汰策略按业务选。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '追问',
       '为何单线程还快？主从、哨兵、分片、脑裂听过哪些？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '为何单线程还快？主从、哨兵、分片、脑裂听过哪些？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '锁：SET NX + 过期是起点；要解决误删（唯一 value）、续期、主从切换丢锁。集群：主从复制、哨兵故障转移、分片槽位的读写路径能画清即可。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '锁：SET NX + 过期是起点；要解决误删（唯一 value）、续期、主从切换丢锁。集群：主从复制、哨兵故障转移、分片槽位的读写路径能画清即可。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '结合项目',
       '抢券/秒杀：锁粒度、库存扣减、是否需要强一致，按你真实方案讲。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '结合项目', body_md = '抢券/秒杀：锁粒度、库存扣减、是否需要强一致，按你真实方案讲。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '定位慢查询：慢日志 → EXPLAIN → 是否回表/临时表/文件排序。索引：B+ 树、聚簇与二级、覆盖索引、最左前缀、失效场景、深分页。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '定位慢查询：慢日志 → EXPLAIN → 是否回表/临时表/文件排序。索引：B+ 树、聚簇与二级、覆盖索引、最左前缀、失效场景、深分页。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 慢查询 | 日志阈值、耗时字段 |
| EXPLAIN | type/key/rows/Extra |
| 覆盖索引 | 避免回表 |
| 失效 | 函数、隐式转换、范围后列等 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 慢查询 | 日志阈值、耗时字段 |
| EXPLAIN | type/key/rows/Extra |
| 覆盖索引 | 避免回表 |
| 失效 | 函数、隐式转换、范围后列等 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '联合索引如何建？超大分页怎么优化？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '联合索引如何建？超大分页怎么优化？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ACID；隔离级别与脏读/不可重复读/幻读；InnoDB 默认可重复读直觉。undo / redo 分工；MVCC 多版本读的基本图景。主从同步与分库分表只谈你真实用过的部分。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'ACID；隔离级别与脏读/不可重复读/幻读；InnoDB 默认可重复读直觉。undo / redo 分工；MVCC 多版本读的基本图景。主从同步与分库分表只谈你真实用过的部分。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '长事务危害？锁等待如何排查？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '长事务危害？锁等待如何排查？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'IoC/DI；Bean 生命周期阶段；单例 Bean 本身不是线程安全银弹。循环依赖：三级缓存思路与构造器注入限制。事务：AOP 代理实现；失效场景（自调用、非 public、异常被吞等）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'IoC/DI；Bean 生命周期阶段；单例 Bean 本身不是线程安全银弹。循环依赖：三级缓存思路与构造器注入限制。事务：AOP 代理实现；失效场景（自调用、非 public、异常被吞等）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '事务失效速记',
       '| 场景 | 原因直觉 |
| --- | --- |
| 同类自调用 | 不走代理 |
| 非 public | 代理限制 |
| 检查异常未配置 | 默认回滚规则 |
| 传播行为误用 | 未开新事务 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '事务失效速记', body_md = '| 场景 | 原因直觉 |
| --- | --- |
| 同类自调用 | 不走代理 |
| 非 public | 代理限制 |
| 检查异常未配置 | 默认回滚规则 |
| 传播行为误用 | 未开新事务 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       'AOP 用在项目哪？Boot 自动配置如何落到一个 starter？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = 'AOP 用在项目哪？Boot 自动配置如何落到一个 starter？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'DispatcherServlet 请求链路；前后端分离下返回 JSON。MyBatis：执行流程、延迟加载、一级/二级缓存边界与脏读风险。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'DispatcherServlet 请求链路；前后端分离下返回 JSON。MyBatis：执行流程、延迟加载、一级/二级缓存边界与脏读风险。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '常见注解分别干什么？拦截器与过滤器差异？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '常见注解分别干什么？拦截器与过滤器差异？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '为何用 MQ：异步、解耦、削峰。不丢失：生产者确认、持久化、消费者确认。重复消费：业务幂等（唯一键 / 状态机 / Token）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '为何用 MQ：异步、解耦、削峰。不丢失：生产者确认、持久化、消费者确认。重复消费：业务幂等（唯一键 / 状态机 / Token）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 丢失 | 确认 + 持久化 + ACK |
| 重复 | 至少一次下的幂等 |
| 堆积 | 扩容消费者、惰性队列、降级 |
| 延迟 | TTL+死信 或 延迟插件 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 丢失 | 确认 + 持久化 + ACK |
| 重复 | 至少一次下的幂等 |
| 堆积 | 扩容消费者、惰性队列、降级 |
| 延迟 | TTL+死信 或 延迟插件 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '死信队列怎么用？高可用集群模式差异？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '死信队列怎么用？高可用集群模式差异？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '百万级堆积：先保业务可用性，再扩容与限流。顺序消息有分区/单队列代价。分布式事务可用「本地消息表 / 事务消息」思路，按你项目如实讲。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '百万级堆积：先保业务可用性，再扩容与限流。顺序消息有分区/单队列代价。分布式事务可用「本地消息表 / 事务消息」思路，按你项目如实讲。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '和 Seata / TCC 方案如何选型？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '和 Seata / TCC 方案如何选型？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '微服务排障常回到网络基础：三次握手目的、TIME_WAIT、HTTP/1.1 与 HTTP/2 多路复用。回答引用 RFC / 可核验资料。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '微服务排障常回到网络基础：三次握手目的、TIME_WAIT、HTTP/1.1 与 HTTP/2 多路复用。回答引用 RFC / 可核验资料。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 握手 | 序列号与状态同步 |
| TIME_WAIT | 旧包不干扰新连接 |
| HTTP/2 | 二进制帧、多路复用 |
| HTTPS | 证书与握手直觉 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 握手 | 序列号与状态同步 |
| TIME_WAIT | 旧包不干扰新连接 |
| HTTP/2 | 二进制帧、多路复用 |
| HTTPS | 证书与握手直觉 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问方向',
       'Cookie 与 Authorization？网关限流与连接耗尽？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问方向', body_md = 'Cookie 与 Authorization？网关限流与连接耗尽？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '注册发现、负载均衡、网关、配置中心——按你用过的组件（Nacos/Eureka 等）讲。雪崩：限流、降级、熔断、隔离。CAP/BASE 直觉；分布式事务（XA/AT/TCC/消息）只深入一种真实方案。接口幂等：Token、唯一约束、状态机。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '注册发现、负载均衡、网关、配置中心——按你用过的组件（Nacos/Eureka 等）讲。雪崩：限流、降级、熔断、隔离。CAP/BASE 直觉；分布式事务（XA/AT/TCC/消息）只深入一种真实方案。接口幂等：Token、唯一约束、状态机。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '场景速记',
       '| 场景 | 常问 |
| --- | --- |
| 雪崩 | 熔断降级链路 |
| 限流 | 网关 / 令牌桶 |
| 幂等 | 下单、支付回调 |
| 任务调度 | 路由与分片 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '场景速记', body_md = '| 场景 | 常问 |
| --- | --- |
| 雪崩 | 熔断降级链路 |
| 限流 | 网关 / 令牌桶 |
| 幂等 | 下单、支付回调 |
| 任务调度 | 路由与分片 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '自测',
       '每天口述 2 题 + 手写 1 题；流程表达见《校招面试流程复盘》。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '自测', body_md = '每天口述 2 题 + 手写 1 题；流程表达见《校招面试流程复盘》。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa') AND sort_order > 3;

