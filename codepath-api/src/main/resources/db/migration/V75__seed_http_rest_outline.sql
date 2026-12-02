-- HTTP 与 REST 基础 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = 'HTTP 的请求与响应'
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = 'HTTP 协议要点';

UPDATE chapter SET title = '调试与联调'
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = '实战清单';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'HTTP 的请求与响应', 1 FROM course co
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'HTTP 的请求与响应');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = 'HTTP 的请求与响应' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '资源与路径设计', 2 FROM course co
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '资源与路径设计');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = '资源与路径设计' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '请求体与响应体', 3 FROM course co
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '请求体与响应体');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = '请求体与响应体' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '错误与状态语义', 4 FROM course co
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '错误与状态语义');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = '错误与状态语义' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '缓存与跨域', 5 FROM course co
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '缓存与跨域');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = '缓存与跨域' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '调试与联调', 6 FROM course co
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '调试与联调');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = '调试与联调' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '契约与文档', 7 FROM course co
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '契约与文档');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = '契约与文档' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '生产实践', 8 FROM course co
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '生产实践');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND title = '生产实践' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-methods-status', '方法、状态码与幂等性', 1,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'HTTP 的请求与响应'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-methods-status');
UPDATE lesson SET title = '方法、状态码与幂等性', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'HTTP 的请求与响应')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-methods-status';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-headers', '请求头与响应头', 2,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'HTTP 的请求与响应'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-headers');
UPDATE lesson SET title = '请求头与响应头', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'HTTP 的请求与响应')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-headers';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-connection', '连接复用与协议版本', 3,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'HTTP 的请求与响应'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-connection');
UPDATE lesson SET title = '连接复用与协议版本', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'HTTP 的请求与响应')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-connection';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rest-resource-naming', '资源命名', 1,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '资源与路径设计'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rest-resource-naming');
UPDATE lesson SET title = '资源命名', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '资源与路径设计')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'rest-resource-naming';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rest-methods-mapping', '动词映射与状态码选择', 2,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '资源与路径设计'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rest-methods-mapping');
UPDATE lesson SET title = '动词映射与状态码选择', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '资源与路径设计')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'rest-methods-mapping';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-idempotency', '幂等与重试', 3,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '资源与路径设计'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-idempotency');
UPDATE lesson SET title = '幂等与重试', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '资源与路径设计')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-idempotency';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-json-contract', 'JSON 契约与字段约定', 1,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求体与响应体'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-json-contract');
UPDATE lesson SET title = 'JSON 契约与字段约定', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '请求体与响应体')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-json-contract';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-pagination', '分页、过滤与排序', 2,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求体与响应体'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-pagination');
UPDATE lesson SET title = '分页、过滤与排序', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '请求体与响应体')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-pagination';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-versioning', '版本演进与兼容', 3,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求体与响应体'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-versioning');
UPDATE lesson SET title = '版本演进与兼容', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '请求体与响应体')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-versioning';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rest-error-contract', '错误契约', 1,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '错误与状态语义'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rest-error-contract');
UPDATE lesson SET title = '错误契约', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '错误与状态语义')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'rest-error-contract';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-status-choice', '4xx 还是 5xx', 2,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '错误与状态语义'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-status-choice');
UPDATE lesson SET title = '4xx 还是 5xx', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '错误与状态语义')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-status-choice';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rest-validation-errors', '校验错误的统一形状', 3,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '错误与状态语义'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rest-validation-errors');
UPDATE lesson SET title = '校验错误的统一形状', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '错误与状态语义')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'rest-validation-errors';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-caching', '缓存头与条件请求', 1,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '缓存与跨域'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-caching');
UPDATE lesson SET title = '缓存头与条件请求', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '缓存与跨域')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-caching';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-cors', '跨域与预检', 2,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '缓存与跨域'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-cors');
UPDATE lesson SET title = '跨域与预检', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '缓存与跨域')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-cors';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-curl-debug', '用 curl 复现请求', 1,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '调试与联调'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-curl-debug');
UPDATE lesson SET title = '用 curl 复现请求', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '调试与联调')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-curl-debug';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-trace-debug', '抓包与链路 ID', 2,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '调试与联调'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-trace-debug');
UPDATE lesson SET title = '抓包与链路 ID', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '调试与联调')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-trace-debug';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'openapi-contract', '契约先行', 1,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '契约与文档'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'openapi-contract');
UPDATE lesson SET title = '契约先行', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '契约与文档')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'openapi-contract';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-contract-compat', '兼容性检查', 2,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '契约与文档'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-contract-compat');
UPDATE lesson SET title = '兼容性检查', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '契约与文档')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-contract-compat';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-timeout-retry', '超时、重试与退避', 1,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '生产实践'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-timeout-retry');
UPDATE lesson SET title = '超时、重试与退避', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '生产实践')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-timeout-retry';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'http-gateway', '网关、限流与幂等边界', 2,
       'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于 RFC 9110/9111 重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '生产实践'
WHERE co.slug = 'http-rest-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'http-gateway');
UPDATE lesson SET title = '网关、限流与幂等边界', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '生产实践')
WHERE course_id = (SELECT id FROM course WHERE slug = 'http-rest-basics') AND slug = 'http-gateway';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'HTTP 方法不是「GET 查询、POST 新增」这样的命名约定，而是一组可被基础设施读懂的契约：安全（safe）、幂等（idempotent）、可缓存（cacheable）。浏览器、CDN、网关、重试中间件都按这三个属性决定自己能不能替你缓存、预取、重发。把 POST 用在查询上，看起来只是风格问题，实际上是让中间层放弃了一次本可以省掉的往返。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'HTTP 方法不是「GET 查询、POST 新增」这样的命名约定，而是一组可被基础设施读懂的契约：安全（safe）、幂等（idempotent）、可缓存（cacheable）。浏览器、CDN、网关、重试中间件都按这三个属性决定自己能不能替你缓存、预取、重发。把 POST 用在查询上，看起来只是风格问题，实际上是让中间层放弃了一次本可以省掉的往返。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '方法与三个属性',
       '| 方法 | 安全 | 幂等 | 可缓存 | 典型用途 |
| --- | --- | --- | --- | --- |
| GET | 是 | 是 | 是 | 读资源，可带查询参数 |
| HEAD | 是 | 是 | 是 | 只取头部，探活与探长度 |
| PUT | 否 | 是 | 否 | 整体替换，重复执行结果相同 |
| PATCH | 否 | 否 | 否 | 局部更新，取决于补丁内容 |
| DELETE | 否 | 是 | 否 | 删除，重复删返回 404 或 204 都可接受 |
| POST | 否 | 否 | 极少 | 创建、提交、触发动作 |

幂等说的是「执行一次和执行 N 次，服务端最终状态相同」，不是「响应相同」。第二次 DELETE 返回 404 也仍然是幂等的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '方法与三个属性', body_md = '| 方法 | 安全 | 幂等 | 可缓存 | 典型用途 |
| --- | --- | --- | --- | --- |
| GET | 是 | 是 | 是 | 读资源，可带查询参数 |
| HEAD | 是 | 是 | 是 | 只取头部，探活与探长度 |
| PUT | 否 | 是 | 否 | 整体替换，重复执行结果相同 |
| PATCH | 否 | 否 | 否 | 局部更新，取决于补丁内容 |
| DELETE | 否 | 是 | 否 | 删除，重复删返回 404 或 204 都可接受 |
| POST | 否 | 否 | 极少 | 创建、提交、触发动作 |

幂等说的是「执行一次和执行 N 次，服务端最终状态相同」，不是「响应相同」。第二次 DELETE 返回 404 也仍然是幂等的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, NULL, '一次真实往返：创建成功该带什么',
       'POST /api/v1/orders HTTP/1.1
Host: api.example.com
Content-Type: application/json
Idempotency-Key: 7f3c9a1e-4b2d

{"sku":"A-1001","qty":2}

HTTP/1.1 201 Created
Location: /api/v1/orders/9f2a
Content-Type: application/json

{"id":"9f2a","status":"CREATED","qty":2}

// 201 表示「新建了资源」，Location 告诉客户端它在哪
// 200 表示「处理成功但没有新建」，语义弱一档
// 202 表示「收下了，稍后异步处理」，要另有查询入口', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '一次真实往返：创建成功该带什么', body_md = 'POST /api/v1/orders HTTP/1.1
Host: api.example.com
Content-Type: application/json
Idempotency-Key: 7f3c9a1e-4b2d

{"sku":"A-1001","qty":2}

HTTP/1.1 201 Created
Location: /api/v1/orders/9f2a
Content-Type: application/json

{"id":"9f2a","status":"CREATED","qty":2}

// 201 表示「新建了资源」，Location 告诉客户端它在哪
// 200 表示「处理成功但没有新建」，语义弱一档
// 202 表示「收下了，稍后异步处理」，要另有查询入口'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '状态码分五段：1xx 信息（现在基本只剩 101 切换协议）、2xx 成功、3xx 重定向、4xx 客户端问题、5xx 服务端问题。选码的顺序应该是先问「谁的错」，再问「错在哪一类」。把参数校验失败写成 500，监控里的错误率会直接失真——因为告警规则通常按 5xx 触发，而用户输错一个字并不该半夜叫醒人。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '状态码分五段：1xx 信息（现在基本只剩 101 切换协议）、2xx 成功、3xx 重定向、4xx 客户端问题、5xx 服务端问题。选码的顺序应该是先问「谁的错」，再问「错在哪一类」。把参数校验失败写成 500，监控里的错误率会直接失真——因为告警规则通常按 5xx 触发，而用户输错一个字并不该半夜叫醒人。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '200 万能论的两个代价',
       '全站返回 200、用 body 里的 `code` 区分成败，看起来省事，代价是：网关与 CDN 无法按状态码做缓存和熔断；前端拦截器与监控全要写特例；浏览器和 SDK 的重试逻辑一律失效。真需要业务码，放在 body 里并存即可，但 HTTP 状态码本身要如实反映结果。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '200 万能论的两个代价', body_md = '全站返回 200、用 body 里的 `code` 区分成败，看起来省事，代价是：网关与 CDN 无法按状态码做缓存和熔断；前端拦截器与监控全要写特例；浏览器和 SDK 的重试逻辑一律失效。真需要业务码，放在 body 里并存即可，但 HTTP 状态码本身要如实反映结果。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-methods-status') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '头部是 HTTP 的元数据通道，分四类：内容协商（Accept、Content-Type）、缓存（Cache-Control、ETag）、认证（Authorization、Cookie）、以及链路与诊断（Host、User-Agent、X-Request-Id、Traceparent）。写接口时最常出错的不是业务逻辑，而是 Content-Type 与 Accept 这两个头的错配。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '头部是 HTTP 的元数据通道，分四类：内容协商（Accept、Content-Type）、缓存（Cache-Control、ETag）、认证（Authorization、Cookie）、以及链路与诊断（Host、User-Agent、X-Request-Id、Traceparent）。写接口时最常出错的不是业务逻辑，而是 Content-Type 与 Accept 这两个头的错配。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, '客户端真正发出的请求头',
       'GET /api/v1/courses?page=2 HTTP/1.1
Host: api.example.com
Accept: application/json
Accept-Language: zh-CN,zh;q=0.9,en;q=0.8
If-None-Match: "v17-8f2a"
Authorization: Bearer eyJhbGciOi...
X-Request-Id: 0f9c2b7e

HTTP/1.1 304 Not Modified
ETag: "v17-8f2a"
Cache-Control: private, max-age=60

// 304 没有响应体：CDN 与浏览器省掉了一次传输
// 服务端仍要算一遍 ETag，但不用序列化整个列表', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '客户端真正发出的请求头', body_md = 'GET /api/v1/courses?page=2 HTTP/1.1
Host: api.example.com
Accept: application/json
Accept-Language: zh-CN,zh;q=0.9,en;q=0.8
If-None-Match: "v17-8f2a"
Authorization: Bearer eyJhbGciOi...
X-Request-Id: 0f9c2b7e

HTTP/1.1 304 Not Modified
ETag: "v17-8f2a"
Cache-Control: private, max-age=60

// 304 没有响应体：CDN 与浏览器省掉了一次传输
// 服务端仍要算一遍 ETag，但不用序列化整个列表'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`Content-Type` 描述「这个 body 是什么」，`Accept` 描述「我能接收什么」，两者方向相反。POST 只带 `Accept` 不带 `Content-Type`，服务端解析器不知道用什么格式反序列化，通常直接 415。反过来，GET 的响应带 `Content-Type: text/html` 但前端按 JSON 解析，报错会发生在 `JSON.parse`，堆栈里看不到 HTTP 的影子。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`Content-Type` 描述「这个 body 是什么」，`Accept` 描述「我能接收什么」，两者方向相反。POST 只带 `Accept` 不带 `Content-Type`，服务端解析器不知道用什么格式反序列化，通常直接 415。反过来，GET 的响应带 `Content-Type: text/html` 但前端按 JSON 解析，报错会发生在 `JSON.parse`，堆栈里看不到 HTTP 的影子。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '两组最容易混的头',
       '| 头 | 方向 | 作用 | 常见坑 |
| --- | --- | --- | --- |
| Content-Type | 描述 body | 决定解析器 | 漏写导致 415 |
| Accept | 声明期望 | 决定序列化器 | 写 `*/*` 后仍按 JSON 解析 |
| Content-Length | 描述长度 | 定长读取 | 与实际字节数不符会截断 |
| Transfer-Encoding | 分块传输 | 流式响应 | 与 Content-Length 不能并存 |

`Content-Length` 与 `Transfer-Encoding: chunked` 同时出现是协议违规，有些代理会直接断开连接，排查时表现为「偶发 502」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两组最容易混的头', body_md = '| 头 | 方向 | 作用 | 常见坑 |
| --- | --- | --- | --- |
| Content-Type | 描述 body | 决定解析器 | 漏写导致 415 |
| Accept | 声明期望 | 决定序列化器 | 写 `*/*` 后仍按 JSON 解析 |
| Content-Length | 描述长度 | 定长读取 | 与实际字节数不符会截断 |
| Transfer-Encoding | 分块传输 | 流式响应 | 与 Content-Length 不能并存 |

`Content-Length` 与 `Transfer-Encoding: chunked` 同时出现是协议违规，有些代理会直接断开连接，排查时表现为「偶发 502」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '自定义头别拼业务字段',
       '`X-User-Id`、`X-Role`、`X-Tenant` 这类头一旦被网关信任转发，就等于把鉴权交给了客户端可写的字段。需要透传身份时，由网关校验后重写内部头，并在入口处剥掉客户端自带的同名头。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '自定义头别拼业务字段', body_md = '`X-User-Id`、`X-Role`、`X-Tenant` 这类头一旦被网关信任转发，就等于把鉴权交给了客户端可写的字段。需要透传身份时，由网关校验后重写内部头，并在入口处剥掉客户端自带的同名头。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-headers') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'HTTP/1.1 默认长连接：一个 TCP 连接上可以串行发多个请求，靠 `Connection: keep-alive` 维持。但串行意味着队头阻塞——第一个请求慢，后面全等。浏览器因此对同一域名开 6 个并发连接，这也是「域名分片」这类老优化存在的原因。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'HTTP/1.1 默认长连接：一个 TCP 连接上可以串行发多个请求，靠 `Connection: keep-alive` 维持。但串行意味着队头阻塞——第一个请求慢，后面全等。浏览器因此对同一域名开 6 个并发连接，这也是「域名分片」这类老优化存在的原因。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '看清一个连接上发生了什么',
       '# 复用连接、打印握手与耗时
curl -v --http1.1 https://api.example.com/health \
     -o /dev/null 2>&1 | grep -E "Connected|Re-using|HTTP/"

# 对比 HTTP/2：一个连接上多路复用
curl -v --http2 https://api.example.com/health \
     -o /dev/null 2>&1 | grep -E "ALPN|HTTP/2|stream"

# 看单次请求的各个阶段耗时
curl -o /dev/null -s -w \
  "dns=%{time_namelookup} tcp=%{time_connect} tls=%{time_appconnect} ttfb=%{time_starttransfer} total=%{time_total}\n" \
  https://api.example.com/health', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '看清一个连接上发生了什么', body_md = '# 复用连接、打印握手与耗时
curl -v --http1.1 https://api.example.com/health \
     -o /dev/null 2>&1 | grep -E "Connected|Re-using|HTTP/"

# 对比 HTTP/2：一个连接上多路复用
curl -v --http2 https://api.example.com/health \
     -o /dev/null 2>&1 | grep -E "ALPN|HTTP/2|stream"

# 看单次请求的各个阶段耗时
curl -o /dev/null -s -w \
  "dns=%{time_namelookup} tcp=%{time_connect} tls=%{time_appconnect} ttfb=%{time_starttransfer} total=%{time_total}\n" \
  https://api.example.com/health'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'HTTP/2 用二进制分帧把多个请求拆成流，在同一个 TCP 连接上并发交错，解决了 HTTP 层的队头阻塞；但 TCP 层丢一个包，整个连接的所有流都要等重传。HTTP/3 换到 QUIC（UDP）上，每个流独立，丢包只影响自己那一条。对内网服务间调用，HTTP/2 的收益主要是连接数下降；对外网首屏，HTTP/3 在弱网下提升更明显。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'HTTP/2 用二进制分帧把多个请求拆成流，在同一个 TCP 连接上并发交错，解决了 HTTP 层的队头阻塞；但 TCP 层丢一个包，整个连接的所有流都要等重传。HTTP/3 换到 QUIC（UDP）上，每个流独立，丢包只影响自己那一条。对内网服务间调用，HTTP/2 的收益主要是连接数下降；对外网首屏，HTTP/3 在弱网下提升更明显。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '版本选择的实际差别',
       '| 维度 | HTTP/1.1 | HTTP/2 | HTTP/3 |
| --- | --- | --- | --- |
| 传输层 | TCP | TCP | QUIC/UDP |
| 并发 | 多连接 | 单连接多流 | 单连接多流，流独立 |
| 头部压缩 | 无 | HPACK | QPACK |
| 队头阻塞 | HTTP 层 | TCP 层 | 基本消除 |
| 常见坑 | 连接池配小 | 服务端推送已废弃 | 部分企业网关不支持 UDP |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '版本选择的实际差别', body_md = '| 维度 | HTTP/1.1 | HTTP/2 | HTTP/3 |
| --- | --- | --- | --- |
| 传输层 | TCP | TCP | QUIC/UDP |
| 并发 | 多连接 | 单连接多流 | 单连接多流，流独立 |
| 头部压缩 | 无 | HPACK | QPACK |
| 队头阻塞 | HTTP 层 | TCP 层 | 基本消除 |
| 常见坑 | 连接池配小 | 服务端推送已废弃 | 部分企业网关不支持 UDP |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '连接池不是越大越好',
       '把连接池从 20 调到 200，压测时 QPS 可能反而下降：后端每连接一个线程，线程切换和内存占用把收益吃掉了。先用 `ttfb` 与连接等待时间确认瓶颈在「拿不到连接」，再调池大小，同时给 `connection-timeout` 设一个明确上限，避免请求全卡在池里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '连接池不是越大越好', body_md = '把连接池从 20 调到 200，压测时 QPS 可能反而下降：后端每连接一个线程，线程切换和内存占用把收益吃掉了。先用 `ttfb` 与连接等待时间确认瓶颈在「拿不到连接」，再调池大小，同时给 `connection-timeout` 设一个明确上限，避免请求全卡在池里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-connection') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'REST 的建模单位是资源，不是操作。路径应该回答「这是什么」，而不是「要做什么」。`/getUserById?id=3` 把动词写进了路径，等于用 HTTP 假装 RPC；`/users/3` 才是资源地址。判断标准很简单：同一个路径，换一个方法能不能表达另一种操作——能，就说明建模对了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'REST 的建模单位是资源，不是操作。路径应该回答「这是什么」，而不是「要做什么」。`/getUserById?id=3` 把动词写进了路径，等于用 HTTP 假装 RPC；`/users/3` 才是资源地址。判断标准很简单：同一个路径，换一个方法能不能表达另一种操作——能，就说明建模对了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '路径写法的取舍',
       '| 写法 | 评价 | 原因 |
| --- | --- | --- |
| `/users/3/orders` | 好 | 层级表达从属关系 |
| `/users/3/orders?status=PAID` | 好 | 过滤走查询参数 |
| `/getOrders?userId=3` | 差 | 动词进路径，方法失去意义 |
| `/order/list` | 差 | 单数 + 动词，且 `list` 不是资源 |
| `/users/3/orders/9/items/7` | 慎用 | 层级过深，权限与缓存都难处理 |

经验值：路径层级不超过三层。再深的从属关系用查询参数表达，否则路由、鉴权、缓存键全要跟着变复杂。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '路径写法的取舍', body_md = '| 写法 | 评价 | 原因 |
| --- | --- | --- |
| `/users/3/orders` | 好 | 层级表达从属关系 |
| `/users/3/orders?status=PAID` | 好 | 过滤走查询参数 |
| `/getOrders?userId=3` | 差 | 动词进路径，方法失去意义 |
| `/order/list` | 差 | 单数 + 动词，且 `list` 不是资源 |
| `/users/3/orders/9/items/7` | 慎用 | 层级过深，权限与缓存都难处理 |

经验值：路径层级不超过三层。再深的从属关系用查询参数表达，否则路由、鉴权、缓存键全要跟着变复杂。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '命名统一用复数名词、小写、连字符：`/order-items` 而不是 `/orderItems` 或 `/order_items`。这不只是好看——大小写不敏感的系统里 `/Users` 和 `/users` 会被合并，而某些代理按大小写区分缓存键，混用就会出现「同一资源两份缓存」。路径里不要放动词，动作靠方法表达；实在表达不了的状态转换，用子资源承接，比如 `/orders/9/cancel`（把「取消」当成一次提交）要好过 `/cancelOrder?id=9`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '命名统一用复数名词、小写、连字符：`/order-items` 而不是 `/orderItems` 或 `/order_items`。这不只是好看——大小写不敏感的系统里 `/Users` 和 `/users` 会被合并，而某些代理按大小写区分缓存键，混用就会出现「同一资源两份缓存」。路径里不要放动词，动作靠方法表达；实在表达不了的状态转换，用子资源承接，比如 `/orders/9/cancel`（把「取消」当成一次提交）要好过 `/cancelOrder?id=9`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, NULL, '同一份资源的几种地址',
       'GET    /api/v1/users/42            取用户
GET    /api/v1/users/42/orders     该用户的订单（分页）
POST   /api/v1/users/42/orders     为该用户下单
PATCH  /api/v1/users/42            局部改资料
DELETE /api/v1/users/42            注销

# 反例：把动作写进路径，回头要加权限和缓存都要特判
GET  /api/v1/getUserOrders?uid=42
POST /api/v1/doCancelOrder

# 状态转换用子资源承接，语义更清楚
POST /api/v1/orders/9/cancel   -> 202 Accepted', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '同一份资源的几种地址', body_md = 'GET    /api/v1/users/42            取用户
GET    /api/v1/users/42/orders     该用户的订单（分页）
POST   /api/v1/users/42/orders     为该用户下单
PATCH  /api/v1/users/42            局部改资料
DELETE /api/v1/users/42            注销

# 反例：把动作写进路径，回头要加权限和缓存都要特判
GET  /api/v1/getUserOrders?uid=42
POST /api/v1/doCancelOrder

# 状态转换用子资源承接，语义更清楚
POST /api/v1/orders/9/cancel   -> 202 Accepted'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别在路径里带版本以外的业务前缀',
       '`/api/v1/shop/users` 里的 `shop` 通常是历史包袱。多业务线共用一个网关时，用域名或 `Host` 区分，比在路径里塞一层前缀更好——路径前缀一旦被客户端写死，拆分服务时就要做一次全量兼容。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在路径里带版本以外的业务前缀', body_md = '`/api/v1/shop/users` 里的 `shop` 通常是历史包袱。多业务线共用一个网关时，用域名或 `Host` 区分，比在路径里塞一层前缀更好——路径前缀一旦被客户端写死，拆分服务时就要做一次全量兼容。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-resource-naming') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '建模做完，剩下的工作是把每个操作映射到「方法 + 路径 + 成功码」这三元组上。同一个路径上，GET 读、PUT 全量替换、PATCH 局部改、DELETE 删，这套映射不需要文档就能被猜到——这就是 REST 的价值：约定替你省掉了一半的接口说明。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '建模做完，剩下的工作是把每个操作映射到「方法 + 路径 + 成功码」这三元组上。同一个路径上，GET 读、PUT 全量替换、PATCH 局部改、DELETE 删，这套映射不需要文档就能被猜到——这就是 REST 的价值：约定替你省掉了一半的接口说明。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '每个操作该怎么落',
       '| 操作 | 方法与路径 | 成功码 | 说明 |
| --- | --- | --- | --- |
| 列表 | GET /orders | 200 | 带分页元信息 |
| 详情 | GET /orders/9 | 200 / 404 | 不存在就是 404，不要返回空对象 |
| 创建 | POST /orders | 201 + Location | 同步创建 |
| 异步创建 | POST /orders | 202 + Location | 指向任务或占位资源 |
| 全量替换 | PUT /orders/9 | 200 / 204 | 缺字段视为置空 |
| 局部更新 | PATCH /orders/9 | 200 | 只改传入的字段 |
| 删除 | DELETE /orders/9 | 204 / 404 | 幂等，重复删不报 500 |

PUT 与 PATCH 的区别不在「谁更现代」，而在语义：PUT 传的是完整表示，PATCH 传的是差异。用 PUT 只传一个字段，等于告诉服务端「其余字段都清空」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '每个操作该怎么落', body_md = '| 操作 | 方法与路径 | 成功码 | 说明 |
| --- | --- | --- | --- |
| 列表 | GET /orders | 200 | 带分页元信息 |
| 详情 | GET /orders/9 | 200 / 404 | 不存在就是 404，不要返回空对象 |
| 创建 | POST /orders | 201 + Location | 同步创建 |
| 异步创建 | POST /orders | 202 + Location | 指向任务或占位资源 |
| 全量替换 | PUT /orders/9 | 200 / 204 | 缺字段视为置空 |
| 局部更新 | PATCH /orders/9 | 200 | 只改传入的字段 |
| 删除 | DELETE /orders/9 | 204 / 404 | 幂等，重复删不报 500 |

PUT 与 PATCH 的区别不在「谁更现代」，而在语义：PUT 传的是完整表示，PATCH 传的是差异。用 PUT 只传一个字段，等于告诉服务端「其余字段都清空」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'json', '同一个资源的三种更新',
       '// PUT：整体替换，没传的字段被清空
PUT /api/v1/users/42
{"name":"张三","email":"z@example.com","bio":null}

// PATCH：只改传入的字段（JSON Merge Patch，RFC 7396）
PATCH /api/v1/users/42
{"email":"z@example.com"}

// 需要「删除某字段」时，显式写 null
PATCH /api/v1/users/42
{"bio":null}

// 数组不能用 merge patch 表达局部改动，
// 要么整体替换数组，要么改用 JSON Patch（application/json-patch+json）', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '同一个资源的三种更新', body_md = '// PUT：整体替换，没传的字段被清空
PUT /api/v1/users/42
{"name":"张三","email":"z@example.com","bio":null}

// PATCH：只改传入的字段（JSON Merge Patch，RFC 7396）
PATCH /api/v1/users/42
{"email":"z@example.com"}

// 需要「删除某字段」时，显式写 null
PATCH /api/v1/users/42
{"bio":null}

// 数组不能用 merge patch 表达局部改动，
// 要么整体替换数组，要么改用 JSON Patch（application/json-patch+json）'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '成功码的选择有三条经验：创建返回 201 并带 `Location`；删除成功返回 204 且不带 body；异步受理返回 202 并给出可轮询的地址。很多团队一律返回 200 加 body，短期省事，长期的问题是客户端无法区分「新建」与「已存在」，也就没法做乐观并发与重试。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '成功码的选择有三条经验：创建返回 201 并带 `Location`；删除成功返回 204 且不带 body；异步受理返回 202 并给出可轮询的地址。很多团队一律返回 200 加 body，短期省事，长期的问题是客户端无法区分「新建」与「已存在」，也就没法做乐观并发与重试。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'PUT 创建资源时要明确「客户端定 id」',
       '`PUT /users/42` 在 42 不存在时创建、存在时替换，是合法的。但如果 id 由服务端生成，就必须用 POST——否则客户端得先知道 id，而 id 生成规则一旦暴露，就等于允许客户端指定主键，安全和一致性都成问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'PUT 创建资源时要明确「客户端定 id」', body_md = '`PUT /users/42` 在 42 不存在时创建、存在时替换，是合法的。但如果 id 由服务端生成，就必须用 POST——否则客户端得先知道 id，而 id 生成规则一旦暴露，就等于允许客户端指定主键，安全和一致性都成问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-methods-mapping') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '真实网络里，「请求发出去了但没收到响应」是常态：超时、连接被重置、网关 502。客户端唯一合理的选择是重试，而重试会把一个请求变成两个。GET、PUT、DELETE 重复执行结果不变，POST 会真的多下一单——所以幂等不是风格问题，是故障时的止损能力。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '真实网络里，「请求发出去了但没收到响应」是常态：超时、连接被重置、网关 502。客户端唯一合理的选择是重试，而重试会把一个请求变成两个。GET、PUT、DELETE 重复执行结果不变，POST 会真的多下一单——所以幂等不是风格问题，是故障时的止损能力。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, '图 1 · 安全方法与幂等性：重试会改变什么',
       'http-idempotency', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = '图 1 · 安全方法与幂等性：重试会改变什么', body_md = 'http-idempotency'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '让 POST 幂等的标准做法是客户端生成一个幂等键，服务端把它和结果一起存下来：同一个键的第二次请求直接返回第一次的结果，不再执行业务。键的粒度是「一次业务意图」，不是「一次 HTTP 请求」——用户点两次提交按钮，应该复用同一个键。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '让 POST 幂等的标准做法是客户端生成一个幂等键，服务端把它和结果一起存下来：同一个键的第二次请求直接返回第一次的结果，不再执行业务。键的粒度是「一次业务意图」，不是「一次 HTTP 请求」——用户点两次提交按钮，应该复用同一个键。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, 'sql', '服务端落幂等键：一次插入决定谁执行',
       'CREATE TABLE idempotency_key (
  key_hash   CHAR(64) PRIMARY KEY,   -- 对 key + 用户 + 路径做 sha256
  status     VARCHAR(16) NOT NULL,   -- IN_PROGRESS / DONE
  response   CLOB,
  created_at TIMESTAMP NOT NULL,
  expires_at TIMESTAMP NOT NULL
);

-- 抢锁：插入成功者才真正执行，失败者说明有人正在做或已做完
INSERT INTO idempotency_key (key_hash, status, created_at, expires_at)
VALUES (?, ''IN_PROGRESS'', CURRENT_TIMESTAMP, ?);

-- 抢不到时读结果：DONE 直接回放，IN_PROGRESS 回 409 让客户端稍后重试', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '服务端落幂等键：一次插入决定谁执行', body_md = 'CREATE TABLE idempotency_key (
  key_hash   CHAR(64) PRIMARY KEY,   -- 对 key + 用户 + 路径做 sha256
  status     VARCHAR(16) NOT NULL,   -- IN_PROGRESS / DONE
  response   CLOB,
  created_at TIMESTAMP NOT NULL,
  expires_at TIMESTAMP NOT NULL
);

-- 抢锁：插入成功者才真正执行，失败者说明有人正在做或已做完
INSERT INTO idempotency_key (key_hash, status, created_at, expires_at)
VALUES (?, ''IN_PROGRESS'', CURRENT_TIMESTAMP, ?);

-- 抢不到时读结果：DONE 直接回放，IN_PROGRESS 回 409 让客户端稍后重试'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '幂等键失效窗口要长于重试窗口',
       '把键的过期时间设成 1 分钟，而客户端的指数退避重试能持续十几分钟，最后一轮重试就会击穿幂等保护，重复下单照样发生。经验值：键的有效期要覆盖客户端最大重试时长，通常 24 小时起步。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '幂等键失效窗口要长于重试窗口', body_md = '把键的过期时间设成 1 分钟，而客户端的指数退避重试能持续十几分钟，最后一轮重试就会击穿幂等保护，重复下单照样发生。经验值：键的有效期要覆盖客户端最大重试时长，通常 24 小时起步。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-idempotency') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '接口契约里最容易起争议的不是路径，是字段：命名用 `userName` 还是 `user_name`、时间用时间戳还是 ISO 字符串、金额用浮点还是字符串、空值用 `null` 还是省略。逐条争论没有意义，定一套写进文档，让所有接口一致，比选哪套更重要。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '接口契约里最容易起争议的不是路径，是字段：命名用 `userName` 还是 `user_name`、时间用时间戳还是 ISO 字符串、金额用浮点还是字符串、空值用 `null` 还是省略。逐条争论没有意义，定一套写进文档，让所有接口一致，比选哪套更重要。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '一套可直接照抄的约定',
       '| 项 | 约定 | 原因 |
| --- | --- | --- |
| 命名 | camelCase | 与前端 JS 习惯一致，减少转换层 |
| 时间 | ISO 8601 带时区 `2026-12-01T10:00:00+08:00` | 无歧义，日志可直接排 |
| 金额 | 整数分或字符串 | 浮点会丢精度，`0.1+0.2` 是经典坑 |
| 枚举 | 大写下划线字符串 | 数字枚举一旦改含义就是线上事故 |
| 空值 | 明确 `null`，不省略字段 | 前端不用区分「没有」和「为 null」 |
| id | 字符串 | 雪花 id 超过 JS 安全整数范围 |

最后一条尤其重要：`Long` 类型的 id 传到前端会被 `JSON.parse` 截断，表现为「详情页打不开、id 对不上」，而且只在特定 id 上复现。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '一套可直接照抄的约定', body_md = '| 项 | 约定 | 原因 |
| --- | --- | --- |
| 命名 | camelCase | 与前端 JS 习惯一致，减少转换层 |
| 时间 | ISO 8601 带时区 `2026-12-01T10:00:00+08:00` | 无歧义，日志可直接排 |
| 金额 | 整数分或字符串 | 浮点会丢精度，`0.1+0.2` 是经典坑 |
| 枚举 | 大写下划线字符串 | 数字枚举一旦改含义就是线上事故 |
| 空值 | 明确 `null`，不省略字段 | 前端不用区分「没有」和「为 null」 |
| id | 字符串 | 雪花 id 超过 JS 安全整数范围 |

最后一条尤其重要：`Long` 类型的 id 传到前端会被 `JSON.parse` 截断，表现为「详情页打不开、id 对不上」，而且只在特定 id 上复现。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '让服务端强制这套约定',
       'public record OrderView(
        String id,                  // 字符串，避免 JS 精度丢失
        String status,              // 枚举用字符串
        long amountCents,           // 金额用分
        OffsetDateTime createdAt    // 带时区
) {}

// Jackson 全局配置，省掉每个字段的注解
@Bean
Jackson2ObjectMapperBuilderCustomizer jsonCustomizer() {
    return builder -> builder
        .serializationInclusion(JsonInclude.Include.ALWAYS)
        .featuresToDisable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
}

// 读：未知字段忽略，避免加字段就把老客户端打挂
// objectMapper.configure(FAIL_ON_UNKNOWN_PROPERTIES, false)', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '让服务端强制这套约定', body_md = 'public record OrderView(
        String id,                  // 字符串，避免 JS 精度丢失
        String status,              // 枚举用字符串
        long amountCents,           // 金额用分
        OffsetDateTime createdAt    // 带时区
) {}

// Jackson 全局配置，省掉每个字段的注解
@Bean
Jackson2ObjectMapperBuilderCustomizer jsonCustomizer() {
    return builder -> builder
        .serializationInclusion(JsonInclude.Include.ALWAYS)
        .featuresToDisable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
}

// 读：未知字段忽略，避免加字段就把老客户端打挂
// objectMapper.configure(FAIL_ON_UNKNOWN_PROPERTIES, false)'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '契约的另一个隐形部分是「谁能改」。服务端新增字段是兼容的，删除字段、改类型、改含义都是破坏性的。把「只增不改不删」写成规则，配合契约测试，就能让前后端不必同时上线——这是联调成本下降最明显的一步。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '契约的另一个隐形部分是「谁能改」。服务端新增字段是兼容的，删除字段、改类型、改含义都是破坏性的。把「只增不改不删」写成规则，配合契约测试，就能让前后端不必同时上线——这是联调成本下降最明显的一步。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要把数据库实体直接序列化出去',
       '`@Entity` 直接当响应体，会把懒加载代理、内部字段、甚至密码哈希一起暴露。用独立的 View/DTO 记录，字段少、可控、也便于在契约里固定顺序与命名。代价是多写一个类，收益是改表结构时不会意外改接口。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要把数据库实体直接序列化出去', body_md = '`@Entity` 直接当响应体，会把懒加载代理、内部字段、甚至密码哈希一起暴露。用独立的 View/DTO 记录，字段少、可控、也便于在契约里固定顺序与命名。代价是多写一个类，收益是改表结构时不会意外改接口。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-json-contract') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '列表接口是流量最大、也最容易写错的一类。三个参数决定它的质量：怎么翻页、怎么过滤、怎么排序。翻页方式选错，会在数据量大时出现「翻到后面越来越慢」和「翻页时漏数据」两个典型问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '列表接口是流量最大、也最容易写错的一类。三个参数决定它的质量：怎么翻页、怎么过滤、怎么排序。翻页方式选错，会在数据量大时出现「翻到后面越来越慢」和「翻页时漏数据」两个典型问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '两种翻页方式',
       '| 维度 | offset/limit | cursor |
| --- | --- | --- |
| 参数 | `?page=3&size=20` | `?cursor=eyJpZCI6OX0&size=20` |
| 深翻页 | 越翻越慢，要扫过前 N 页 | 恒定，按游标定位 |
| 数据变动 | 可能重复或漏行 | 稳定，不会跳行 |
| 跳页 | 支持 | 不支持 |
| 适用 | 后台管理、结果集小 | 信息流、导出、大数据量 |

游标要包含排序键和唯一键（如 `created_at, id`），只带 `created_at` 时同一秒的多条数据会互相覆盖，表现为「翻页少了几条」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两种翻页方式', body_md = '| 维度 | offset/limit | cursor |
| --- | --- | --- |
| 参数 | `?page=3&size=20` | `?cursor=eyJpZCI6OX0&size=20` |
| 深翻页 | 越翻越慢，要扫过前 N 页 | 恒定，按游标定位 |
| 数据变动 | 可能重复或漏行 | 稳定，不会跳行 |
| 跳页 | 支持 | 不支持 |
| 适用 | 后台管理、结果集小 | 信息流、导出、大数据量 |

游标要包含排序键和唯一键（如 `created_at, id`），只带 `created_at` 时同一秒的多条数据会互相覆盖，表现为「翻页少了几条」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'json', '响应里该带的分页元信息',
       '{
  "items": [
    {"id":"9f2a","amountCents":1990}
  ],
  "page": {"size":20,"total":137,"totalPages":7},
  "links": {
    "self": "/api/v1/orders?page=3&size=20",
    "next": "/api/v1/orders?page=4&size=20",
    "prev": "/api/v1/orders?page=2&size=20"
  }
}

// cursor 方式就别算 total：count(*) 在大表上比查询本身还贵
// {"items":[...],"nextCursor":"eyJpZCI6OX0","hasMore":true}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '响应里该带的分页元信息', body_md = '{
  "items": [
    {"id":"9f2a","amountCents":1990}
  ],
  "page": {"size":20,"total":137,"totalPages":7},
  "links": {
    "self": "/api/v1/orders?page=3&size=20",
    "next": "/api/v1/orders?page=4&size=20",
    "prev": "/api/v1/orders?page=2&size=20"
  }
}

// cursor 方式就别算 total：count(*) 在大表上比查询本身还贵
// {"items":[...],"nextCursor":"eyJpZCI6OX0","hasMore":true}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '过滤条件用查询参数并列表达，不要拼成一个大字符串：`?status=PAID&createdFrom=2026-01-01` 比 `?filter=status:PAID;from:...` 更好解析，也更容易被网关与日志按字段索引。排序统一用 `sort=-createdAt,name` 这种「字段前加减号表示倒序」的写法，并且只允许白名单字段——直接拼进 SQL 就是注入。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '过滤条件用查询参数并列表达，不要拼成一个大字符串：`?status=PAID&createdFrom=2026-01-01` 比 `?filter=status:PAID;from:...` 更好解析，也更容易被网关与日志按字段索引。排序统一用 `sort=-createdAt,name` 这种「字段前加减号表示倒序」的写法，并且只允许白名单字段——直接拼进 SQL 就是注入。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'size 必须有上限',
       '`?size=100000` 是压垮服务最快的方式，一次就能把内存打满。服务端强制 `size <= 100`，超出时截断而不是报错，同时在响应里回显实际生效的 size，避免客户端以为拿到了全量。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'size 必须有上限', body_md = '`?size=100000` 是压垮服务最快的方式，一次就能把内存打满。服务端强制 `size <= 100`，超出时截断而不是报错，同时在响应里回显实际生效的 size，避免客户端以为拿到了全量。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-pagination') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '版本方案本身不复杂，难的是「什么时候必须升版本」。判断标准只有一个：这次变更会不会让现有客户端出错。加可选字段、加新接口、放宽校验，都是兼容变更；删字段、改类型、改语义、收紧校验，都是破坏性变更。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '版本方案本身不复杂，难的是「什么时候必须升版本」。判断标准只有一个：这次变更会不会让现有客户端出错。加可选字段、加新接口、放宽校验，都是兼容变更；删字段、改类型、改语义、收紧校验，都是破坏性变更。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三种版本载体',
       '| 方式 | 示例 | 优点 | 缺点 |
| --- | --- | --- | --- |
| 路径 | `/api/v1/orders` | 直观、易缓存、易路由 | URL 变长，v1 永久存在 |
| 请求头 | `Accept-Version: 2` | URL 稳定 | 调试与分享链接时不直观 |
| 媒体类型 | `Accept: application/vnd.x.v2+json` | 语义最纯 | 前端与网关都要额外支持 |

绝大多数团队选路径版本，因为排障时一眼能看出请求打的是哪一版。代价是要维护多套路由与实现，所以版本号要克制——按「不兼容批次」升，不要按发版节奏升。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种版本载体', body_md = '| 方式 | 示例 | 优点 | 缺点 |
| --- | --- | --- | --- |
| 路径 | `/api/v1/orders` | 直观、易缓存、易路由 | URL 变长，v1 永久存在 |
| 请求头 | `Accept-Version: 2` | URL 稳定 | 调试与分享链接时不直观 |
| 媒体类型 | `Accept: application/vnd.x.v2+json` | 语义最纯 | 前端与网关都要额外支持 |

绝大多数团队选路径版本，因为排障时一眼能看出请求打的是哪一版。代价是要维护多套路由与实现，所以版本号要克制——按「不兼容批次」升，不要按发版节奏升。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '两版共存的最小做法',
       '@RestController
@RequestMapping("/api/v1/orders")
class OrderV1Controller {
    @GetMapping("/{id}")
    OrderV1 get(@PathVariable String id) { ... }
}

@RestController
@RequestMapping("/api/v2/orders")
class OrderV2Controller {
    // v2 复用同一份领域服务，只换表示层
    @GetMapping("/{id}")
    OrderV2 get(@PathVariable String id) { ... }
}

// 弃用要给出可观测的信号，而不是只写文档
// v1 响应加 Deprecation: true 与 Sunset: Wed, 30 Jun 2027 00:00:00 GMT
// 网关按这两个头统计还有多少调用方在用', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '两版共存的最小做法', body_md = '@RestController
@RequestMapping("/api/v1/orders")
class OrderV1Controller {
    @GetMapping("/{id}")
    OrderV1 get(@PathVariable String id) { ... }
}

@RestController
@RequestMapping("/api/v2/orders")
class OrderV2Controller {
    // v2 复用同一份领域服务，只换表示层
    @GetMapping("/{id}")
    OrderV2 get(@PathVariable String id) { ... }
}

// 弃用要给出可观测的信号，而不是只写文档
// v1 响应加 Deprecation: true 与 Sunset: Wed, 30 Jun 2027 00:00:00 GMT
// 网关按这两个头统计还有多少调用方在用'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '真正让老接口下线的不是文档，是数据：先加 `Deprecation` 与 `Sunset` 头，按调用方统计剩余流量，再逐个沟通迁移。常见失败是「公告发了三个月就直接删」，结果某个没人记得的定时任务半夜开始 404。没有调用方维度的指标，就没有资格下线接口。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '真正让老接口下线的不是文档，是数据：先加 `Deprecation` 与 `Sunset` 头，按调用方统计剩余流量，再逐个沟通迁移。常见失败是「公告发了三个月就直接删」，结果某个没人记得的定时任务半夜开始 404。没有调用方维度的指标，就没有资格下线接口。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '版本号不要放进业务字段',
       '响应体里再塞一个 `"version":"2"`，和 URL 版本号迟早会不一致。版本只有一个来源：路由或 `Accept` 头。body 里重复表达，只会在某次重构后变成误导排障的线索。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '版本号不要放进业务字段', body_md = '响应体里再塞一个 `"version":"2"`，和 URL 版本号迟早会不一致。版本只有一个来源：路由或 `Accept` 头。body 里重复表达，只会在某次重构后变成误导排障的线索。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-versioning') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '错误响应是最容易被忽略的契约。成功只有一种形状，失败有几十种，如果每个接口各写一套 `{code, msg}`，前端就得为每个接口写特判。统一错误体不是为了好看，是为了让拦截器、重试、提示、埋点都能复用同一段逻辑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '错误响应是最容易被忽略的契约。成功只有一种形状，失败有几十种，如果每个接口各写一套 `{code, msg}`，前端就得为每个接口写特判。统一错误体不是为了好看，是为了让拦截器、重试、提示、埋点都能复用同一段逻辑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'json', 'RFC 9457 的 problem+json',
       'HTTP/1.1 422 Unprocessable Content
Content-Type: application/problem+json

{
  "type": "https://api.example.com/problems/validation",
  "title": "请求参数校验失败",
  "status": 422,
  "detail": "qty 必须大于 0",
  "instance": "/api/v1/orders",
  "traceId": "0f9c2b7e",
  "errors": [
    {"field":"qty","code":"MIN","message":"必须大于 0"}
  ]
}

// type 是稳定的机器可读标识，前端按它分支
// detail 给人看，可以改；type 一旦发布就不能改', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = 'RFC 9457 的 problem+json', body_md = 'HTTP/1.1 422 Unprocessable Content
Content-Type: application/problem+json

{
  "type": "https://api.example.com/problems/validation",
  "title": "请求参数校验失败",
  "status": 422,
  "detail": "qty 必须大于 0",
  "instance": "/api/v1/orders",
  "traceId": "0f9c2b7e",
  "errors": [
    {"field":"qty","code":"MIN","message":"必须大于 0"}
  ]
}

// type 是稳定的机器可读标识，前端按它分支
// detail 给人看，可以改；type 一旦发布就不能改'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '错误体里必须有三个东西：机器可读的错误类型、人能读懂的说明、可回溯的链路 id。少了第一个，前端只能靠字符串匹配；少了第二个，用户看到一串英文；少了第三个，用户报错时你只能让他「再试一次」。`traceId` 是排障成本最低的一笔投入。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '错误体里必须有三个东西：机器可读的错误类型、人能读懂的说明、可回溯的链路 id。少了第一个，前端只能靠字符串匹配；少了第二个，用户看到一串英文；少了第三个，用户报错时你只能让他「再试一次」。`traceId` 是排障成本最低的一笔投入。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '错误体字段',
       '| 字段 | 必要性 | 说明 |
| --- | --- | --- |
| type | 必须 | 稳定标识，前端按它做分支 |
| title | 必须 | 一句话概括，可本地化 |
| status | 必须 | 与 HTTP 状态码一致 |
| detail | 必须 | 本次失败的具体原因 |
| traceId | 必须 | 串日志与链路 |
| errors | 可选 | 字段级错误列表 |
| retryable | 可选 | 明确告诉客户端能否重试 |

`retryable` 这个小字段能省掉大量沟通：同样是 503，「数据库连接池满」可以重试，「账号被冻结」重试一万次也没用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '错误体字段', body_md = '| 字段 | 必要性 | 说明 |
| --- | --- | --- |
| type | 必须 | 稳定标识，前端按它做分支 |
| title | 必须 | 一句话概括，可本地化 |
| status | 必须 | 与 HTTP 状态码一致 |
| detail | 必须 | 本次失败的具体原因 |
| traceId | 必须 | 串日志与链路 |
| errors | 可选 | 字段级错误列表 |
| retryable | 可选 | 明确告诉客户端能否重试 |

`retryable` 这个小字段能省掉大量沟通：同样是 503，「数据库连接池满」可以重试，「账号被冻结」重试一万次也没用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别把堆栈塞进响应',
       '`detail` 里带异常堆栈，等于把表名、类名、内部路径告诉外部。堆栈写到日志，响应里只留 `traceId`。内部服务之间需要排障时，也走日志平台而不是接口返回——因为响应会被前端、客户端、CDN 各存一份。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别把堆栈塞进响应', body_md = '`detail` 里带异常堆栈，等于把表名、类名、内部路径告诉外部。堆栈写到日志，响应里只留 `traceId`。内部服务之间需要排障时，也走日志平台而不是接口返回——因为响应会被前端、客户端、CDN 各存一份。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-error-contract') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '这条边界划错，监控就会失真：把客户端错误记成 5xx，告警天天响；把服务端故障记成 4xx，真出事时没人知道。判断标准是「同一份请求原样重发，有没有可能成功」——有可能就是 5xx，永远不可能就是 4xx。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '这条边界划错，监控就会失真：把客户端错误记成 5xx，告警天天响；把服务端故障记成 4xx，真出事时没人知道。判断标准是「同一份请求原样重发，有没有可能成功」——有可能就是 5xx，永远不可能就是 4xx。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常见状态码的准确用法',
       '| 码 | 含义 | 典型场景 | 坑 |
| --- | --- | --- | --- |
| 400 | 请求格式错误 | JSON 解析失败、缺必填头 | 别拿它装所有校验失败 |
| 401 | 未认证 | 无 token、token 过期 | 要带 `WWW-Authenticate` |
| 403 | 已认证无权限 | 越权访问他人资源 | 与 401 别混用 |
| 404 | 资源不存在 | id 查不到 | 也可用于隐藏资源存在性 |
| 409 | 状态冲突 | 重复创建、版本冲突 | 并发更新首选 |
| 422 | 语义校验失败 | 字段格式对但业务不合法 | 与 400 的界限要统一 |
| 429 | 限流 | 超出配额 | 带 `Retry-After` |
| 503 | 暂时不可用 | 依赖故障、过载 | 带 `Retry-After` 才算完整 |

401 与 403 的区别是「你是谁」和「你能做什么」，前端据此决定「跳登录」还是「提示无权限」，混用会导致用户被反复弹回登录页。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见状态码的准确用法', body_md = '| 码 | 含义 | 典型场景 | 坑 |
| --- | --- | --- | --- |
| 400 | 请求格式错误 | JSON 解析失败、缺必填头 | 别拿它装所有校验失败 |
| 401 | 未认证 | 无 token、token 过期 | 要带 `WWW-Authenticate` |
| 403 | 已认证无权限 | 越权访问他人资源 | 与 401 别混用 |
| 404 | 资源不存在 | id 查不到 | 也可用于隐藏资源存在性 |
| 409 | 状态冲突 | 重复创建、版本冲突 | 并发更新首选 |
| 422 | 语义校验失败 | 字段格式对但业务不合法 | 与 400 的界限要统一 |
| 429 | 限流 | 超出配额 | 带 `Retry-After` |
| 503 | 暂时不可用 | 依赖故障、过载 | 带 `Retry-After` 才算完整 |

401 与 403 的区别是「你是谁」和「你能做什么」，前端据此决定「跳登录」还是「提示无权限」，混用会导致用户被反复弹回登录页。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '一次校验失败该返回什么',
       '@ExceptionHandler(MethodArgumentNotValidException.class)
ResponseEntity<ProblemDetail> onInvalid(MethodArgumentNotValidException e) {
    var pd = ProblemDetail.forStatus(HttpStatus.UNPROCESSABLE_ENTITY);
    pd.setType(URI.create("https://api.example.com/problems/validation"));
    pd.setTitle("请求参数校验失败");
    pd.setProperty("errors", e.getBindingResult().getFieldErrors().stream()
            .map(f -> Map.of("field", f.getField(), "message", f.getDefaultMessage()))
            .toList());
    return ResponseEntity.unprocessableEntity().body(pd);
}

// 关键：不要把 IllegalArgumentException 无差别映射成 500
// 参数错误是客户端问题，服务端不该为它背错误率', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一次校验失败该返回什么', body_md = '@ExceptionHandler(MethodArgumentNotValidException.class)
ResponseEntity<ProblemDetail> onInvalid(MethodArgumentNotValidException e) {
    var pd = ProblemDetail.forStatus(HttpStatus.UNPROCESSABLE_ENTITY);
    pd.setType(URI.create("https://api.example.com/problems/validation"));
    pd.setTitle("请求参数校验失败");
    pd.setProperty("errors", e.getBindingResult().getFieldErrors().stream()
            .map(f -> Map.of("field", f.getField(), "message", f.getDefaultMessage()))
            .toList());
    return ResponseEntity.unprocessableEntity().body(pd);
}

// 关键：不要把 IllegalArgumentException 无差别映射成 500
// 参数错误是客户端问题，服务端不该为它背错误率'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '线上排查时还有一类「假 200」：业务失败但 HTTP 返回 200，监控看板一片绿，实际转化率已经掉了一半。如果确实要保留业务码（历史兼容），至少让网关或埋点能读到真实结果，否则错误率这个指标就失去了意义。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '线上排查时还有一类「假 200」：业务失败但 HTTP 返回 200，监控看板一片绿，实际转化率已经掉了一半。如果确实要保留业务码（历史兼容），至少让网关或埋点能读到真实结果，否则错误率这个指标就失去了意义。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '404 也可以用来隐藏资源',
       '无权访问某个资源时返回 403，等于告诉攻击者「这个 id 存在」。对公网敏感资源（订单、文档），越权与不存在统一返回 404 是常见做法。内部系统则可以返回 403，方便排查。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '404 也可以用来隐藏资源', body_md = '无权访问某个资源时返回 403，等于告诉攻击者「这个 id 存在」。对公网敏感资源（订单、文档），越权与不存在统一返回 404 是常见做法。内部系统则可以返回 403，方便排查。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-status-choice') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '一个表单提交失败，用户最想知道的是「哪个字段、错在哪、怎么改」。如果后端只回一句「参数错误」，前端要么全量标红，要么干脆不提示。校验错误必须结构化到字段级，并且与表单字段名一一对应——否则前端拿到的错误没法定位到输入框。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '一个表单提交失败，用户最想知道的是「哪个字段、错在哪、怎么改」。如果后端只回一句「参数错误」，前端要么全量标红，要么干脆不提示。校验错误必须结构化到字段级，并且与表单字段名一一对应——否则前端拿到的错误没法定位到输入框。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'json', '字段级错误要能直接喂给表单',
       '{
  "type": "https://api.example.com/problems/validation",
  "title": "请求参数校验失败",
  "status": 422,
  "errors": [
    {"field": "email",   "code": "FORMAT",  "message": "邮箱格式不正确"},
    {"field": "items[0].qty", "code": "MIN", "message": "数量必须大于 0"},
    {"field": "coupon",  "code": "EXPIRED", "message": "优惠券已过期"}
  ]
}

// field 用点号与下标路径，前端可以按路径把错误挂到对应控件
// 一次返回全部错误，不要让用户改一个提交一次', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '字段级错误要能直接喂给表单', body_md = '{
  "type": "https://api.example.com/problems/validation",
  "title": "请求参数校验失败",
  "status": 422,
  "errors": [
    {"field": "email",   "code": "FORMAT",  "message": "邮箱格式不正确"},
    {"field": "items[0].qty", "code": "MIN", "message": "数量必须大于 0"},
    {"field": "coupon",  "code": "EXPIRED", "message": "优惠券已过期"}
  ]
}

// field 用点号与下标路径，前端可以按路径把错误挂到对应控件
// 一次返回全部错误，不要让用户改一个提交一次'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '校验分三层：格式（类型、长度、正则）、业务规则（库存够不够、券是否过期）、权限（这个用户能不能改这条单）。三层都会失败，但只有第一层适合用注解自动校验。业务规则失败返回 422 并指明字段，权限失败返回 403 并且不要泄露业务细节。混在一起写，用户会看到「数量必须大于 0」这种在权限失败时毫无意义的提示。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '校验分三层：格式（类型、长度、正则）、业务规则（库存够不够、券是否过期）、权限（这个用户能不能改这条单）。三层都会失败，但只有第一层适合用注解自动校验。业务规则失败返回 422 并指明字段，权限失败返回 403 并且不要泄露业务细节。混在一起写，用户会看到「数量必须大于 0」这种在权限失败时毫无意义的提示。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三层校验的落点',
       '| 层 | 手段 | 状态码 | 错误粒度 |
| --- | --- | --- | --- |
| 格式 | Bean Validation 注解 | 400/422 | 字段 |
| 业务 | 领域服务内显式判断 | 422/409 | 字段或整体 |
| 权限 | 拦截器或方法级注解 | 403/404 | 整体 |

注解校验只能覆盖格式层。把「库存不足」写进 `@Min` 里是常见错误——它需要查库，注解做不到，硬做就是在校验器里注入 Repository。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三层校验的落点', body_md = '| 层 | 手段 | 状态码 | 错误粒度 |
| --- | --- | --- | --- |
| 格式 | Bean Validation 注解 | 400/422 | 字段 |
| 业务 | 领域服务内显式判断 | 422/409 | 字段或整体 |
| 权限 | 拦截器或方法级注解 | 403/404 | 整体 |

注解校验只能覆盖格式层。把「库存不足」写进 `@Min` 里是常见错误——它需要查库，注解做不到，硬做就是在校验器里注入 Repository。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别一次只报第一个错',
       'Bean Validation 默认收集全部错误，但很多人图省事在第一个 `if` 里就 `return`。用户改完邮箱再提交、又被告知手机号错了，来回三次就会放弃。一次性返回所有字段错误，是表单体验里性价比最高的改动。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别一次只报第一个错', body_md = 'Bean Validation 默认收集全部错误，但很多人图省事在第一个 `if` 里就 `return`。用户改完邮箱再提交、又被告知手机号错了，来回三次就会放弃。一次性返回所有字段错误，是表单体验里性价比最高的改动。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'rest-validation-errors') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'HTTP 缓存有两层：强缓存（不发请求，直接用本地副本）和协商缓存（发请求，由服务端判断是否 304）。两者的开关都在响应头里：`Cache-Control: max-age` 控制强缓存，`ETag` / `Last-Modified` 配合 `If-None-Match` / `If-Modified-Since` 控制协商缓存。不写缓存头不等于「不缓存」——浏览器会按启发式规则自己猜。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'HTTP 缓存有两层：强缓存（不发请求，直接用本地副本）和协商缓存（发请求，由服务端判断是否 304）。两者的开关都在响应头里：`Cache-Control: max-age` 控制强缓存，`ETag` / `Last-Modified` 配合 `If-None-Match` / `If-Modified-Since` 控制协商缓存。不写缓存头不等于「不缓存」——浏览器会按启发式规则自己猜。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, 'Cache-Control 常用指令',
       '| 指令 | 作用 | 典型用法 |
| --- | --- | --- |
| max-age=60 | 浏览器缓存 60 秒 | 列表页 |
| s-maxage=600 | 仅共享缓存（CDN）600 秒 | 商品详情 |
| no-cache | 可存但每次要校验 | 用户资料 |
| no-store | 完全不存 | 支付、账单 |
| private | 只允许浏览器存 | 含个人信息的响应 |
| immutable | 有效期内不校验 | 带 hash 的静态资源 |

`no-cache` 常被误解成「不缓存」，它其实是「每次用之前先问一句」。真要禁止存储，用 `no-store`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'Cache-Control 常用指令', body_md = '| 指令 | 作用 | 典型用法 |
| --- | --- | --- |
| max-age=60 | 浏览器缓存 60 秒 | 列表页 |
| s-maxage=600 | 仅共享缓存（CDN）600 秒 | 商品详情 |
| no-cache | 可存但每次要校验 | 用户资料 |
| no-store | 完全不存 | 支付、账单 |
| private | 只允许浏览器存 | 含个人信息的响应 |
| immutable | 有效期内不校验 | 带 hash 的静态资源 |

`no-cache` 常被误解成「不缓存」，它其实是「每次用之前先问一句」。真要禁止存储，用 `no-store`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, NULL, '一次协商缓存的完整往返',
       'GET /api/v1/courses/42 HTTP/1.1
If-None-Match: "v17-8f2a"

HTTP/1.1 304 Not Modified
ETag: "v17-8f2a"
Cache-Control: private, max-age=60

// 第二次请求命中：省掉 body 传输，但仍有一次往返
// 强缓存命中则连请求都没有，DevTools 里显示 (from disk cache)

// ETag 用内容摘要而不是时间戳：
// 时间戳精度到秒，同一秒内两次修改会拿到同一个 ETag', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '一次协商缓存的完整往返', body_md = 'GET /api/v1/courses/42 HTTP/1.1
If-None-Match: "v17-8f2a"

HTTP/1.1 304 Not Modified
ETag: "v17-8f2a"
Cache-Control: private, max-age=60

// 第二次请求命中：省掉 body 传输，但仍有一次往返
// 强缓存命中则连请求都没有，DevTools 里显示 (from disk cache)

// ETag 用内容摘要而不是时间戳：
// 时间戳精度到秒，同一秒内两次修改会拿到同一个 ETag'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '缓存最容易出事的地方是「写操作之后读到旧数据」。标准解法是写接口返回后让相关资源的缓存失效：要么在响应里带 `Cache-Control: no-store` 强制刷新，要么维护一个版本号拼进 URL（`?v=17`）。指望 `max-age=60` 自然过期，用户会看到「刚改完又变回去」的诡异现象。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '缓存最容易出事的地方是「写操作之后读到旧数据」。标准解法是写接口返回后让相关资源的缓存失效：要么在响应里带 `Cache-Control: no-store` 强制刷新，要么维护一个版本号拼进 URL（`?v=17`）。指望 `max-age=60` 自然过期，用户会看到「刚改完又变回去」的诡异现象。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '静态资源用 hash 文件名 + 长缓存',
       '`app.8f2a1c.js` 配 `Cache-Control: public, max-age=31536000, immutable`，内容变则文件名变，永远不会读到旧版本。反过来，`index.html` 必须 `no-cache`，否则用户会一直加载到指向旧资源的页面。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '静态资源用 hash 文件名 + 长缓存', body_md = '`app.8f2a1c.js` 配 `Cache-Control: public, max-age=31536000, immutable`，内容变则文件名变，永远不会读到旧版本。反过来，`index.html` 必须 `no-cache`，否则用户会一直加载到指向旧资源的页面。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-caching') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'CORS 是浏览器的同源策略在起作用，不是服务端在拦你。请求其实已经发出去了，只是响应被浏览器拦住不给 JS 读。所以「后端日志里有记录、前端报 CORS 错误」是正常现象——这恰好说明问题出在响应头，而不是网络不通。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'CORS 是浏览器的同源策略在起作用，不是服务端在拦你。请求其实已经发出去了，只是响应被浏览器拦住不给 JS 读。所以「后端日志里有记录、前端报 CORS 错误」是正常现象——这恰好说明问题出在响应头，而不是网络不通。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, '预检与正式请求',
       'OPTIONS /api/v1/orders HTTP/1.1
Origin: https://app.example.com
Access-Control-Request-Method: POST
Access-Control-Request-Headers: content-type,authorization

HTTP/1.1 204 No Content
Access-Control-Allow-Origin: https://app.example.com
Access-Control-Allow-Methods: GET,POST,PATCH,DELETE
Access-Control-Allow-Headers: content-type,authorization
Access-Control-Max-Age: 600
Vary: Origin

// 带 Authorization 或 Content-Type: application/json 的请求会先预检
// 预检结果按 Max-Age 缓存，否则每个请求都多一次往返', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '预检与正式请求', body_md = 'OPTIONS /api/v1/orders HTTP/1.1
Origin: https://app.example.com
Access-Control-Request-Method: POST
Access-Control-Request-Headers: content-type,authorization

HTTP/1.1 204 No Content
Access-Control-Allow-Origin: https://app.example.com
Access-Control-Allow-Methods: GET,POST,PATCH,DELETE
Access-Control-Allow-Headers: content-type,authorization
Access-Control-Max-Age: 600
Vary: Origin

// 带 Authorization 或 Content-Type: application/json 的请求会先预检
// 预检结果按 Max-Age 缓存，否则每个请求都多一次往返'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '三个高频错误：`Allow-Origin` 写成 `*` 又带 `Allow-Credentials: true`（规范禁止）；漏了 `Vary: Origin` 导致 CDN 把 A 站的响应缓存给 B 站；预检返回 401，因为鉴权拦截器把 OPTIONS 也拦了。最后一条最冤：浏览器不会为预检带 `Authorization`，所以鉴权链上必须放行 `OPTIONS`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '三个高频错误：`Allow-Origin` 写成 `*` 又带 `Allow-Credentials: true`（规范禁止）；漏了 `Vary: Origin` 导致 CDN 把 A 站的响应缓存给 B 站；预检返回 401，因为鉴权拦截器把 OPTIONS 也拦了。最后一条最冤：浏览器不会为预检带 `Authorization`，所以鉴权链上必须放行 `OPTIONS`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'CORS 响应头速查',
       '| 头 | 作用 | 注意 |
| --- | --- | --- |
| Allow-Origin | 允许的来源 | 带凭证时不能是 `*` |
| Allow-Credentials | 允许带 Cookie | 与上一条联动 |
| Allow-Methods | 允许的方法 | 只影响预检 |
| Allow-Headers | 允许的自定义头 | 漏写就预检失败 |
| Expose-Headers | 允许 JS 读的响应头 | 默认只暴露少数几个 |
| Max-Age | 预检缓存时长 | 太长会让改配置不生效 |

`Expose-Headers` 常被忽略：不写它，前端读不到 `Location`、`X-Request-Id`，表现为「明明响应里有这个头，JS 里却是 null」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'CORS 响应头速查', body_md = '| 头 | 作用 | 注意 |
| --- | --- | --- |
| Allow-Origin | 允许的来源 | 带凭证时不能是 `*` |
| Allow-Credentials | 允许带 Cookie | 与上一条联动 |
| Allow-Methods | 允许的方法 | 只影响预检 |
| Allow-Headers | 允许的自定义头 | 漏写就预检失败 |
| Expose-Headers | 允许 JS 读的响应头 | 默认只暴露少数几个 |
| Max-Age | 预检缓存时长 | 太长会让改配置不生效 |

`Expose-Headers` 常被忽略：不写它，前端读不到 `Location`、`X-Request-Id`，表现为「明明响应里有这个头，JS 里却是 null」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '开发期用代理，别用通配符糊过去',
       '本地 5173 调 8080 时，用 Vite 的 `server.proxy` 转发，让浏览器看到同源请求，比在服务端放开 `*` 干净得多。生产环境一旦留下 `*`，等于允许任意站点带着用户 Cookie 调你的接口。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '开发期用代理，别用通配符糊过去', body_md = '本地 5173 调 8080 时，用 Vite 的 `server.proxy` 转发，让浏览器看到同源请求，比在服务端放开 `*` 干净得多。生产环境一旦留下 `*`，等于允许任意站点带着用户 Cookie 调你的接口。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-cors') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '联调时最有价值的能力是「把浏览器里的请求原样搬到命令行」。前端说「接口报错」，你能用一条 curl 复现，问题范围立刻从「前后端都有可能」缩到「服务端」或「请求构造」。反之，如果 curl 通了、浏览器不通，那多半是 CORS、Cookie 或代理。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '联调时最有价值的能力是「把浏览器里的请求原样搬到命令行」。前端说「接口报错」，你能用一条 curl 复现，问题范围立刻从「前后端都有可能」缩到「服务端」或「请求构造」。反之，如果 curl 通了、浏览器不通，那多半是 CORS、Cookie 或代理。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '把一次请求拆开看',
       '# -i 带响应头，-s 静默进度，-X 指定方法
curl -i -s -X POST https://api.example.com/api/v1/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d ''{"sku":"A-1001","qty":2}''

# 只看状态码与耗时
curl -o /dev/null -s -w "%{http_code} %{time_total}\n" \
  https://api.example.com/health

# 看完整往返（含 TLS 握手），排查「慢在哪一段」
curl -v --trace-time https://api.example.com/api/v1/courses 2>&1 | less', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '把一次请求拆开看', body_md = '# -i 带响应头，-s 静默进度，-X 指定方法
curl -i -s -X POST https://api.example.com/api/v1/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d ''{"sku":"A-1001","qty":2}''

# 只看状态码与耗时
curl -o /dev/null -s -w "%{http_code} %{time_total}\n" \
  https://api.example.com/health

# 看完整往返（含 TLS 握手），排查「慢在哪一段」
curl -v --trace-time https://api.example.com/api/v1/courses 2>&1 | less'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '复现的关键是「头也要一致」。很多人只抄了 URL 和 body，漏掉 `Content-Type`，于是服务端按表单解析，字段全空，还以为是序列化 bug。浏览器 DevTools 里右键「Copy as cURL」能一次带全，是最省事的做法；但要注意它会带上 Cookie，贴到工单前先脱敏。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '复现的关键是「头也要一致」。很多人只抄了 URL 和 body，漏掉 `Content-Type`，于是服务端按表单解析，字段全空，还以为是序列化 bug。浏览器 DevTools 里右键「Copy as cURL」能一次带全，是最省事的做法；但要注意它会带上 Cookie，贴到工单前先脱敏。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常用参数',
       '| 参数 | 用途 | 备注 |
| --- | --- | --- |
| -i | 输出响应头 | 排 CORS 必用 |
| -v | 完整握手与头 | 看 TLS、重定向 |
| -L | 跟随重定向 | 排查 301 循环 |
| --resolve | 指定域名解析 | 灰度验证新 IP |
| --http2 | 强制 HTTP/2 | 对比协议差异 |
| -w | 自定义输出 | 只看状态码与耗时 |

`--resolve api.example.com:443:10.0.0.7` 可以在不改 DNS 的前提下把请求打到某台机器，验证「是不是只有这台有问题」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用参数', body_md = '| 参数 | 用途 | 备注 |
| --- | --- | --- |
| -i | 输出响应头 | 排 CORS 必用 |
| -v | 完整握手与头 | 看 TLS、重定向 |
| -L | 跟随重定向 | 排查 301 循环 |
| --resolve | 指定域名解析 | 灰度验证新 IP |
| --http2 | 强制 HTTP/2 | 对比协议差异 |
| -w | 自定义输出 | 只看状态码与耗时 |

`--resolve api.example.com:443:10.0.0.7` 可以在不改 DNS 的前提下把请求打到某台机器，验证「是不是只有这台有问题」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'POST 空 body 也要显式写',
       '`curl -X POST` 不带 `-d` 时，`Content-Length` 是 0，有些框架会当成「无 body」直接 400。显式加 `-d ''{}''` 配 `Content-Type: application/json`，能排除掉一类「本地好好的、命令行就报错」的假问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'POST 空 body 也要显式写', body_md = '`curl -X POST` 不带 `-d` 时，`Content-Length` 是 0，有些框架会当成「无 body」直接 400。显式加 `-d ''{}''` 配 `Content-Type: application/json`，能排除掉一类「本地好好的、命令行就报错」的假问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-curl-debug') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '接口出问题时，最缺的不是日志量，是「把一次请求的所有日志串起来」的能力。入口生成一个 `X-Request-Id`（或 W3C 的 `traceparent`），一路透传到下游、写进每行日志、返回给客户端，排查就从「翻十分钟日志」变成「按一个字符串过滤」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '接口出问题时，最缺的不是日志量，是「把一次请求的所有日志串起来」的能力。入口生成一个 `X-Request-Id`（或 W3C 的 `traceparent`），一路透传到下游、写进每行日志、返回给客户端，排查就从「翻十分钟日志」变成「按一个字符串过滤」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '入口生成，全链路透传',
       '// 过滤器：进来先看有没有，没有就生成
String rid = Optional.ofNullable(req.getHeader("X-Request-Id"))
        .filter(s -> !s.isBlank())
        .orElseGet(() -> UUID.randomUUID().toString().substring(0, 8));
MDC.put("rid", rid);
resp.setHeader("X-Request-Id", rid);
try { chain.doFilter(req, resp); } finally { MDC.remove("rid"); }

// 日志格式里带上 %X{rid}，每行都能按请求过滤
// 调用下游时把它塞进请求头，对方也照做
// 对外错误体里回传 rid，用户报错截图就能直接定位', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '入口生成，全链路透传', body_md = '// 过滤器：进来先看有没有，没有就生成
String rid = Optional.ofNullable(req.getHeader("X-Request-Id"))
        .filter(s -> !s.isBlank())
        .orElseGet(() -> UUID.randomUUID().toString().substring(0, 8));
MDC.put("rid", rid);
resp.setHeader("X-Request-Id", rid);
try { chain.doFilter(req, resp); } finally { MDC.remove("rid"); }

// 日志格式里带上 %X{rid}，每行都能按请求过滤
// 调用下游时把它塞进请求头，对方也照做
// 对外错误体里回传 rid，用户报错截图就能直接定位'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '有了链路 id，下一个问题是「慢在哪一跳」。在网关、服务、数据库三处打点，记录每段的耗时，就能看出是排队、网络、还是 SQL。没有这些数据时，最常见的误判是「接口慢 = 数据库慢」，而实际上时间花在连接池等待或下游 HTTP 调用上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '有了链路 id，下一个问题是「慢在哪一跳」。在网关、服务、数据库三处打点，记录每段的耗时，就能看出是排队、网络、还是 SQL。没有这些数据时，最常见的误判是「接口慢 = 数据库慢」，而实际上时间花在连接池等待或下游 HTTP 调用上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '一次慢请求该看哪几段',
       '| 段 | 采集方式 | 异常时的典型值 |
| --- | --- | --- |
| 网关 → 服务 | 网关访问日志 | 排队超过 100ms |
| 服务内处理 | 拦截器计时 | 与 SQL 之和对不上 |
| 连接池等待 | 连接池指标 | 拿连接超过 50ms |
| SQL | 慢查询日志 | 单条超过 200ms |
| 下游调用 | 客户端埋点 | 超时重试叠加 |

「服务内处理」和「SQL 之和」差得远，通常是序列化或 GC 在吃时间，这时候该看 CPU 火焰图而不是继续翻 SQL。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '一次慢请求该看哪几段', body_md = '| 段 | 采集方式 | 异常时的典型值 |
| --- | --- | --- |
| 网关 → 服务 | 网关访问日志 | 排队超过 100ms |
| 服务内处理 | 拦截器计时 | 与 SQL 之和对不上 |
| 连接池等待 | 连接池指标 | 拿连接超过 50ms |
| SQL | 慢查询日志 | 单条超过 200ms |
| 下游调用 | 客户端埋点 | 超时重试叠加 |

「服务内处理」和「SQL 之和」差得远，通常是序列化或 GC 在吃时间，这时候该看 CPU 火焰图而不是继续翻 SQL。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别信任客户端传来的 trace id',
       '透传 `X-Request-Id` 方便联调，但它可被伪造：攻击者塞一个重复的值，就能让日志混淆或触发日志注入。做法是校验格式（长度、字符集），不合格就丢弃重新生成，并把它当普通字符串写日志，不做任何拼接执行。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别信任客户端传来的 trace id', body_md = '透传 `X-Request-Id` 方便联调，但它可被伪造：攻击者塞一个重复的值，就能让日志混淆或触发日志注入。做法是校验格式（长度、字符集），不合格就丢弃重新生成，并把它当普通字符串写日志，不做任何拼接执行。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-trace-debug') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「先写文档再写代码」听起来像流程负担，实际省的是联调时间。把接口的路径、参数、响应体写进 OpenAPI 文件，前端可以立刻用 mock 开工，后端按契约实现，测试按契约写用例，三边并行。契约就是那个唯一的事实来源。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「先写文档再写代码」听起来像流程负担，实际省的是联调时间。把接口的路径、参数、响应体写进 OpenAPI 文件，前端可以立刻用 mock 开工，后端按契约实现，测试按契约写用例，三边并行。契约就是那个唯一的事实来源。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '一小段 OpenAPI 3.1',
       'openapi: 3.1.0
paths:
  /api/v1/orders:
    post:
      summary: 创建订单
      parameters:
        - name: Idempotency-Key
          in: header
          required: true
          schema: { type: string, maxLength: 64 }
      requestBody:
        required: true
        content:
          application/json:
            schema: { $ref: "#/components/schemas/OrderCreate" }
      responses:
        "201":
          description: 创建成功
          headers:
            Location: { schema: { type: string } }
        "422": { $ref: "#/components/responses/Validation" }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '一小段 OpenAPI 3.1', body_md = 'openapi: 3.1.0
paths:
  /api/v1/orders:
    post:
      summary: 创建订单
      parameters:
        - name: Idempotency-Key
          in: header
          required: true
          schema: { type: string, maxLength: 64 }
      requestBody:
        required: true
        content:
          application/json:
            schema: { $ref: "#/components/schemas/OrderCreate" }
      responses:
        "201":
          description: 创建成功
          headers:
            Location: { schema: { type: string } }
        "422": { $ref: "#/components/responses/Validation" }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '契约有两种维护方式：代码生成文档（springdoc 扫描注解），或文档生成代码（先写 yaml 再生成接口）。前者起步快、不容易和实现脱节，但注解会把 controller 写得很吵；后者契约更权威，适合对外 API 或多团队协作。无论哪种，都要把生成物纳入版本管理，让 diff 出现在 code review 里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '契约有两种维护方式：代码生成文档（springdoc 扫描注解），或文档生成代码（先写 yaml 再生成接口）。前者起步快、不容易和实现脱节，但注解会把 controller 写得很吵；后者契约更权威，适合对外 API 或多团队协作。无论哪种，都要把生成物纳入版本管理，让 diff 出现在 code review 里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '两条路线',
       '| 路线 | 优点 | 代价 | 适用 |
| --- | --- | --- | --- |
| 代码 → 文档 | 与实现天然一致 | 注解噪声、契约随代码漂移 | 内部接口 |
| 文档 → 代码 | 契约权威、可先 mock | 生成代码可读性差 | 对外 API |
| 手写两份 | 无 | 必然不一致 | 不要这么做 |

第三条不是玩笑：手写文档三个月后一定和实现分叉，而错误文档比没有文档更糟——它会让人按错的假设排查。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两条路线', body_md = '| 路线 | 优点 | 代价 | 适用 |
| --- | --- | --- | --- |
| 代码 → 文档 | 与实现天然一致 | 注解噪声、契约随代码漂移 | 内部接口 |
| 文档 → 代码 | 契约权威、可先 mock | 生成代码可读性差 | 对外 API |
| 手写两份 | 无 | 必然不一致 | 不要这么做 |

第三条不是玩笑：手写文档三个月后一定和实现分叉，而错误文档比没有文档更糟——它会让人按错的假设排查。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '契约里要写清「空」与「无」',
       '`"bio": null`、字段缺失、`"bio": ""` 三种情况语义不同，契约里不写清，前端就会写出 `bio || "-"` 这种把空字符串也当默认值的代码。在 schema 里用 `nullable` / `required` 明确表达，比在文档正文里加一句备注可靠。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '契约里要写清「空」与「无」', body_md = '`"bio": null`、字段缺失、`"bio": ""` 三种情况语义不同，契约里不写清，前端就会写出 `bio || "-"` 这种把空字符串也当默认值的代码。在 schema 里用 `nullable` / `required` 明确表达，比在文档正文里加一句备注可靠。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'openapi-contract') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '契约漂移是慢慢发生的：今天加个字段，明天改个枚举，没人觉得有问题，直到某个客户端崩了。把「新契约能不能兼容旧契约」变成一次自动检查，就能在合并请求里拦住破坏性变更，而不是等线上报警。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '契约漂移是慢慢发生的：今天加个字段，明天改个枚举，没人觉得有问题，直到某个客户端崩了。把「新契约能不能兼容旧契约」变成一次自动检查，就能在合并请求里拦住破坏性变更，而不是等线上报警。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '用工具比对新旧契约',
       '# openapi-diff：比较两个版本，列出 breaking changes
npx openapi-diff old.yaml new.yaml --fail-on-incompatible

# 输出示例（会以非零码退出，直接卡住流水线）：
# - DELETE /api/v1/orders/{id}/items  removed
# - GET /api/v1/orders  response.200.status  type string -> integer

# 也可以只看「新增了什么」，用于生成变更日志
npx openapi-diff old.yaml new.yaml --json | jq ''.incompatible''', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '用工具比对新旧契约', body_md = '# openapi-diff：比较两个版本，列出 breaking changes
npx openapi-diff old.yaml new.yaml --fail-on-incompatible

# 输出示例（会以非零码退出，直接卡住流水线）：
# - DELETE /api/v1/orders/{id}/items  removed
# - GET /api/v1/orders  response.200.status  type string -> integer

# 也可以只看「新增了什么」，用于生成变更日志
npx openapi-diff old.yaml new.yaml --json | jq ''.incompatible'''
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '破坏性变更的判定相对固定：删路径、删字段、字段变必填、类型收窄、枚举删值、状态码语义变化。兼容变更则是：加可选字段、加新路径、放宽校验、加新的枚举值（前提是客户端有兜底分支）。最后一条经常被忽略——给枚举加值，前端 switch 没有 default 就会渲染成空白。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '破坏性变更的判定相对固定：删路径、删字段、字段变必填、类型收窄、枚举删值、状态码语义变化。兼容变更则是：加可选字段、加新路径、放宽校验、加新的枚举值（前提是客户端有兜底分支）。最后一条经常被忽略——给枚举加值，前端 switch 没有 default 就会渲染成空白。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '变更分类',
       '| 变更 | 兼容性 | 处理 |
| --- | --- | --- |
| 加可选请求字段 | 兼容 | 直接发 |
| 加响应字段 | 兼容 | 直接发，客户端需忽略未知字段 |
| 字段改必填 | 破坏 | 升版本或加默认值 |
| 类型 string → integer | 破坏 | 升版本 |
| 加枚举值 | 半兼容 | 确认客户端有兜底 |
| 删路径/字段 | 破坏 | 先标记弃用，再下线 |

「加响应字段」能算兼容，前提是客户端反序列化时忽略未知字段。Java 侧要关掉 `FAIL_ON_UNKNOWN_PROPERTIES`，TypeScript 侧本来就不校验，反而安全。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '变更分类', body_md = '| 变更 | 兼容性 | 处理 |
| --- | --- | --- |
| 加可选请求字段 | 兼容 | 直接发 |
| 加响应字段 | 兼容 | 直接发，客户端需忽略未知字段 |
| 字段改必填 | 破坏 | 升版本或加默认值 |
| 类型 string → integer | 破坏 | 升版本 |
| 加枚举值 | 半兼容 | 确认客户端有兜底 |
| 删路径/字段 | 破坏 | 先标记弃用，再下线 |

「加响应字段」能算兼容，前提是客户端反序列化时忽略未知字段。Java 侧要关掉 `FAIL_ON_UNKNOWN_PROPERTIES`，TypeScript 侧本来就不校验，反而安全。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '契约测试要跑在 CI 里，不是本地',
       '本地跑一次「我这儿没问题」，只能证明此刻的环境一致。放到流水线里对 `main` 分支的契约做比对，才能拦住「某个人顺手删了个字段」这类只在合并后才发现的问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '契约测试要跑在 CI 里，不是本地', body_md = '本地跑一次「我这儿没问题」，只能证明此刻的环境一致。放到流水线里对 `main` 分支的契约做比对，才能拦住「某个人顺手删了个字段」这类只在合并后才发现的问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-contract-compat') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '没有超时的 HTTP 客户端，等于把线程永久借给了对方。一次下游卡住，连接池被占满，整个服务跟着不可用——这就是「级联失败」最常见的起点。超时不是可选项，是每个调用点必须显式声明的参数。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '没有超时的 HTTP 客户端，等于把线程永久借给了对方。一次下游卡住，连接池被占满，整个服务跟着不可用——这就是「级联失败」最常见的起点。超时不是可选项，是每个调用点必须显式声明的参数。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三个超时分别管什么',
       '| 超时 | 管什么 | 推荐值 |
| --- | --- | --- |
| connectTimeout | 建连（含 TCP 握手） | 1~3 秒 |
| readTimeout | 等响应字节 | 按接口 P99 的 2 倍 |
| 连接池等待 | 从池里拿连接 | 小于 readTimeout |

三者相乘才是最坏等待时间。常见配置错误是只设了 readTimeout，结果连接池等待无限长，压测时线程全卡在「等连接」，日志里看不到任何请求。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三个超时分别管什么', body_md = '| 超时 | 管什么 | 推荐值 |
| --- | --- | --- |
| connectTimeout | 建连（含 TCP 握手） | 1~3 秒 |
| readTimeout | 等响应字节 | 按接口 P99 的 2 倍 |
| 连接池等待 | 从池里拿连接 | 小于 readTimeout |

三者相乘才是最坏等待时间。常见配置错误是只设了 readTimeout，结果连接池等待无限长，压测时线程全卡在「等连接」，日志里看不到任何请求。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '带退避与抖动的重试',
       'var retry = Retry.backoff(3, Duration.ofMillis(200))
        .maxBackoff(Duration.ofSeconds(2))
        .jitter(0.5)                 // 抖动：避免重试风暴同时到达
        .filter(e -> e instanceof IOException || isRetryable(e))
        .onRetryExhaustedThrow((spec, sig) -> sig.failure());

// 只对幂等操作重试；POST 要配 Idempotency-Key
// 只重试 5xx 与网络异常，4xx 重试没有意义
// 退避序列约 200ms -> 400ms -> 800ms，加 ±50% 抖动', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '带退避与抖动的重试', body_md = 'var retry = Retry.backoff(3, Duration.ofMillis(200))
        .maxBackoff(Duration.ofSeconds(2))
        .jitter(0.5)                 // 抖动：避免重试风暴同时到达
        .filter(e -> e instanceof IOException || isRetryable(e))
        .onRetryExhaustedThrow((spec, sig) -> sig.failure());

// 只对幂等操作重试；POST 要配 Idempotency-Key
// 只重试 5xx 与网络异常，4xx 重试没有意义
// 退避序列约 200ms -> 400ms -> 800ms，加 ±50% 抖动'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '重试的三条纪律：只重试可能成功的错误（网络异常、502/503/504）、必须退避且带抖动、必须有次数上限且总时长小于上游超时。最后一条经常被违反：下游重试 3 次、每次 2 秒，上游只等 3 秒，于是上游先超时，重试结果全部被丢弃，白做三次。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '重试的三条纪律：只重试可能成功的错误（网络异常、502/503/504）、必须退避且带抖动、必须有次数上限且总时长小于上游超时。最后一条经常被违反：下游重试 3 次、每次 2 秒，上游只等 3 秒，于是上游先超时，重试结果全部被丢弃，白做三次。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '重试会放大流量',
       '服务已经过载时，重试等于给火上浇油——三倍请求打进来，彻底压死。所以熔断要先于重试生效：连续失败达到阈值就快速失败一段时间，让下游有机会恢复。重试是给「偶发故障」用的，不是给「持续故障」用的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '重试会放大流量', body_md = '服务已经过载时，重试等于给火上浇油——三倍请求打进来，彻底压死。所以熔断要先于重试生效：连续失败达到阈值就快速失败一段时间，让下游有机会恢复。重试是给「偶发故障」用的，不是给「持续故障」用的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-timeout-retry') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '网关是所有请求的必经之路，也是最适合做横切关注点的地方：鉴权、限流、超时、重试、灰度、日志。放在网关的好处是统一，坏处是「看不见的业务逻辑」——出问题时容易漏掉这一层。判断标准：与业务无关的放网关，与业务有关的放服务。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '网关是所有请求的必经之路，也是最适合做横切关注点的地方：鉴权、限流、超时、重试、灰度、日志。放在网关的好处是统一，坏处是「看不见的业务逻辑」——出问题时容易漏掉这一层。判断标准：与业务无关的放网关，与业务有关的放服务。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '横切能力放哪层',
       '| 能力 | 网关 | 服务 |
| --- | --- | --- |
| 身份校验（签名/token 有效性） | 适合 | 不适合 |
| 权限判断（能不能改这条单） | 不适合 | 适合 |
| 全局限流 | 适合 | 补充 |
| 业务限流（每用户下单频次） | 不适合 | 适合 |
| 超时与重试 | 适合 | 按需 |
| 请求日志与 trace | 适合 | 适合 |

权限判断放网关的团队，最后都会在网关里写业务查询——这层代码没法单测、没法本地跑，是最难维护的一类。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '横切能力放哪层', body_md = '| 能力 | 网关 | 服务 |
| --- | --- | --- |
| 身份校验（签名/token 有效性） | 适合 | 不适合 |
| 权限判断（能不能改这条单） | 不适合 | 适合 |
| 全局限流 | 适合 | 补充 |
| 业务限流（每用户下单频次） | 不适合 | 适合 |
| 超时与重试 | 适合 | 按需 |
| 请求日志与 trace | 适合 | 适合 |

权限判断放网关的团队，最后都会在网关里写业务查询——这层代码没法单测、没法本地跑，是最难维护的一类。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'bash', '限流返回什么才算「友好」',
       'HTTP/1.1 429 Too Many Requests
Retry-After: 12
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 0
X-RateLimit-Reset: 1733025600
Content-Type: application/problem+json

{"type":"https://api.example.com/problems/rate-limit",
 "title":"请求过于频繁","status":429,"retryAfter":12}

# 只回 429 不带 Retry-After，客户端只能盲目重试，
# 反而把限流窗口填满，形成自我加剧的拥塞', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '限流返回什么才算「友好」', body_md = 'HTTP/1.1 429 Too Many Requests
Retry-After: 12
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 0
X-RateLimit-Reset: 1733025600
Content-Type: application/problem+json

{"type":"https://api.example.com/problems/rate-limit",
 "title":"请求过于频繁","status":429,"retryAfter":12}

# 只回 429 不带 Retry-After，客户端只能盲目重试，
# 反而把限流窗口填满，形成自我加剧的拥塞'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '限流要分层：入口按 IP 或租户粗粒度拦，服务内按用户与接口细粒度拦。只做单机限流，扩容后阈值会翻倍；只做网关限流，内部调用绕过网关就失效。两者都要有，且阈值要能从配置中心调——大促前改限流值不该走一次发版。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '限流要分层：入口按 IP 或租户粗粒度拦，服务内按用户与接口细粒度拦。只做单机限流，扩容后阈值会翻倍；只做网关限流，内部调用绕过网关就失效。两者都要有，且阈值要能从配置中心调——大促前改限流值不该走一次发版。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '幂等键要在网关之前生成',
       '如果幂等键由服务端生成，重试时就是新的键，保护立刻失效。正确位置是「发起业务动作的地方」：前端点提交时生成一次，重试沿用同一个；服务间调用由上游生成并透传。网关只负责透传，不该自己造键。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '幂等键要在网关之前生成', body_md = '如果幂等键由服务端生成，重试时就是新的键，保护立刻失效。正确位置是「发起业务动作的地方」：前端点提交时生成一次，重试沿用同一个；服务间调用由上游生成并透传。网关只负责透传，不该自己造键。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'http-rest-basics' AND l.slug = 'http-gateway') AND sort_order > 5;

