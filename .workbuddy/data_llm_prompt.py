# -*- coding: utf-8 -*-
"""大模型与提示词入门：2 章 5 节 -> 8 章 16 节。

复用既有课时：
  llm-what-and-limits / token-context-window /
  prompt-structure / prompt-failure-modes / few-shot-and-cot
代码语言用 text / markdown / json。
"""

CHAPTERS = []

CHAPTERS.append({
    'title': '模型能做什么',
    'lessons': [
        {
            'slug': 'llm-what-and-limits',
            'title': '大模型能做什么、不能做什么',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '大模型擅长归纳、改写、草拟、多步推理与格式转换；'
                 '不擅长精确算术、实时事实、未写入上下文的私有知识，以及需要强一致的业务规则。'
                 '把它当「会协作的实习生」：给足上下文、约束输出，关键结论仍需核验。'),
                ('TABLE', None, '能力边界速览',
                 '| 擅长 | 不擅长 |\n'
                 '| --- | --- |\n'
                 '| 摘要、改写、翻译 | 精确算账、库存对账 |\n'
                 '| 草拟代码与测试 | 保证一次编译通过 |\n'
                 '| 按模板填结构化输出 | 未授权访问内部系统 |\n'
                 '| 多轮澄清需求 | 替你做不可逆决策 |\n'
                 '\n'
                 '产品设计上：能自动的自动，该人工确认的别假装「全自动」。'),
                ('CODE', 'text', '坏提示 vs 好提示',
                 '# 坏：直接要答案\n'
                 '这道链表题怎么做？\n'
                 '\n'
                 '# 好：要步骤 + 边界\n'
                 '角色：你是耐心的算法教练。\n'
                 '任务：讲解「反转链表」思路，不要贴完整可交答案。\n'
                 '约束：先复杂度，再画指针变化；指出空链表与单节点。\n'
                 '格式：Markdown，分「思路 / 易错点 / 自测用例」。'),
                ('TIP', None, '练习',
                 '选一道你熟悉的编程题，分别用「直接要答案」和「要步骤+边界」提问，对比输出质量。'),
            ],
        },
        {
            'slug': 'token-context-window',
            'title': 'Token 与上下文窗口',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'Token 是计费与截断的基本单位。上下文窗口有上限：'
                 '系统提示、历史对话、检索片段、工具结果都会占额度。'
                 '超限会被截断或报错——优先压缩历史、只注入相关片段。'),
                ('TABLE', None, '常见占额度来源',
                 '| 来源 | 说明 |\n'
                 '| --- | --- |\n'
                 '| 系统提示 | 角色与硬约束 |\n'
                 '| 用户消息 | 当前任务 |\n'
                 '| 历史轮次 | 可摘要或丢弃旧轮 |\n'
                 '| 检索片段 | RAG 注入的文档块 |\n'
                 '| 工具返回 | Agent 回路里往往最大 |\n'),
                ('PARAGRAPH', None, None,
                 '中文大致「一个汉字 ≈ 1～2 token」，英文单词常拆成多段。'
                 '工程上用 tokenizer 估算，别用字符数瞎猜。'
                 '长文档走 RAG，不要整本塞进提示词。'),
                ('TIP', None, '上下文预算',
                 '给系统提示与用户任务留固定预算，检索 topK 再按剩余额度裁剪。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '提示词骨架',
    'lessons': [
        {
            'slug': 'prompt-structure',
            'title': '提示词结构：角色·任务·约束·格式',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '稳定提示词通常包含四块：角色（你是谁）、任务（要完成什么）、'
                 '约束（不能做什么）、格式（输出长什么样）。缺一项就容易跑偏。'),
                ('CODE', 'text', '提示词骨架',
                 '角色：你是资深 Java 面试官。\n'
                 '任务：根据候选人简历出 3 道追问。\n'
                 '约束：不要泄露内部评分标准；问题要可验证。\n'
                 '格式：用 Markdown 列表，每题含考点标签。'),
                ('PARAGRAPH', None, None,
                 '把可变部分（简历、题干）与固定模板分开；'
                 '模板进版本库，变量由程序注入。'
                 '改模板要回归同一套评测样本。'),
                ('TIP', None, '格式先于文采',
                 '需要程序解析时，优先 JSON Schema / 明确字段，'
                 '再考虑文风。解析失败比「写得美」代价更大。'),
            ],
        },
        {
            'slug': 'prompt-sections-system-user',
            'title': '系统提示与用户消息',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '系统提示放稳定策略：身份、安全红线、输出协议。'
                 '用户消息放当次任务与可变数据。'
                 '把密钥、评分细则塞进系统提示并不能保证保密——模型可能复述。'),
                ('CODE', 'json', '消息角色示例',
                 '[\n'
                 '  {"role": "system", "content": "你是 CodePath 学习助手。只依据给定资料作答；资料不足就说明不足。"},\n'
                 '  {"role": "user", "content": "根据下列课时摘要，列出 3 个易错点：\\n... "}\n'
                 ']'),
                ('TIP', None, '少改系统提示',
                 '系统提示变更影响面大。日常调优先改用户侧模板与检索，'
                 '系统侧变更要走评审与评测。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '少样本与推理',
    'lessons': [
        {
            'slug': 'few-shot-and-cot',
            'title': '少样本与思维链',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '少样本（few-shot）用 1～3 个输入输出例子锚定格式与风格。'
                 '思维链（chain-of-thought）让模型先写推理再给结论，适合多步题；'
                 '对要隐藏过程的场景，可用「内部草稿 + 对外只给结论」两段式。'),
                ('CODE', 'text', '少样本锚定格式',
                 '示例 1\n'
                 '输入：把「用户登录失败」写成一句用户可见提示\n'
                 '输出：{"level":"warn","message":"账号或密码不正确，请重试"}\n'
                 '\n'
                 '示例 2\n'
                 '输入：把「库存不足」写成一句用户可见提示\n'
                 '输出：{"level":"error","message":"库存不足，请稍后再试"}\n'
                 '\n'
                 '现在处理：\n'
                 '输入：把「支付超时」写成一句用户可见提示\n'
                 '输出：'),
                ('PARAGRAPH', None, None,
                 '例子要覆盖边界：空输入、超长、敏感词。'
                 '例子互相矛盾时，模型会随机偏向——比没例子更糟。'),
                ('TIP', None, '别堆太多例子',
                 '超过三五个收益常递减，还占上下文。'
                 '把规则写清 + 两三个高质量例子通常更稳。'),
            ],
        },
        {
            'slug': 'prompt-iteration',
            'title': '怎么迭代提示词',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '一次只改一个变量：温度、例子、约束句、输出 schema。'
                 '用固定评测集对比，不要靠「感觉更好」。'
                 '把失败样本沉淀成回归用例。'),
                ('TABLE', None, '迭代清单',
                 '| 步骤 | 动作 |\n'
                 '| --- | --- |\n'
                 '| 复现 | 固定模型与参数重跑失败例 |\n'
                 '| 归因 | 缺约束 / 缺例子 / 上下文噪声 |\n'
                 '| 最小改动 | 只改一处再测 |\n'
                 '| 入库 | 通过则进模板版本；失败进评测集 |\n'),
                ('TIP', None, '提示词也要 Code Review',
                 '把模板当代码：PR 说明、评测截图、回滚版本号。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '失败模式',
    'lessons': [
        {
            'slug': 'prompt-failure-modes',
            'title': '幻觉、跑题与安全边界',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '幻觉：通顺但事实错误。跑题：忽略约束写无关内容。'
                 '安全：不要把密钥、未授权隐私塞进提示词。'
                 '工程上用引用约束、输出校验与人工抽检兜底。'),
                ('TABLE', None, '失败与对策',
                 '| 现象 | 对策 |\n'
                 '| --- | --- |\n'
                 '| 编造 API / 法条 | 强制引用给定资料，否则「资料不足」 |\n'
                 '| 忽略格式 | JSON Schema + 解析重试 |\n'
                 '| 泄露系统提示 | 最小化系统内容；对外脱敏 |\n'
                 '| 越权操作 | 工具层鉴权，不靠模型自觉 |\n'),
                ('TIP', None, '关键路径要人工',
                 '涉及钱、权限、对外发布的内容，模型输出只能是草稿。'),
            ],
        },
        {
            'slug': 'prompt-grounding',
            'title': '依据资料作答',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '要求模型「只依据下列片段」，并输出引用编号。'
                 '片段互相冲突时，明确优先级或承认冲突。'
                 '这是 RAG 课的前奏，也是单轮提示里最有效的降幻觉手段。'),
                ('CODE', 'text', '带引用约束',
                 '只使用【资料】中的句子回答。\n'
                 '每条结论末尾标注 [1][2]。\n'
                 '资料不足时回复：资料不足，并列出还缺什么。\n'
                 '\n'
                 '【资料】\n'
                 '[1] …\n'
                 '[2] …'),
                ('TIP', None, '核对引用',
                 '抽检：引用编号是否存在、结论是否被原文支持。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '结构化输出',
    'lessons': [
        {
            'slug': 'prompt-json-schema',
            'title': '要 JSON 而不是散文',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '程序消费模型输出时，约定字段名、类型与枚举。'
                 '提示词里给 schema 示例；服务端用解析器校验，失败则有限次重试或降级模板。'),
                ('CODE', 'json', '期望输出示例',
                 '{\n'
                 '  "difficulty": "EASY",\n'
                 '  "tags": ["array", "two-pointers"],\n'
                 '  "hint": "先排序再双指针",\n'
                 '  "confidence": 0.7\n'
                 '}'),
                ('TIP', None, '拒绝 markdown 代码围栏干扰',
                 '若模型爱包 ```json，解析前先剥离围栏，或在约束里写「只输出纯 JSON」。'),
            ],
        },
        {
            'slug': 'prompt-validation',
            'title': '输出校验与重试',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '校验：必填字段、枚举范围、长度上限、禁止 HTML。'
                 '失败时把错误信息喂回模型再生成一次，设最大重试次数。'
                 '仍失败则走模板或人工队列，不要死循环调模型。'),
                ('CODE', 'text', '伪代码',
                 'for attempt in 1..3:\n'
                 '  raw = call_llm(prompt)\n'
                 '  ok, err = validate(raw, schema)\n'
                 '  if ok: return raw\n'
                 '  prompt = prompt + "\\n上次输出不合法：" + err\n'
                 'return fallback_template()'),
                ('TIP', None, '记录失败率',
                 '按模板版本统计解析失败率，突然升高说明上游模型或提示被改坏了。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '温度与参数',
    'lessons': [
        {
            'slug': 'llm-sampling-params',
            'title': '温度、top_p 与次数',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '温度低更稳、适合抽取与分类；温度高更散、适合头脑风暴。'
                 '`top_p` 与温度不要同时猛拧。'
                 '`n`/`best_of` 会倍增费用，只在值得挑一条时用。'),
                ('TABLE', None, '场景建议',
                 '| 场景 | 温度倾向 |\n'
                 '| --- | --- |\n'
                 '| JSON 抽取 / 分类 | 偏低 |\n'
                 '| 代码补全（要可编译） | 偏低 |\n'
                 '| 文案多种风格 | 中高 |\n'
                 '| 评测回归 | 固定种子或温度 0 |\n'),
                ('TIP', None, '评测固定参数',
                 '对比提示词版本时锁定模型与采样参数，否则分不清是提示还是运气。'),
            ],
        },
        {
            'slug': 'llm-cost-latency',
            'title': '成本与延迟意识',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '费用 ≈ 输入 token + 输出 token；延迟与模型档位、上下文长度相关。'
                 '能缓存的系统提示缓存；能短答的限制 max tokens；'
                 '能本地规则解决的不要调模型。'),
                ('TIP', None, '先量后优化',
                 '打点：每次调用的 token、耗时、解析成败。'
                 '没有数据就谈「换更强模型」是烧钱。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '产品里怎么用',
    'lessons': [
        {
            'slug': 'prompt-product-patterns',
            'title': '常见产品形态',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '学习站里常见：解题提示、简历改写、集训营方案、课时问答。'
                 '共性：有明确输入、有可校验输出、有降级路径。'
                 '没有验收标准的「智能对话框」很难迭代。'),
                ('TABLE', None, '模式对照',
                 '| 形态 | 关键点 |\n'
                 '| --- | --- |\n'
                 '| 提示 / 讲解 | 不直接给完整可交答案（按产品政策） |\n'
                 '| 结构化抽取 | Schema + 校验 |\n'
                 '| 多轮助手 | 上下文压缩与工具权限 |\n'
                 '| 批处理 | 配额、重试、死信 |\n'),
                ('TIP', None, '写清「不允许」',
                 '产品提示词要写禁止项：泄露密钥、伪造引用、辱骂等，'
                 '与内容审核策略对齐。'),
            ],
        },
        {
            'slug': 'prompt-checklist',
            'title': '自测清单',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '学完应能：写带四段结构的模板、估算上下文占用、'
                 '用少样本锚定格式、对 JSON 做校验重试，并说清幻觉对策。'),
                ('TABLE', None, '能力清单',
                 '| 能力 | 自测 |\n'
                 '| --- | --- |\n'
                 '| 边界 | 能举出模型不该独立决策的场景吗？ |\n'
                 '| 结构 | 角色任务约束格式写全了吗？ |\n'
                 '| 少样本 | 例子是否互相一致？ |\n'
                 '| 校验 | 解析失败有重试与降级吗？ |\n'
                 '| 评测 | 有固定样本集吗？ |\n'),
                ('TIP', None, '练手',
                 '把本站「简历体检」规则写成提示词骨架，再改成可解析 JSON。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '面试常问',
    'lessons': [
        {
            'slug': 'prompt-interview-qa',
            'title': '提示词相关面试题',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '面试常问：什么是 token、如何降幻觉、few-shot 何时有效、'
                 '系统提示与用户消息如何分工、如何评测提示词改动。'),
                ('TABLE', None, '提纲',
                 '| 问题 | 要点 |\n'
                 '| --- | --- |\n'
                 '| 幻觉 |  grounding、引用、人工 |\n'
                 '| 上下文满 | 摘要、RAG、裁剪 |\n'
                 '| 温度 | 稳 vs 散的取舍 |\n'
                 '| 评测 | 固定集 + 回归 |\n'),
                ('TIP', None, '用项目说话',
                 '准备一个「提示词改一版、解析失败率下降」的数据故事。'),
            ],
        },
        {
            'slug': 'prompt-next-steps',
            'title': '下一门课接什么',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '提示词解决「怎么问」；私有知识与工具调用看《RAG 与 Agent 入门》；'
                 '线上质量与注入防护看《大模型评测与安全》。'
                 '三条线合在一起才是可上线的 AI 功能。'),
                ('TIP', None, '别停在聊天框',
                 '会聊天不等于会交付。目标是可观测、可评测、可降级的功能。'),
            ],
        },
    ],
})

COURSE = {
    'slug': 'llm-prompt-basics',
    'name': '大模型与提示词入门',
    'source_url': 'https://platform.openai.com/docs/guides/prompt-engineering',
    'license': '演示内容·基于公开文档概念摘要重写·仅供训练',
    'renames': [
        ('模型基础', '模型能做什么'),
        ('提示词实践', '提示词骨架'),
    ],
    'chapters': CHAPTERS,
}
