-- 部署与运维两门课的图示挂载：可观测性三件套、消息投递生命周期。
-- 与 V58 同一套写法：block_type = FIGURE，body_md 存图示 key，title 存图注。
-- 这两节课各有 5 个内容块，图示插在第 2 位，需要先把后面的块整体后移一格。

-- observability-pillars（observability-basics / logs-metrics-traces）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'observability-basics' AND l.slug = 'logs-metrics-traces')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 日志、指标、链路三种视角与同一个 traceId 的关系', 'observability-pillars'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'observability-basics' AND l.slug = 'logs-metrics-traces'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');

-- mq-delivery-lifecycle（mq-basics / mq-delivery-semantics）
UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 一条消息的投递、重试、死信与重放路径', 'mq-delivery-lifecycle'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');
