-- 高频面试题精选 课时大纲补全：8 章 16 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '怎么用这门课', 1 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '怎么用这门课');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '怎么用这门课' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '常考题精选', 2 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '常考题精选');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '常考题精选' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '网络与基础', 3 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '网络与基础');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '网络与基础' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数据库', 4 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数据库');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '数据库' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '缓存与消息', 5 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '缓存与消息');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '缓存与消息' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Spring 与工程', 6 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Spring 与工程');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = 'Spring 与工程' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '场景综合', 7 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '场景综合');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '场景综合' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '自测与延伸', 8 FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '自测与延伸');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND title = '自测与延伸' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'interview-qa-method', '答题框架', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '怎么用这门课'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-qa-method');
UPDATE lesson SET title = '答题框架', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '怎么用这门课')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'interview-qa-method';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'interview-qa-scope', '覆盖范围', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '怎么用这门课'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-qa-scope');
UPDATE lesson SET title = '覆盖范围', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '怎么用这门课')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'interview-qa-scope';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'hashmap-basics-qa', 'HashMap 常考问答', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '常考题精选'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'hashmap-basics-qa');
UPDATE lesson SET title = 'HashMap 常考问答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '常考题精选')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'hashmap-basics-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'arraylist-linkedlist-qa', 'ArrayList 与 LinkedList', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '常考题精选'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'arraylist-linkedlist-qa');
UPDATE lesson SET title = 'ArrayList 与 LinkedList', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '常考题精选')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'arraylist-linkedlist-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'tcp-http-qa', 'TCP 与 HTTP 常考问答', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与基础'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'tcp-http-qa');
UPDATE lesson SET title = 'TCP 与 HTTP 常考问答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与基础')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'tcp-http-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'os-process-thread-qa', '进程、线程与锁常考问答', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与基础'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'os-process-thread-qa');
UPDATE lesson SET title = '进程、线程与锁常考问答', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与基础')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'os-process-thread-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-index-qa', '索引常考问答', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据库'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-index-qa');
UPDATE lesson SET title = '索引常考问答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据库')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mysql-index-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-transaction-qa', '事务与隔离级别', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据库'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-transaction-qa');
UPDATE lesson SET title = '事务与隔离级别', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据库')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mysql-transaction-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'redis-interview-qa', 'Redis 常考问答', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '缓存与消息'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'redis-interview-qa');
UPDATE lesson SET title = 'Redis 常考问答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '缓存与消息')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'redis-interview-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-interview-qa', '消息队列常考问答', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '缓存与消息'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-interview-qa');
UPDATE lesson SET title = '消息队列常考问答', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '缓存与消息')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'mq-interview-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-bean-qa', 'Spring Bean 与注入', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Spring 与工程'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-bean-qa');
UPDATE lesson SET title = 'Spring Bean 与注入', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Spring 与工程')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'spring-bean-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-web-qa', 'Spring Web 常考', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Spring 与工程'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-web-qa');
UPDATE lesson SET title = 'Spring Web 常考', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Spring 与工程')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'spring-web-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'scenario-submit-judge', '场景：提交判题', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '场景综合'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'scenario-submit-judge');
UPDATE lesson SET title = '场景：提交判题', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '场景综合')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'scenario-submit-judge';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'scenario-cache-aside', '场景：缓存更新', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '场景综合'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'scenario-cache-aside');
UPDATE lesson SET title = '场景：缓存更新', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '场景综合')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'scenario-cache-aside';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'interview-qa-checklist', '一周自测表', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自测与延伸'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-qa-checklist');
UPDATE lesson SET title = '一周自测表', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自测与延伸')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'interview-qa-checklist';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'interview-qa-wrap', '题库课收束', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/index.html', '演示内容·基于公开 API / RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自测与延伸'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-qa-wrap');
UPDATE lesson SET title = '题库课收束', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自测与延伸')
WHERE course_id = (SELECT id FROM course WHERE slug = 'common-interview-questions') AND slug = 'interview-qa-wrap';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '每题按：结论 → 机制 → 适用边界 → 追问预判。引用可核验资料（官方文档 / RFC / 教材），不要背来路不明的「必过清单」。本课给骨架与追问方向，细节以你读过的文档为准。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-method'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '每题按：结论 → 机制 → 适用边界 → 追问预判。引用可核验资料（官方文档 / RFC / 教材），不要背来路不明的「必过清单」。本课给骨架与追问方向，细节以你读过的文档为准。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-method') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '自测标准',
       '| 级别 | 表现 |
| --- | --- |
| 及格 | 结论正确，无重大错误 |
| 良好 | 能讲机制与复杂度 |
| 优秀 | 能对比方案并举坑 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-method'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '自测标准', body_md = '| 级别 | 表现 |
| --- | --- |
| 及格 | 结论正确，无重大错误 |
| 良好 | 能讲机制与复杂度 |
| 优秀 | 能对比方案并举坑 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-method') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '开口练',
       '看懂 ≠ 能讲。每题用手机录音答 2 分钟。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-method'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '开口练', body_md = '看懂 ≠ 能讲。每题用手机录音答 2 分钟。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-method') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-method') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '本课偏 Java 后端校招高频：集合、并发、网络、HTTP、数据库、缓存、Spring。前端 / AI 方向请结合站内对应课程补深度。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-scope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '本课偏 Java 后端校招高频：集合、并发、网络、HTTP、数据库、缓存、Spring。前端 / AI 方向请结合站内对应课程补深度。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-scope') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '深度优先',
       '宁可把 HashMap / 索引 / 事务讲透，不要五十题都停留在名词。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-scope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '深度优先', body_md = '宁可把 HashMap / 索引 / 事务讲透，不要五十题都停留在名词。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-scope') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-scope') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '本题属于面试宝典·面试题。请说明 HashMap 的基本结构、扩容触发条件，以及与 ConcurrentHashMap 的差异。回答需引用可核验资料，避免编造实现细节。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '本题属于面试宝典·面试题。请说明 HashMap 的基本结构、扩容触发条件，以及与 ConcurrentHashMap 的差异。回答需引用可核验资料，避免编造实现细节。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '答题提纲',
       '| 点 | 要点 |
| --- | --- |
| 结构 | 数组 + 链表/树（具体阈值以你用的 JDK 文档为准） |
| 哈希 | hash 扰动与下标计算 |
| 扩容 | 容量与负载因子 |
| 并发 | HashMap 非线程安全；CHM 分段/CAS 思路 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '答题提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 结构 | 数组 + 链表/树（具体阈值以你用的 JDK 文档为准） |
| 哈希 | hash 扰动与下标计算 |
| 扩容 | 容量与负载因子 |
| 并发 | HashMap 非线程安全；CHM 分段/CAS 思路 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问方向',
       '负载因子为何默认 0.75？树化阈值是多少？多线程下会出现哪些问题？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问方向', body_md = '负载因子为何默认 0.75？树化阈值是多少？多线程下会出现哪些问题？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '准备方式',
       '打开你本机 JDK 的 HashMap 源码注释，对照官方 API 文档讲，不要背二手博客数字。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '准备方式', body_md = '打开你本机 JDK 的 HashMap 源码注释，对照官方 API 文档讲，不要背二手博客数字。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'hashmap-basics-qa') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '对比随机访问、头尾插入、内存局部性。多数业务随机访问多，ArrayList 更常见；别在面试里教条说「删除多用 LinkedList」——要看删除是否已持有节点引用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '对比随机访问、头尾插入、内存局部性。多数业务随机访问多，ArrayList 更常见；别在面试里教条说「删除多用 LinkedList」——要看删除是否已持有节点引用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '对比',
       '| | ArrayList | LinkedList |
| --- | --- | --- |
| 随机访问 | 快 | 慢 |
| 头尾插 | 摊还/尾部摊还 | 快 |
| 内存 | 连续 | 节点开销 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '对比', body_md = '| | ArrayList | LinkedList |
| --- | --- | --- |
| 随机访问 | 快 | 慢 |
| 头尾插 | 摊还/尾部摊还 | 快 |
| 内存 | 连续 | 节点开销 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       'fail-fast 迭代器是什么？子列表 subList 的陷阱？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = 'fail-fast 迭代器是什么？子列表 subList 的陷阱？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'arraylist-linkedlist-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '请说明三次握手目的、TIME_WAIT 含义，以及 HTTP/1.1 与 HTTP/2 多路复用差异。回答需引用可核验资料，避免编造实现细节。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '请说明三次握手目的、TIME_WAIT 含义，以及 HTTP/1.1 与 HTTP/2 多路复用差异。回答需引用可核验资料，避免编造实现细节。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 握手 | 双方序列号与状态同步 |
| TIME_WAIT | 保证旧连接包不干扰新连接 |
| HTTP/1.1 | 长连接、管线化局限 |
| HTTP/2 | 二进制帧、多路复用 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 握手 | 双方序列号与状态同步 |
| TIME_WAIT | 保证旧连接包不干扰新连接 |
| HTTP/1.1 | 长连接、管线化局限 |
| HTTP/2 | 二进制帧、多路复用 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问方向',
       'HTTPS 握手大致步骤？Cookie 与 Authorization 各自适用场景？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问方向', body_md = 'HTTPS 握手大致步骤？Cookie 与 Authorization 各自适用场景？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'tcp-http-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '请对比进程与线程的地址空间、通信方式；说明 synchronized 与 ReentrantLock 的差异，以及死锁的四个必要条件。回答需引用可核验资料。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '请对比进程与线程的地址空间、通信方式；说明 synchronized 与 ReentrantLock 的差异，以及死锁的四个必要条件。回答需引用可核验资料。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 进程/线程 | 地址空间、调度、通信 |
| synchronized | 监视器、可重入 |
| ReentrantLock | 显式锁、可中断/公平可选 |
| 死锁 | 互斥、占有等待、不可抢占、循环等待 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 进程/线程 | 地址空间、调度、通信 |
| synchronized | 监视器、可重入 |
| ReentrantLock | 显式锁、可中断/公平可选 |
| 死锁 | 互斥、占有等待、不可抢占、循环等待 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问方向',
       'volatile 能保证什么、不能保证什么？线程池的拒绝策略有哪些？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问方向', body_md = 'volatile 能保证什么、不能保证什么？线程池的拒绝策略有哪些？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'os-process-thread-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '讲清：B+ 树适合范围查询、最左前缀、覆盖索引、回表。能解释为什么「索引越多越好」是错的（写放大、优化器选择）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '讲清：B+ 树适合范围查询、最左前缀、覆盖索引、回表。能解释为什么「索引越多越好」是错的（写放大、优化器选择）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 结构 | B+ 树叶节点有序 |
| 最左前缀 | 联合索引使用顺序 |
| 回表 | 二级索引找主键再定位 |
| EXPLAIN | type / key / rows 怎么读 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 结构 | B+ 树叶节点有序 |
| 最左前缀 | 联合索引使用顺序 |
| 回表 | 二级索引找主键再定位 |
| EXPLAIN | type / key / rows 怎么读 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '索引失效常见原因？深分页怎么优化？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '索引失效常见原因？深分页怎么优化？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-index-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ACID 各举一例；隔离级别与脏读/不可重复读/幻读对应。InnoDB 默认可重复读下的间隙锁，按你读过的文档表述，勿背错版本细节。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'ACID 各举一例；隔离级别与脏读/不可重复读/幻读对应。InnoDB 默认可重复读下的间隙锁，按你读过的文档表述，勿背错版本细节。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '长事务的危害？如何排查 lock wait？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '长事务的危害？如何排查 lock wait？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mysql-transaction-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '场景：缓存、分布式锁、限流。讲 Cache-Aside、穿透/击穿/雪崩的区分与对策。锁要讲过期与误删风险，别只说 SETNX。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '场景：缓存、分布式锁、限流。讲 Cache-Aside、穿透/击穿/雪崩的区分与对策。锁要讲过期与误删风险，别只说 SETNX。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 点 | 要点 |
| --- | --- |
| 数据类型 | string/hash/zset 场景 |
| 过期 | 惰性 + 定期 |
| 持久化 | RDB/AOF 取舍 |
| 集群 | 槽位直觉即可 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 点 | 要点 |
| --- | --- |
| 数据类型 | string/hash/zset 场景 |
| 过期 | 惰性 + 定期 |
| 持久化 | RDB/AOF 取舍 |
| 集群 | 槽位直觉即可 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '追问',
       '热点 key 怎么办？缓存与数据库一致性如何权衡？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '热点 key 怎么办？缓存与数据库一致性如何权衡？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'redis-interview-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '为何异步：削峰、解耦、最终一致。必问：重复消费如何幂等、顺序消息代价、死信怎么办。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '为何异步：削峰、解耦、最终一致。必问：重复消费如何幂等、顺序消息代价、死信怎么办。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '至少一次与至多一次？如何做到业务幂等？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '至少一次与至多一次？如何做到业务幂等？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'mq-interview-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'IoC / DI 是什么；Bean 作用域；循环依赖在单例构造注入下的问题。能画清「容器启动大致步骤」比背注解列表更重要。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'IoC / DI 是什么；Bean 作用域；循环依赖在单例构造注入下的问题。能画清「容器启动大致步骤」比背注解列表更重要。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '@Transactional 失效常见原因？代理是 JDK 还是 CGLIB？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '@Transactional 失效常见原因？代理是 JDK 还是 CGLIB？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-bean-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'DispatcherServlet 请求链路；Filter / Interceptor 差异；统一异常与错误码；校验注解放哪一层。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'DispatcherServlet 请求链路；Filter / Interceptor 差异；统一异常与错误码；校验注解放哪一层。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '如何做幂等 POST？文件上传要注意什么？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '如何做幂等 POST？文件上传要注意什么？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'spring-web-qa') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '综合题：用户提交代码 → 异步判题 → 回写结果。考查：状态机、队列、幂等、超时、可观测。按模块讲述，给出失败重试与重复投递对策。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-submit-judge'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '综合题：用户提交代码 → 异步判题 → 回写结果。考查：状态机、队列、幂等、超时、可观测。按模块讲述，给出失败重试与重复投递对策。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-submit-judge') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '讲述提纲',
       '1. API 快速返回 submissionId
2. 消息入队，worker 拉取
3. 状态 PENDING→RUNNING→终端态
4. 幂等键防重复判
5. 超时与死信
6. 指标：队列积压、失败率', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-submit-judge'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '讲述提纲', body_md = '1. API 快速返回 submissionId
2. 消息入队，worker 拉取
3. 状态 PENDING→RUNNING→终端态
4. 幂等键防重复判
5. 超时与死信
6. 指标：队列积压、失败率'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-submit-judge') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '结合项目',
       '若你做过 CodePath 练习沙箱，用真实模块名讲，别用假大空架构。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-submit-judge'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '结合项目', body_md = '若你做过 CodePath 练习沙箱，用真实模块名讲，别用假大空架构。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-submit-judge') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-submit-judge') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '读多写少的资料页：Cache-Aside 流程、删缓存与更新库顺序、并发下短暂不一致如何接受或补偿。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-cache-aside'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '读多写少的资料页：Cache-Aside 流程、删缓存与更新库顺序、并发下短暂不一致如何接受或补偿。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-cache-aside') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '会不会上分布式锁？什么情况下直接读库？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-cache-aside'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '追问', body_md = '会不会上分布式锁？什么情况下直接读库？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-cache-aside') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'scenario-cache-aside') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '每天 2 题口述 + 1 题手写。打勾再进下一题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '每天 2 题口述 + 1 题手写。打勾再进下一题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '清单',
       '| 题 | 口述通过 |
| --- | --- |
| HashMap | |
| 索引与 EXPLAIN | |
| 事务隔离 | |
| TCP/HTTP | |
| 进程线程锁 | |
| Redis 三大问题 | |
| MQ 幂等 | |
| Spring 事务失效 | |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '清单', body_md = '| 题 | 口述通过 |
| --- | --- |
| HashMap | |
| 索引与 EXPLAIN | |
| 事务隔离 | |
| TCP/HTTP | |
| 进程线程锁 | |
| Redis 三大问题 | |
| MQ 幂等 | |
| Spring 事务失效 | |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-checklist') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '与流程课配合',
       '题会了还要会讲项目——见《校招面试流程复盘》。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '与流程课配合', body_md = '题会了还要会讲项目——见《校招面试流程复盘》。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-checklist') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-checklist') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '高频题是门票，项目深度与学习力决定上限。把不会的题链回站内对应课程精读，比继续刷「题单 PDF」更高效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-wrap'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '高频题是门票，项目深度与学习力决定上限。把不会的题链回站内对应课程精读，比继续刷「题单 PDF」更高效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-wrap') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '诚实',
       '面试说「这块我只了解到…」并给出验证方式，往往比装懂安全。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-wrap'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '诚实', body_md = '面试说「这块我只了解到…」并给出验证方式，往往比装懂安全。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-wrap') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'common-interview-questions' AND l.slug = 'interview-qa-wrap') AND sort_order > 2;

