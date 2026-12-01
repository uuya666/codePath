-- 集成与端到端测试 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '集成测试的边界'
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND title = '上层测试';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '集成测试的边界', 1 FROM course co
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '集成测试的边界');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND title = '集成测试的边界' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '让 Spring 起来', 2 FROM course co
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '让 Spring 起来');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND title = '让 Spring 起来' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数据库集成', 3 FROM course co
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数据库集成');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND title = '数据库集成' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '接口层测试', 4 FROM course co
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '接口层测试');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND title = '接口层测试' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '端到端测试', 5 FROM course co
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '端到端测试');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND title = '端到端测试' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '异步与消息', 6 FROM course co
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '异步与消息');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND title = '异步与消息' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '测试环境与数据', 7 FROM course co
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '测试环境与数据');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND title = '测试环境与数据' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '在流水线里分层跑', 8 FROM course co
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '在流水线里分层跑');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND title = '在流水线里分层跑' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'api-integration-test', '接口集成测试', 1,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '集成测试的边界'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'api-integration-test');
UPDATE lesson SET title = '接口集成测试', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '集成测试的边界')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'api-integration-test';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'integration-vs-unit', '集成与单元的分界', 2,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '集成测试的边界'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'integration-vs-unit');
UPDATE lesson SET title = '集成与单元的分界', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '集成测试的边界')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'integration-vs-unit';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'slice-annotations', '切片测试', 3,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '集成测试的边界'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'slice-annotations');
UPDATE lesson SET title = '切片测试', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '集成测试的边界')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'slice-annotations';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'springboottest-scope', '@SpringBootTest 的代价', 1,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '让 Spring 起来'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'springboottest-scope');
UPDATE lesson SET title = '@SpringBootTest 的代价', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '让 Spring 起来')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'springboottest-scope';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'test-double-bean', '替换容器里的 Bean', 2,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '让 Spring 起来'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'test-double-bean');
UPDATE lesson SET title = '替换容器里的 Bean', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '让 Spring 起来')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'test-double-bean';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'testcontainers-setup', 'Testcontainers 落地', 1,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据库集成'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'testcontainers-setup');
UPDATE lesson SET title = 'Testcontainers 落地', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据库集成')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'testcontainers-setup';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'db-migration-test', '迁移脚本在测试里', 2,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据库集成'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'db-migration-test');
UPDATE lesson SET title = '迁移脚本在测试里', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据库集成')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'db-migration-test';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'db-transaction-test', '事务与隔离级别测试', 3,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据库集成'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'db-transaction-test');
UPDATE lesson SET title = '事务与隔离级别测试', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据库集成')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'db-transaction-test';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mockmvc-test', 'MockMvc 能验什么', 1,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '接口层测试'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mockmvc-test');
UPDATE lesson SET title = 'MockMvc 能验什么', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '接口层测试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'mockmvc-test';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'api-contract-shape', '接口形状断言', 2,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '接口层测试'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'api-contract-shape');
UPDATE lesson SET title = '接口形状断言', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '接口层测试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'api-contract-shape';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'webtestclient', 'WebTestClient 与真实端口', 3,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '接口层测试'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'webtestclient');
UPDATE lesson SET title = 'WebTestClient 与真实端口', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '接口层测试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'webtestclient';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'e2e-when-to-use', '何时写 E2E', 1,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '端到端测试'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'e2e-when-to-use');
UPDATE lesson SET title = '何时写 E2E', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '端到端测试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'e2e-when-to-use';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'e2e-critical-path', '关键路径怎么选', 2,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '端到端测试'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'e2e-critical-path');
UPDATE lesson SET title = '关键路径怎么选', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '端到端测试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'e2e-critical-path';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'e2e-flakiness', 'E2E 的稳定性工程', 3,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '端到端测试'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'e2e-flakiness');
UPDATE lesson SET title = 'E2E 的稳定性工程', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '端到端测试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'e2e-flakiness';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'async-test-await', '异步断言：等待而不是睡', 1,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步与消息'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'async-test-await');
UPDATE lesson SET title = '异步断言：等待而不是睡', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步与消息')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'async-test-await';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'integration-mq-test', '消息队列测试', 2,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步与消息'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'integration-mq-test');
UPDATE lesson SET title = '消息队列测试', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步与消息')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'integration-mq-test';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'test-isolation-db', '测试数据的隔离', 1,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '测试环境与数据'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'test-isolation-db');
UPDATE lesson SET title = '测试数据的隔离', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '测试环境与数据')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'test-isolation-db';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'test-env-parity', '测试环境与生产的一致性', 2,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '测试环境与数据'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'test-env-parity');
UPDATE lesson SET title = '测试环境与生产的一致性', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '测试环境与数据')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'test-env-parity';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'test-layers-ci', '分层执行策略', 1,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '在流水线里分层跑'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'test-layers-ci');
UPDATE lesson SET title = '分层执行策略', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '在流水线里分层跑')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'test-layers-ci';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'test-feedback-speed', '反馈速度与并行', 2,
       'https://docs.spring.io/spring-boot/reference/testing/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '在流水线里分层跑'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'test-feedback-speed');
UPDATE lesson SET title = '反馈速度与并行', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '在流水线里分层跑')
WHERE course_id = (SELECT id FROM course WHERE slug = 'integration-e2e-basics') AND slug = 'test-feedback-speed';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '集成测试的「集成」指什么？指至少有一条真实的边界被跨过：HTTP 请求进了真实的 Servlet 栈、SQL 真的发给了数据库、消息真的进了 Broker。只要有一个真实边界在被测路径上，就属于集成测试。所以判断一条测试是不是集成测试，不看注解，看它有没有真的穿过某层边界。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '集成测试的「集成」指什么？指至少有一条真实的边界被跨过：HTTP 请求进了真实的 Servlet 栈、SQL 真的发给了数据库、消息真的进了 Broker。只要有一个真实边界在被测路径上，就属于集成测试。所以判断一条测试是不是集成测试，不看注解，看它有没有真的穿过某层边界。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一条真正的接口集成测试',
       '@SpringBootTest(webEnvironment = RANDOM_PORT)
class CreateOrderIT {

    @Autowired TestRestTemplate rest;

    @Test
    void 创建订单返回201和订单号() {
        var body = """
            {"sku":"A-1","qty":2}
            """;

        var resp = rest.postForEntity("/api/orders",
            new HttpEntity<>(body, jsonHeaders()), OrderDto.class);

        assertEquals(HttpStatus.CREATED, resp.getStatusCode());
        assertNotNull(resp.getBody().id());
        assertEquals(2, resp.getBody().qty());
        // 这条测试真的经过了：Tomcat → Filter → 参数绑定 →
        // 序列化 → Service → 数据库 → 响应序列化
    }
}

// RANDOM_PORT：真的起一个内嵌容器，占用随机端口。
// 代价是慢（2~5 秒），收益是「能抓住 mock 抓不住的整层问题」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一条真正的接口集成测试', body_md = '@SpringBootTest(webEnvironment = RANDOM_PORT)
class CreateOrderIT {

    @Autowired TestRestTemplate rest;

    @Test
    void 创建订单返回201和订单号() {
        var body = """
            {"sku":"A-1","qty":2}
            """;

        var resp = rest.postForEntity("/api/orders",
            new HttpEntity<>(body, jsonHeaders()), OrderDto.class);

        assertEquals(HttpStatus.CREATED, resp.getStatusCode());
        assertNotNull(resp.getBody().id());
        assertEquals(2, resp.getBody().qty());
        // 这条测试真的经过了：Tomcat → Filter → 参数绑定 →
        // 序列化 → Service → 数据库 → 响应序列化
    }
}

// RANDOM_PORT：真的起一个内嵌容器，占用随机端口。
// 代价是慢（2~5 秒），收益是「能抓住 mock 抓不住的整层问题」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '集成测试最能抓的问题有四类：序列化（字段名大小写、日期格式、null 处理）、过滤器链（认证、跨域、编码、请求体重复读取）、错误处理（异常是否被统一包装成正确的状态码与结构）、以及数据库层（约束、事务、SQL 语法）。这四类恰恰是单元测试完全覆盖不到的，也是上线后最容易出事的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '集成测试最能抓的问题有四类：序列化（字段名大小写、日期格式、null 处理）、过滤器链（认证、跨域、编码、请求体重复读取）、错误处理（异常是否被统一包装成正确的状态码与结构）、以及数据库层（约束、事务、SQL 语法）。这四类恰恰是单元测试完全覆盖不到的，也是上线后最容易出事的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '集成测试补的是哪些洞',
       '| 问题类型 | 单元测试能抓吗 | 集成测试能抓吗 |
| --- | --- | --- |
| 字段名拼错导致反序列化为 null | 否 | 是 |
| 缺 @Valid 导致校验不生效 | 否 | 是 |
| 异常没被 advice 捕获，返回 500 | 否 | 是 |
| 唯一约束冲突的真实异常类型 | 否 | 是 |
| 计算逻辑错误 | 是 | 是（但慢） |

前四行正是「本地全绿、联调全崩」的典型来源。它们的共同点是：问题不在逻辑里，在「连接处」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '集成测试补的是哪些洞', body_md = '| 问题类型 | 单元测试能抓吗 | 集成测试能抓吗 |
| --- | --- | --- |
| 字段名拼错导致反序列化为 null | 否 | 是 |
| 缺 @Valid 导致校验不生效 | 否 | 是 |
| 异常没被 advice 捕获，返回 500 | 否 | 是 |
| 唯一约束冲突的真实异常类型 | 否 | 是 |
| 计算逻辑错误 | 是 | 是（但慢） |

前四行正是「本地全绿、联调全崩」的典型来源。它们的共同点是：问题不在逻辑里，在「连接处」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '优先用 RANDOM_PORT 而不是 MOCK',
       '`@SpringBootTest(webEnvironment = MOCK)` 不会真的开端口，用 MockMvc 模拟请求，速度快但没有真正走网络栈——像 connect 超时、请求体大小限制、内容编码协商这些就测不到。接口集成测试用 `RANDOM_PORT` 更接近真实；只想验控制器逻辑时再退回 MOCK。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '优先用 RANDOM_PORT 而不是 MOCK', body_md = '`@SpringBootTest(webEnvironment = MOCK)` 不会真的开端口，用 MockMvc 模拟请求，速度快但没有真正走网络栈——像 connect 超时、请求体大小限制、内容编码协商这些就测不到。接口集成测试用 `RANDOM_PORT` 更接近真实；只想验控制器逻辑时再退回 MOCK。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-integration-test') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '分界不在「代码行数」也不在「有没有数据库」，而在「失败时你要多久才能定位」。单元测试失败，异常栈直接指到某一行逻辑，几秒钟就能判断；集成测试失败，可能是 SQL、可能是配置、可能是容器版本、可能是序列化，要一步步缩小范围。所以分工的原则是：能用单元测试稳定覆盖的判断，不要放到集成测试里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '分界不在「代码行数」也不在「有没有数据库」，而在「失败时你要多久才能定位」。单元测试失败，异常栈直接指到某一行逻辑，几秒钟就能判断；集成测试失败，可能是 SQL、可能是配置、可能是容器版本、可能是序列化，要一步步缩小范围。所以分工的原则是：能用单元测试稳定覆盖的判断，不要放到集成测试里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '同一个需求的两层覆盖',
       '// 需求：满 300 减 50，且不与会员折扣叠加

// 单元层：验规则本身，几十条用例、毫秒级
@ParameterizedTest
@CsvSource({
    "299,  true,  299",   // 不满额
    "300,  false, 250",   // 刚好满额
    "300,  true,  270",   // 满额但有会员，只打九折
    "1000, false, 950"    // 远超
})
void 满减与会员折扣的优先级(int amount, boolean member, int expected) {
    assertEquals(expected, Pricing.of(amount, member));
}

// 集成层：只验「这个规则真的接到了接口上」，一条就够
@Test
void 下单接口应用了满减规则() {
    var order = postOrder(300, false);
    assertEquals(250, order.total());
    // 不再在这里重复验 299/300/1000 各种组合
}

// 如果集成层也铺 10 种组合，整套测试会慢十倍，
// 而多抓到的信息是零。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '同一个需求的两层覆盖', body_md = '// 需求：满 300 减 50，且不与会员折扣叠加

// 单元层：验规则本身，几十条用例、毫秒级
@ParameterizedTest
@CsvSource({
    "299,  true,  299",   // 不满额
    "300,  false, 250",   // 刚好满额
    "300,  true,  270",   // 满额但有会员，只打九折
    "1000, false, 950"    // 远超
})
void 满减与会员折扣的优先级(int amount, boolean member, int expected) {
    assertEquals(expected, Pricing.of(amount, member));
}

// 集成层：只验「这个规则真的接到了接口上」，一条就够
@Test
void 下单接口应用了满减规则() {
    var order = postOrder(300, false);
    assertEquals(250, order.total());
    // 不再在这里重复验 299/300/1000 各种组合
}

// 如果集成层也铺 10 种组合，整套测试会慢十倍，
// 而多抓到的信息是零。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '常见误区是「集成测试更真实，所以更可信，多写点总没错」。问题在于成本不是线性的：每条集成测试都要起容器、准备数据、清理现场，数量一多，整套跑一遍从一分钟变成十分钟，然后团队开始「本地不跑、只在 CI 跑」，反馈距离被拉长到几十分钟。这时测试的保护作用已经大打折扣了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '常见误区是「集成测试更真实，所以更可信，多写点总没错」。问题在于成本不是线性的：每条集成测试都要起容器、准备数据、清理现场，数量一多，整套跑一遍从一分钟变成十分钟，然后团队开始「本地不跑、只在 CI 跑」，反馈距离被拉长到几十分钟。这时测试的保护作用已经大打折扣了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '两层测试的合理配比',
       '| 维度 | 单元测试 | 集成测试 |
| --- | --- | --- |
| 覆盖的内容 | 每个分支、每个边界 | 每条链路各一次 |
| 数量 | 多（几十到几百条） | 少（每条链路 1~2 条） |
| 单条耗时 | 毫秒 | 秒 |
| 失败定位速度 | 秒级 | 分钟级 |
| 主要价值 | 保护逻辑 | 保护连接处 |

一个可用的比例参考：同一个业务模块，单元测试条数大约是集成测试的 5~10 倍。比例失衡（集成远多于单元）通常意味着逻辑没被拆出来单独测。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两层测试的合理配比', body_md = '| 维度 | 单元测试 | 集成测试 |
| --- | --- | --- |
| 覆盖的内容 | 每个分支、每个边界 | 每条链路各一次 |
| 数量 | 多（几十到几百条） | 少（每条链路 1~2 条） |
| 单条耗时 | 毫秒 | 秒 |
| 失败定位速度 | 秒级 | 分钟级 |
| 主要价值 | 保护逻辑 | 保护连接处 |

一个可用的比例参考：同一个业务模块，单元测试条数大约是集成测试的 5~10 倍。比例失衡（集成远多于单元）通常意味着逻辑没被拆出来单独测。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '集成测试失败时先怀疑环境',
       '单元测试红，八成是代码错了；集成测试红，先怀疑环境——容器没起来、端口被占、时区不同、数据库版本不对、迁移脚本没跑。养成「先看日志里有没有连接/启动相关异常」的习惯，能省下大量「盯着业务断言找 bug」的时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '集成测试失败时先怀疑环境', body_md = '单元测试红，八成是代码错了；集成测试红，先怀疑环境——容器没起来、端口被占、时区不同、数据库版本不对、迁移脚本没跑。养成「先看日志里有没有连接/启动相关异常」的习惯，能省下大量「盯着业务断言找 bug」的时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-vs-unit') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`@SpringBootTest` 会加载完整上下文——所有 Bean、所有自动配置、所有 Filter。对集成测试来说这很合适，但对「只想验 Controller 的参数绑定」就太重了。切片注解（`@WebMvcTest`、`@DataJpaTest`、`@JsonTest`）只装载相关的那一层，把单条测试从十几秒压到一两秒。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`@SpringBootTest` 会加载完整上下文——所有 Bean、所有自动配置、所有 Filter。对集成测试来说这很合适，但对「只想验 Controller 的参数绑定」就太重了。切片注解（`@WebMvcTest`、`@DataJpaTest`、`@JsonTest`）只装载相关的那一层，把单条测试从十几秒压到一两秒。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三种常用切片',
       '// 只加载 Web 层：Controller、Filter、Converter、Advice
@WebMvcTest(OrderController.class)
class OrderControllerSliceTest {
    @Autowired MockMvc mvc;
    @MockitoBean OrderService service;   // 唯一需要替换的依赖

    @Test
    void 缺少必填字段返回400() throws Exception {
        mvc.perform(post("/api/orders").contentType(APPLICATION_JSON)
                .content("{}"))
           .andExpect(status().isBadRequest())
           .andExpect(jsonPath("$.errors[*].field",
                               hasItem("sku")));
    }
}

// 只加载 JPA 层：Entity、Repository、DataSource
@DataJpaTest
class OrderRepoSliceTest {
    @Autowired OrderRepository repo;
    @Autowired TestEntityManager em;
}

// 只加载 Jackson：序列化映射
@JsonTest
class OrderDtoJsonTest {
    @Autowired JacksonTester<OrderDto> json;
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三种常用切片', body_md = '// 只加载 Web 层：Controller、Filter、Converter、Advice
@WebMvcTest(OrderController.class)
class OrderControllerSliceTest {
    @Autowired MockMvc mvc;
    @MockitoBean OrderService service;   // 唯一需要替换的依赖

    @Test
    void 缺少必填字段返回400() throws Exception {
        mvc.perform(post("/api/orders").contentType(APPLICATION_JSON)
                .content("{}"))
           .andExpect(status().isBadRequest())
           .andExpect(jsonPath("$.errors[*].field",
                               hasItem("sku")));
    }
}

// 只加载 JPA 层：Entity、Repository、DataSource
@DataJpaTest
class OrderRepoSliceTest {
    @Autowired OrderRepository repo;
    @Autowired TestEntityManager em;
}

// 只加载 Jackson：序列化映射
@JsonTest
class OrderDtoJsonTest {
    @Autowired JacksonTester<OrderDto> json;
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '切片测试的取舍很清楚：快，但覆盖的连接处少。`@WebMvcTest` 不会加载真实的 Service 和数据库，所以「Service 抛的异常被 advice 正确转换」这类跨层行为它就验不了。务实做法是用切片覆盖大部分参数组合与错误分支，再用少量 `@SpringBootTest` 覆盖真正的端到端路径。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '切片测试的取舍很清楚：快，但覆盖的连接处少。`@WebMvcTest` 不会加载真实的 Service 和数据库，所以「Service 抛的异常被 advice 正确转换」这类跨层行为它就验不了。务实做法是用切片覆盖大部分参数组合与错误分支，再用少量 `@SpringBootTest` 覆盖真正的端到端路径。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '切片注解一览',
       '| 注解 | 加载什么 | 不加载 | 单条耗时 |
| --- | --- | --- | --- |
| @WebMvcTest | Web 层 + Advice + Converter | Service、Repository | 1~2 秒 |
| @DataJpaTest | JPA + DataSource | Web、Service | 1~3 秒 |
| @JsonTest | Jackson 配置 | 其余全部 | 数百毫秒 |
| @JdbcTest | JdbcTemplate + DataSource | Web、JPA | 1~2 秒 |
| @SpringBootTest | 全部 | 无 | 5~20 秒 |

切片默认会尝试连真实数据库；如果不想，用 `@AutoConfigureTestDatabase` 换成内存库，或者配合 Testcontainers 提供连接。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '切片注解一览', body_md = '| 注解 | 加载什么 | 不加载 | 单条耗时 |
| --- | --- | --- | --- |
| @WebMvcTest | Web 层 + Advice + Converter | Service、Repository | 1~2 秒 |
| @DataJpaTest | JPA + DataSource | Web、Service | 1~3 秒 |
| @JsonTest | Jackson 配置 | 其余全部 | 数百毫秒 |
| @JdbcTest | JdbcTemplate + DataSource | Web、JPA | 1~2 秒 |
| @SpringBootTest | 全部 | 无 | 5~20 秒 |

切片默认会尝试连真实数据库；如果不想，用 `@AutoConfigureTestDatabase` 换成内存库，或者配合 Testcontainers 提供连接。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '切片里忘加 @MockitoBean 会启动失败',
       '`@WebMvcTest` 只装配 Web 相关的 Bean，Controller 依赖的 Service 不在容器里，启动时会报「No qualifying bean」。必须用 `@MockitoBean`（Spring Boot 3.4+，旧版是 `@MockBean`）显式补上。这个报错信息很明确，但第一次遇到容易误以为是配置问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '切片里忘加 @MockitoBean 会启动失败', body_md = '`@WebMvcTest` 只装配 Web 相关的 Bean，Controller 依赖的 Service 不在容器里，启动时会报「No qualifying bean」。必须用 `@MockitoBean`（Spring Boot 3.4+，旧版是 `@MockBean`）显式补上。这个报错信息很明确，但第一次遇到容易误以为是配置问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'slice-annotations') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`@SpringBootTest` 会启动完整的应用上下文：扫描所有 Bean、执行所有自动配置、初始化连接池、跑 Flyway、注册所有 Filter 与监听器。在测试里这是「最真实」的档位，也是「最慢」的档位——单次启动通常 5 到 20 秒，取决于应用规模。关键认知是：这个成本**不是每条测试付一次**，而是**每个不同的上下文配置付一次**。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`@SpringBootTest` 会启动完整的应用上下文：扫描所有 Bean、执行所有自动配置、初始化连接池、跑 Flyway、注册所有 Filter 与监听器。在测试里这是「最真实」的档位，也是「最慢」的档位——单次启动通常 5 到 20 秒，取决于应用规模。关键认知是：这个成本**不是每条测试付一次**，而是**每个不同的上下文配置付一次**。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '利用上下文缓存',
       '// ✅ 所有测试共用同一个配置 → 上下文只启动一次
@SpringBootTest
@ActiveProfiles("test")
class OrderApiIT { }

@SpringBootTest
@ActiveProfiles("test")
class UserApiIT { }
// 上面两个类配置完全相同，Spring TestContext 会复用同一个上下文

// ❌ 每条测试都改一点配置 → 每个组合都重新启动
@SpringBootTest(properties = "app.retry=1")  // 上下文 A
class A { }

@SpringBootTest(properties = "app.retry=2")  // 上下文 B（重新启动）
class B { }

// 加一个 @MockitoBean 也会产生新上下文：
// 缓存键 = 配置 + profile + mock 的 Bean 集合
// 所以「每个类都 mock 一个不同的 Bean」是最烧时间的写法', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '利用上下文缓存', body_md = '// ✅ 所有测试共用同一个配置 → 上下文只启动一次
@SpringBootTest
@ActiveProfiles("test")
class OrderApiIT { }

@SpringBootTest
@ActiveProfiles("test")
class UserApiIT { }
// 上面两个类配置完全相同，Spring TestContext 会复用同一个上下文

// ❌ 每条测试都改一点配置 → 每个组合都重新启动
@SpringBootTest(properties = "app.retry=1")  // 上下文 A
class A { }

@SpringBootTest(properties = "app.retry=2")  // 上下文 B（重新启动）
class B { }

// 加一个 @MockitoBean 也会产生新上下文：
// 缓存键 = 配置 + profile + mock 的 Bean 集合
// 所以「每个类都 mock 一个不同的 Bean」是最烧时间的写法'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '上下文缓存的键由「配置属性 + 激活的 profile + 自定义的 Bean」共同决定。这解释了一个常见现象：单独跑某个测试类很快，全量跑却慢得离谱——因为不同类的 `@MockitoBean` 组合不同，每个组合都要重新启动一次。解决方向是收敛配置：同一批集成测试用同一套 profile、同一组 mock。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '上下文缓存的键由「配置属性 + 激活的 profile + 自定义的 Bean」共同决定。这解释了一个常见现象：单独跑某个测试类很快，全量跑却慢得离谱——因为不同类的 `@MockitoBean` 组合不同，每个组合都要重新启动一次。解决方向是收敛配置：同一批集成测试用同一套 profile、同一组 mock。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '影响启动成本的因素',
       '| 因素 | 影响 | 优化方向 |
| --- | --- | --- |
| 上下文配置差异 | 每个差异多一次启动 | 收敛 profile 与 properties |
| @MockitoBean 组合 | 每个组合多一次启动 | 同类测试用同一组 mock |
| 连接池初始化 | 每次启动建连 | 减小初始连接数 |
| Flyway 迁移 | 每次启动跑一遍 | 测试库预先迁移，或复用容器 |
| 组件扫描范围 | 扫描越宽越慢 | 用切片缩小范围 |

Flyway 那条在空库上尤其明显：几十个迁移脚本跑一遍可能要几秒。配合 Testcontainers 的 `withReuse(true)`，本地可以把这段成本摊薄。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '影响启动成本的因素', body_md = '| 因素 | 影响 | 优化方向 |
| --- | --- | --- |
| 上下文配置差异 | 每个差异多一次启动 | 收敛 profile 与 properties |
| @MockitoBean 组合 | 每个组合多一次启动 | 同类测试用同一组 mock |
| 连接池初始化 | 每次启动建连 | 减小初始连接数 |
| Flyway 迁移 | 每次启动跑一遍 | 测试库预先迁移，或复用容器 |
| 组件扫描范围 | 扫描越宽越慢 | 用切片缩小范围 |

Flyway 那条在空库上尤其明显：几十个迁移脚本跑一遍可能要几秒。配合 Testcontainers 的 `withReuse(true)`，本地可以把这段成本摊薄。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '用 @DirtiesContext 要谨慎',
       '`@DirtiesContext` 会在测试后销毁上下文，下一个测试重新启动。它解决的是「测试之间污染了单例 Bean」的问题，但代价极高——一个类上加一次，整套测试可能多花几十秒。优先找出污染的根源（通常是静态状态或缓存），而不是用这个注解掩盖。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用 @DirtiesContext 要谨慎', body_md = '`@DirtiesContext` 会在测试后销毁上下文，下一个测试重新启动。它解决的是「测试之间污染了单例 Bean」的问题，但代价极高——一个类上加一次，整套测试可能多花几十秒。优先找出污染的根源（通常是静态状态或缓存），而不是用这个注解掩盖。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'springboottest-scope') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '集成测试里有时需要把某个真实 Bean 换成替身——比如支付网关在测试环境不可用，或者要模拟一个必然超时的外部服务。Spring Boot 提供了三种做法：`@MockitoBean` 按类型替换、`@TestConfiguration` 提供测试专用 Bean、以及 `@Primary` 标记一个测试实现的优先级。三者适用场景不同。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '集成测试里有时需要把某个真实 Bean 换成替身——比如支付网关在测试环境不可用，或者要模拟一个必然超时的外部服务。Spring Boot 提供了三种做法：`@MockitoBean` 按类型替换、`@TestConfiguration` 提供测试专用 Bean、以及 `@Primary` 标记一个测试实现的优先级。三者适用场景不同。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三种替换方式',
       '// 1. @MockitoBean：最常用，按类型替换容器里的 Bean
@SpringBootTest
class PaymentIT {
    @MockitoBean PaymentGateway gateway;

    @Test
    void 网关超时时订单保持待支付() {
        when(gateway.charge(any()))
            .thenThrow(new GatewayTimeoutException("timeout"));
        // ...
    }
}

// 2. @TestConfiguration：提供一个「假实现」而不是 mock
@TestConfiguration
class FakePaymentConfig {
    @Bean
    @Primary
    PaymentGateway fakeGateway() {
        return charge -> ChargeResult.ok("fake-tx-" + charge.id());
    }
}

// 3. 用 @TestConfiguration 注入的更彻底的方式：
//    让测试自己组装被测对象，不走容器
// （这已经不算集成测试了，属于单元测试的手工装配）

// 注意 @TestConfiguration 里的类不会被主应用的组件扫描拾取，
// 必须通过 @Import 或作为 @SpringBootTest 的内部类才有用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三种替换方式', body_md = '// 1. @MockitoBean：最常用，按类型替换容器里的 Bean
@SpringBootTest
class PaymentIT {
    @MockitoBean PaymentGateway gateway;

    @Test
    void 网关超时时订单保持待支付() {
        when(gateway.charge(any()))
            .thenThrow(new GatewayTimeoutException("timeout"));
        // ...
    }
}

// 2. @TestConfiguration：提供一个「假实现」而不是 mock
@TestConfiguration
class FakePaymentConfig {
    @Bean
    @Primary
    PaymentGateway fakeGateway() {
        return charge -> ChargeResult.ok("fake-tx-" + charge.id());
    }
}

// 3. 用 @TestConfiguration 注入的更彻底的方式：
//    让测试自己组装被测对象，不走容器
// （这已经不算集成测试了，属于单元测试的手工装配）

// 注意 @TestConfiguration 里的类不会被主应用的组件扫描拾取，
// 必须通过 @Import 或作为 @SpringBootTest 的内部类才有用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '选择逻辑：只需要「控制返回值」用 `@MockitoBean`；需要一个「行为可预测但能真实跑」的替身用 `@TestConfiguration` + Fake。后者更适合集成测试，因为它保留了「调用真的发生」这一层真实性，而 mock 只能验证「调用发生了」，不能验证「调用之后会发生什么」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '选择逻辑：只需要「控制返回值」用 `@MockitoBean`；需要一个「行为可预测但能真实跑」的替身用 `@TestConfiguration` + Fake。后者更适合集成测试，因为它保留了「调用真的发生」这一层真实性，而 mock 只能验证「调用发生了」，不能验证「调用之后会发生什么」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三种替换方式的差别',
       '| 方式 | 替换粒度 | 是否影响上下文缓存 | 适用 |
| --- | --- | --- | --- |
| @MockitoBean | 按类型，全局替换 | 是（mock 集合变了） | 模拟异常、控制返回 |
| @TestConfiguration + @Primary | 按类型，提供真实实现 | 是 | 需要一个能跑的假服务 |
| 手工 new 被测对象 | 不涉及容器 | 否 | 其实是单元测试 |

注意第一列和第二列都会让上下文缓存失效——所以同类测试应尽量共用同一组替换，而不是每个类各写一套。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种替换方式的差别', body_md = '| 方式 | 替换粒度 | 是否影响上下文缓存 | 适用 |
| --- | --- | --- | --- |
| @MockitoBean | 按类型，全局替换 | 是（mock 集合变了） | 模拟异常、控制返回 |
| @TestConfiguration + @Primary | 按类型，提供真实实现 | 是 | 需要一个能跑的假服务 |
| 手工 new 被测对象 | 不涉及容器 | 否 | 其实是单元测试 |

注意第一列和第二列都会让上下文缓存失效——所以同类测试应尽量共用同一组替换，而不是每个类各写一套。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要替换掉被测对象本身',
       '集成测试的价值在于「真实对象真的跑起来」。如果 `@MockitoBean OrderService service`，那这个测试就退化成了单元测试，只是启动了一个昂贵的容器来跑它。替换的应该是「外部边界」——支付网关、短信服务、对象存储，而不是你自己要验的那层逻辑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要替换掉被测对象本身', body_md = '集成测试的价值在于「真实对象真的跑起来」。如果 `@MockitoBean OrderService service`，那这个测试就退化成了单元测试，只是启动了一个昂贵的容器来跑它。替换的应该是「外部边界」——支付网关、短信服务、对象存储，而不是你自己要验的那层逻辑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-double-bean') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Testcontainers 用 Docker 起一个和线上同版本的数据库，测试结束后自动销毁。它解决的是 H2 兼容模式的老问题：方言差异导致「测试过、线上语法错」，或者索引与执行计划完全不同导致「测试快、线上一分钟」。成本是首次启动要拉镜像，之后靠容器复用可以压到几秒。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Testcontainers 用 Docker 起一个和线上同版本的数据库，测试结束后自动销毁。它解决的是 H2 兼容模式的老问题：方言差异导致「测试过、线上语法错」，或者索引与执行计划完全不同导致「测试快、线上一分钟」。成本是首次启动要拉镜像，之后靠容器复用可以压到几秒。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一份可直接跑的配置',
       '@SpringBootTest
@Testcontainers
class OrderRepoIT {

    // static：整个类共用一个容器，不是每条测试起一个
    @Container
    static final MySQLContainer<?> MYSQL =
        new MySQLContainer<>("mysql:8.0.36")
            .withDatabaseName("codepath")
            .withUsername("test")
            .withPassword("test")
            .withReuse(true);     // 本地复用，需开配置文件

    @DynamicPropertySource
    static void datasource(DynamicPropertyRegistry r) {
        r.add("spring.datasource.url", MYSQL::getJdbcUrl);
        r.add("spring.datasource.username", MYSQL::getUsername);
        r.add("spring.datasource.password", MYSQL::getPassword);
        r.add("spring.flyway.enabled", () -> "true");
    }

    @Test
    void 唯一索引冲突抛出指定异常() { /* ... */ }
}

// 本地复用：~/.testcontainers.properties 里加
// testcontainers.reuse.enable=true', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一份可直接跑的配置', body_md = '@SpringBootTest
@Testcontainers
class OrderRepoIT {

    // static：整个类共用一个容器，不是每条测试起一个
    @Container
    static final MySQLContainer<?> MYSQL =
        new MySQLContainer<>("mysql:8.0.36")
            .withDatabaseName("codepath")
            .withUsername("test")
            .withPassword("test")
            .withReuse(true);     // 本地复用，需开配置文件

    @DynamicPropertySource
    static void datasource(DynamicPropertyRegistry r) {
        r.add("spring.datasource.url", MYSQL::getJdbcUrl);
        r.add("spring.datasource.username", MYSQL::getUsername);
        r.add("spring.datasource.password", MYSQL::getPassword);
        r.add("spring.flyway.enabled", () -> "true");
    }

    @Test
    void 唯一索引冲突抛出指定异常() { /* ... */ }
}

// 本地复用：~/.testcontainers.properties 里加
// testcontainers.reuse.enable=true'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`@Container` 加在静态字段上是关键：它让整个测试类共用一个容器实例。如果写成实例字段，每条测试方法都会起一个新容器，一个类十条测试就是十次启动——这几乎是 Testcontainers 被弃用的头号原因。另外容器启动很慢时，把多个测试类合并到同一个抽象基类里共享容器也是常见做法。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`@Container` 加在静态字段上是关键：它让整个测试类共用一个容器实例。如果写成实例字段，每条测试方法都会起一个新容器，一个类十条测试就是十次启动——这几乎是 Testcontainers 被弃用的头号原因。另外容器启动很慢时，把多个测试类合并到同一个抽象基类里共享容器也是常见做法。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'Testcontainers 的成本结构',
       '| 环节 | 首次 | 复用后 |
| --- | --- | --- |
| 拉取镜像 | 10~60 秒 | 0 |
| 容器启动 | 5~20 秒 | 5~20 秒 |
| 数据库初始化（迁移） | 1~5 秒 | 1~5 秒 |
| 每条测试 | 毫秒（共用容器） | 毫秒 |

关键结论：成本在「类」这一级，不在「方法」这一级。所以一个类里多写几条测试几乎不增加总耗时，而多开几个类会明显变慢。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'Testcontainers 的成本结构', body_md = '| 环节 | 首次 | 复用后 |
| --- | --- | --- |
| 拉取镜像 | 10~60 秒 | 0 |
| 容器启动 | 5~20 秒 | 5~20 秒 |
| 数据库初始化（迁移） | 1~5 秒 | 1~5 秒 |
| 每条测试 | 毫秒（共用容器） | 毫秒 |

关键结论：成本在「类」这一级，不在「方法」这一级。所以一个类里多写几条测试几乎不增加总耗时，而多开几个类会明显变慢。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'CI 上要预拉镜像',
       'CI 环境每次都从零拉镜像，如果基础镜像几百 MB，整套测试可能多花一两分钟。常见做法是在流水线里加一步「提前 pull 测试用镜像」，或者用 Docker 层缓存（GitHub Actions 的 `actions/cache` 配合 buildx）。这属于「一次性配置，长期收益」的事。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'CI 上要预拉镜像', body_md = 'CI 环境每次都从零拉镜像，如果基础镜像几百 MB，整套测试可能多花一两分钟。常见做法是在流水线里加一步「提前 pull 测试用镜像」，或者用 Docker 层缓存（GitHub Actions 的 `actions/cache` 配合 buildx）。这属于「一次性配置，长期收益」的事。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'testcontainers-setup') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '迁移脚本（Flyway / Liquibase）在测试里默认会被执行，这既是好事也是坑。好的是：测试用的库结构和生产一致，不会出现「本地表缺一列」。坑的是：如果某个迁移写错了，所有集成测试都会一起红，而且报错信息往往指向「表不存在」而不是「迁移失败」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '迁移脚本（Flyway / Liquibase）在测试里默认会被执行，这既是好事也是坑。好的是：测试用的库结构和生产一致，不会出现「本地表缺一列」。坑的是：如果某个迁移写错了，所有集成测试都会一起红，而且报错信息往往指向「表不存在」而不是「迁移失败」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '迁移相关的三种测试',
       '// 1. 验证「从空库能一路迁移到最新」（最容易漏的一条）
@Test
void 空库可以迁移到最新版本() {
    var flyway = Flyway.configure()
        .dataSource(URL, USER, PASS)
        .locations("classpath:db/migration")
        .load();

    var result = flyway.migrate();
    assertTrue(result.migrationsExecuted > 0);
    flyway.validate();   // 校验和一致
}

// 2. 验证「新迁移在已有数据上能跑」（最难的一条）
//    先迁到 v50，插入旧格式数据，再迁到最新，断言数据被正确转换

// 3. 验证「重复执行不炸」（幂等性）
@Test
void 重复执行迁移脚本不报错() {
    runScript("V70__seed_junit_outline.sql");
    runScript("V70__seed_junit_outline.sql");   // 第二遍
    assertEquals(100, countBlocks("junit-basics"));  // 数量不变
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '迁移相关的三种测试', body_md = '// 1. 验证「从空库能一路迁移到最新」（最容易漏的一条）
@Test
void 空库可以迁移到最新版本() {
    var flyway = Flyway.configure()
        .dataSource(URL, USER, PASS)
        .locations("classpath:db/migration")
        .load();

    var result = flyway.migrate();
    assertTrue(result.migrationsExecuted > 0);
    flyway.validate();   // 校验和一致
}

// 2. 验证「新迁移在已有数据上能跑」（最难的一条）
//    先迁到 v50，插入旧格式数据，再迁到最新，断言数据被正确转换

// 3. 验证「重复执行不炸」（幂等性）
@Test
void 重复执行迁移脚本不报错() {
    runScript("V70__seed_junit_outline.sql");
    runScript("V70__seed_junit_outline.sql");   // 第二遍
    assertEquals(100, countBlocks("junit-basics"));  // 数量不变
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '第二条最容易被忽略，也最容易在真实发布时出问题：开发环境是空库，一路迁移没问题；生产库有三年历史数据，新加的 `NOT NULL` 列没有默认值，迁移直接失败。用一个「迁到旧版本 → 灌入代表性旧数据 → 迁到最新」的测试，能在发布前就发现这类问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '第二条最容易被忽略，也最容易在真实发布时出问题：开发环境是空库，一路迁移没问题；生产库有三年历史数据，新加的 `NOT NULL` 列没有默认值，迁移直接失败。用一个「迁到旧版本 → 灌入代表性旧数据 → 迁到最新」的测试，能在发布前就发现这类问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '迁移测试的三条底线',
       '| 检查 | 能防住什么 | 成本 |
| --- | --- | --- |
| 空库迁移到最新 | 脚本语法错、顺序错 | 低 |
| 旧数据 + 新迁移 | NOT NULL 无默认值、类型不兼容 | 中 |
| 重复执行 | 幂等性问题 | 低 |
| 校验和一致 | 脚本被改过 | 极低 |

第三条在项目自己写幂等脚本时特别有价值：改了已有脚本的内容，Flyway 会报校验和不一致；但如果脚本是手工重跑数据的，重复执行不炸就是硬要求。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '迁移测试的三条底线', body_md = '| 检查 | 能防住什么 | 成本 |
| --- | --- | --- |
| 空库迁移到最新 | 脚本语法错、顺序错 | 低 |
| 旧数据 + 新迁移 | NOT NULL 无默认值、类型不兼容 | 中 |
| 重复执行 | 幂等性问题 | 低 |
| 校验和一致 | 脚本被改过 | 极低 |

第三条在项目自己写幂等脚本时特别有价值：改了已有脚本的内容，Flyway 会报校验和不一致；但如果脚本是手工重跑数据的，重复执行不炸就是硬要求。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '测试库里不要用 clean 后再 migrate',
       '`flyway.clean()` 会删掉所有表，看起来能保证干净，但它让「迁移能否在已有数据上跑」这个问题永远暴露不出来。而且 clean 在某些配置下会被禁用（生产保护）。更稳的做法是每个测试类用独立 schema，或者用 Testcontainers 起全新实例。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '测试库里不要用 clean 后再 migrate', body_md = '`flyway.clean()` 会删掉所有表，看起来能保证干净，但它让「迁移能否在已有数据上跑」这个问题永远暴露不出来。而且 clean 在某些配置下会被禁用（生产保护）。更稳的做法是每个测试类用独立 schema，或者用 Testcontainers 起全新实例。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-migration-test') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '事务行为几乎无法用单元测试验证——它依赖数据库实现、依赖隔离级别、依赖连接的真实使用方式。所以「扣库存与扣款必须同时成功」这类要求，只能在集成测试里验。但测试事务有个固有矛盾：测试本身往往包在一个事务里（为了自动回滚），这会把被测事务的边界抹掉。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '事务行为几乎无法用单元测试验证——它依赖数据库实现、依赖隔离级别、依赖连接的真实使用方式。所以「扣库存与扣款必须同时成功」这类要求，只能在集成测试里验。但测试事务有个固有矛盾：测试本身往往包在一个事务里（为了自动回滚），这会把被测事务的边界抹掉。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '验证回滚：去掉测试事务',
       '// ❌ 外层有事务，内层的回滚被「吸收」了
@SpringBootTest
@Transactional
class PaymentIT {
    @Test
    void 扣款失败时库存也回滚() {
        assertThrows(PaymentFailed.class, () -> service.place(order()));
        // 这里查到的可能是「未回滚」的假象，
        // 因为整个测试都在一个事务里，看到的是未提交视图
    }
}

// ✅ 真的验证回滚：不用测试事务，自己清理
@SpringBootTest
@Transactional(propagation = NOT_SUPPORTED)   // 或干脆不加
class PaymentRollbackIT {

    @Autowired JdbcTemplate jdbc;

    @AfterEach
    void 清理() {
        jdbc.execute("TRUNCATE TABLE stock");
        jdbc.execute("TRUNCATE TABLE payment");
    }

    @Test
    void 扣款失败时库存回滚() {
        seedStock("A-1", 10);
        assertThrows(PaymentFailed.class, () -> service.place(order("A-1", 2)));
        assertEquals(10, stockOf("A-1"));   // 真的没扣
    }
}

// TRUNCATE 顺序：先子表后父表，否则外键拒绝。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '验证回滚：去掉测试事务', body_md = '// ❌ 外层有事务，内层的回滚被「吸收」了
@SpringBootTest
@Transactional
class PaymentIT {
    @Test
    void 扣款失败时库存也回滚() {
        assertThrows(PaymentFailed.class, () -> service.place(order()));
        // 这里查到的可能是「未回滚」的假象，
        // 因为整个测试都在一个事务里，看到的是未提交视图
    }
}

// ✅ 真的验证回滚：不用测试事务，自己清理
@SpringBootTest
@Transactional(propagation = NOT_SUPPORTED)   // 或干脆不加
class PaymentRollbackIT {

    @Autowired JdbcTemplate jdbc;

    @AfterEach
    void 清理() {
        jdbc.execute("TRUNCATE TABLE stock");
        jdbc.execute("TRUNCATE TABLE payment");
    }

    @Test
    void 扣款失败时库存回滚() {
        seedStock("A-1", 10);
        assertThrows(PaymentFailed.class, () -> service.place(order("A-1", 2)));
        assertEquals(10, stockOf("A-1"));   // 真的没扣
    }
}

// TRUNCATE 顺序：先子表后父表，否则外键拒绝。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '隔离级别更难测，因为它需要两个并发连接才能观察到差异。典型场景是「可重复读下，同一事务内两次读到相同值」——单线程测试永远看不到这个问题。要验证就得真的开两个线程、两个连接，并且用 `CountDownLatch` 精确控制执行顺序，否则测试会变成随机失败的定时炸弹。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '隔离级别更难测，因为它需要两个并发连接才能观察到差异。典型场景是「可重复读下，同一事务内两次读到相同值」——单线程测试永远看不到这个问题。要验证就得真的开两个线程、两个连接，并且用 `CountDownLatch` 精确控制执行顺序，否则测试会变成随机失败的定时炸弹。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '事务测试的坑',
       '| 想验证的东西 | 常见错误做法 | 正确做法 |
| --- | --- | --- |
| 异常时回滚 | 测试方法加 @Transactional | 去掉测试事务，手动清理 |
| REQUIRES_NEW 独立提交 | 同上，外层吸收了 | 同上 |
| 唯一约束冲突 | 事务未提交，约束未检查 | 用 @Commit 或非事务 |
| 隔离级别 | 单线程测试 | 双线程 + 双连接 + Latch |
| 死锁 | 顺序不确定 | 显式控制加锁顺序 |

第三行在 H2 与 MySQL 上表现不同，这也是「同一个测试两个数据库结果不一样」的经典来源。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '事务测试的坑', body_md = '| 想验证的东西 | 常见错误做法 | 正确做法 |
| --- | --- | --- |
| 异常时回滚 | 测试方法加 @Transactional | 去掉测试事务，手动清理 |
| REQUIRES_NEW 独立提交 | 同上，外层吸收了 | 同上 |
| 唯一约束冲突 | 事务未提交，约束未检查 | 用 @Commit 或非事务 |
| 隔离级别 | 单线程测试 | 双线程 + 双连接 + Latch |
| 死锁 | 顺序不确定 | 显式控制加锁顺序 |

第三行在 H2 与 MySQL 上表现不同，这也是「同一个测试两个数据库结果不一样」的经典来源。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '清理要用 TRUNCATE 而不是 DELETE',
       '`DELETE FROM t` 会逐行删除、触发触发器、留下大量 undo 日志，在数据量稍大时明显变慢。`TRUNCATE` 是 DDL 级操作，瞬间完成且重置自增计数。代价是不能带 WHERE、不能回滚——但在测试清理场景里这两点都不需要。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '清理要用 TRUNCATE 而不是 DELETE', body_md = '`DELETE FROM t` 会逐行删除、触发触发器、留下大量 undo 日志，在数据量稍大时明显变慢。`TRUNCATE` 是 DDL 级操作，瞬间完成且重置自增计数。代价是不能带 WHERE、不能回滚——但在测试清理场景里这两点都不需要。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'db-transaction-test') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'MockMvc 不启动真实服务器，直接把请求交给 DispatcherServlet，所以它跳过了网络层（连接建立、超时、编码协商），但保留了 Web 层的大部分机制：路由、参数绑定、校验、过滤器、消息转换、异常处理。理解「跳过什么、保留什么」，才知道哪些断言是有效的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'MockMvc 不启动真实服务器，直接把请求交给 DispatcherServlet，所以它跳过了网络层（连接建立、超时、编码协商），但保留了 Web 层的大部分机制：路由、参数绑定、校验、过滤器、消息转换、异常处理。理解「跳过什么、保留什么」，才知道哪些断言是有效的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一次覆盖四类断言的请求',
       '@WebMvcTest(OrderController.class)
class OrderControllerTest {

    @Autowired MockMvc mvc;
    @MockitoBean OrderService service;

    @Test
    void 创建订单_return完整契约() throws Exception {
        when(service.place(any())).thenReturn(
            new Order("o-1", 2, new BigDecimal("199.00")));

        mvc.perform(post("/api/orders")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""{"sku":"A-1","qty":2}"""))
           // 1. 状态码
           .andExpect(status().isCreated())
           // 2. 响应体结构（字段名、类型、值）
           .andExpect(jsonPath("$.id").value("o-1"))
           .andExpect(jsonPath("$.total").value(199.00))
           // 3. 响应头
           .andExpect(header().exists("Location"))
           // 4. 副作用（Service 被怎么调用）
           .andExpect(result -> verify(service)
               .place(argThat(c -> c.qty() == 2)));
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一次覆盖四类断言的请求', body_md = '@WebMvcTest(OrderController.class)
class OrderControllerTest {

    @Autowired MockMvc mvc;
    @MockitoBean OrderService service;

    @Test
    void 创建订单_return完整契约() throws Exception {
        when(service.place(any())).thenReturn(
            new Order("o-1", 2, new BigDecimal("199.00")));

        mvc.perform(post("/api/orders")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""{"sku":"A-1","qty":2}"""))
           // 1. 状态码
           .andExpect(status().isCreated())
           // 2. 响应体结构（字段名、类型、值）
           .andExpect(jsonPath("$.id").value("o-1"))
           .andExpect(jsonPath("$.total").value(199.00))
           // 3. 响应头
           .andExpect(header().exists("Location"))
           // 4. 副作用（Service 被怎么调用）
           .andExpect(result -> verify(service)
               .place(argThat(c -> c.qty() == 2)));
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`jsonPath` 是 MockMvc 里最有价值的断言工具：它按 JSON 路径取值，能精确指出「哪个字段不对」，而不是笼统地报「响应体不匹配」。配套的 `jsonPath("$.items[*].name").value(hasItem("A"))` 还能对数组做集合断言。写接口测试时，优先用 `jsonPath` 而不是把整个响应体当字符串比。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`jsonPath` 是 MockMvc 里最有价值的断言工具：它按 JSON 路径取值，能精确指出「哪个字段不对」，而不是笼统地报「响应体不匹配」。配套的 `jsonPath("$.items[*].name").value(hasItem("A"))` 还能对数组做集合断言。写接口测试时，优先用 `jsonPath` 而不是把整个响应体当字符串比。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'MockMvc 覆盖与不覆盖',
       '| 机制 | 覆盖 | 说明 |
| --- | --- | --- |
| 路由与路径变量 | 是 | 真实走 HandlerMapping |
| 参数绑定与校验 | 是 | @Valid、@RequestParam 都生效 |
| 消息转换（序列化） | 是 | 用它配置的 ObjectMapper |
| 过滤器 / 拦截器 | 是（若注册） | @WebMvcTest 会装配 Web 相关 Bean |
| 连接超时 / 网络编码 | 否 | 没走真实网络 |
| 真实数据库 | 否 | Service 被 mock 掉了 |

第五行是硬伤：想验超时、验大请求体被拒，就必须用 `RANDOM_PORT` 起真容器。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'MockMvc 覆盖与不覆盖', body_md = '| 机制 | 覆盖 | 说明 |
| --- | --- | --- |
| 路由与路径变量 | 是 | 真实走 HandlerMapping |
| 参数绑定与校验 | 是 | @Valid、@RequestParam 都生效 |
| 消息转换（序列化） | 是 | 用它配置的 ObjectMapper |
| 过滤器 / 拦截器 | 是（若注册） | @WebMvcTest 会装配 Web 相关 Bean |
| 连接超时 / 网络编码 | 否 | 没走真实网络 |
| 真实数据库 | 否 | Service 被 mock 掉了 |

第五行是硬伤：想验超时、验大请求体被拒，就必须用 `RANDOM_PORT` 起真容器。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别把整个 JSON 当字符串比对',
       '`content().json("{...}")` 看起来很直接，但字段顺序、空格、多余字段都会让它变脆。`jsonPath("$.id").value("o-1")` 只锁定你关心的那一个值，响应加了新字段也不会红。接口测试应该锁定契约中「必须存在且值确定」的部分，而不是整个快照。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别把整个 JSON 当字符串比对', body_md = '`content().json("{...}")` 看起来很直接，但字段顺序、空格、多余字段都会让它变脆。`jsonPath("$.id").value("o-1")` 只锁定你关心的那一个值，响应加了新字段也不会红。接口测试应该锁定契约中「必须存在且值确定」的部分，而不是整个快照。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'mockmvc-test') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '接口的形状指：字段名、类型、是否可空、错误响应的结构、分页的包装格式。这些是前后端之间真正的契约，一旦变动就是破坏性变更。很多团队只在文档里写，但文档会过期；把形状写成断言，改动时就会红，这才是有效的约束。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '接口的形状指：字段名、类型、是否可空、错误响应的结构、分页的包装格式。这些是前后端之间真正的契约，一旦变动就是破坏性变更。很多团队只在文档里写，但文档会过期；把形状写成断言，改动时就会红，这才是有效的约束。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '锁定形状而不锁定值',
       '@Test
void 错误响应结构固定() throws Exception {
    mvc.perform(post("/api/orders").contentType(JSON).content("{}"))
       .andExpect(status().isBadRequest())
       // 顶层必须有 code / message / errors 三个字段
       .andExpect(jsonPath("$.code").isString())
       .andExpect(jsonPath("$.message").isString())
       .andExpect(jsonPath("$.errors").isArray())
       // errors 里每一项必须有 field 与 message
       .andExpect(jsonPath("$.errors[0].field").isString())
       .andExpect(jsonPath("$.errors[0].message").isString());
}

// 也能断言「不该出现的字段」：
@Test
void 响应不泄露内部字段() throws Exception {
    mvc.perform(get("/api/users/u-1"))
       .andExpect(jsonPath("$.password").doesNotExist())
       .andExpect(jsonPath("$.internalNote").doesNotExist())
       .andExpect(jsonPath("$.deletedAt").doesNotExist());
    // 这条测试防的是「给实体加了字段就自动暴露」
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '锁定形状而不锁定值', body_md = '@Test
void 错误响应结构固定() throws Exception {
    mvc.perform(post("/api/orders").contentType(JSON).content("{}"))
       .andExpect(status().isBadRequest())
       // 顶层必须有 code / message / errors 三个字段
       .andExpect(jsonPath("$.code").isString())
       .andExpect(jsonPath("$.message").isString())
       .andExpect(jsonPath("$.errors").isArray())
       // errors 里每一项必须有 field 与 message
       .andExpect(jsonPath("$.errors[0].field").isString())
       .andExpect(jsonPath("$.errors[0].message").isString());
}

// 也能断言「不该出现的字段」：
@Test
void 响应不泄露内部字段() throws Exception {
    mvc.perform(get("/api/users/u-1"))
       .andExpect(jsonPath("$.password").doesNotExist())
       .andExpect(jsonPath("$.internalNote").doesNotExist())
       .andExpect(jsonPath("$.deletedAt").doesNotExist());
    // 这条测试防的是「给实体加了字段就自动暴露」
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '「不泄露内部字段」这条断言的价值被严重低估。用实体直接当响应体（`return user;`）时，后来给实体加一个 `internalNote` 或 `passwordHash` 字段，接口就会自动多返回一列——没人会发现，直到安全审计。一条 `doesNotExist` 断言就能把这个风险钉死。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「不泄露内部字段」这条断言的价值被严重低估。用实体直接当响应体（`return user;`）时，后来给实体加一个 `internalNote` 或 `passwordHash` 字段，接口就会自动多返回一列——没人会发现，直到安全审计。一条 `doesNotExist` 断言就能把这个风险钉死。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '值得写进断言的形状',
       '| 形状 | 断言写法 | 防住什么 |
| --- | --- | --- |
| 字段存在 | jsonPath("$.id").exists() | 改名导致前端拿到 null |
| 字段类型 | jsonPath("$.total").isNumber() | 精度变化、字符串化 |
| 错误结构 | $.code / $.message / $.errors | 前后端错误处理对不上 |
| 分页包装 | $.items / $.total / $.page | 分页参数语义漂移 |
| 不该出现的字段 | doesNotExist() | 内部字段泄露 |
| 空值表示 | isNull() 而非不存在 | 前端 undefined 与 null 混淆 |

最后一行是真实的坑：字段缺失时前端拿到 `undefined`，字段为 null 时拿到 `null`，两者的判空逻辑往往不一样。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '值得写进断言的形状', body_md = '| 形状 | 断言写法 | 防住什么 |
| --- | --- | --- |
| 字段存在 | jsonPath("$.id").exists() | 改名导致前端拿到 null |
| 字段类型 | jsonPath("$.total").isNumber() | 精度变化、字符串化 |
| 错误结构 | $.code / $.message / $.errors | 前后端错误处理对不上 |
| 分页包装 | $.items / $.total / $.page | 分页参数语义漂移 |
| 不该出现的字段 | doesNotExist() | 内部字段泄露 |
| 空值表示 | isNull() 而非不存在 | 前端 undefined 与 null 混淆 |

最后一行是真实的坑：字段缺失时前端拿到 `undefined`，字段为 null 时拿到 `null`，两者的判空逻辑往往不一样。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '用 DTO 而不是实体做响应',
       '「不泄露字段」最彻底的解法不是加断言，而是让接口返回专用 DTO。实体加了字段不会自动出现在响应里，因为 DTO 里根本没有那个字段——编译期就挡住了。断言只是兜底，结构上解决才是正解。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用 DTO 而不是实体做响应', body_md = '「不泄露字段」最彻底的解法不是加断言，而是让接口返回专用 DTO。实体加了字段不会自动出现在响应里，因为 DTO 里根本没有那个字段——编译期就挡住了。断言只是兜底，结构上解决才是正解。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'api-contract-shape') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'WebTestClient 是 Spring 5 之后提供的测试客户端，既能绑定到 MockMvc（不起端口），也能绑定到真实运行的服务（`RANDOM_PORT`）。它的 API 是流式的，且对响应式（WebFlux）友好。选它的理由通常不是「更好用」，而是「需要真实端口」或「项目是响应式的」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'WebTestClient 是 Spring 5 之后提供的测试客户端，既能绑定到 MockMvc（不起端口），也能绑定到真实运行的服务（`RANDOM_PORT`）。它的 API 是流式的，且对响应式（WebFlux）友好。选它的理由通常不是「更好用」，而是「需要真实端口」或「项目是响应式的」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '绑定真实端口：能测到网络层',
       '@SpringBootTest(webEnvironment = RANDOM_PORT)
class OrderApiIT {

    @Autowired WebTestClient client;

    @Test
    void 大请求体被拒() {
        client.post().uri("/api/orders")
              .contentType(MediaType.APPLICATION_JSON)
              .bodyValue(hugeJson(2 * 1024 * 1024))   // 2MB
              .exchange()
              .expectStatus().isEqualTo(413);
        // 这个断言必须在真实端口上才有效：
        // 请求体大小限制是 Tomcat 的连接器配置，MockMvc 不经过它
    }

    @Test
    void 响应式流逐个返回() {
        client.get().uri("/api/orders/stream")
              .accept(MediaType.TEXT_EVENT_STREAM)
              .exchange()
              .expectStatus().isOk()
              .returnResult(OrderDto.class)
              .getResponseBody()
              .take(3)                     // 只取前三条就断开
              .collectList()
              .block();
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '绑定真实端口：能测到网络层', body_md = '@SpringBootTest(webEnvironment = RANDOM_PORT)
class OrderApiIT {

    @Autowired WebTestClient client;

    @Test
    void 大请求体被拒() {
        client.post().uri("/api/orders")
              .contentType(MediaType.APPLICATION_JSON)
              .bodyValue(hugeJson(2 * 1024 * 1024))   // 2MB
              .exchange()
              .expectStatus().isEqualTo(413);
        // 这个断言必须在真实端口上才有效：
        // 请求体大小限制是 Tomcat 的连接器配置，MockMvc 不经过它
    }

    @Test
    void 响应式流逐个返回() {
        client.get().uri("/api/orders/stream")
              .accept(MediaType.TEXT_EVENT_STREAM)
              .exchange()
              .expectStatus().isOk()
              .returnResult(OrderDto.class)
              .getResponseBody()
              .take(3)                     // 只取前三条就断开
              .collectList()
              .block();
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`RANDOM_PORT` 带来的真实性和代价是一体的：请求真的走了 TCP，所以连接超时、请求体限制、内容协商、gzip 压缩、HTTP/2 这些都能验；但同时每条测试要等一次网络往返，几十条下来就是可观的时间。所以常见做法是「大部分接口测试用 MockMvc，关键路径用真实端口验一遍」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`RANDOM_PORT` 带来的真实性和代价是一体的：请求真的走了 TCP，所以连接超时、请求体限制、内容协商、gzip 压缩、HTTP/2 这些都能验；但同时每条测试要等一次网络往返，几十条下来就是可观的时间。所以常见做法是「大部分接口测试用 MockMvc，关键路径用真实端口验一遍」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'MockMvc 与真实端口怎么分工',
       '| 要验的东西 | MockMvc | 真实端口 |
| --- | --- | --- |
| 参数校验、错误结构 | 够用，快 | 也可以，但慢 |
| 请求体大小限制 | 测不到 | 必须 |
| 连接超时、重试 | 测不到 | 必须 |
| SSE / 流式响应 | 支持有限 | 必须 |
| 内容编码（gzip） | 测不到 | 必须 |
| 大量组合用例 | 首选 | 太慢 |

表格里的分界线很清晰：凡是「发生在网络层或容器层」的，只能用真实端口。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'MockMvc 与真实端口怎么分工', body_md = '| 要验的东西 | MockMvc | 真实端口 |
| --- | --- | --- |
| 参数校验、错误结构 | 够用，快 | 也可以，但慢 |
| 请求体大小限制 | 测不到 | 必须 |
| 连接超时、重试 | 测不到 | 必须 |
| SSE / 流式响应 | 支持有限 | 必须 |
| 内容编码（gzip） | 测不到 | 必须 |
| 大量组合用例 | 首选 | 太慢 |

表格里的分界线很清晰：凡是「发生在网络层或容器层」的，只能用真实端口。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'SSE 测试记得主动断开',
       '流式响应不会自己结束，测试里如果不 `take(n)` 或加超时，会一直挂着直到 CI 的全局超时，报错信息还完全指不到原因。用 `take(3)` 取够就断，或者给 `block(Duration.ofSeconds(5))` 设上限。这类测试挂在 CI 上时，表现是「整条流水线卡住」而不是「某条测试失败」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'SSE 测试记得主动断开', body_md = '流式响应不会自己结束，测试里如果不 `take(n)` 或加超时，会一直挂着直到 CI 的全局超时，报错信息还完全指不到原因。用 `take(3)` 取够就断，或者给 `block(Duration.ofSeconds(5))` 设上限。这类测试挂在 CI 上时，表现是「整条流水线卡住」而不是「某条测试失败」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'webtestclient') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '端到端测试是「从用户入口到数据落库、再回到用户」的完整链路，通常要起真实浏览器或真实服务的全栈。它最贵、最慢、最不稳定，也最接近真实。所以它不该用来覆盖功能，而该用来覆盖「关键路径能不能通」——数量上是个位数到十几条，不是几十上百条。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '端到端测试是「从用户入口到数据落库、再回到用户」的完整链路，通常要起真实浏览器或真实服务的全栈。它最贵、最慢、最不稳定，也最接近真实。所以它不该用来覆盖功能，而该用来覆盖「关键路径能不能通」——数量上是个位数到十几条，不是几十上百条。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一条 E2E 该长什么样',
       '// 只覆盖「注册 → 下单 → 支付 → 看到订单」这一条主链路
@Test
void 新用户可以完成首单() {
    // 1. 注册（真实表单、真实校验）
    registerPage.open();
    registerPage.fill("new@example.com", "Passw0rd!");
    registerPage.submit();
    assertThat(dashboard.welcome()).contains("new@example.com");

    // 2. 下单（真实加购、真实库存）
    catalog.search("A-1");
    catalog.addToCart("A-1");
    checkout.submit();

    // 3. 支付（测试环境的沙箱网关）
    payWithSandboxCard();

    // 4. 结果可见（这一句是真正的价值）
    assertThat(ordersPage.firstOrderStatus()).isEqualTo("已支付");
}

// 这条测试不验「满减规则对不对」「邮箱格式校验」——
// 那些属于单元与集成测试。它只回答一个问题：
// 「这条主线还通不通？」', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一条 E2E 该长什么样', body_md = '// 只覆盖「注册 → 下单 → 支付 → 看到订单」这一条主链路
@Test
void 新用户可以完成首单() {
    // 1. 注册（真实表单、真实校验）
    registerPage.open();
    registerPage.fill("new@example.com", "Passw0rd!");
    registerPage.submit();
    assertThat(dashboard.welcome()).contains("new@example.com");

    // 2. 下单（真实加购、真实库存）
    catalog.search("A-1");
    catalog.addToCart("A-1");
    checkout.submit();

    // 3. 支付（测试环境的沙箱网关）
    payWithSandboxCard();

    // 4. 结果可见（这一句是真正的价值）
    assertThat(ordersPage.firstOrderStatus()).isEqualTo("已支付");
}

// 这条测试不验「满减规则对不对」「邮箱格式校验」——
// 那些属于单元与集成测试。它只回答一个问题：
// 「这条主线还通不通？」'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'E2E 的核心价值是「跨系统的连通性」，而这类问题几乎无法在下层测出来：网关路由配置错了、认证 token 没透传、前端调了错误的域名、数据库连接池在新环境里没配、CDN 缓存了旧版本的前端资源。这些问题有一个共同点——每一层单独测都是绿的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'E2E 的核心价值是「跨系统的连通性」，而这类问题几乎无法在下层测出来：网关路由配置错了、认证 token 没透传、前端调了错误的域名、数据库连接池在新环境里没配、CDN 缓存了旧版本的前端资源。这些问题有一个共同点——每一层单独测都是绿的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'E2E 该覆盖与不该覆盖',
       '| 该覆盖 | 不该覆盖 |
| --- | --- |
| 注册 → 登录 → 核心操作 | 每个表单字段的校验规则 |
| 支付链路（含沙箱网关） | 各种折扣组合的计算 |
| 跨服务的关键调用 | 异常分支的几十种排列 |
| 权限：普通用户看不到管理页 | 每个接口的状态码 |
| 部署后的冒烟 | 数据迁移的边界情况 |

右列不是不重要，而是「在下层测更划算」：同样的覆盖度，单元测试只要几十毫秒，E2E 要几十秒。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'E2E 该覆盖与不该覆盖', body_md = '| 该覆盖 | 不该覆盖 |
| --- | --- |
| 注册 → 登录 → 核心操作 | 每个表单字段的校验规则 |
| 支付链路（含沙箱网关） | 各种折扣组合的计算 |
| 跨服务的关键调用 | 异常分支的几十种排列 |
| 权限：普通用户看不到管理页 | 每个接口的状态码 |
| 部署后的冒烟 | 数据迁移的边界情况 |

右列不是不重要，而是「在下层测更划算」：同样的覆盖度，单元测试只要几十毫秒，E2E 要几十秒。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'E2E 数量上限要写进规范',
       '「关键路径」这个词会不断被扩大解释——每个人都觉得自己的功能很关键。定一个硬上限（比如 15 条），并规定「新增一条必须说明为什么下层测不了」，能有效防止 E2E 膨胀。膨胀的后果不是慢一天，而是慢到没人跑、然后全部失效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'E2E 数量上限要写进规范', body_md = '「关键路径」这个词会不断被扩大解释——每个人都觉得自己的功能很关键。定一个硬上限（比如 15 条），并规定「新增一条必须说明为什么下层测不了」，能有效防止 E2E 膨胀。膨胀的后果不是慢一天，而是慢到没人跑、然后全部失效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-when-to-use') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '选关键路径的标准有三条，满足任意两条就值得写：一、断了会直接影响收入或核心业务；二、跨越了三个以上系统或进程边界；三、出问题时下层测试无法发现。按这三条筛，一个中等规模的系统通常只剩五到十条。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '选关键路径的标准有三条，满足任意两条就值得写：一、断了会直接影响收入或核心业务；二、跨越了三个以上系统或进程边界；三、出问题时下层测试无法发现。按这三条筛，一个中等规模的系统通常只剩五到十条。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '一个实际的 E2E 清单',
       '# 电商类系统，10 条左右
1. 新用户注册 → 首单 → 支付成功
2. 老用户登录 → 加购 → 用优惠券 → 支付
3. 支付失败 → 重试 → 成功
4. 申请退款 → 审核通过 → 金额到账
5. 库存不足时下单被拒（边界但影响体验）
6. 管理员上架商品 → 前台可见 → 可下单
7. 普通用户访问管理页被拒（权限）
8. 订单状态从支付到发货到签收
9. 搜索结果与商品详情一致
10. 语言切换后价格与币种正确

# 判断标准：
# - 每条都跨了 ≥3 个边界（前端/网关/服务/库/第三方）
# - 每条对应一个「断了就有人打电话来」的场景
# - 每条都能独立跑，不依赖其他 E2E 的执行结果', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '一个实际的 E2E 清单', body_md = '# 电商类系统，10 条左右
1. 新用户注册 → 首单 → 支付成功
2. 老用户登录 → 加购 → 用优惠券 → 支付
3. 支付失败 → 重试 → 成功
4. 申请退款 → 审核通过 → 金额到账
5. 库存不足时下单被拒（边界但影响体验）
6. 管理员上架商品 → 前台可见 → 可下单
7. 普通用户访问管理页被拒（权限）
8. 订单状态从支付到发货到签收
9. 搜索结果与商品详情一致
10. 语言切换后价格与币种正确

# 判断标准：
# - 每条都跨了 ≥3 个边界（前端/网关/服务/库/第三方）
# - 每条对应一个「断了就有人打电话来」的场景
# - 每条都能独立跑，不依赖其他 E2E 的执行结果'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '清单里第 7 条（权限）常被放进集成测试，这是对的——权限可以在接口层验。但如果前端路由守卫也参与权限控制（比如隐藏入口），那就必须 E2E 验一遍「普通用户登录后确实看不到菜单」，因为这是纯前端行为，接口测试看不见。判断依据始终是「这个行为在哪一层才能真正被观察到」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '清单里第 7 条（权限）常被放进集成测试，这是对的——权限可以在接口层验。但如果前端路由守卫也参与权限控制（比如隐藏入口），那就必须 E2E 验一遍「普通用户登录后确实看不到菜单」，因为这是纯前端行为，接口测试看不见。判断依据始终是「这个行为在哪一层才能真正被观察到」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '路径筛选打分表',
       '| 维度 | 高（3 分） | 中（2 分） | 低（1 分） |
| --- | --- | --- | --- |
| 业务影响 | 直接影响收入 | 影响体验 | 内部使用 |
| 跨边界数 | ≥4 个 | 3 个 | ≤2 个 |
| 下层可发现性 | 完全测不到 | 部分能测 | 下层已覆盖 |
| 变更频率 | 每周都改 | 每月 | 极少 |

总分 9 分以上必写，6~8 分看情况，5 分以下别写。这个表的作用不是精确评分，是让「要不要加这条 E2E」有一个可讨论的依据。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '路径筛选打分表', body_md = '| 维度 | 高（3 分） | 中（2 分） | 低（1 分） |
| --- | --- | --- | --- |
| 业务影响 | 直接影响收入 | 影响体验 | 内部使用 |
| 跨边界数 | ≥4 个 | 3 个 | ≤2 个 |
| 下层可发现性 | 完全测不到 | 部分能测 | 下层已覆盖 |
| 变更频率 | 每周都改 | 每月 | 极少 |

总分 9 分以上必写，6~8 分看情况，5 分以下别写。这个表的作用不是精确评分，是让「要不要加这条 E2E」有一个可讨论的依据。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '一条 E2E 只验一个业务结果',
       '把「注册 + 下单 + 支付 + 退款 + 评价」串成一条超长 E2E，失败时你根本不知道断在哪一环。拆成独立的多条，每条有明确的起点与终点，失败信息就是「支付这条链路断了」，可以立刻分派给对应负责人。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '一条 E2E 只验一个业务结果', body_md = '把「注册 + 下单 + 支付 + 退款 + 评价」串成一条超长 E2E，失败时你根本不知道断在哪一环。拆成独立的多条，每条有明确的起点与终点，失败信息就是「支付这条链路断了」，可以立刻分派给对应负责人。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-critical-path') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'E2E 天然比下层测试更容易 flaky，因为它依赖的环境最多：浏览器版本、网络延迟、动画时长、异步渲染、第三方沙箱。完全不 flaky 的 E2E 几乎不存在，但可以把它压到「一周偶发一两次」，关键做法是把「等待」从「固定时长」换成「条件轮询」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'E2E 天然比下层测试更容易 flaky，因为它依赖的环境最多：浏览器版本、网络延迟、动画时长、异步渲染、第三方沙箱。完全不 flaky 的 E2E 几乎不存在，但可以把它压到「一周偶发一两次」，关键做法是把「等待」从「固定时长」换成「条件轮询」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '把 sleep 换成等待条件',
       '// ❌ 固定等待：机器慢就挂，机器快就白等
clickSubmit();
Thread.sleep(2000);
assertTrue(page.hasSuccessBanner());

// ✅ 等待条件成立（Selenium / Playwright 都有）
clickSubmit();
wait.until(visibilityOfElementLocated(
    By.cssSelector("[data-testid=success-banner]")));

// ✅ 等待「网络空闲」比等元素更稳（Playwright）
// await page.waitForLoadState("networkidle");
// await expect(page.getByTestId("order-id")).toHaveText(/^o-/);

// ✅ 关掉动画，减少不确定性
@SpringBootTest(properties = {
    "spring.web.resources.cache.period=0"
})
// 前端侧：prefers-reduced-motion 或测试专用的 CSS
// * { transition: none !important; animation: none !important; }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '把 sleep 换成等待条件', body_md = '// ❌ 固定等待：机器慢就挂，机器快就白等
clickSubmit();
Thread.sleep(2000);
assertTrue(page.hasSuccessBanner());

// ✅ 等待条件成立（Selenium / Playwright 都有）
clickSubmit();
wait.until(visibilityOfElementLocated(
    By.cssSelector("[data-testid=success-banner]")));

// ✅ 等待「网络空闲」比等元素更稳（Playwright）
// await page.waitForLoadState("networkidle");
// await expect(page.getByTestId("order-id")).toHaveText(/^o-/);

// ✅ 关掉动画，减少不确定性
@SpringBootTest(properties = {
    "spring.web.resources.cache.period=0"
})
// 前端侧：prefers-reduced-motion 或测试专用的 CSS
// * { transition: none !important; animation: none !important; }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '选择器策略直接决定维护成本。用 CSS 类名（`.btn-primary`）会随样式重构而失效，用 XPath 按文本内容在文案微调后就断，用层级路径（`div > div:nth-child(2) > button`）几乎必然在下一次改版时崩。标准做法是让前端在关键元素上加 `data-testid`，它是专门给测试用的锚点，不参与样式与布局。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '选择器策略直接决定维护成本。用 CSS 类名（`.btn-primary`）会随样式重构而失效，用 XPath 按文本内容在文案微调后就断，用层级路径（`div > div:nth-child(2) > button`）几乎必然在下一次改版时崩。标准做法是让前端在关键元素上加 `data-testid`，它是专门给测试用的锚点，不参与样式与布局。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'E2E 稳定性手段',
       '| 手段 | 解决什么 | 代价 |
| --- | --- | --- |
| 条件等待替代 sleep | 时序不稳 | 需要正确的等待条件 |
| data-testid 选择器 | 样式/文案变动导致断 | 前端要配合加属性 |
| 关闭动画与过渡 | 点击落在动画中间 | 一行测试配置 |
| 独立测试账号与数据 | 数据被其他测试改掉 | 数据准备成本 |
| 失败自动截图 + 录像 | 无法定位失败现场 | 存储开销 |
| 重试一次 | 偶发环境抖动 | 掩盖真实问题，慎用 |

第五行（截图/录像）的价值极高：E2E 失败时你不在现场，一张失败瞬间的截图往往比十行日志有用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'E2E 稳定性手段', body_md = '| 手段 | 解决什么 | 代价 |
| --- | --- | --- |
| 条件等待替代 sleep | 时序不稳 | 需要正确的等待条件 |
| data-testid 选择器 | 样式/文案变动导致断 | 前端要配合加属性 |
| 关闭动画与过渡 | 点击落在动画中间 | 一行测试配置 |
| 独立测试账号与数据 | 数据被其他测试改掉 | 数据准备成本 |
| 失败自动截图 + 录像 | 无法定位失败现场 | 存储开销 |
| 重试一次 | 偶发环境抖动 | 掩盖真实问题，慎用 |

第五行（截图/录像）的价值极高：E2E 失败时你不在现场，一张失败瞬间的截图往往比十行日志有用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '重试要记录，不要静默',
       '给 E2E 配重试是常见做法，但必须把「重试后才通过」的次数统计出来并定期看。这个数字上升，说明环境或代码里有真实的不稳定因素；如果只是让它静默重试，问题会被永久掩盖，直到某天变成「重试三次也过不去」才被发现。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '重试要记录，不要静默', body_md = '给 E2E 配重试是常见做法，但必须把「重试后才通过」的次数统计出来并定期看。这个数字上升，说明环境或代码里有真实的不稳定因素；如果只是让它静默重试，问题会被永久掩盖，直到某天变成「重试三次也过不去」才被发现。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'e2e-flakiness') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '异步代码的测试难点是「结果什么时候出现不确定」。固定 `sleep` 是错的：睡短了会随机失败，睡长了整套测试变慢，而且两者的比例完全取决于机器性能。正确做法是「有上限的轮询」——条件一成立立刻返回，只在真的慢时才等到上限。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '异步代码的测试难点是「结果什么时候出现不确定」。固定 `sleep` 是错的：睡短了会随机失败，睡长了整套测试变慢，而且两者的比例完全取决于机器性能。正确做法是「有上限的轮询」——条件一成立立刻返回，只在真的慢时才等到上限。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三种异步等待写法',
       '// 1. Awaitility：最通用
await().alias("订单状态应变为已支付")
       .atMost(Duration.ofSeconds(5))
       .pollInterval(Duration.ofMillis(50))
       .untilAsserted(() ->
           assertEquals(PAID, repo.findById("o-1").orElseThrow().status()));

// 2. CountDownLatch：需要精确控制并发时序时
var latch = new CountDownLatch(1);
handler.onComplete(o -> latch.countDown());
service.submit(o);
assertTrue(latch.await(5, TimeUnit.SECONDS), "回调未在 5 秒内触发");

// 3. CompletableFuture：被测代码本身返回 Future 时
var result = service.placeAsync(cart())
                    .get(5, TimeUnit.SECONDS);   // 超时一定要给
assertEquals(PAID, result.status());

// 三者的共同点：都有一个明确的「最多等多久」。
// 没有上限的等待 = 测试可能永久挂起。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三种异步等待写法', body_md = '// 1. Awaitility：最通用
await().alias("订单状态应变为已支付")
       .atMost(Duration.ofSeconds(5))
       .pollInterval(Duration.ofMillis(50))
       .untilAsserted(() ->
           assertEquals(PAID, repo.findById("o-1").orElseThrow().status()));

// 2. CountDownLatch：需要精确控制并发时序时
var latch = new CountDownLatch(1);
handler.onComplete(o -> latch.countDown());
service.submit(o);
assertTrue(latch.await(5, TimeUnit.SECONDS), "回调未在 5 秒内触发");

// 3. CompletableFuture：被测代码本身返回 Future 时
var result = service.placeAsync(cart())
                    .get(5, TimeUnit.SECONDS);   // 超时一定要给
assertEquals(PAID, result.status());

// 三者的共同点：都有一个明确的「最多等多久」。
// 没有上限的等待 = 测试可能永久挂起。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'Awaitility 的 `alias` 值得一定用上：轮询超时后它会抛出 `ConditionTimeoutException`，消息里带上 alias 就能直接看出「是哪条断言没等到」，否则只有一句「condition not fulfilled within 5 seconds」，你还得回去数代码里第几个 await。另外 `untilAsserted` 会把断言失败的原因保留下来，比 `until` 更好定位。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Awaitility 的 `alias` 值得一定用上：轮询超时后它会抛出 `ConditionTimeoutException`，消息里带上 alias 就能直接看出「是哪条断言没等到」，否则只有一句「condition not fulfilled within 5 seconds」，你还得回去数代码里第几个 await。另外 `untilAsserted` 会把断言失败的原因保留下来，比 `until` 更好定位。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '异步等待工具怎么选',
       '| 场景 | 工具 | 注意 |
| --- | --- | --- |
| 轮询某个状态变化 | Awaitility | 必须设 atMost |
| 等一个回调被触发 | CountDownLatch | await 必须带超时参数 |
| 被测代码返回 Future | future.get(timeout) | 无参 get 会永久阻塞 |
| 等消息被消费 | Awaitility + 查询消费结果 | 注意消费确认时机 |
| 等定时任务执行 | 注入可控 Clock 或手动触发 | 别真的等一小时 |

最后一行的思路可以推广：凡是「需要等时间流逝」的场景，优先想办法把时间变成可控参数，而不是真的等。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '异步等待工具怎么选', body_md = '| 场景 | 工具 | 注意 |
| --- | --- | --- |
| 轮询某个状态变化 | Awaitility | 必须设 atMost |
| 等一个回调被触发 | CountDownLatch | await 必须带超时参数 |
| 被测代码返回 Future | future.get(timeout) | 无参 get 会永久阻塞 |
| 等消息被消费 | Awaitility + 查询消费结果 | 注意消费确认时机 |
| 等定时任务执行 | 注入可控 Clock 或手动触发 | 别真的等一小时 |

最后一行的思路可以推广：凡是「需要等时间流逝」的场景，优先想办法把时间变成可控参数，而不是真的等。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '轮询间隔不要小于 10ms',
       '`pollInterval(Duration.ofMillis(1))` 会让测试线程空转，在 CI 这种 CPU 紧张的机器上反而拖慢整体。50ms 是个好默认值：既能快速感知到变化，又不会把 CPU 占满。如果确实需要毫秒级精度，那说明被测代码的时序本身就是测试目标，应该用 Latch 而不是轮询。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '轮询间隔不要小于 10ms', body_md = '`pollInterval(Duration.ofMillis(1))` 会让测试线程空转，在 CI 这种 CPU 紧张的机器上反而拖慢整体。50ms 是个好默认值：既能快速感知到变化，又不会把 CPU 占满。如果确实需要毫秒级精度，那说明被测代码的时序本身就是测试目标，应该用 Latch 而不是轮询。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'async-test-await') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '消息相关的测试分三层：生产端（消息有没有正确发出去、内容对不对）、消费端（给定消息能不能正确处理）、以及端到端（发出去之后最终被正确消费）。前两层可以各自独立测，第三层才需要真实的 Broker。把这三层混在一起测，是最常见的「MQ 测试很难写」的来源。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '消息相关的测试分三层：生产端（消息有没有正确发出去、内容对不对）、消费端（给定消息能不能正确处理）、以及端到端（发出去之后最终被正确消费）。前两层可以各自独立测，第三层才需要真实的 Broker。把这三层混在一起测，是最常见的「MQ 测试很难写」的来源。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '分层测试消息',
       '// 第一层：生产端 —— 用 Testcontainers 起真实 Broker
@Testcontainers
class OrderEventPublishIT {
    @Container
    static final KafkaContainer KAFKA =
        new KafkaContainer(DockerImageName.parse("confluentinc/cp-kafka:7.6.0"));

    @Test
    void 下单后发出order.created事件() {
        var consumer = subscribe(KAFKA.getBootstrapServers(), "order.created");

        orderService.place(cart());

        var record = consumer.poll(Duration.ofSeconds(5));
        assertNotNull(record, "5 秒内没有收到事件");
        assertEquals("o-1", record.key());
        assertThat(record.value()).contains("\"status\":\"CREATED\"");
    }
}

// 第二层：消费端 —— 直接调监听器，不经过 Broker
@Test
void 重复消息不会重复扣库存() {
    var handler = new OrderCreatedHandler(stockService);
    var msg = event("o-1", "CREATED");

    handler.onMessage(msg);
    handler.onMessage(msg);   // 同一消息再来一次

    assertEquals(8, stockOf("A-1"));   // 只扣了一次
}

// 第三层：端到端 —— 由专门的集成测试覆盖，数量要少', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '分层测试消息', body_md = '// 第一层：生产端 —— 用 Testcontainers 起真实 Broker
@Testcontainers
class OrderEventPublishIT {
    @Container
    static final KafkaContainer KAFKA =
        new KafkaContainer(DockerImageName.parse("confluentinc/cp-kafka:7.6.0"));

    @Test
    void 下单后发出order.created事件() {
        var consumer = subscribe(KAFKA.getBootstrapServers(), "order.created");

        orderService.place(cart());

        var record = consumer.poll(Duration.ofSeconds(5));
        assertNotNull(record, "5 秒内没有收到事件");
        assertEquals("o-1", record.key());
        assertThat(record.value()).contains("\"status\":\"CREATED\"");
    }
}

// 第二层：消费端 —— 直接调监听器，不经过 Broker
@Test
void 重复消息不会重复扣库存() {
    var handler = new OrderCreatedHandler(stockService);
    var msg = event("o-1", "CREATED");

    handler.onMessage(msg);
    handler.onMessage(msg);   // 同一消息再来一次

    assertEquals(8, stockOf("A-1"));   // 只扣了一次
}

// 第三层：端到端 —— 由专门的集成测试覆盖，数量要少'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '第二层的写法经常被忽略，但它性价比最高：直接调用监听器方法，不需要 Broker、不需要等消费、运行只需几十毫秒，却能把「幂等」「重试」「异常处理」「顺序依赖」这些最容易出错的地方验到。大部分 MQ 相关的 bug 都出在消费逻辑里，而不是「消息发没发出去」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '第二层的写法经常被忽略，但它性价比最高：直接调用监听器方法，不需要 Broker、不需要等消费、运行只需几十毫秒，却能把「幂等」「重试」「异常处理」「顺序依赖」这些最容易出错的地方验到。大部分 MQ 相关的 bug 都出在消费逻辑里，而不是「消息发没发出去」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三个层次的分工',
       '| 层次 | 验什么 | 需要 Broker | 单条耗时 |
| --- | --- | --- | --- |
| 生产端 | 消息发出了、内容正确、key 正确 | 是 | 3~10 秒 |
| 消费端 | 幂等、重试、异常、顺序 | 否 | 毫秒 |
| 端到端 | 从下单到最终状态一致 | 是 | 10~30 秒 |

比例建议：消费端测试最多（覆盖各种消息形态），生产端中等，端到端只留一两条主链路。这样既保证覆盖，又不会让测试套件被 Broker 拖慢。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三个层次的分工', body_md = '| 层次 | 验什么 | 需要 Broker | 单条耗时 |
| --- | --- | --- | --- |
| 生产端 | 消息发出了、内容正确、key 正确 | 是 | 3~10 秒 |
| 消费端 | 幂等、重试、异常、顺序 | 否 | 毫秒 |
| 端到端 | 从下单到最终状态一致 | 是 | 10~30 秒 |

比例建议：消费端测试最多（覆盖各种消息形态），生产端中等，端到端只留一两条主链路。这样既保证覆盖，又不会让测试套件被 Broker 拖慢。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '消费端测试要覆盖「坏消息」',
       '真实 Broker 里会出现：格式不合法的消息、引用了不存在订单的消息、重复投递的消息、字段缺失的旧版本消息。这些都会让消费逻辑抛异常，进而触发重试风暴或死信堆积。在消费端测试里逐个构造它们，比在生产环境排查便宜得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '消费端测试要覆盖「坏消息」', body_md = '真实 Broker 里会出现：格式不合法的消息、引用了不存在订单的消息、重复投递的消息、字段缺失的旧版本消息。这些都会让消费逻辑抛异常，进而触发重试风暴或死信堆积。在消费端测试里逐个构造它们，比在生产环境排查便宜得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'integration-mq-test') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '多个测试类共用一个数据库实例时，隔离就成了必须解决的问题。四种常见方案：事务回滚、TRUNCATE 清理、每类独立 schema、每类独立容器。它们的隔离强度与成本递增，选哪个取决于「测试之间会不会真的互相干扰」。大部分项目只需要前两种。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '多个测试类共用一个数据库实例时，隔离就成了必须解决的问题。四种常见方案：事务回滚、TRUNCATE 清理、每类独立 schema、每类独立容器。它们的隔离强度与成本递增，选哪个取决于「测试之间会不会真的互相干扰」。大部分项目只需要前两种。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '独立 schema：隔离最强，成本可控',
       '@SpringBootTest
class OrderRepoIT {

    @DynamicPropertySource
    static void schema(DynamicPropertyRegistry r) {
        // 每个测试类用一个独立的 schema 名
        String schema = "t_" + UUID.randomUUID().toString().substring(0, 8);
        r.add("spring.datasource.url", () ->
            "jdbc:mysql://localhost:3306/codepath?currentSchema=" + schema);
        r.add("spring.flyway.schemas", () -> schema);
    }

    @AfterAll
    static void dropSchema(@Autowired DataSource ds) throws Exception {
        try (var c = ds.getConnection(); var st = c.createStatement()) {
            st.execute("DROP SCHEMA IF EXISTS " + schema + " CASCADE");
        }
    }
}

// 好处：类之间完全隔离，可以并行执行。
// 代价：每个类要跑一遍迁移（可用 flyway 的 baseline 或快照优化）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '独立 schema：隔离最强，成本可控', body_md = '@SpringBootTest
class OrderRepoIT {

    @DynamicPropertySource
    static void schema(DynamicPropertyRegistry r) {
        // 每个测试类用一个独立的 schema 名
        String schema = "t_" + UUID.randomUUID().toString().substring(0, 8);
        r.add("spring.datasource.url", () ->
            "jdbc:mysql://localhost:3306/codepath?currentSchema=" + schema);
        r.add("spring.flyway.schemas", () -> schema);
    }

    @AfterAll
    static void dropSchema(@Autowired DataSource ds) throws Exception {
        try (var c = ds.getConnection(); var st = c.createStatement()) {
            st.execute("DROP SCHEMA IF EXISTS " + schema + " CASCADE");
        }
    }
}

// 好处：类之间完全隔离，可以并行执行。
// 代价：每个类要跑一遍迁移（可用 flyway 的 baseline 或快照优化）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '独立 schema 的最大价值是「允许并行」。有了它，Surefire 或 Gradle 可以把测试类分到多个 JVM 上同时跑，整套集成测试的时间能从「类数量 × 启动时间」压缩到「最慢那一批」。在测试数量上百的项目里，这是从十分钟降到三分钟的关键手段。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '独立 schema 的最大价值是「允许并行」。有了它，Surefire 或 Gradle 可以把测试类分到多个 JVM 上同时跑，整套集成测试的时间能从「类数量 × 启动时间」压缩到「最慢那一批」。在测试数量上百的项目里，这是从十分钟降到三分钟的关键手段。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '四种隔离方案',
       '| 方案 | 隔离强度 | 能否并行 | 成本 |
| --- | --- | --- | --- |
| 事务回滚 | 弱（只覆盖同线程） | 否（共享数据） | 最低 |
| TRUNCATE 清理 | 中（需正确顺序） | 否 | 低 |
| 独立 schema | 强 | 是 | 中（每类跑迁移） |
| 独立容器 | 最强 | 是 | 高（每类起容器） |

并行能力是分水岭：只要还在共享数据，就只能串行跑，测试数量一多就必然变慢。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '四种隔离方案', body_md = '| 方案 | 隔离强度 | 能否并行 | 成本 |
| --- | --- | --- | --- |
| 事务回滚 | 弱（只覆盖同线程） | 否（共享数据） | 最低 |
| TRUNCATE 清理 | 中（需正确顺序） | 否 | 低 |
| 独立 schema | 强 | 是 | 中（每类跑迁移） |
| 独立容器 | 最强 | 是 | 高（每类起容器） |

并行能力是分水岭：只要还在共享数据，就只能串行跑，测试数量一多就必然变慢。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'TRUNCATE 要注意外键顺序',
       '`TRUNCATE` 在 MySQL 上会被外键约束拒绝，必须按「子表 → 父表」的顺序执行，或者临时关闭外键检查。更稳的做法是查询 `information_schema` 自动算出拓扑顺序，或者干脆用 `SET FOREIGN_KEY_CHECKS = 0` 包一层——但后者在某些环境下需要额外权限。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'TRUNCATE 要注意外键顺序', body_md = '`TRUNCATE` 在 MySQL 上会被外键约束拒绝，必须按「子表 → 父表」的顺序执行，或者临时关闭外键检查。更稳的做法是查询 `information_schema` 自动算出拓扑顺序，或者干脆用 `SET FOREIGN_KEY_CHECKS = 0` 包一层——但后者在某些环境下需要额外权限。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-isolation-db') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「测试通过但线上出事」的很大一部分原因是环境不一致：数据库版本不同、时区不同、字符集不同、依赖服务的 stub 与真实行为不同。缩小这个差距不需要做到完全一致（成本太高），而是找出「会改变行为的差异」并逐个消除。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「测试通过但线上出事」的很大一部分原因是环境不一致：数据库版本不同、时区不同、字符集不同、依赖服务的 stub 与真实行为不同。缩小这个差距不需要做到完全一致（成本太高），而是找出「会改变行为的差异」并逐个消除。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '测试环境的显式声明',
       'spring:
  datasource:
    url: jdbc:mysql://localhost:3306/codepath?serverTimezone=UTC&characterEncoding=utf8mb4
  jpa:
    hibernate:
      ddl-auto: validate          # 测试里也用 validate，不用 create-drop
  flyway:
    enabled: true                 # 测试库也走迁移，保证结构一致

# 关键的三条：
# 1. 时区显式 UTC        —— 不依赖机器默认时区
# 2. 字符集 utf8mb4      —— 与生产一致，能测出 emoji 问题
# 3. ddl-auto: validate  —— 让 Hibernate 校验实体与表结构，不是自己建表

# ddl-auto: create-drop 是最危险的一条：
# 它会按实体定义建表，于是「迁移脚本写错了」这类问题
# 在测试里永远发现不了——表根本不是迁移建的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '测试环境的显式声明', body_md = 'spring:
  datasource:
    url: jdbc:mysql://localhost:3306/codepath?serverTimezone=UTC&characterEncoding=utf8mb4
  jpa:
    hibernate:
      ddl-auto: validate          # 测试里也用 validate，不用 create-drop
  flyway:
    enabled: true                 # 测试库也走迁移，保证结构一致

# 关键的三条：
# 1. 时区显式 UTC        —— 不依赖机器默认时区
# 2. 字符集 utf8mb4      —— 与生产一致，能测出 emoji 问题
# 3. ddl-auto: validate  —— 让 Hibernate 校验实体与表结构，不是自己建表

# ddl-auto: create-drop 是最危险的一条：
# 它会按实体定义建表，于是「迁移脚本写错了」这类问题
# 在测试里永远发现不了——表根本不是迁移建的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`ddl-auto: validate` 这一条值得单独强调。很多项目在测试里用 `create-drop`，好处是快、不用管迁移；坏处是测试用的表结构来自实体，而线上的表结构来自迁移脚本——两套定义一旦分叉（比如迁移漏了一列、类型不一致），测试永远发现不了，直到上线那一刻。改用 `validate`，让 Hibernate 在启动时比对，分叉立刻报错。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`ddl-auto: validate` 这一条值得单独强调。很多项目在测试里用 `create-drop`，好处是快、不用管迁移；坏处是测试用的表结构来自实体，而线上的表结构来自迁移脚本——两套定义一旦分叉（比如迁移漏了一列、类型不一致），测试永远发现不了，直到上线那一刻。改用 `validate`，让 Hibernate 在启动时比对，分叉立刻报错。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常见环境差异与影响',
       '| 差异 | 会引出什么问题 | 消除方式 |
| --- | --- | --- |
| 时区（UTC vs +08） | 日期差一天、定时任务错点 | 显式 serverTimezone=UTC |
| 字符集（utf8 vs utf8mb4） | emoji 存不进去、截断 | 统一 utf8mb4 |
| 数据库版本 | 语法不支持、执行计划不同 | Testcontainers 固定版本 |
| ddl-auto=create-drop | 迁移脚本的问题测不出 | 改 validate |
| 依赖服务 stub | 真实字段与 stub 不一致 | 契约测试 + 定期真连 |
| JVM 版本 / 参数 | 并发行为、GC 差异 | CI 与生产用同一镜像 |

前四行都可以在配置文件里一次性消除，性价比很高；后两行需要流程配合。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见环境差异与影响', body_md = '| 差异 | 会引出什么问题 | 消除方式 |
| --- | --- | --- |
| 时区（UTC vs +08） | 日期差一天、定时任务错点 | 显式 serverTimezone=UTC |
| 字符集（utf8 vs utf8mb4） | emoji 存不进去、截断 | 统一 utf8mb4 |
| 数据库版本 | 语法不支持、执行计划不同 | Testcontainers 固定版本 |
| ddl-auto=create-drop | 迁移脚本的问题测不出 | 改 validate |
| 依赖服务 stub | 真实字段与 stub 不一致 | 契约测试 + 定期真连 |
| JVM 版本 / 参数 | 并发行为、GC 差异 | CI 与生产用同一镜像 |

前四行都可以在配置文件里一次性消除，性价比很高；后两行需要流程配合。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要让测试自己建表',
       '`ddl-auto: create-drop` 或 `update` 会让测试表结构脱离迁移脚本，这是「迁移脚本从没被真正验证过」的根源。一个反直觉的检查：把所有迁移脚本删掉，测试还能通过吗？如果能，说明测试根本没验迁移。正确状态是「删掉迁移，测试全崩」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要让测试自己建表', body_md = '`ddl-auto: create-drop` 或 `update` 会让测试表结构脱离迁移脚本，这是「迁移脚本从没被真正验证过」的根源。一个反直觉的检查：把所有迁移脚本删掉，测试还能通过吗？如果能，说明测试根本没验迁移。正确状态是「删掉迁移，测试全崩」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-env-parity') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流水线的核心矛盾是「反馈要快」和「覆盖要全」。解法不是二选一，而是按阶段分层：提交时跑单元测试（秒级），PR 合并前跑单元 + 集成（分钟级），合并到主干后跑全量含 E2E（十几分钟），发布前再跑一次冒烟。每一层的等待时间与它拦住的错误类型相匹配。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流水线的核心矛盾是「反馈要快」和「覆盖要全」。解法不是二选一，而是按阶段分层：提交时跑单元测试（秒级），PR 合并前跑单元 + 集成（分钟级），合并到主干后跑全量含 E2E（十几分钟），发布前再跑一次冒烟。每一层的等待时间与它拦住的错误类型相匹配。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', 'GitHub Actions 的分层流水线',
       'name: ci
on: [push, pull_request]

jobs:
  unit:
    if: always()
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B test -Dgroups=fast        # 只要秒级

  integration:
    if: github.event_name == ''pull_request''
    needs: unit
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B verify -Dgroups=integration

  e2e:
    if: github.ref == ''refs/heads/main''
    needs: integration
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B verify -Dgroups=e2e
      - uses: actions/upload-artifact@v4
        if: failure()
        with:
          name: e2e-artifacts
          path: target/screenshots/       # 失败截图必须留

# 关键点：
# - unit 永远跑，PR 与主干都跑
# - integration 只在 PR 上跑，拦住合并
# - e2e 只在主干上跑，不阻塞日常提交', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = 'GitHub Actions 的分层流水线', body_md = 'name: ci
on: [push, pull_request]

jobs:
  unit:
    if: always()
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B test -Dgroups=fast        # 只要秒级

  integration:
    if: github.event_name == ''pull_request''
    needs: unit
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B verify -Dgroups=integration

  e2e:
    if: github.ref == ''refs/heads/main''
    needs: integration
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B verify -Dgroups=e2e
      - uses: actions/upload-artifact@v4
        if: failure()
        with:
          name: e2e-artifacts
          path: target/screenshots/       # 失败截图必须留

# 关键点：
# - unit 永远跑，PR 与主干都跑
# - integration 只在 PR 上跑，拦住合并
# - e2e 只在主干上跑，不阻塞日常提交'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '这个结构的关键是「e2e 不阻塞 PR」。如果 E2E 也在每个 PR 上跑，十几分钟的等待会让开发者想办法绕过它——比如标记成 skip、或者干脆开个紧急合并通道。放到主干之后跑，既能持续监控主链路，又不至于让每次提交都卡十几分钟。代价是问题发现得晚一点，用「主干红了立刻停合并」来兜住。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '这个结构的关键是「e2e 不阻塞 PR」。如果 E2E 也在每个 PR 上跑，十几分钟的等待会让开发者想办法绕过它——比如标记成 skip、或者干脆开个紧急合并通道。放到主干之后跑，既能持续监控主链路，又不至于让每次提交都卡十几分钟。代价是问题发现得晚一点，用「主干红了立刻停合并」来兜住。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '各阶段的成本与收益',
       '| 阶段 | 耗时目标 | 拦住什么 | 不拦住什么 |
| --- | --- | --- | --- |
| 提交时（本地） | < 30 秒 | 逻辑错误、编译错误 | 集成问题 |
| PR 前 | 3~8 分钟 | 接口契约、SQL、事务 | 跨系统连通性 |
| 主干 | 10~20 分钟 | 主链路断裂、环境问题 | 数据迁移的边界 |
| 发布前 | 5~10 分钟 | 部署配置、冒烟 | 长尾场景 |

每一层的耗时目标一旦被突破，就要停下来优化，而不是接受它——因为「慢」会导致「跳过」，「跳过」等于没有这一层。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '各阶段的成本与收益', body_md = '| 阶段 | 耗时目标 | 拦住什么 | 不拦住什么 |
| --- | --- | --- | --- |
| 提交时（本地） | < 30 秒 | 逻辑错误、编译错误 | 集成问题 |
| PR 前 | 3~8 分钟 | 接口契约、SQL、事务 | 跨系统连通性 |
| 主干 | 10~20 分钟 | 主链路断裂、环境问题 | 数据迁移的边界 |
| 发布前 | 5~10 分钟 | 部署配置、冒烟 | 长尾场景 |

每一层的耗时目标一旦被突破，就要停下来优化，而不是接受它——因为「慢」会导致「跳过」，「跳过」等于没有这一层。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '失败要快，不要跑完所有层',
       '流水线应该「前面失败就立刻停」，而不是把所有 job 都跑一遍再汇总。单元测试红了还去跑 E2E，等于浪费十几分钟。用 `needs` 建立依赖，让失败快速传导。唯一例外是「并行跑多个独立的检查」（如 lint 与 test），这类可以同时跑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '失败要快，不要跑完所有层', body_md = '流水线应该「前面失败就立刻停」，而不是把所有 job 都跑一遍再汇总。单元测试红了还去跑 E2E，等于浪费十几分钟。用 `needs` 建立依赖，让失败快速传导。唯一例外是「并行跑多个独立的检查」（如 lint 与 test），这类可以同时跑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-layers-ci') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '测试套件的总耗时不是线性的：它等于「最慢的那一批」，而不是「所有测试之和」——前提是能并行。所以要提速，方向不是「把每条测试写得更快」，而是「让测试之间没有共享资源，从而可以并行」。这个视角的转变会带来数量级的改进。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '测试套件的总耗时不是线性的：它等于「最慢的那一批」，而不是「所有测试之和」——前提是能并行。所以要提速，方向不是「把每条测试写得更快」，而是「让测试之间没有共享资源，从而可以并行」。这个视角的转变会带来数量级的改进。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, '并行执行的配置',
       '<plugin>
  <groupId>org.apache.maven.plugins</groupId>
  <artifactId>maven-surefire-plugin</artifactId>
  <configuration>
    <forkCount>4</forkCount>
    <reuseForks>true</reuseForks>
    <parallel>classes</parallel>
    <threadCount>4</threadCount>
  </configuration>
</plugin>

<!-- 前提条件（缺一不可）： -->
<!-- 1. 每个测试类用独立数据（独立 schema 或独立容器） -->
<!-- 2. 不依赖固定端口 -->
<!-- 3. 不用静态可变状态 -->
<!-- 4. 不依赖执行顺序 -->

<!-- 只并行单元测试，集成测试串行： -->
<!-- 用两个 execution，按 groups 区分 -->', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '并行执行的配置', body_md = '<plugin>
  <groupId>org.apache.maven.plugins</groupId>
  <artifactId>maven-surefire-plugin</artifactId>
  <configuration>
    <forkCount>4</forkCount>
    <reuseForks>true</reuseForks>
    <parallel>classes</parallel>
    <threadCount>4</threadCount>
  </configuration>
</plugin>

<!-- 前提条件（缺一不可）： -->
<!-- 1. 每个测试类用独立数据（独立 schema 或独立容器） -->
<!-- 2. 不依赖固定端口 -->
<!-- 3. 不用静态可变状态 -->
<!-- 4. 不依赖执行顺序 -->

<!-- 只并行单元测试，集成测试串行： -->
<!-- 用两个 execution，按 groups 区分 -->'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '并行的前提是隔离，而隔离往往需要先改数据隔离方案。所以「想让测试变快」这件事，最后常常变成「把测试改成彼此独立」——而这本来就是好测试的标准。换句话说，提速的过程会顺带提升测试质量，这也是为什么「测试太慢」值得认真对待：它是个能牵出很多改进的信号。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '并行的前提是隔离，而隔离往往需要先改数据隔离方案。所以「想让测试变快」这件事，最后常常变成「把测试改成彼此独立」——而这本来就是好测试的标准。换句话说，提速的过程会顺带提升测试质量，这也是为什么「测试太慢」值得认真对待：它是个能牵出很多改进的信号。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '提速手段的优先级',
       '| 手段 | 效果 | 风险 |
| --- | --- | --- |
| 用切片代替全量上下文 | 单条从 15 秒到 2 秒 | 覆盖面变窄 |
| 上下文缓存收敛 | 启动次数大幅减少 | 需要统一配置 |
| 独立 schema + 并行 | 总时长接近最慢一批 | 需要数据隔离 |
| 容器复用（withReuse） | 本地启动从 20 秒到 5 秒 | CI 上无效 |
| 减少 E2E 数量 | 立竿见影 | 覆盖率下降 |
| 把慢测试移出主流程 | 快速反馈 | 慢测试可能长期不跑 |

前三条是「提升质量的同时提速」，后三条是「用覆盖换速度」，性质不同，要分开权衡。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提速手段的优先级', body_md = '| 手段 | 效果 | 风险 |
| --- | --- | --- |
| 用切片代替全量上下文 | 单条从 15 秒到 2 秒 | 覆盖面变窄 |
| 上下文缓存收敛 | 启动次数大幅减少 | 需要统一配置 |
| 独立 schema + 并行 | 总时长接近最慢一批 | 需要数据隔离 |
| 容器复用（withReuse） | 本地启动从 20 秒到 5 秒 | CI 上无效 |
| 减少 E2E 数量 | 立竿见影 | 覆盖率下降 |
| 把慢测试移出主流程 | 快速反馈 | 慢测试可能长期不跑 |

前三条是「提升质量的同时提速」，后三条是「用覆盖换速度」，性质不同，要分开权衡。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先测量再优化',
       '别凭感觉猜「哪里慢」。Surefire 的报告里有每个类的耗时，一条 `awk` 命令就能排出前十个最慢的类。很多时候你以为的「E2E 太慢」，实际是「某个集成测试类启动了五次上下文」。先拿到数字，再决定动哪里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先测量再优化', body_md = '别凭感觉猜「哪里慢」。Surefire 的报告里有每个类的耗时，一条 `awk` 命令就能排出前十个最慢的类。很多时候你以为的「E2E 太慢」，实际是「某个集成测试类启动了五次上下文」。先拿到数字，再决定动哪里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'integration-e2e-basics' AND l.slug = 'test-feedback-speed') AND sort_order > 5;

