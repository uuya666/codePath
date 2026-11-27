-- 七域内容加厚 + 社区发帖骨架 + 简历解析缓存列

ALTER TABLE user_resume ADD COLUMN parsed_json LONGTEXT NULL;
ALTER TABLE user_resume ADD COLUMN parse_template BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS community_post (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id         BIGINT       NOT NULL,
    title           VARCHAR(200) NOT NULL,
    body_md         LONGTEXT     NOT NULL,
    category_code   VARCHAR(32)  NULL,
    status          VARCHAR(32)  NOT NULL DEFAULT 'PUBLISHED',
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_community_post_created ON community_post(created_at);
CREATE INDEX idx_community_post_user ON community_post(user_id);

CREATE TABLE IF NOT EXISTS community_comment (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    post_id         BIGINT       NOT NULL,
    user_id         BIGINT       NOT NULL,
    body_md         VARCHAR(2000) NOT NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_community_comment_post ON community_comment(post_id, id);

-- 各域再补一章一课（幂等：按 slug 跳过）
INSERT INTO chapter (course_id, title, sort_order)
SELECT c.id, '进阶要点', 2 FROM course c
WHERE c.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = c.id AND ch.title = '进阶要点');

INSERT INTO chapter (course_id, title, sort_order)
SELECT c.id, '实践清单', 2 FROM course c
WHERE c.slug IN ('http-rest-basics','frontend-web-basics','redis-cache-basics','docker-deploy-basics','junit-basics','campus-interview-flow')
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = c.id AND ch.title = '实践清单');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, c.id, 'collections-concurrency', '集合与并发基础', 1,
       'https://docs.oracle.com/javase/tutorial/collections/', '演示内容·原创整理·仅供训练', '0.1.1',
       'seed-reviewer', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course c
JOIN chapter ch ON ch.course_id = c.id AND ch.title = '进阶要点'
WHERE c.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.slug = 'collections-concurrency');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, c.id, 'rest-error-contract', '错误契约与幂等', 1,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于公开 RFC 摘要·仅供训练', '0.1.1',
       'seed-reviewer', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course c
JOIN chapter ch ON ch.course_id = c.id AND ch.title = '实践清单'
WHERE c.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.slug = 'rest-error-contract');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, c.id, 'spa-state-overview', '组件与状态概览', 1,
       'https://developer.mozilla.org/en-US/docs/Learn', '演示内容·基于 MDN 摘要·仅供训练', '0.1.1',
       'seed-reviewer', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course c
JOIN chapter ch ON ch.course_id = c.id AND ch.title = '实践清单'
WHERE c.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.slug = 'spa-state-overview');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, c.id, 'cache-aside-pattern', 'Cache-Aside 模式', 1,
       'https://redis.io/docs/manual/patterns/', '演示内容·基于 Redis 文档摘要·仅供训练', '0.1.1',
       'seed-reviewer', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course c
JOIN chapter ch ON ch.course_id = c.id AND ch.title = '实践清单'
WHERE c.slug = 'redis-cache-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.slug = 'cache-aside-pattern');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, c.id, 'compose-healthcheck', 'Compose 与健康检查', 1,
       'https://docs.docker.com/compose/', '演示内容·基于 Docker 文档摘要·仅供训练', '0.1.1',
       'seed-reviewer', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course c
JOIN chapter ch ON ch.course_id = c.id AND ch.title = '实践清单'
WHERE c.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.slug = 'compose-healthcheck');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, c.id, 'test-pyramid', '测试金字塔', 1,
       'https://martinfowler.com/articles/practical-test-pyramid.html', '演示内容·公开文章摘要·仅供训练', '0.1.1',
       'seed-reviewer', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course c
JOIN chapter ch ON ch.course_id = c.id AND ch.title = '实践清单'
WHERE c.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.slug = 'test-pyramid');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, c.id, 'star-project-story', '项目讲解 STAR', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验·非原文', '0.1.1',
       'seed-reviewer', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course c
JOIN chapter ch ON ch.course_id = c.id AND ch.title = '实践清单'
WHERE c.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.slug = 'star-project-story');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '本课补充集合框架选型与并发基础：ArrayList/LinkedList、HashMap、以及 synchronized / concurrent 包的使用边界。', NULL
FROM lesson l WHERE l.slug = 'collections-concurrency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', 'ConcurrentHashMap 提示',
       '// 读多写少优先 ConcurrentHashMap；跨多资源一致性仍需事务或分布式方案\nMap<String,Integer> m = new ConcurrentHashMap<>();', NULL
FROM lesson l WHERE l.slug = 'collections-concurrency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '接口错误应返回稳定错误码与可恢复信息；幂等键用于避免重复提交。', NULL
FROM lesson l WHERE l.slug = 'rest-error-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '组件负责 UI 切片，状态（本地/全局）决定数据流。首版只要求理解单向数据流。', NULL
FROM lesson l WHERE l.slug = 'spa-state-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Cache-Aside：读时先查缓存，未命中再查库并回填；写时更新库并删除或更新缓存。', NULL
FROM lesson l WHERE l.slug = 'cache-aside-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Compose 用 healthcheck 判断依赖就绪，避免应用抢跑数据库。', NULL
FROM lesson l WHERE l.slug = 'compose-healthcheck'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '测试金字塔：大量单元测试、适量集成测试、少量端到端测试，控制反馈速度与成本。', NULL
FROM lesson l WHERE l.slug = 'test-pyramid'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'STAR：情境(Situation)、任务(Task)、行动(Action)、结果(Result)。量化结果，避免流水账。', NULL
FROM lesson l WHERE l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.collection', '集合与并发', 'backend', 'List/Map 与基础并发'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.collection');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id
FROM lesson l
JOIN knowledge_point kp ON kp.code = 'java.collection'
WHERE l.slug = 'collections-concurrency'
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

INSERT INTO problem (slug, title, difficulty, description_md, time_limit_ms, memory_limit_mb,
                     source_url, license_info, content_version, reviewer, reviewed_at, status)
SELECT 'fizzbuzz-demo', 'FizzBuzz（演示）', 'EASY',
       '输入整数 n（1..n），对每个数输出：能被 3 整除输出 Fizz，被 5 整除输出 Buzz，同时被整除输出 FizzBuzz，否则输出数字本身。每行一个。\n\n**输入**\n\n一行一个整数 n。\n\n**输出**\n\nn 行结果。',
       2000, 256, 'https://example.invalid/fizzbuzz', '演示题目·原创', '0.1.0', 'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'fizzbuzz-demo');

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, '3\n', '1\n2\nFizz\n', TRUE, 1, '0.1.0'
FROM problem p WHERE p.slug = 'fizzbuzz-demo'
  AND NOT EXISTS (SELECT 1 FROM test_case t WHERE t.problem_id = p.id AND t.sort_order = 1);

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 2, '5\n', '1\n2\nFizz\n4\nBuzz\n', FALSE, 1, '0.1.0'
FROM problem p WHERE p.slug = 'fizzbuzz-demo'
  AND NOT EXISTS (SELECT 1 FROM test_case t WHERE t.problem_id = p.id AND t.sort_order = 2);

INSERT INTO problem_knowledge (problem_id, knowledge_point_id)
SELECT p.id, kp.id FROM problem p
JOIN knowledge_point kp ON kp.code = 'java.jdk'
WHERE p.slug = 'fizzbuzz-demo'
  AND NOT EXISTS (SELECT 1 FROM problem_knowledge pk WHERE pk.problem_id = p.id AND pk.knowledge_point_id = kp.id);

INSERT INTO community_post (user_id, title, body_md, category_code, status, created_at, updated_at)
SELECT 1, '欢迎来到码路社区（演示）',
       '这是首版社区发帖演示。可分享学习笔记、刷题心得与面试复盘（请勿泄露隐私）。',
       'backend', 'PUBLISHED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM community_post WHERE title = '欢迎来到码路社区（演示）');
