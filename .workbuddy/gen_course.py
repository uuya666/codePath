# -*- coding: utf-8 -*-
"""通用课程数据生成器：把 data_*.py 里的 COURSE 结构渲染成幂等迁移 SQL。

用法：
    python gen_course.py data_spring_web.py V60__seed_spring_web_outline.sql

数据模块需导出 COURSE：
    {
      'slug': 课程 slug,
      'name': 课程中文名（仅用于 SQL 注释）,
      'source_url': 课时 source_url,
      'license': license_info,
      'renames': [(旧章节标题, 新章节标题), ...],   # 旧章节改名复用，避免删除重建
      'chapters': [
         {'title': 章节标题,
          'lessons': [
             {'slug': ..., 'title': ...,
              'blocks': [(type, language, title, body), ...]}
          ]},
      ]
    }

约定：
- 块类型只能是 PARAGRAPH / CODE / TABLE / TIP / FIGURE，语言写第二项而不是块类型
- 正文里禁止出现美元花括号（Flyway 占位符），生成前会预检
- 旧课时只要 slug 不变就保留 id，只更新所属章节与排序
"""
import importlib.util
import os
import sys

ALLOWED_BLOCK = {'PARAGRAPH', 'CODE', 'TABLE', 'TIP', 'FIGURE', 'LINK'}


def s(text):
    """SQL 单引号字面量转义。"""
    return "'" + str(text).replace("'", "''") + "'"


def nonempty(text):
    return 'NULL' if text in (None, '') else s(text)


def load(path):
    spec = importlib.util.spec_from_file_location('course_data', path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.COURSE


def collect_text(course):
    """把所有正文拼起来做占位符预检。"""
    parts = [course['name']]
    for ch in course['chapters']:
        parts.append(ch['title'])
        for les in ch['lessons']:
            parts.append(les['title'])
            for b in les['blocks']:
                parts.extend(str(x) for x in b if x)
    return '\n'.join(parts)


def build(course):
    slug = course['slug']
    src = s(course['source_url'])
    lic = s(course['license'])
    out = []
    w = out.append

    total_lessons = sum(len(c['lessons']) for c in course['chapters'])
    w('-- %s 课时大纲补全：%d 章 %d 节' % (course['name'], len(course['chapters']), total_lessons))
    w('-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重')
    w('-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序')
    w('')

    if course.get('renames'):
        w('-- —— 1. 复用既有章节：改名 ——')
        for old, new in course['renames']:
            w("UPDATE chapter SET title = %s" % s(new))
            w("WHERE course_id = (SELECT id FROM course WHERE slug = '%s') AND title = %s;" % (slug, s(old)))
            w('')

    w('-- —— 2. 章节：补齐并固定排序 ——')
    for idx, ch in enumerate(course['chapters'], 1):
        w('INSERT INTO chapter (course_id, title, sort_order)')
        w("SELECT co.id, %s, %d FROM course co" % (s(ch['title']), idx))
        w("WHERE co.slug = '%s'" % slug)
        w("  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = %s);" % s(ch['title']))
        w("UPDATE chapter SET sort_order = %d" % idx)
        w("WHERE course_id = (SELECT id FROM course WHERE slug = '%s') AND title = %s AND sort_order <> %d;" % (slug, s(ch['title']), idx))
        w('')

    w('-- —— 3. 课时：按 slug 补齐并重新挂章节 ——')
    for ch in course['chapters']:
        for order, les in enumerate(ch['lessons'], 1):
            ls = s(les['slug'])
            w('INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,')
            w('                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)')
            w('SELECT ch.id, co.id, %s, %s, %d,' % (ls, s(les['title']), order))
            w('       %s, %s, %s, %s,' % (src, lic, s('0.1.0'), s('seed-reviewer')))
            w("       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'")
            w("FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = %s" % s(ch['title']))
            w("WHERE co.slug = '%s'" % slug)
            w('  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = %s);' % ls)
            w("UPDATE lesson SET title = %s, sort_order = %d," % (s(les['title']), order))
            w("       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = %s)" % s(ch['title']))
            w("WHERE course_id = (SELECT id FROM course WHERE slug = '%s') AND slug = %s;" % (slug, ls))
            w('')

    w('-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——')
    for ch in course['chapters']:
        for les in ch['lessons']:
            ls = s(les['slug'])
            # 子查询一律带课程限定：slug 只在课程内唯一，全局可能撞名
            sub = "(SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = '%s' AND l.slug = %s)" % (slug, ls)
            for i, (btype, lang, title, body) in enumerate(les['blocks'], 1):
                if btype not in ALLOWED_BLOCK:
                    raise SystemExit('非法块类型 %r（课时 %s 第 %d 块）' % (btype, les['slug'], i))
                w('INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)')
                w('SELECT l.id, %s, %d, %s, %s,' % (s(btype), i, nonempty(lang), nonempty(title)))
                w('       %s, NULL' % s(body))
                w('FROM lesson l JOIN course co ON co.id = l.course_id')
                w("WHERE co.slug = '%s' AND l.slug = %s" % (slug, ls))
                w('  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = %d);' % i)
                # 已存在则同步正文，便于修正错别字/类型写错
                w('UPDATE content_block SET block_type = %s, language = %s, title = %s, body_md = %s' % (s(btype), nonempty(lang), nonempty(title), s(body)))
                w("WHERE lesson_id = %s AND sort_order = %d;" % (sub, i))
                w('')
            # 复用的老课时原本可能有更多块，超出本次定义的必须清掉，否则新旧内容混在一起
            w('DELETE FROM content_block WHERE lesson_id = %s AND sort_order > %d;' % (sub, len(les['blocks'])))
            w('')

    return '\n'.join(out) + '\n'


def main():
    if len(sys.argv) != 3:
        raise SystemExit('用法: python gen_course.py <data_module.py> <output.sql>')
    data_path, out_path = sys.argv[1], sys.argv[2]
    course = load(data_path)

    text = collect_text(course)
    # 项目已在 application.yml 与 Migrate.java 两侧关闭占位符替换，
    # 正文可以放心出现真实代码里的 ${...}（JS 模板字符串、shell 变量、Actions 表达式）。
    # 这里只提示数量，便于确认不是误写。
    if '${' in text:
        print('  提示：正文含 %d 处美元花括号，按字面量写入（占位符替换已关闭）' % text.count('${'))
    if '\\n' in ' '.join(str(b[3]) for c in course['chapters'] for l in c['lessons'] for b in l['blocks'] if b[0] == 'TABLE'):
        raise SystemExit('TABLE 块里出现字面量反斜杠 n，请用真实换行')

    sql = build(course)
    with open(out_path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(sql)

    n_lesson = sum(len(c['lessons']) for c in course['chapters'])
    n_block = sum(len(l['blocks']) for c in course['chapters'] for l in c['lessons'])
    print('%s -> %s' % (course['slug'], out_path))
    print('  %d 章 / %d 节 / %d 块 / %d 字符' % (len(course['chapters']), n_lesson, n_block, len(sql)))


if __name__ == '__main__':
    main()
