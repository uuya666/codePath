-- 学习站加厚：七域各补一门已发布课程 + 章节/课时/正文块（幂等）

INSERT INTO course_tag (name)
SELECT 'Vue' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'Vue');
INSERT INTO course_tag (name)
SELECT 'Spring' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'Spring');
INSERT INTO course_tag (name)
SELECT 'MQ' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'MQ');
INSERT INTO course_tag (name)
SELECT '监控' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = '监控');
INSERT INTO course_tag (name)
SELECT 'E2E' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'E2E');

-- —— 前端：Vue 组件与状态 ——
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'vue-component-basics', 'Vue 组件与状态入门',
       '组件拆分、props/emit、响应式与常见写法', 'BEGINNER', 'PUBLISHED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'frontend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'vue-component-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '组件基础', 1
FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '组件基础');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '状态与组合', 2
FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '状态与组合');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-sfc-props', '单文件组件与 Props', 1,
       'https://vuejs.org/guide/essentials/component-basics.html',
       '演示内容·基于 Vue 官方文档摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组件基础'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-sfc-props');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-reactivity-basics', '响应式与计算属性', 1,
       'https://vuejs.org/guide/essentials/reactivity-fundamentals.html',
       '演示内容·基于 Vue 官方文档摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '状态与组合'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-reactivity-basics');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单文件组件（SFC）把模板、脚本与样式放在同一文件。Props 是父到子的只读输入，子组件通过 emit 向上通知事件。', NULL
FROM lesson l WHERE l.slug = 'vue-sfc-props'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'vue', 'Props 示例',
       '<script setup>\ndefineProps({ title: { type: String, required: true } })\nconst emit = defineEmits([''select''])\n</script>', NULL
FROM lesson l WHERE l.slug = 'vue-sfc-props'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ref / reactive 建立响应式状态；computed 派生只读值。修改状态应保持可追踪，避免直接替换丢失响应式的对象。', NULL
FROM lesson l WHERE l.slug = 'vue-reactivity-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '练习',
       '把一个计数器拆成展示组件与逻辑组合函数，观察 props 与 emit 的边界。', NULL
FROM lesson l WHERE l.slug = 'vue-reactivity-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'LINK', 3, NULL, 'Vue 响应式基础', '官方指南',
       'https://vuejs.org/guide/essentials/reactivity-fundamentals.html'
FROM lesson l WHERE l.slug = 'vue-reactivity-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'LINK');

-- —— 后端：Spring Web 入门 ——
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'spring-web-basics', 'Spring Web 入门',
       'Controller、依赖注入与请求映射的校招基础', 'BEGINNER', 'PUBLISHED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'backend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'spring-web-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Web 层入门', 1
FROM course co
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Web 层入门');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-restcontroller', 'RestController 与映射', 1,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html',
       '演示内容·基于 Spring 文档摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Web 层入门'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-restcontroller');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-di-basics', '依赖注入基础', 2,
       'https://docs.spring.io/spring-framework/reference/core/beans/dependencies/factory-collaborators.html',
       '演示内容·基于 Spring 文档摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Web 层入门'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-di-basics');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '@RestController 把方法返回值序列化为响应体。@GetMapping / @PostMapping 声明路径与 HTTP 方法；路径变量与查询参数要显式绑定。', NULL
FROM lesson l WHERE l.slug = 'spring-restcontroller'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '最小接口',
       '@RestController\n@RequestMapping("/api/v1/hello")\npublic class HelloController {\n  @GetMapping\n  public Map<String,String> hello() {\n    return Map.of("message", "CodePath");\n  }\n}', NULL
FROM lesson l WHERE l.slug = 'spring-restcontroller'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '构造器注入优于字段注入：依赖明确、便于测试。业务逻辑放在 Service，Controller 只做协议转换。', NULL
FROM lesson l WHERE l.slug = 'spring-di-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- —— 接口：鉴权与联调 ——
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'api-auth-basics', '接口鉴权与联调',
       'Bearer Token、错误响应与前后端联调清单', 'INTERMEDIATE', 'PUBLISHED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'api'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'api-auth-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '鉴权与契约', 1
FROM course co
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '鉴权与契约');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'bearer-token-basics', 'Bearer Token 基础', 1,
       'https://www.rfc-editor.org/rfc/rfc6750',
       '演示内容·基于 RFC 6750 摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '鉴权与契约'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'bearer-token-basics');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'api-debug-checklist', '联调检查清单', 2,
       'https://www.rfc-editor.org/rfc/rfc9110',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '鉴权与契约'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'api-debug-checklist');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Authorization: Bearer <token> 是常见访问令牌传法。过期返回 401；权限不足返回 403。不要把 token 写进 URL。', NULL
FROM lesson l WHERE l.slug = 'bearer-token-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 1, NULL, '联调核对',
       '| 项 | 检查点 |\n| --- | --- |\n| 方法 | GET/POST 是否与契约一致 |\n| 状态码 | 2xx/4xx 语义是否正确 |\n| 鉴权 | Header 是否带上且未过期 |\n| 字段 | 必填、类型、空值约定 |', NULL
FROM lesson l WHERE l.slug = 'api-debug-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- —— 中间件：消息队列入门 ——
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'mq-basics', '消息队列入门',
       '异步解耦、至少一次投递与消费幂等', 'INTERMEDIATE', 'PUBLISHED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'middleware'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'mq-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '异步消息', 1
FROM course co
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '异步消息');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-why-async', '为什么用消息队列', 1,
       'https://rocketmq.apache.org/docs/domainModel/01main/',
       '演示内容·基于公开文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步消息'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-why-async');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-idempotent-consume', '消费幂等', 2,
       'https://rocketmq.apache.org/docs/bestPractice/01bestpractice/',
       '演示内容·基于公开实践摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步消息'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-idempotent-consume');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '消息队列适合削峰、解耦与异步任务。发送方可快速返回，消费者按能力消化。代价是最终一致性与运维复杂度。', NULL
FROM lesson l WHERE l.slug = 'mq-why-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '至少一次投递下，消费者必须幂等：用业务唯一键去重，或把副作用做成可重复执行。', NULL
FROM lesson l WHERE l.slug = 'mq-idempotent-consume'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问',
       '如何区分「消息重复」与「业务重试」？死信队列解决什么问题？', NULL
FROM lesson l WHERE l.slug = 'mq-idempotent-consume'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

-- —— 运维：可观测性入门 ——
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'observability-basics', '可观测性入门',
       '日志、指标与链路的最小可用组合', 'BEGINNER', 'PUBLISHED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'ops'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'observability-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '观测三件套', 1
FROM course co
WHERE co.slug = 'observability-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '观测三件套');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'logs-metrics-traces', '日志·指标·链路', 1,
       'https://opentelemetry.io/docs/concepts/observability-primer/',
       '演示内容·基于 OpenTelemetry 概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '观测三件套'
WHERE co.slug = 'observability-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'logs-metrics-traces');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '日志回答「发生了什么」，指标回答「现在怎样」，链路回答「请求走过哪里」。三者用同一 trace/request id 关联。', NULL
FROM lesson l WHERE l.slug = 'logs-metrics-traces'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '实践',
       '给一次登录请求打上 requestId，在日志与接口响应头中都能查到。', NULL
FROM lesson l WHERE l.slug = 'logs-metrics-traces'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

-- —— 测试：集成与端到端 ——
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'integration-e2e-basics', '集成与端到端测试',
       '接口集成测试边界，以及少量 E2E 的定位', 'INTERMEDIATE', 'PUBLISHED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'testing'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'integration-e2e-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '上层测试', 1
FROM course co
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '上层测试');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'api-integration-test', '接口集成测试', 1,
       'https://docs.spring.io/spring-framework/reference/testing.html',
       '演示内容·基于 Spring Testing 摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上层测试'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'api-integration-test');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'e2e-when-to-use', '何时写 E2E', 2,
       'https://martinfowler.com/articles/practical-test-pyramid.html',
       '演示内容·公开文章摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上层测试'
WHERE co.slug = 'integration-e2e-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'e2e-when-to-use');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '集成测试覆盖 Controller + 真实或接近真实的依赖。比单元测试慢，但能抓住序列化、过滤器与状态码问题。', NULL
FROM lesson l WHERE l.slug = 'api-integration-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'E2E 只覆盖关键用户路径。过多 E2E 会拖慢反馈；优先把逻辑压到单元与集成层。', NULL
FROM lesson l WHERE l.slug = 'e2e-when-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- —— 面试宝典：补充一课常考网络题 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '网络与基础', 2
FROM course co
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '网络与基础');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'tcp-http-qa', 'TCP 与 HTTP 常考问答', 1,
       'https://www.rfc-editor.org/rfc/rfc9110',
       '演示内容·基于公开 RFC 整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与基础'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'tcp-http-qa');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '请说明三次握手目的、TIME_WAIT 含义，以及 HTTP/1.1 与 HTTP/2 多路复用差异。回答需引用可核验资料，避免编造实现细节。', NULL
FROM lesson l WHERE l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问方向',
       'HTTPS 握手大致步骤？Cookie 与 Authorization 各自适用场景？', NULL
FROM lesson l WHERE l.slug = 'tcp-http-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

-- —— 标签关联 ——
INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'vue-component-basics' AND t.name = 'Vue'
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'spring-web-basics' AND t.name IN ('Spring', 'Java')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'mq-basics' AND t.name = 'MQ'
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'observability-basics' AND t.name = '监控'
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'integration-e2e-basics' AND t.name = 'E2E'
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug IN ('vue-component-basics','spring-web-basics','api-auth-basics') AND t.name = '校招'
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

-- —— 知识点 ——
INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'vue.component', 'Vue 组件', 'frontend', 'SFC / props / emit'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'vue.component');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'spring.web', 'Spring Web', 'backend', 'Controller 与 DI'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'spring.web');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'api.auth', '接口鉴权', 'api', 'Bearer 与错误码'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'api.auth');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'mq.basics', '消息队列', 'middleware', '异步与幂等'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'mq.basics');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'vue.component'
WHERE l.slug IN ('vue-sfc-props', 'vue-reactivity-basics')
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'spring.web'
WHERE l.slug IN ('spring-restcontroller', 'spring-di-basics')
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'api.auth'
WHERE l.slug = 'bearer-token-basics'
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'mq.basics'
WHERE l.slug IN ('mq-why-async', 'mq-idempotent-consume')
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

-- 触达更新时间，便于课程中心按更新排序看到新课
UPDATE course
SET updated_at = CURRENT_TIMESTAMP
WHERE slug IN (
  'vue-component-basics',
  'spring-web-basics',
  'api-auth-basics',
  'mq-basics',
  'observability-basics',
  'integration-e2e-basics',
  'common-interview-questions'
);
