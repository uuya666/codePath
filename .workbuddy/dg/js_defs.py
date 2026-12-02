# -*- coding: utf-8 -*-
"""JS / Node 抽象概念图示。"""
from core import Svg

MUTED = 'var(--dg-muted)'


def js_event_loop():
    s = Svg('js-loop', 296)
    s.section(24, 26, '一轮事件循环的四个动作，按顺序走')
    row = [
        (24, '同步代码', ['逐行执行', '遇异步只登记']),
        (194, '调用栈', ['栈空 = 本轮', '同步执行完']),
        (364, '微任务队列', ['Promise.then', 'queueMicrotask']),
        (534, '宏任务队列', ['setTimeout', 'IO / 事件']),
    ]
    for x, t, subs in row:
        s.box(x, 46, 120, 78, t, subs, kind='soft' if x != 364 else 'accent', tsize=12, ssize=9)
    for x, lab in ((144, '入栈'), (314, '清空'), (484, '取一个')):
        s.arrow(x, 85, x + 50, 85)
        s.label(x + 25, 79, lab, size=9, fill='var(--dg-faint)', halo=True)

    # 回环：宏任务执行完 → 回到「栈空判定」
    s.path('M594,124 L594,168 L84,168 L84,126', dashed=True)
    s.label(340, 186, '回调入栈执行完 → 重新判断栈是否为空：先清微任务，再取下一个宏任务', size=10)

    # 示例
    s.box(24, 212, 632, 66, kind='plain', rx=8, pad=1)
    s.label(40, 230, '示例：console.log(1); setTimeout(()=>log(2)); Promise.resolve().then(()=>log(3)); log(4)', size=10, anchor='start', mono=True, fill=MUTED)
    for i, (txt, kind) in enumerate((('同步 → 1, 4', 'soft'), ('微任务 → 3', 'accent'), ('宏任务 → 2', 'warn'))):
        s.chip(40 + i * 202, 242, 186, 26, txt, kind=kind, size=10.5)
    return s


def js_prototype_chain():
    s = Svg('js-proto', 300)
    s.section(24, 26, '属性查找沿 __proto__ 逐级向上，命中即停')
    nodes = [
        (24, 'obj', ['自有：name = "Ada"'], 12),
        (194, 'Person.prototype', ['greet()', 'constructor → Person'], 10.5),
        (364, 'Object.prototype', ['toString()', 'hasOwnProperty()'], 10.5),
        (534, 'null', ['终点：再没有可查的'], 12),
    ]
    for i, (x, t, subs, ts) in enumerate(nodes):
        kind = 'accent' if i == 0 else ('ghost' if i == 3 else 'soft')
        s.box(x, 62, 120, 80, t, subs, kind=kind, tsize=ts, ssize=9)
    for x in (144, 314, 484):
        s.arrow(x, 102, x + 50, 102)
        s.label(x + 25, 96, '__proto__', size=8, fill='var(--dg-faint)', halo=True)
    for cx, n, note in ((84, 1, '找 name，命中'), (254, 2, '找 greet'), (424, 3, '找 toString'), (594, 4, '都没有 → undefined')):
        s.badge(cx, 156, n)
        s.label(cx, 180, note, size=9.5)

    s.box(24, 206, 632, 74, kind='plain', rx=8)
    s.label(40, 226, '两个容易搞反的点', size=11, anchor='start', weight=700)
    s.label(40, 246, '① 读属性走原型链；给实例赋值（obj.age = 1）只会在实例上新建自有属性，把同名的原型属性「遮住」。', size=10, anchor='start', fill=MUTED)
    s.label(40, 265, '② 修改 Person.prototype.greet 会影响所有实例；用 class 时方法本来就挂在 prototype 上，不占实例内存。', size=10, anchor='start', fill=MUTED)
    return s


def node_event_loop():
    s = Svg('node-loop', 452)
    s.section(24, 26, 'libuv 的六个阶段，按顺序各跑一遍')
    phases = ['timers', 'pending callbacks', 'idle / prepare', 'poll', 'check', 'close callbacks']
    descs = ['到期的时间回调', '上一轮推迟的系统回调', '内部使用，业务代码接触不到',
             '等待并处理 IO，可能阻塞在这里', 'setImmediate', 'socket 关闭等']
    y = 52
    for i, (name, desc) in enumerate(zip(phases, descs)):
        kind = 'warn' if name == 'poll' else ('soft' if i % 2 == 0 else 'plain')
        s.box(96, y, 300, 42, name, [desc], kind=kind, tsize=12, ssize=9.5)
        y += 54

    # 左侧回环：最后一阶段跑完回到 timers
    s.path('M96,73 L60,73', dashed=True, head=False, color='var(--dg-line)')
    s.path('M96,343 L60,343', dashed=True, head=False, color='var(--dg-line)')
    s.path('M60,343 L60,73', dashed=True, color='var(--dg-line-strong)')
    s.label(38, 208, '下一轮', size=9, rotate=-90, fill='var(--dg-faint)')

    # 右上方：阶段之间清空微任务
    s.box(432, 52, 224, 140, kind='accent')
    s.label(444, 74, '阶段之间', size=11, anchor='start', weight=700, fill='var(--dg-accent-ink)')
    s.label(444, 96, '每个阶段结束后都清空：', size=9, anchor='start', fill=MUTED)
    s.label(444, 116, '① process.nextTick 队列', size=9, anchor='start', fill=MUTED)
    s.label(444, 136, '② Promise 微任务队列', size=9, anchor='start', fill=MUTED)
    s.label(444, 160, '两个都空才进入下一阶段', size=9, anchor='start', fill='var(--dg-faint)')
    s.label(444, 178, '所以微任务永远先于宏任务', size=9, anchor='start', fill='var(--dg-faint)')

    # poll 是唯一的阻塞点
    s.arrow(396, 235, 424, 235, color='var(--dg-warn-line)', head=False)
    s.label(428, 239, '唯一可能「停住」的地方', size=9.5, anchor='start', fill='var(--dg-warn-ink)')

    s.box(24, 376, 632, 64, kind='plain', rx=8)
    s.label(40, 396, '业务含义', size=11, anchor='start', weight=700)
    s.label(40, 414, '一个慢回调会卡住整条链路：CPU 密集任务放到 worker_threads / 子进程，别直接写在请求处理里。', size=9.5, anchor='start', fill=MUTED)
    s.label(40, 432, 'setTimeout(fn, 0) 最早也要等下一轮 timers；setImmediate 在本轮 check 阶段执行。', size=9.5, anchor='start', fill=MUTED)
    return s


DIAGRAMS = {
    'js-event-loop': js_event_loop,
    'js-prototype-chain': js_prototype_chain,
    'node-event-loop': node_event_loop,
}
