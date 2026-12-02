-- 单元测试入门 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '从金字塔到第一个测试'
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '测试基础';

UPDATE chapter SET title = '覆盖率与质量'
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '实践清单';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '从金字塔到第一个测试', 1 FROM course co
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '从金字塔到第一个测试');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '从金字塔到第一个测试' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '断言：把预期写清楚', 2 FROM course co
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '断言：把预期写清楚');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '断言：把预期写清楚' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '参数化与边界', 3 FROM course co
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '参数化与边界');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '参数化与边界' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '生命周期与隔离', 4 FROM course co
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '生命周期与隔离');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '生命周期与隔离' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '替身之前：先把可测性做出来', 5 FROM course co
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '替身之前：先把可测性做出来');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '替身之前：先把可测性做出来' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '组织与命名', 6 FROM course co
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '组织与命名');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '组织与命名' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '覆盖率与质量', 7 FROM course co
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '覆盖率与质量');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '覆盖率与质量' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '让它跑在流水线里', 8 FROM course co
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '让它跑在流水线里');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND title = '让它跑在流水线里' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'test-pyramid', '测试金字塔', 1,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从金字塔到第一个测试'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'test-pyramid');
UPDATE lesson SET title = '测试金字塔', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从金字塔到第一个测试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'test-pyramid';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-first-test', '第一个单元测试', 2,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从金字塔到第一个测试'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-first-test');
UPDATE lesson SET title = '第一个单元测试', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从金字塔到第一个测试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-first-test';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-structure', '一个测试的四个阶段', 3,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从金字塔到第一个测试'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-structure');
UPDATE lesson SET title = '一个测试的四个阶段', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从金字塔到第一个测试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-structure';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-assertions', '断言的选择', 1,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '断言：把预期写清楚'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-assertions');
UPDATE lesson SET title = '断言的选择', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '断言：把预期写清楚')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-assertions';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-assertj', '流式断言与可读性', 2,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '断言：把预期写清楚'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-assertj');
UPDATE lesson SET title = '流式断言与可读性', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '断言：把预期写清楚')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-assertj';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-exception-assert', '异常与超时断言', 3,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '断言：把预期写清楚'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-exception-assert');
UPDATE lesson SET title = '异常与超时断言', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '断言：把预期写清楚')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-exception-assert';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-parameterized', '参数化测试', 1,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数化与边界'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-parameterized');
UPDATE lesson SET title = '参数化测试', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '参数化与边界')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-parameterized';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-boundary', '边界值与等价类', 2,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数化与边界'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-boundary');
UPDATE lesson SET title = '边界值与等价类', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '参数化与边界')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-boundary';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-test-data', '测试数据与夹具', 3,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数化与边界'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-test-data');
UPDATE lesson SET title = '测试数据与夹具', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '参数化与边界')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-test-data';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-lifecycle', '生命周期与作用域', 1,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '生命周期与隔离'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-lifecycle');
UPDATE lesson SET title = '生命周期与作用域', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '生命周期与隔离')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-lifecycle';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-isolation', '测试隔离与顺序无关', 2,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '生命周期与隔离'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-isolation');
UPDATE lesson SET title = '测试隔离与顺序无关', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '生命周期与隔离')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-isolation';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-fixture-design', '夹具复用与污染', 3,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '生命周期与隔离'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-fixture-design');
UPDATE lesson SET title = '夹具复用与污染', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '生命周期与隔离')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-fixture-design';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-testability', '可测性的设计', 1,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '替身之前：先把可测性做出来'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-testability');
UPDATE lesson SET title = '可测性的设计', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '替身之前：先把可测性做出来')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-testability';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-clock-random', '时间、随机与 UUID', 2,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '替身之前：先把可测性做出来'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-clock-random');
UPDATE lesson SET title = '时间、随机与 UUID', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '替身之前：先把可测性做出来')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-clock-random';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-naming', '测试命名', 1,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组织与命名'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-naming');
UPDATE lesson SET title = '测试命名', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '组织与命名')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-naming';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-nested', '嵌套结构与场景组织', 2,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组织与命名'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-nested');
UPDATE lesson SET title = '嵌套结构与场景组织', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '组织与命名')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-nested';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-coverage', '覆盖率怎么读', 1,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '覆盖率与质量'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-coverage');
UPDATE lesson SET title = '覆盖率怎么读', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '覆盖率与质量')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-coverage';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-flaky', '不稳定测试', 2,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '覆盖率与质量'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-flaky');
UPDATE lesson SET title = '不稳定测试', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '覆盖率与质量')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-flaky';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-tags', '标签与分组执行', 1,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '让它跑在流水线里'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-tags');
UPDATE lesson SET title = '标签与分组执行', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '让它跑在流水线里')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-tags';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'junit-report', '报告与失败定位', 2,
       'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '让它跑在流水线里'
WHERE co.slug = 'junit-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'junit-report');
UPDATE lesson SET title = '报告与失败定位', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '让它跑在流水线里')
WHERE course_id = (SELECT id FROM course WHERE slug = 'junit-basics') AND slug = 'junit-report';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '金字塔不是一条教条，它描述的是一份预算怎么分配：反馈速度。单元测试毫秒级，集成测试秒级，端到端测试分钟级。一支团队每天能提交多少次代码、能承受多久的等待，直接决定了这个比例该长什么样，而不是「业界说 70/20/10 所以照抄」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '金字塔不是一条教条，它描述的是一份预算怎么分配：反馈速度。单元测试毫秒级，集成测试秒级，端到端测试分钟级。一支团队每天能提交多少次代码、能承受多久的等待，直接决定了这个比例该长什么样，而不是「业界说 70/20/10 所以照抄」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一个真正的单元测试：不起容器，毫秒级',
       'class PriceCalculatorTest {

    private final PriceCalculator calc = new PriceCalculator();

    @Test
    void 满三百减五十() {
        // 没有 Spring，没有数据库，没有网络
        BigDecimal total = calc.applyCoupon(new BigDecimal("320.00"));
        assertEquals(new BigDecimal("270.00"), total);
    }
}

// 同一个类如果写法是 PriceCalculator 内部 new 了 HttpClient、
// 又调了 LocalDate.now()，这个测试就写不出来了——
// 那时的瓶颈不是测试框架，是设计。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一个真正的单元测试：不起容器，毫秒级', body_md = 'class PriceCalculatorTest {

    private final PriceCalculator calc = new PriceCalculator();

    @Test
    void 满三百减五十() {
        // 没有 Spring，没有数据库，没有网络
        BigDecimal total = calc.applyCoupon(new BigDecimal("320.00"));
        assertEquals(new BigDecimal("270.00"), total);
    }
}

// 同一个类如果写法是 PriceCalculator 内部 new 了 HttpClient、
// 又调了 LocalDate.now()，这个测试就写不出来了——
// 那时的瓶颈不是测试框架，是设计。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '金字塔倒过来叫「冰淇淋筒」：手工点测最多、集成次之、单元测试几乎没有。它的问题不是「测得少」，而是反馈闭环太长——一个拼写错误要等到部署到测试环境、人工点开页面才能发现，修一次的成本是单元测试的几十倍。判断自己是不是冰淇淋筒，看一个指标就够：跑一次全量测试要多久。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '金字塔倒过来叫「冰淇淋筒」：手工点测最多、集成次之、单元测试几乎没有。它的问题不是「测得少」，而是反馈闭环太长——一个拼写错误要等到部署到测试环境、人工点开页面才能发现，修一次的成本是单元测试的几十倍。判断自己是不是冰淇淋筒，看一个指标就够：跑一次全量测试要多久。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三层测试的取舍',
       '| 层次 | 数量级 | 单次耗时 | 稳定性 | 最擅长抓什么 |
| --- | --- | --- | --- | --- |
| 单元 | 数百到数千 | 毫秒 | 高 | 分支逻辑、边界、算法 |
| 集成 | 数十到上百 | 秒 | 中 | 序列化、SQL、事务、过滤器 |
| 端到端 | 个位数到十几 | 分钟 | 低 | 关键链路是否整体通 |
| 手工 | 越少越好 | 人工 | 最低 | 视觉与探索性验证 |

越往下越慢、越脆、越贵，所以「能在上层发现的 bug 就别漏到下层」这句话要反过来说：能在下层发现的问题，绝不要留到上层去发现。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三层测试的取舍', body_md = '| 层次 | 数量级 | 单次耗时 | 稳定性 | 最擅长抓什么 |
| --- | --- | --- | --- | --- |
| 单元 | 数百到数千 | 毫秒 | 高 | 分支逻辑、边界、算法 |
| 集成 | 数十到上百 | 秒 | 中 | 序列化、SQL、事务、过滤器 |
| 端到端 | 个位数到十几 | 分钟 | 低 | 关键链路是否整体通 |
| 手工 | 越少越好 | 人工 | 最低 | 视觉与探索性验证 |

越往下越慢、越脆、越贵，所以「能在上层发现的 bug 就别漏到下层」这句话要反过来说：能在下层发现的问题，绝不要留到上层去发现。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别用覆盖率倒推金字塔',
       '覆盖率只统计「被执行的代码」，不区分是哪一层执行的。一堆端到端测试也能把覆盖率顶到 80%，但反馈还是要跑十分钟。该测什么由风险决定，不由数字决定。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别用覆盖率倒推金字塔', body_md = '覆盖率只统计「被执行的代码」，不区分是哪一层执行的。一堆端到端测试也能把覆盖率顶到 80%，但反馈还是要跑十分钟。该测什么由风险决定，不由数字决定。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'test-pyramid') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JUnit 5 由三部分组成：`junit-jupiter-api` 提供注解和断言（编译期），`junit-jupiter-engine` 负责执行（运行期），`junit-platform` 负责发现测试并和各种构建工具对接。日常只需要引 `junit-jupiter` 这一个聚合依赖，它会把前两个带上。这也是为什么在代码里只能看到 api 的类，运行时却能跑起来。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JUnit 5 由三部分组成：`junit-jupiter-api` 提供注解和断言（编译期），`junit-jupiter-engine` 负责执行（运行期），`junit-platform` 负责发现测试并和各种构建工具对接。日常只需要引 `junit-jupiter` 这一个聚合依赖，它会把前两个带上。这也是为什么在代码里只能看到 api 的类，运行时却能跑起来。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, 'pom.xml：测试依赖与插件',
       '<dependency>
  <groupId>org.junit.jupiter</groupId>
  <artifactId>junit-jupiter</artifactId>
  <version>5.10.2</version>
  <scope>test</scope>
</dependency>

<plugin>
  <groupId>org.apache.maven.plugins</groupId>
  <artifactId>maven-surefire-plugin</artifactId>
  <version>3.2.5</version>
</plugin>

// Spring Boot 项目里这些版本都由 parent 管好了，
// 直接写 junit-jupiter 和 mockito-core 不带 version 即可。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = 'pom.xml：测试依赖与插件', body_md = '<dependency>
  <groupId>org.junit.jupiter</groupId>
  <artifactId>junit-jupiter</artifactId>
  <version>5.10.2</version>
  <scope>test</scope>
</dependency>

<plugin>
  <groupId>org.apache.maven.plugins</groupId>
  <artifactId>maven-surefire-plugin</artifactId>
  <version>3.2.5</version>
</plugin>

// Spring Boot 项目里这些版本都由 parent 管好了，
// 直接写 junit-jupiter 和 mockito-core 不带 version 即可。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '写一个测试方法只需要 `@Test`。方法必须是非私有的、非静态的、返回 `void`。JUnit 5 允许包级私有（不写 `public`），这一点比 JUnit 4 宽松，也让测试类的可见性可以收紧到包内。方法名不受 `test` 前缀约束——JUnit 5 靠注解发现，不靠命名约定，所以可以直接用中文或完整句子命名。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '写一个测试方法只需要 `@Test`。方法必须是非私有的、非静态的、返回 `void`。JUnit 5 允许包级私有（不写 `public`），这一点比 JUnit 4 宽松，也让测试类的可见性可以收紧到包内。方法名不受 `test` 前缀约束——JUnit 5 靠注解发现，不靠命名约定，所以可以直接用中文或完整句子命名。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, 'java', '最小可运行测试',
       'import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class GreetingTest {

    @Test
    void 空名字时使用默认称呼() {
        Greeting g = new Greeting();
        assertEquals("你好，访客", g.hello(""));
    }
}

// 断言失败时的输出：
// org.opentest4j.AssertionFailedError:
//   expected: <你好，访客> but was: <你好，>
//   at GreetingTest.空名字时使用默认称呼(GreetingTest.java:12)', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '最小可运行测试', body_md = 'import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class GreetingTest {

    @Test
    void 空名字时使用默认称呼() {
        Greeting g = new Greeting();
        assertEquals("你好，访客", g.hello(""));
    }
}

// 断言失败时的输出：
// org.opentest4j.AssertionFailedError:
//   expected: <你好，访客> but was: <你好，>
//   at GreetingTest.空名字时使用默认称呼(GreetingTest.java:12)'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '断言参数顺序反了会骗人',
       '`assertEquals(actual, expected)` 编译得过、测试也过，但失败信息会把两者对调，读报的人会以为「实现返回了期望值」。JUnit 5 的签名是 `assertEquals(expected, actual)`，IDE 补全时容易顺手写反，好在失败信息里的 `expected:` / `but was:` 标签能帮你二次确认。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '断言参数顺序反了会骗人', body_md = '`assertEquals(actual, expected)` 编译得过、测试也过，但失败信息会把两者对调，读报的人会以为「实现返回了期望值」。JUnit 5 的签名是 `assertEquals(expected, actual)`，IDE 补全时容易顺手写反，好在失败信息里的 `expected:` / `but was:` 标签能帮你二次确认。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-first-test') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '经典说法是 Arrange-Act-Assert 三段：准备、执行、断言。工程上还要补上第四段——清理，尤其是涉及临时文件、数据库、静态状态的时候。四段之间用空行隔开，比写注释更有效：读的人一眼就能看出哪几行是准备、哪一行是被测行为。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '经典说法是 Arrange-Act-Assert 三段：准备、执行、断言。工程上还要补上第四段——清理，尤其是涉及临时文件、数据库、静态状态的时候。四段之间用空行隔开，比写注释更有效：读的人一眼就能看出哪几行是准备、哪一行是被测行为。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '四段式：准备、执行、断言、清理',
       'class OrderServiceTest {

    @Test
    void 会员下单打九折() {
        // Arrange：只准备这次关心的东西
        User member = User.member("u-1");
        OrderService service = new OrderService(new FixedClock());

        // Act：只调用一次
        Order order = service.place(member, List.of(item("A", 100)));

        // Assert：断言可观察的结果
        assertEquals(new BigDecimal("90.00"), order.total());

        // 没有共享状态，所以清理段为空；
        // 如果这里 new 了临时文件，就在 finally 里删掉
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '四段式：准备、执行、断言、清理', body_md = 'class OrderServiceTest {

    @Test
    void 会员下单打九折() {
        // Arrange：只准备这次关心的东西
        User member = User.member("u-1");
        OrderService service = new OrderService(new FixedClock());

        // Act：只调用一次
        Order order = service.place(member, List.of(item("A", 100)));

        // Assert：断言可观察的结果
        assertEquals(new BigDecimal("90.00"), order.total());

        // 没有共享状态，所以清理段为空；
        // 如果这里 new 了临时文件，就在 finally 里删掉
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '一个测试只做一次 Act。连续调用两次被测方法再一起断言，失败时你无法区分是第一次错了还是第二次错了，调试成本翻倍。如果确实要验证「连续操作」的语义（比如状态机、缓存二次命中），那就把它当成一个场景来写，并在测试名里说明这是连续行为。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '一个测试只做一次 Act。连续调用两次被测方法再一起断言，失败时你无法区分是第一次错了还是第二次错了，调试成本翻倍。如果确实要验证「连续操作」的语义（比如状态机、缓存二次命中），那就把它当成一个场景来写，并在测试名里说明这是连续行为。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常见结构问题与改法',
       '| 症状 | 为什么会痛 | 改法 |
| --- | --- | --- |
| 一个测试里 8 个 assertEquals | 第一处失败就中断，后面的信息全丢 | 换 assertAll，或拆成多个测试 |
| 准备段 30 行 | 真正的意图被淹没 | 提到 @BeforeEach 或抽测试数据 Builder |
| 用注释解释断言 | 说明断言没写清 | 把解释写进断言消息 |
| 测试里 sleep 等异步 | 时间一到就随机红 | 用轮询等待（Awaitility） |

判断标准很朴素：半年后的你，只看测试名和断言，能不能说出这个测试在保护什么。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见结构问题与改法', body_md = '| 症状 | 为什么会痛 | 改法 |
| --- | --- | --- |
| 一个测试里 8 个 assertEquals | 第一处失败就中断，后面的信息全丢 | 换 assertAll，或拆成多个测试 |
| 准备段 30 行 | 真正的意图被淹没 | 提到 @BeforeEach 或抽测试数据 Builder |
| 用注释解释断言 | 说明断言没写清 | 把解释写进断言消息 |
| 测试里 sleep 等异步 | 时间一到就随机红 | 用轮询等待（Awaitility） |

判断标准很朴素：半年后的你，只看测试名和断言，能不能说出这个测试在保护什么。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '断言消息写「因为」不写「失败」',
       '`assertEquals(90, total, "会员价应为九折")` 比 `"断言失败"` 有用得多——CI 上没人会去翻代码，消息本身就是唯一线索。写清楚「期望什么」和「为什么是这个期望」，比写「这里出错了」省下的是排查时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '断言消息写「因为」不写「失败」', body_md = '`assertEquals(90, total, "会员价应为九折")` 比 `"断言失败"` 有用得多——CI 上没人会去翻代码，消息本身就是唯一线索。写清楚「期望什么」和「为什么是这个期望」，比写「这里出错了」省下的是排查时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-structure') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '断言的第一原则是「失败信息要能直接指向问题」。`assertEquals` 会打印期望值与实际值，`assertTrue` 只打印一个 false——后者等于把排查工作完整地留给了读报的人。能用专用断言就别用布尔断言，这是选择断言时唯一需要记的规则。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '断言的第一原则是「失败信息要能直接指向问题」。`assertEquals` 会打印期望值与实际值，`assertTrue` 只打印一个 false——后者等于把排查工作完整地留给了读报的人。能用专用断言就别用布尔断言，这是选择断言时唯一需要记的规则。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '按类型选断言',
       '// 对象：走 equals，失败时打印两个值
assertEquals(expected, actual);

// 浮点：必须给容差，否则 0.1+0.2 会挂
assertEquals(0.3, 0.1 + 0.2, 1e-9);

// 数组：不能直接 assertEquals，比的是引用
assertArrayEquals(new int[]{1, 2}, actual);

// 空值
assertNull(maybe);
assertNotNull(found, "按 id 查不到用户");

// 布尔：优先用更具体的断言代替
assertTrue(list.isEmpty());        // 不如
assertThat(list).isEmpty();        // 失败时能打印整个 list

// 多断言一起跑：全部执行完再汇总报错
assertAll(
    () -> assertEquals("张三", user.name()),
    () -> assertEquals(18, user.age()),
    () -> assertTrue(user.active())
);', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '按类型选断言', body_md = '// 对象：走 equals，失败时打印两个值
assertEquals(expected, actual);

// 浮点：必须给容差，否则 0.1+0.2 会挂
assertEquals(0.3, 0.1 + 0.2, 1e-9);

// 数组：不能直接 assertEquals，比的是引用
assertArrayEquals(new int[]{1, 2}, actual);

// 空值
assertNull(maybe);
assertNotNull(found, "按 id 查不到用户");

// 布尔：优先用更具体的断言代替
assertTrue(list.isEmpty());        // 不如
assertThat(list).isEmpty();        // 失败时能打印整个 list

// 多断言一起跑：全部执行完再汇总报错
assertAll(
    () -> assertEquals("张三", user.name()),
    () -> assertEquals(18, user.age()),
    () -> assertTrue(user.active())
);'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`assertAll` 的价值在故障定位：普通断言遇到第一个失败就抛异常，剩下六个断言根本没执行，你不知道是「只错一处」还是「全错」。`assertAll` 会把所有失败收集成 `MultipleFailuresError` 一起报出来，一次就能看到完整的问题清单。代价是它要求每条断言包在 lambda 里，写起来略啰嗦。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`assertAll` 的价值在故障定位：普通断言遇到第一个失败就抛异常，剩下六个断言根本没执行，你不知道是「只错一处」还是「全错」。`assertAll` 会把所有失败收集成 `MultipleFailuresError` 一起报出来，一次就能看到完整的问题清单。代价是它要求每条断言包在 lambda 里，写起来略啰嗦。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '断言失效的典型写法',
       '| 写法 | 问题 | 改成 |
| --- | --- | --- |
| assertTrue(a.equals(b)) | 失败只有 false，无值可看 | assertEquals(b, a) |
| assertEquals(0.3, sum) | 浮点误差导致偶发失败 | 加 delta |
| assertNotNull(x); x.foo() | 空指针会把真实原因盖掉 | assertNotNull 带消息，或先断言非空再取值 |
| 断言写在 try 里 | 异常被吞，测试假绿 | 用 assertThrows |

「假绿」比「假红」危险得多：红色的测试至少有人在看，绿色的假象会一路带到线上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '断言失效的典型写法', body_md = '| 写法 | 问题 | 改成 |
| --- | --- | --- |
| assertTrue(a.equals(b)) | 失败只有 false，无值可看 | assertEquals(b, a) |
| assertEquals(0.3, sum) | 浮点误差导致偶发失败 | 加 delta |
| assertNotNull(x); x.foo() | 空指针会把真实原因盖掉 | assertNotNull 带消息，或先断言非空再取值 |
| 断言写在 try 里 | 异常被吞，测试假绿 | 用 assertThrows |

「假绿」比「假红」危险得多：红色的测试至少有人在看，绿色的假象会一路带到线上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要在断言里做业务计算',
       '`assertEquals(price * 0.9, actual)` 把被测逻辑复制进了断言——两边同时算错就测不出来。期望值应该是手写的常量（`new BigDecimal("90.00")`），它的作用就是给实现一个独立的、不共享逻辑的对照答案。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要在断言里做业务计算', body_md = '`assertEquals(price * 0.9, actual)` 把被测逻辑复制进了断言——两边同时算错就测不出来。期望值应该是手写的常量（`new BigDecimal("90.00")`），它的作用就是给实现一个独立的、不共享逻辑的对照答案。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertions') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'AssertJ 把断言写成链式调用，最大的好处是集合断言的失败信息。JUnit 原生 `assertEquals(list1, list2)` 失败时会把两个 list 平铺打印，元素一多就完全看不出差异在哪；AssertJ 会明确指出「期望包含 [A, B]，实际缺少 B、多出 C」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'AssertJ 把断言写成链式调用，最大的好处是集合断言的失败信息。JUnit 原生 `assertEquals(list1, list2)` 失败时会把两个 list 平铺打印，元素一多就完全看不出差异在哪；AssertJ 会明确指出「期望包含 [A, B]，实际缺少 B、多出 C」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '集合断言：顺序敏感与不敏感要显式选',
       'import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.tuple;

// 顺序敏感
assertThat(ids).containsExactly(3L, 1L, 2L);

// 只关心内容，不关心顺序
assertThat(ids).containsExactlyInAnyOrder(1L, 2L, 3L);

// 只关心包含，不关心多余元素
assertThat(ids).contains(1L);

// 对象列表：只比某几个字段，避免整对象比较被无关字段干扰
assertThat(users)
    .extracting(User::name, User::age)
    .containsExactly(tuple("张三", 18), tuple("李四", 20));

// 异常：链式写法自带「哪个调用抛的」上下文
assertThatThrownBy(() -> service.withdraw(-1))
    .isInstanceOf(IllegalArgumentException.class)
    .hasMessageContaining("金额必须为正");', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '集合断言：顺序敏感与不敏感要显式选', body_md = 'import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.tuple;

// 顺序敏感
assertThat(ids).containsExactly(3L, 1L, 2L);

// 只关心内容，不关心顺序
assertThat(ids).containsExactlyInAnyOrder(1L, 2L, 3L);

// 只关心包含，不关心多余元素
assertThat(ids).contains(1L);

// 对象列表：只比某几个字段，避免整对象比较被无关字段干扰
assertThat(users)
    .extracting(User::name, User::age)
    .containsExactly(tuple("张三", 18), tuple("李四", 20));

// 异常：链式写法自带「哪个调用抛的」上下文
assertThatThrownBy(() -> service.withdraw(-1))
    .isInstanceOf(IllegalArgumentException.class)
    .hasMessageContaining("金额必须为正");'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`extracting` 是对象列表断言的关键工具。直接比整个 `User` 对象，会因为 `createdAt`、`version` 这类无关字段变化而红，维护成本很高；只提取你真正关心的字段，测试表达的就是「这几列应该是什么」，将来实体加字段也不会误伤。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`extracting` 是对象列表断言的关键工具。直接比整个 `User` 对象，会因为 `createdAt`、`version` 这类无关字段变化而红，维护成本很高；只提取你真正关心的字段，测试表达的就是「这几列应该是什么」，将来实体加字段也不会误伤。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '两套断言的信息量对比',
       '| 场景 | JUnit 原生 | AssertJ |
| --- | --- | --- |
| 列表缺元素 | 两个 list 平铺打印 | 明确指出缺少哪一项 |
| 对象字段不符 | 整个 toString 对比 | 指出哪个属性、期望与实际 |
| 异常消息 | 需手动取 getMessage 再断言 | hasMessageContaining 一步到位 |
| 嵌套属性 | 逐层取值再断言 | extracting / returns 直接下钻 |

信息量的差距在 CI 上会被放大：没有 IDE 跳转，只有一段日志。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两套断言的信息量对比', body_md = '| 场景 | JUnit 原生 | AssertJ |
| --- | --- | --- |
| 列表缺元素 | 两个 list 平铺打印 | 明确指出缺少哪一项 |
| 对象字段不符 | 整个 toString 对比 | 指出哪个属性、期望与实际 |
| 异常消息 | 需手动取 getMessage 再断言 | hasMessageContaining 一步到位 |
| 嵌套属性 | 逐层取值再断言 | extracting / returns 直接下钻 |

信息量的差距在 CI 上会被放大：没有 IDE 跳转，只有一段日志。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '一个项目只用一套风格',
       'JUnit 原生断言和 AssertJ 混用不会报错，但读代码的人要在两种心智模型间切换。常见约定是「断言用 AssertJ，异常与超时用 JUnit」——因为 `assertThrows` 返回异常对象继续断言的能力确实更方便。定下来就写进规范，别让每个人各写一套。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '一个项目只用一套风格', body_md = 'JUnit 原生断言和 AssertJ 混用不会报错，但读代码的人要在两种心智模型间切换。常见约定是「断言用 AssertJ，异常与超时用 JUnit」——因为 `assertThrows` 返回异常对象继续断言的能力确实更方便。定下来就写进规范，别让每个人各写一套。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-assertj') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '验证异常不要用 try-catch 加 `fail()`。那种写法有两个问题：一是被测代码没抛异常时 `fail()` 抛出的位置在 catch 之外，报错信息很绕；二是抛了别的异常类型时，`catch (IllegalArgumentException e)` 抓不到，异常会直接冒出去，看起来像测试框架崩了而不是断言失败。`assertThrows` 把这两件事都处理好了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '验证异常不要用 try-catch 加 `fail()`。那种写法有两个问题：一是被测代码没抛异常时 `fail()` 抛出的位置在 catch 之外，报错信息很绕；二是抛了别的异常类型时，`catch (IllegalArgumentException e)` 抓不到，异常会直接冒出去，看起来像测试框架崩了而不是断言失败。`assertThrows` 把这两件事都处理好了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '异常断言：类型、消息、附带字段',
       '// 最简：只断言类型
assertThrows(IllegalArgumentException.class,
             () -> service.withdraw(new BigDecimal("-1")));

// 拿返回值继续断言细节
var ex = assertThrows(InsufficientBalanceException.class,
                      () -> service.withdraw(new BigDecimal("999")));
assertEquals(new BigDecimal("10.00"), ex.shortfall());

// 断言「这个调用没有抛异常」
assertDoesNotThrow(() -> service.withdraw(new BigDecimal("1")));

// 超时：4 秒内必须返回
assertTimeout(Duration.ofSeconds(4), () -> client.fetch("slow-api"));

// 超时且要求立即中断（会另起线程执行）
assertTimeoutPreemptively(Duration.ofSeconds(4),
                          () -> client.fetch("slow-api"));', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '异常断言：类型、消息、附带字段', body_md = '// 最简：只断言类型
assertThrows(IllegalArgumentException.class,
             () -> service.withdraw(new BigDecimal("-1")));

// 拿返回值继续断言细节
var ex = assertThrows(InsufficientBalanceException.class,
                      () -> service.withdraw(new BigDecimal("999")));
assertEquals(new BigDecimal("10.00"), ex.shortfall());

// 断言「这个调用没有抛异常」
assertDoesNotThrow(() -> service.withdraw(new BigDecimal("1")));

// 超时：4 秒内必须返回
assertTimeout(Duration.ofSeconds(4), () -> client.fetch("slow-api"));

// 超时且要求立即中断（会另起线程执行）
assertTimeoutPreemptively(Duration.ofSeconds(4),
                          () -> client.fetch("slow-api"));'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`assertTimeout` 和 `assertTimeoutPreemptively` 的差别是语义级的：前者等被测代码跑完再判断「是否超时」，即使超时了也让它继续跑；后者到点就中断。代价是 `preemptively` 版本把代码放到另一个线程执行，依赖 `ThreadLocal` 的东西（事务上下文、安全上下文、MDC 日志）在那个线程里是空的，很容易出现「单独跑没问题、加上超时断言就报空指针」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`assertTimeout` 和 `assertTimeoutPreemptively` 的差别是语义级的：前者等被测代码跑完再判断「是否超时」，即使超时了也让它继续跑；后者到点就中断。代价是 `preemptively` 版本把代码放到另一个线程执行，依赖 `ThreadLocal` 的东西（事务上下文、安全上下文、MDC 日志）在那个线程里是空的，很容易出现「单独跑没问题、加上超时断言就报空指针」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '异常断言的三种写法',
       '| 写法 | 能否断言消息 | 能否断言附带字段 | 非预期异常的表现 |
| --- | --- | --- | --- |
| try-catch + fail() | 能 | 能 | 直接冒出，看起来像框架错误 |
| @Test(expected=...)（JUnit 4） | 不能 | 不能 | 位置模糊 |
| assertThrows（JUnit 5） | 能 | 能（返回异常对象） | 明确报「期望抛 X 但没抛」 |

`@Test(expected=...)` 还有一个隐患：它只要求方法内**任意位置**抛了该异常，前面几行准备代码抛出的同类异常也会让测试变绿。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '异常断言的三种写法', body_md = '| 写法 | 能否断言消息 | 能否断言附带字段 | 非预期异常的表现 |
| --- | --- | --- | --- |
| try-catch + fail() | 能 | 能 | 直接冒出，看起来像框架错误 |
| @Test(expected=...)（JUnit 4） | 不能 | 不能 | 位置模糊 |
| assertThrows（JUnit 5） | 能 | 能（返回异常对象） | 明确报「期望抛 X 但没抛」 |

`@Test(expected=...)` 还有一个隐患：它只要求方法内**任意位置**抛了该异常，前面几行准备代码抛出的同类异常也会让测试变绿。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '异常消息断言用 contains 不用 equals',
       '消息里常带动态内容（id、金额、时间戳），写全等会脆得一碰就红。用 `hasMessageContaining("余额不足")` 锁定语义即可。但反过来，如果这条消息是给前端展示的契约，那就该写全等，并把它当成契约测试来维护。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '异常消息断言用 contains 不用 equals', body_md = '消息里常带动态内容（id、金额、时间戳），写全等会脆得一碰就红。用 `hasMessageContaining("余额不足")` 锁定语义即可。但反过来，如果这条消息是给前端展示的契约，那就该写全等，并把它当成契约测试来维护。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-exception-assert') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '同一段逻辑要验多组输入时，复制十个测试方法是最差的选择：改一处逻辑要改十处，漏改一处就有一组悄悄失效。`@ParameterizedTest` 让你写一次结构、给一张数据表，每组数据在报告里是独立一条用例——失败时能精确知道是哪组输入挂了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '同一段逻辑要验多组输入时，复制十个测试方法是最差的选择：改一处逻辑要改十处，漏改一处就有一组悄悄失效。`@ParameterizedTest` 让你写一次结构、给一张数据表，每组数据在报告里是独立一条用例——失败时能精确知道是哪组输入挂了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三种数据源',
       '// 1. 单值：适合「一个输入一个期望」的简单枚举
@ParameterizedTest
@ValueSource(strings = {"", " ", "\t"})
void 空白输入视为无效(String input) {
    assertFalse(Validator.isValidName(input));
}

// 2. CSV：最常用，一行一组，逗号分隔
@ParameterizedTest(name = "金额 {0} 期望等级 {1}")
@CsvSource({
    "0,      NONE",
    "99.99,  BASIC",
    "100,    SILVER",
    "1000,   GOLD"
})
void 按金额分级(BigDecimal amount, Level expected) {
    assertEquals(expected, Level.of(amount));
}

// 3. 方法源：数据需要构造对象时用这个
@ParameterizedTest
@MethodSource("badOrders")
void 非法订单被拒(Order order, String reason) {
    assertThatThrownBy(() -> service.place(order))
        .hasMessageContaining(reason);
}

static Stream<Arguments> badOrders() {
    return Stream.of(
        arguments(orderWithNoItems(), "至少一件商品"),
        arguments(orderWithNegativeQty(), "数量必须为正"));
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三种数据源', body_md = '// 1. 单值：适合「一个输入一个期望」的简单枚举
@ParameterizedTest
@ValueSource(strings = {"", " ", "\t"})
void 空白输入视为无效(String input) {
    assertFalse(Validator.isValidName(input));
}

// 2. CSV：最常用，一行一组，逗号分隔
@ParameterizedTest(name = "金额 {0} 期望等级 {1}")
@CsvSource({
    "0,      NONE",
    "99.99,  BASIC",
    "100,    SILVER",
    "1000,   GOLD"
})
void 按金额分级(BigDecimal amount, Level expected) {
    assertEquals(expected, Level.of(amount));
}

// 3. 方法源：数据需要构造对象时用这个
@ParameterizedTest
@MethodSource("badOrders")
void 非法订单被拒(Order order, String reason) {
    assertThatThrownBy(() -> service.place(order))
        .hasMessageContaining(reason);
}

static Stream<Arguments> badOrders() {
    return Stream.of(
        arguments(orderWithNoItems(), "至少一件商品"),
        arguments(orderWithNegativeQty(), "数量必须为正"));
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`@CsvSource` 有两个细节容易踩：一是空字符串要用 `` 表示（两个单引号），直接留空会被当成 null，如果方法参数是 `String` 且不接受 null 就会报参数绑定失败；二是确实要传 null 时，用 `@NullSource` 或 `nullValues` 属性显式声明，不要靠留空猜。`@CsvSource(delimiter = ''|'')` 可以在数据里含逗号时换分隔符。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`@CsvSource` 有两个细节容易踩：一是空字符串要用 `` 表示（两个单引号），直接留空会被当成 null，如果方法参数是 `String` 且不接受 null 就会报参数绑定失败；二是确实要传 null 时，用 `@NullSource` 或 `nullValues` 属性显式声明，不要靠留空猜。`@CsvSource(delimiter = ''|'')` 可以在数据里含逗号时换分隔符。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '数据源注解怎么选',
       '| 注解 | 数据形态 | 适用场景 |
| --- | --- | --- |
| @ValueSource | 单值数组 | 只验一个输入，期望固定 |
| @CsvSource | 内联表格 | 输入输出成对，值简单 |
| @CsvFileSource | 外部 CSV | 数据量大、非技术人员维护 |
| @MethodSource | 代码构造 | 需要 new 对象、Stream 动态生成 |
| @EnumSource | 枚举 | 遍历枚举值的完备性 |

数据超过 20 行就该考虑挪到 CSV 文件：测试方法里塞一张大表，读起来像在看数据而不是看逻辑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '数据源注解怎么选', body_md = '| 注解 | 数据形态 | 适用场景 |
| --- | --- | --- |
| @ValueSource | 单值数组 | 只验一个输入，期望固定 |
| @CsvSource | 内联表格 | 输入输出成对，值简单 |
| @CsvFileSource | 外部 CSV | 数据量大、非技术人员维护 |
| @MethodSource | 代码构造 | 需要 new 对象、Stream 动态生成 |
| @EnumSource | 枚举 | 遍历枚举值的完备性 |

数据超过 20 行就该考虑挪到 CSV 文件：测试方法里塞一张大表，读起来像在看数据而不是看逻辑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '必须写 name 模板',
       '不写 `name` 时，报告里全是 `[1]`、`[2]`、`[3]`，失败了你得数第几行才知道是哪组数据。`@ParameterizedTest(name = "{index} → 金额 {0} 应为 {1}")` 会让报告自解释。这个习惯在 CI 上看日志时价值最大——你只有一行失败摘要，没有 IDE 的树形视图。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '必须写 name 模板', body_md = '不写 `name` 时，报告里全是 `[1]`、`[2]`、`[3]`，失败了你得数第几行才知道是哪组数据。`@ParameterizedTest(name = "{index} → 金额 {0} 应为 {1}")` 会让报告自解释。这个习惯在 CI 上看日志时价值最大——你只有一行失败摘要，没有 IDE 的树形视图。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-parameterized') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '穷举所有输入不可能，所以用两个技巧压缩用例：等价类划分——把行为相同的输入归成一类，每类只测一个代表；边界值分析——在类的交界处多取几个点，因为 off-by-one 几乎都发生在那儿。比如「满 100 减 10」，等价类是三段（<100、=100、>100），边界值是 99.99、100、100.01。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '穷举所有输入不可能，所以用两个技巧压缩用例：等价类划分——把行为相同的输入归成一类，每类只测一个代表；边界值分析——在类的交界处多取几个点，因为 off-by-one 几乎都发生在那儿。比如「满 100 减 10」，等价类是三段（<100、=100、>100），边界值是 99.99、100、100.01。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '边界三连：下边界、边界、上边界',
       '@ParameterizedTest(name = "金额 {0} → 折扣 {1}")
@CsvSource({
    "99.99,  0",      // 边界下方
    "100.00, 10",     // 边界本身
    "100.01, 10",     // 边界上方
    "0.00,   0"       // 下界
})
void 满百减十的边界(BigDecimal amount, int discount) {
    assertEquals(discount, Coupon.percentOff(amount));
}

// 金额比较用 compareTo，不要用 equals：
// new BigDecimal("100.0").equals(new BigDecimal("100.00")) == false
// 但 compareTo == 0。用 equals 会让边界测试莫名失败。
assertTrue(new BigDecimal("100.0")
    .compareTo(new BigDecimal("100.00")) == 0);', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '边界三连：下边界、边界、上边界', body_md = '@ParameterizedTest(name = "金额 {0} → 折扣 {1}")
@CsvSource({
    "99.99,  0",      // 边界下方
    "100.00, 10",     // 边界本身
    "100.01, 10",     // 边界上方
    "0.00,   0"       // 下界
})
void 满百减十的边界(BigDecimal amount, int discount) {
    assertEquals(discount, Coupon.percentOff(amount));
}

// 金额比较用 compareTo，不要用 equals：
// new BigDecimal("100.0").equals(new BigDecimal("100.00")) == false
// 但 compareTo == 0。用 equals 会让边界测试莫名失败。
assertTrue(new BigDecimal("100.0")
    .compareTo(new BigDecimal("100.00")) == 0);'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '字符串和集合的边界和数字不同，容易漏。字符串至少要覆盖：空串、单个空格、首尾空格、超长（比如 10000 字符）、含有 Unicode 组合字符或 emoji（长度计算会出错）、含有 SQL 或 HTML 特殊字符。集合要覆盖：null、空集合、单元素、恰好等于容量上限、超过容量上限。这些不是「想多了」，每一条都对应过真实事故。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '字符串和集合的边界和数字不同，容易漏。字符串至少要覆盖：空串、单个空格、首尾空格、超长（比如 10000 字符）、含有 Unicode 组合字符或 emoji（长度计算会出错）、含有 SQL 或 HTML 特殊字符。集合要覆盖：null、空集合、单元素、恰好等于容量上限、超过容量上限。这些不是「想多了」，每一条都对应过真实事故。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '按类型列边界清单',
       '| 类型 | 必须覆盖的点 |
| --- | --- |
| 数值 | 0、负数、最小值、最大值、精度边界 |
| 字符串 | 空串、空白、超长、Unicode、特殊符号 |
| 集合 | null、空、单元素、超容量 |
| 时间 | 闰年 2/29、月末、跨年、时区切换、夏令时 |
| 分页 | page=0、page 超出总页数、size=0、size 极大 |

时间那行尤其容易被忽略：`2024-02-29` 加一年应该得到 `2025-02-28`，很多日期库会抛异常或悄悄变成 `2025-03-01`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '按类型列边界清单', body_md = '| 类型 | 必须覆盖的点 |
| --- | --- |
| 数值 | 0、负数、最小值、最大值、精度边界 |
| 字符串 | 空串、空白、超长、Unicode、特殊符号 |
| 集合 | null、空、单元素、超容量 |
| 时间 | 闰年 2/29、月末、跨年、时区切换、夏令时 |
| 分页 | page=0、page 超出总页数、size=0、size 极大 |

时间那行尤其容易被忽略：`2024-02-29` 加一年应该得到 `2025-02-28`，很多日期库会抛异常或悄悄变成 `2025-03-01`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '浮点数永远加容差',
       '`assertEquals(0.3, 0.1 + 0.2)` 会失败，因为二进制浮点表示不出 0.3。测试里凡是 `double` 比较都写 delta：`assertEquals(0.3, sum, 1e-9)`。金额则根本不该用 double——用 `BigDecimal`，并且比较用 `compareTo` 而不是 `equals`，因为后者会比较 scale（小数位数），`100.0` 和 `100.00` 不相等。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '浮点数永远加容差', body_md = '`assertEquals(0.3, 0.1 + 0.2)` 会失败，因为二进制浮点表示不出 0.3。测试里凡是 `double` 比较都写 delta：`assertEquals(0.3, sum, 1e-9)`。金额则根本不该用 double——用 `BigDecimal`，并且比较用 `compareTo` 而不是 `equals`，因为后者会比较 scale（小数位数），`100.0` 和 `100.00` 不相等。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-boundary') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '测试数据的三种来源：内联（测试方法里直接 new）、外部文件（JSON / SQL / CSV）、构造器（Builder）。判据是「这个数据在这条测试里是不是重点」。是重点就内联，让读的人一眼看到；不是重点（只是为了让对象合法）就用 Builder 给默认值，只在需要的地方覆盖一两个字段。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '测试数据的三种来源：内联（测试方法里直接 new）、外部文件（JSON / SQL / CSV）、构造器（Builder）。判据是「这个数据在这条测试里是不是重点」。是重点就内联，让读的人一眼看到；不是重点（只是为了让对象合法）就用 Builder 给默认值，只在需要的地方覆盖一两个字段。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '测试数据 Builder：默认值 + 局部覆盖',
       'public final class UserBuilder {
    private String id = "u-default";
    private String name = "测试用户";
    private int age = 20;
    private boolean active = true;

    public static UserBuilder aUser() { return new UserBuilder(); }
    public UserBuilder withAge(int age) { this.age = age; return this; }
    public UserBuilder inactive() { this.active = false; return this; }

    public User build() {
        return new User(id, name, age, active);
    }
}

// 测试里只写这次关心的差异
@Test
void 未激活用户不能下单() {
    User u = UserBuilder.aUser().inactive().build();
    assertThrows(InactiveUserException.class, () -> service.place(u, cart()));
}

// 实体加字段时，只要 Builder 补一个默认值，
// 上百条测试不用改一行。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '测试数据 Builder：默认值 + 局部覆盖', body_md = 'public final class UserBuilder {
    private String id = "u-default";
    private String name = "测试用户";
    private int age = 20;
    private boolean active = true;

    public static UserBuilder aUser() { return new UserBuilder(); }
    public UserBuilder withAge(int age) { this.age = age; return this; }
    public UserBuilder inactive() { this.active = false; return this; }

    public User build() {
        return new User(id, name, age, active);
    }
}

// 测试里只写这次关心的差异
@Test
void 未激活用户不能下单() {
    User u = UserBuilder.aUser().inactive().build();
    assertThrows(InactiveUserException.class, () -> service.place(u, cart()));
}

// 实体加字段时，只要 Builder 补一个默认值，
// 上百条测试不用改一行。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'Builder 的默认值应该选「合法且无害」的那一档：状态是激活的、余额是够的、时间是有效的。这样每条测试只表达它关心的那一个变量，读测试的人不用在十行构造代码里找「到底哪个字段是这次的重点」。反过来说，如果某条测试必须把五个字段都改掉，那它测的可能是一个高耦合的对象，值得回头看看设计。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Builder 的默认值应该选「合法且无害」的那一档：状态是激活的、余额是够的、时间是有效的。这样每条测试只表达它关心的那一个变量，读测试的人不用在十行构造代码里找「到底哪个字段是这次的重点」。反过来说，如果某条测试必须把五个字段都改掉，那它测的可能是一个高耦合的对象，值得回头看看设计。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三种数据来源的取舍',
       '| 方式 | 优点 | 代价 | 适用 |
| --- | --- | --- | --- |
| 内联 new | 一目了然，无隐藏 | 对象一大就啰嗦 | 数据是测试重点 |
| Builder | 只写差异，抗字段变更 | 多一个类要维护 | 数据只是载体 |
| 外部文件 | 非技术人员可改，可复用 | 与代码脱节，改结构易失配 | 大数据量、契约样本 |
| 共享常量 | 减少重复 | 被改坏后污染所有测试 | 极少变动的固定值 |

共享可变对象是最危险的：一个测试改了它的字段，后面的测试全受影响，而且失败信息完全指不到真凶。共享数据要么不可变，要么每次返回新副本。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种数据来源的取舍', body_md = '| 方式 | 优点 | 代价 | 适用 |
| --- | --- | --- | --- |
| 内联 new | 一目了然，无隐藏 | 对象一大就啰嗦 | 数据是测试重点 |
| Builder | 只写差异，抗字段变更 | 多一个类要维护 | 数据只是载体 |
| 外部文件 | 非技术人员可改，可复用 | 与代码脱节，改结构易失配 | 大数据量、契约样本 |
| 共享常量 | 减少重复 | 被改坏后污染所有测试 | 极少变动的固定值 |

共享可变对象是最危险的：一个测试改了它的字段，后面的测试全受影响，而且失败信息完全指不到真凶。共享数据要么不可变，要么每次返回新副本。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要把生产数据直接当测试数据',
       '从线上导一份数据进测试库，看起来最真实，实际有三个坑：包含个人信息，合规上过不去；数据量大会让测试变慢；数据分布会随时间漂移，今天绿的测试明天可能红。要用真实分布，就脱敏后固化成小样本，并明确标注它的来源与生成时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要把生产数据直接当测试数据', body_md = '从线上导一份数据进测试库，看起来最真实，实际有三个坑：包含个人信息，合规上过不去；数据量大会让测试变慢；数据分布会随时间漂移，今天绿的测试明天可能红。要用真实分布，就脱敏后固化成小样本，并明确标注它的来源与生成时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-test-data') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JUnit 5 的默认行为是「每条测试方法都新建一个测试类实例」。这意味着实例字段天然隔离——一个测试改了它，下一个测试看到的是全新对象。代价是 `@BeforeAll` 只能用静态方法，因为它要在任何实例创建之前执行。理解这一条，就能解释一半「为什么我的字段值不对」的困惑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JUnit 5 的默认行为是「每条测试方法都新建一个测试类实例」。这意味着实例字段天然隔离——一个测试改了它，下一个测试看到的是全新对象。代价是 `@BeforeAll` 只能用静态方法，因为它要在任何实例创建之前执行。理解这一条，就能解释一半「为什么我的字段值不对」的困惑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '执行顺序与两种实例模式',
       'class LifecycleDemo {

    static Database db;

    @BeforeAll
    static void 全局一次() { db = Database.connect(); }

    @BeforeEach
    void 每条前() { db.truncate("orders"); }

    @Test
    void 测试一() { /* 独立的实例，独立的 db 状态 */ }

    @Test
    void 测试二() { }

    @AfterEach
    void 每条后() { }

    @AfterAll
    static void 全局一次收尾() { db.close(); }

    // 执行顺序：
    // BeforeAll → (BeforeEach → Test → AfterEach) × N → AfterAll
}

// 需要非静态的 BeforeAll 时，改用 PER_CLASS：
// @TestInstance(Lifecycle.PER_CLASS)
// 代价是所有测试共享同一个实例字段，隔离靠自觉。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '执行顺序与两种实例模式', body_md = 'class LifecycleDemo {

    static Database db;

    @BeforeAll
    static void 全局一次() { db = Database.connect(); }

    @BeforeEach
    void 每条前() { db.truncate("orders"); }

    @Test
    void 测试一() { /* 独立的实例，独立的 db 状态 */ }

    @Test
    void 测试二() { }

    @AfterEach
    void 每条后() { }

    @AfterAll
    static void 全局一次收尾() { db.close(); }

    // 执行顺序：
    // BeforeAll → (BeforeEach → Test → AfterEach) × N → AfterAll
}

// 需要非静态的 BeforeAll 时，改用 PER_CLASS：
// @TestInstance(Lifecycle.PER_CLASS)
// 代价是所有测试共享同一个实例字段，隔离靠自觉。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`@BeforeEach` 里放什么，有一条实用判据：只放「所有测试都需要的、且成本可接受的前置」。启动 Spring 容器、建数据库连接这类一次性的东西应该放 `@BeforeAll` 或干脆交给扩展；清空表、重置计数器这类「保证干净」的操作放 `@BeforeEach`。把慢操作放 `@BeforeEach`，测试数量一多，总时间会成倍膨胀。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`@BeforeEach` 里放什么，有一条实用判据：只放「所有测试都需要的、且成本可接受的前置」。启动 Spring 容器、建数据库连接这类一次性的东西应该放 `@BeforeAll` 或干脆交给扩展；清空表、重置计数器这类「保证干净」的操作放 `@BeforeEach`。把慢操作放 `@BeforeEach`，测试数量一多，总时间会成倍膨胀。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '注解的作用范围与代价',
       '| 注解 | 执行次数 | 是否必须 static | 典型用途 |
| --- | --- | --- | --- |
| @BeforeAll | 每类一次 | 是（PER_METHOD 下） | 起容器、建连接池、加载大文件 |
| @BeforeEach | 每方法一次 | 否 | 清数据、构造被测对象 |
| @AfterEach | 每方法一次 | 否 | 删临时文件、还原静态状态 |
| @AfterAll | 每类一次 | 是 | 关连接、停容器 |

注意 `@AfterEach` 在测试失败时**仍会执行**，所以清理逻辑放这里才可靠；写在测试方法末尾的清理代码，一旦断言失败就被跳过了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '注解的作用范围与代价', body_md = '| 注解 | 执行次数 | 是否必须 static | 典型用途 |
| --- | --- | --- | --- |
| @BeforeAll | 每类一次 | 是（PER_METHOD 下） | 起容器、建连接池、加载大文件 |
| @BeforeEach | 每方法一次 | 否 | 清数据、构造被测对象 |
| @AfterEach | 每方法一次 | 否 | 删临时文件、还原静态状态 |
| @AfterAll | 每类一次 | 是 | 关连接、停容器 |

注意 `@AfterEach` 在测试失败时**仍会执行**，所以清理逻辑放这里才可靠；写在测试方法末尾的清理代码，一旦断言失败就被跳过了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'PER_CLASS 会悄悄破坏隔离',
       '`@TestInstance(PER_CLASS)` 让 `@BeforeAll` 可以不写 static，写起来舒服，但同时也意味着实例字段在测试方法之间共享。一个测试给 `this.cache` 塞了数据，下一个测试就会看到。除非你确实需要「类级别的一次性资源 + 非静态访问」，否则别开这个开关。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'PER_CLASS 会悄悄破坏隔离', body_md = '`@TestInstance(PER_CLASS)` 让 `@BeforeAll` 可以不写 static，写起来舒服，但同时也意味着实例字段在测试方法之间共享。一个测试给 `this.cache` 塞了数据，下一个测试就会看到。除非你确实需要「类级别的一次性资源 + 非静态访问」，否则别开这个开关。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-lifecycle') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '好的测试满足三个「任意」：任意单独跑都能过、任意顺序跑都能过、并行跑也能过。违反其中任何一条，测试就从「保护网」变成了「噪音源」——你开始怀疑红色是不是真问题，最后干脆全部忽略。隔离性不是洁癖，它是测试可信度的前提。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '好的测试满足三个「任意」：任意单独跑都能过、任意顺序跑都能过、并行跑也能过。违反其中任何一条，测试就从「保护网」变成了「噪音源」——你开始怀疑红色是不是真问题，最后干脆全部忽略。隔离性不是洁癖，它是测试可信度的前提。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '依赖顺序的坏味道与修法',
       '// ❌ 坏味道：第二个测试依赖第一个的副作用
@Test
void 创建用户() {
    repo.save(new User("u-1"));
    assertEquals(1, repo.count());
}

@Test
void 查询用户() {
    // 这里假设上一条测试已经存了 u-1
    assertNotNull(repo.findById("u-1"));
}

// ✅ 修法：每条测试自己准备前提
@Test
void 查询已存在的用户() {
    repo.save(new User("u-1"));
    assertNotNull(repo.findById("u-1"));
}

// 单独跑第二条时，前者能过、后者必然失败——
// 这就是「测试顺序依赖」的暴露方式。
// 想主动检测：@TestMethodOrder(MethodOrderer.Random.class)', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '依赖顺序的坏味道与修法', body_md = '// ❌ 坏味道：第二个测试依赖第一个的副作用
@Test
void 创建用户() {
    repo.save(new User("u-1"));
    assertEquals(1, repo.count());
}

@Test
void 查询用户() {
    // 这里假设上一条测试已经存了 u-1
    assertNotNull(repo.findById("u-1"));
}

// ✅ 修法：每条测试自己准备前提
@Test
void 查询已存在的用户() {
    repo.save(new User("u-1"));
    assertNotNull(repo.findById("u-1"));
}

// 单独跑第二条时，前者能过、后者必然失败——
// 这就是「测试顺序依赖」的暴露方式。
// 想主动检测：@TestMethodOrder(MethodOrderer.Random.class)'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '隔离性被破坏时，症状往往很迷惑：本地全绿、CI 偶红；或者加了新测试之后，一个不相关的旧测试开始失败。三大高频共享状态是：数据库自增 id（不同测试数据混在一起，断言总数就对不上）、当前时间（跨零点、跨时区跑就变）、固定端口（并行时抢占）。这三样只要有一样没控制住，测试就会在某个莫名其妙的时刻背叛你。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '隔离性被破坏时，症状往往很迷惑：本地全绿、CI 偶红；或者加了新测试之后，一个不相关的旧测试开始失败。三大高频共享状态是：数据库自增 id（不同测试数据混在一起，断言总数就对不上）、当前时间（跨零点、跨时区跑就变）、固定端口（并行时抢占）。这三样只要有一样没控制住，测试就会在某个莫名其妙的时刻背叛你。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '隔离失败的典型症状',
       '| 症状 | 常见根因 | 修法 |
| --- | --- | --- |
| 单独跑绿，全量跑红 | 前面的测试留了脏数据 | 每条测试自建前提，或事务回滚 |
| 偶尔在凌晨失败 | 依赖了当天日期 | 注入固定 Clock |
| 并行时端口冲突 | 硬编码 8080 | 用 0 让系统分配随机端口 |
| 加了新测试后旧测试红 | 共享静态缓存 | 每类重置静态状态，或改为实例字段 |
| 断言总数不符 | 自增 id 或全表统计 | 断言用具体条件查，不用 count(*) |

「单独跑绿、全量跑红」出现一次就该停下来查，不要靠重跑掩盖。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '隔离失败的典型症状', body_md = '| 症状 | 常见根因 | 修法 |
| --- | --- | --- |
| 单独跑绿，全量跑红 | 前面的测试留了脏数据 | 每条测试自建前提，或事务回滚 |
| 偶尔在凌晨失败 | 依赖了当天日期 | 注入固定 Clock |
| 并行时端口冲突 | 硬编码 8080 | 用 0 让系统分配随机端口 |
| 加了新测试后旧测试红 | 共享静态缓存 | 每类重置静态状态，或改为实例字段 |
| 断言总数不符 | 自增 id 或全表统计 | 断言用具体条件查，不用 count(*) |

「单独跑绿、全量跑红」出现一次就该停下来查，不要靠重跑掩盖。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '用随机顺序主动暴露依赖',
       '`@TestMethodOrder(MethodOrderer.Random.class)` 会让每次执行的顺序不同。平时默认按方法名排序，恰好掩盖了很多隐式依赖；把随机顺序打开跑几天，那些「碰巧能过」的测试会自己浮出来。这不是为了让 CI 变得更随机，而是为了在本地就把问题找出来。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用随机顺序主动暴露依赖', body_md = '`@TestMethodOrder(MethodOrderer.Random.class)` 会让每次执行的顺序不同。平时默认按方法名排序，恰好掩盖了很多隐式依赖；把随机顺序打开跑几天，那些「碰巧能过」的测试会自己浮出来。这不是为了让 CI 变得更随机，而是为了在本地就把问题找出来。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-isolation') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '把重复的准备代码提取到 `@BeforeEach` 是有代价的：读测试的人必须往上翻才能知道前提是什么。经验法则是「第三处重复时再提取」——前两处重复还能接受，第三处说明这确实是共性；过早抽象会让每个测试都依赖一段它只用了一半的初始化代码。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '把重复的准备代码提取到 `@BeforeEach` 是有代价的：读测试的人必须往上翻才能知道前提是什么。经验法则是「第三处重复时再提取」——前两处重复还能接受，第三处说明这确实是共性；过早抽象会让每个测试都依赖一段它只用了一半的初始化代码。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '事务回滚清理：快，但有边界',
       '@SpringBootTest
@Transactional  // 每条测试结束后自动回滚
class OrderRepositoryTest {

    @Autowired OrderRepository repo;

    @BeforeEach
    void 准备() {
        repo.save(new Order("o-1", BigDecimal.TEN));
    }

    @Test
    void 能按状态查到() {
        assertEquals(1, repo.findByStatus(NEW).size());
    }
}

// 回滚的边界：只对「同一线程 + 同一事务」内的 JDBC 操作有效。
// 以下情况不会回滚：
//   - 测试里另起的线程写入的数据
//   - 被测代码显式 REQUIRES_NEW 的事务
//   - 走 MQ / HTTP 打到另一个进程的写入', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '事务回滚清理：快，但有边界', body_md = '@SpringBootTest
@Transactional  // 每条测试结束后自动回滚
class OrderRepositoryTest {

    @Autowired OrderRepository repo;

    @BeforeEach
    void 准备() {
        repo.save(new Order("o-1", BigDecimal.TEN));
    }

    @Test
    void 能按状态查到() {
        assertEquals(1, repo.findByStatus(NEW).size());
    }
}

// 回滚的边界：只对「同一线程 + 同一事务」内的 JDBC 操作有效。
// 以下情况不会回滚：
//   - 测试里另起的线程写入的数据
//   - 被测代码显式 REQUIRES_NEW 的事务
//   - 走 MQ / HTTP 打到另一个进程的写入'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`@Transactional` 还有一个副作用值得警惕：它会让「忘记提交」的 bug 隐身。生产代码里如果漏了 `@Transactional`，数据不会落库，但测试里外层事务托着，测试照样绿。所以对「必须真的提交」的场景（比如验证明明有唯一约束冲突），要用 `@Commit` 或干脆不用事务回滚，改用 truncate 清理。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`@Transactional` 还有一个副作用值得警惕：它会让「忘记提交」的 bug 隐身。生产代码里如果漏了 `@Transactional`，数据不会落库，但测试里外层事务托着，测试照样绿。所以对「必须真的提交」的场景（比如验证明明有唯一约束冲突），要用 `@Commit` 或干脆不用事务回滚，改用 truncate 清理。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '四种清理策略',
       '| 策略 | 速度 | 彻底程度 | 适用 |
| --- | --- | --- | --- |
| @Transactional 回滚 | 最快 | 只覆盖同线程 JDBC | 纯查询与单线程写入 |
| TRUNCATE 相关表 | 快 | 彻底，但要注意外键顺序 | 需要真实提交的场景 |
| 每类独立 schema | 中 | 彻底，隔离最好 | 测试类之间会互相干扰时 |
| 每次重建容器 | 慢 | 最彻底 | 极少用，代价过高 |

TRUNCATE 的顺序要按外键反向来：先删子表再删父表，否则外键约束会直接拒绝。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '四种清理策略', body_md = '| 策略 | 速度 | 彻底程度 | 适用 |
| --- | --- | --- | --- |
| @Transactional 回滚 | 最快 | 只覆盖同线程 JDBC | 纯查询与单线程写入 |
| TRUNCATE 相关表 | 快 | 彻底，但要注意外键顺序 | 需要真实提交的场景 |
| 每类独立 schema | 中 | 彻底，隔离最好 | 测试类之间会互相干扰时 |
| 每次重建容器 | 慢 | 最彻底 | 极少用，代价过高 |

TRUNCATE 的顺序要按外键反向来：先删子表再删父表，否则外键约束会直接拒绝。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '夹具里别写断言',
       '`@BeforeEach` 里做 `assertNotNull(db)` 看似稳妥，实际会让失败信息指向准备阶段，掩盖真正的测试意图。前置条件不满足就让它在准备阶段直接抛异常（比如 `requireNonNull`），断言留给测试方法本身——那里才是「期望」应该出现的地方。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '夹具里别写断言', body_md = '`@BeforeEach` 里做 `assertNotNull(db)` 看似稳妥，实际会让失败信息指向准备阶段，掩盖真正的测试意图。前置条件不满足就让它在准备阶段直接抛异常（比如 `requireNonNull`），断言留给测试方法本身——那里才是「期望」应该出现的地方。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-fixture-design') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「这段代码没法测」通常不是测试的问题，是设计的问题。三个高频信号：构造函数里 `new` 了外部依赖（无法替换）、方法内部调用静态工具（无法拦截）、直接读 `LocalDateTime.now()`（无法固定）。这三种写法都把「变化的东西」焊死在了代码里，测试自然无处下手。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「这段代码没法测」通常不是测试的问题，是设计的问题。三个高频信号：构造函数里 `new` 了外部依赖（无法替换）、方法内部调用静态工具（无法拦截）、直接读 `LocalDateTime.now()`（无法固定）。这三种写法都把「变化的东西」焊死在了代码里，测试自然无处下手。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '重构前后：把依赖变成参数',
       '// ❌ 不可测：依赖被 new 死在内部
class ReportService {
    private final HttpClient client = HttpClient.newHttpClient();

    Report daily() {
        var resp = client.send(request(), BodyHandlers.ofString());
        return parse(resp.body(), LocalDate.now());
    }
}

// ✅ 可测：依赖从外部传入
class ReportService {
    private final HttpClient client;
    private final Clock clock;

    ReportService(HttpClient client, Clock clock) {
        this.client = client;
        this.clock = clock;
    }

    Report daily() {
        var resp = client.send(request(), BodyHandlers.ofString());
        return parse(resp.body(), LocalDate.now(clock));
    }
}

// 测试里传 mock 的 client 和 Clock.fixed(...)：
// 现在「网络失败」「跨天」这些场景都能稳定复现了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '重构前后：把依赖变成参数', body_md = '// ❌ 不可测：依赖被 new 死在内部
class ReportService {
    private final HttpClient client = HttpClient.newHttpClient();

    Report daily() {
        var resp = client.send(request(), BodyHandlers.ofString());
        return parse(resp.body(), LocalDate.now());
    }
}

// ✅ 可测：依赖从外部传入
class ReportService {
    private final HttpClient client;
    private final Clock clock;

    ReportService(HttpClient client, Clock clock) {
        this.client = client;
        this.clock = clock;
    }

    Report daily() {
        var resp = client.send(request(), BodyHandlers.ofString());
        return parse(resp.body(), LocalDate.now(clock));
    }
}

// 测试里传 mock 的 client 和 Clock.fixed(...)：
// 现在「网络失败」「跨天」这些场景都能稳定复现了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '依赖注入的价值不在框架，在「测试能换掉它」。所以判断一个类设计得好不好，有个很便宜的检验方式：不看注解、不看分层，只看能不能在测试里用两行代码把它构造出来。需要 Spring 上下文才能 new 出来的类，往往是职责堆得太多了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '依赖注入的价值不在框架，在「测试能换掉它」。所以判断一个类设计得好不好，有个很便宜的检验方式：不看注解、不看分层，只看能不能在测试里用两行代码把它构造出来。需要 Spring 上下文才能 new 出来的类，往往是职责堆得太多了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '不可测信号与改法',
       '| 信号 | 为什么难测 | 改法 |
| --- | --- | --- |
| 构造函数里 new 依赖 | 无法替换成假实现 | 改为构造参数注入 |
| 静态工具调用 | 无法拦截，容易连真实外部 | 包一层实例方法，或注入接口 |
| 方法内读 now() | 时间相关逻辑无法复现 | 注入 Clock |
| 逻辑与 IO 混在一起 | 想测逻辑必须起 IO | 拆成「取数据」和「算数据」两段 |
| 返回 void 且只写库 | 没有可观察的返回值 | 返回写入结果，或提供查询方法 |

最后一条最容易被忽略：`void` 方法只能靠「查库」来验证，而查库又引入了一层复杂度。返回一个结果对象，测试立刻简单一半。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '不可测信号与改法', body_md = '| 信号 | 为什么难测 | 改法 |
| --- | --- | --- |
| 构造函数里 new 依赖 | 无法替换成假实现 | 改为构造参数注入 |
| 静态工具调用 | 无法拦截，容易连真实外部 | 包一层实例方法，或注入接口 |
| 方法内读 now() | 时间相关逻辑无法复现 | 注入 Clock |
| 逻辑与 IO 混在一起 | 想测逻辑必须起 IO | 拆成「取数据」和「算数据」两段 |
| 返回 void 且只写库 | 没有可观察的返回值 | 返回写入结果，或提供查询方法 |

最后一条最容易被忽略：`void` 方法只能靠「查库」来验证，而查库又引入了一层复杂度。返回一个结果对象，测试立刻简单一半。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别为了测试加 setter 注入',
       '为了让测试能塞假对象，给字段加 `@Autowired` setter 是常见的坏做法：它把一个「不可变依赖」变成了「随时可改的状态」，生产代码也失去了编译期保证。用构造参数，配合 `@Autowired` 构造器注入，既满足框架也满足测试。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别为了测试加 setter 注入', body_md = '为了让测试能塞假对象，给字段加 `@Autowired` setter 是常见的坏做法：它把一个「不可变依赖」变成了「随时可改的状态」，生产代码也失去了编译期保证。用构造参数，配合 `@Autowired` 构造器注入，既满足框架也满足测试。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-testability') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '时间是最常见的不可复现来源。一句 `LocalDateTime.now()` 就足以让「优惠券过期」这种测试在跨零点时随机失败，而失败信息只会告诉你「期望 true 实际 false」，完全指不到时间上。修法是注入 `Clock`，测试里传 `Clock.fixed(...)`。这是 JDK 8 之后标准库就支持的写法，不需要额外依赖。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '时间是最常见的不可复现来源。一句 `LocalDateTime.now()` 就足以让「优惠券过期」这种测试在跨零点时随机失败，而失败信息只会告诉你「期望 true 实际 false」，完全指不到时间上。修法是注入 `Clock`，测试里传 `Clock.fixed(...)`。这是 JDK 8 之后标准库就支持的写法，不需要额外依赖。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '用固定时钟测「过期」',
       'class CouponTest {

    // 固定到 2026-03-01 12:00 UTC
    private static final Clock FIXED = Clock.fixed(
        Instant.parse("2026-03-01T12:00:00Z"),
        ZoneId.of("UTC"));

    @Test
    void 未到期的优惠券可用() {
        Coupon c = new Coupon(LocalDate.of(2026, 3, 2), FIXED);
        assertTrue(c.isUsable());
    }

    @Test
    void 到期当天仍然可用() {
        Coupon c = new Coupon(LocalDate.of(2026, 3, 1), FIXED);
        assertTrue(c.isUsable());   // 边界：当天算有效
    }

    @Test
    void 过期后不可用() {
        Coupon c = new Coupon(LocalDate.of(2026, 2, 28), FIXED);
        assertFalse(c.isUsable());
    }
}

// 需要「时间会走动」时，用可变时钟：
// Clock.offset(FIXED, Duration.ofDays(1))', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '用固定时钟测「过期」', body_md = 'class CouponTest {

    // 固定到 2026-03-01 12:00 UTC
    private static final Clock FIXED = Clock.fixed(
        Instant.parse("2026-03-01T12:00:00Z"),
        ZoneId.of("UTC"));

    @Test
    void 未到期的优惠券可用() {
        Coupon c = new Coupon(LocalDate.of(2026, 3, 2), FIXED);
        assertTrue(c.isUsable());
    }

    @Test
    void 到期当天仍然可用() {
        Coupon c = new Coupon(LocalDate.of(2026, 3, 1), FIXED);
        assertTrue(c.isUsable());   // 边界：当天算有效
    }

    @Test
    void 过期后不可用() {
        Coupon c = new Coupon(LocalDate.of(2026, 2, 28), FIXED);
        assertFalse(c.isUsable());
    }
}

// 需要「时间会走动」时，用可变时钟：
// Clock.offset(FIXED, Duration.ofDays(1))'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '随机数和 UUID 同理。内部调用 `UUID.randomUUID()` 的代码，测试里无法断言「生成了什么」，只能断言「不为空」——等于放弃了验证。把它抽成 `Supplier<UUID>` 或 `IdGenerator` 接口注入进来，测试里给一个固定序列，就能断言「重复的 id 会被拒」这类真正的业务规则。随机数则应该注入 `Random` 并固定种子。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '随机数和 UUID 同理。内部调用 `UUID.randomUUID()` 的代码，测试里无法断言「生成了什么」，只能断言「不为空」——等于放弃了验证。把它抽成 `Supplier<UUID>` 或 `IdGenerator` 接口注入进来，测试里给一个固定序列，就能断言「重复的 id 会被拒」这类真正的业务规则。随机数则应该注入 `Random` 并固定种子。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '不可控源的注入方式',
       '| 来源 | 生产写法 | 测试注入 |
| --- | --- | --- |
| 当前时间 | 注入 Clock，用 LocalDate.now(clock) | Clock.fixed / Clock.offset |
| UUID | 注入 Supplier&lt;UUID&gt; | 返回固定值或自增序列 |
| 随机数 | 注入 Random 或种子 | new Random(42) |
| 时区 | 显式传 ZoneId，不用 ZoneId.systemDefault() | ZoneId.of("UTC") |
| 环境变量 | 通过配置对象注入 | 直接 new 配置对象 |

最后一行值得展开：`System.getenv("STAGE")` 让代码行为依赖部署环境，测试里没法改。改成配置对象注入，测试就能覆盖「生产环境该怎样」这条分支。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '不可控源的注入方式', body_md = '| 来源 | 生产写法 | 测试注入 |
| --- | --- | --- |
| 当前时间 | 注入 Clock，用 LocalDate.now(clock) | Clock.fixed / Clock.offset |
| UUID | 注入 Supplier&lt;UUID&gt; | 返回固定值或自增序列 |
| 随机数 | 注入 Random 或种子 | new Random(42) |
| 时区 | 显式传 ZoneId，不用 ZoneId.systemDefault() | ZoneId.of("UTC") |
| 环境变量 | 通过配置对象注入 | 直接 new 配置对象 |

最后一行值得展开：`System.getenv("STAGE")` 让代码行为依赖部署环境，测试里没法改。改成配置对象注入，测试就能覆盖「生产环境该怎样」这条分支。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '测试里显式声明时区',
       '`LocalDate.now()` 用机器默认时区，开发机在 +08、CI 在 UTC，同一条测试算出的日期可能差一天。凡是和日期相关的断言，都显式用 `ZoneId.of("UTC")` 或写入配置，别依赖运行环境。这个坑在跨年、跨月的时候才会炸，很难联想到时区。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '测试里显式声明时区', body_md = '`LocalDate.now()` 用机器默认时区，开发机在 +08、CI 在 UTC，同一条测试算出的日期可能差一天。凡是和日期相关的断言，都显式用 `ZoneId.of("UTC")` 或写入配置，别依赖运行环境。这个坑在跨年、跨月的时候才会炸，很难联想到时区。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-clock-random') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '测试名是唯一会在失败报告里出现的说明文字。`testAdd()` 什么也没说，`满三百减五十之后余额不能为负()` 一眼就知道在保护什么。好名字包含两个要素：条件（什么情况下）与期望（应该怎样）。至于「怎么实现的」不该进名字——那是实现细节，重构时就要跟着改。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '测试名是唯一会在失败报告里出现的说明文字。`testAdd()` 什么也没说，`满三百减五十之后余额不能为负()` 一眼就知道在保护什么。好名字包含两个要素：条件（什么情况下）与期望（应该怎样）。至于「怎么实现的」不该进名字——那是实现细节，重构时就要跟着改。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '三种主流命名法',
       '// 1. 中文句子：可读性最好，适合业务规则
@Test
void 会员在活动期内下单打九折() { }

// 2. given_when_then：结构化，适合参数多、条件复杂
@Test
void givenExpiredCoupon_whenPlaceOrder_thenReject() { }

// 3. should 句式：适合描述行为契约
@Test
void should_reject_order_when_stock_is_zero() { }

// @DisplayName 可以把方法名和展示名分开：
// 方法名保持 ASCII（便于 grep、便于跨平台），
// 展示名给人和报告看。
@Test
@DisplayName("库存为 0 时下单应被拒绝，并提示补货")
void rejectWhenOutOfStock() { }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '三种主流命名法', body_md = '// 1. 中文句子：可读性最好，适合业务规则
@Test
void 会员在活动期内下单打九折() { }

// 2. given_when_then：结构化，适合参数多、条件复杂
@Test
void givenExpiredCoupon_whenPlaceOrder_thenReject() { }

// 3. should 句式：适合描述行为契约
@Test
void should_reject_order_when_stock_is_zero() { }

// @DisplayName 可以把方法名和展示名分开：
// 方法名保持 ASCII（便于 grep、便于跨平台），
// 展示名给人和报告看。
@Test
@DisplayName("库存为 0 时下单应被拒绝，并提示补货")
void rejectWhenOutOfStock() { }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '中英文混排的实际问题是工具链：某些 CI 系统、日志采集、命令行 grep 对中文支持不好，报告里会出现乱码或搜索不到。折中方案是「方法名用英文、`@DisplayName` 写中文」——两者各司其职，既不牺牲可读性也不牺牲工具兼容性。如果团队工具链没问题，直接用中文方法名也完全可以。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '中英文混排的实际问题是工具链：某些 CI 系统、日志采集、命令行 grep 对中文支持不好，报告里会出现乱码或搜索不到。折中方案是「方法名用英文、`@DisplayName` 写中文」——两者各司其职，既不牺牲可读性也不牺牲工具兼容性。如果团队工具链没问题，直接用中文方法名也完全可以。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '命名反模式',
       '| 名字 | 问题 | 改成 |
| --- | --- | --- |
| test1 / test2 | 完全无信息 | 说明条件与期望 |
| testCalculatePrice | 说了被测方法，没说期望 | 满三百时减五十 |
| testCalculatePriceWithMemberAndCouponAndDate | 太长，塞了多个条件 | 拆成多个测试 |
| testBug1234 | 只有当事人知道 | 描述行为，bug 号写注释 |
| testSuccess | 没说是哪个操作成功 | 下单成功时返回订单号 |

「名字太长」往往是信号：一个测试同时验了太多条件，该拆了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '命名反模式', body_md = '| 名字 | 问题 | 改成 |
| --- | --- | --- |
| test1 / test2 | 完全无信息 | 说明条件与期望 |
| testCalculatePrice | 说了被测方法，没说期望 | 满三百时减五十 |
| testCalculatePriceWithMemberAndCouponAndDate | 太长，塞了多个条件 | 拆成多个测试 |
| testBug1234 | 只有当事人知道 | 描述行为，bug 号写注释 |
| testSuccess | 没说是哪个操作成功 | 下单成功时返回订单号 |

「名字太长」往往是信号：一个测试同时验了太多条件，该拆了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '名字里不要写实现细节',
       '`使用HashMap缓存第二次查询()` 这种名字，一旦换成 Caffeine 就得改名，而改名又会让人怀疑「测试是不是也变了」。用 `第二次查询命中缓存()`，它描述的是可观察行为，不绑定实现。测试应该对「行为」稳定，对「实现」宽容。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '名字里不要写实现细节', body_md = '`使用HashMap缓存第二次查询()` 这种名字，一旦换成 Caffeine 就得改名，而改名又会让人怀疑「测试是不是也变了」。用 `第二次查询命中缓存()`，它描述的是可观察行为，不绑定实现。测试应该对「行为」稳定，对「实现」宽容。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-naming') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '当一个方法有多种状态下的不同行为时，一条平铺的测试列表会失去结构。`@Nested` 允许你把同一主题的测试分组，每组共享外层与自身的 `@BeforeEach`，报告里也会呈现成树形——「取消订单 → 已支付时 → 应触发退款」这样的路径读起来非常清楚。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '当一个方法有多种状态下的不同行为时，一条平铺的测试列表会失去结构。`@Nested` 允许你把同一主题的测试分组，每组共享外层与自身的 `@BeforeEach`，报告里也会呈现成树形——「取消订单 → 已支付时 → 应触发退款」这样的路径读起来非常清楚。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '按状态分组',
       'class CancelOrderTest {

    OrderService service = new OrderService();
    Order order;

    @Nested
    @DisplayName("订单已支付")
    class 已支付 {
        @BeforeEach
        void 准备() {
            order = service.placeAndPay(cart());   // 共享外层 service
        }

        @Test
        void 取消后应发起退款() {
            service.cancel(order);
            assertTrue(refundClient.hasRefund(order.id()));
        }

        @Test
        void 退款失败时订单保持已支付() {
            refundClient.failNext();
            assertThrows(RefundFailedException.class, () -> service.cancel(order));
            assertEquals(PAID, service.status(order.id()));
        }
    }

    @Nested
    @DisplayName("订单未支付")
    class 未支付 {
        @BeforeEach
        void 准备() { order = service.place(cart()); }

        @Test
        void 取消后不应发起退款() {
            service.cancel(order);
            assertFalse(refundClient.hasRefund(order.id()));
        }
    }
}

// 报告里的路径：
// CancelOrderTest > 订单已支付 > 取消后应发起退款', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '按状态分组', body_md = 'class CancelOrderTest {

    OrderService service = new OrderService();
    Order order;

    @Nested
    @DisplayName("订单已支付")
    class 已支付 {
        @BeforeEach
        void 准备() {
            order = service.placeAndPay(cart());   // 共享外层 service
        }

        @Test
        void 取消后应发起退款() {
            service.cancel(order);
            assertTrue(refundClient.hasRefund(order.id()));
        }

        @Test
        void 退款失败时订单保持已支付() {
            refundClient.failNext();
            assertThrows(RefundFailedException.class, () -> service.cancel(order));
            assertEquals(PAID, service.status(order.id()));
        }
    }

    @Nested
    @DisplayName("订单未支付")
    class 未支付 {
        @BeforeEach
        void 准备() { order = service.place(cart()); }

        @Test
        void 取消后不应发起退款() {
            service.cancel(order);
            assertFalse(refundClient.hasRefund(order.id()));
        }
    }
}

// 报告里的路径：
// CancelOrderTest > 订单已支付 > 取消后应发起退款'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '嵌套的层数是一个健康度指标。两层（主题 → 状态）通常刚好；到第三层（主题 → 状态 → 具体场景）就说明被测对象承担了太多职责，此时拆成独立的测试类、甚至拆开被测类，比继续嵌套更合适。嵌套本身不产生复杂度，它只是把已有的复杂度显式化了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '嵌套的层数是一个健康度指标。两层（主题 → 状态）通常刚好；到第三层（主题 → 状态 → 具体场景）就说明被测对象承担了太多职责，此时拆成独立的测试类、甚至拆开被测类，比继续嵌套更合适。嵌套本身不产生复杂度，它只是把已有的复杂度显式化了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '什么时候用嵌套，什么时候拆类',
       '| 情况 | 建议 |
| --- | --- |
| 同一方法、3 种以上状态分支 | 用 @Nested 按状态分组 |
| 两组测试的前置完全不同 | 拆成两个测试类 |
| 外层 @BeforeEach 有 10 行且子类只用一半 | 说明该拆了 |
| 嵌套超过 2 层 | 回头看看被测类的职责 |
| 需要跨嵌套共享可变状态 | 重新设计，别共享 |

拆类的额外好处是能独立执行：只想跑「未支付」那组时，点一个类就行，不用在树里找。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '什么时候用嵌套，什么时候拆类', body_md = '| 情况 | 建议 |
| --- | --- |
| 同一方法、3 种以上状态分支 | 用 @Nested 按状态分组 |
| 两组测试的前置完全不同 | 拆成两个测试类 |
| 外层 @BeforeEach 有 10 行且子类只用一半 | 说明该拆了 |
| 嵌套超过 2 层 | 回头看看被测类的职责 |
| 需要跨嵌套共享可变状态 | 重新设计，别共享 |

拆类的额外好处是能独立执行：只想跑「未支付」那组时，点一个类就行，不用在树里找。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'Nested 类不能是 static',
       '`@Nested` 标注的内部类必须是**非静态**的，因为它要访问外层的实例字段。写成 `static class` 会编译通过但 JUnit 直接忽略——测试静默不执行，报告里数量却对得上（少了而已，没人会数）。另外 `@BeforeAll` 在 `@Nested` 里的行为与外层不同，跨类共享资源仍要放在最外层。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'Nested 类不能是 static', body_md = '`@Nested` 标注的内部类必须是**非静态**的，因为它要访问外层的实例字段。写成 `static class` 会编译通过但 JUnit 直接忽略——测试静默不执行，报告里数量却对得上（少了而已，没人会数）。另外 `@BeforeAll` 在 `@Nested` 里的行为与外层不同，跨类共享资源仍要放在最外层。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-nested') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '覆盖率有三个层次：行覆盖（这一行执行过吗）、分支覆盖（这个 if 的两条路都走过吗）、路径覆盖（多个条件组合起来的所有路径都走过吗）。行覆盖最高只能到 100%，但它几乎必然漏掉分支——一个 `if (a && b)` 只要 a 为 false 就短路了，b 永远没被求值，行覆盖依然是绿的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '覆盖率有三个层次：行覆盖（这一行执行过吗）、分支覆盖（这个 if 的两条路都走过吗）、路径覆盖（多个条件组合起来的所有路径都走过吗）。行覆盖最高只能到 100%，但它几乎必然漏掉分支——一个 `if (a && b)` 只要 a 为 false 就短路了，b 永远没被求值，行覆盖依然是绿的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一个行覆盖 100%、分支覆盖 50% 的例子',
       'int discount(Member m, int amount) {
    if (m.vip() && amount > 100) {   // 行覆盖：整行执行过
        return 20;                    //   ↑ 但 amount <= 100 的情况从没测过
    }
    return 0;
}

// 只有这一条测试：
// discount(vip(), 200) == 20
// 行覆盖：100%（每一行都执行了）
// 分支覆盖：50%（if 的 false 分支一次都没走）
//
// 漏掉的是什么？——
// vip 但金额只有 50 的用户，本该拿 0，逻辑对不对没人验证。

// 补齐：
// discount(vip(), 50)    == 0
// discount(normal(), 200) == 0', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一个行覆盖 100%、分支覆盖 50% 的例子', body_md = 'int discount(Member m, int amount) {
    if (m.vip() && amount > 100) {   // 行覆盖：整行执行过
        return 20;                    //   ↑ 但 amount <= 100 的情况从没测过
    }
    return 0;
}

// 只有这一条测试：
// discount(vip(), 200) == 20
// 行覆盖：100%（每一行都执行了）
// 分支覆盖：50%（if 的 false 分支一次都没走）
//
// 漏掉的是什么？——
// vip 但金额只有 50 的用户，本该拿 0，逻辑对不对没人验证。

// 补齐：
// discount(vip(), 50)    == 0
// discount(normal(), 200) == 0'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '覆盖率最正确的用法是「找没测到的地方」，而不是「给团队打分」。把它当 KPI 会立刻产生两个副作用：一是有人写只有 `assertNotNull` 的测试来刷数字；二是有人给不可能出错的数据类、getter、自动生成的代码写测试。两者都让覆盖率上升、信心下降。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '覆盖率最正确的用法是「找没测到的地方」，而不是「给团队打分」。把它当 KPI 会立刻产生两个副作用：一是有人写只有 `assertNotNull` 的测试来刷数字；二是有人给不可能出错的数据类、getter、自动生成的代码写测试。两者都让覆盖率上升、信心下降。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '覆盖率的局限',
       '| 现象 | 覆盖率能反映吗 |
| --- | --- |
| 某段代码从没被执行 | 能，这是它最大的价值 |
| 执行了但断言写错 | 不能 |
| 缺少边界用例 | 不能（边界不改变行数） |
| 并发问题 | 不能 |
| 需求理解错误 | 不能 |

一个反直觉的事实：bug 密度高的代码，往往覆盖率也不低——因为复杂逻辑本来就容易被测到，却也最容易错。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '覆盖率的局限', body_md = '| 现象 | 覆盖率能反映吗 |
| --- | --- |
| 某段代码从没被执行 | 能，这是它最大的价值 |
| 执行了但断言写错 | 不能 |
| 缺少边界用例 | 不能（边界不改变行数） |
| 并发问题 | 不能 |
| 需求理解错误 | 不能 |

一个反直觉的事实：bug 密度高的代码，往往覆盖率也不低——因为复杂逻辑本来就容易被测到，却也最容易错。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '给覆盖率设「下降告警」不设「绝对门槛」',
       '「必须 80%」会逼团队去补低价值测试；「不能比上次低」则只在你真的删了测试时才报警，噪声小得多。更好的做法是只看增量代码的覆盖率——新写的代码有没有测，比历史平均更有意义。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '给覆盖率设「下降告警」不设「绝对门槛」', body_md = '「必须 80%」会逼团队去补低价值测试；「不能比上次低」则只在你真的删了测试时才报警，噪声小得多。更好的做法是只看增量代码的覆盖率——新写的代码有没有测，比历史平均更有意义。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-coverage') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Flaky（偶发失败）测试比没有测试更糟：它训练团队忽略红色。一旦「红了先重跑一次」成为习惯，真正的回归也会被同样对待。Flaky 的来源非常集中，三大类占了绝大多数：时间（sleep、now、超时）、并发（线程、端口、共享状态）、外部资源（网络、第三方服务）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Flaky（偶发失败）测试比没有测试更糟：它训练团队忽略红色。一旦「红了先重跑一次」成为习惯，真正的回归也会被同样对待。Flaky 的来源非常集中，三大类占了绝大多数：时间（sleep、now、超时）、并发（线程、端口、共享状态）、外部资源（网络、第三方服务）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '用轮询等待替代 sleep',
       '// ❌ 时间一到就随机红：机器慢一点就挂
@Test
void 异步任务完成后状态更新() throws Exception {
    service.submit(job);
    Thread.sleep(1000);
    assertEquals(DONE, service.status(job.id()));
}

// ✅ 有上限的轮询：快的时候立即通过，慢的时候等到上限
@Test
void 异步任务完成后状态更新() {
    service.submit(job);
    await().atMost(Duration.ofSeconds(5))
           .pollInterval(Duration.ofMillis(50))
           .untilAsserted(() ->
               assertEquals(DONE, service.status(job.id())));
}

// await() 来自 Awaitility；它不是「等更久」，
// 而是「尽早返回、只在真慢时才等」。
// 平均耗时会从固定的 1 秒降到几十毫秒。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '用轮询等待替代 sleep', body_md = '// ❌ 时间一到就随机红：机器慢一点就挂
@Test
void 异步任务完成后状态更新() throws Exception {
    service.submit(job);
    Thread.sleep(1000);
    assertEquals(DONE, service.status(job.id()));
}

// ✅ 有上限的轮询：快的时候立即通过，慢的时候等到上限
@Test
void 异步任务完成后状态更新() {
    service.submit(job);
    await().atMost(Duration.ofSeconds(5))
           .pollInterval(Duration.ofMillis(50))
           .untilAsserted(() ->
               assertEquals(DONE, service.status(job.id())));
}

// await() 来自 Awaitility；它不是「等更久」，
// 而是「尽早返回、只在真慢时才等」。
// 平均耗时会从固定的 1 秒降到几十毫秒。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '重试是止血不是治疗。给 flaky 测试加 `@Retryable` 或 CI 的 retry 配置，会让它从「每次都红」变成「偶尔红」，但根因还在——而且更难被发现，因为重试成功时没有任何记录。正确的处理顺序是：定位根因 → 修掉；实在修不掉（比如依赖不稳定的第三方沙箱）→ 隔离到单独的 tag，不阻塞主流程，并在文档里记明原因。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '重试是止血不是治疗。给 flaky 测试加 `@Retryable` 或 CI 的 retry 配置，会让它从「每次都红」变成「偶尔红」，但根因还在——而且更难被发现，因为重试成功时没有任何记录。正确的处理顺序是：定位根因 → 修掉；实在修不掉（比如依赖不稳定的第三方沙箱）→ 隔离到单独的 tag，不阻塞主流程，并在文档里记明原因。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'Flaky 症状与根因',
       '| 症状 | 常见根因 | 修法 |
| --- | --- | --- |
| 只在 CI 红，本地绿 | 机器慢、时区不同、并发度不同 | 去掉 sleep，固定时钟与时区 |
| 随机在某条测试上红 | 测试间共享状态 | 隔离数据，随机顺序跑一遍找出依赖 |
| 端口被占用 | 硬编码端口 | 用 0 让系统分配 |
| 数据库连接池耗尽 | 测试没释放连接 | 在 @AfterEach 里关闭 |
| 断言随机值 | 依赖了 UUID / 随机数 | 注入固定序列 |

「只在 CI 红」这一条涵盖了一半以上的案例，因为 CI 是最接近并行、最慢、时区最不常规的环境。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'Flaky 症状与根因', body_md = '| 症状 | 常见根因 | 修法 |
| --- | --- | --- |
| 只在 CI 红，本地绿 | 机器慢、时区不同、并发度不同 | 去掉 sleep，固定时钟与时区 |
| 随机在某条测试上红 | 测试间共享状态 | 隔离数据，随机顺序跑一遍找出依赖 |
| 端口被占用 | 硬编码端口 | 用 0 让系统分配 |
| 数据库连接池耗尽 | 测试没释放连接 | 在 @AfterEach 里关闭 |
| 断言随机值 | 依赖了 UUID / 随机数 | 注入固定序列 |

「只在 CI 红」这一条涵盖了一半以上的案例，因为 CI 是最接近并行、最慢、时区最不常规的环境。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'Flaky 出现当天就处理',
       '把它记进待办、下周再看的成本极高：这条测试会在这周内红几十次，每次都在消耗团队对红色的敏感度。要么当天修掉，要么当天删掉并记录「删了什么、为什么、以后怎么补回来」。留着不管是最差的选择。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'Flaky 出现当天就处理', body_md = '把它记进待办、下周再看的成本极高：这条测试会在这周内红几十次，每次都在消耗团队对红色的敏感度。要么当天修掉，要么当天删掉并记录「删了什么、为什么、以后怎么补回来」。留着不管是最差的选择。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-flaky') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '不是所有测试都该在每次保存时跑。单元测试几百毫秒跑完，集成测试要起容器、连数据库，端到端要启动整个应用。`@Tag` 让你给测试打标记，构建工具按标记决定「这次跑哪些」——本地只跑快的，提交前跑中等，合并到主干前跑全量。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '不是所有测试都该在每次保存时跑。单元测试几百毫秒跑完，集成测试要起容器、连数据库，端到端要启动整个应用。`@Tag` 让你给测试打标记，构建工具按标记决定「这次跑哪些」——本地只跑快的，提交前跑中等，合并到主干前跑全量。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '打标签 + Maven 侧过滤',
       '// 测试侧
@Tag("slow")
@Tag("db")
class OrderRepositoryIT {
    @Test void 唯一约束冲突时抛指定异常() { }
}

@Tag("fast")
class PriceCalculatorTest { }

// 构建侧（pom.xml 的 surefire 配置）
// <configuration>
//   <groups>fast</groups>
//   <excludedGroups>slow</excludedGroups>
// </configuration>

// 命令行覆盖：
// mvn test                        → 只跑 fast
// mvn test -Dgroups=slow          → 只跑慢的
// mvn test -DexcludedGroups=none  → 全跑（CI 用）', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '打标签 + Maven 侧过滤', body_md = '// 测试侧
@Tag("slow")
@Tag("db")
class OrderRepositoryIT {
    @Test void 唯一约束冲突时抛指定异常() { }
}

@Tag("fast")
class PriceCalculatorTest { }

// 构建侧（pom.xml 的 surefire 配置）
// <configuration>
//   <groups>fast</groups>
//   <excludedGroups>slow</excludedGroups>
// </configuration>

// 命令行覆盖：
// mvn test                        → 只跑 fast
// mvn test -Dgroups=slow          → 只跑慢的
// mvn test -DexcludedGroups=none  → 全跑（CI 用）'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '标签的价值在于把「要不要跑」变成一个显式决策。没有标签时，团队只能选择「全跑（慢）」或「不跑（盲）」，最后普遍演化成「本地不跑、CI 跑」，反馈延迟被推到最远。有了分组，本地保存时跑 fast（秒级），提交前跑 fast+db（分钟级），反馈距离被压到合理范围。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '标签的价值在于把「要不要跑」变成一个显式决策。没有标签时，团队只能选择「全跑（慢）」或「不跑（盲）」，最后普遍演化成「本地不跑、CI 跑」，反馈延迟被推到最远。有了分组，本地保存时跑 fast（秒级），提交前跑 fast+db（分钟级），反馈距离被压到合理范围。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常见的分组维度',
       '| 标签 | 含义 | 何时跑 |
| --- | --- | --- |
| fast | 纯内存，无外部依赖 | 每次保存 / 每次提交 |
| db | 需要数据库 | 提交前 |
| slow | 超过 1 秒 | 合并前 |
| flaky | 已知不稳定 | 单独跑，不阻塞 |
| contract | 契约测试 | 依赖方变更时 |

标签名用小写英文单词，不要带空格或中文——构建工具的参数解析、CI 的矩阵配置都可能把它们弄坏。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见的分组维度', body_md = '| 标签 | 含义 | 何时跑 |
| --- | --- | --- |
| fast | 纯内存，无外部依赖 | 每次保存 / 每次提交 |
| db | 需要数据库 | 提交前 |
| slow | 超过 1 秒 | 合并前 |
| flaky | 已知不稳定 | 单独跑，不阻塞 |
| contract | 契约测试 | 依赖方变更时 |

标签名用小写英文单词，不要带空格或中文——构建工具的参数解析、CI 的矩阵配置都可能把它们弄坏。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别把标签当目录用',
       '有些人按模块打标（`order`、`user`、`payment`），这其实更适合用包结构表达。标签应该表达「执行成本与依赖」，包结构表达「业务归属」。混用会让两套维度互相纠缠，最后没人说得清该跑哪个组合。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别把标签当目录用', body_md = '有些人按模块打标（`order`、`user`、`payment`），这其实更适合用包结构表达。标签应该表达「执行成本与依赖」，包结构表达「业务归属」。混用会让两套维度互相纠缠，最后没人说得清该跑哪个组合。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-tags') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Surefire 生成的 XML 报告是 CI 与 IDE 的共同语言：日志系统读它渲染树形结果，IDE 读它跳转到失败行。所以报告里最重要的不是「通过率」，而是「失败时那三行」：测试的全限定名、断言消息、第一个 `Caused by`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Surefire 生成的 XML 报告是 CI 与 IDE 的共同语言：日志系统读它渲染树形结果，IDE 读它跳转到失败行。所以报告里最重要的不是「通过率」，而是「失败时那三行」：测试的全限定名、断言消息、第一个 `Caused by`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '从报告里捞出真正有用的三行',
       '# 1. 哪些测试失败（含类名，能直接定位）
grep -l "<failure" target/surefire-reports/*.xml

# 2. 失败的具体位置与消息
grep -A 3 "<failure" target/surefire-reports/TEST-*.xml | head -20

# 3. 找根因：看第一个 Caused by，不要看最后一层包装
grep -m 5 "Caused by" target/surefire-reports/*.txt

# 4. 只重跑失败的测试（Surefire 会写这个文件）
mvn test -Dsurefire.rerunFailingTestsCount=0 \
         -Dtest=$(cat target/surefire-reports/*.txt | grep -o "Tests run.*" | head -1)

# 更实用的一行：按耗时排序，找拖慢流水线的元凶
grep -h "Tests run" target/surefire-reports/*.txt \
  | awk -F"[ ,]+" "{print \$NF, \$0}" | sort -rn | head -5', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '从报告里捞出真正有用的三行', body_md = '# 1. 哪些测试失败（含类名，能直接定位）
grep -l "<failure" target/surefire-reports/*.xml

# 2. 失败的具体位置与消息
grep -A 3 "<failure" target/surefire-reports/TEST-*.xml | head -20

# 3. 找根因：看第一个 Caused by，不要看最后一层包装
grep -m 5 "Caused by" target/surefire-reports/*.txt

# 4. 只重跑失败的测试（Surefire 会写这个文件）
mvn test -Dsurefire.rerunFailingTestsCount=0 \
         -Dtest=$(cat target/surefire-reports/*.txt | grep -o "Tests run.*" | head -1)

# 更实用的一行：按耗时排序，找拖慢流水线的元凶
grep -h "Tests run" target/surefire-reports/*.txt \
  | awk -F"[ ,]+" "{print \$NF, \$0}" | sort -rn | head -5'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '读异常要逆着看：最外层通常是「调用失败」的包装异常，真正的根因在最后一个 `Caused by` 里。比如 `ServletException` → `RequestProcessingException` → `DataIntegrityViolationException`，一路追到「唯一约束冲突」才是能动手的地方。只看第一层就会去查 Controller，白花时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '读异常要逆着看：最外层通常是「调用失败」的包装异常，真正的根因在最后一个 `Caused by` 里。比如 `ServletException` → `RequestProcessingException` → `DataIntegrityViolationException`，一路追到「唯一约束冲突」才是能动手的地方。只看第一层就会去查 Controller，白花时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '报告里值得看的字段',
       '| 字段 | 含义 | 用途 |
| --- | --- | --- |
| tests / failures / errors | 数量统计 | 快速判断影响面 |
| time | 该类总耗时 | 找出拖慢流水线的测试类 |
| failure message | 断言消息 | 第一手线索，所以消息要写清楚 |
| stacktrace | 调用栈 | 定位到行，逆序看 Caused by |
| system-out | 测试内的打印 | 排查「为什么这里值是 null」 |

`system-out` 常常被忽略，但在没有断点、只有 CI 日志的场景下，它是唯一能看到中间变量的地方。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '报告里值得看的字段', body_md = '| 字段 | 含义 | 用途 |
| --- | --- | --- |
| tests / failures / errors | 数量统计 | 快速判断影响面 |
| time | 该类总耗时 | 找出拖慢流水线的测试类 |
| failure message | 断言消息 | 第一手线索，所以消息要写清楚 |
| stacktrace | 调用栈 | 定位到行，逆序看 Caused by |
| system-out | 测试内的打印 | 排查「为什么这里值是 null」 |

`system-out` 常常被忽略，但在没有断点、只有 CI 日志的场景下，它是唯一能看到中间变量的地方。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '并发执行时报告会串台',
       'Surefire 的 `forkCount` 大于 1 时，多个 JVM 并行跑，`system-out` 会交错输出，看起来像是「两个测试的日志混在一起」。排查具体某条失败时，临时把 `forkCount` 设为 1 重跑，日志立刻变干净。不要靠猜去读交错的日志。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '并发执行时报告会串台', body_md = 'Surefire 的 `forkCount` 大于 1 时，多个 JVM 并行跑，`system-out` 会交错输出，看起来像是「两个测试的日志混在一起」。排查具体某条失败时，临时把 `forkCount` 设为 1 重跑，日志立刻变干净。不要靠猜去读交错的日志。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'junit-basics' AND l.slug = 'junit-report') AND sort_order > 5;

