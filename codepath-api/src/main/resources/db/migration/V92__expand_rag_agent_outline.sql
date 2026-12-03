-- RAG 与 Agent 入门 课时大纲补全：8 章 16 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '为什么要 RAG'
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = 'RAG';

UPDATE chapter SET title = 'Agent 工具回路'
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = 'Agent';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '为什么要 RAG', 1 FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '为什么要 RAG');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = '为什么要 RAG' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '切块与元数据', 2 FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '切块与元数据');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = '切块与元数据' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '检索质量', 3 FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '检索质量');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = '检索质量' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '生成与引用', 4 FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '生成与引用');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = '生成与引用' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Agent 工具回路', 5 FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Agent 工具回路');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = 'Agent 工具回路' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '边界与降级', 6 FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '边界与降级');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = '边界与降级' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '架构拼装', 7 FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '架构拼装');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = '架构拼装' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '面试常问', 8 FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '面试常问');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND title = '面试常问' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-why', '私有知识与时效', 1,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '为什么要 RAG'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-why');
UPDATE lesson SET title = '私有知识与时效', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '为什么要 RAG')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-why';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-pipeline', 'RAG 流水线：切分·检索·生成', 2,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '为什么要 RAG'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-pipeline');
UPDATE lesson SET title = 'RAG 流水线：切分·检索·生成', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '为什么要 RAG')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-pipeline';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'chunking-strategy', '切块策略：大小、重叠、元数据', 1,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '切块与元数据'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'chunking-strategy');
UPDATE lesson SET title = '切块策略：大小、重叠、元数据', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '切块与元数据')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'chunking-strategy';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-ingest-hygiene', '入库卫生', 2,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '切块与元数据'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-ingest-hygiene');
UPDATE lesson SET title = '入库卫生', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '切块与元数据')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-ingest-hygiene';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-quality-knobs', '检索质量旋钮', 1,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '检索质量'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-quality-knobs');
UPDATE lesson SET title = '检索质量旋钮', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '检索质量')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-quality-knobs';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-hybrid-search', '关键词与向量互补', 2,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '检索质量'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-hybrid-search');
UPDATE lesson SET title = '关键词与向量互补', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '检索质量')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-hybrid-search';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-answer-with-cite', '带引用的回答', 1,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '生成与引用'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-answer-with-cite');
UPDATE lesson SET title = '带引用的回答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '生成与引用')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-answer-with-cite';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-empty-and-conflict', '空结果与冲突资料', 2,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '生成与引用'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-empty-and-conflict');
UPDATE lesson SET title = '空结果与冲突资料', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '生成与引用')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-empty-and-conflict';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'agent-tool-loop', '工具调用回路', 1,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Agent 工具回路'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'agent-tool-loop');
UPDATE lesson SET title = '工具调用回路', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Agent 工具回路')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'agent-tool-loop';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'agent-tool-design', '怎么设计工具', 2,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Agent 工具回路'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'agent-tool-design');
UPDATE lesson SET title = '怎么设计工具', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Agent 工具回路')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'agent-tool-design';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'agent-guardrails', 'Agent 边界与降级', 1,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '边界与降级'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'agent-guardrails');
UPDATE lesson SET title = 'Agent 边界与降级', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '边界与降级')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'agent-guardrails';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'agent-observability', '可观测的回路', 2,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '边界与降级'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'agent-observability');
UPDATE lesson SET title = '可观测的回路', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '边界与降级')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'agent-observability';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-plus-agent', 'RAG 与 Agent 何时组合', 1,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '架构拼装'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-plus-agent');
UPDATE lesson SET title = 'RAG 与 Agent 何时组合', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '架构拼装')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-plus-agent';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-agent-checklist', '自测清单', 2,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '架构拼装'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-agent-checklist');
UPDATE lesson SET title = '自测清单', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '架构拼装')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-agent-checklist';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-interview-qa', 'RAG / Agent 面试题', 1,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '面试常问'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-interview-qa');
UPDATE lesson SET title = 'RAG / Agent 面试题', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '面试常问')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-interview-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-next-steps', '下一门课接什么', 2,
       'https://www.promptingguide.ai/techniques/rag', '演示内容·基于公开资料概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '面试常问'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-next-steps');
UPDATE lesson SET title = '下一门课接什么', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '面试常问')
WHERE course_id = (SELECT id FROM course WHERE slug = 'rag-agent-basics') AND slug = 'rag-next-steps';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '模型参数里没有你的内部文档、最新工单与校招题解。RAG（Retrieval-Augmented Generation）先检索再生成：把相关片段塞进提示词，让回答可引用、可更新，而不必每次微调。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-why'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '模型参数里没有你的内部文档、最新工单与校招题解。RAG（Retrieval-Augmented Generation）先检索再生成：把相关片段塞进提示词，让回答可引用、可更新，而不必每次微调。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-why') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, 'RAG vs 微调',
       '| | RAG | 微调 |
| --- | --- | --- |
| 知识更新 | 改索引即可 | 需再训 |
| 可引用 | 易 | 难 |
| 成本 | 检索 + 提示 | 训练与托管 |
| 适合 | 文档问答、规章 | 风格/领域格式 |

多数业务问答先上 RAG；风格固化再考虑微调。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-why'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'RAG vs 微调', body_md = '| | RAG | 微调 |
| --- | --- | --- |
| 知识更新 | 改索引即可 | 需再训 |
| 可引用 | 易 | 难 |
| 成本 | 检索 + 提示 | 训练与托管 |
| 适合 | 文档问答、规章 | 风格/领域格式 |

多数业务问答先上 RAG；风格固化再考虑微调。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-why') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '先问「资料在哪」',
       '没有可检索语料，RAG 只是多一次空搜。落地第一步是文档治理，不是向量库选型辩论。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-why'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先问「资料在哪」', body_md = '没有可检索语料，RAG 只是多一次空搜。落地第一步是文档治理，不是向量库选型辩论。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-why') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-why') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '经典流水线：文档切块 → 向量/关键词索引 → 按查询取 topK → 拼进提示词 → 模型基于证据回答。任一步脏，后面都会放大。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '经典流水线：文档切块 → 向量/关键词索引 → 按查询取 topK → 拼进提示词 → 模型基于证据回答。任一步脏，后面都会放大。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '最小回路',
       '1. ingest(docs) → chunks + embeddings
2. retrieve(query) → topK chunks
3. answer(query, chunks) → 带引用的回复', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '最小回路', body_md = '1. ingest(docs) → chunks + embeddings
2. retrieve(query) → topK chunks
3. answer(query, chunks) → 带引用的回复'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '线上还要：权限过滤（用户只能搜到有权文档）、空结果降级、引用核对与延迟监控。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '线上还要：权限过滤（用户只能搜到有权文档）、空结果降级、引用核对与延迟监控。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '先打通再优化',
       '用十篇文档跑通端到端，再谈混合检索与重排。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先打通再优化', body_md = '用十篇文档跑通端到端，再谈混合检索与重排。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '块太大：检索噪声多、占窗口；块太小：缺上下文。按标题/段落切通常优于固定字符硬切。重叠（overlap）减轻边界切断；元数据（课 slug、章节、更新时间）用于过滤。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'chunking-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '块太大：检索噪声多、占窗口；块太小：缺上下文。按标题/段落切通常优于固定字符硬切。重叠（overlap）减轻边界切断；元数据（课 slug、章节、更新时间）用于过滤。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'chunking-strategy') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '切块旋钮',
       '| 旋钮 | 影响 |
| --- | --- |
| 大小 | 语义完整 vs 噪声 |
| 重叠 | 边界连续，索引膨胀 |
| 元数据 | 过滤、引用展示 |
| 去重 | 重复页降低多样性 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'chunking-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '切块旋钮', body_md = '| 旋钮 | 影响 |
| --- | --- |
| 大小 | 语义完整 vs 噪声 |
| 重叠 | 边界连续，索引膨胀 |
| 元数据 | 过滤、引用展示 |
| 去重 | 重复页降低多样性 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'chunking-strategy') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'python', '伪代码：按标题切',
       'def chunk_markdown(md: str, max_chars: int = 800):
    sections = split_by_heading(md)
    out = []
    for sec in sections:
        for piece in window(sec, max_chars, overlap=80):
            out.append({"text": piece, "heading": sec.title})
    return out', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'chunking-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'python', title = '伪代码：按标题切', body_md = 'def chunk_markdown(md: str, max_chars: int = 800):
    sections = split_by_heading(md)
    out = []
    for sec in sections:
        for piece in window(sec, max_chars, overlap=80):
            out.append({"text": piece, "heading": sec.title})
    return out'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'chunking-strategy') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '保留来源',
       '每块带 `source_url` / `lesson_slug`，生成阶段才能写引用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'chunking-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '保留来源', body_md = '每块带 `source_url` / `lesson_slug`，生成阶段才能写引用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'chunking-strategy') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'chunking-strategy') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '清洗 HTML、页眉页脚、导航噪声；统一编码；敏感文档单独索引与 ACL。版本变更要能重建索引或增量更新，避免「删了文档还答得出」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-ingest-hygiene'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '清洗 HTML、页眉页脚、导航噪声；统一编码；敏感文档单独索引与 ACL。版本变更要能重建索引或增量更新，避免「删了文档还答得出」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-ingest-hygiene') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '抽检命中',
       '定期用标准问句看 topK 是否仍合理，索引漂移很常见。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-ingest-hygiene'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '抽检命中', body_md = '定期用标准问句看 topK 是否仍合理，索引漂移很常见。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-ingest-hygiene') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-ingest-hygiene') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '质量不只取决于 embedding 模型：查询改写、topK、分数阈值、混合检索（向量 + BM25）、重排（rerank）都会改命中。先度量「命中率 / 引用正确率」，再拧旋钮。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-quality-knobs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '质量不只取决于 embedding 模型：查询改写、topK、分数阈值、混合检索（向量 + BM25）、重排（rerank）都会改命中。先度量「命中率 / 引用正确率」，再拧旋钮。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-quality-knobs') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常见旋钮',
       '| 旋钮 | 说明 |
| --- | --- |
| topK | 太大噪声，太小漏召回 |
| 阈值 | 滤低相关，防硬凑 |
| 查询改写 | 口语 → 检索友好 |
| 重排 | 精排模型提升精度 |
| 元数据过滤 | 课/权限/时间 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-quality-knobs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见旋钮', body_md = '| 旋钮 | 说明 |
| --- | --- |
| topK | 太大噪声，太小漏召回 |
| 阈值 | 滤低相关，防硬凑 |
| 查询改写 | 口语 → 检索友好 |
| 重排 | 精排模型提升精度 |
| 元数据过滤 | 课/权限/时间 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-quality-knobs') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '坏检索不要靠提示词硬扛',
       '上下文塞了错片段，模型再强也会一本正经胡说。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-quality-knobs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '坏检索不要靠提示词硬扛', body_md = '上下文塞了错片段，模型再强也会一本正经胡说。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-quality-knobs') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-quality-knobs') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '专有名词、错误码、课 slug 更吃关键词；同义改写、模糊语义更吃向量。混合检索（如 Reciprocal Rank Fusion）常比单通道稳。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-hybrid-search'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '专有名词、错误码、课 slug 更吃关键词；同义改写、模糊语义更吃向量。混合检索（如 Reciprocal Rank Fusion）常比单通道稳。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-hybrid-search') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '融合直觉',
       'score = merge(vector_hits, bm25_hits)
keep topK after ACL filter
optional: rerank(query, candidates)', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-hybrid-search'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '融合直觉', body_md = 'score = merge(vector_hits, bm25_hits)
keep topK after ACL filter
optional: rerank(query, candidates)'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-hybrid-search') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '日志里留 hit id',
       '线上排查「为什么这么答」必须能还原当时注入的块。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-hybrid-search'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '日志里留 hit id', body_md = '线上排查「为什么这么答」必须能还原当时注入的块。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-hybrid-search') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-hybrid-search') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '提示词要求：只依据给定片段；标注 [n]；不足则明说。服务端校验引用编号是否落在注入集合内，拒绝「幽灵引用」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-answer-with-cite'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '提示词要求：只依据给定片段；标注 [n]；不足则明说。服务端校验引用编号是否落在注入集合内，拒绝「幽灵引用」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-answer-with-cite') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '注入模板',
       '根据【资料】回答用户问题。
每条事实后标注来源编号，如 [1]。
若资料不足以回答，回复「资料不足」并说明缺什么。

【资料】
[1] (lesson: rag-pipeline) …
[2] (lesson: chunking-strategy) …

用户问题：…', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-answer-with-cite'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '注入模板', body_md = '根据【资料】回答用户问题。
每条事实后标注来源编号，如 [1]。
若资料不足以回答，回复「资料不足」并说明缺什么。

【资料】
[1] (lesson: rag-pipeline) …
[2] (lesson: chunking-strategy) …

用户问题：…'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-answer-with-cite') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '引用可点击',
       '产品上把 [n] 链到课时或文档锚点，信任感会明显上升。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-answer-with-cite'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '引用可点击', body_md = '产品上把 [n] 链到课时或文档锚点，信任感会明显上升。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-answer-with-cite') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-answer-with-cite') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '检索为空：不要硬答；可降级到通识说明并标注「未引用内部资料」。片段冲突：展示冲突点或按时间/权威度优先级，禁止悄悄选一边。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-empty-and-conflict'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '检索为空：不要硬答；可降级到通识说明并标注「未引用内部资料」。片段冲突：展示冲突点或按时间/权威度优先级，禁止悄悄选一边。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-empty-and-conflict') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '空结果也是信号',
       '空结果率突增可能是索引挂了或查询改写过猛。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-empty-and-conflict'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '空结果也是信号', body_md = '空结果率突增可能是索引挂了或查询改写过猛。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-empty-and-conflict') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-empty-and-conflict') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Agent：模型决定是否调用工具 → 执行 → 观察结果 → 再推理，直到给出最终答案或触发停止条件。工具是普通函数：查库、搜课、跑计算器；权限与副作用在工具层控制。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Agent：模型决定是否调用工具 → 执行 → 观察结果 → 再推理，直到给出最终答案或触发停止条件。工具是普通函数：查库、搜课、跑计算器；权限与副作用在工具层控制。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '最小回路',
       'while steps < max_steps:
  decision = llm(messages, tools)
  if decision.type == "final":
    return decision.answer
  result = run_tool(decision.name, decision.args)  # 鉴权 + 超时
  messages.append(tool_result(result))
return fallback("步骤过多，已停止")', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '最小回路', body_md = 'while steps < max_steps:
  decision = llm(messages, tools)
  if decision.type == "final":
    return decision.answer
  result = run_tool(decision.name, decision.args)  # 鉴权 + 超时
  messages.append(tool_result(result))
return fallback("步骤过多，已停止")'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '工具 schema 要写清参数与副作用。模型「想」调用不等于允许调用——服务端白名单。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '工具 schema 要写清参数与副作用。模型「想」调用不等于允许调用——服务端白名单。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '限制步数',
       '无上限的回路会烧配额并可能循环调用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '限制步数', body_md = '无上限的回路会烧配额并可能循环调用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '工具宜少而清晰：一个工具一件事。返回结构化、截断过长正文，避免把整页 HTML 塞回上下文。写操作（删数据、发邮件）要二次确认或禁止由模型直接触发。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '工具宜少而清晰：一个工具一件事。返回结构化、截断过长正文，避免把整页 HTML 塞回上下文。写操作（删数据、发邮件）要二次确认或禁止由模型直接触发。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-design') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'json', '工具描述片段',
       '{
  "name": "search_lessons",
  "description": "按关键词搜索已发布课时，只读",
  "parameters": {
    "q": {"type": "string"},
    "limit": {"type": "integer", "maximum": 5}
  }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '工具描述片段', body_md = '{
  "name": "search_lessons",
  "description": "按关键词搜索已发布课时，只读",
  "parameters": {
    "q": {"type": "string"},
    "limit": {"type": "integer", "maximum": 5}
  }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-design') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '幂等只读优先',
       '第一版 Agent 只给只读工具，上线风险低一个数量级。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '幂等只读优先', body_md = '第一版 Agent 只给只读工具，上线风险低一个数量级。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-design') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-design') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '边界：允许的工具、最大步数、超时、每用户配额。降级：工具失败 → 改用缓存/模板；模型超时 → 返回「稍后重试」；检测到注入 → 拒绝执行写操作。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-guardrails'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '边界：允许的工具、最大步数、超时、每用户配额。降级：工具失败 → 改用缓存/模板；模型超时 → 返回「稍后重试」；检测到注入 → 拒绝执行写操作。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-guardrails') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '护栏清单',
       '| 护栏 | 做法 |
| --- | --- |
| 鉴权 | 工具内校验用户身份与资源 ACL |
| 超时 | 单工具与整回路双超时 |
| 配额 | 按用户/日限制调用 |
| 审计 | 记录工具名、参数摘要、结果码 |
| 人工 | 高风险动作转人工 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-guardrails'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '护栏清单', body_md = '| 护栏 | 做法 |
| --- | --- |
| 鉴权 | 工具内校验用户身份与资源 ACL |
| 超时 | 单工具与整回路双超时 |
| 配额 | 按用户/日限制调用 |
| 审计 | 记录工具名、参数摘要、结果码 |
| 人工 | 高风险动作转人工 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-guardrails') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '模型不是防火墙',
       '「请在提示词里不要调用危险工具」挡不住对抗输入。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-guardrails'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '模型不是防火墙', body_md = '「请在提示词里不要调用危险工具」挡不住对抗输入。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-guardrails') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-guardrails') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '每次回路留下 trace：模型决策、工具调用、耗时、token。没有 trace，线上「胡调工具」无法复盘。与评测课衔接：把失败 trace 沉成回归样本。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-observability'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '每次回路留下 trace：模型决策、工具调用、耗时、token。没有 trace，线上「胡调工具」无法复盘。与评测课衔接：把失败 trace 沉成回归样本。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-observability') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '参数脱敏',
       '日志里的工具参数可能含 PII，落库前脱敏。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-observability'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '参数脱敏', body_md = '日志里的工具参数可能含 PII，落库前脱敏。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-observability') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'agent-observability') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '纯问答：RAG 足够。需要查实时库存、创建工单、多步计算：再加工具。常见拼法：检索作一个工具，或先检索再让模型决定要不要继续调工具。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-plus-agent'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '纯问答：RAG 足够。需要查实时库存、创建工单、多步计算：再加工具。常见拼法：检索作一个工具，或先检索再让模型决定要不要继续调工具。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-plus-agent') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '选型',
       '| 需求 | 方案 |
| --- | --- |
| 静态文档问答 | RAG |
| 要算要查 API | Agent + 只读工具 |
| 要写库 | Agent + 人工确认 |
| 强风格领域 | 可再加微调 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-plus-agent'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '选型', body_md = '| 需求 | 方案 |
| --- | --- |
| 静态文档问答 | RAG |
| 要算要查 API | Agent + 只读工具 |
| 要写库 | Agent + 人工确认 |
| 强风格领域 | 可再加微调 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-plus-agent') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '复杂度税',
       '每加一个工具就多一处失败模式。能 RAG 解决别上 Agent。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-plus-agent'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '复杂度税', body_md = '每加一个工具就多一处失败模式。能 RAG 解决别上 Agent。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-plus-agent') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-plus-agent') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '学完应能：画出 RAG 三步、说明切块与 topK、写带引用的提示、描述工具回路与护栏。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-agent-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '学完应能：画出 RAG 三步、说明切块与 topK、写带引用的提示、描述工具回路与护栏。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-agent-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '能力清单',
       '| 能力 | 自测 |
| --- | --- |
| 切块 | 能说出大小/重叠/元数据吗？ |
| 检索 | 知道何时加关键词通道吗？ |
| 引用 | 服务端校验幽灵引用了吗？ |
| 工具 | 有步数与鉴权上限吗？ |
| 降级 | 空检索与超时怎么处理？ |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-agent-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '能力清单', body_md = '| 能力 | 自测 |
| --- | --- |
| 切块 | 能说出大小/重叠/元数据吗？ |
| 检索 | 知道何时加关键词通道吗？ |
| 引用 | 服务端校验幽灵引用了吗？ |
| 工具 | 有步数与鉴权上限吗？ |
| 降级 | 空检索与超时怎么处理？ |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-agent-checklist') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '练手',
       '用本站公开课时摘要建一个迷你索引，问「N+1 是什么」并强制引用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-agent-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '练手', body_md = '用本站公开课时摘要建一个迷你索引，问「N+1 是什么」并强制引用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-agent-checklist') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-agent-checklist') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '常问：RAG 流水线、切块策略、幻觉与检索的关系、Agent 与链式提示的区别、如何防止工具被滥用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '常问：RAG 流水线、切块策略、幻觉与检索的关系、Agent 与链式提示的区别、如何防止工具被滥用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 问题 | 要点 |
| --- | --- |
| 为何 RAG | 私有/时效知识 + 可引用 |
| 坏答案 | 先查检索再怪模型 |
| Agent | 感知-行动循环 + 护栏 |
| 安全 | 鉴权在工具层 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 问题 | 要点 |
| --- | --- |
| 为何 RAG | 私有/时效知识 + 可引用 |
| 坏答案 | 先查检索再怪模型 |
| Agent | 感知-行动循环 + 护栏 |
| 安全 | 鉴权在工具层 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-interview-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '画图加分',
       '面试白板画出 ingest → retrieve → generate 与 tool loop。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '画图加分', body_md = '面试白板画出 ingest → retrieve → generate 与 tool loop。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-interview-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-interview-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '有了检索与工具，还差评测集、注入防护与降级策略——见《大模型评测与安全》。提示词基本功见《大模型与提示词入门》。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-next-steps'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '有了检索与工具，还差评测集、注入防护与降级策略——见《大模型评测与安全》。提示词基本功见《大模型与提示词入门》。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-next-steps') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '上线三问',
       '资料从哪来？答错如何发现？挂了如何降级？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-next-steps'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '上线三问', body_md = '资料从哪来？答错如何发现？挂了如何降级？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-next-steps') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'rag-agent-basics' AND l.slug = 'rag-next-steps') AND sort_order > 2;

