# -*- coding: utf-8 -*-
"""生成图示预览页、前端 SVG 资源与 Flyway 迁移 SQL。

用法：
  python build.py            # 预览页 + 资源 + SQL
  python build.py --preview  # 只出预览页
"""
import io
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)

import js_defs
import sql_defs
import arch_defs
import web_defs
import ops_defs
import test_defs
import fe_defs

DIAGRAMS = {}
DIAGRAMS.update(js_defs.DIAGRAMS)
DIAGRAMS.update(sql_defs.DIAGRAMS)
DIAGRAMS.update(arch_defs.DIAGRAMS)
DIAGRAMS.update(web_defs.DIAGRAMS)
DIAGRAMS.update(ops_defs.DIAGRAMS)
DIAGRAMS.update(test_defs.DIAGRAMS)
DIAGRAMS.update(fe_defs.DIAGRAMS)

# 课时挂载点：slug -> (course_slug, lesson_slug, 插在第几块之后, 图下方说明)
ATTACH = {
    'js-event-loop': ('javascript-core', 'js-event-loop', 1, '图 1 · 一轮事件循环里同步、微任务、宏任务的执行顺序'),
    'js-prototype-chain': ('javascript-core', 'js-prototype-chain', 1, '图 1 · 原型链的属性查找路径'),
    'node-event-loop': ('nodejs-server-basics', 'node-event-loop', 1, '图 1 · libuv 的六个阶段与阶段间的微任务清空'),
    'mysql-btree-cluster': ('mysql-index-tuning', 'mysql-btree-cluster', 1, '图 1 · B+ 树的三层结构与叶子链表'),
    'mysql-leftmost-prefix': ('mysql-index-tuning', 'mysql-leftmost-prefix', 1, '图 1 · 联合索引的最左前缀匹配矩阵'),
    'mysql-mvcc-isolation': ('mysql-index-tuning', 'mysql-mvcc-isolation', 1, '图 1 · 版本链与 ReadView 的可见性判定'),
    'mysql-covering-index': ('mysql-index-tuning', 'mysql-covering-index', 1, '图 1 · 覆盖索引与回表两条路径'),
    'mysql-deadlock': ('mysql-index-tuning', 'mysql-deadlock', 1, '图 1 · 两个事务的环形等待'),
    'rag-pipeline': ('rag-agent-basics', 'rag-pipeline', 1, '图 1 · RAG 的离线索引与在线查询两条链路'),
    'agent-tool-loop': ('rag-agent-basics', 'agent-tool-loop', 1, '图 1 · Agent 的工具调用回路与退出条件'),
    'sse-event-format': ('sse-stream-basics', 'sse-event-format', 1, '图 1 · SSE 的消息时序与断线续传'),
    'image-and-container': ('docker-deploy-basics', 'image-and-container', 1, '图 1 · 镜像层与容器可写层'),
    'jvm-memory-structure': ('java-backend-basics', 'jvm-memory-structure', 1, '图 1 · JVM 运行时数据区与对象分配路径'),
    'ci-min-pipeline': ('git-ci-basics', 'ci-min-pipeline', 1, '图 1 · 最小可用流水线的六个阶段'),
    'cache-aside-pattern': ('redis-cache-basics', 'cache-aside-pattern', 1, '图 1 · Cache-Aside 的读写路径'),
    'spring-mvc-request-flow': ('spring-web-basics', 'spring-dispatcher-servlet', 1, '图 1 · 一次 HTTP 请求穿过 Filter、DispatcherServlet 与消息转换器的顺序'),
    'observability-pillars': ('observability-basics', 'logs-metrics-traces', 1, '图 1 · 日志、指标、链路三种视角与同一个 traceId 的关系'),
    'mq-delivery-lifecycle': ('mq-basics', 'mq-delivery-semantics', 1, '图 1 · 一条消息的投递、重试、死信与重放路径'),
    'test-layers-cost': ('junit-basics', 'test-pyramid', 1, '图 1 · 四层测试的数量、耗时与各自最擅长抓的问题'),
    'sql-join-types': ('sql-jpa-basics', 'sql-join-types', 1, '图 1 · 四种 JOIN 各自保留哪部分行'),
    'http-idempotency': ('http-rest-basics', 'http-idempotency', 1, '图 1 · 同一次重试在幂等与非幂等方法上的不同结果'),
    'jwt-structure': ('api-auth-basics', 'jwt-structure', 1, '图 1 · JWT 的三段结构与服务端四步校验'),
    'sse-connection-lifecycle': ('sse-stream-basics', 'sse-reconnect', 1, '图 1 · 一条 SSE 连接的建立、心跳、断线与游标续传'),
    'browser-render-pipeline': ('frontend-web-basics', 'browser-render-pipeline', 1, '图 1 · 从 HTML 到像素的渲染流水线'),
}

CSS = """
:root{
  --dg-fill:#ffffff; --dg-fill2:#f6f8fc; --dg-line:#d9dfea; --dg-line-strong:#b9c3d6;
  --dg-ink:#0d1017; --dg-muted:#5d6675; --dg-faint:#8d94a3; --dg-halo:#fbfbfd;
  --dg-accent:#eef3ff; --dg-accent-line:#8ba4f7; --dg-accent-ink:#1c4ed8;
  --dg-warn:#fff6e8; --dg-warn-line:#dda94e; --dg-warn-ink:#8a5a05;
  --dg-ok:#f1faf4; --dg-ok-line:#7fc39c; --dg-ok-ink:#1f7a4f;
  --font-sans:"Plus Jakarta Sans",-apple-system,"PingFang SC","Microsoft YaHei",sans-serif;
  --font-mono:"JetBrains Mono",ui-monospace,Menlo,Consolas,monospace;
}
body[data-theme="dark"]{
  --dg-fill:rgba(255,255,255,.035); --dg-fill2:rgba(255,255,255,.06);
  --dg-line:rgba(255,255,255,.14); --dg-line-strong:rgba(255,255,255,.30);
  --dg-ink:#eef1f8; --dg-muted:#9aa4b8; --dg-faint:#6c7789; --dg-halo:#04060b;
  --dg-accent:rgba(107,134,245,.16); --dg-accent-line:rgba(147,168,255,.55); --dg-accent-ink:#b9c8ff;
  --dg-warn:rgba(212,160,23,.14); --dg-warn-line:rgba(212,160,23,.5); --dg-warn-ink:#e0bc62;
  --dg-ok:rgba(60,184,122,.13); --dg-ok-line:rgba(60,184,122,.45); --dg-ok-ink:#7dd3a8;
}
*{box-sizing:border-box}
body{margin:0;font-family:var(--font-sans);background:var(--dg-bg,#fbfbfd);color:var(--dg-ink)}
body[data-theme="light"]{--dg-bg:#fbfbfd;background:#fbfbfd}
body[data-theme="dark"]{--dg-bg:#04060b;background:#04060b}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:28px;padding:28px}
.cell{background:var(--dg-bg);border:1px solid var(--dg-line);border-radius:16px;padding:18px 20px}
.cell h3{margin:0 0 4px;font-size:13px;letter-spacing:-.2px}
.cell p{margin:0 0 14px;font-size:11px;color:var(--dg-muted)}
figure{margin:0}
figcaption{margin-top:10px;font-size:11px;color:var(--dg-faint)}
"""


def write_preview():
    light = []
    for slug, fn in DIAGRAMS.items():
        svg = fn().render()
        course, lesson, _pos, cap = ATTACH[slug]
        light.append('<div class="cell"><h3>%s</h3><p>%s · %s</p><figure>%s<figcaption>%s</figcaption></figure></div>'
                     % (slug, course, lesson, svg, cap))
    for name, theme in (('preview-light.html', 'light'), ('preview-dark.html', 'dark')):
        html = ('<!doctype html><html><head><meta charset="utf-8"><style>%s</style></head>'
                '<body data-theme="%s"><div class="grid">%s</div></body></html>'
                % (CSS, theme, ''.join(light)))
        io.open(os.path.join(HERE, name), 'w', encoding='utf-8', newline='\n').write(html)
    print('preview ok', len(DIAGRAMS))


def write_assets():
    out = os.path.join(ROOT, 'apps', 'web', 'src', 'assets', 'diagrams')
    os.makedirs(out, exist_ok=True)
    for slug, fn in DIAGRAMS.items():
        io.open(os.path.join(out, slug + '.svg'), 'w', encoding='utf-8', newline='\n').write(fn().render())
    print('assets ok', len(DIAGRAMS), out)


def sql_str(s):
    return "'" + s.replace("'", "''") + "'"


def write_sql(version='V58'):
    """只在首次落库时用。V58 已经应用，重跑本函数会改它的校验和，
    所以默认入口不调用它；新加的图请让课程迁移自己插 FIGURE 块。"""
    name = '%s__lesson_diagrams.sql' % version
    out = os.path.join(ROOT, 'codepath-api', 'src', 'main', 'resources', 'db', 'migration', name)
    parts = [
        '-- 课时插图：把抽象概念（事件循环、B+ 树、MVCC、原型链、镜像分层等）补成 SVG 图示。',
        '-- block_type = FIGURE，body_md 存图示 key（对应 apps/web/src/assets/diagrams/<key>.svg），',
        '-- title 存图注；前端内联 SVG 渲染，因此图示配色走主题变量，深浅色自动跟随。',
        '-- 幂等：先补位再插入，两条语句都以「该课时还没有 FIGURE 块」为前提。',
        '',
    ]
    # 后来新增、且由图示所在课程的迁移自己插入 FIGURE 的，不写进 V58
    skip = {'spring-mvc-request-flow', 'sql-join-types', 'observability-pillars', 'mq-delivery-lifecycle', 'test-layers-cost',
        'http-idempotency', 'jwt-structure', 'sse-connection-lifecycle', 'browser-render-pipeline'}
    for slug, (course, lesson, after, caption) in ATTACH.items():
        if slug in skip:
            continue
        kb = round(len(DIAGRAMS[slug]().render()) / 1024)
        parts.append('-- %s（%s / %s，源文件 %d KB）' % (slug, course, lesson, kb))
        parts.append(
            "UPDATE content_block SET sort_order = sort_order + 1\n"
            "WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id\n"
            "                   WHERE c.slug = %s AND l.slug = %s)\n"
            "  AND sort_order >= %d\n"
            "  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b\n"
            "                             WHERE b.block_type = 'FIGURE') t\n"
            "       WHERE t.lesson_id = content_block.lesson_id) = 0;"
            % (sql_str(course), sql_str(lesson), after + 1))
        parts.append(
            "INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)\n"
            "SELECT l.id, 'FIGURE', %d, %s, %s\n"
            "FROM lesson l JOIN course c ON c.id = l.course_id\n"
            "WHERE c.slug = %s AND l.slug = %s\n"
            "  AND NOT EXISTS (SELECT 1 FROM content_block b\n"
            "                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');"
            % (after + 1, sql_str(caption), sql_str(slug), sql_str(course), sql_str(lesson)))
        parts.append('')
    io.open(out, 'w', encoding='utf-8', newline='\n').write('\n'.join(parts) + '\n')
    print('sql ok', out)


if __name__ == '__main__':
    write_preview()
    if '--preview' not in sys.argv:
        write_assets()
    if '--sql' in sys.argv:
        write_sql()
