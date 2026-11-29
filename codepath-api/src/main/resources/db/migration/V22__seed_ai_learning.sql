-- AI 课程学习：新增内容域 + 两门已发布课程（概念 / 应用），幂等写入

INSERT INTO course_category (code, name, sort_order, visible, description)
SELECT 'ai', 'AI', 8, TRUE,
       '大模型基础、提示词、RAG、Agent 与工程落地'
WHERE NOT EXISTS (SELECT 1 FROM course_category WHERE code = 'ai');

INSERT INTO course_tag (name)
SELECT 'LLM' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'LLM');
INSERT INTO course_tag (name)
SELECT 'Prompt' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'Prompt');
INSERT INTO course_tag (name)
SELECT 'RAG' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'RAG');
INSERT INTO course_tag (name)
SELECT 'Agent' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'Agent');

-- —— 课程 1：大模型与提示词入门 ——
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'llm-prompt-basics', '大模型与提示词入门',
       'Token、上下文窗口、提示词结构与常见失败模式', 'BEGINNER', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'ai'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'llm-prompt-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '模型基础', 1
FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '模型基础');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '提示词实践', 2
FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '提示词实践');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'llm-what-and-limits', '大模型能做什么、不能做什么', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering',
       '演示内容·基于公开文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模型基础'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'llm-what-and-limits');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'token-context-window', 'Token 与上下文窗口', 2,
       'https://platform.openai.com/tokenizer',
       '演示内容·基于公开文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模型基础'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'token-context-window');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-structure', '提示词结构：角色·任务·约束·格式', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering',
       '演示内容·基于公开文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '提示词实践'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-structure');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-failure-modes', '幻觉、跑题与安全边界', 2,
       'https://platform.openai.com/docs/guides/prompt-engineering',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '提示词实践'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-failure-modes');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '大模型擅长归纳、改写、草拟与多步推理；不擅长精确算术、实时事实与未写入上下文的私有知识。把它当「会协作的实习生」，关键结论仍需核验。', NULL
FROM lesson l WHERE l.slug = 'llm-what-and-limits'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '练习',
       '选一道你熟悉的编程题，分别用「直接要答案」和「要步骤+边界条件」提问，对比输出质量。', NULL
FROM lesson l WHERE l.slug = 'llm-what-and-limits'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Token 是模型计费与截断的基本单位。上下文窗口有上限：系统提示、历史对话与检索片段都会占额度。超出会截断或报错，优先压缩历史与只注入相关片段。', NULL
FROM lesson l WHERE l.slug = 'token-context-window'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常见占额度来源',
       '| 来源 | 说明 |\n| --- | --- |\n| 系统提示 | 角色与硬约束 |\n| 用户消息 | 当前任务 |\n| 历史轮次 | 可摘要或丢弃旧轮 |\n| 检索片段 | RAG 注入的文档块 |', NULL
FROM lesson l WHERE l.slug = 'token-context-window'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TABLE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '稳定提示词通常包含：角色（你是谁）、任务（要完成什么）、约束（不能做什么）、格式（输出长什么样）。缺一项就容易跑偏。', NULL
FROM lesson l WHERE l.slug = 'prompt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '提示词骨架',
       '角色：你是资深 Java 面试官。\n任务：根据候选人简历出 3 道追问。\n约束：不要泄露内部评分标准；问题要可验证。\n格式：用 Markdown 列表，每题含考点标签。', NULL
FROM lesson l WHERE l.slug = 'prompt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '幻觉：看起来通顺但事实错误。跑题：忽略约束去写无关内容。安全：不要把密钥、未授权隐私塞进提示词。工程上用引用约束、输出校验与人工抽检兜底。', NULL
FROM lesson l WHERE l.slug = 'prompt-failure-modes'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- —— 课程 2：RAG 与 Agent 入门 ——
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'rag-agent-basics', 'RAG 与 Agent 入门',
       '检索增强生成、工具调用与最小可用 Agent 回路', 'INTERMEDIATE', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'ai'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'rag-agent-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'RAG', 1
FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'RAG');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Agent', 2
FROM course co
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Agent');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-pipeline', 'RAG 流水线：切分·检索·生成', 1,
       'https://www.promptingguide.ai/techniques/rag',
       '演示内容·基于公开资料概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'RAG'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-pipeline');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rag-quality-knobs', '检索质量旋钮', 2,
       'https://www.promptingguide.ai/techniques/rag',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'RAG'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rag-quality-knobs');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'agent-tool-loop', '工具调用回路', 1,
       'https://platform.openai.com/docs/guides/function-calling',
       '演示内容·基于公开文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Agent'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'agent-tool-loop');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'agent-guardrails', 'Agent 边界与降级', 2,
       'https://platform.openai.com/docs/guides/function-calling',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Agent'
WHERE co.slug = 'rag-agent-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'agent-guardrails');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'RAG：先检索再生成。文档切块 → 向量/关键词检索 → 把命中片段塞进提示词 → 模型基于证据回答。适合私有知识库与需要引用的场景。', NULL
FROM lesson l WHERE l.slug = 'rag-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '最小回路',
       '1. ingest(docs) → chunks + embeddings\n2. retrieve(query) → topK chunks\n3. answer(query, chunks) → 带引用的回复', NULL
FROM lesson l WHERE l.slug = 'rag-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '切块大小、重叠、topK、重排与引用约束都会影响答案。检索差时再好的模型也只能「编」。先评检索命中率，再评生成可读性。', NULL
FROM lesson l WHERE l.slug = 'rag-quality-knobs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Agent = 模型 + 工具 + 循环：模型决定是否调用工具 → 执行 → 把结果喂回模型 → 直到给出最终答案或触达步数上限。', NULL
FROM lesson l WHERE l.slug = 'agent-tool-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, 'CodePath 对照',
       '站内 AI 面试可理解为「受约束的多轮对话」：有题库/模板兜底，而不是放任无限工具调用。', NULL
FROM lesson l WHERE l.slug = 'agent-tool-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '给 Agent 设超时、最大步数、白名单工具与失败降级（回模板/人工）。没有边界的 Agent 很容易又贵又不可控。', NULL
FROM lesson l WHERE l.slug = 'agent-guardrails'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id);

-- —— 标签 / 知识点 ——
INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'llm-prompt-basics' AND t.name IN ('LLM', 'Prompt', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'rag-agent-basics' AND t.name IN ('LLM', 'RAG', 'Agent')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'ai.llm', '大模型基础', 'ai', '能力边界与上下文'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'ai.llm');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'ai.prompt', '提示词工程', 'ai', '结构与失败模式'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'ai.prompt');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'ai.rag', 'RAG', 'ai', '检索增强生成'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'ai.rag');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'ai.agent', 'Agent', 'ai', '工具调用与边界'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'ai.agent');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'ai.llm'
WHERE l.slug IN ('llm-what-and-limits', 'token-context-window')
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'ai.prompt'
WHERE l.slug IN ('prompt-structure', 'prompt-failure-modes')
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'ai.rag'
WHERE l.slug IN ('rag-pipeline', 'rag-quality-knobs')
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'ai.agent'
WHERE l.slug IN ('agent-tool-loop', 'agent-guardrails')
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

UPDATE course
SET updated_at = CURRENT_TIMESTAMP
WHERE slug IN ('llm-prompt-basics', 'rag-agent-basics');
