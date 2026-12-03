-- 大模型与提示词入门 课时大纲补全：8 章 16 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '模型能做什么'
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '模型基础';

UPDATE chapter SET title = '提示词骨架'
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '提示词实践';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '模型能做什么', 1 FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '模型能做什么');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '模型能做什么' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '提示词骨架', 2 FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '提示词骨架');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '提示词骨架' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '少样本与推理', 3 FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '少样本与推理');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '少样本与推理' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '失败模式', 4 FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '失败模式');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '失败模式' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '结构化输出', 5 FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '结构化输出');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '结构化输出' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '温度与参数', 6 FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '温度与参数');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '温度与参数' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '产品里怎么用', 7 FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '产品里怎么用');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '产品里怎么用' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '面试常问', 8 FROM course co
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '面试常问');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND title = '面试常问' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'llm-what-and-limits', '大模型能做什么、不能做什么', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模型能做什么'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'llm-what-and-limits');
UPDATE lesson SET title = '大模型能做什么、不能做什么', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '模型能做什么')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'llm-what-and-limits';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'token-context-window', 'Token 与上下文窗口', 2,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模型能做什么'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'token-context-window');
UPDATE lesson SET title = 'Token 与上下文窗口', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '模型能做什么')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'token-context-window';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-structure', '提示词结构：角色·任务·约束·格式', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '提示词骨架'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-structure');
UPDATE lesson SET title = '提示词结构：角色·任务·约束·格式', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '提示词骨架')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-structure';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-sections-system-user', '系统提示与用户消息', 2,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '提示词骨架'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-sections-system-user');
UPDATE lesson SET title = '系统提示与用户消息', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '提示词骨架')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-sections-system-user';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'few-shot-and-cot', '少样本与思维链', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '少样本与推理'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'few-shot-and-cot');
UPDATE lesson SET title = '少样本与思维链', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '少样本与推理')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'few-shot-and-cot';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-iteration', '怎么迭代提示词', 2,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '少样本与推理'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-iteration');
UPDATE lesson SET title = '怎么迭代提示词', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '少样本与推理')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-iteration';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-failure-modes', '幻觉、跑题与安全边界', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '失败模式'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-failure-modes');
UPDATE lesson SET title = '幻觉、跑题与安全边界', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '失败模式')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-failure-modes';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-grounding', '依据资料作答', 2,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '失败模式'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-grounding');
UPDATE lesson SET title = '依据资料作答', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '失败模式')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-grounding';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-json-schema', '要 JSON 而不是散文', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '结构化输出'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-json-schema');
UPDATE lesson SET title = '要 JSON 而不是散文', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '结构化输出')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-json-schema';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-validation', '输出校验与重试', 2,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '结构化输出'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-validation');
UPDATE lesson SET title = '输出校验与重试', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '结构化输出')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-validation';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'llm-sampling-params', '温度、top_p 与次数', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '温度与参数'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'llm-sampling-params');
UPDATE lesson SET title = '温度、top_p 与次数', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '温度与参数')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'llm-sampling-params';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'llm-cost-latency', '成本与延迟意识', 2,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '温度与参数'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'llm-cost-latency');
UPDATE lesson SET title = '成本与延迟意识', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '温度与参数')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'llm-cost-latency';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-product-patterns', '常见产品形态', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '产品里怎么用'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-product-patterns');
UPDATE lesson SET title = '常见产品形态', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '产品里怎么用')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-product-patterns';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-checklist', '自测清单', 2,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '产品里怎么用'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-checklist');
UPDATE lesson SET title = '自测清单', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '产品里怎么用')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-checklist';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-interview-qa', '提示词相关面试题', 1,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '面试常问'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-interview-qa');
UPDATE lesson SET title = '提示词相关面试题', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '面试常问')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-interview-qa';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'prompt-next-steps', '下一门课接什么', 2,
       'https://platform.openai.com/docs/guides/prompt-engineering', '演示内容·基于公开文档概念摘要重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '面试常问'
WHERE co.slug = 'llm-prompt-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'prompt-next-steps');
UPDATE lesson SET title = '下一门课接什么', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '面试常问')
WHERE course_id = (SELECT id FROM course WHERE slug = 'llm-prompt-basics') AND slug = 'prompt-next-steps';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '大模型擅长归纳、改写、草拟、多步推理与格式转换；不擅长精确算术、实时事实、未写入上下文的私有知识，以及需要强一致的业务规则。把它当「会协作的实习生」：给足上下文、约束输出，关键结论仍需核验。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-what-and-limits'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '大模型擅长归纳、改写、草拟、多步推理与格式转换；不擅长精确算术、实时事实、未写入上下文的私有知识，以及需要强一致的业务规则。把它当「会协作的实习生」：给足上下文、约束输出，关键结论仍需核验。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-what-and-limits') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '能力边界速览',
       '| 擅长 | 不擅长 |
| --- | --- |
| 摘要、改写、翻译 | 精确算账、库存对账 |
| 草拟代码与测试 | 保证一次编译通过 |
| 按模板填结构化输出 | 未授权访问内部系统 |
| 多轮澄清需求 | 替你做不可逆决策 |

产品设计上：能自动的自动，该人工确认的别假装「全自动」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-what-and-limits'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '能力边界速览', body_md = '| 擅长 | 不擅长 |
| --- | --- |
| 摘要、改写、翻译 | 精确算账、库存对账 |
| 草拟代码与测试 | 保证一次编译通过 |
| 按模板填结构化输出 | 未授权访问内部系统 |
| 多轮澄清需求 | 替你做不可逆决策 |

产品设计上：能自动的自动，该人工确认的别假装「全自动」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-what-and-limits') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'text', '坏提示 vs 好提示',
       '# 坏：直接要答案
这道链表题怎么做？

# 好：要步骤 + 边界
角色：你是耐心的算法教练。
任务：讲解「反转链表」思路，不要贴完整可交答案。
约束：先复杂度，再画指针变化；指出空链表与单节点。
格式：Markdown，分「思路 / 易错点 / 自测用例」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-what-and-limits'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '坏提示 vs 好提示', body_md = '# 坏：直接要答案
这道链表题怎么做？

# 好：要步骤 + 边界
角色：你是耐心的算法教练。
任务：讲解「反转链表」思路，不要贴完整可交答案。
约束：先复杂度，再画指针变化；指出空链表与单节点。
格式：Markdown，分「思路 / 易错点 / 自测用例」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-what-and-limits') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '练习',
       '选一道你熟悉的编程题，分别用「直接要答案」和「要步骤+边界」提问，对比输出质量。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-what-and-limits'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '练习', body_md = '选一道你熟悉的编程题，分别用「直接要答案」和「要步骤+边界」提问，对比输出质量。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-what-and-limits') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-what-and-limits') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Token 是计费与截断的基本单位。上下文窗口有上限：系统提示、历史对话、检索片段、工具结果都会占额度。超限会被截断或报错——优先压缩历史、只注入相关片段。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'token-context-window'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Token 是计费与截断的基本单位。上下文窗口有上限：系统提示、历史对话、检索片段、工具结果都会占额度。超限会被截断或报错——优先压缩历史、只注入相关片段。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'token-context-window') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常见占额度来源',
       '| 来源 | 说明 |
| --- | --- |
| 系统提示 | 角色与硬约束 |
| 用户消息 | 当前任务 |
| 历史轮次 | 可摘要或丢弃旧轮 |
| 检索片段 | RAG 注入的文档块 |
| 工具返回 | Agent 回路里往往最大 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'token-context-window'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见占额度来源', body_md = '| 来源 | 说明 |
| --- | --- |
| 系统提示 | 角色与硬约束 |
| 用户消息 | 当前任务 |
| 历史轮次 | 可摘要或丢弃旧轮 |
| 检索片段 | RAG 注入的文档块 |
| 工具返回 | Agent 回路里往往最大 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'token-context-window') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '中文大致「一个汉字 ≈ 1～2 token」，英文单词常拆成多段。工程上用 tokenizer 估算，别用字符数瞎猜。长文档走 RAG，不要整本塞进提示词。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'token-context-window'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '中文大致「一个汉字 ≈ 1～2 token」，英文单词常拆成多段。工程上用 tokenizer 估算，别用字符数瞎猜。长文档走 RAG，不要整本塞进提示词。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'token-context-window') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '上下文预算',
       '给系统提示与用户任务留固定预算，检索 topK 再按剩余额度裁剪。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'token-context-window'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '上下文预算', body_md = '给系统提示与用户任务留固定预算，检索 topK 再按剩余额度裁剪。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'token-context-window') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'token-context-window') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '稳定提示词通常包含四块：角色（你是谁）、任务（要完成什么）、约束（不能做什么）、格式（输出长什么样）。缺一项就容易跑偏。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '稳定提示词通常包含四块：角色（你是谁）、任务（要完成什么）、约束（不能做什么）、格式（输出长什么样）。缺一项就容易跑偏。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-structure') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '提示词骨架',
       '角色：你是资深 Java 面试官。
任务：根据候选人简历出 3 道追问。
约束：不要泄露内部评分标准；问题要可验证。
格式：用 Markdown 列表，每题含考点标签。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '提示词骨架', body_md = '角色：你是资深 Java 面试官。
任务：根据候选人简历出 3 道追问。
约束：不要泄露内部评分标准；问题要可验证。
格式：用 Markdown 列表，每题含考点标签。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-structure') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '把可变部分（简历、题干）与固定模板分开；模板进版本库，变量由程序注入。改模板要回归同一套评测样本。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '把可变部分（简历、题干）与固定模板分开；模板进版本库，变量由程序注入。改模板要回归同一套评测样本。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-structure') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '格式先于文采',
       '需要程序解析时，优先 JSON Schema / 明确字段，再考虑文风。解析失败比「写得美」代价更大。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '格式先于文采', body_md = '需要程序解析时，优先 JSON Schema / 明确字段，再考虑文风。解析失败比「写得美」代价更大。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-structure') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-structure') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '系统提示放稳定策略：身份、安全红线、输出协议。用户消息放当次任务与可变数据。把密钥、评分细则塞进系统提示并不能保证保密——模型可能复述。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-sections-system-user'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '系统提示放稳定策略：身份、安全红线、输出协议。用户消息放当次任务与可变数据。把密钥、评分细则塞进系统提示并不能保证保密——模型可能复述。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-sections-system-user') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'json', '消息角色示例',
       '[
  {"role": "system", "content": "你是 CodePath 学习助手。只依据给定资料作答；资料不足就说明不足。"},
  {"role": "user", "content": "根据下列课时摘要，列出 3 个易错点：\n... "}
]', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-sections-system-user'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '消息角色示例', body_md = '[
  {"role": "system", "content": "你是 CodePath 学习助手。只依据给定资料作答；资料不足就说明不足。"},
  {"role": "user", "content": "根据下列课时摘要，列出 3 个易错点：\n... "}
]'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-sections-system-user') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '少改系统提示',
       '系统提示变更影响面大。日常调优先改用户侧模板与检索，系统侧变更要走评审与评测。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-sections-system-user'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '少改系统提示', body_md = '系统提示变更影响面大。日常调优先改用户侧模板与检索，系统侧变更要走评审与评测。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-sections-system-user') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-sections-system-user') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '少样本（few-shot）用 1～3 个输入输出例子锚定格式与风格。思维链（chain-of-thought）让模型先写推理再给结论，适合多步题；对要隐藏过程的场景，可用「内部草稿 + 对外只给结论」两段式。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'few-shot-and-cot'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '少样本（few-shot）用 1～3 个输入输出例子锚定格式与风格。思维链（chain-of-thought）让模型先写推理再给结论，适合多步题；对要隐藏过程的场景，可用「内部草稿 + 对外只给结论」两段式。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'few-shot-and-cot') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '少样本锚定格式',
       '示例 1
输入：把「用户登录失败」写成一句用户可见提示
输出：{"level":"warn","message":"账号或密码不正确，请重试"}

示例 2
输入：把「库存不足」写成一句用户可见提示
输出：{"level":"error","message":"库存不足，请稍后再试"}

现在处理：
输入：把「支付超时」写成一句用户可见提示
输出：', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'few-shot-and-cot'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '少样本锚定格式', body_md = '示例 1
输入：把「用户登录失败」写成一句用户可见提示
输出：{"level":"warn","message":"账号或密码不正确，请重试"}

示例 2
输入：把「库存不足」写成一句用户可见提示
输出：{"level":"error","message":"库存不足，请稍后再试"}

现在处理：
输入：把「支付超时」写成一句用户可见提示
输出：'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'few-shot-and-cot') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '例子要覆盖边界：空输入、超长、敏感词。例子互相矛盾时，模型会随机偏向——比没例子更糟。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'few-shot-and-cot'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '例子要覆盖边界：空输入、超长、敏感词。例子互相矛盾时，模型会随机偏向——比没例子更糟。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'few-shot-and-cot') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '别堆太多例子',
       '超过三五个收益常递减，还占上下文。把规则写清 + 两三个高质量例子通常更稳。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'few-shot-and-cot'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别堆太多例子', body_md = '超过三五个收益常递减，还占上下文。把规则写清 + 两三个高质量例子通常更稳。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'few-shot-and-cot') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'few-shot-and-cot') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '一次只改一个变量：温度、例子、约束句、输出 schema。用固定评测集对比，不要靠「感觉更好」。把失败样本沉淀成回归用例。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-iteration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '一次只改一个变量：温度、例子、约束句、输出 schema。用固定评测集对比，不要靠「感觉更好」。把失败样本沉淀成回归用例。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-iteration') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '迭代清单',
       '| 步骤 | 动作 |
| --- | --- |
| 复现 | 固定模型与参数重跑失败例 |
| 归因 | 缺约束 / 缺例子 / 上下文噪声 |
| 最小改动 | 只改一处再测 |
| 入库 | 通过则进模板版本；失败进评测集 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-iteration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '迭代清单', body_md = '| 步骤 | 动作 |
| --- | --- |
| 复现 | 固定模型与参数重跑失败例 |
| 归因 | 缺约束 / 缺例子 / 上下文噪声 |
| 最小改动 | 只改一处再测 |
| 入库 | 通过则进模板版本；失败进评测集 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-iteration') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '提示词也要 Code Review',
       '把模板当代码：PR 说明、评测截图、回滚版本号。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-iteration'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '提示词也要 Code Review', body_md = '把模板当代码：PR 说明、评测截图、回滚版本号。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-iteration') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-iteration') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '幻觉：通顺但事实错误。跑题：忽略约束写无关内容。安全：不要把密钥、未授权隐私塞进提示词。工程上用引用约束、输出校验与人工抽检兜底。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-failure-modes'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '幻觉：通顺但事实错误。跑题：忽略约束写无关内容。安全：不要把密钥、未授权隐私塞进提示词。工程上用引用约束、输出校验与人工抽检兜底。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-failure-modes') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '失败与对策',
       '| 现象 | 对策 |
| --- | --- |
| 编造 API / 法条 | 强制引用给定资料，否则「资料不足」 |
| 忽略格式 | JSON Schema + 解析重试 |
| 泄露系统提示 | 最小化系统内容；对外脱敏 |
| 越权操作 | 工具层鉴权，不靠模型自觉 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-failure-modes'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '失败与对策', body_md = '| 现象 | 对策 |
| --- | --- |
| 编造 API / 法条 | 强制引用给定资料，否则「资料不足」 |
| 忽略格式 | JSON Schema + 解析重试 |
| 泄露系统提示 | 最小化系统内容；对外脱敏 |
| 越权操作 | 工具层鉴权，不靠模型自觉 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-failure-modes') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '关键路径要人工',
       '涉及钱、权限、对外发布的内容，模型输出只能是草稿。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-failure-modes'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '关键路径要人工', body_md = '涉及钱、权限、对外发布的内容，模型输出只能是草稿。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-failure-modes') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-failure-modes') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '要求模型「只依据下列片段」，并输出引用编号。片段互相冲突时，明确优先级或承认冲突。这是 RAG 课的前奏，也是单轮提示里最有效的降幻觉手段。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-grounding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '要求模型「只依据下列片段」，并输出引用编号。片段互相冲突时，明确优先级或承认冲突。这是 RAG 课的前奏，也是单轮提示里最有效的降幻觉手段。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-grounding') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '带引用约束',
       '只使用【资料】中的句子回答。
每条结论末尾标注 [1][2]。
资料不足时回复：资料不足，并列出还缺什么。

【资料】
[1] …
[2] …', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-grounding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '带引用约束', body_md = '只使用【资料】中的句子回答。
每条结论末尾标注 [1][2]。
资料不足时回复：资料不足，并列出还缺什么。

【资料】
[1] …
[2] …'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-grounding') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '核对引用',
       '抽检：引用编号是否存在、结论是否被原文支持。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-grounding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '核对引用', body_md = '抽检：引用编号是否存在、结论是否被原文支持。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-grounding') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-grounding') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '程序消费模型输出时，约定字段名、类型与枚举。提示词里给 schema 示例；服务端用解析器校验，失败则有限次重试或降级模板。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-json-schema'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '程序消费模型输出时，约定字段名、类型与枚举。提示词里给 schema 示例；服务端用解析器校验，失败则有限次重试或降级模板。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-json-schema') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'json', '期望输出示例',
       '{
  "difficulty": "EASY",
  "tags": ["array", "two-pointers"],
  "hint": "先排序再双指针",
  "confidence": 0.7
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-json-schema'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '期望输出示例', body_md = '{
  "difficulty": "EASY",
  "tags": ["array", "two-pointers"],
  "hint": "先排序再双指针",
  "confidence": 0.7
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-json-schema') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '拒绝 markdown 代码围栏干扰',
       '若模型爱包 ```json，解析前先剥离围栏，或在约束里写「只输出纯 JSON」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-json-schema'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '拒绝 markdown 代码围栏干扰', body_md = '若模型爱包 ```json，解析前先剥离围栏，或在约束里写「只输出纯 JSON」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-json-schema') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-json-schema') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '校验：必填字段、枚举范围、长度上限、禁止 HTML。失败时把错误信息喂回模型再生成一次，设最大重试次数。仍失败则走模板或人工队列，不要死循环调模型。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-validation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '校验：必填字段、枚举范围、长度上限、禁止 HTML。失败时把错误信息喂回模型再生成一次，设最大重试次数。仍失败则走模板或人工队列，不要死循环调模型。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-validation') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '伪代码',
       'for attempt in 1..3:
  raw = call_llm(prompt)
  ok, err = validate(raw, schema)
  if ok: return raw
  prompt = prompt + "\n上次输出不合法：" + err
return fallback_template()', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-validation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '伪代码', body_md = 'for attempt in 1..3:
  raw = call_llm(prompt)
  ok, err = validate(raw, schema)
  if ok: return raw
  prompt = prompt + "\n上次输出不合法：" + err
return fallback_template()'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-validation') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '记录失败率',
       '按模板版本统计解析失败率，突然升高说明上游模型或提示被改坏了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-validation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '记录失败率', body_md = '按模板版本统计解析失败率，突然升高说明上游模型或提示被改坏了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-validation') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-validation') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '温度低更稳、适合抽取与分类；温度高更散、适合头脑风暴。`top_p` 与温度不要同时猛拧。`n`/`best_of` 会倍增费用，只在值得挑一条时用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-sampling-params'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '温度低更稳、适合抽取与分类；温度高更散、适合头脑风暴。`top_p` 与温度不要同时猛拧。`n`/`best_of` 会倍增费用，只在值得挑一条时用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-sampling-params') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '场景建议',
       '| 场景 | 温度倾向 |
| --- | --- |
| JSON 抽取 / 分类 | 偏低 |
| 代码补全（要可编译） | 偏低 |
| 文案多种风格 | 中高 |
| 评测回归 | 固定种子或温度 0 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-sampling-params'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '场景建议', body_md = '| 场景 | 温度倾向 |
| --- | --- |
| JSON 抽取 / 分类 | 偏低 |
| 代码补全（要可编译） | 偏低 |
| 文案多种风格 | 中高 |
| 评测回归 | 固定种子或温度 0 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-sampling-params') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '评测固定参数',
       '对比提示词版本时锁定模型与采样参数，否则分不清是提示还是运气。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-sampling-params'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '评测固定参数', body_md = '对比提示词版本时锁定模型与采样参数，否则分不清是提示还是运气。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-sampling-params') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-sampling-params') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '费用 ≈ 输入 token + 输出 token；延迟与模型档位、上下文长度相关。能缓存的系统提示缓存；能短答的限制 max tokens；能本地规则解决的不要调模型。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-cost-latency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '费用 ≈ 输入 token + 输出 token；延迟与模型档位、上下文长度相关。能缓存的系统提示缓存；能短答的限制 max tokens；能本地规则解决的不要调模型。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-cost-latency') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '先量后优化',
       '打点：每次调用的 token、耗时、解析成败。没有数据就谈「换更强模型」是烧钱。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-cost-latency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先量后优化', body_md = '打点：每次调用的 token、耗时、解析成败。没有数据就谈「换更强模型」是烧钱。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-cost-latency') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'llm-cost-latency') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '学习站里常见：解题提示、简历改写、集训营方案、课时问答。共性：有明确输入、有可校验输出、有降级路径。没有验收标准的「智能对话框」很难迭代。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-product-patterns'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '学习站里常见：解题提示、简历改写、集训营方案、课时问答。共性：有明确输入、有可校验输出、有降级路径。没有验收标准的「智能对话框」很难迭代。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-product-patterns') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '模式对照',
       '| 形态 | 关键点 |
| --- | --- |
| 提示 / 讲解 | 不直接给完整可交答案（按产品政策） |
| 结构化抽取 | Schema + 校验 |
| 多轮助手 | 上下文压缩与工具权限 |
| 批处理 | 配额、重试、死信 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-product-patterns'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '模式对照', body_md = '| 形态 | 关键点 |
| --- | --- |
| 提示 / 讲解 | 不直接给完整可交答案（按产品政策） |
| 结构化抽取 | Schema + 校验 |
| 多轮助手 | 上下文压缩与工具权限 |
| 批处理 | 配额、重试、死信 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-product-patterns') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '写清「不允许」',
       '产品提示词要写禁止项：泄露密钥、伪造引用、辱骂等，与内容审核策略对齐。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-product-patterns'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '写清「不允许」', body_md = '产品提示词要写禁止项：泄露密钥、伪造引用、辱骂等，与内容审核策略对齐。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-product-patterns') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-product-patterns') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '学完应能：写带四段结构的模板、估算上下文占用、用少样本锚定格式、对 JSON 做校验重试，并说清幻觉对策。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '学完应能：写带四段结构的模板、估算上下文占用、用少样本锚定格式、对 JSON 做校验重试，并说清幻觉对策。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '能力清单',
       '| 能力 | 自测 |
| --- | --- |
| 边界 | 能举出模型不该独立决策的场景吗？ |
| 结构 | 角色任务约束格式写全了吗？ |
| 少样本 | 例子是否互相一致？ |
| 校验 | 解析失败有重试与降级吗？ |
| 评测 | 有固定样本集吗？ |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '能力清单', body_md = '| 能力 | 自测 |
| --- | --- |
| 边界 | 能举出模型不该独立决策的场景吗？ |
| 结构 | 角色任务约束格式写全了吗？ |
| 少样本 | 例子是否互相一致？ |
| 校验 | 解析失败有重试与降级吗？ |
| 评测 | 有固定样本集吗？ |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-checklist') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '练手',
       '把本站「简历体检」规则写成提示词骨架，再改成可解析 JSON。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '练手', body_md = '把本站「简历体检」规则写成提示词骨架，再改成可解析 JSON。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-checklist') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-checklist') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '面试常问：什么是 token、如何降幻觉、few-shot 何时有效、系统提示与用户消息如何分工、如何评测提示词改动。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '面试常问：什么是 token、如何降幻觉、few-shot 何时有效、系统提示与用户消息如何分工、如何评测提示词改动。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 问题 | 要点 |
| --- | --- |
| 幻觉 |  grounding、引用、人工 |
| 上下文满 | 摘要、RAG、裁剪 |
| 温度 | 稳 vs 散的取舍 |
| 评测 | 固定集 + 回归 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 问题 | 要点 |
| --- | --- |
| 幻觉 |  grounding、引用、人工 |
| 上下文满 | 摘要、RAG、裁剪 |
| 温度 | 稳 vs 散的取舍 |
| 评测 | 固定集 + 回归 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-interview-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '用项目说话',
       '准备一个「提示词改一版、解析失败率下降」的数据故事。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用项目说话', body_md = '准备一个「提示词改一版、解析失败率下降」的数据故事。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-interview-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-interview-qa') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '提示词解决「怎么问」；私有知识与工具调用看《RAG 与 Agent 入门》；线上质量与注入防护看《大模型评测与安全》。三条线合在一起才是可上线的 AI 功能。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-next-steps'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '提示词解决「怎么问」；私有知识与工具调用看《RAG 与 Agent 入门》；线上质量与注入防护看《大模型评测与安全》。三条线合在一起才是可上线的 AI 功能。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-next-steps') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '别停在聊天框',
       '会聊天不等于会交付。目标是可观测、可评测、可降级的功能。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-next-steps'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别停在聊天框', body_md = '会聊天不等于会交付。目标是可观测、可评测、可降级的功能。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-next-steps') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'llm-prompt-basics' AND l.slug = 'prompt-next-steps') AND sort_order > 2;

