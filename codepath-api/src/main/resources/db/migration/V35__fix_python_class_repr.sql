-- 修正 V34 中 Python 类型演示的注释文字：
-- 原写法用双引号规避 SQL 转义，写成 <class "int">，但 Python 实际输出是 <class 'int'>（单引号）。
-- 已应用的迁移文件不能再改（Flyway 校验和会失败），因此单独发一版做替换，三步替换均可重复执行。

UPDATE content_block
SET body_md = REPLACE(body_md, '<class "int">', '<class ''int''>')
WHERE body_md LIKE '%<class "int">%';

UPDATE content_block
SET body_md = REPLACE(body_md, '<class "float">', '<class ''float''>')
WHERE body_md LIKE '%<class "float">%';

UPDATE content_block
SET body_md = REPLACE(body_md, '<class "str">', '<class ''str''>')
WHERE body_md LIKE '%<class "str">%';
