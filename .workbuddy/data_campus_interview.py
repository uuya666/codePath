# -*- coding: utf-8 -*-
"""校招面试流程复盘（加深版）：对齐《Java 大厂面试专题》「面试准备」篇。

复用：interview-flow-anonymous / star-project-story
8 章 × 3 节；正文原创摘要，不复制第三方课件原文。
"""

CHAPTERS = []

CHAPTERS.append({
    'title': '流程与复盘',
    'lessons': [
        {
            'slug': 'interview-flow-anonymous',
            'title': '校招流程（匿名化）',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '本节为授权后的匿名化经验总结，不含姓名、联系方式或未公开内部信息。'
                 '常见链路：简历过筛 → 测评/机试 → 技术一面 → 二面/交叉 → HR。'
                 '石沉大海常见原因：市场供需、关键词不匹配、技能写了聊不深。'),
                ('TABLE', None, '两道筛',
                 '| 关卡 | 看什么 |\n'
                 '| --- | --- |\n'
                 '| HR / 招聘平台 | 学历院校、经验年限、跳槽频率、关键词 |\n'
                 '| 业务负责人 | 技术栈贴项目、业务背景、高并发/云等加分 |\n'),
                ('TIP', None, '目标定高一档',
                 '想进中厂按大厂标准准备；目标薪资按更高一档补短板。'),
            ],
        },
        {
            'slug': 'interview-format-roles',
            'title': '面试形式与角色',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '单轮技术、两轮技术+HR、多轮交叉因公司而异。'
                 '资深开发偏基础与项目深度；业务负责人偏思考与抗压；'
                 'HR 看动机、沟通、协作、稳定性。'),
                ('TABLE', None, '当场结构',
                 '| 环节 | 重点 |\n'
                 '| --- | --- |\n'
                 '| 自我介绍 | 阶段清晰、导向项目 |\n'
                 '| 项目介绍 | 总分结构 |\n'
                 '| 模块深挖 | 业务 + 实现 |\n'
                 '| 基础题 | 结论→机制→边界 |\n'
                 '| HR | 故事一致 |\n'),
                ('TIP', None, '准备+复盘',
                 '简历上每个模块预演追问：做什么、用什么技术、边界与指标。'),
            ],
        },
        {
            'slug': 'interview-self-intro',
            'title': '自我介绍怎么讲',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '60～90 秒：身份 → 2～3 段经历/项目 → 与岗位匹配点 → 收束。'
                 '总分结构；避免流水账从小学讲起。'
                 '技术面自我介绍要埋下希望被问的项目钩子。'),
                ('CODE', 'text', '骨架',
                 '我是…，方向后端。\n'
                 '最近一段：负责…模块，技术栈…，结果…\n'
                 '之前：…\n'
                 '和贵司…方向匹配，今天想重点聊聊…'),
                ('TIP', None, '录音三遍',
                 '删口头禅；数字与简历一致。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '简历怎么过筛',
    'lessons': [
        {
            'slug': 'resume-for-campus',
            'title': '简历结构与注意事项',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '结构：基本信息、教育、意向、经历、职业技能、项目、优势/荣誉。'
                 '真实前提下突出难点与亮点；夸张到讲不清等于挖坑。'),
                ('TABLE', None, '减分',
                 '| 问题 | 后果 |\n'
                 '| --- | --- |\n'
                 '| 技能不能聊 | 深挖崩 |\n'
                 '| 无指标无职责 | 像实训报告 |\n'
                 '| 与 JD 不对齐 | 直接滤掉 |\n'),
                ('TIP', None, '黄金位置',
                 '职业技能放在 HR 扫视区。'),
            ],
        },
        {
            'slug': 'resume-skills-formula',
            'title': '职业技能怎么写',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '写上的必须能聊。'
                 '公式直觉：必要技术（Spring Boot + DB + Redis 等）+ 差异化技术（MQ/JVM/微服务等）。'
                 '按年限控制「能展开」的条数，避免名词堆砌。'),
                ('CODE', 'text', '力度对比',
                 '# 弱：熟悉 Redis\n'
                 '# 强：能说明缓存场景与穿透/击穿/雪崩取舍；'
                 '锁用过 SET NX+过期，知误删与续期问题'),
                ('TIP', None, '引导提问',
                 '写法引导面试官问你准备好的点。'),
            ],
        },
        {
            'slug': 'resume-project-bullets',
            'title': '项目经历怎么写',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '名称、周期、技术栈、简介、负责模块。'
                 '体现主导设计（0-1 或 1-2）与指标（QPS、数据量、耗时）。'
                 '旧项目可只留标题；写上的必须能聊。'),
                ('CODE', 'text', '子弹',
                 '- 设计提交状态机，队列解耦判题；失败可重试且幂等\n'
                 '- 热点接口 Cache-Aside，过期打散，p95 从 … 到 …（测条件写清）'),
                ('TIP', None, '业务或技术深度',
                 '二选一写透，比样样浅更好。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '项目讲解',
    'lessons': [
        {
            'slug': 'star-project-story',
            'title': '项目讲解 STAR',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'Situation → Task → Action → Result。'
                 'Action 用「我」；预留 2～3 个深挖点。'),
                ('CODE', 'text', '90 秒',
                 'S：同步判题拖垮 API\n'
                 'T：提交接入与状态回传\n'
                 'A：队列 + 状态机 + 幂等键\n'
                 'R：API p95 下降；失败可追踪'),
                ('TIP', None, '练出声',
                 '录音删废话。'),
            ],
        },
        {
            'slug': 'project-deep-dive',
            'title': '模块如何吃透',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '每模块三问：功能怎么实现、常见问题、如何扩展高可用。'
                 '例权限：登录方式与 RBAC、token 刷新与 XSS、扩展性。'),
                ('TABLE', None, '高价值模块',
                 '| 模块 | 易挖点 |\n'
                 '| --- | --- |\n'
                 '| 权限 | 认证鉴权 |\n'
                 '| 缓存/秒杀 | 并发一致 |\n'
                 '| 搜索/消息 | 中间件 |\n'
                 '| 订单/支付 | 幂等闭环 |\n'),
                ('TIP', None, '画图',
                 '链路、状态机、表关系。'),
            ],
        },
        {
            'slug': 'project-story-pitfalls',
            'title': '深挖时别踩的坑',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '不会就说边界与学习计划，勿编源码细节。'
                 '团队复数「我们」过多会被追问职责。'
                 '数字说不清测量方法等于没说。'),
                ('TIP', None, '冲突资料',
                 '方案对比：列 2～3 选项与取舍，比唯一正确答案更像做过。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '练手项目',
    'lessons': [
        {
            'slug': 'practice-project-source',
            'title': '应届生项目从哪来',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '开源仓库、完整教学项目、站内集训营。'
                 '先跑通 Debug，再选 1～2 点深挖。'),
                ('TABLE', None, '程度',
                 '| 级 | 标准 |\n'
                 '| --- | --- |\n'
                 '| 初级 | 跑通主流程 |\n'
                 '| 中级 | 讲清模块与表 |\n'
                 '| 加分 | 能改方案说取舍 |\n'),
                ('TIP', None, '通用模块',
                 '权限、缓存、消息易嵌进不同项目叙述。'),
            ],
        },
        {
            'slug': 'practice-project-depth',
            'title': '如何深挖一个模块',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '文档 + 源码路径 + 同类实现 + 故障文。'
                 '输出：架构图、追问清单、踩坑记录。'),
                ('TIP', None, 'CodePath',
                 '官方营物料可直接变成可讲项目。'),
            ],
        },
        {
            'slug': 'practice-project-modules',
            'title': '该练哪些模块',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '目标：简历模块有业务深度与真实度。'
                 '优先：权限、缓存、订单、消息、搜索、文件、日志。'
                 '秒杀/支付有则加分，无则勿硬编。'),
                ('TIP', None, '一课一模块',
                 '两周吃透一个，胜过十个只跑通。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '技术面怎么打',
    'lessons': [
        {
            'slug': 'tech-round-basics',
            'title': '一面基础怎么答',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '结论 → 机制 → 边界 → 追问预判。'
                 '集合/并发/MySQL/Redis/Spring 见题库课。'),
                ('TIP', None, '不会时',
                 '复述 → 已知 → 约束 → 暴力解。'),
            ],
        },
        {
            'slug': 'tech-round-system',
            'title': '二面与场景题',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '从简历切入：「Redis 用在哪」验证真实性并打开深挖。'
                 '设计题先澄清规模与一致性，再画模块。'),
                ('CODE', 'text', '开场',
                 '1. 澄清 QPS/一致性/读写比\n'
                 '2. 接入→服务→存储→异步\n'
                 '3. 瓶颈与降级\n'
                 '4. 别一上来微服务'),
                ('TIP', None, '诚实',
                 '没用过的集群模式不要写。'),
            ],
        },
        {
            'slug': 'tech-round-algo',
            'title': '手撕与机试节奏',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '先思路与复杂度，再写码；边界与自测用例口述。'
                 '机注意 IO 格式与语言版本。'),
                ('TIP', None, '联动题库',
                 '站内练习按标签刷，并练讲解。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '行为面与 HR',
    'lessons': [
        {
            'slug': 'hr-and-behavior',
            'title': '动机与行为问题',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '为何本公司、规划、冲突、失败——用事实，不贬低他人。'
                 '技术叙事与 HR 叙事一致。'),
                ('TIP', None, '优缺点',
                 '缺点带改进动作。'),
            ],
        },
        {
            'slug': 'offer-and-choice',
            'title': '意向与选择',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '业务、培养、技术栈、地点、总包、试用条款。'
                 '多 offer 对齐时间；核对合同。'),
                ('TIP', None, '信息源',
                 '官网与学长优先。'),
            ],
        },
        {
            'slug': 'hr-salary-talk',
            'title': '谈薪注意',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '有区间与市场依据；先问清岗位级别与总包结构。'
                 '业务负责人常影响薪资空间，表现与项目深度仍关键。'),
                ('TIP', None, '别先跳价',
                 '无信息时先了解带宽。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '复盘与心态',
    'lessons': [
        {
            'slug': 'interview-retro',
            'title': '每场后面的复盘',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '记：问到的点、卡壳、表达问题。'
                 '归类知识/表达/心态；明天只改一件事。'),
                ('CODE', 'text', '四问',
                 '1. 哪段可更短？\n'
                 '2. 哪题下次怎么答？\n'
                 '3. 项目哪段挖最深？\n'
                 '4. 明天补哪一块？'),
                ('TIP', None, '针对性',
                 '补缺口比无差别海刷有效。'),
            ],
        },
        {
            'slug': 'interview-mindset',
            'title': '压力与节奏',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '连续挂常见；单场是采样。'
                 '学历短期难改时，用可验证技术深度说话。'),
                ('TIP', None, '模拟面',
                 '互面或计时口述。'),
            ],
        },
        {
            'slug': 'interview-prep-plan',
            'title': '准备节奏建议',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '高峰前 2～3 月：简历定稿、主项目可讲、高频基础过轮。'
                 '每周：题库口述 + 项目深挖 + 1 次模拟。'),
                ('TIP', None, '求其上',
                 '按更高目标准备，落到中间档的概率更大。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '清单与衔接',
    'lessons': [
        {
            'slug': 'campus-interview-checklist',
            'title': '开面前日清单',
            'blocks': [
                ('TABLE', None, '清单',
                 '| 项 | ✓ |\n'
                 '| --- | --- |\n'
                 '| 技能条条能聊 | |\n'
                 '| 主项目 STAR+三问 | |\n'
                 '| 缓存/锁/事务/集合过轮 | |\n'
                 '| 算法计时 | |\n'
                 '| 设备网络 | |\n'
                 '| 复盘表 | |\n'),
                ('TIP', None, '题库课',
                 '集合→并发→JVM→Redis→MySQL→Spring→MQ→微服务。'),
            ],
        },
        {
            'slug': 'campus-interview-wrap',
            'title': '经验课收束',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '过筛靠真实与关键词；过技术靠项目与基础；过 HR 靠一致。'
                 '流程课 + 题库课 + 站内专题课一起用。'),
                ('TIP', None, '作品',
                 '集训营与练习记成难点+结果。'),
            ],
        },
        {
            'slug': 'campus-kb-map',
            'title': '与专题知识库的对应',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '本课对应「面试准备」；技术细题在《高频面试题精选》按专题展开。'
                 '学习站其它课（Redis/MySQL/Spring 等）用于把提纲补成可演示深度。'),
                ('TIP', None, '勿只背题',
                 '能画图、能结合项目，才是大厂面的加分项。'),
            ],
        },
    ],
})

COURSE = {
    'slug': 'campus-interview-flow',
    'name': '校招面试流程复盘',
    'source_url': 'internal://authorized-anonymous-experience',
    'license': '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练',
    'renames': [],
    'chapters': CHAPTERS,
}
