# -*- coding: utf-8 -*-
"""接口与前端相关的图示：幂等矩阵、JWT 三段、SSE 连接生命周期、渲染流水线。"""
from core import Svg

MUTED = 'var(--dg-muted)'
FAINT = 'var(--dg-faint)'


def http_idempotency():
    s = Svg('http-idempotency', 470)
    s.section(24, 22, '同一次「超时后重试」，落在不同方法上会改变最终状态')

    cols = [(24, 110, '方法'), (146, 118, '第 1 次'), (276, 118, '重试 1 次'),
            (406, 118, '重试 2 次'), (536, 120, '最终状态')]
    for x, w, t in cols:
        s.label(x + (w / 2 if w < 120 else w / 2), 52, t, size=9.5, fill=FAINT, weight=700, ls='0.08em')

    rows = [
        ('GET /orders/9', ['读同一行', '读同一行', '读同一行'], '状态不变', 'ok'),
        ('PUT /orders/9', ['覆盖为 qty=2', '覆盖为 qty=2', '覆盖为 qty=2'], '状态不变', 'ok'),
        ('DELETE /orders/9', ['204', '404', '404'], '已删除', 'ok'),
        ('POST /orders', ['订单 #A', '订单 #B', '订单 #C'], '3 条订单', 'warn'),
    ]
    for i, (name, cells, final, kind) in enumerate(rows):
        y = 66 + i * 54
        h = 46
        bg = 'var(--dg-warn)' if kind == 'warn' else 'var(--dg-fill)'
        s.raw('<rect x="24" y="%d" width="632" height="%d" rx="8" style="fill:%s;stroke:var(--dg-line)"/>'
              % (y, h, bg))
        s.label(36, y + 28, name, size=10, fill='var(--dg-ink)', anchor='start', weight=600, mono=True)
        for j, c in enumerate(cells):
            s.label(205 + j * 130, y + 28, c, size=9.5,
                    fill='var(--dg-muted)' if kind == 'ok' else 'var(--dg-warn-ink)', mono=(j > 0))
        s.chip(536, y + 11, 104, 24, final, kind=kind, size=9.5)

    s.section(24, 312, 'POST 想要幂等：把「一次业务意图」变成一个键')
    s.box(24, 330, 150, 66, '客户端生成 key', ['点提交时一次', '重试沿用同一个'], kind='soft', align='left')
    s.box(196, 330, 166, 66, '服务端 INSERT 抢锁', ['key 唯一索引', '插入成功者才执行'], kind='accent', align='left')
    s.box(404, 322, 252, 36, 'DONE → 直接回放第一次的响应', kind='ok', align='left')
    s.box(404, 368, 252, 36, 'IN_PROGRESS → 409，客户端稍后重试', kind='warn', align='left')
    s.arrow(174, 363, 194, 363)
    s.path('M362,352 L380,352 L380,340 L402,340', head=True)
    s.path('M362,374 L380,374 L380,386 L402,386', head=True)

    s.label(24, 428, '幂等看的是「最终状态」，不是「响应相同」：第二次 DELETE 返回 404 也仍然幂等。',
            size=9.5, anchor='start', fill=MUTED)
    s.label(24, 448, '键的有效期要覆盖客户端最大重试窗口，否则最后一轮重试会击穿保护。',
            size=9.5, anchor='start', fill=MUTED)
    return s


def jwt_structure():
    s = Svg('jwt-structure', 440)
    s.section(24, 22, '三段用点连接：前两段是可读明文，只有第三段是密码学产物')

    parts = [
        (24, 196, 'eyJhbGciOiJSUzI1NiIsImtpZCI6', 'header', ['alg / kid / typ', '决定用哪把公钥']),
        (232, 216, 'eyJzdWIiOiI0MiIsImV4cCI6MTcz', 'payload', ['sub / exp / scope / jti', '明文可解，不放敏感信息']),
        (460, 196, 'Q7m2n0dR4kP9xL…（签名）', 'signature', ['私钥签、公钥验', '改一个字节即失效']),
    ]
    for x, w, raw, name, subs in parts:
        s.box(x, 44, w, 56, raw, (), kind='soft', mono=True, tsize=9.5)
        s.arrow(x + w / 2, 102, x + w / 2, 124, dashed=True)
        s.box(x, 126, w, 92, name, subs, kind='plain', align='left', tsize=11.5, ssize=10)

    s.label(222, 76, '·', size=18, fill=FAINT, weight=700)
    s.label(452, 76, '·', size=18, fill=FAINT, weight=700)

    s.section(24, 254, '服务端校验四步，缺一不可')
    steps = [
        (24, 148, '1 取公钥', ['按 kid 查 JWKS', '缓存，不要每请求拉']),
        (190, 148, '2 验签', ['显式拒绝 alg=none', '只信本地公钥']),
        (356, 148, '3 校验声明', ['iss / aud / exp', '允许 30s 时钟偏移']),
        (522, 134, '4 查吊销', ['jti 黑名单', '用户 token 版本号']),
    ]
    for x, w, t, subs in steps:
        s.box(x, 272, w, 66, t, subs, kind='accent' if t.startswith('2') else 'plain', align='left', tsize=11)
    for x in (172, 338, 504):
        s.arrow(x, 305, x + 18, 305)

    s.label(24, 370, '验签通过 ≠ 可用：漏掉 aud，A 服务的 token 就能拿去调 B 服务；',
            size=9.5, anchor='start', fill=MUTED)
    s.label(24, 390, '漏掉 ver / jti，改完密码的旧令牌在有效期内依然通行。',
            size=9.5, anchor='start', fill=MUTED)
    s.label(24, 414, 'payload 只是 base64url，不是加密——手机号、内部角色不要放进去。',
            size=9.5, anchor='start', fill=FAINT)
    return s


def sse_connection_lifecycle():
    s = Svg('sse-connection-lifecycle', 406)
    s.section(24, 22, '一条连接的完整生命周期：建立、心跳、断线、带游标续传')

    nodes = [
        (24, 110, '发起', ['GET /stream'], 'plain'),
        (152, 124, '已连接', ['200 text/event-stream'], 'accent'),
        (292, 110, '断线', ['网络 / 代理空闲超时'], 'warn'),
        (422, 110, '重连中', ['retry: 3000'], 'plain'),
        (552, 104, '续传', ['Last-Event-ID'], 'ok'),
    ]
    for x, w, t, subs, kind in nodes:
        s.box(x, 54, w, 76, t, subs, kind=kind, tsize=12, ssize=9.5)
    for x, nxt in ((134, 152), (276, 292), (402, 422), (532, 552)):
        s.arrow(x, 92, nxt, 92, dashed=(x in (276, 402)))

    s.label(214, 150, '↻ 每 15 秒一条注释心跳，重置每一跳的空闲计时', size=9.5, fill=FAINT)

    s.section(24, 196, '恢复靠游标，不靠时间')
    s.box(24, 214, 306, 96, '带 Last-Event-ID: 42 重连',
          ['服务端从 43 开始推，不重不漏', '查不到 43 说明已过期 → 让客户端重开'],
          kind='plain', align='left', tsize=11, ssize=9.5)
    s.box(350, 214, 306, 96, '所以每条消息都要有 id',
          ['id 单调递增，才能定位「之后」', '没有 id 的消息不参与续传'],
          kind='plain', align='left', tsize=11, ssize=9.5)

    s.label(24, 344, '三个必须对齐的数值：心跳 15s < 代理 idle 60s；retry 3s；单机连接上限。',
            size=9.5, anchor='start', fill=MUTED)
    s.label(24, 364, '任务结束后先发 done，再让后续请求返回 204——否则浏览器会当成断线，无限重连。',
            size=9.5, anchor='start', fill=MUTED)
    s.label(24, 388, '断开的连接要靠「写失败」发现：心跳不只是保活，也是探活。',
            size=9.5, anchor='start', fill=FAINT)
    return s


def browser_render_pipeline():
    s = Svg('browser-render-pipeline', 470)
    s.section(24, 22, 'CSS 阻塞渲染，JS 阻塞解析——这两条决定了首屏要等多久')

    left = [(24, 50, 'HTML'), (24, 106, 'CSS'), (24, 162, 'JavaScript')]
    mid = [(164, 50, '解析 → DOM'), (164, 106, '解析 → CSSOM'), (164, 162, '执行脚本')]
    for x, y, t in left:
        s.chip(x, y, 112, 44, t, kind='soft', size=10.5, mono=True)
    for x, y, t in mid:
        s.box(x, y, 124, 44, t, kind='plain', tsize=10.5)

    s.box(320, 74, 132, 68, '渲染树', ['只含可见节点', '+ 计算样式'], kind='accent', tsize=12, ssize=9.5)

    s.arrow(136, 72, 162, 72)
    s.arrow(136, 128, 162, 128)
    s.arrow(136, 184, 162, 184)
    s.path('M288,72 L304,72 L304,98 L318,98', head=True)
    s.path('M288,128 L304,128 L304,118 L318,118', head=True)
    s.path('M288,184 L304,184 L304,136 L318,136', head=True, dashed=True)
    s.label(300, 200, '改样式 → 重排', size=9, fill=FAINT, anchor='start')

    stages = [(24, '布局', '几何：谁在哪、多宽'), (176, '绘制', '填充像素'), (328, '合成', 'GPU 合并图层'),
              (492, '屏幕', '60fps = 16.7ms')]
    for x, t, sub in stages:
        s.box(x, 232, 120 if x != 328 else 130, 62, t, [sub], kind='plain', tsize=11.5, ssize=9.5)
    s.arrow(144, 263, 174, 263)
    s.arrow(296, 263, 326, 263)
    s.arrow(458, 263, 490, 263)
    s.path('M386,142 L386,216 L84,216 L84,230', head=True)

    s.section(24, 322, '改一个属性，触发到哪一步')
    s.chip(24, 340, 200, 40, 'left / top / width → 布局 + 绘制', kind='warn', size=9.5)
    s.chip(240, 340, 176, 40, 'color / background → 绘制', kind='soft', size=9.5)
    s.chip(432, 340, 224, 40, 'transform / opacity → 仅合成', kind='ok', size=9.5)

    s.label(24, 408, '动画用 transform 做位移，不要用 top/left：前者只走合成，后者每帧重排整棵子树。',
            size=9.5, anchor='start', fill=MUTED)
    s.label(24, 428, '读 offsetHeight / getBoundingClientRect 会强制同步布局：先批量读，再批量写。',
            size=9.5, anchor='start', fill=MUTED)
    s.label(24, 450, '样式表放 head、入口脚本用 defer / type=module——这两条是首屏最大的免费收益。',
            size=9.5, anchor='start', fill=FAINT)
    return s


DIAGRAMS = {
    'http-idempotency': http_idempotency,
    'jwt-structure': jwt_structure,
    'sse-connection-lifecycle': sse_connection_lifecycle,
    'browser-render-pipeline': browser_render_pipeline,
}
