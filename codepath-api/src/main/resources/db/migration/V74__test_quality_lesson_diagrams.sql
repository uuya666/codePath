-- 测试与质量课程的图示挂载：四层测试的数量与反馈成本。
-- 与 V58 / V69 同一套写法：block_type = FIGURE，body_md 存图示 key，title 存图注。
-- test-pyramid 这节有 5 个内容块，图示插在第 2 位，需要先把后面的块整体后移一格。

UPDATE content_block SET sort_order = sort_order + 1
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                   WHERE c.slug = 'junit-basics' AND l.slug = 'test-pyramid')
  AND sort_order >= 2
  AND (SELECT COUNT(*) FROM (SELECT b.lesson_id FROM content_block b
                             WHERE b.block_type = 'FIGURE') t
       WHERE t.lesson_id = content_block.lesson_id) = 0;
INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'FIGURE', 2, '图 1 · 四层测试的数量、耗时与各自最擅长抓的问题', 'test-layers-cost'
FROM lesson l JOIN course c ON c.id = l.course_id
WHERE c.slug = 'junit-basics' AND l.slug = 'test-pyramid'
  AND NOT EXISTS (SELECT 1 FROM content_block b
                  WHERE b.lesson_id = l.id AND b.block_type = 'FIGURE');
