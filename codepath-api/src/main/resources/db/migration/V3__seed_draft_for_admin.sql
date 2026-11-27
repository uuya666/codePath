-- 供运营后台演示：缺审核信息的草稿不可发布；完整元数据的草稿可发布

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
VALUES
 (1, 1, 'incomplete-draft', '不完整草稿（缺来源）', 99,
  NULL, NULL, '0.1.0', NULL, NULL, NULL, 'DRAFT'),
 (1, 1, 'ready-to-publish', '待审核：Maven 基础', 100,
  'https://maven.apache.org/guides/', '演示内容·基于 Maven 官方指南摘要·仅供训练', '0.1.0',
  NULL, NULL, NULL, 'DRAFT');

INSERT INTO content_block (lesson_id, block_type, sort_order, body_md)
SELECT id, 'PARAGRAPH', 1, '本节介绍 Maven 坐标与生命周期的基本概念。发布前须完成审核。'
FROM lesson WHERE slug = 'ready-to-publish';

INSERT INTO problem (slug, title, difficulty, description_md, time_limit_ms, memory_limit_mb,
                     source_url, license_info, content_version, reviewer, reviewed_at, status)
VALUES
 ('draft-max-of-two', '两数较大值（草稿）', 'EASY',
  '输入两个整数，输出较大值。', 2000, 256,
  'https://example.invalid/draft-max', '演示题目·原创', '0.1.0', NULL, NULL, 'DRAFT');
