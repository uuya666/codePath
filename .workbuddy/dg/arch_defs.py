# -*- coding: utf-8 -*-
"""架构与流程类抽象图示。"""
from core import Svg

MUTED = 'var(--dg-muted)'


def rag_pipeline():
    s = Svg('rag', 468)
    s.section(24, 24, '离线索引：把文档变成可检索的向量')
    for x, t, sub in ((24, '文档源', 'PDF / Markdown / 网页'),
                      (214, '清洗 · 切块', '按语义切，重叠 10~20%'),
                      (404, 'Embedding', '同一模型，批量算')):
        s.box(x, 36, 150, 60, t, [sub], kind='soft', tsize=12, ssize=9.5)
    s.arrow(174, 66, 214, 66)
    s.arrow(364, 66, 404, 66)

    s.box(500, 126, 156, 58, '向量库', ['ANN 索引 + 元数据'], kind='accent', tsize=12, ssize=9.5)
    s.arrow(479, 96, 520, 126)
    s.label(472, 116, 'upsert', size=9, anchor='end', fill='var(--dg-faint)', halo=True)

    s.section(24, 212, '在线查询：一次问答的链路')
    steps = [('问题', '用户输入'), ('Embedding', '与离线同模型'), ('检索', 'top-k 召回'),
             ('重排', 'cross-encoder'), ('拼上下文', '带引用编号'), ('LLM', '生成答案')]
    xs = [24, 131, 238, 345, 452, 559]
    for (t, sub), x in zip(steps, xs):
        kind = 'accent' if t in ('检索',) else 'soft'
        s.box(x, 224, 92, 64, t, [sub], kind=kind, tsize=11, ssize=8.5)
    for x in xs[:-1]:
        s.arrow(x + 92, 256, x + 107, 256)
    s.path('M560,184 L560,204 L284,204 L284,224', dashed=True, head=True)
    s.label(420, 197, '按相似度取 top-k', size=9, anchor='middle', fill='var(--dg-faint)', halo=True)

    s.box(24, 316, 632, 132, kind='plain', rx=8)
    s.label(40, 336, '三个决定效果的旋钮', size=11, anchor='start', weight=700)
    s.label(40, 356, '· 切块：太大 → 一个块混多个主题，召回不准；太小 → 语义断裂。按标题层级切，再给每块补上来源与章节元数据。', size=10, anchor='start', fill=MUTED)
    s.label(40, 376, '· 召回：先宽后精。向量召回 top 20，再用重排模型挑 3~5 条；只给 LLM 5 条高质量片段，比塞 20 条更准。', size=10, anchor='start', fill=MUTED)
    s.label(40, 396, '· 引用：让模型按 [1][2] 标注来源，答案里带上链接；没有召回到相关内容就明确说「知识库没有」，不要让它编。', size=10, anchor='start', fill=MUTED)
    s.label(40, 420, '· 更新：文档改动后要重新切块并覆盖旧向量（用文档 id + 块序号做键），否则检索到的是过期内容。', size=10, anchor='start', fill=MUTED)
    return s


def agent_tool_loop():
    s = Svg('agent', 436)
    s.section(24, 24, '一个回合的循环')
    s.box(24, 34, 226, 50, '目标', ['用户要完成的事'], kind='accent', tsize=11.5, ssize=9.5)
    s.box(24, 104, 226, 50, '规划（LLM）', ['这一步该做什么'], kind='soft', tsize=11.5, ssize=9.5)
    s.box(24, 174, 226, 50, '选工具并执行', ['查库 / 搜索 / 调接口'], kind='soft', tsize=11.5, ssize=9.5)
    s.box(24, 244, 226, 50, '观察结果', ['把返回值写回上下文'], kind='soft', tsize=11.5, ssize=9.5)
    for y in (84, 154, 224):
        s.arrow(137, y, 137, y + 20)
    s.box(24, 326, 226, 50, '满足退出条件？', ['见右侧四条'], kind='warn', tsize=11.5, ssize=9.5)
    s.arrow(137, 294, 137, 326)

    s.path('M250,351 L286,351 L286,129 L250,129', dashed=True)
    s.label(292, 246, '否：带着观察结果继续', size=9, anchor='start', fill='var(--dg-faint)')

    s.section(330, 24, '什么时候停')
    stops = ['拿到可交付的答案 → 输出',
             '步数 / token 超预算 → 降级',
             '要改数据或发消息 → 先人工确认',
             '同一工具连续失败 → 换方案或放弃']
    y = 38
    for t in stops:
        s.chip(330, y, 326, 32, t, kind='soft', size=10)
        y += 40
    s.arrow(250, 351, 330, 351)
    s.box(330, 320, 326, 62, '输出答案', ['附上调用过的工具与来源，便于复核'], kind='accent', tsize=11.5, ssize=9.5)
    s.label(24, 412, '要点：循环里必须有硬上限（步数、时间、花费），否则一次幻觉就会把预算烧完。', size=10, anchor='start', fill='var(--dg-faint)')
    return s


def sse_event():
    s = Svg('sse', 472)
    s.box(70, 22, 160, 40, '浏览器', kind='soft', tsize=11.5)
    s.box(450, 22, 160, 40, '服务端', kind='soft', tsize=11.5)
    for x in (150, 530):
        s.raw('<path d="M%s,62 L%s,352" style="stroke:var(--dg-line);stroke-width:1.2;stroke-dasharray:3 4"/>' % (x, x))

    msgs = [
        (92, 'right', 'GET /stream · Accept: text/event-stream'),
        (126, 'left', '200 · Content-Type: text/event-stream'),
        (162, 'left', 'id: 1 · event: message'),
        (194, 'left', 'data: {"delta":"你"} + 空行结束'),
        (230, 'left', ': keep-alive（注释行心跳）'),
        (300, 'right', 'GET /stream · Last-Event-ID: 1'),
        (334, 'left', '从 id=1 之后继续补发'),
    ]
    for y, direction, lab in msgs:
        if direction == 'right':
            s.arrow(190, y, 490, y)
        else:
            s.arrow(490, y, 190, y)
        s.label(340, y - 7, lab, size=9.5, halo=True)

    s.label(340, 262, '✕ 网络断开，客户端自动重连', size=9.5, fill='var(--dg-warn-ink)')
    s.path('M212,282 Q340,276 468,282', dashed=True, color='var(--dg-warn-line)', head=False)

    s.box(24, 368, 632, 88, kind='plain', rx=8)
    s.label(40, 388, '格式与工程细节', size=11, anchor='start', weight=700)
    s.label(40, 408, '· 一条消息以空行结束；data 可写多行，浏览器会把它们用换行拼起来。字段还有 event（事件名）、id（游标）、retry（重连间隔）。', size=10, anchor='start', fill=MUTED)
    s.label(40, 428, '· 必须关掉反向代理的缓冲（Nginx proxy_buffering off），否则消息被攒在代理里，前端看起来「没有流」。', size=10, anchor='start', fill=MUTED)
    s.label(40, 446, '· 断线由浏览器自动重连，带上 Last-Event-ID 就能续传；服务端要按 id 保留一小段可补发的事件。', size=10, anchor='start', fill=MUTED)
    return s


def image_layers():
    s = Svg('layers', 404)
    s.section(24, 24, '一个容器的文件系统视图')
    layers = [
        (44, '容器可写层', '容器删掉就没了', 'accent'),
        (102, '应用代码', 'COPY . /app', 'soft'),
        (158, '依赖', 'package.json / requirements.txt 先装', 'soft'),
        (214, '运行时', 'node:20-alpine', 'soft'),
        (270, '基础层', 'alpine', 'soft'),
    ]
    for y, t, sub, kind in layers:
        s.box(106, y, 322, 52, t, [sub], kind=kind, tsize=11.5, ssize=9.5)
    s.raw('<path d="M94,102 L94,322 M94,102 L106,102 M94,322 L106,322" style="stroke:var(--dg-line-strong);stroke-width:1.2;fill:none"/>')

    s.section(440, 46, '要点')
    notes = ['镜像是「层的清单」，本身不可改', '同一层被多个镜像共享，不重复占盘', 'docker run 只在最上面加可写层', '改代码只重建上层，下层命中缓存']
    y = 60
    for t in notes:
        s.box(440, y, 216, 44, t, kind='plain', tsize=9.5, ssize=9)
        y += 54
    s.label(106, 338, '括号内是镜像层：只读、跨镜像共享；只有最上面的可写层属于这个容器。', size=9.5, anchor='start', fill='var(--dg-faint)')
    s.label(106, 362, 'Dockerfile 里把「不常变的」放前面：基础镜像 → 依赖 → 代码。顺序反了，每次改一行代码都要重装依赖。', size=9.5, anchor='start', fill='var(--dg-faint)')
    s.label(106, 382, '多用一条 RUN 合并安装与清理（apt install 后 rm -rf /var/lib/apt/lists/*），层数少、体积也小。', size=9.5, anchor='start', fill='var(--dg-faint)')
    return s


def jvm_memory():
    s = Svg('jvm', 448)
    s.raw('<rect x="24" y="30" width="632" height="282" rx="12" style="fill:none;stroke:var(--dg-line);stroke-width:1.2;stroke-dasharray:5 5"/>')
    s.label(40, 48, 'JVM 进程', size=9.5, anchor='start', fill='var(--dg-faint)', weight=700, ls='0.12em')

    s.section(44, 74, '线程私有')
    for y, t, sub in ((82, '程序计数器', '当前字节码行号'), (146, '虚拟机栈', '栈帧：局部变量、操作数栈'), (210, '本地方法栈', 'native 方法调用')):
        s.box(44, y, 178, 54, t, [sub], kind='soft', tsize=10.5, ssize=8.5)

    s.section(256, 74, '线程共享')
    s.box(256, 82, 376, 116, kind='accent')
    s.label(272, 100, '堆（-Xmx 限制）', size=11, anchor='start', weight=600)
    for x, t in ((272, 'Eden'), (360, 'S0'), (434, 'S1'), (516, 'Old')):
        s.chip(x, 112, 62 if t != 'Eden' else 76, 30, t, kind='plain', size=10)
    s.label(272, 160, '新对象先进 Eden；熬过多次 Young GC 晋升 Old', size=9, anchor='start', fill=MUTED)
    s.label(272, 178, 'OOM: Java heap space 就是这里满了', size=9, anchor='start', fill=MUTED)
    s.box(256, 208, 376, 56, '方法区 / 元空间', ['类元数据、常量池、静态变量（-XX:MaxMetaspaceSize）'], kind='soft', tsize=10.5, ssize=8.5)

    s.box(24, 326, 290, 56, '直接内存（堆外）', ['NIO / Netty 用，不受 -Xmx 限制'], kind='ghost', tsize=10.5, ssize=8.5, dashed=True)
    s.label(336, 344, '对象分配：new → TLAB → Eden → Survivor → Old', size=10, anchor='start')
    s.label(336, 366, '排查顺序：堆 dump（jmap）→ 看谁在涨 → 再调 -Xmx 或换收集器', size=10, anchor='start', fill='var(--dg-faint)')
    s.label(24, 410, '栈溢出（StackOverflowError）是递归太深或栈帧太大；堆溢出（OOM）是对象太多。两者不是一回事，别一看到 OOM 就加 -Xmx。', size=10, anchor='start', fill='var(--dg-faint)')
    s.label(24, 430, 'Java 8 之后永久代已被元空间取代，用 -XX:MaxMetaspaceSize 限制；类加载器泄漏同样会把元空间撑爆。', size=10, anchor='start', fill='var(--dg-faint)')
    return s


def ci_pipeline():
    s = Svg('ci', 296)
    s.section(24, 46, '一次 push / PR 触发的流水线')
    stages = [('push / PR', '触发'), ('依赖缓存', '命中即跳过安装'), ('lint + 类型', '最快失败'),
              ('单元测试', '并行分片'), ('构建产物', '镜像 / jar'), ('部署预发', '自动')]
    xs = [20, 130, 240, 350, 460, 570]
    for (t, sub), x in zip(stages, xs):
        s.box(x, 62, 92, 64, t, [sub], kind='soft' if x != 570 else 'accent', tsize=10.5, ssize=8)
    for x in xs[:-1]:
        s.arrow(x + 92, 94, x + 102, 94)
    s.path('M20,158 L662,158', dashed=True, color='var(--dg-line-strong)', head=False)
    s.label(340, 176, '任一步失败即停，日志与产物回传到 PR', size=10, fill='var(--dg-faint)')

    s.box(24, 196, 632, 86, kind='plain', rx=8)
    s.label(40, 216, '让流水线快的三件事', size=11, anchor='start', weight=700)
    s.label(40, 236, '· 依赖缓存：按 lock 文件的哈希做 key，命中就跳过安装；lock 变了才重装，这是最见效的一步。', size=10, anchor='start', fill=MUTED)
    s.label(40, 256, '· 快速失败：把 lint、类型检查放最前面，几十秒就能挡掉大部分低级错误，不用等完整测试跑完。', size=10, anchor='start', fill=MUTED)
    s.label(40, 274, '· 并行：测试按文件分片跑多个 runner；构建与测试可以同时进行，只有部署必须等两者都绿。', size=10, anchor='start', fill=MUTED)
    return s


def cache_aside():
    s = Svg('cache', 424)
    s.section(24, 24, '读路径')
    s.box(24, 40, 132, 52, '读请求', kind='soft', tsize=11)
    s.box(190, 40, 150, 52, '查缓存（Redis）', kind='soft', tsize=11)
    s.box(392, 40, 264, 52, '命中 → 直接返回（绝大多数请求走到这里）', kind='accent', tsize=10.5)
    s.arrow(156, 66, 190, 66)
    s.arrow(340, 66, 392, 66)
    s.label(366, 58, '命中', size=9, fill='var(--dg-faint)')

    s.box(190, 120, 150, 52, '未命中 → 查数据库', kind='warn', tsize=10.5)
    s.box(392, 120, 264, 52, '回填缓存（设 TTL）→ 返回结果', kind='soft', tsize=10.5)
    s.arrow(265, 92, 265, 120)
    s.label(272, 112, '未命中', size=9, anchor='start', fill='var(--dg-faint)')
    s.arrow(340, 146, 392, 146)

    s.section(24, 210, '写路径')
    s.box(24, 226, 132, 52, '写请求', kind='soft', tsize=11)
    s.box(190, 226, 150, 52, '更新数据库', kind='soft', tsize=11)
    s.box(392, 226, 264, 52, '删除缓存（不是更新缓存）', kind='warn', tsize=10.5)
    s.arrow(156, 252, 190, 252)
    s.arrow(340, 252, 392, 252)

    s.box(24, 300, 632, 108, kind='plain', rx=8)
    s.label(40, 320, '为什么是「删」不是「改」', size=11, anchor='start', weight=700)
    s.label(40, 340, '· 两个请求同时写，更新缓存的顺序可能和写库的顺序相反，缓存就永久脏了；删除只留下一次回填，最坏也只是短暂旧值。', size=10, anchor='start', fill=MUTED)
    s.label(40, 360, '· 先更新库、再删缓存（Cache-Aside）；如果删缓存失败，靠 TTL 兜底，并把删除失败的事件丢进重试队列。', size=10, anchor='start', fill=MUTED)
    s.label(40, 380, '· TTL 一定要设：没有过期时间的缓存，就是一份永远不会自我修复的副本。热点 key 加随机抖动，避免同一秒集体失效。', size=10, anchor='start', fill=MUTED)
    return s


DIAGRAMS = {
    'rag-pipeline': rag_pipeline,
    'agent-tool-loop': agent_tool_loop,
    'sse-event-format': sse_event,
    'image-and-container': image_layers,
    'jvm-memory-structure': jvm_memory,
    'ci-min-pipeline': ci_pipeline,
    'cache-aside-pattern': cache_aside,
}
