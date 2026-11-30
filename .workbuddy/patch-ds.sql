UPDATE content_block SET body_md = '| 结构 | 访问 | 插入 | 有序 | 典型实现 |
| --- | --- | --- | --- | --- |
| 数组 | O(1) | O(n) | 支持 | ArrayList |
| 链表 | O(n) | O(1) | 支持 | LinkedList |
| 哈希表 | 平均 O(1) | 平均 O(1) | 不支持 | HashMap |
| 红黑树 | O(log n) | O(log n) | 支持 | TreeMap |'
WHERE sort_order = 2
  AND lesson_id = (
    SELECT l.id FROM lesson l
    JOIN course c ON c.id = l.course_id
    WHERE c.slug = 'java-backend-basics' AND l.slug = 'java-data-structure'
  );
