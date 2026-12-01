-- 「FastAPI 后端开发」正文换行符归一。
-- 原因：本课程第 1、3、4 批迁移脚本在 Windows 下被编辑器保存为 CRLF，
-- 字符串字面量里因此带上了回车符（CHAR(13)），与全库其他课程（LF）不一致。
-- 影响：浏览器渲染时会被规范化看不到差异，但导出、检索与后续内容校对会出现隐藏字符。
-- 处理：把该课程所有内容块的 CR 去掉，脚本可重复执行。

UPDATE content_block
SET body_md = REPLACE(body_md, CHAR(13), '')
WHERE lesson_id IN (
    SELECT l.id FROM lesson l JOIN course c ON l.course_id = c.id
    WHERE c.slug = 'fastapi-backend'
);
