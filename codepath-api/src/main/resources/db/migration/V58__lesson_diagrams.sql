-- 课时插图：把抽象概念（事件循环、B+ 树、MVCC、原型链、镜像分层等）补成 SVG 图示。
-- block_type = FIGURE，body_md 存图示 key（对应 apps/web/src/assets/diagrams/<key>.svg），
-- title 存图注；前端内联 SVG 渲染，因此图示配色走主题变量，深浅色自动跟随。
-- 幂等：先补位再插入，两条语句都以「该课时还没有 FIGURE 块」为前提。

-- js-event-loop（javascript-core / js-event-loop，源文件 5 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'javascript-core' AND l.slug = 'js-event-loop')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 一轮事件循环里同步、微任务、宏任务的执行顺序', 'js-event-loop'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'javascript-core' AND l.slug = 'js-event-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- js-prototype-chain（javascript-core / js-prototype-chain，源文件 5 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'javascript-core' AND l.slug = 'js-prototype-chain')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 原型链的属性查找路径', 'js-prototype-chain'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'javascript-core' AND l.slug = 'js-prototype-chain'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- node-event-loop（nodejs-server-basics / node-event-loop，源文件 5 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'nodejs-server-basics' AND l.slug = 'node-event-loop')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · libuv 的六个阶段与阶段间的微任务清空', 'node-event-loop'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'nodejs-server-basics' AND l.slug = 'node-event-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- mysql-btree-cluster（mysql-index-tuning / mysql-btree-cluster，源文件 5 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-btree-cluster')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · B+ 树的三层结构与叶子链表', 'mysql-btree-cluster'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-btree-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- mysql-leftmost-prefix（mysql-index-tuning / mysql-leftmost-prefix，源文件 5 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-leftmost-prefix')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 联合索引的最左前缀匹配矩阵', 'mysql-leftmost-prefix'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-leftmost-prefix'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- mysql-mvcc-isolation（mysql-index-tuning / mysql-mvcc-isolation，源文件 5 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-mvcc-isolation')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 版本链与 ReadView 的可见性判定', 'mysql-mvcc-isolation'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-mvcc-isolation'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- mysql-covering-index（mysql-index-tuning / mysql-covering-index，源文件 4 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-covering-index')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 覆盖索引与回表两条路径', 'mysql-covering-index'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-covering-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- mysql-deadlock（mysql-index-tuning / mysql-deadlock，源文件 5 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-deadlock')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 两个事务的环形等待', 'mysql-deadlock'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'mysql-index-tuning' AND l.slug = 'mysql-deadlock'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- rag-pipeline（rag-agent-basics / rag-pipeline，源文件 7 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · RAG 的离线索引与在线查询两条链路', 'rag-pipeline'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'rag-agent-basics' AND l.slug = 'rag-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- agent-tool-loop（rag-agent-basics / agent-tool-loop，源文件 5 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · Agent 的工具调用回路与退出条件', 'agent-tool-loop'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'rag-agent-basics' AND l.slug = 'agent-tool-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- sse-event-format（sse-stream-basics / sse-event-format，源文件 4 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · SSE 的消息时序与断线续传', 'sse-event-format'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'sse-stream-basics' AND l.slug = 'sse-event-format'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- image-and-container（docker-deploy-basics / image-and-container，源文件 4 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 镜像层与容器可写层', 'image-and-container'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- jvm-memory-structure（java-backend-basics / jvm-memory-structure，源文件 5 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'java-backend-basics' AND l.slug = 'jvm-memory-structure')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · JVM 运行时数据区与对象分配路径', 'jvm-memory-structure'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'java-backend-basics' AND l.slug = 'jvm-memory-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- ci-min-pipeline（git-ci-basics / ci-min-pipeline，源文件 4 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 最小可用流水线的六个阶段', 'ci-min-pipeline'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- cache-aside-pattern（redis-cache-basics / cache-aside-pattern，源文件 4 KB）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · Cache-Aside 的读写路径', 'cache-aside-pattern'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'redis-cache-basics' AND l.slug = 'cache-aside-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

