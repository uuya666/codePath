-- SSE 流式接口 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = 'SSE 协议'
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND title = '流式协议';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '流式响应为什么难', 1 FROM course co
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '流式响应为什么难');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND title = '流式响应为什么难' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'SSE 协议', 2 FROM course co
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'SSE 协议');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND title = 'SSE 协议' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '服务端实现', 3 FROM course co
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '服务端实现');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND title = '服务端实现' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '前端实现', 4 FROM course co
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '前端实现');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND title = '前端实现' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'LLM 场景的流式', 5 FROM course co
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'LLM 场景的流式');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND title = 'LLM 场景的流式' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '可靠性与运维', 6 FROM course co
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '可靠性与运维');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND title = '可靠性与运维' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '可观测', 7 FROM course co
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '可观测');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND title = '可观测' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '落地清单', 8 FROM course co
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '落地清单');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND title = '落地清单' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-why-stream', '为什么需要流式', 1,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流式响应为什么难'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-why-stream');
UPDATE lesson SET title = '为什么需要流式', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流式响应为什么难')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-why-stream';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-vs-websocket', 'SSE 与 WebSocket 的选择', 2,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流式响应为什么难'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-vs-websocket');
UPDATE lesson SET title = 'SSE 与 WebSocket 的选择', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流式响应为什么难')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-vs-websocket';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-event-format', '事件格式', 1,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'SSE 协议'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-event-format');
UPDATE lesson SET title = '事件格式', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'SSE 协议')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-event-format';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-reconnect', '断线重连与 Last-Event-ID', 2,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'SSE 协议'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-reconnect');
UPDATE lesson SET title = '断线重连与 Last-Event-ID', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'SSE 协议')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-reconnect';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-heartbeat', '心跳与超时', 3,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'SSE 协议'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-heartbeat');
UPDATE lesson SET title = '心跳与超时', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'SSE 协议')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-heartbeat';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-spring-mvc', 'Spring MVC 的 SseEmitter', 1,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '服务端实现'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-spring-mvc');
UPDATE lesson SET title = 'Spring MVC 的 SseEmitter', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '服务端实现')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-spring-mvc';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-webflux', 'WebFlux 的 Flux 流', 2,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '服务端实现'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-webflux');
UPDATE lesson SET title = 'WebFlux 的 Flux 流', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '服务端实现')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-webflux';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-backpressure', '背压与慢消费者', 3,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '服务端实现'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-backpressure');
UPDATE lesson SET title = '背压与慢消费者', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '服务端实现')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-backpressure';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-eventsource', 'EventSource 的用法与限制', 1,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '前端实现'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-eventsource');
UPDATE lesson SET title = 'EventSource 的用法与限制', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '前端实现')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-eventsource';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-fetch-stream', 'fetch 与 ReadableStream', 2,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '前端实现'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-fetch-stream');
UPDATE lesson SET title = 'fetch 与 ReadableStream', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '前端实现')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-fetch-stream';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-ui-state', '流式 UI 的状态机', 3,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '前端实现'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-ui-state');
UPDATE lesson SET title = '流式 UI 的状态机', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '前端实现')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-ui-state';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-llm-token', '逐 token 输出', 1,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'LLM 场景的流式'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-llm-token');
UPDATE lesson SET title = '逐 token 输出', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'LLM 场景的流式')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-llm-token';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-stream-protocol', '事件类型设计', 2,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'LLM 场景的流式'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-stream-protocol');
UPDATE lesson SET title = '事件类型设计', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'LLM 场景的流式')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-stream-protocol';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-cancel', '中途取消', 3,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'LLM 场景的流式'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-cancel');
UPDATE lesson SET title = '中途取消', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'LLM 场景的流式')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-cancel';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-gateway', '网关与代理配置', 1,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '可靠性与运维'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-gateway');
UPDATE lesson SET title = '网关与代理配置', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '可靠性与运维')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-gateway';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-reconnect-state', '断线后的状态补齐', 2,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '可靠性与运维'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-reconnect-state');
UPDATE lesson SET title = '断线后的状态补齐', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '可靠性与运维')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-reconnect-state';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-metrics', '连接数与延迟指标', 1,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '可观测'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-metrics');
UPDATE lesson SET title = '连接数与延迟指标', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '可观测')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-metrics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-debug', '抓包与排障', 2,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '可观测'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-debug');
UPDATE lesson SET title = '抓包与排障', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '可观测')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-debug';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-capacity', '并发连接容量估算', 1,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '落地清单'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-capacity');
UPDATE lesson SET title = '并发连接容量估算', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '落地清单')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-capacity';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-checklist', '上线清单', 2,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html', '演示内容·基于 WHATWG SSE 规范重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '落地清单'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-checklist');
UPDATE lesson SET title = '上线清单', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '落地清单')
WHERE course_id = (SELECT id FROM course WHERE slug = 'sse-stream-basics') AND slug = 'sse-checklist';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '普通 HTTP 是「一次性交付」：服务端把响应完整算完、定好 `Content-Length`、一次发出去。这套模型对查询接口没问题，但对「生成一段长文本」「导出十万行数据」「盯着任务进度」就不合适——用户要等十几秒才看到第一个字。流式做的事情很简单：把一个大响应拆成很多小段，算出一段就发一段。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '普通 HTTP 是「一次性交付」：服务端把响应完整算完、定好 `Content-Length`、一次发出去。这套模型对查询接口没问题，但对「生成一段长文本」「导出十万行数据」「盯着任务进度」就不合适——用户要等十几秒才看到第一个字。流式做的事情很简单：把一个大响应拆成很多小段，算出一段就发一段。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '四种「持续获取数据」的方式',
       '| 方式 | 方向 | 协议成本 | 典型场景 |
| --- | --- | --- | --- |
| 轮询 | 客户端拉 | 低，但空转多 | 任务状态、低频更新 |
| 长轮询 | 客户端拉，服务端挂起 | 中，占连接 | 消息通知 |
| SSE | 服务端推，单向 | 低，就是 HTTP | LLM 输出、进度流 |
| WebSocket | 双向 | 高，需升级协议 | 协作编辑、游戏 |

选型的第一问不是「哪个先进」，而是「需不需要客户端持续往服务端发消息」。不需要，SSE 就够了，而且它走的是普通 HTTP，网关、鉴权、日志全都能复用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '四种「持续获取数据」的方式', body_md = '| 方式 | 方向 | 协议成本 | 典型场景 |
| --- | --- | --- | --- |
| 轮询 | 客户端拉 | 低，但空转多 | 任务状态、低频更新 |
| 长轮询 | 客户端拉，服务端挂起 | 中，占连接 | 消息通知 |
| SSE | 服务端推，单向 | 低，就是 HTTP | LLM 输出、进度流 |
| WebSocket | 双向 | 高，需升级协议 | 协作编辑、游戏 |

选型的第一问不是「哪个先进」，而是「需不需要客户端持续往服务端发消息」。不需要，SSE 就够了，而且它走的是普通 HTTP，网关、鉴权、日志全都能复用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'SSE 的代价也很明确：它是单向的，客户端只能发一个初始请求；它依赖长连接，每个连接占一个 fd 和一份内存；中间的代理、CDN 默认会缓冲响应，不关掉缓冲就变成「最后一次性吐出」。前两条是设计约束，第三条是纯粹的配置坑，也是上线后最常见的故障。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'SSE 的代价也很明确：它是单向的，客户端只能发一个初始请求；它依赖长连接，每个连接占一个 fd 和一份内存；中间的代理、CDN 默认会缓冲响应，不关掉缓冲就变成「最后一次性吐出」。前两条是设计约束，第三条是纯粹的配置坑，也是上线后最常见的故障。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, NULL, '流式与一次性交付的差别在头部',
       '# 一次性：算完再发，长度已知
HTTP/1.1 200 OK
Content-Type: application/json
Content-Length: 20480

# 流式：长度未知，分块发送
HTTP/1.1 200 OK
Content-Type: text/event-stream
Cache-Control: no-cache
Connection: keep-alive
Transfer-Encoding: chunked

# 关键：不要设 Content-Length，也不要用 gzip 中间件
# 压缩会攒够一个块才输出，流式立刻退化成一次性', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '流式与一次性交付的差别在头部', body_md = '# 一次性：算完再发，长度已知
HTTP/1.1 200 OK
Content-Type: application/json
Content-Length: 20480

# 流式：长度未知，分块发送
HTTP/1.1 200 OK
Content-Type: text/event-stream
Cache-Control: no-cache
Connection: keep-alive
Transfer-Encoding: chunked

# 关键：不要设 Content-Length，也不要用 gzip 中间件
# 压缩会攒够一个块才输出，流式立刻退化成一次性'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '流式接口不要参与「统一响应包装」',
       '很多项目的全局响应处理器会把返回值包成 `{code,data,msg}`，再统一 JSON 序列化——流式接口一旦被包住，就永远吐不出第一个字节。这类接口要在过滤器或切面里显式排除，并单独设 `Content-Type`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '流式接口不要参与「统一响应包装」', body_md = '很多项目的全局响应处理器会把返回值包成 `{code,data,msg}`，再统一 JSON 序列化——流式接口一旦被包住，就永远吐不出第一个字节。这类接口要在过滤器或切面里显式排除，并单独设 `Content-Type`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-why-stream') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '两者的核心差别是「谁需要主动说话」。SSE 只有服务端 → 客户端一个方向，客户端要发新指令就新开一个请求；WebSocket 是全双工，一条连接上双方随时能发。如果业务是「用户点一下，服务端持续吐结果」，SSE 的模型刚好；如果是「双方持续互相推送」，WebSocket 才值得。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '两者的核心差别是「谁需要主动说话」。SSE 只有服务端 → 客户端一个方向，客户端要发新指令就新开一个请求；WebSocket 是全双工，一条连接上双方随时能发。如果业务是「用户点一下，服务端持续吐结果」，SSE 的模型刚好；如果是「双方持续互相推送」，WebSocket 才值得。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '逐项对比',
       '| 维度 | SSE | WebSocket |
| --- | --- | --- |
| 方向 | 单向（服务端→客户端） | 双向 |
| 协议 | 普通 HTTP | 需 Upgrade 握手 |
| 自动重连 | 浏览器内建 | 自己实现 |
| 断点续传 | 内建 Last-Event-ID | 自己实现 |
| 代理兼容 | 好（关缓冲即可） | 需支持 Upgrade |
| 消息格式 | 文本 | 文本 + 二进制 |
| 连接数成本 | 每连接一个 HTTP | 每连接一个长连接 |

「自动重连 + 断点续传」是 SSE 被低估的优势：这两件事在 WebSocket 里都要自己写，而且很容易写错。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '逐项对比', body_md = '| 维度 | SSE | WebSocket |
| --- | --- | --- |
| 方向 | 单向（服务端→客户端） | 双向 |
| 协议 | 普通 HTTP | 需 Upgrade 握手 |
| 自动重连 | 浏览器内建 | 自己实现 |
| 断点续传 | 内建 Last-Event-ID | 自己实现 |
| 代理兼容 | 好（关缓冲即可） | 需支持 Upgrade |
| 消息格式 | 文本 | 文本 + 二进制 |
| 连接数成本 | 每连接一个 HTTP | 每连接一个长连接 |

「自动重连 + 断点续传」是 SSE 被低估的优势：这两件事在 WebSocket 里都要自己写，而且很容易写错。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'js', '两种客户端写法的手感差异',
       '// SSE：六行拿到「自动重连 + 事件分发」
const es = new EventSource("/api/v1/chat/stream?id=42");
es.addEventListener("delta", e => append(e.data));
es.addEventListener("done", () => es.close());
es.onerror = () => console.warn("会自动重连");

// WebSocket：重连、心跳、序号补齐都要自己写
const ws = new WebSocket("wss://api.example.com/ws");
ws.onclose = () => setTimeout(reconnect, backoff());
setInterval(() => ws.send(JSON.stringify({type:"ping"})), 30000);

// SSE 不能自定义请求头，需要鉴权时只能靠 Cookie 或 query 参数
// 这也是它最常见的「用不了」原因', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '两种客户端写法的手感差异', body_md = '// SSE：六行拿到「自动重连 + 事件分发」
const es = new EventSource("/api/v1/chat/stream?id=42");
es.addEventListener("delta", e => append(e.data));
es.addEventListener("done", () => es.close());
es.onerror = () => console.warn("会自动重连");

// WebSocket：重连、心跳、序号补齐都要自己写
const ws = new WebSocket("wss://api.example.com/ws");
ws.onclose = () => setTimeout(reconnect, backoff());
setInterval(() => ws.send(JSON.stringify({type:"ping"})), 30000);

// SSE 不能自定义请求头，需要鉴权时只能靠 Cookie 或 query 参数
// 这也是它最常见的「用不了」原因'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '选 SSE 的三个前提：只需要服务端推送、能接受用 Cookie 或短期票据鉴权、链路中的代理可以关闭缓冲。任何一条不满足，就老老实实上 WebSocket。反过来，只因为「WebSocket 更酷」而选它，最后往往要多写重连、心跳、序号、背压四套机制，代码量翻三倍。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '选 SSE 的三个前提：只需要服务端推送、能接受用 Cookie 或短期票据鉴权、链路中的代理可以关闭缓冲。任何一条不满足，就老老实实上 WebSocket。反过来，只因为「WebSocket 更酷」而选它，最后往往要多写重连、心跳、序号、背压四套机制，代码量翻三倍。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别在同一条链路上混用两种',
       '有的系统用 SSE 推文本、又用 WebSocket 推通知，结果两份连接管理、两套鉴权、两套监控。除非有明确的二进制或双向需求，否则统一一种，运维成本差很多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在同一条链路上混用两种', body_md = '有的系统用 SSE 推文本、又用 WebSocket 推通知，结果两份连接管理、两套鉴权、两套监控。除非有明确的二进制或双向需求，否则统一一种，运维成本差很多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-vs-websocket') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'SSE 的报文格式只有五个字段：`event`（事件名）、`data`（载荷）、`id`（游标）、`retry`（重连间隔）、以及以 `:` 开头的注释行。字段后面跟一个冒号和一个空格，一行一个字段，**空行表示一条消息结束**。格式错一个空行，浏览器就会把两条消息粘成一条。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'SSE 的报文格式只有五个字段：`event`（事件名）、`data`（载荷）、`id`（游标）、`retry`（重连间隔）、以及以 `:` 开头的注释行。字段后面跟一个冒号和一个空格，一行一个字段，**空行表示一条消息结束**。格式错一个空行，浏览器就会把两条消息粘成一条。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, '图 1 · SSE 的消息时序与断线续传',
       'sse-event-format', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = '图 1 · SSE 的消息时序与断线续传', body_md = 'sse-event-format'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`data` 可以跨多行，多行会被拼成一个字符串并以换行连接；但 JSON 里的换行会被破坏，所以实践上总是把整个 JSON 压成一行放进 `data`。`event` 缺省时浏览器按 `message` 事件分发，这就是为什么很多示例只写 `data:` 也能用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`data` 可以跨多行，多行会被拼成一个字符串并以换行连接；但 JSON 里的换行会被破坏，所以实践上总是把整个 JSON 压成一行放进 `data`。`event` 缺省时浏览器按 `message` 事件分发，这就是为什么很多示例只写 `data:` 也能用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, NULL, '一条完整的事件流',
       ': 这是注释行，常用来做心跳，客户端会忽略

event: delta
id: 17
data: {"text":"你好","index":0}

event: delta
id: 18
data: {"text":"，世界","index":1}

event: done
data: {"total":2,"reason":"stop"}

// 每个字段后面是「冒号 + 空格」，空行分隔消息
// id 会写进 Last-Event-ID，重连时自动带回
// 没有 id 的消息不参与续传', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '一条完整的事件流', body_md = ': 这是注释行，常用来做心跳，客户端会忽略

event: delta
id: 17
data: {"text":"你好","index":0}

event: delta
id: 18
data: {"text":"，世界","index":1}

event: done
data: {"total":2,"reason":"stop"}

// 每个字段后面是「冒号 + 空格」，空行分隔消息
// id 会写进 Last-Event-ID，重连时自动带回
// 没有 id 的消息不参与续传'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '中文与 emoji 要走 UTF-8 字节流',
       '`text/event-stream` 默认按 UTF-8 解码。如果服务端用平台默认编码（Windows 上是 GBK）输出，中文会变成乱码，而且只在部署到某些机器上出现。显式设 `charset=UTF-8`，并在写出前确认字符串已按 UTF-8 编码。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '中文与 emoji 要走 UTF-8 字节流', body_md = '`text/event-stream` 默认按 UTF-8 解码。如果服务端用平台默认编码（Windows 上是 GBK）输出，中文会变成乱码，而且只在部署到某些机器上出现。显式设 `charset=UTF-8`，并在写出前确认字符串已按 UTF-8 编码。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '网络断开是常态，不是异常。SSE 的设计很务实：连接断了，浏览器自己重连，并把最后收到的 `id` 放进 `Last-Event-ID` 请求头。服务端读到这个头，就知道该从哪继续，而不是从头再讲一遍。这套机制是内建的，但只有「服务端真的用了 id」才生效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '网络断开是常态，不是异常。SSE 的设计很务实：连接断了，浏览器自己重连，并把最后收到的 `id` 放进 `Last-Event-ID` 请求头。服务端读到这个头，就知道该从哪继续，而不是从头再讲一遍。这套机制是内建的，但只有「服务端真的用了 id」才生效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, '图 1 · 一条 SSE 连接的建立、心跳、断线与续传',
       'sse-connection-lifecycle', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = '图 1 · 一条 SSE 连接的建立、心跳、断线与续传', body_md = 'sse-connection-lifecycle'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`id` 的取值必须是「可比较、可定位」的游标：消息序号、事件表主键、时间戳加序号都行，但不能是随机 UUID——重连时服务端没法用它找到「之后」的消息。同一个流里的 id 要单调递增，否则续传会漏或重。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`id` 的取值必须是「可比较、可定位」的游标：消息序号、事件表主键、时间戳加序号都行，但不能是随机 UUID——重连时服务端没法用它找到「之后」的消息。同一个流里的 id 要单调递增，否则续传会漏或重。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, 'java', '按 Last-Event-ID 续传',
       '@GetMapping(value = "/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
SseEmitter stream(@RequestHeader(value = "Last-Event-ID", required = false) Long lastId) {
    var emitter = new SseEmitter(0L);   // 0 表示不超时
    long from = lastId == null ? 0 : lastId;
    eventService.replayAfter(from).forEach(e -> {
        emitter.send(SseEmitter.event()
                .id(String.valueOf(e.seq()))
                .name(e.type())
                .data(e.payload(), MediaType.APPLICATION_JSON));
    });
    return emitter;
}

// 注意：重连时浏览器带的是「最后一个成功处理的 id」
// 所以服务端要从 id+1 开始，重复发送会让客户端重复渲染', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '按 Last-Event-ID 续传', body_md = '@GetMapping(value = "/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
SseEmitter stream(@RequestHeader(value = "Last-Event-ID", required = false) Long lastId) {
    var emitter = new SseEmitter(0L);   // 0 表示不超时
    long from = lastId == null ? 0 : lastId;
    eventService.replayAfter(from).forEach(e -> {
        emitter.send(SseEmitter.event()
                .id(String.valueOf(e.seq()))
                .name(e.type())
                .data(e.payload(), MediaType.APPLICATION_JSON));
    });
    return emitter;
}

// 注意：重连时浏览器带的是「最后一个成功处理的 id」
// 所以服务端要从 id+1 开始，重复发送会让客户端重复渲染'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 5, NULL, '重连相关的三件事',
       '| 机制 | 默认值 | 怎么改 |
| --- | --- | --- |
| 重连间隔 | 约 3 秒 | 服务端发 `retry: 5000` |
| 游标 | `Last-Event-ID` 头 | 每条消息带 `id:` |
| 停止重连 | 返回 204 或非 200 | 主动结束流 |

「返回 204 停止重连」是个好用的技巧：任务完成后如果直接关连接，浏览器会以为断线并重新连上，形成无限重连。先发一条 `done` 事件，再让后续请求返回 204，客户端才会真正停下。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '重连相关的三件事', body_md = '| 机制 | 默认值 | 怎么改 |
| --- | --- | --- |
| 重连间隔 | 约 3 秒 | 服务端发 `retry: 5000` |
| 游标 | `Last-Event-ID` 头 | 每条消息带 `id:` |
| 停止重连 | 返回 204 或非 200 | 主动结束流 |

「返回 204 停止重连」是个好用的技巧：任务完成后如果直接关连接，浏览器会以为断线并重新连上，形成无限重连。先发一条 `done` 事件，再让后续请求返回 204，客户端才会真正停下。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 6, NULL, '重连不能只靠客户端',
       '浏览器重连很勤快，但如果服务端每次都从头推全量，用户会看到内容重复两遍。正确做法是让「续传」成为服务端的一等能力：消息有 id、能按 id 查后续、查不到时明确告知「已过期，请重开」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 6);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '重连不能只靠客户端', body_md = '浏览器重连很勤快，但如果服务端每次都从头推全量，用户会看到内容重复两遍。正确做法是让「续传」成为服务端的一等能力：消息有 id、能按 id 查后续、查不到时明确告知「已过期，请重开」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect') AND sort_order = 6;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect') AND sort_order > 6;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '长连接最怕「中间设备以为你死了」。Nginx 的 `proxy_read_timeout` 默认 60 秒，云厂商的负载均衡常有 30~120 秒的空闲超时，客户端到服务端之间任何一跳先超时，连接就被悄悄切断。心跳的作用就是定期说一句「我还活着」，让这条链路上的每一跳都重置计时。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '长连接最怕「中间设备以为你死了」。Nginx 的 `proxy_read_timeout` 默认 60 秒，云厂商的负载均衡常有 30~120 秒的空闲超时，客户端到服务端之间任何一跳先超时，连接就被悄悄切断。心跳的作用就是定期说一句「我还活着」，让这条链路上的每一跳都重置计时。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '15 秒一次注释心跳',
       '@Component
class Heartbeat {
    private final ScheduledExecutorService scheduler =
            Executors.newSingleThreadScheduledExecutor();

    void attach(SseEmitter emitter) {
        var task = scheduler.scheduleAtFixedRate(() -> {
            try {
                emitter.send(SseEmitter.event().comment("ping"));
            } catch (Exception e) {
                emitter.completeWithError(e);   // 写失败说明连接已断
            }
        }, 0, 15, TimeUnit.SECONDS);
        emitter.onCompletion(() -> task.cancel(true));
        emitter.onTimeout(() -> task.cancel(true));
    }
}

// 注释行（以 : 开头）不会触发客户端事件，是最轻的心跳
// 不要用 data: 心跳，否则客户端要写一堆「忽略空消息」的判断', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '15 秒一次注释心跳', body_md = '@Component
class Heartbeat {
    private final ScheduledExecutorService scheduler =
            Executors.newSingleThreadScheduledExecutor();

    void attach(SseEmitter emitter) {
        var task = scheduler.scheduleAtFixedRate(() -> {
            try {
                emitter.send(SseEmitter.event().comment("ping"));
            } catch (Exception e) {
                emitter.completeWithError(e);   // 写失败说明连接已断
            }
        }, 0, 15, TimeUnit.SECONDS);
        emitter.onCompletion(() -> task.cancel(true));
        emitter.onTimeout(() -> task.cancel(true));
    }
}

// 注释行（以 : 开头）不会触发客户端事件，是最轻的心跳
// 不要用 data: 心跳，否则客户端要写一堆「忽略空消息」的判断'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '心跳间隔要小于链路上最短的空闲超时，通常取 15~30 秒。设得太长没意义，设得太短会浪费带宽——一条 20 字节的注释，一万个连接每 15 秒一次就是每秒 13KB，不多但也不必要。关键是把它和代理配置对齐，而不是拍一个数字。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '心跳间隔要小于链路上最短的空闲超时，通常取 15~30 秒。设得太长没意义，设得太短会浪费带宽——一条 20 字节的注释，一万个连接每 15 秒一次就是每秒 13KB，不多但也不必要。关键是把它和代理配置对齐，而不是拍一个数字。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '超时配置要对齐',
       '| 位置 | 配置 | 建议 |
| --- | --- | --- |
| Nginx | `proxy_read_timeout` | 大于心跳间隔的 2 倍 |
| 负载均衡 | idle timeout | 同上，很多云默认 60s |
| 服务端 | SseEmitter 超时 | 0（不超时）或远大于业务时长 |
| 客户端 | 自己判活 | 超过 3 个心跳周期无数据就重连 |

服务端设 `SseEmitter(0L)` 表示永不超时，但这要求应用自己有清理机制，否则断开的连接会一直占着内存。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '超时配置要对齐', body_md = '| 位置 | 配置 | 建议 |
| --- | --- | --- |
| Nginx | `proxy_read_timeout` | 大于心跳间隔的 2 倍 |
| 负载均衡 | idle timeout | 同上，很多云默认 60s |
| 服务端 | SseEmitter 超时 | 0（不超时）或远大于业务时长 |
| 客户端 | 自己判活 | 超过 3 个心跳周期无数据就重连 |

服务端设 `SseEmitter(0L)` 表示永不超时，但这要求应用自己有清理机制，否则断开的连接会一直占着内存。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '写失败要及时清理',
       '客户端断网时 TCP 可能不会立刻报错，直到下一次写出才抛异常。所以心跳不只是「保活」，也是「探活」：写失败就 `complete()` 并释放资源。没有这一步，网关侧连接数会缓慢上涨，直到 fd 耗尽。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '写失败要及时清理', body_md = '客户端断网时 TCP 可能不会立刻报错，直到下一次写出才抛异常。所以心跳不只是「保活」，也是「探活」：写失败就 `complete()` 并释放资源。没有这一步，网关侧连接数会缓慢上涨，直到 fd 耗尽。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-heartbeat') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Spring MVC 从 4.2 起提供 `SseEmitter`：controller 返回它，容器把请求转成异步，业务线程随后往里写事件。关键点是「返回之后 controller 方法就结束了」，后续写事件发生在别的线程——所以任何依赖 `ThreadLocal` 的东西（比如 `RequestContextHolder`）在这里都拿不到。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Spring MVC 从 4.2 起提供 `SseEmitter`：controller 返回它，容器把请求转成异步，业务线程随后往里写事件。关键点是「返回之后 controller 方法就结束了」，后续写事件发生在别的线程——所以任何依赖 `ThreadLocal` 的东西（比如 `RequestContextHolder`）在这里都拿不到。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '最小可用的流式接口',
       '@GetMapping(value = "/api/v1/tasks/{id}/stream",
            produces = MediaType.TEXT_EVENT_STREAM_VALUE)
public SseEmitter stream(@PathVariable String id) {
    SseEmitter emitter = new SseEmitter(0L);
    ExecutorService pool = Executors.newVirtualThreadPerTaskExecutor();
    pool.submit(() -> {
        try {
            for (Progress p : taskService.watch(id)) {
                emitter.send(SseEmitter.event()
                        .id(String.valueOf(p.seq()))
                        .name("progress")
                        .data(p, MediaType.APPLICATION_JSON));
            }
            emitter.send(SseEmitter.event().name("done").data("{}"));
            emitter.complete();
        } catch (Exception e) {
            emitter.completeWithError(e);   // 客户端会收到 onerror
        }
    });
    return emitter;
}

// SSE 占的是「异步请求」，不是 servlet 线程；
// 但默认 Async 超时会掐断连接，要配 spring.mvc.async.request-timeout', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '最小可用的流式接口', body_md = '@GetMapping(value = "/api/v1/tasks/{id}/stream",
            produces = MediaType.TEXT_EVENT_STREAM_VALUE)
public SseEmitter stream(@PathVariable String id) {
    SseEmitter emitter = new SseEmitter(0L);
    ExecutorService pool = Executors.newVirtualThreadPerTaskExecutor();
    pool.submit(() -> {
        try {
            for (Progress p : taskService.watch(id)) {
                emitter.send(SseEmitter.event()
                        .id(String.valueOf(p.seq()))
                        .name("progress")
                        .data(p, MediaType.APPLICATION_JSON));
            }
            emitter.send(SseEmitter.event().name("done").data("{}"));
            emitter.complete();
        } catch (Exception e) {
            emitter.completeWithError(e);   // 客户端会收到 onerror
        }
    });
    return emitter;
}

// SSE 占的是「异步请求」，不是 servlet 线程；
// 但默认 Async 超时会掐断连接，要配 spring.mvc.async.request-timeout'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`SseEmitter` 的三种结束方式要分清楚：`complete()` 正常结束、`completeWithError()` 让客户端收到错误事件、超时则由容器触发 `onTimeout`。无论哪种，都要在回调里释放业务侧资源（订阅、定时任务、队列消费者），否则连接断了但后台还在算。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`SseEmitter` 的三种结束方式要分清楚：`complete()` 正常结束、`completeWithError()` 让客户端收到错误事件、超时则由容器触发 `onTimeout`。无论哪种，都要在回调里释放业务侧资源（订阅、定时任务、队列消费者），否则连接断了但后台还在算。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '生命周期回调',
       '| 回调 | 触发时机 | 该做什么 |
| --- | --- | --- |
| onCompletion | 正常完成 | 取消订阅、停心跳 |
| onTimeout | 超过 async 超时 | 同上，并 complete |
| onError | 写失败或容器异常 | 同上，记日志 |

三个回调里的清理逻辑往往重复，抽成一个 `Runnable cleanup` 注册三次，比各写一遍更不容易漏。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '生命周期回调', body_md = '| 回调 | 触发时机 | 该做什么 |
| --- | --- | --- |
| onCompletion | 正常完成 | 取消订阅、停心跳 |
| onTimeout | 超过 async 超时 | 同上，并 complete |
| onError | 写失败或容器异常 | 同上，记日志 |

三个回调里的清理逻辑往往重复，抽成一个 `Runnable cleanup` 注册三次，比各写一遍更不容易漏。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别在 @Transactional 方法里开流',
       '流式响应会一直持有连接，而事务要等方法返回才提交。把两者放在一起，事务会被拖到流结束才提交，期间锁一直不释放，其他请求全部排队。正确做法是先提交事务，再开流。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在 @Transactional 方法里开流', body_md = '流式响应会一直持有连接，而事务要等方法返回才提交。把两者放在一起，事务会被拖到流结束才提交，期间锁一直不释放，其他请求全部排队。正确做法是先提交事务，再开流。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-spring-mvc') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'WebFlux 的写法更贴近本质：返回一个 `Flux<ServerSentEvent>`，框架负责订阅并把每个元素编码成 SSE 帧。好处是背压由 Reactor 承担——下游消费慢，上游就少发，而不是像 MVC 那样把事件堆在内存里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'WebFlux 的写法更贴近本质：返回一个 `Flux<ServerSentEvent>`，框架负责订阅并把每个元素编码成 SSE 帧。好处是背压由 Reactor 承担——下游消费慢，上游就少发，而不是像 MVC 那样把事件堆在内存里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', 'Flux 版的流式接口',
       '@GetMapping(value = "/api/v1/chat/stream",
            produces = MediaType.TEXT_EVENT_STREAM_VALUE)
public Flux<ServerSentEvent<String>> chat(@RequestParam String q) {
    return llmClient.generate(q)
            .map(chunk -> ServerSentEvent.<String>builder()
                    .id(String.valueOf(chunk.seq()))
                    .event("delta")
                    .data(chunk.text())
                    .build())
            .concatWith(Flux.just(ServerSentEvent.<String>builder()
                    .event("done").data("{}").build()))
            .timeout(Duration.ofMinutes(2))
            .onErrorResume(e -> Flux.just(ServerSentEvent.<String>builder()
                    .event("error").data("{\"code\":\"LLM_FAILED\"}").build()));
}

// 返回 Flux 后框架自动分包写出；
// 需要自定义帧格式时才用 ServerSentEvent，纯文本可直接返回 Flux<String>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = 'Flux 版的流式接口', body_md = '@GetMapping(value = "/api/v1/chat/stream",
            produces = MediaType.TEXT_EVENT_STREAM_VALUE)
public Flux<ServerSentEvent<String>> chat(@RequestParam String q) {
    return llmClient.generate(q)
            .map(chunk -> ServerSentEvent.<String>builder()
                    .id(String.valueOf(chunk.seq()))
                    .event("delta")
                    .data(chunk.text())
                    .build())
            .concatWith(Flux.just(ServerSentEvent.<String>builder()
                    .event("done").data("{}").build()))
            .timeout(Duration.ofMinutes(2))
            .onErrorResume(e -> Flux.just(ServerSentEvent.<String>builder()
                    .event("error").data("{\"code\":\"LLM_FAILED\"}").build()));
}

// 返回 Flux 后框架自动分包写出；
// 需要自定义帧格式时才用 ServerSentEvent，纯文本可直接返回 Flux<String>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'WebFlux 的坑集中在「阻塞调用」。在 `map` 里调一次同步 JDBC 或 `Thread.sleep`，整个 event loop 线程就被占住，其他连接全部卡住——表现是「一压测就全站超时」。所有 IO 都要走响应式客户端，或者用 `subscribeOn(Schedulers.boundedElastic())` 隔离。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'WebFlux 的坑集中在「阻塞调用」。在 `map` 里调一次同步 JDBC 或 `Thread.sleep`，整个 event loop 线程就被占住，其他连接全部卡住——表现是「一压测就全站超时」。所有 IO 都要走响应式客户端，或者用 `subscribeOn(Schedulers.boundedElastic())` 隔离。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'MVC 与 WebFlux 的取舍',
       '| 维度 | SseEmitter | Flux |
| --- | --- | --- |
| 线程模型 | 每连接一个业务线程/虚拟线程 | 事件循环，无阻塞 |
| 背压 | 无，靠队列 | 原生支持 |
| 学习成本 | 低 | 中（要理解操作符） |
| 连接数上限 | 受线程数限制 | 受内存与 fd 限制 |
| 现有阻塞代码 | 直接可用 | 要改造 |

几千连接以内，`SseEmitter` + 虚拟线程完全够用；上万并发才需要认真考虑 WebFlux，而那时瓶颈往往先出现在网关。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'MVC 与 WebFlux 的取舍', body_md = '| 维度 | SseEmitter | Flux |
| --- | --- | --- |
| 线程模型 | 每连接一个业务线程/虚拟线程 | 事件循环，无阻塞 |
| 背压 | 无，靠队列 | 原生支持 |
| 学习成本 | 低 | 中（要理解操作符） |
| 连接数上限 | 受线程数限制 | 受内存与 fd 限制 |
| 现有阻塞代码 | 直接可用 | 要改造 |

几千连接以内，`SseEmitter` + 虚拟线程完全够用；上万并发才需要认真考虑 WebFlux，而那时瓶颈往往先出现在网关。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'Flux 不会自动发心跳',
       '长时间没有元素时，连接会被中间设备判死。用 `Flux.interval` 合并一个注释心跳流，或者 `mergeWith(Flux.interval(...).map(i -> ServerSentEvent.builder().comment("ping").build()))`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'Flux 不会自动发心跳', body_md = '长时间没有元素时，连接会被中间设备判死。用 `Flux.interval` 合并一个注释心跳流，或者 `mergeWith(Flux.interval(...).map(i -> ServerSentEvent.builder().comment("ping").build()))`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-webflux') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'SSE 没有应用层流控：服务端发多快，客户端就得接多快。一个网络很差的手机，接收速度可能只有发送速度的十分之一，中间的数据全堆在服务端的内存队列里。几十个这样的连接，就能把堆吃满——这类 OOM 的堆栈里看不到业务代码，只有 Netty 或 Tomcat 的写缓冲。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'SSE 没有应用层流控：服务端发多快，客户端就得接多快。一个网络很差的手机，接收速度可能只有发送速度的十分之一，中间的数据全堆在服务端的内存队列里。几十个这样的连接，就能把堆吃满——这类 OOM 的堆栈里看不到业务代码，只有 Netty 或 Tomcat 的写缓冲。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三种应对策略',
       '| 策略 | 做法 | 代价 |
| --- | --- | --- |
| 限速 | 按固定速率发 | 快用户也变慢 |
| 丢弃 | 队列满时丢旧事件 | 客户端状态可能不完整 |
| 断开 | 积压超阈值就关连接 | 用户要重连 |

三者通常组合使用：队列设上限、超限丢「可丢」的事件（如进度中间态）、连续超限就断开并让客户端带 `Last-Event-ID` 重连补齐。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种应对策略', body_md = '| 策略 | 做法 | 代价 |
| --- | --- | --- |
| 限速 | 按固定速率发 | 快用户也变慢 |
| 丢弃 | 队列满时丢旧事件 | 客户端状态可能不完整 |
| 断开 | 积压超阈值就关连接 | 用户要重连 |

三者通常组合使用：队列设上限、超限丢「可丢」的事件（如进度中间态）、连续超限就断开并让客户端带 `Last-Event-ID` 重连补齐。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '有界队列 + 丢弃策略',
       '// 每个连接一个有界队列，满了丢最旧的进度事件
BlockingQueue<Event> queue = new ArrayBlockingQueue<>(256);

void publish(Event e) {
    if (!queue.offer(e)) {
        if (e.droppable()) {
            dropped.increment();        // 计数并上报
            return;                     // 丢弃不阻塞业务线程
        }
        queue.poll();                   // 腾一个位置给关键事件
        queue.offer(e);
    }
}

// 关键：publish 绝不能阻塞业务线程
// 一旦阻塞，一个慢客户端会拖垮整条业务链路', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '有界队列 + 丢弃策略', body_md = '// 每个连接一个有界队列，满了丢最旧的进度事件
BlockingQueue<Event> queue = new ArrayBlockingQueue<>(256);

void publish(Event e) {
    if (!queue.offer(e)) {
        if (e.droppable()) {
            dropped.increment();        // 计数并上报
            return;                     // 丢弃不阻塞业务线程
        }
        queue.poll();                   // 腾一个位置给关键事件
        queue.offer(e);
    }
}

// 关键：publish 绝不能阻塞业务线程
// 一旦阻塞，一个慢客户端会拖垮整条业务链路'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '判断「慢消费者」不能只看发送失败，要看「写入耗时」。给每次 `send` 计时，超过阈值就记一次慢连接；同一连接连续多次超阈值，说明对方确实跟不上，该主动断开。这比等到 OOM 再查要早得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '判断「慢消费者」不能只看发送失败，要看「写入耗时」。给每次 `send` 计时，超过阈值就记一次慢连接；同一连接连续多次超阈值，说明对方确实跟不上，该主动断开。这比等到 OOM 再查要早得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '业务侧也要限流',
       'LLM 流式输出时，模型吐得比网络快是常态。在服务端做一次性缓冲再按帧发，或者干脆让上游按客户端消费速度拉取，比在网关层加缓冲更有效。缓冲只会把问题从「网络慢」变成「内存爆」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '业务侧也要限流', body_md = 'LLM 流式输出时，模型吐得比网络快是常态。在服务端做一次性缓冲再按帧发，或者干脆让上游按客户端消费速度拉取，比在网关层加缓冲更有效。缓冲只会把问题从「网络慢」变成「内存爆」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-backpressure') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`EventSource` 是浏览器内建的 SSE 客户端，三行代码就能接上，而且自带重连与 `Last-Event-ID`。但它有三个硬限制，决定了它只适合「简单场景」：只能发 GET、不能自定义请求头、跨域时必须用 `withCredentials` 且服务端不能返回 `*`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`EventSource` 是浏览器内建的 SSE 客户端，三行代码就能接上，而且自带重连与 `Last-Event-ID`。但它有三个硬限制，决定了它只适合「简单场景」：只能发 GET、不能自定义请求头、跨域时必须用 `withCredentials` 且服务端不能返回 `*`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '最小实现与事件分发',
       'const es = new EventSource("/api/v1/tasks/42/stream", {
  withCredentials: true,        // 跨域带 Cookie 时必须显式开
});

es.addEventListener("progress", (e) => {
  const p = JSON.parse(e.data);
  setPercent(p.value);
});
es.addEventListener("done", () => {
  es.close();                   // 不关会一直重连
});
es.onerror = () => {
  if (es.readyState === EventSource.CLOSED) {
    // 服务端返回 204 或非 200，浏览器停止重连
    showRetryButton();
  }
};', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '最小实现与事件分发', body_md = 'const es = new EventSource("/api/v1/tasks/42/stream", {
  withCredentials: true,        // 跨域带 Cookie 时必须显式开
});

es.addEventListener("progress", (e) => {
  const p = JSON.parse(e.data);
  setPercent(p.value);
});
es.addEventListener("done", () => {
  es.close();                   // 不关会一直重连
});
es.onerror = () => {
  if (es.readyState === EventSource.CLOSED) {
    // 服务端返回 204 或非 200，浏览器停止重连
    showRetryButton();
  }
};'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '不能带 `Authorization` 头是最疼的限制。绕法有三种：用 Cookie 承载会话（最干净）、把短期一次性票据放 query（要短命且只能换一次）、或者放弃 `EventSource` 改用 `fetch` 流。把长期 token 放 query 是最差的一种——它会进访问日志与浏览器历史。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '不能带 `Authorization` 头是最疼的限制。绕法有三种：用 Cookie 承载会话（最干净）、把短期一次性票据放 query（要短命且只能换一次）、或者放弃 `EventSource` 改用 `fetch` 流。把长期 token 放 query 是最差的一种——它会进访问日志与浏览器历史。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三种鉴权绕法',
       '| 方式 | 安全性 | 复杂度 |
| --- | --- | --- |
| Cookie（HttpOnly） | 高 | 低，需处理跨域 |
| 一次性票据放 query | 中 | 中，要保证短命 |
| fetch + 自定义头 | 高 | 高，要自己解析帧 |

「一次性票据」的正确做法是：先用正常接口换一个 30 秒有效、只能用于一次流的 ticket，再用它建立 SSE。直接放 access token，等于把 token 写进 URL。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种鉴权绕法', body_md = '| 方式 | 安全性 | 复杂度 |
| --- | --- | --- |
| Cookie（HttpOnly） | 高 | 低，需处理跨域 |
| 一次性票据放 query | 中 | 中，要保证短命 |
| fetch + 自定义头 | 高 | 高，要自己解析帧 |

「一次性票据」的正确做法是：先用正常接口换一个 30 秒有效、只能用于一次流的 ticket，再用它建立 SSE。直接放 access token，等于把 token 写进 URL。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '关掉重连要显式 close',
       '组件卸载时忘了 `es.close()`，浏览器会一直重连，切走页面后还在后台打请求。在 React 的 `useEffect` 清理函数、Vue 的 `onUnmounted` 里关掉，比依赖浏览器回收可靠。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '关掉重连要显式 close', body_md = '组件卸载时忘了 `es.close()`，浏览器会一直重连，切走页面后还在后台打请求。在 React 的 `useEffect` 清理函数、Vue 的 `onUnmounted` 里关掉，比依赖浏览器回收可靠。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-eventsource') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '需要自定义请求头、需要 POST 带 body、或者需要 POST 之后流式返回时，`EventSource` 就不够用了。`fetch` 配合 `response.body.getReader()` 可以读原始字节流，代价是 SSE 的解析、重连、续传都要自己实现。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '需要自定义请求头、需要 POST 带 body、或者需要 POST 之后流式返回时，`EventSource` 就不够用了。`fetch` 配合 `response.body.getReader()` 可以读原始字节流，代价是 SSE 的解析、重连、续传都要自己实现。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '自己解析 SSE 帧',
       'const res = await fetch("/api/v1/chat/stream", {
  method: "POST",
  headers: { "Content-Type": "application/json", Authorization: `Bearer ${token}` },
  body: JSON.stringify({ q: "解释一下 SSE" }),
  signal: controller.signal,          // 用于中途取消
});

const reader = res.body.getReader();
const decoder = new TextDecoder("utf-8");
let buf = "";

while (true) {
  const { value, done } = await reader.read();
  if (done) break;
  buf += decoder.decode(value, { stream: true });   // stream:true 处理半个汉字
  let idx;
  while ((idx = buf.indexOf("\n\n")) >= 0) {
    const frame = buf.slice(0, idx);
    buf = buf.slice(idx + 2);
    handleFrame(frame);                 // 解析 data:/event:/id:
  }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '自己解析 SSE 帧', body_md = 'const res = await fetch("/api/v1/chat/stream", {
  method: "POST",
  headers: { "Content-Type": "application/json", Authorization: `Bearer ${token}` },
  body: JSON.stringify({ q: "解释一下 SSE" }),
  signal: controller.signal,          // 用于中途取消
});

const reader = res.body.getReader();
const decoder = new TextDecoder("utf-8");
let buf = "";

while (true) {
  const { value, done } = await reader.read();
  if (done) break;
  buf += decoder.decode(value, { stream: true });   // stream:true 处理半个汉字
  let idx;
  while ((idx = buf.indexOf("\n\n")) >= 0) {
    const frame = buf.slice(0, idx);
    buf = buf.slice(idx + 2);
    handleFrame(frame);                 // 解析 data:/event:/id:
  }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '两个细节决定这段代码对不对：一是 `decoder.decode(value, {stream: true})`，不加这个参数，一个中文字被拆在两个 chunk 里就会变成乱码；二是必须按 `\n\n` 切帧，不能按 chunk 切——一个 chunk 可能包含半帧，也可能包含三帧。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '两个细节决定这段代码对不对：一是 `decoder.decode(value, {stream: true})`，不加这个参数，一个中文字被拆在两个 chunk 里就会变成乱码；二是必须按 `\n\n` 切帧，不能按 chunk 切——一个 chunk 可能包含半帧，也可能包含三帧。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '手写解析要处理的边界',
       '| 情况 | 处理 |
| --- | --- |
| 半帧 | 留在缓冲区等下一块 |
| 多行 data | 用换行拼接 |
| 注释行 | 跳过（心跳） |
| CRLF | 统一换成 LF 再切分 |
| 连接中断 | 自己决定重连与续传 |

手写解析最容易漏「多行 data」与「CRLF」——本地开发时服务端只发 LF，上线后某个代理转成 CRLF，解析就全乱了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '手写解析要处理的边界', body_md = '| 情况 | 处理 |
| --- | --- |
| 半帧 | 留在缓冲区等下一块 |
| 多行 data | 用换行拼接 |
| 注释行 | 跳过（心跳） |
| CRLF | 统一换成 LF 再切分 |
| 连接中断 | 自己决定重连与续传 |

手写解析最容易漏「多行 data」与「CRLF」——本地开发时服务端只发 LF，上线后某个代理转成 CRLF，解析就全乱了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要用 axios 读流',
       'axios 的浏览器适配层默认把响应整体读完再返回，配置 `responseType: "stream"` 在浏览器里也不生效。需要流式读就用原生 `fetch`，这是它的主场。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要用 axios 读流', body_md = 'axios 的浏览器适配层默认把响应整体读完再返回，配置 `responseType: "stream"` 在浏览器里也不生效。需要流式读就用原生 `fetch`，这是它的主场。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-fetch-stream') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流式输出在界面上至少有三个状态：连接中、接收中、结束（成功或失败）。不显式建模，就会出现「转圈一直不停」「失败后还能继续打字」「用户连点两次开两条流」这类看起来琐碎、实际很影响信任的问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流式输出在界面上至少有三个状态：连接中、接收中、结束（成功或失败）。不显式建模，就会出现「转圈一直不停」「失败后还能继续打字」「用户连点两次开两条流」这类看起来琐碎、实际很影响信任的问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '状态与界面',
       '| 状态 | 界面 | 允许的操作 |
| --- | --- | --- |
| idle | 输入框可编辑 | 发送 |
| connecting | 显示「正在连接」 | 取消 |
| streaming | 逐字追加、光标闪烁 | 停止 |
| done | 完整内容 + 重新生成 | 发送、复制 |
| error | 已收到的部分 + 重试 | 重试、编辑 |

`error` 状态要保留已收到的内容。把半截回答清空，用户会觉得「白等了」；保留并给出「重试」，体验完全不同。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '状态与界面', body_md = '| 状态 | 界面 | 允许的操作 |
| --- | --- | --- |
| idle | 输入框可编辑 | 发送 |
| connecting | 显示「正在连接」 | 取消 |
| streaming | 逐字追加、光标闪烁 | 停止 |
| done | 完整内容 + 重新生成 | 发送、复制 |
| error | 已收到的部分 + 重试 | 重试、编辑 |

`error` 状态要保留已收到的内容。把半截回答清空，用户会觉得「白等了」；保留并给出「重试」，体验完全不同。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'js', '一个够用的状态机',
       'const [state, setState] = useState("idle");
const [text, setText] = useState("");
const ctrlRef = useRef(null);

async function start() {
  if (state === "streaming" || state === "connecting") return;  // 防重复
  setState("connecting");
  setText("");
  ctrlRef.current = new AbortController();
  try {
    await consumeStream({ signal: ctrlRef.current.signal,
      onFirst: () => setState("streaming"),
      onDelta: (t) => setText(prev => prev + t) });
    setState("done");
  } catch (e) {
    setState(e.name === "AbortError" ? "done" : "error");
  }
}

// 卸载时一定要 abort，否则组件销毁后 setState 会报警告', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '一个够用的状态机', body_md = 'const [state, setState] = useState("idle");
const [text, setText] = useState("");
const ctrlRef = useRef(null);

async function start() {
  if (state === "streaming" || state === "connecting") return;  // 防重复
  setState("connecting");
  setText("");
  ctrlRef.current = new AbortController();
  try {
    await consumeStream({ signal: ctrlRef.current.signal,
      onFirst: () => setState("streaming"),
      onDelta: (t) => setText(prev => prev + t) });
    setState("done");
  } catch (e) {
    setState(e.name === "AbortError" ? "done" : "error");
  }
}

// 卸载时一定要 abort，否则组件销毁后 setState 会报警告'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '渲染上还有一个性能问题：每个 token 都触发一次 setState，高频时会把主线程打满，表现为「字出来得一顿一顿」。常见优化是按帧合并（16ms 内的多个 delta 合成一次更新），或者直接用 DOM 操作追加文本，绕过 React 的 diff。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '渲染上还有一个性能问题：每个 token 都触发一次 setState，高频时会把主线程打满，表现为「字出来得一顿一顿」。常见优化是按帧合并（16ms 内的多个 delta 合成一次更新），或者直接用 DOM 操作追加文本，绕过 React 的 diff。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '滚动要「粘底」但别抢用户',
       '输出过程中自动滚到底部是必要的，但用户往上翻看历史时不能强行拉回来。判断条件：当前滚动位置距底部小于一个阈值才自动滚。这条小逻辑决定流式输出是「顺畅」还是「烦人」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '滚动要「粘底」但别抢用户', body_md = '输出过程中自动滚到底部是必要的，但用户往上翻看历史时不能强行拉回来。判断条件：当前滚动位置距底部小于一个阈值才自动滚。这条小逻辑决定流式输出是「顺畅」还是「烦人」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-ui-state') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '大模型接口天然是流式的：模型每算出一个 token 就能返回一个增量。用户感知的「快」不取决于总耗时，而取决于第一个字出现的时间（TTFT）。把流式打开，总耗时不变，但等待感从十秒变成半秒——这是体验上性价比最高的一项改造。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '大模型接口天然是流式的：模型每算出一个 token 就能返回一个增量。用户感知的「快」不取决于总耗时，而取决于第一个字出现的时间（TTFT）。把流式打开，总耗时不变，但等待感从十秒变成半秒——这是体验上性价比最高的一项改造。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '两个指标决定体感',
       '| 指标 | 含义 | 优化方向 |
| --- | --- | --- |
| TTFT | 首字延迟 | 减少前置处理、prompt 精简 |
| 吐字速率 | 每秒 token | 模型规格、并发、网络 |

TTFT 里往往有一大块不是模型算的，而是你的服务在拼上下文、查知识库、做鉴权。先量一下「进模型之前花了多久」，比换更快的模型更有效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两个指标决定体感', body_md = '| 指标 | 含义 | 优化方向 |
| --- | --- | --- |
| TTFT | 首字延迟 | 减少前置处理、prompt 精简 |
| 吐字速率 | 每秒 token | 模型规格、并发、网络 |

TTFT 里往往有一大块不是模型算的，而是你的服务在拼上下文、查知识库、做鉴权。先量一下「进模型之前花了多久」，比换更快的模型更有效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '把上游的流原样转出去',
       '@GetMapping(value = "/chat/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
public SseEmitter chat(@RequestParam String q) {
    SseEmitter emitter = new SseEmitter(0L);
    llmClient.stream(q)                      // 上游也是 SSE
        .doOnNext(chunk -> {
            try {
                emitter.send(SseEmitter.event().name("delta").data(chunk));
            } catch (IOException e) {
                throw new UncheckedIOException(e);   // 客户端已断开
            }
        })
        .doOnComplete(() -> { emitter.send(done()); emitter.complete(); })
        .doOnError(e -> emitter.completeWithError(e))
        .subscribe();
    return emitter;
}

// 注意：上游断开时要主动取消订阅，
// 否则模型还在算，token 还在计费', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '把上游的流原样转出去', body_md = '@GetMapping(value = "/chat/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
public SseEmitter chat(@RequestParam String q) {
    SseEmitter emitter = new SseEmitter(0L);
    llmClient.stream(q)                      // 上游也是 SSE
        .doOnNext(chunk -> {
            try {
                emitter.send(SseEmitter.event().name("delta").data(chunk));
            } catch (IOException e) {
                throw new UncheckedIOException(e);   // 客户端已断开
            }
        })
        .doOnComplete(() -> { emitter.send(done()); emitter.complete(); })
        .doOnError(e -> emitter.completeWithError(e))
        .subscribe();
    return emitter;
}

// 注意：上游断开时要主动取消订阅，
// 否则模型还在算，token 还在计费'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '转发流有一个容易忽略的成本：客户端断开后，上游还在生成。用户点了「停止」，前端 abort 了，但服务端的订阅没取消，模型继续跑到结束——既浪费算力也浪费钱。要在 `onCompletion` / `onError` 里显式取消上游订阅。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '转发流有一个容易忽略的成本：客户端断开后，上游还在生成。用户点了「停止」，前端 abort 了，但服务端的订阅没取消，模型继续跑到结束——既浪费算力也浪费钱。要在 `onCompletion` / `onError` 里显式取消上游订阅。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别在流里做重试',
       '已经给用户输出了 200 个字，第 201 个 token 失败，重试会从头再来一遍，用户看到的是「内容突然重置」。流式场景的重试只能发生在「首个 token 之前」，之后只能报错让用户手动重试。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在流里做重试', body_md = '已经给用户输出了 200 个字，第 201 个 token 失败，重试会从头再来一遍，用户看到的是「内容突然重置」。流式场景的重试只能发生在「首个 token 之前」，之后只能报错让用户手动重试。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-llm-token') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流式接口的事件类型就是它的接口契约。只用一个 `message` 事件、靠 body 里的字段区分类型，看起来省事，但客户端要先解析 JSON 才能知道该干什么，错误处理也没法用 `addEventListener` 分开写。用 `event:` 明确分类，代码会干净很多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流式接口的事件类型就是它的接口契约。只用一个 `message` 事件、靠 body 里的字段区分类型，看起来省事，但客户端要先解析 JSON 才能知道该干什么，错误处理也没法用 `addEventListener` 分开写。用 `event:` 明确分类，代码会干净很多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '一套够用的事件集',
       '| 事件 | 时机 | 载荷 |
| --- | --- | --- |
| `start` | 流开始 | 请求 id、模型名 |
| `delta` | 增量内容 | 文本片段、序号 |
| `meta` | 中间元信息 | 引用来源、token 用量 |
| `done` | 正常结束 | 结束原因、总用量 |
| `error` | 异常结束 | 错误码、可读信息 |

`start` 事件容易被忽略，但它是「服务端已受理」的唯一信号。没有它，客户端无法区分「连接建立但还没开始算」与「卡住了」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '一套够用的事件集', body_md = '| 事件 | 时机 | 载荷 |
| --- | --- | --- |
| `start` | 流开始 | 请求 id、模型名 |
| `delta` | 增量内容 | 文本片段、序号 |
| `meta` | 中间元信息 | 引用来源、token 用量 |
| `done` | 正常结束 | 结束原因、总用量 |
| `error` | 异常结束 | 错误码、可读信息 |

`start` 事件容易被忽略，但它是「服务端已受理」的唯一信号。没有它，客户端无法区分「连接建立但还没开始算」与「卡住了」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, NULL, '一条完整的流',
       'event: start
data: {"requestId":"r-9f2a","model":"m1"}

event: delta
id: 1
data: {"text":"SSE 是"}

event: delta
id: 2
data: {"text":"一种单向推送"}

event: meta
data: {"citations":["doc-17"]}

event: done
data: {"reason":"stop","usage":{"in":128,"out":56}}

// 错误也走事件，而不是直接断连接：
// event: error
// data: {"code":"UPSTREAM_TIMEOUT","message":"模型响应超时"}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '一条完整的流', body_md = 'event: start
data: {"requestId":"r-9f2a","model":"m1"}

event: delta
id: 1
data: {"text":"SSE 是"}

event: delta
id: 2
data: {"text":"一种单向推送"}

event: meta
data: {"citations":["doc-17"]}

event: done
data: {"reason":"stop","usage":{"in":128,"out":56}}

// 错误也走事件，而不是直接断连接：
// event: error
// data: {"code":"UPSTREAM_TIMEOUT","message":"模型响应超时"}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '错误必须在流内传达，不能只靠 HTTP 状态码。流已经开始（已经返回 200 并发了 `start`），后面出问题只能发 `error` 事件再关闭。如果直接断连接，客户端看到的是「网络错误」，既不知道原因，也不知道该不该重试。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '错误必须在流内传达，不能只靠 HTTP 状态码。流已经开始（已经返回 200 并发了 `start`），后面出问题只能发 `error` 事件再关闭。如果直接断连接，客户端看到的是「网络错误」，既不知道原因，也不知道该不该重试。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '给 delta 带序号',
       '网络乱序、重连续传、前端合并渲染，都需要知道「这是第几段」。带序号后，客户端可以检测丢帧，也可以在重连时告诉服务端「我从第 37 段之后缺」。序号同时还能当 `id:` 用，一箭双雕。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '给 delta 带序号', body_md = '网络乱序、重连续传、前端合并渲染，都需要知道「这是第几段」。带序号后，客户端可以检测丢帧，也可以在重连时告诉服务端「我从第 37 段之后缺」。序号同时还能当 `id:` 用，一箭双雕。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-stream-protocol') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流式输出一定要能停。用户看两行发现答非所问，不想等剩下三十秒。取消要三边联动：前端 `abort`、服务端感知断开、上游模型停止生成。少任何一环，都会变成「用户以为停了，账单还在涨」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流式输出一定要能停。用户看两行发现答非所问，不想等剩下三十秒。取消要三边联动：前端 `abort`、服务端感知断开、上游模型停止生成。少任何一环，都会变成「用户以为停了，账单还在涨」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '前端取消',
       'const ctrl = new AbortController();

fetch("/api/v1/chat/stream", { signal: ctrl.signal, ... });

// 用户点「停止」
stopBtn.onclick = () => ctrl.abort();

// abort 后 fetch 抛 AbortError，要单独捕获，
// 不能当成「请求失败」弹错误提示
try { await consume(); }
catch (e) { if (e.name !== "AbortError") showError(e); }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '前端取消', body_md = 'const ctrl = new AbortController();

fetch("/api/v1/chat/stream", { signal: ctrl.signal, ... });

// 用户点「停止」
stopBtn.onclick = () => ctrl.abort();

// abort 后 fetch 抛 AbortError，要单独捕获，
// 不能当成「请求失败」弹错误提示
try { await consume(); }
catch (e) { if (e.name !== "AbortError") showError(e); }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '服务端感知断开的方式取决于容器：Servlet 栈里写事件会抛 `IOException`，WebFlux 里订阅会被 `cancel`。无论哪种，动作都是同一个——取消上游、停止计费、把已生成的部分落库，而不是让它继续跑完。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '服务端感知断开的方式取决于容器：Servlet 栈里写事件会抛 `IOException`，WebFlux 里订阅会被 `cancel`。无论哪种，动作都是同一个——取消上游、停止计费、把已生成的部分落库，而不是让它继续跑完。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, 'java', '服务端感知并释放',
       'emitter.onCompletion(() -> subscription.dispose());   // 正常结束
emitter.onError(e -> subscription.dispose());         // 写失败=客户端走了
emitter.onTimeout(() -> subscription.dispose());

// Reactor 里更直接：
// Flux.from(upstream)
//     .doOnCancel(() -> log.info("client cancelled, stop billing"))
//     .subscribe();

// 注意：doOnCancel 只在真的取消时触发，
// 客户端拔网线可能要等下一次写失败才被发现，
// 所以心跳仍然是必要的探活手段', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '服务端感知并释放', body_md = 'emitter.onCompletion(() -> subscription.dispose());   // 正常结束
emitter.onError(e -> subscription.dispose());         // 写失败=客户端走了
emitter.onTimeout(() -> subscription.dispose());

// Reactor 里更直接：
// Flux.from(upstream)
//     .doOnCancel(() -> log.info("client cancelled, stop billing"))
//     .subscribe();

// 注意：doOnCancel 只在真的取消时触发，
// 客户端拔网线可能要等下一次写失败才被发现，
// 所以心跳仍然是必要的探活手段'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 5, NULL, '取消的三种来源',
       '| 来源 | 触发 | 服务端信号 |
| --- | --- | --- |
| 用户点停止 | `abort()` | 写失败/socket 关闭 |
| 关闭页面 | 浏览器断开 | 同上，可能延迟 |
| 服务端超时 | 定时器 | 主动 complete |

「关闭页面」这一条最隐蔽：移动端切后台后连接可能被系统挂起，服务端要等 TCP 超时才知道。所以业务侧要有「最长生成时长」兜底。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '取消的三种来源', body_md = '| 来源 | 触发 | 服务端信号 |
| --- | --- | --- |
| 用户点停止 | `abort()` | 写失败/socket 关闭 |
| 关闭页面 | 浏览器断开 | 同上，可能延迟 |
| 服务端超时 | 定时器 | 主动 complete |

「关闭页面」这一条最隐蔽：移动端切后台后连接可能被系统挂起，服务端要等 TCP 超时才知道。所以业务侧要有「最长生成时长」兜底。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 6, NULL, '取消后要保存已生成内容',
       '用户点了停止，那段半截回答通常仍有价值。把它落库并标记 `CANCELLED`，下次打开还能看到。全部丢弃会让用户觉得「刚才那段白看了」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 6);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '取消后要保存已生成内容', body_md = '用户点了停止，那段半截回答通常仍有价值。把它落库并标记 `CANCELLED`，下次打开还能看到。全部丢弃会让用户觉得「刚才那段白看了」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel') AND sort_order = 6;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-cancel') AND sort_order > 6;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '本地跑得好好的流式接口，一上线就变成「等十秒然后一次性全出来」——九成是中间代理开了缓冲。Nginx 默认 `proxy_buffering on`，它会把上游响应攒够一个缓冲区才转给客户端，这正好把流式效果抵消掉。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '本地跑得好好的流式接口，一上线就变成「等十秒然后一次性全出来」——九成是中间代理开了缓冲。Nginx 默认 `proxy_buffering on`，它会把上游响应攒够一个缓冲区才转给客户端，这正好把流式效果抵消掉。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, 'Nginx 的关键四行',
       'location /api/v1/chat/stream {
    proxy_pass http://backend;
    proxy_http_version 1.1;
    proxy_set_header Connection "";

    proxy_buffering off;              # 关键：关缓冲
    proxy_cache off;
    proxy_read_timeout 300s;          # 大于最长生成时长
    chunked_transfer_encoding on;
}

# 也可以在应用侧用响应头要求代理别缓冲：
# X-Accel-Buffering: no
# 这样即使不改 Nginx 配置也能生效', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = 'Nginx 的关键四行', body_md = 'location /api/v1/chat/stream {
    proxy_pass http://backend;
    proxy_http_version 1.1;
    proxy_set_header Connection "";

    proxy_buffering off;              # 关键：关缓冲
    proxy_cache off;
    proxy_read_timeout 300s;          # 大于最长生成时长
    chunked_transfer_encoding on;
}

# 也可以在应用侧用响应头要求代理别缓冲：
# X-Accel-Buffering: no
# 这样即使不改 Nginx 配置也能生效'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '除了缓冲，还有三处会杀掉长连接：`proxy_read_timeout`（默认 60s）、负载均衡的 idle timeout（云厂商常见 60~120s）、以及某些 WAF 对「长时间不结束的响应」的直接切断。心跳能解决前两个，第三个只能靠压测发现——上线前用真实链路跑一次五分钟的流。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '除了缓冲，还有三处会杀掉长连接：`proxy_read_timeout`（默认 60s）、负载均衡的 idle timeout（云厂商常见 60~120s）、以及某些 WAF 对「长时间不结束的响应」的直接切断。心跳能解决前两个，第三个只能靠压测发现——上线前用真实链路跑一次五分钟的流。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常见中间层与它的坑',
       '| 中间层 | 默认行为 | 处理 |
| --- | --- | --- |
| Nginx | 缓冲开启 | `proxy_buffering off` |
| CDN | 可能缓存/压缩 | 对流式路径禁用缓存与压缩 |
| 云负载均衡 | 60s 空闲断开 | 心跳小于 30s |
| API 网关 | 响应超时 | 单独配置长超时路由 |
| gzip 中间件 | 攒块才压缩 | 排除 `text/event-stream` |

gzip 是最容易被忽略的一条：压缩算法需要一定数据量才有收益，所以它会攒到一个块大小才输出，流式立刻退化。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见中间层与它的坑', body_md = '| 中间层 | 默认行为 | 处理 |
| --- | --- | --- |
| Nginx | 缓冲开启 | `proxy_buffering off` |
| CDN | 可能缓存/压缩 | 对流式路径禁用缓存与压缩 |
| 云负载均衡 | 60s 空闲断开 | 心跳小于 30s |
| API 网关 | 响应超时 | 单独配置长超时路由 |
| gzip 中间件 | 攒块才压缩 | 排除 `text/event-stream` |

gzip 是最容易被忽略的一条：压缩算法需要一定数据量才有收益，所以它会攒到一个块大小才输出，流式立刻退化。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '压测要测「长连接」不是「高 QPS」',
       '普通压测工具跑完就断，测不出长连接的问题。要模拟「保持 5 分钟、每秒一个事件」的场景，观察连接数、内存、以及中途是否被某一跳切断。这类问题只在真实链路里出现。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '压测要测「长连接」不是「高 QPS」', body_md = '普通压测工具跑完就断，测不出长连接的问题。要模拟「保持 5 分钟、每秒一个事件」的场景，观察连接数、内存、以及中途是否被某一跳切断。这类问题只在真实链路里出现。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-gateway') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流断了要重连，但「重连之后从哪继续」是业务问题，不是协议问题。协议给了 `Last-Event-ID`，但服务端得能回答「这个 id 之后发生了什么」。如果事件只存在内存里，进程重启后这段历史就没了，客户端只能从头再来——用户看到内容重复。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流断了要重连，但「重连之后从哪继续」是业务问题，不是协议问题。协议给了 `Last-Event-ID`，但服务端得能回答「这个 id 之后发生了什么」。如果事件只存在内存里，进程重启后这段历史就没了，客户端只能从头再来——用户看到内容重复。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三种补齐策略',
       '| 策略 | 做法 | 适用 |
| --- | --- | --- |
| 事件重放 | 按 id 从存储读后续事件 | 事件量小、要精确 |
| 快照 + 增量 | 返回当前完整状态，再续新的 | 状态可整体计算 |
| 从头开始 | 丢弃旧内容 | 短任务、成本低 |

LLM 场景更适合「快照 + 增量」：重连时把已生成文本整段返回，再继续吐新的。这样即使事件没存，也不会丢内容。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种补齐策略', body_md = '| 策略 | 做法 | 适用 |
| --- | --- | --- |
| 事件重放 | 按 id 从存储读后续事件 | 事件量小、要精确 |
| 快照 + 增量 | 返回当前完整状态，再续新的 | 状态可整体计算 |
| 从头开始 | 丢弃旧内容 | 短任务、成本低 |

LLM 场景更适合「快照 + 增量」：重连时把已生成文本整段返回，再继续吐新的。这样即使事件没存，也不会丢内容。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'json', '重连时的第一条消息',
       'event: resume
data: {
  "requestId": "r-9f2a",
  "text": "SSE 是一种单向推送协议，它...",
  "seq": 37,
  "status": "STREAMING"
}

event: delta
id: 38
data: {"text":"基于 HTTP 长连接"}

// 客户端收到 resume 就整段替换，而不是 append
// 这样即使中间漏了几帧，最终内容也是对的', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '重连时的第一条消息', body_md = 'event: resume
data: {
  "requestId": "r-9f2a",
  "text": "SSE 是一种单向推送协议，它...",
  "seq": 37,
  "status": "STREAMING"
}

event: delta
id: 38
data: {"text":"基于 HTTP 长连接"}

// 客户端收到 resume 就整段替换，而不是 append
// 这样即使中间漏了几帧，最终内容也是对的'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '还有一个更彻底的方案：把「流」当成「任务的观察窗口」，真正的状态存在数据库或 Redis 里。连接断了只是关闭了一个窗口，重开时读一次当前状态即可。这样服务端不需要保存事件序列，多实例部署也不怕粘性会话。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '还有一个更彻底的方案：把「流」当成「任务的观察窗口」，真正的状态存在数据库或 Redis 里。连接断了只是关闭了一个窗口，重开时读一次当前状态即可。这样服务端不需要保存事件序列，多实例部署也不怕粘性会话。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '重连要有次数上限',
       '浏览器默认会无限重连。如果服务端一直 500，客户端就会每秒打一次，变成自我 DDoS。在 `onerror` 里计数，超过 5 次就停下并提示用户手动重试，同时上报一次「流异常」埋点。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '重连要有次数上限', body_md = '浏览器默认会无限重连。如果服务端一直 500，客户端就会每秒打一次，变成自我 DDoS。在 `onerror` 里计数，超过 5 次就停下并提示用户手动重试，同时上报一次「流异常」埋点。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-reconnect-state') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流式接口的监控和普通接口不一样：QPS 不是主要指标，「当前活跃连接数」才是。一个接口 QPS 只有 5，但每个连接挂 10 分钟，就是 3000 个并发连接——按 QPS 做容量规划会严重低估。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流式接口的监控和普通接口不一样：QPS 不是主要指标，「当前活跃连接数」才是。一个接口 QPS 只有 5，但每个连接挂 10 分钟，就是 3000 个并发连接——按 QPS 做容量规划会严重低估。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '该盯的指标',
       '| 指标 | 含义 | 异常信号 |
| --- | --- | --- |
| 活跃连接数 | 当前打开的流 | 只涨不跌 = 泄漏 |
| 建连速率 | 每秒新建 | 突增 = 重连风暴 |
| 首事件延迟 | 建连到第一个事件 | 变大 = 上游慢 |
| 平均流时长 | 连接存活时间 | 变短 = 频繁断 |
| 写失败率 | send 抛错比例 | 上升 = 网络或客户端问题 |
| 丢弃事件数 | 背压丢了多少 | 上升 = 消费端跟不上 |

「活跃连接数只涨不跌」是最典型的泄漏信号：连接断了但服务端没清理，几天后 fd 耗尽，新连接全部失败。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '该盯的指标', body_md = '| 指标 | 含义 | 异常信号 |
| --- | --- | --- |
| 活跃连接数 | 当前打开的流 | 只涨不跌 = 泄漏 |
| 建连速率 | 每秒新建 | 突增 = 重连风暴 |
| 首事件延迟 | 建连到第一个事件 | 变大 = 上游慢 |
| 平均流时长 | 连接存活时间 | 变短 = 频繁断 |
| 写失败率 | send 抛错比例 | 上升 = 网络或客户端问题 |
| 丢弃事件数 | 背压丢了多少 | 上升 = 消费端跟不上 |

「活跃连接数只涨不跌」是最典型的泄漏信号：连接断了但服务端没清理，几天后 fd 耗尽，新连接全部失败。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '用 Gauge 暴露连接数',
       '@Component
class SseMetrics {
    private final AtomicInteger active = new AtomicInteger();
    private final Counter dropped = Counter.build()
            .name("sse_events_dropped_total").help("背压丢弃数").register();

    public SseMetrics(MeterRegistry registry) {
        Gauge.builder("sse_connections_active", active, AtomicInteger::get)
             .description("当前活跃 SSE 连接数")
             .register(registry);
    }

    void onOpen()  { active.incrementAndGet(); }
    void onClose() { active.decrementAndGet(); }
}

// onClose 要注册到 onCompletion / onTimeout / onError 三处，
// 漏一处就会出现「连接数虚高」', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '用 Gauge 暴露连接数', body_md = '@Component
class SseMetrics {
    private final AtomicInteger active = new AtomicInteger();
    private final Counter dropped = Counter.build()
            .name("sse_events_dropped_total").help("背压丢弃数").register();

    public SseMetrics(MeterRegistry registry) {
        Gauge.builder("sse_connections_active", active, AtomicInteger::get)
             .description("当前活跃 SSE 连接数")
             .register(registry);
    }

    void onOpen()  { active.incrementAndGet(); }
    void onClose() { active.decrementAndGet(); }
}

// onClose 要注册到 onCompletion / onTimeout / onError 三处，
// 漏一处就会出现「连接数虚高」'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '首事件延迟值得单独打点，因为它是用户体验的直接映射。如果它从 300ms 涨到 3s，用户会明显感觉「卡了一下」；而这个延迟在总耗时指标里几乎看不出来——总耗时可能只涨了 10%，因为大头在生成。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '首事件延迟值得单独打点，因为它是用户体验的直接映射。如果它从 300ms 涨到 3s，用户会明显感觉「卡了一下」；而这个延迟在总耗时指标里几乎看不出来——总耗时可能只涨了 10%，因为大头在生成。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '给指标加「结束原因」标签',
       '同样是连接关闭，`done`、`client_cancel`、`timeout`、`error` 的含义完全不同。按原因打标签，才能看出「用户主动停止」和「连接被动断开」的比例。只统计总数，会把体验问题误判成容量问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '给指标加「结束原因」标签', body_md = '同样是连接关闭，`done`、`client_cancel`、`timeout`、`error` 的含义完全不同。按原因打标签，才能看出「用户主动停止」和「连接被动断开」的比例。只统计总数，会把体验问题误判成容量问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-metrics') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流式接口的排障难点是「看不到中间过程」。浏览器 DevTools 的 Network 面板会等流结束才显示响应体，所以「到底有没有在吐字」这件事反而看不出来。这时要用 `curl` 或专门的流式查看工具。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流式接口的排障难点是「看不到中间过程」。浏览器 DevTools 的 Network 面板会等流结束才显示响应体，所以「到底有没有在吐字」这件事反而看不出来。这时要用 `curl` 或专门的流式查看工具。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '用 curl 看流是不是真的在流',
       '# -N 关闭缓冲，让 curl 逐块输出
curl -N -H "Accept: text/event-stream" \
     http://localhost:8080/api/v1/chat/stream?q=hi

# 每行带时间戳，判断是不是一次性吐出
curl -N -s ... | while IFS= read -r line; do
  printf "%s %s\n" "$(date +%H:%M:%S)" "$line"
done

# 看响应头确认没有被缓冲或压缩
curl -sI -H "Accept: text/event-stream" ... | grep -iE "content-type|transfer-encoding|content-encoding"', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '用 curl 看流是不是真的在流', body_md = '# -N 关闭缓冲，让 curl 逐块输出
curl -N -H "Accept: text/event-stream" \
     http://localhost:8080/api/v1/chat/stream?q=hi

# 每行带时间戳，判断是不是一次性吐出
curl -N -s ... | while IFS= read -r line; do
  printf "%s %s\n" "$(date +%H:%M:%S)" "$line"
done

# 看响应头确认没有被缓冲或压缩
curl -sI -H "Accept: text/event-stream" ... | grep -iE "content-type|transfer-encoding|content-encoding"'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '如果 `curl` 是流式的、浏览器不是，问题在浏览器侧的中间层（代理、Service Worker、或者某个请求库在缓冲）。如果 `curl` 直连是流式的、经过域名不是，问题在 Nginx/CDN。如果两边都不是，问题在服务端没 `flush`——写出去的数据还在缓冲区里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '如果 `curl` 是流式的、浏览器不是，问题在浏览器侧的中间层（代理、Service Worker、或者某个请求库在缓冲）。如果 `curl` 直连是流式的、经过域名不是，问题在 Nginx/CDN。如果两边都不是，问题在服务端没 `flush`——写出去的数据还在缓冲区里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '按现象定位',
       '| 现象 | 最可能的位置 | 验证 |
| --- | --- | --- |
| 一次性全出 | 代理缓冲 / gzip | `curl -N` 直连后端 |
| 十秒后断开 | 代理读超时 | 看 Nginx error log |
| 无首字节 | 业务没 flush | 加日志看第一帧时间 |
| 偶发中断 | 心跳缺失 | 抓包看空闲时长 |
| 中文乱码 | 编码不一致 | 看响应头 charset |

「按现象定位」比「按代码猜」快得多，因为流式的问题 90% 不在业务逻辑里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '按现象定位', body_md = '| 现象 | 最可能的位置 | 验证 |
| --- | --- | --- |
| 一次性全出 | 代理缓冲 / gzip | `curl -N` 直连后端 |
| 十秒后断开 | 代理读超时 | 看 Nginx error log |
| 无首字节 | 业务没 flush | 加日志看第一帧时间 |
| 偶发中断 | 心跳缺失 | 抓包看空闲时长 |
| 中文乱码 | 编码不一致 | 看响应头 charset |

「按现象定位」比「按代码猜」快得多，因为流式的问题 90% 不在业务逻辑里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '浏览器里也能看流',
       'Chrome 的 Network 面板选中请求后，Response 标签在流式场景下会逐步渲染；EventStream 标签（部分版本）能按事件列出。更可靠的是在代码里给每个事件打 `console.debug`，带 `performance.now()` 时间戳，一眼就能看出间隔。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '浏览器里也能看流', body_md = 'Chrome 的 Network 面板选中请求后，Response 标签在流式场景下会逐步渲染；EventStream 标签（部分版本）能按事件列出。更可靠的是在代码里给每个事件打 `console.debug`，带 `performance.now()` 时间戳，一眼就能看出间隔。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-debug') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流式接口的容量不是用 QPS 算的，是用「同时在线的连接数 × 每连接成本」算的。每连接的成本包括：一个 fd、一份读写缓冲、一个业务对象（订阅、队列）、以及线程或协程的栈。任何一项估计错，压测就会和线上差一个数量级。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流式接口的容量不是用 QPS 算的，是用「同时在线的连接数 × 每连接成本」算的。每连接的成本包括：一个 fd、一份读写缓冲、一个业务对象（订阅、队列）、以及线程或协程的栈。任何一项估计错，压测就会和线上差一个数量级。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '每连接的成本项',
       '| 项 | 典型值 | 备注 |
| --- | --- | --- |
| fd | 1 | `ulimit -n` 默认 1024，必须调 |
| 读写缓冲 | 8~64KB | 内核 socket buffer |
| 应用对象 | 1~10KB | 订阅、队列、状态 |
| 线程栈（MVC 阻塞） | 512KB~1MB | 一万连接 = 数 GB |
| 虚拟线程 | 几 KB 起 | 大幅降低栈开销 |

最容易踩的是最后一行：用平台线程做「一连接一线程」，一万连接光栈就要 5~10GB。这也是虚拟线程在流式场景收益最大的原因。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '每连接的成本项', body_md = '| 项 | 典型值 | 备注 |
| --- | --- | --- |
| fd | 1 | `ulimit -n` 默认 1024，必须调 |
| 读写缓冲 | 8~64KB | 内核 socket buffer |
| 应用对象 | 1~10KB | 订阅、队列、状态 |
| 线程栈（MVC 阻塞） | 512KB~1MB | 一万连接 = 数 GB |
| 虚拟线程 | 几 KB 起 | 大幅降低栈开销 |

最容易踩的是最后一行：用平台线程做「一连接一线程」，一万连接光栈就要 5~10GB。这也是虚拟线程在流式场景收益最大的原因。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'bash', '上线前先量这几项',
       '# 单进程能开多少 fd
ulimit -n

# 当前进程的 fd 数与连接数
ls /proc/$PID/fd | wc -l
ss -tn state established "( sport = :8080 )" | wc -l

# 压测：保持 2000 条长连接，每 5 秒一个事件，跑 10 分钟
# 观察：RSS 增长、活跃连接数、写失败率
k6 run --vus 2000 --duration 10m sse-test.js

# 关键看「连接数上去后，老连接有没有被踢掉」
# 这通常是 ulimit 或内存先到顶', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '上线前先量这几项', body_md = '# 单进程能开多少 fd
ulimit -n

# 当前进程的 fd 数与连接数
ls /proc/$PID/fd | wc -l
ss -tn state established "( sport = :8080 )" | wc -l

# 压测：保持 2000 条长连接，每 5 秒一个事件，跑 10 分钟
# 观察：RSS 增长、活跃连接数、写失败率
k6 run --vus 2000 --duration 10m sse-test.js

# 关键看「连接数上去后，老连接有没有被踢掉」
# 这通常是 ulimit 或内存先到顶'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '还有一个常被忽略的容量瓶颈是「上游」。一万个连接各自触发一次模型调用，上游配额早就爆了。流式场景要在架构上分层：连接层负责保活与分发，生成层用队列和并发上限控制实际消耗。把两者混在一起，扩容连接层会同时放大上游压力。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '还有一个常被忽略的容量瓶颈是「上游」。一万个连接各自触发一次模型调用，上游配额早就爆了。流式场景要在架构上分层：连接层负责保活与分发，生成层用队列和并发上限控制实际消耗。把两者混在一起，扩容连接层会同时放大上游压力。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '给单机连接数设上限',
       '不设上限的后果是「一台机器被压垮，流量全打到下一台」。在接入层按实例设置最大连接数，超过就返回 503 + `Retry-After`，让负载均衡把新连接分到空闲实例。这比「所有实例一起慢慢死」好得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '给单机连接数设上限', body_md = '不设上限的后果是「一台机器被压垮，流量全打到下一台」。在接入层按实例设置最大连接数，超过就返回 503 + `Retry-After`，让负载均衡把新连接分到空闲实例。这比「所有实例一起慢慢死」好得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-capacity') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流式接口的上线检查项和普通接口重叠不多，大部分问题都出在「链路」而不是「代码」。按清单从上到下过一遍，能挡住绝大多数「本地好好的、线上不是流式」的事故。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流式接口的上线检查项和普通接口重叠不多，大部分问题都出在「链路」而不是「代码」。按清单从上到下过一遍，能挡住绝大多数「本地好好的、线上不是流式」的事故。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '上线清单',
       '| 项 | 检查点 |
| --- | --- |
| 响应头 | `text/event-stream` + `no-cache` + 无 `Content-Length` |
| 缓冲 | 代理 `proxy_buffering off`，压缩已排除 |
| 超时 | 代理与网关读超时大于最长流时长 |
| 心跳 | 间隔小于链路最短空闲超时 |
| 清理 | 三种结束回调都释放资源 |
| 重连 | 有 `id`，服务端能续传或给快照 |
| 取消 | 前端可 abort，服务端会停上游 |
| 监控 | 活跃连接数、首事件延迟、写失败率 |
| 上限 | 单机最大连接数与 fd 已调整 |
| 降级 | 流不可用时能退回一次性响应 |

最后一条最实用：某些企业网络会掐长连接，这时提供一个「等完整结果」的普通接口作为兜底，比让用户一直转圈好。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '上线清单', body_md = '| 项 | 检查点 |
| --- | --- |
| 响应头 | `text/event-stream` + `no-cache` + 无 `Content-Length` |
| 缓冲 | 代理 `proxy_buffering off`，压缩已排除 |
| 超时 | 代理与网关读超时大于最长流时长 |
| 心跳 | 间隔小于链路最短空闲超时 |
| 清理 | 三种结束回调都释放资源 |
| 重连 | 有 `id`，服务端能续传或给快照 |
| 取消 | 前端可 abort，服务端会停上游 |
| 监控 | 活跃连接数、首事件延迟、写失败率 |
| 上限 | 单机最大连接数与 fd 已调整 |
| 降级 | 流不可用时能退回一次性响应 |

最后一条最实用：某些企业网络会掐长连接，这时提供一个「等完整结果」的普通接口作为兜底，比让用户一直转圈好。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'yaml', '一份可直接抄的配置',
       'server:
  tomcat:
    max-connections: 8192
    connection-timeout: 60s
spring:
  mvc:
    async:
      request-timeout: 0        # 由业务自己控制结束
  compression:
    mime-types: application/json,text/html   # 不含 text/event-stream

# 反向代理侧
# proxy_buffering off;
# proxy_read_timeout 600s;
# gzip off;  # 或按 Content-Type 排除', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '一份可直接抄的配置', body_md = 'server:
  tomcat:
    max-connections: 8192
    connection-timeout: 60s
spring:
  mvc:
    async:
      request-timeout: 0        # 由业务自己控制结束
  compression:
    mime-types: application/json,text/html   # 不含 text/event-stream

# 反向代理侧
# proxy_buffering off;
# proxy_read_timeout 600s;
# gzip off;  # 或按 Content-Type 排除'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '上线后第一周要重点看两个数：活跃连接数的曲线是否平滑、以及「非正常结束」的比例。前者出现锯齿说明有批量断连，后者升高说明某段链路不稳定。这两个数比错误率更早暴露问题——因为流断了往往不会产生 5xx。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '上线后第一周要重点看两个数：活跃连接数的曲线是否平滑、以及「非正常结束」的比例。前者出现锯齿说明有批量断连，后者升高说明某段链路不稳定。这两个数比错误率更早暴露问题——因为流断了往往不会产生 5xx。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '准备好「关掉流式」的开关',
       '流式是一个放大故障的机制：上游慢、代理抽风、客户端老断，都会被它放大。留一个配置开关，出问题时能一键切回一次性响应，比现场改代码回滚快得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '准备好「关掉流式」的开关', body_md = '流式是一个放大故障的机制：上游慢、代理抽风、客户端老断，都会被它放大。留一个配置开关，出问题时能一键切回一次性响应，比现场改代码回滚快得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'sse-stream-basics' AND l.slug = 'sse-checklist') AND sort_order > 5;

