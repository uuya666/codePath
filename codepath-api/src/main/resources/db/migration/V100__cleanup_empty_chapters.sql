-- 短课扩容 / 面试课改章后，改名遗留的空章节会占 sort_order。
-- 只删「没有任何课时」的章节；幂等可重跑。
DELETE FROM chapter
WHERE NOT EXISTS (SELECT 1 FROM lesson l WHERE l.chapter_id = chapter.id);
