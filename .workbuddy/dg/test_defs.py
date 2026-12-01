# -*- coding: utf-8 -*-
"""测试与质量相关的图示：分层与反馈成本。"""
from core import Svg

MUTED = 'var(--dg-muted)'
FAINT = 'var(--dg-faint)'


def test_layers_cost():
    s = Svg('test-layers', 452)
    s.section(24, 22, '柱子高度 = 测试数量。越靠右越接近真实，也越慢越脆')

    base = 264
    bars = [
        (96, 172, '单元测试', '数百条', '< 1 ms', '分支、边界、算法'),
        (248, 112, '切片测试', '数十条', '1~2 s', '参数绑定、序列化'),
        (400, 74, '集成测试', '数十条', '5~20 s', 'SQL、事务、过滤器'),
        (552, 36, '端到端', '个位数', '分钟级', '跨系统连通性'),
    ]

    s.raw('<line x1="60" y1="%d" x2="620" y2="%d" '
          'style="stroke:var(--dg-line-strong);stroke-width:1.2"/>' % (base, base))

    for x, h, name, count, cost, catches in bars:
        top = base - h
        s.raw('<rect x="%d" y="%d" width="96" height="%d" rx="6" '
              'style="fill:var(--dg-accent-line);fill-opacity:.26;'
              'stroke:var(--dg-accent-line);stroke-width:1.2"/>' % (x, top, h))
        s.label(x + 48, top - 11, count, size=10, fill=MUTED, weight=600)
        s.label(x + 48, base + 22, name, size=11.5, fill='var(--dg-ink)', weight=600)
        s.label(x + 48, base + 42, cost, size=10, fill=MUTED, mono=True)
        s.label(x + 48, base + 61, catches, size=9.5, fill=FAINT)

    s.box(24, 350, 632, 80, kind='plain', rx=8)
    s.label(40, 372, '怎么用这张图', size=11, anchor='start', weight=700)
    s.label(40, 394, '· 能在下层发现的 bug，不要留到上层——同一条用例的耗时差三个数量级。',
            size=9.5, anchor='start', fill=MUTED)
    s.label(40, 414, '· 上层只覆盖「跨系统的连通性」：网关路由、token 透传、部署配置、CDN 缓存。',
            size=9.5, anchor='start', fill=MUTED)
    return s


DIAGRAMS = {
    'test-layers-cost': test_layers_cost,
}
