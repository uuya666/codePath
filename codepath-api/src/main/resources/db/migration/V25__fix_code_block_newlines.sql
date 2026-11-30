-- 修复种子代码块里的字面量转义：早期迁移把 \n / \t 写成了两个字符，导致代码块只有一行
-- 只处理 block_type = 'CODE'，避免影响正文里可能刻意出现的反斜杠说明

UPDATE content_block
SET body_md = REPLACE(body_md, CHAR(92) || 'n', CHAR(10))
WHERE block_type = 'CODE'
  AND body_md LIKE '%' || CHAR(92) || 'n%';

UPDATE content_block
SET body_md = REPLACE(body_md, CHAR(92) || 't', CHAR(9))
WHERE block_type = 'CODE'
  AND body_md LIKE '%' || CHAR(92) || 't%';
