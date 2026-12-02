# -*- coding: utf-8 -*-
"""MySQL 抽象概念图示。"""
from core import Svg

MUTED = 'var(--dg-muted)'


def mysql_btree_cluster():
    s = Svg('my-btree', 404)
    s.section(24, 26, '根页')
    s.section(24, 112, '内部页')
    s.section(24, 200, '叶子页')
    s.box(270, 26, 140, 46, '根页', ['键 30'], kind='accent', tsize=12, ssize=9.5)
    s.box(120, 106, 170, 46, '内部页', ['键 5 | 20'], tsize=11.5, ssize=9.5)
    s.box(390, 106, 170, 46, '内部页', ['键 40 | 60'], tsize=11.5, ssize=9.5)
    s.arrow(320, 72, 230, 106)
    s.arrow(360, 72, 450, 106)

    leaves = [(76, '11 · 22 · 30'), (260, '35 · 42 · 50'), (444, '55 · 60 · 68')]
    for i, (x, keys) in enumerate(leaves):
        s.box(x, 190, 160, 56, '叶页 %d' % (i + 1), [keys], kind='soft', tsize=11, ssize=10)
    s.arrow(170, 152, 150, 190)
    s.arrow(240, 152, 320, 190)
    s.arrow(440, 152, 370, 190)
    s.arrow(500, 152, 524, 190)
    for x in (236, 420):
        s.arrow(x, 218, x + 24, 218, both=True, width=1.2)
    s.label(340, 264, '叶子页之间是双向链表：范围扫描顺着链表走，不用回根页', size=9.5, fill='var(--dg-faint)')

    s.box(24, 284, 632, 104, kind='plain', rx=8)
    s.label(40, 304, '为什么三层就够', size=11, anchor='start', weight=700)
    s.label(40, 324, '· 非叶子页只存「键 + 页号」，一页能放几百上千个键；三层 B+ 树通常能装下千万级数据，查一行只要 3 次页读取。', size=9.5, anchor='start', fill=MUTED)
    s.label(40, 344, '· 聚簇索引的叶子存整行；二级索引的叶子只存「索引列 + 主键」，取其它列必须再按主键查一次（回表）。', size=9.5, anchor='start', fill=MUTED)
    s.label(40, 364, '· 页是 16KB 的读写单位：一次 IO 至少读一页，所以「少读几页」比「少读几个字段」更能决定快慢。', size=9.5, anchor='start', fill=MUTED)
    return s


def mysql_leftmost_prefix():
    s = Svg('my-prefix', 356)
    s.label(24, 26, '索引 idx(a, b, c) 的实际排序', size=11, anchor='start', weight=600)
    for i, (x, t) in enumerate(((24, 'a 第一列'), (176, 'b 第二列'), (328, 'c 第三列'))):
        s.chip(x, 38, 140, 28, t, kind='accent' if i == 0 else 'soft', size=10.5)
    s.arrow(164, 52, 176, 52)
    s.arrow(316, 52, 328, 52)
    s.label(24, 82, '排序规则：先按 a；a 相同再按 b；最后按 c。定位只能从最左列一路往右接。', size=9.5, anchor='start', fill='var(--dg-faint)')

    rows = [
        ('ok', "WHERE a = 1", '用到 a'),
        ('ok', "WHERE a = 1 AND b = 2", '用到 a, b'),
        ('ok', "WHERE a = 1 AND b = 2 AND c = 3", '三列全部参与定位'),
        ('warn', "WHERE a = 1 AND c = 3", '只用到 a；c 无法定位，只能过滤'),
        ('bad', "WHERE b = 2", '跳过最左列 → 全表扫描'),
        ('bad', "WHERE a > 1 AND b = 2", 'a 是范围 → 后面的 b 用不上'),
    ]
    y = 108
    for kind, q, note in rows:
        if kind == 'ok':
            s.badge(34, y + 14, '✓', kind='ok')
        elif kind == 'warn':
            s.badge(34, y + 14, '!', kind='warn')
        else:
            s.badge(34, y + 14, '✕', kind='warn')
        s.label(52, y + 18, q, size=10.5, anchor='start', mono=True)
        s.label(656, y + 18, note, size=9.5, anchor='end', fill=MUTED)
        y += 38
    s.label(24, y + 14, '口诀：最左列必须出现；遇到范围条件（>、<、between、like 前缀通配）之后，后面的列不再用于定位。', size=9.5, anchor='start', fill='var(--dg-faint)')
    return s


def mysql_mvcc():
    s = Svg('my-mvcc', 440)
    s.section(24, 26, '版本链（undo log）')
    versions = [
        ('当前行', "trx_id = 100 · name = 'Ada2'", 'accent'),
        ('undo 版本', "trx_id = 90 · name = 'Ada'", 'plain'),
        ('undo 版本', "trx_id = 80 · name = 'ada'", 'plain'),
    ]
    y = 44
    for t, sub, kind in versions:
        s.box(24, y, 246, 62, t, [sub], kind=kind, tsize=11.5, ssize=9.5, align='start')
        y += 82
    for yy in (106, 188):
        s.arrow(147, yy, 147, yy + 20, color='var(--dg-line-strong)')
        s.label(154, yy + 16, 'roll_ptr', size=8.5, anchor='start', fill='var(--dg-faint)', halo=True)

    s.section(300, 26, 'ReadView')
    s.box(300, 44, 356, 118, 'ReadView（RR：事务开始时建一次）',
          ['m_ids = [90, 100]', 'min_trx_id = 80    max_trx_id = 101',
           '沿版本链往下找，第一个「可见」的版本就是读到的值'],
          kind='soft', tsize=11.5, ssize=10, align='start')
    s.box(300, 180, 356, 132, '可见性判定（按顺序）',
          ['① trx_id < min_trx_id → 已提交，可见',
           '② trx_id ≥ max_trx_id → 事务更晚，不可见',
           '③ trx_id 在 m_ids 里 → 还在活跃，不可见',
           '④ 不在 m_ids 且 < max_trx_id → 可见'],
          kind='plain', tsize=11.5, ssize=10, align='start')

    s.box(24, 328, 632, 96, kind='plain', rx=8)
    s.label(40, 348, 'RC 与 RR 的全部差别，就在这个 ReadView 什么时候建', size=11, anchor='start', weight=700)
    s.label(40, 368, '· READ COMMITTED：每条 SELECT 都新建一次 → 同一事务里两次查询能看到别人新提交的修改（不可重复读）。', size=9.5, anchor='start', fill=MUTED)
    s.label(40, 388, '· REPEATABLE READ（默认）：只在事务第一次读时建一次 → 整个事务看到同一份快照；快照读不加锁，当前读（FOR UPDATE）才读最新。', size=9.5, anchor='start', fill=MUTED)
    s.label(40, 408, '· 长事务会让 undo 链越来越长，旧版本不能清理 → 历史版本堆积，是「长事务拖垮库」的根因之一。', size=9.5, anchor='start', fill=MUTED)
    return s


def mysql_covering():
    s = Svg('my-cover', 356)
    s.label(24, 26, '一条查询的两种走法', size=11, anchor='start', weight=600)
    s.box(24, 40, 632, 46, "SELECT id, name FROM users WHERE name = 'Ada'", kind='soft', tsize=11, ssize=10, mono=True)

    s.arrow(230, 86, 190, 118)
    s.arrow(450, 86, 490, 118)
    s.label(186, 110, '① 二级索引定位', size=9, anchor='end', fill='var(--dg-faint)', halo=True)
    s.label(494, 110, '① 二级索引定位', size=9, anchor='start', fill='var(--dg-faint)', halo=True)

    s.box(24, 120, 292, 76, 'idx_name 叶子：name + 主键 id', ['索引里已经有 name 和 id'], kind='ok', tsize=11.5, ssize=10)
    s.box(364, 120, 292, 76, 'idx_name 叶子：name + 主键 id', ['但 SELECT * 要整行'], kind='warn', tsize=11.5, ssize=10)

    s.arrow(170, 196, 170, 226)
    s.arrow(510, 196, 510, 226)
    s.label(164, 216, '② 结果齐了', size=9, anchor='end', halo=True)
    s.label(516, 216, '② 缺列', size=9, anchor='start', halo=True)

    s.box(24, 228, 292, 74, '直接返回（覆盖索引）', ['不回表：一次索引扫描，无随机 IO', 'EXPLAIN 的 Extra 显示 Using index'], kind='ok', tsize=11.5, ssize=9.5)
    s.box(364, 228, 292, 74, '回表：按 id 再查聚簇索引', ['一页一行，随机 IO；行数多了就是慢查询', 'Extra 显示 Using where 而不是 Using index'], kind='warn', tsize=11.5, ssize=9.5)

    s.label(24, 334, '把常用列拼进联合索引，就能把回表消掉；索引不是越多越好，每多一个索引写就多一次维护。', size=9.5, anchor='start', fill='var(--dg-faint)')
    return s


def mysql_deadlock():
    s = Svg('my-deadlock', 456)
    s.label(24, 26, '两个事务各持一把锁，又互相等对方那把', size=11, anchor='start', weight=600)

    s.box(24, 96, 170, 140, '事务 A', ['UPDATE ... id = 1', '再 UPDATE ... id = 2'], kind='accent', tsize=11.5, ssize=9.5)
    s.box(486, 96, 170, 140, '事务 B', ['UPDATE ... id = 2', '再 UPDATE ... id = 1'], kind='accent', tsize=11.5, ssize=9.5)

    s.chip(270, 118, 140, 34, 'id = 1 行锁', kind='ok')
    s.chip(270, 180, 140, 34, 'id = 2 行锁', kind='ok')

    # 第 1 行：A 拿到 id=1，B 在等 id=1
    s.arrow(194, 135, 270, 135, color='var(--dg-ok-line)')
    s.label(232, 127, '持有', size=9, fill='var(--dg-ok-ink)', halo=True)
    s.arrow(486, 135, 410, 135, color='var(--dg-warn-line)', dashed=True)
    s.label(448, 127, '等待', size=9, fill='var(--dg-warn-ink)', halo=True)

    # 第 2 行：A 在等 id=2，B 拿着 id=2
    s.arrow(194, 197, 270, 197, color='var(--dg-warn-line)', dashed=True)
    s.label(232, 189, '等待', size=9, fill='var(--dg-warn-ink)', halo=True)
    s.arrow(486, 197, 410, 197, color='var(--dg-ok-line)')
    s.label(448, 189, '持有', size=9, fill='var(--dg-ok-ink)', halo=True)

    s.label(340, 258, 'A 等 id=2、B 等 id=1，两边都不放手 → 环形等待 = 死锁', size=10, fill='var(--dg-warn-ink)')

    s.box(24, 276, 632, 76, 'InnoDB 的处理', ['检测到等待成环 → 立刻回滚其中代价较小的事务（undo 量少的那个），报 1213 Deadlock found',
                                              '被回滚的一方要重试整个事务，所以业务代码必须能安全重放'], kind='warn', tsize=11.5, ssize=9.5, align='start')
    s.box(24, 364, 632, 76, '怎么减少', ['固定加锁顺序（都按 id 升序更新）· 事务尽量短，别在事务里调外部接口',
                                        '需要多行锁时用一条按主键排序的批量语句，而不是循环单行更新'], kind='plain', tsize=11.5, ssize=9.5, align='start')
    return s


DIAGRAMS = {
    'mysql-btree-cluster': mysql_btree_cluster,
    'mysql-leftmost-prefix': mysql_leftmost_prefix,
    'mysql-mvcc-isolation': mysql_mvcc,
    'mysql-covering-index': mysql_covering,
    'mysql-deadlock': mysql_deadlock,
}
