# -*- coding: utf-8 -*-
"""抽取各章高频题目标题（问号结尾或典型考点），供加深课纲用。"""
from pathlib import Path
import re, html, json
from collections import OrderedDict

text = Path(r'C:\Users\Administrator\Downloads\Java大厂面试专题_知识库.html').read_text(
    encoding='utf-8', errors='replace')

def clean(s):
    s = re.sub(r'<[^>]+>', '', s)
    return re.sub(r'\s+', ' ', html.unescape(s)).strip()

out = OrderedDict()
for chunk in re.split(r'(?=<section class="chapter" id="ch-)', text):
    m = re.match(r'<section class="chapter" id="(ch-\d+)"', chunk)
    if not m:
        continue
    hm = re.search(r'<h2>(.*?)</h2>', chunk)
    title = clean(hm.group(1)) if hm else m.group(1)
    qs = []
    seen = set()
    for nt in re.findall(r'<div class="note-head">.*?<h3>(.*?)</h3>', chunk, re.S):
        t = clean(nt)
        if not t or t in seen or len(t) < 4:
            continue
        # keep question-like or known topic keywords
        if ('？' in t or '?' in t or any(k in t for k in (
            '穿透', '击穿', '雪崩', '布隆', '双写', '持久化', '分布式锁', '主从', '哨兵',
            '索引', '事务', 'MVCC', '慢查询', '覆盖', '回表',
            'AOP', '循环依赖', '事务失效', 'Bean', 'MyBatis',
            '雪崩', '熔断', '降级', '限流', 'CAP', '幂等', 'Seata',
            '死信', '堆积', '确认',
            'HashMap', 'ConcurrentHashMap', '线程池', 'AQS', 'volatile', '死锁',
            'GC', '堆', '元空间', '类加载',
            '设计模式', '秒杀',
        ))):
            seen.add(t)
            qs.append(t)
    out[title] = qs
    print(f'\n# {title} ({len(qs)})')
    for q in qs[:25]:
        print(' -', q)

Path('kb_questions.json').write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding='utf-8')
