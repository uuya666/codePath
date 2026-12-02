-- 清理空章节：早期迁移在「实践清单」标题下建过章节，补全大纲时章节改名后的旧容器留了下来。
-- 这些章节已经没有课时，只会让章节排序出现重复的 sort_order，直接删掉。
-- 幂等：只删「没有任何课时」的章节，重跑无副作用。
DELETE FROM chapter
WHERE NOT EXISTS (SELECT 1 FROM lesson l WHERE l.chapter_id = chapter.id);
