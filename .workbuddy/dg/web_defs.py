# -*- coding: utf-8 -*-
"""Spring MVC 请求链路等 Web 层图示。"""
from core import Svg

MUTED = 'var(--dg-muted)'
FAINT = 'var(--dg-faint)'


def spring_mvc_request_flow():
    s = Svg('spring-mvc', 648)

    s.section(24, 24, '一次请求自上而下穿过 Spring MVC')

    col_x, col_w = 250, 180

    # 主链路：请求侧
    nodes = [
        (40, 46, '浏览器 / curl', 'plain'),
        (112, 46, 'Tomcat 线程池', 'plain'),
        (184, 46, 'Filter 链', 'soft'),
        (256, 52, 'DispatcherServlet', 'accent'),
        (334, 46, 'HandlerMapping → Adapter', 'soft'),
        (406, 46, 'Controller 方法', 'soft'),
        (478, 46, 'HttpMessageConverter', 'soft'),
        (550, 46, 'HTTP 响应', 'ok'),
    ]
    for y, h, title, kind in nodes:
        s.box(col_x, y, col_w, h, title, kind=kind, tsize=11.5)

    for i in range(len(nodes) - 1):
        y = nodes[i][0] + nodes[i][1]
        s.arrow(col_x + col_w / 2, y, col_x + col_w / 2, nodes[i + 1][0])

    # 左侧：每一步发生了什么
    notes = [
        (63, '① 一个普通的 HTTP 请求'),
        (135, '② 每个请求占一个线程'),
        (207, '③ 这里读 body 会把它读空'),
        (282, '④ 前端控制器：分派一切'),
        (357, '⑤ 绑定参数并校验，失败即 400'),
        (429, '⑥ 业务代码从这里开始'),
        (501, '⑦ 序列化成 JSON 写出'),
        (573, '⑧ 状态码 + 响应体'),
    ]
    for y, text in notes:
        s.label(col_x - 14, y, text, size=10, anchor='end', fill=MUTED)

    # 右侧：异常分支
    s.path('M430,282 L520,282 L520,340', head=True)
    s.box(452, 340, 208, 52, 'HandlerExceptionResolver', ['@RestControllerAdvice'], kind='warn',
          tsize=10.5, ssize=9)
    s.arrow(556, 392, 556, 550)
    s.box(452, 550, 208, 46, '错误响应 4xx / 5xx', kind='warn', tsize=11)
    s.label(444, 272, '任意一步抛异常', size=9, anchor='start', fill=FAINT)

    s.label(452, 424, '异常从哪来', size=10, anchor='start', weight=700, fill=MUTED)
    for y, text in ((444, '· JSON 反序列化失败'),
                    (462, '· 参数校验未通过'),
                    (480, '· 业务异常 BizException'),
                    (498, '· 未捕获的运行时异常')):
        s.label(452, y, text, size=9.5, anchor='start', fill=FAINT)

    s.label(24, 628,
            'Filter 与响应写出阶段抛出的异常不进 @RestControllerAdvice —— 这两处要各自兜底。',
            size=9.5, anchor='start', fill=FAINT)
    return s




def sql_join_types():
    s = Svg('sql-join', 372)
    s.section(24, 24, '两个圆代表两张表的行，着色部分就是结果集')

    panels = [
        ('INNER JOIN', '只留匹配', 'inner'),
        ('LEFT JOIN', '左表全留', 'left'),
        ('RIGHT JOIN', '右表全留', 'right'),
        ('FULL JOIN', '两边都留', 'full'),
    ]
    acc = ('fill:var(--dg-accent-line);fill-opacity:.34;'
           'stroke:var(--dg-accent-line);stroke-width:1.4')

    for i, (title, sub, kind) in enumerate(panels):
        x = 24 + i * 156
        s.box(x, 54, 132, 152, kind='plain', rx=10)
        s.label(x + 66, 78, title, size=10.5, weight=700, fill='var(--dg-ink)')
        cx1, cx2, cy, r = x + 49, x + 83, 133, 30
        base = ('<circle cx="%s" cy="%s" r="%s" style="fill:var(--dg-fill);'
                'stroke:var(--dg-line-strong);stroke-width:1.2"/>')
        s.raw(base % (cx1, cy, r))
        s.raw(base % (cx2, cy, r))
        clip = 'jn-%s-%d' % (kind, i)
        if kind == 'inner':
            s.raw('<defs><clipPath id="%s"><circle cx="%s" cy="%s" r="%s"/></clipPath></defs>'
                  % (clip, cx1, cy, r))
            s.raw('<g clip-path="url(#%s)"><circle cx="%s" cy="%s" r="%s" style="%s"/></g>'
                  % (clip, cx2, cy, r, acc))
        elif kind == 'left':
            s.raw('<circle cx="%s" cy="%s" r="%s" style="%s"/>' % (cx1, cy, r, acc))
        elif kind == 'right':
            s.raw('<circle cx="%s" cy="%s" r="%s" style="%s"/>' % (cx2, cy, r, acc))
        else:
            s.raw('<circle cx="%s" cy="%s" r="%s" style="%s"/>' % (cx1, cy, r, acc))
            s.raw('<circle cx="%s" cy="%s" r="%s" style="%s"/>' % (cx2, cy, r, acc))
        s.label(cx1 - 17, cy + 4, 'A', size=9, fill='var(--dg-muted)')
        s.label(cx2 + 17, cy + 4, 'B', size=9, fill='var(--dg-muted)')
        s.label(x + 66, 192, sub, size=9.5, fill=MUTED)

    s.box(24, 226, 632, 120, kind='plain', rx=8)
    s.label(40, 246, '怎么选', size=11, anchor='start', weight=700)
    s.label(40, 268, '· 大多数关联查询用 INNER：只要两边都对得上的数据。', size=10, anchor='start', fill=MUTED)
    s.label(40, 288, '· 主表必须出现时用 LEFT：「查用户及其订单」，没下过单也要把用户列出来。', size=10, anchor='start', fill=MUTED)
    s.label(40, 308, '· 找差异用 LEFT + IS NULL：能找出「有用户但没订单」，比 NOT IN 安全（NOT IN 遇 NULL 会返回空集）。', size=10, anchor='start', fill=MUTED)
    s.label(40, 328, '· 过滤右表的条件写在 ON 里；写进 WHERE 会把 LEFT JOIN 悄悄退化成 INNER。', size=10, anchor='start', fill=MUTED)
    return s


DIAGRAMS = {
    'spring-mvc-request-flow': spring_mvc_request_flow,
    'sql-join-types': sql_join_types,
}
