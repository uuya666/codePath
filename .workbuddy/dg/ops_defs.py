# -*- coding: utf-8 -*-
"""部署与运维相关的图示：可观测性三件套、消息投递生命周期。"""
from core import Svg

MUTED = 'var(--dg-muted)'
FAINT = 'var(--dg-faint)'


def observability_pillars():
    s = Svg('obs-pillars', 576)
    s.section(24, 22, '同一批请求，三种视角，靠 traceId 对齐')

    # 顶部：一次请求经过的四段
    chain = [
        (40, '网关'),
        (200, '订单服务'),
        (360, '支付服务'),
        (520, '数据库'),
    ]
    for x, name in chain:
        s.box(x, 42, 120, 42, name, kind='plain', tsize=11)
    for i in range(3):
        x = chain[i][0] + 120
        s.arrow(x, 63, chain[i + 1][0], 63)
    s.label(340, 106, 'traceId 9f3c1ab2 贯穿全程', size=9.5, fill=FAINT, halo=True)

    # 面板一：指标
    b1 = 122
    s.box(24, b1, 632, 112, kind='plain')
    s.label(44, b1 + 26, '指标 Metrics · 看趋势', size=11, weight=700, fill='var(--dg-ink)', anchor='start')
    s.label(44, b1 + 52, '聚合后的数字：QPS 1.2k ｜ 错误率 0.8% ｜ p99 480ms', size=10, fill=MUTED, anchor='start')
    s.label(44, b1 + 76, '只剩数字，看不到任何一条具体请求', size=10, fill=FAINT, anchor='start')
    s.path('M452,%d L486,%d L514,%d L544,%d L576,%d L606,%d L636,%d'
           % (b1 + 82, b1 + 62, b1 + 72, b1 + 40, b1 + 56, b1 + 30, b1 + 44),
           color='var(--dg-accent-line)', width=1.6, head=False)
    s.label(636, b1 + 100, '最近 6 小时', size=9, fill=FAINT, anchor='end')

    # 面板二：链路
    b2 = 248
    s.box(24, b2, 632, 112, kind='plain')
    s.label(44, b2 + 26, '链路 Traces · 看路径', size=11, weight=700, fill='var(--dg-ink)', anchor='start')
    spans = [(44, 108, '网关 12ms', 'plain'), (168, 118, '订单 88ms', 'plain'),
             (302, 130, '支付 320ms', 'accent'), (448, 108, 'DB 40ms', 'plain')]
    for x, w, text, kind in spans:
        s.chip(x, b2 + 42, w, 28, text, kind=kind, size=10)
    for i in range(3):
        x = spans[i][0] + spans[i][1]
        s.arrow(x + 2, b2 + 56, spans[i + 1][0] - 2, b2 + 56)
    s.label(44, b2 + 94, '一条请求的调用树，每段耗时与父子关系都在', size=10, fill=MUTED, anchor='start')

    # 面板三：日志
    b3 = 374
    s.box(24, b3, 632, 112, kind='plain')
    s.label(44, b3 + 26, '日志 Logs · 看现场', size=11, weight=700, fill='var(--dg-ink)', anchor='start')
    lines = [
        '[9f3c1ab2] INFO  order created orderId=O20261201001',
        '[9f3c1ab2] WARN  payment retry #2 upstream=503',
        '[9f3c1ab2] ERROR payment failed cost=2043ms',
    ]
    for i, text in enumerate(lines):
        s.label(44, b3 + 50 + i * 20, text, size=9.5, fill=MUTED, anchor='start', mono=True)
    s.label(636, b3 + 94, '按 traceId 一次捞全，不受实例切分', size=9, fill=FAINT, anchor='end')

    # 底部：排查路径
    s.section(24, 508, '出问题时的下钻顺序')
    steps = [(40, 120, '看板发现 p99 升高'), (176, 140, 'exemplar 取 traceId'),
             (332, 120, '链路里有慢段'), (468, 110, '日志还原现场')]
    for x, w, text in steps:
        s.chip(x, 518, w, 30, text, kind='soft', size=10)
    for i in range(3):
        x = steps[i][0] + steps[i][1]
        s.arrow(x + 3, 533, steps[i + 1][0] - 3, 533)

    return s


def mq_delivery_lifecycle():
    s = Svg('mq-lifecycle', 560)
    s.section(24, 22, '一条消息从发布到确认，失败之后去哪')

    # 主链路
    s.box(40, 44, 120, 46, '生产者', ['发布'], kind='plain', tsize=11, ssize=9)
    s.box(200, 44, 150, 46, 'Broker', ['持久化 + 副本'], kind='accent', tsize=11, ssize=9)
    s.box(390, 44, 150, 46, '消费者', ['拉取并处理'], kind='plain', tsize=11, ssize=9)
    s.box(576, 44, 80, 46, 'ack', kind='ok', tsize=11)
    s.arrow(160, 67, 200, 67)
    s.arrow(350, 67, 390, 67)
    s.arrow(540, 67, 576, 67)

    s.label(100, 108, '① 带 key 决定分区', size=9, fill=FAINT)
    s.label(275, 108, '② 确认落盘才算成功', size=9, fill=FAINT)
    s.label(465, 108, '③ 处理成功才提交位点', size=9, fill=FAINT)

    # 失败分支：重试 → 死信 → 人工
    s.arrow(465, 90, 465, 140)
    s.box(390, 140, 150, 46, '退避重试', ['1s → 2s → 4s，最多 5 次'], kind='warn', tsize=10.5, ssize=8.5)
    s.arrow(465, 186, 465, 214)
    s.box(390, 214, 150, 46, '死信队列', ['保留原始消息与异常'], kind='warn', tsize=10.5, ssize=8.5)
    s.arrow(465, 260, 465, 288)
    s.box(380, 288, 170, 48, '告警 + 人工处理', ['修数据后重放'], kind='plain', tsize=10.5, ssize=8.5)

    # 重放：修好数据后回到原 topic，用短回路表示，避免绕线穿过上方节点
    s.arrow(390, 237, 320, 237, dashed=True)
    s.label(314, 232, '修好后重放到原 topic', size=9, fill=FAINT, anchor='end', halo=True)

    # 三种投递语义
    s.section(24, 372, '三种投递语义，只有中间那种能落地')
    sem = [
        (24, '至多一次', ['可能丢 · 不会重', '日志、埋点'], 'plain'),
        (240, '至少一次', ['不丢 · 可能重', '业务消息 + 幂等'], 'accent'),
        (456, '恰好一次', ['分区内不丢不重', '跨系统仍要幂等'], 'soft'),
    ]
    for x, title, subs, kind in sem:
        s.box(x, 382, 200, 86, title, subs, kind=kind, tsize=11.5, ssize=9.5)

    s.label(340, 496, '业务消息的标准答案：至少一次投递 + 消费端幂等，重复是常态而非故障',
            size=10, fill=MUTED)
    s.label(340, 520, '真正要防的不是「重复」，而是「重复时结果不一致」',
            size=9.5, fill=FAINT)

    return s


DIAGRAMS = {
    'observability-pillars': observability_pillars,
    'mq-delivery-lifecycle': mq_delivery_lifecycle,
}
