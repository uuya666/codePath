# -*- coding: utf-8 -*-
"""从知识库 HTML 抽取各章笔记标题（仅作大纲参考，不导出正文）。"""
from pathlib import Path
import re
import html
import json
from collections import OrderedDict

p = Path(r'C:\Users\Administrator\Downloads\Java大厂面试专题_知识库.html')
text = p.read_text(encoding='utf-8', errors='replace')


def clean(s):
    s = re.sub(r'<[^>]+>', '', s)
    s = html.unescape(s)
    return re.sub(r'\s+', ' ', s).strip()


chapters = re.split(r'(?=<section class="chapter" id="ch-)', text)
out = OrderedDict()
for chunk in chapters:
    m = re.match(r'<section class="chapter" id="(ch-[^"]+)"', chunk)
    if not m:
        continue
    cid = m.group(1)
    hm = re.search(r'<div class="chapter-head">.*?<h2>(.*?)</h2>', chunk, re.S)
    if not hm:
        continue
    title = clean(hm.group(1))
    notes = []
    seen = set()
    for nt in re.findall(r'<div class="note-head">.*?<h3>(.*?)</h3>', chunk, re.S):
        t = clean(nt)
        if not t or t in seen:
            continue
        if t.startswith('第 ') and '图示' in t:
            continue
        if t.endswith('篇') and len(t) < 20 and '面试题' not in t and '准备' not in t:
            # deck cover pages like "Redis篇"
            if re.match(r'^\d{2}-', t) or t in ('Redis篇', 'MySQL篇'):
                continue
        seen.add(t)
        notes.append(t)
    out[cid] = {'title': title, 'notes': notes}
    print(f'\n# {title} ({len(notes)} unique titles)')
    for n in notes[:40]:
        print(' -', n)
    if len(notes) > 40:
        print(f' - … +{len(notes)-40}')

Path('kb_topics.json').write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding='utf-8')
print('\nWrote kb_topics.json')
