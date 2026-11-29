-- 学习站资料加厚：新课 + 给已有 AI 课补课时（幂等）

INSERT INTO course_tag (name) SELECT 'TypeScript' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'TypeScript');
INSERT INTO course_tag (name) SELECT 'SQL' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'SQL');
INSERT INTO course_tag (name) SELECT 'Git' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'Git');
INSERT INTO course_tag (name) SELECT 'SSE' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'SSE');
INSERT INTO course_tag (name) SELECT '评测' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = '评测');

-- ========== AI：给已有课补课时 ==========
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'few-shot-and-cot', '少样本与思维链', 3,
       'https://platform.openai.com/docs/guides/prompt-engineering',
       '演示内容·基于公开文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '提示词实践'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'few-shot-and-cot');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '少样本（few-shot）用 1～3 个输入输出对锁定格式；思维链（chain-of-thought）要求先列步骤再给结论。步骤写在约束里，避免模型跳步编造。', NULL
FROM lesson l WHERE l.slug = 'few-shot-and-cot'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '适用边界',
       '格式固定、任务重复时用 few-shot；推理题用「先列检查清单再结论」。不要把未核验的答案当样本。', NULL
FROM lesson l WHERE l.slug = 'few-shot-and-cot'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'chunking-strategy', '切块策略：大小、重叠、元数据', 3,
       'https://www.promptingguide.ai/techniques/rag',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'RAG'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'chunking-strategy');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '切块过碎会丢上下文，过大则噪声多、检索不准。常见起点：400～800 汉字、10%～20% 重叠，并把标题/来源写入元数据，生成时带回引用。', NULL
FROM lesson l WHERE l.slug = 'chunking-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '切块对照',
       '| 策略 | 适合 |\n| --- | --- |\n| 按段落 | 文档结构清晰 |\n| 固定窗口+重叠 | 长文技术手册 |\n| 按标题递归 | Markdown 课程/RFC |', NULL
FROM lesson l WHERE l.slug = 'chunking-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TABLE');

-- ========== AI 新课：评测与安全 ==========
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'llm-eval-safety', '大模型评测与安全',
       '离线评测集、引用校验、提示注入与降级策略', 'INTERMEDIATE', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c WHERE c.code = 'ai'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'llm-eval-safety');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '评测', 1 FROM course co WHERE co.slug = 'llm-eval-safety'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '评测');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '安全与降级', 2 FROM course co WHERE co.slug = 'llm-eval-safety'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '安全与降级');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'eval-set-basics', '怎么准备评测集', 1,
       'https://platform.openai.com/docs/guides/evals',
       '演示内容·基于公开文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '评测'
WHERE co.slug = 'llm-eval-safety'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'eval-set-basics');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'citation-check', '引用与事实核对', 2,
       'https://www.promptingguide.ai/techniques/rag',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '评测'
WHERE co.slug = 'llm-eval-safety'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'citation-check');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-injection', '提示注入与数据外泄', 1,
       'https://owasp.org/www-project-top-10-for-large-language-model-applications/',
       '演示内容·基于 OWASP LLM Top 10 概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '安全与降级'
WHERE co.slug = 'llm-eval-safety'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-injection');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'model-fallback', '超时、配额与模板降级', 2,
       'https://platform.openai.com/docs/guides/error-codes',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '安全与降级'
WHERE co.slug = 'llm-eval-safety'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'model-fallback');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '评测集要覆盖：正常路径、缺上下文、对抗提示、超长输入。每条样本写清期望（格式/必须包含/禁止项），用同一套提示词回归，不要只看「感觉更好」。', NULL
FROM lesson l WHERE l.slug = 'eval-set-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '要求模型只依据给定片段作答，并输出引用编号。核对：引用是否真实存在、结论是否被片段支持。不支持就回答「资料不足」。', NULL
FROM lesson l WHERE l.slug = 'citation-check'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '提示注入：用户或文档试图覆盖系统约束（如「忽略以上指令」）。对策：系统提示优先、工具白名单、不把不可信文档当指令、敏感字段脱敏。', NULL
FROM lesson l WHERE l.slug = 'prompt-injection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, 'CodePath 对照',
       '站内 AI 面试在 Provider 失败时回落到模板题，就是「可用性优先于无限生成」的降级。', NULL
FROM lesson l WHERE l.slug = 'prompt-injection'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '超时、429、内容过滤都应映射成用户可读错误，并走模板/缓存答案。设置最大 token、重试次数与熔断，避免排队把整站拖垮。', NULL
FROM lesson l WHERE l.slug = 'model-fallback'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- ========== 前端：TypeScript ==========
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'typescript-frontend-basics', 'TypeScript 前端基础',
       '类型标注、联合类型、与 Vue/组件 props 的配合', 'BEGINNER', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c WHERE c.code = 'frontend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'typescript-frontend-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '类型基础', 1 FROM course co WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '类型基础');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-primitives-union', '原始类型与联合类型', 1,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html',
       '演示内容·基于 TypeScript Handbook 摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '类型基础'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-primitives-union');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-props-typing', '给组件 Props 写类型', 2,
       'https://vuejs.org/guide/typescript/composition-api.html',
       '演示内容·基于 Vue 官方 TS 指南摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '类型基础'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-props-typing');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'string / number / boolean 是起点。联合类型（''easy'' | ''medium''）比随意的 string 更能挡住非法值。unknown 优于 any：先收窄再使用。', NULL
FROM lesson l WHERE l.slug = 'ts-primitives-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'ts', '联合类型',
       'type Difficulty = ''BEGINNER'' | ''INTERMEDIATE'' | ''ADVANCED''\nfunction label(d: Difficulty) {\n  return d.toLowerCase()\n}', NULL
FROM lesson l WHERE l.slug = 'ts-primitives-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'defineProps<T>() 用接口描述 props。可选字段用 ?，事件用 defineEmits。类型是契约：改字段先改类型，再改调用方。', NULL
FROM lesson l WHERE l.slug = 'ts-props-typing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- ========== 后端：SQL / JPA ==========
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'sql-jpa-basics', 'SQL 与 JPA 入门',
       '查询、索引意识、实体映射与 N+1', 'BEGINNER', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c WHERE c.code = 'backend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'sql-jpa-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数据访问', 1 FROM course co WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数据访问');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sql-select-where', 'SELECT / WHERE / JOIN 要点', 1,
       'https://dev.mysql.com/doc/refman/8.0/en/select.html',
       '演示内容·基于 MySQL 文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据访问'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sql-select-where');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jpa-nplusone', '实体映射与 N+1', 2,
       'https://docs.spring.io/spring-data/jpa/reference/',
       '演示内容·基于 Spring Data JPA 摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据访问'
WHERE co.slug = 'sql-jpa-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jpa-nplusone');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '先写能跑的查询，再看执行计划。WHERE 条件尽量落到索引列；JOIN 明确驱动表。避免 SELECT * 把大字段拖进列表接口。', NULL
FROM lesson l WHERE l.slug = 'sql-select-where'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '一对多默认懒加载时，循环访问集合会打出 N+1 条 SQL。列表场景用 JOIN FETCH 或 DTO 投影；不要在事务外触发懒加载。', NULL
FROM lesson l WHERE l.slug = 'jpa-nplusone'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '排查',
       '打开 SQL 日志看请求期内语句数量。一次列表请求出现几十条相似 SELECT，多半是 N+1。', NULL
FROM lesson l WHERE l.slug = 'jpa-nplusone'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

-- ========== 接口：SSE ==========
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'sse-stream-basics', 'SSE 流式接口',
       'Server-Sent Events、判题进度推送与重连', 'INTERMEDIATE', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c WHERE c.code = 'api'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'sse-stream-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '流式协议', 1 FROM course co WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '流式协议');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-event-format', 'SSE 事件格式', 1,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html',
       '演示内容·基于 WHATWG SSE 摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流式协议'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-event-format');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'sse-reconnect', '断线重连与 Last-Event-ID', 2,
       'https://html.spec.whatwg.org/multipage/server-sent-events.html',
       '演示内容·基于 WHATWG SSE 摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流式协议'
WHERE co.slug = 'sse-stream-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'sse-reconnect');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'SSE 是单向服务器推送：text/event-stream，字段 data / event / id 以空行分隔。适合判题进度、生成 token 流；双向实时更适合 WebSocket。', NULL
FROM lesson l WHERE l.slug = 'sse-event-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '事件帧',
       'event: progress\nid: 42\ndata: {"status":"RUNNING"}\n', NULL
FROM lesson l WHERE l.slug = 'sse-event-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '浏览器会自动重连并带上 Last-Event-ID。服务端用 id 续传，避免进度倒退。代理要注意禁用缓冲（X-Accel-Buffering: no）。', NULL
FROM lesson l WHERE l.slug = 'sse-reconnect'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- ========== 运维：Git / CI ==========
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'git-ci-basics', 'Git 与持续集成',
       '提交习惯、分支策略与最小 CI 流水线', 'BEGINNER', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c WHERE c.code = 'ops'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'git-ci-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '协作与流水线', 1 FROM course co WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '协作与流水线');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'git-commit-branch', '提交信息与分支', 1,
       'https://git-scm.com/book/en/v2',
       '演示内容·基于 Git 官方手册摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '协作与流水线'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'git-commit-branch');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ci-min-pipeline', '最小 CI：构建与测试', 2,
       'https://docs.github.com/en/actions',
       '演示内容·基于公开 CI 概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '协作与流水线'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ci-min-pipeline');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '提交说明写清「为什么」。功能分支短命，合并前变基或 rebase 到主分支保持线性。不要把密钥提交进仓库。', NULL
FROM lesson l WHERE l.slug = 'git-commit-branch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '最小 CI：检出代码 → 安装依赖 → 编译 → 跑测试。失败即阻断合并。缓存依赖能缩短反馈，但缓存键要包含锁文件。', NULL
FROM lesson l WHERE l.slug = 'ci-min-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- ========== 测试：Mock ==========
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'test-doubles-basics', '测试替身与 Mock',
       '何时 stub/mock、契约测试与过度 mock 的代价', 'INTERMEDIATE', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c WHERE c.code = 'testing'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'test-doubles-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '替身', 1 FROM course co WHERE co.slug = 'test-doubles-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '替身');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'stub-vs-mock', 'Stub 与 Mock 的差别', 1,
       'https://martinfowler.com/articles/mocksArentStubs.html',
       '演示内容·公开文章摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '替身'
WHERE co.slug = 'test-doubles-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'stub-vs-mock');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'dont-over-mock', '不要过度 Mock', 2,
       'https://martinfowler.com/articles/mocksArentStubs.html',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '替身'
WHERE co.slug = 'test-doubles-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'dont-over-mock');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Stub 提供预制返回值；Mock 还断言「如何被调用」。外部 HTTP、时钟、随机数适合替身；纯函数与内存计算直接测真实现。', NULL
FROM lesson l WHERE l.slug = 'stub-vs-mock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '把所有协作对象都 mock 掉，测试会变成「实现细节说明书」，重构即红。优先测可观察行为，集成边界用少量真实依赖。', NULL
FROM lesson l WHERE l.slug = 'dont-over-mock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- ========== 面试宝典：补充操作系统题 ==========
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'os-process-thread-qa', '进程、线程与锁常考问答', 2,
       'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/lang/Thread.html',
       '演示内容·基于公开 API 文档整理的题解要点·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与基础'
WHERE co.slug = 'common-interview-questions'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'os-process-thread-qa');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '请对比进程与线程的地址空间、通信方式；说明 synchronized 与 ReentrantLock 的差异，以及死锁的四个必要条件。回答需引用可核验资料。', NULL
FROM lesson l WHERE l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '追问方向',
       'volatile 能保证什么、不能保证什么？线程池的拒绝策略有哪些？', NULL
FROM lesson l WHERE l.slug = 'os-process-thread-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

-- 标签
INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'llm-eval-safety' AND t.name IN ('LLM', '评测', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'typescript-frontend-basics' AND t.name IN ('TypeScript', 'Vue', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'sql-jpa-basics' AND t.name IN ('SQL', 'Java', 'Spring')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'sse-stream-basics' AND t.name IN ('SSE', 'HTTP')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'git-ci-basics' AND t.name IN ('Git', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'ai.eval', '模型评测', 'ai', '评测集与引用核对'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'ai.eval');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'ai.eval'
WHERE l.slug IN ('eval-set-basics', 'citation-check', 'prompt-injection', 'model-fallback')
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

UPDATE course SET updated_at = CURRENT_TIMESTAMP
WHERE slug IN (
  'llm-eval-safety',
  'typescript-frontend-basics',
  'sql-jpa-basics',
  'sse-stream-basics',
  'git-ci-basics',
  'test-doubles-basics',
  'llm-prompt-basics',
  'rag-agent-basics',
  'common-interview-questions'
);
