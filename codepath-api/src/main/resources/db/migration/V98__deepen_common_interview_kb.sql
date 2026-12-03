-- 高频面试题精选 课时大纲补全：8 章 24 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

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
SELECT ch.id, co.id, 'arraylist-linkedlist-qa', 'ArrayList 与 LinkedList', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java 集合'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'arraylist-linkedlist-qa');
UPDATE lesson SET title = 'ArrayList 与 LinkedList', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Java 集合')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'arraylist-linkedlist-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'concurrent-hashmap-qa', 'ConcurrentHashMap 常考', 3,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java 集合'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'concurrent-hashmap-qa');
UPDATE lesson SET title = 'ConcurrentHashMap 常考', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Java 集合')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'concurrent-hashmap-qa';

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
SELECT ch.id, co.id, 'volatile-aqs-qa', 'volatile 与 AQS', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '并发编程'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'volatile-aqs-qa');
UPDATE lesson SET title = 'volatile 与 AQS', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '并发编程')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'volatile-aqs-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'threadpool-juc-qa', '线程池参数与拒绝策略', 3,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '并发编程'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'threadpool-juc-qa');
UPDATE lesson SET title = '线程池参数与拒绝策略', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '并发编程')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'threadpool-juc-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jvm-memory-qa', '运行时数据区', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JVM 虚拟机'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jvm-memory-qa');
UPDATE lesson SET title = '运行时数据区', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JVM 虚拟机')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'jvm-memory-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jvm-classload-qa', '类加载与双亲委派', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JVM 虚拟机'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jvm-classload-qa');
UPDATE lesson SET title = '类加载与双亲委派', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JVM 虚拟机')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'jvm-classload-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jvm-gc-qa', 'GC、引用与排查', 3,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JVM 虚拟机'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jvm-gc-qa');
UPDATE lesson SET title = 'GC、引用与排查', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JVM 虚拟机')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'jvm-gc-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-interview-qa', '项目场景与缓存三兄弟', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Redis'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-interview-qa');
UPDATE lesson SET title = '项目场景与缓存三兄弟', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Redis')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'redis-interview-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-persist-expire-qa', '持久化与过期淘汰', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Redis'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-persist-expire-qa');
UPDATE lesson SET title = '持久化与过期淘汰', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Redis')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'redis-persist-expire-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-lock-cluster-qa', '分布式锁与集群', 3,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Redis'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-lock-cluster-qa');
UPDATE lesson SET title = '分布式锁与集群', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Redis')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'redis-lock-cluster-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-index-qa', '慢查询、索引与优化', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'MySQL 数据库'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-index-qa');
UPDATE lesson SET title = '慢查询、索引与优化', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'MySQL 数据库')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mysql-index-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-transaction-qa', '事务、隔离与锁', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'MySQL 数据库'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-transaction-qa');
UPDATE lesson SET title = '事务、隔离与锁', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'MySQL 数据库')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mysql-transaction-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-mvcc-repl-qa', 'MVCC、日志与主从', 3,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'MySQL 数据库'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-mvcc-repl-qa');
UPDATE lesson SET title = 'MVCC、日志与主从', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'MySQL 数据库')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mysql-mvcc-repl-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-bean-qa', 'Bean、循环依赖与 AOP 事务', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '框架（Spring / MyBatis）'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-bean-qa');
UPDATE lesson SET title = 'Bean、循环依赖与 AOP 事务', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '框架（Spring / MyBatis）')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'spring-bean-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-web-qa', 'Spring MVC 与常用注解', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '框架（Spring / MyBatis）'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-web-qa');
UPDATE lesson SET title = 'Spring MVC 与常用注解', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '框架（Spring / MyBatis）')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'spring-web-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mybatis-cache-qa', 'MyBatis 执行与缓存', 3,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '框架（Spring / MyBatis）'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mybatis-cache-qa');
UPDATE lesson SET title = 'MyBatis 执行与缓存', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '框架（Spring / MyBatis）')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mybatis-cache-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-interview-qa', '可靠投递三要素', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '消息中间件'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-interview-qa');
UPDATE lesson SET title = '可靠投递三要素', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '消息中间件')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mq-interview-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-duplicate-dlx-qa', '重复消费与死信延迟', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '消息中间件'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-duplicate-dlx-qa');
UPDATE lesson SET title = '重复消费与死信延迟', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '消息中间件')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mq-duplicate-dlx-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-backlog-order-qa', '堆积、顺序与高可用', 3,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '消息中间件'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-backlog-order-qa');
UPDATE lesson SET title = '堆积、顺序与高可用', sort_order = 3,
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
SELECT ch.id, co.id, 'microservice-gov-qa', '注册发现、熔断限流', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '微服务与场景'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'microservice-gov-qa');
UPDATE lesson SET title = '注册发现、熔断限流', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '微服务与场景')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'microservice-gov-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'microservice-scene-qa', '分布式事务、幂等与调度', 3,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '微服务与场景'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'microservice-scene-qa');
UPDATE lesson SET title = '分布式事务、幂等与调度', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '微服务与场景')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'microservice-scene-qa';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '说清实现原理：数组 + 链表/树、hash 扰动、下标计算、冲突处理。扩容：阈值、2 的次幂长度原因、迁移。对比 JDK7/8 差异只谈你核实过的版本，引用官方源码注释。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '说清实现原理：数组 + 链表/树、hash 扰动、下标计算、冲突处理。扩容：阈值、2 的次幂长度原因、迁移。对比 JDK7/8 差异只谈你核实过的版本，引用官方源码注释。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, 'put 流程口述',
       '| 步 | 内容 |
| --- | --- |
| 1 | 算 hash、定位桶 |
| 2 | 空桶直接放；冲突则链/树 |
| 3 | key 相等则覆盖 |
| 4 | 超阈值扩容 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'put 流程口述', body_md = '| 步 | 内容 |
| --- | --- |
| 1 | 算 hash、定位桶 |
| 2 | 空桶直接放；冲突则链/树 |
| 3 | key 相等则覆盖 |
| 4 | 超阈值扩容 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '容量取模直觉（示意）',
       '// 长度为 2^n 时，(n - 1) & hash 等价于取模且更快
int index = (table.length - 1) & hash;', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '容量取模直觉（示意）', body_md = '// 长度为 2^n 时，(n - 1) & hash 等价于取模且更快
int index = (table.length - 1) & hash;'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '追问',
       '树化/退化阈值？负载 0.75？多线程死循环历史问题？ConcurrentHashMap 差异？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '树化/退化阈值？负载 0.75？多线程死循环历史问题？ConcurrentHashMap 差异？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '随机访问、尾部追加、迭代删除场景不同。数组下标从 0：偏移计算简单；勿背「索引从 1 不行」的玄学说法。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '随机访问、尾部追加、迭代删除场景不同。数组下标从 0：偏移计算简单；勿背「索引从 1 不行」的玄学说法。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '选型',
       '| 场景 | 更常见 |
| --- | --- |
| get(i) 多 | ArrayList |
| 只在两端插删且已持节点 | LinkedList |
| 作为栈/队列 | 优先 ArrayDeque |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '选型', body_md = '| 场景 | 更常见 |
| --- | --- |
| get(i) 多 | ArrayList |
| 只在两端插删且已持节点 | LinkedList |
| 作为栈/队列 | 优先 ArrayDeque |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       'fail-fast？subList 陷阱？ensureCapacity？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = 'fail-fast？subList 陷阱？ensureCapacity？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '为何不用 Hashtable / 全局锁 HashMap。JDK8：CAS + synchronized 桶级；扩容协助。size/count 近似；不允许 null key/value。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'concurrent-hashmap-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '为何不用 Hashtable / 全局锁 HashMap。JDK8：CAS + synchronized 桶级；扩容协助。size/count 近似；不允许 null key/value。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'concurrent-hashmap-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '计算 size 怎么做？与 Collections.synchronizedMap 比？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'concurrent-hashmap-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '计算 size 怎么做？与 Collections.synchronizedMap 比？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'concurrent-hashmap-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'concurrent-hashmap-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '进程 vs 线程；并行 vs 并发。创建方式：Thread / Runnable / Callable+Future / 线程池。run 与 start；wait/notify vs sleep；如何优雅停止（中断，勿 stop）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '进程 vs 线程；并行 vs 并发。创建方式：Thread / Runnable / Callable+Future / 线程池。run 与 start；wait/notify vs sleep；如何优雅停止（中断，勿 stop）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '锁相关',
       '| 点 | 要点 |
| --- | --- |
| synchronized | 监视器、可重入、锁升级直觉 |
| Lock | 显式、可中断、条件队列 |
| 死锁 | 四条件、jstack 诊断 |
| CAS | 乐观、ABA |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '锁相关', body_md = '| 点 | 要点 |
| --- | --- |
| synchronized | 监视器、可重入、锁升级直觉 |
| Lock | 显式、可中断、条件队列 |
| 死锁 | 四条件、jstack 诊断 |
| CAS | 乐观、ABA |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '保证 T1→T2→T3 顺序？notify vs notifyAll？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '保证 T1→T2→T3 顺序？notify vs notifyAll？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'volatile：可见性与有序性，不保证复合操作原子性。AQS：state + CLH 变体队列；独占/共享；公平与非公平。ReentrantLock / CountDownLatch / Semaphore 都建在 AQS 上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'volatile-aqs-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'volatile：可见性与有序性，不保证复合操作原子性。AQS：state + CLH 变体队列；独占/共享；公平与非公平。ReentrantLock / CountDownLatch / Semaphore 都建在 AQS 上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'volatile-aqs-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '指令重排与 happens-before？获取锁失败如何入队？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'volatile-aqs-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '指令重排与 happens-before？获取锁失败如何入队？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'volatile-aqs-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'volatile-aqs-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'core/max/keepAlive/queue/handler/factory。执行顺序：core → 队列 → max → 拒绝。禁止无脑 Executors 无界队列；监控活跃数与队列长度。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'core/max/keepAlive/queue/handler/factory。执行顺序：core → 队列 → max → 拒绝。禁止无脑 Executors 无界队列；监控活跃数与队列长度。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '拒绝策略',
       '| 策略 | 行为 |
| --- | --- |
| AbortPolicy | 抛异常 |
| CallerRuns | 调用者跑 |
| Discard | 丢弃 |
| DiscardOldest | 丢队头 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '拒绝策略', body_md = '| 策略 | 行为 |
| --- | --- |
| AbortPolicy | 抛异常 |
| CallerRuns | 调用者跑 |
| Discard | 丢弃 |
| DiscardOldest | 丢队头 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '如何平滑关闭？IO 密集与 CPU 密集池怎么定大小？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '如何平滑关闭？IO 密集与 CPU 密集池怎么定大小？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'threadpool-juc-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '程序计数器、虚拟机栈、本地方法栈、堆、方法区/元空间、直接内存。堆是对象主战场；栈帧含局部变量与操作数栈；元空间在本地内存。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '程序计数器、虚拟机栈、本地方法栈、堆、方法区/元空间、直接内存。堆是对象主战场；栈帧含局部变量与操作数栈；元空间在本地内存。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '对照',
       '| 区域 | 常问 |
| --- | --- |
| 堆 | 新生代/老年代、OOM |
| 栈 | StackOverflow、线程私有 |
| 元空间 | 类元数据、泄漏 |
| 直接内存 | NIO、谁回收 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '对照', body_md = '| 区域 | 常问 |
| --- | --- |
| 堆 | 新生代/老年代、OOM |
| 栈 | StackOverflow、线程私有 |
| 元空间 | 类元数据、泄漏 |
| 直接内存 | NIO、谁回收 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '堆栈区别一句话？哪些是线程共享？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '堆栈区别一句话？哪些是线程共享？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-memory-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '加载→链接（验证/准备/解析）→初始化。双亲委派：先委派父加载器，避免核心类被篡改、保证唯一性。打破场景（SPI 等）点到即可，结合你用过的例子。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-classload-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '加载→链接（验证/准备/解析）→初始化。双亲委派：先委派父加载器，避免核心类被篡改、保证唯一性。打破场景（SPI 等）点到即可，结合你用过的例子。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-classload-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '有哪些类加载器？自定义加载器何时用？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-classload-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '有哪些类加载器？自定义加载器何时用？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-classload-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-classload-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'GC Roots；标记清除/复制/整理直觉；Minor / Mixed / Full 差异。强软弱虚引用。调优：先用工具看再改参数；CPU 飙高看热点栈，内存看 dump。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'GC Roots；标记清除/复制/整理直觉；Minor / Mixed / Full 差异。强软弱虚引用。调优：先用工具看再改参数；CPU 飙高看热点栈，内存看 dump。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '工具',
       '| 目的 | 工具例 |
| --- | --- |
| 实时 | jstat / jcmd |
| 栈 | jstack |
| 堆 | jmap + MAT/VisualVM |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '工具', body_md = '| 目的 | 工具例 |
| --- | --- |
| 实时 | jstat / jcmd |
| 栈 | jstack |
| 堆 | jmap + MAT/VisualVM |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '常见调优参数你改过哪些？如何判断内存泄漏？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '常见调优参数你改过哪些？如何判断内存泄漏？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'jvm-gc-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '开场常问：项目里 Redis 用在哪——缓存、锁、计数、Token、延迟队列。据此展开穿透/击穿/雪崩、双写、持久化、过期与淘汰。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '开场常问：项目里 Redis 用在哪——缓存、锁、计数、Token、延迟队列。据此展开穿透/击穿/雪崩、双写、持久化、过期与淘汰。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三兄弟',
       '| 问题 | 含义 | 对策方向 |
| --- | --- | --- |
| 穿透 | 查不存在的数据打到 DB | 空值缓存、布隆、校验 |
| 击穿 | 热点 key 过期 | 互斥重建、逻辑过期 |
| 雪崩 | 大量同时失效 | 过期打散、多级、限流 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三兄弟', body_md = '| 问题 | 含义 | 对策方向 |
| --- | --- | --- |
| 穿透 | 查不存在的数据打到 DB | 空值缓存、布隆、校验 |
| 击穿 | 热点 key 过期 | 互斥重建、逻辑过期 |
| 雪崩 | 大量同时失效 | 过期打散、多级、限流 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '布隆：位图 + 多哈希，有误判；适合拦截确定不存在的 id。双写：常见「先库后删缓存」，讲清并发窗口与是否可接受。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '布隆：位图 + 多哈希，有误判；适合拦截确定不存在的 id。双写：常见「先库后删缓存」，讲清并发窗口与是否可接受。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '追问',
       '为何单线程快？淘汰策略怎么选？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '为何单线程快？淘汰策略怎么选？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'RDB 快照 vs AOF 日志；混合持久化取舍。过期：惰性删除 + 定期删除。内存满了走淘汰策略（volatile-*/allkeys-*），按业务选。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-persist-expire-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'RDB 快照 vs AOF 日志；混合持久化取舍。过期：惰性删除 + 定期删除。内存满了走淘汰策略（volatile-*/allkeys-*），按业务选。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-persist-expire-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       'AOF 重写干什么？缓存当主存时持久化意义？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-persist-expire-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = 'AOF 重写干什么？缓存当主存时持久化意义？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-persist-expire-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-persist-expire-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '锁：SET NX EX + 唯一 value 防误删；续期；主从切换可能丢锁。Redisson 可重入与看门狗要能说清「在做什么」。主从复制、哨兵故障转移、分片集群槽位；脑裂风险。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '锁：SET NX EX + 唯一 value 防误删；续期；主从切换可能丢锁。Redisson 可重入与看门狗要能说清「在做什么」。主从复制、哨兵故障转移、分片集群槽位；脑裂风险。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '锁口述要点',
       '1. 加锁：SET key token NX EX ttl
2. 解锁：校验 token 再 DEL（Lua）
3. 业务超时 vs 锁 ttl：续期或冗余设计
4. 集群：红锁争议大，优先讲清业务可接受的一致性', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '锁口述要点', body_md = '1. 加锁：SET key token NX EX ttl
2. 解锁：校验 token 再 DEL（Lua）
3. 业务超时 vs 锁 ttl：续期或冗余设计
4. 集群：红锁争议大，优先讲清业务可接受的一致性'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '抢券流程怎么防超卖？哨兵脑裂你怎么处理？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '抢券流程怎么防超卖？哨兵脑裂你怎么处理？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-lock-cluster-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '定位：慢日志 → EXPLAIN → 是否回表/临时表/filesort。索引：B+ 树、聚簇 vs 二级、覆盖索引、最左前缀、失效场景、深分页。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '定位：慢日志 → EXPLAIN → 是否回表/临时表/filesort。索引：B+ 树、聚簇 vs 二级、覆盖索引、最左前缀、失效场景、深分页。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '失效与原则',
       '| 主题 | 要点 |
| --- | --- |
| 失效 | 对列套函数、隐式转换、前导模糊、错误顺序 |
| 创建 | 区分度、覆盖、控制数量 |
| 引擎 | InnoDB 事务/行锁 vs MyISAM 历史对比 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '失效与原则', body_md = '| 主题 | 要点 |
| --- | --- |
| 失效 | 对列套函数、隐式转换、前导模糊、错误顺序 |
| 创建 | 区分度、覆盖、控制数量 |
| 引擎 | InnoDB 事务/行锁 vs MyISAM 历史对比 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '超大分页？联合索引列顺序怎么定？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '超大分页？联合索引列顺序怎么定？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ACID；脏读/不可重复读/幻读；隔离级别；InnoDB 默认可重复读直觉。并发事务问题靠隔离级别 + 锁 + MVCC 组合解决。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'ACID；脏读/不可重复读/幻读；隔离级别；InnoDB 默认可重复读直觉。并发事务问题靠隔离级别 + 锁 + MVCC 组合解决。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '当前读 vs 快照读？间隙锁何时出现？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '当前读 vs 快照读？间隙锁何时出现？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'MVCC：多版本读，读写少冲突；undo 链直觉。redo 持久化、undo 回滚/版本。主从：binlog 角色；分库分表只谈真实经验。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-mvcc-repl-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'MVCC：多版本读，读写少冲突；undo 链直觉。redo 持久化、undo 回滚/版本。主从：binlog 角色；分库分表只谈真实经验。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-mvcc-repl-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '长事务危害？主从延迟怎么观测？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-mvcc-repl-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '长事务危害？主从延迟怎么观测？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-mvcc-repl-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-mvcc-repl-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单例 Bean 不是线程安全银弹——状态才是问题。生命周期：定义 → 实例化 → 属性 → 初始化回调 → 销毁。循环依赖：三级缓存；构造器注入无法简单破解。事务经 AOP 代理；失效：自调用、非 public、异常类型等。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '单例 Bean 不是线程安全银弹——状态才是问题。生命周期：定义 → 实例化 → 属性 → 初始化回调 → 销毁。循环依赖：三级缓存；构造器注入无法简单破解。事务经 AOP 代理；失效：自调用、非 public、异常类型等。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '事务失效',
       '| 场景 | 原因 |
| --- | --- |
| this.xxx() | 不走代理 |
| 非 public | 代理限制 |
| 检查异常 | 默认不回滚 |
| 传播误用 | 未按预期开事务 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '事务失效', body_md = '| 场景 | 原因 |
| --- | --- |
| this.xxx() | 不走代理 |
| 非 public | 代理限制 |
| 检查异常 | 默认不回滚 |
| 传播误用 | 未按预期开事务 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '项目里 AOP 用在哪？Boot 自动配置怎么落到 starter？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '项目里 AOP 用在哪？Boot 自动配置怎么落到 starter？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'DispatcherServlet 流程；Filter vs Interceptor。注解分层：Spring 核心、MVC、Boot（`@SpringBootApplication` 等）分清职责。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'DispatcherServlet 流程；Filter vs Interceptor。注解分层：Spring 核心、MVC、Boot（`@SpringBootApplication` 等）分清职责。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '前后端分离后视图解析还走吗？统一异常怎么做？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '前后端分离后视图解析还走吗？统一异常怎么做？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '执行流程：解析配置/映射 → Executor → 语句处理 → 结果映射。延迟加载；一级缓存会话级、二级缓存 mapper 级——脏数据风险要会讲。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mybatis-cache-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '执行流程：解析配置/映射 → Executor → 语句处理 → 结果映射。延迟加载；一级缓存会话级、二级缓存 mapper 级——脏数据风险要会讲。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mybatis-cache-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '为何生产常关二级缓存？#{} 与 ${} 差异？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mybatis-cache-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '为何生产常关二级缓存？#{} 与 ${} 差异？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mybatis-cache-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mybatis-cache-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '不丢：生产者确认、消息持久化、消费者手动 ACK。任一环关掉都会在对应故障下丢消息。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '不丢：生产者确认、消息持久化、消费者手动 ACK。任一环关掉都会在对应故障下丢消息。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '对照',
       '| 环节 | 机制 |
| --- | --- |
| 生产 | confirm / 事务消息 |
| 存储 | durable + 持久化消息 |
| 消费 | 业务成功后再 ACK |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '对照', body_md = '| 环节 | 机制 |
| --- | --- |
| 生产 | confirm / 事务消息 |
| 存储 | durable + 持久化消息 |
| 消费 | 业务成功后再 ACK |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '自动 ACK 的风险？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '自动 ACK 的风险？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '至少一次投递 ⇒ 业务幂等（唯一键、状态机、Token）。死信交换机：拒绝/过期/超长 → DLX；常用于延迟任务与失败隔离。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-duplicate-dlx-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '至少一次投递 ⇒ 业务幂等（唯一键、状态机、Token）。死信交换机：拒绝/过期/超长 → DLX；常用于延迟任务与失败隔离。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-duplicate-dlx-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '延迟队列插件 vs TTL+DLX？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-duplicate-dlx-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '延迟队列插件 vs TTL+DLX？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-duplicate-dlx-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-duplicate-dlx-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '百万堆积：扩容消费者、惰性队列、降级非关键、临时丢弃策略要业务批准。顺序：单分区/单队列代价。集群镜像/仲裁队列等按你用过的讲。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '百万堆积：扩容消费者、惰性队列、降级非关键、临时丢弃策略要业务批准。顺序：单分区/单队列代价。集群镜像/仲裁队列等按你用过的讲。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '和 Kafka 选型差异？事务消息怎么做最终一致？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '和 Kafka 选型差异？事务消息怎么做最终一致？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-backlog-order-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '微服务排障常回到网络：三次握手、TIME_WAIT、HTTP/1.1 vs HTTP/2。引用 RFC；HTTPS 握手与证书直觉。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '微服务排障常回到网络：三次握手、TIME_WAIT、HTTP/1.1 vs HTTP/2。引用 RFC；HTTPS 握手与证书直觉。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 握手 | 序列号同步 |
| TIME_WAIT | 防旧包 |
| HTTP/2 | 多路复用 |
| 鉴权 | Cookie vs Authorization |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 握手 | 序列号同步 |
| TIME_WAIT | 防旧包 |
| HTTP/2 | 多路复用 |
| 鉴权 | Cookie vs Authorization |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '网关限流与连接打满？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '网关限流与连接打满？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '注册发现、负载均衡、配置、网关——按 Nacos/Eureka 等真实组件对比。雪崩：超时、舱壁、限流、降级、熔断。监控：Tracing（如 SkyWalking）+ 指标。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-gov-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '注册发现、负载均衡、配置、网关——按 Nacos/Eureka 等真实组件对比。雪崩：超时、舱壁、限流、降级、熔断。监控：Tracing（如 SkyWalking）+ 指标。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-gov-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, 'CAP/BASE',
       '| 概念 | 口述 |
| --- | --- |
| C | 强一致 |
| A | 可用性 |
| P | 分区容忍 |
| BASE | 基本可用 + 最终一致 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-gov-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'CAP/BASE', body_md = '| 概念 | 口述 |
| --- | --- |
| C | 强一致 |
| A | 可用性 |
| P | 分区容忍 |
| BASE | 基本可用 + 最终一致 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-gov-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '自定义负载策略？网关限流算法？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-gov-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '自定义负载策略？网关限流算法？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-gov-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-gov-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '分布式事务：Seata AT/TCC/XA、MQ 最终一致——只深挖一种你做过的。接口幂等：Token+Redis、唯一约束、状态机。任务调度：失败重试、路由策略、避免重复执行。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '分布式事务：Seata AT/TCC/XA、MQ 最终一致——只深挖一种你做过的。接口幂等：Token+Redis、唯一约束、状态机。任务调度：失败重试、路由策略、避免重复执行。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '场景题',
       '| 题 | 答法 |
| --- | --- |
| 棘手问题 | STAR + 数据 |
| 上传安全 | 类型/大小/病毒/鉴权/OSS 策略 |
| 设计模式 | 结合项目（责任链等） |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '场景题', body_md = '| 题 | 答法 |
| --- | --- |
| 棘手问题 | STAR + 数据 |
| 上传安全 | 类型/大小/病毒/鉴权/OSS 策略 |
| 设计模式 | 结合项目（责任链等） |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '自测',
       '对照知识库章节：每天口述 3 题；项目深挖见流程课。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '自测', body_md = '对照知识库章节：每天口述 3 题；项目深挖见流程课。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'microservice-scene-qa') AND sort_order > 3;

