-- 修数据：有 3 张表格的换行被写成了字面量反斜杠 + n，整张表挤成一行，
-- 前端 simpleTable 因为「不足两行」只能退化成一段纯文本（表格结构丢失）。
-- 这里用 CHAR(92) 拼出反斜杠，避免在 SQL 字面量里直接写 \n —— H2 与 MySQL
-- 对字符串里反斜杠的解释不一致（MODE=MySQL 下 \n 会被当成真换行，LIKE 里 \ 又是转义符，
-- 所以判空用 POSITION 而不是 LIKE）。
UPDATE content_block SET body_md = REPLACE(body_md, CHAR(92) || 'n', CHAR(10))
WHERE block_type = 'TABLE' AND POSITION(CHAR(92) || 'n' IN body_md) > 0;
