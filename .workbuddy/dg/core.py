# -*- coding: utf-8 -*-
"""课时图示生成器：统一视觉语言的极简 SVG 布局工具。"""
import html

W = 680


def esc(s):
    return html.escape(str(s), quote=True)


class Svg:
    def __init__(self, slug, h):
        self.slug = slug
        self.h = h
        self.parts = []

    # ---------- 基础图元 ----------
    def raw(self, s):
        self.parts.append(s)
        return self

    def label(self, x, y, text, size=11, fill='var(--dg-muted)', anchor='middle',
              weight=500, mono=False, opacity=None, ls=None, halo=False, rotate=None):
        style = 'fill:%s' % fill
        if mono:
            style += ';font-family:var(--font-mono)'
        if opacity:
            style += ';opacity:%s' % opacity
        if ls:
            style += ';letter-spacing:%s' % ls
        if halo:
            # 文字压在连线/箭头上时，用背景色描边把线「擦」掉，避免穿字
            style += ';paint-order:stroke;stroke:var(--dg-halo);stroke-width:3.4;stroke-linejoin:round'
        tr = ' transform="rotate(%s %s %s)"' % (rotate, x, y) if rotate is not None else ''
        self.parts.append(
            '<text x="%s" y="%s" font-size="%s" font-weight="%s" text-anchor="%s" style="%s"%s>%s</text>'
            % (x, y, size, weight, anchor, style, tr, esc(text)))
        return self

    def box(self, x, y, w, h, title='', subs=(), kind='plain', rx=10, align='center',
            tsize=12.5, ssize=11, dashed=False, pad=0, mono=False):
        fills = {
            'plain': ('var(--dg-fill)', 'var(--dg-line)'),
            'soft': ('var(--dg-fill2)', 'var(--dg-line)'),
            'accent': ('var(--dg-accent)', 'var(--dg-accent-line)'),
            'warn': ('var(--dg-warn)', 'var(--dg-warn-line)'),
            'ok': ('var(--dg-ok)', 'var(--dg-ok-line)'),
            'ghost': ('none', 'var(--dg-line-strong)'),
        }[kind]
        da = ' stroke-dasharray="4 4"' if dashed else ''
        self.parts.append(
            '<rect x="%s" y="%s" width="%s" height="%s" rx="%s" style="fill:%s;stroke:%s;stroke-width:1.2"%s/>'
            % (x, y, w, h, rx, fills[0], fills[1], da))
        lines = []
        if title:
            lines.append((title, tsize, 'var(--dg-ink)', 600))
        for s in subs:
            lines.append((s, ssize, 'var(--dg-muted)', 500))
        total = 0
        for i, (t, sz, c, wt) in enumerate(lines):
            total += sz * 1.45 if i else sz * 1.35
        cy = y + h / 2 - total / 2 + (tsize * 0.95)
        tx = x + w / 2 if align == 'center' else x + 12
        anc = 'middle' if align == 'center' else 'start'
        for i, (t, sz, c, wt) in enumerate(lines):
            step = tsize * 1.35 if i == 0 else ssize * 1.45
            if i:
                cy += step if i > 1 else (tsize * 0.7 + ssize * 1.15)
            if i == 0:
                cy = y + h / 2 - total / 2 + tsize * 0.92
            self.label(tx, cy, t, size=sz, fill=c, anchor=anc, weight=wt, mono=mono)
        return self

    def arrow(self, x1, y1, x2, y2, dashed=False, color='var(--dg-line-strong)', width=1.4,
              head=True, both=False):
        da = ' stroke-dasharray="5 4"' if dashed else ''
        mk = ' marker-end="url(#ar-%s)"' % self.slug if head else ''
        mk2 = ' marker-start="url(#ar-%s)"' % self.slug if both else ''
        self.parts.append(
            '<path d="M%s,%s L%s,%s" style="fill:none;stroke:%s;stroke-width:%s"%s%s%s/>'
            % (x1, y1, x2, y2, color, width, da, mk, mk2))
        return self

    def path(self, d, dashed=False, color='var(--dg-line-strong)', width=1.4, head=True,
             both=False):
        da = ' stroke-dasharray="5 4"' if dashed else ''
        mk = ' marker-end="url(#ar-%s)"' % self.slug if head else ''
        mk2 = ' marker-start="url(#ar-%s)"' % self.slug if both else ''
        self.parts.append(
            '<path d="%s" style="fill:none;stroke:%s;stroke-width:%s"%s%s%s/>'
            % (d, color, width, da, mk, mk2))
        return self

    def chip(self, x, y, w, h, text, kind='soft', size=10.5, fill=None, mono=False):
        fills = {
            'plain': ('var(--dg-fill)', 'var(--dg-line)', 'var(--dg-muted)'),
            'soft': ('var(--dg-fill2)', 'var(--dg-line)', 'var(--dg-muted)'),
            'accent': ('var(--dg-accent)', 'var(--dg-accent-line)', 'var(--dg-accent-ink)'),
            'warn': ('var(--dg-warn)', 'var(--dg-warn-line)', 'var(--dg-warn-ink)'),
            'ok': ('var(--dg-ok)', 'var(--dg-ok-line)', 'var(--dg-ok-ink)'),
        }[kind]
        self.parts.append(
            '<rect x="%s" y="%s" width="%s" height="%s" rx="%s" style="fill:%s;stroke:%s"/>'
            % (x, y, w, h, min(h / 2, 9), fills[0], fills[1]))
        self.label(x + w / 2, y + h / 2 + size * 0.36, text, size=size, fill=fill or fills[2],
                   weight=500, mono=mono)
        return self

    def badge(self, cx, cy, n, r=9, kind='accent'):
        fills = {'accent': ('var(--dg-accent)', 'var(--dg-accent-line)', 'var(--dg-accent-ink)'),
                 'warn': ('var(--dg-warn)', 'var(--dg-warn-line)', 'var(--dg-warn-ink)'),
                 'ok': ('var(--dg-ok)', 'var(--dg-ok-line)', 'var(--dg-ok-ink)')}[kind]
        self.parts.append('<circle cx="%s" cy="%s" r="%s" style="fill:%s;stroke:%s"/>'
                          % (cx, cy, r, fills[0], fills[1]))
        self.label(cx, cy + 4, str(n), size=10.5, fill=fills[2], weight=700)
        return self

    def section(self, x, y, text, anchor='start'):
        self.label(x, y, text, size=9.5, fill='var(--dg-faint)', anchor=anchor,
                   weight=700, ls='0.12em')
        return self

    def render(self):
        head = (
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" role="img" '
            'width="100%%" preserveAspectRatio="xMidYMid meet" style="display:block">'
            '<defs><marker id="ar-%s" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6.5" '
            'markerHeight="6.5" orient="auto-start-reverse">'
            '<path d="M0,0 L10,5 L0,10 z" style="fill:var(--dg-line-strong)"/></marker></defs>'
            % (W, self.h, self.slug))
        return head + ''.join(self.parts) + '</svg>'
