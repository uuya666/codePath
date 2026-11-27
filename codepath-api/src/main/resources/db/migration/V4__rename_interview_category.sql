-- 内容域更名：面试经验 → 面试宝典（含面试题与面试经验）
-- category code 仍为 interview，避免破坏已有筛选链接

UPDATE course_category
SET name = '面试宝典',
    description = '面试题与面试经验：高频题解、流程、项目讲解、问题拆解与复盘'
WHERE code = 'interview';

UPDATE learning_path
SET description = REPLACE(description, '面试经验', '面试宝典')
WHERE description LIKE '%面试经验%';

UPDATE course
SET summary = '面试宝典·经验篇：匿名化整理流程、项目讲解与复盘',
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'campus-interview-flow';

UPDATE content_block
SET body_md = '本节属于面试宝典·面试经验：授权后的匿名化总结，不包含姓名、联系方式或未公开内部信息。'
WHERE lesson_id = (SELECT id FROM lesson WHERE slug = 'interview-flow-anonymous')
  AND block_type = 'PARAGRAPH'
  AND sort_order = 1;

UPDATE learning_path
SET description = '覆盖后端、接口、中间件与面试宝典的基础闭环'
WHERE id = 1;

-- 补一条面试题课程（若已存在同 slug 则跳过：用 NOT EXISTS）
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'common-interview-questions', '高频面试题精选', '面试宝典·题库篇：常考题、题解要点与追问方向', 'INTERMEDIATE', 'PUBLISHED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'interview'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'common-interview-questions');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '常考题精选', 1
FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id);

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'hashmap-basics-qa', 'HashMap 常考问答', 1,
       'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/HashMap.html',
       '演示内容·基于公开 API 文档整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'hashmap-basics-qa');

INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'PARAGRAPH', 1, NULL,
       '本题属于面试宝典·面试题。请说明 HashMap 的基本结构、扩容触发条件，以及与 ConcurrentHashMap 的差异。回答需引用可核验资料，避免编造实现细节。'
FROM lesson l
WHERE l.slug = 'hashmap-basics-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block cb WHERE cb.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'TIP', 2, '追问方向',
       '负载因子为何默认 0.75？树化阈值是多少？多线程下会出现哪些问题？'
FROM lesson l
WHERE l.slug = 'hashmap-basics-qa'
  AND (SELECT COUNT(*) FROM content_block cb WHERE cb.lesson_id = l.id AND cb.block_type = 'TIP') = 0;
