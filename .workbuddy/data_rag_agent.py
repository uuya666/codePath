# -*- coding: utf-8 -*-
"""RAG 与 Agent 入门：2 章 5 节 -> 8 章 16 节。

复用既有课时：
  rag-pipeline / rag-quality-knobs / chunking-strategy /
  agent-tool-loop / agent-guardrails
代码语言用 text / json / python / markdown。
"""

CHAPTERS = []

CHAPTERS.append({
    'title': '为什么要 RAG',
    'lessons': [
        {
            'slug': 'rag-why',
            'title': '私有知识与时效',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '模型参数里没有你的内部文档、最新工单与校招题解。'
                 'RAG（Retrieval-Augmented Generation）先检索再生成：'
                 '把相关片段塞进提示词，让回答可引用、可更新，而不必每次微调。'),
                ('TABLE', None, 'RAG vs 微调',
                 '| | RAG | 微调 |\n'
                 '| --- | --- | --- |\n'
                 '| 知识更新 | 改索引即可 | 需再训 |\n'
                 '| 可引用 | 易 | 难 |\n'
                 '| 成本 | 检索 + 提示 | 训练与托管 |\n'
                 '| 适合 | 文档问答、规章 | 风格/领域格式 |\n'
                 '\n'
                 '多数业务问答先上 RAG；风格固化再考虑微调。'),
                ('TIP', None, '先问「资料在哪」',
                 '没有可检索语料，RAG 只是多一次空搜。'
                 '落地第一步是文档治理，不是向量库选型辩论。'),
            ],
        },
        {
            'slug': 'rag-pipeline',
            'title': 'RAG 流水线：切分·检索·生成',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '经典流水线：文档切块 → 向量/关键词索引 → 按查询取 topK → '
                 '拼进提示词 → 模型基于证据回答。'
                 '任一步脏，后面都会放大。'),
                ('CODE', 'text', '最小回路',
                 '1. ingest(docs) → chunks + embeddings\n'
                 '2. retrieve(query) → topK chunks\n'
                 '3. answer(query, chunks) → 带引用的回复'),
                ('PARAGRAPH', None, None,
                 '线上还要：权限过滤（用户只能搜到有权文档）、'
                 '空结果降级、引用核对与延迟监控。'),
                ('TIP', None, '先打通再优化',
                 '用十篇文档跑通端到端，再谈混合检索与重排。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '切块与元数据',
    'lessons': [
        {
            'slug': 'chunking-strategy',
            'title': '切块策略：大小、重叠、元数据',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '块太大：检索噪声多、占窗口；块太小：缺上下文。'
                 '按标题/段落切通常优于固定字符硬切。'
                 '重叠（overlap）减轻边界切断；元数据（课 slug、章节、更新时间）用于过滤。'),
                ('TABLE', None, '切块旋钮',
                 '| 旋钮 | 影响 |\n'
                 '| --- | --- |\n'
                 '| 大小 | 语义完整 vs 噪声 |\n'
                 '| 重叠 | 边界连续，索引膨胀 |\n'
                 '| 元数据 | 过滤、引用展示 |\n'
                 '| 去重 | 重复页降低多样性 |\n'),
                ('CODE', 'python', '伪代码：按标题切',
                 'def chunk_markdown(md: str, max_chars: int = 800):\n'
                 '    sections = split_by_heading(md)\n'
                 '    out = []\n'
                 '    for sec in sections:\n'
                 '        for piece in window(sec, max_chars, overlap=80):\n'
                 '            out.append({"text": piece, "heading": sec.title})\n'
                 '    return out'),
                ('TIP', None, '保留来源',
                 '每块带 `source_url` / `lesson_slug`，生成阶段才能写引用。'),
            ],
        },
        {
            'slug': 'rag-ingest-hygiene',
            'title': '入库卫生',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '清洗 HTML、页眉页脚、导航噪声；统一编码；'
                 '敏感文档单独索引与 ACL。'
                 '版本变更要能重建索引或增量更新，避免「删了文档还答得出」。'),
                ('TIP', None, '抽检命中',
                 '定期用标准问句看 topK 是否仍合理，索引漂移很常见。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '检索质量',
    'lessons': [
        {
            'slug': 'rag-quality-knobs',
            'title': '检索质量旋钮',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '质量不只取决于 embedding 模型：查询改写、topK、分数阈值、'
                 '混合检索（向量 + BM25）、重排（rerank）都会改命中。'
                 '先度量「命中率 / 引用正确率」，再拧旋钮。'),
                ('TABLE', None, '常见旋钮',
                 '| 旋钮 | 说明 |\n'
                 '| --- | --- |\n'
                 '| topK | 太大噪声，太小漏召回 |\n'
                 '| 阈值 | 滤低相关，防硬凑 |\n'
                 '| 查询改写 | 口语 → 检索友好 |\n'
                 '| 重排 | 精排模型提升精度 |\n'
                 '| 元数据过滤 | 课/权限/时间 |\n'),
                ('TIP', None, '坏检索不要靠提示词硬扛',
                 '上下文塞了错片段，模型再强也会一本正经胡说。'),
            ],
        },
        {
            'slug': 'rag-hybrid-search',
            'title': '关键词与向量互补',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '专有名词、错误码、课 slug 更吃关键词；'
                 '同义改写、模糊语义更吃向量。'
                 '混合检索（如 Reciprocal Rank Fusion）常比单通道稳。'),
                ('CODE', 'text', '融合直觉',
                 'score = merge(vector_hits, bm25_hits)\n'
                 'keep topK after ACL filter\n'
                 'optional: rerank(query, candidates)'),
                ('TIP', None, '日志里留 hit id',
                 '线上排查「为什么这么答」必须能还原当时注入的块。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '生成与引用',
    'lessons': [
        {
            'slug': 'rag-answer-with-cite',
            'title': '带引用的回答',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '提示词要求：只依据给定片段；标注 [n]；不足则明说。'
                 '服务端校验引用编号是否落在注入集合内，拒绝「幽灵引用」。'),
                ('CODE', 'text', '注入模板',
                 '根据【资料】回答用户问题。\n'
                 '每条事实后标注来源编号，如 [1]。\n'
                 '若资料不足以回答，回复「资料不足」并说明缺什么。\n'
                 '\n'
                 '【资料】\n'
                 '[1] (lesson: rag-pipeline) …\n'
                 '[2] (lesson: chunking-strategy) …\n'
                 '\n'
                 '用户问题：…'),
                ('TIP', None, '引用可点击',
                 '产品上把 [n] 链到课时或文档锚点，信任感会明显上升。'),
            ],
        },
        {
            'slug': 'rag-empty-and-conflict',
            'title': '空结果与冲突资料',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '检索为空：不要硬答；可降级到通识说明并标注「未引用内部资料」。'
                 '片段冲突：展示冲突点或按时间/权威度优先级，禁止悄悄选一边。'),
                ('TIP', None, '空结果也是信号',
                 '空结果率突增可能是索引挂了或查询改写过猛。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': 'Agent 工具回路',
    'lessons': [
        {
            'slug': 'agent-tool-loop',
            'title': '工具调用回路',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'Agent：模型决定是否调用工具 → 执行 → 观察结果 → 再推理，直到给出最终答案或触发停止条件。'
                 '工具是普通函数：查库、搜课、跑计算器；权限与副作用在工具层控制。'),
                ('CODE', 'text', '最小回路',
                 'while steps < max_steps:\n'
                 '  decision = llm(messages, tools)\n'
                 '  if decision.type == "final":\n'
                 '    return decision.answer\n'
                 '  result = run_tool(decision.name, decision.args)  # 鉴权 + 超时\n'
                 '  messages.append(tool_result(result))\n'
                 'return fallback("步骤过多，已停止")'),
                ('PARAGRAPH', None, None,
                 '工具 schema 要写清参数与副作用。'
                 '模型「想」调用不等于允许调用——服务端白名单。'),
                ('TIP', None, '限制步数',
                 '无上限的回路会烧配额并可能循环调用。'),
            ],
        },
        {
            'slug': 'agent-tool-design',
            'title': '怎么设计工具',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '工具宜少而清晰：一个工具一件事。'
                 '返回结构化、截断过长正文，避免把整页 HTML 塞回上下文。'
                 '写操作（删数据、发邮件）要二次确认或禁止由模型直接触发。'),
                ('CODE', 'json', '工具描述片段',
                 '{\n'
                 '  "name": "search_lessons",\n'
                 '  "description": "按关键词搜索已发布课时，只读",\n'
                 '  "parameters": {\n'
                 '    "q": {"type": "string"},\n'
                 '    "limit": {"type": "integer", "maximum": 5}\n'
                 '  }\n'
                 '}'),
                ('TIP', None, '幂等只读优先',
                 '第一版 Agent 只给只读工具，上线风险低一个数量级。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '边界与降级',
    'lessons': [
        {
            'slug': 'agent-guardrails',
            'title': 'Agent 边界与降级',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '边界：允许的工具、最大步数、超时、每用户配额。'
                 '降级：工具失败 → 改用缓存/模板；模型超时 → 返回「稍后重试」；'
                 '检测到注入 → 拒绝执行写操作。'),
                ('TABLE', None, '护栏清单',
                 '| 护栏 | 做法 |\n'
                 '| --- | --- |\n'
                 '| 鉴权 | 工具内校验用户身份与资源 ACL |\n'
                 '| 超时 | 单工具与整回路双超时 |\n'
                 '| 配额 | 按用户/日限制调用 |\n'
                 '| 审计 | 记录工具名、参数摘要、结果码 |\n'
                 '| 人工 | 高风险动作转人工 |\n'),
                ('TIP', None, '模型不是防火墙',
                 '「请在提示词里不要调用危险工具」挡不住对抗输入。'),
            ],
        },
        {
            'slug': 'agent-observability',
            'title': '可观测的回路',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '每次回路留下 trace：模型决策、工具调用、耗时、token。'
                 '没有 trace，线上「胡调工具」无法复盘。'
                 '与评测课衔接：把失败 trace 沉成回归样本。'),
                ('TIP', None, '参数脱敏',
                 '日志里的工具参数可能含 PII，落库前脱敏。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '架构拼装',
    'lessons': [
        {
            'slug': 'rag-plus-agent',
            'title': 'RAG 与 Agent 何时组合',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '纯问答：RAG 足够。需要查实时库存、创建工单、多步计算：再加工具。'
                 '常见拼法：检索作一个工具，或先检索再让模型决定要不要继续调工具。'),
                ('TABLE', None, '选型',
                 '| 需求 | 方案 |\n'
                 '| --- | --- |\n'
                 '| 静态文档问答 | RAG |\n'
                 '| 要算要查 API | Agent + 只读工具 |\n'
                 '| 要写库 | Agent + 人工确认 |\n'
                 '| 强风格领域 | 可再加微调 |\n'),
                ('TIP', None, '复杂度税',
                 '每加一个工具就多一处失败模式。能 RAG 解决别上 Agent。'),
            ],
        },
        {
            'slug': 'rag-agent-checklist',
            'title': '自测清单',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '学完应能：画出 RAG 三步、说明切块与 topK、'
                 '写带引用的提示、描述工具回路与护栏。'),
                ('TABLE', None, '能力清单',
                 '| 能力 | 自测 |\n'
                 '| --- | --- |\n'
                 '| 切块 | 能说出大小/重叠/元数据吗？ |\n'
                 '| 检索 | 知道何时加关键词通道吗？ |\n'
                 '| 引用 | 服务端校验幽灵引用了吗？ |\n'
                 '| 工具 | 有步数与鉴权上限吗？ |\n'
                 '| 降级 | 空检索与超时怎么处理？ |\n'),
                ('TIP', None, '练手',
                 '用本站公开课时摘要建一个迷你索引，问「N+1 是什么」并强制引用。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '面试常问',
    'lessons': [
        {
            'slug': 'rag-interview-qa',
            'title': 'RAG / Agent 面试题',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '常问：RAG 流水线、切块策略、幻觉与检索的关系、'
                 'Agent 与链式提示的区别、如何防止工具被滥用。'),
                ('TABLE', None, '提纲',
                 '| 问题 | 要点 |\n'
                 '| --- | --- |\n'
                 '| 为何 RAG | 私有/时效知识 + 可引用 |\n'
                 '| 坏答案 | 先查检索再怪模型 |\n'
                 '| Agent | 感知-行动循环 + 护栏 |\n'
                 '| 安全 | 鉴权在工具层 |\n'),
                ('TIP', None, '画图加分',
                 '面试白板画出 ingest → retrieve → generate 与 tool loop。'),
            ],
        },
        {
            'slug': 'rag-next-steps',
            'title': '下一门课接什么',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '有了检索与工具，还差评测集、注入防护与降级策略——'
                 '见《大模型评测与安全》。'
                 '提示词基本功见《大模型与提示词入门》。'),
                ('TIP', None, '上线三问',
                 '资料从哪来？答错如何发现？挂了如何降级？'),
            ],
        },
    ],
})

COURSE = {
    'slug': 'rag-agent-basics',
    'name': 'RAG 与 Agent 入门',
    'source_url': 'https://www.promptingguide.ai/techniques/rag',
    'license': '演示内容·基于公开资料概念摘要重写·仅供训练',
    'renames': [
        ('RAG', '为什么要 RAG'),
        ('Agent', 'Agent 工具回路'),
    ],
    'chapters': CHAPTERS,
}
