-- Python 数据处理与自动化 教程大纲补全：8 章 30 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '文件与路径'
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '文件与网络';

UPDATE chapter SET title = 'pandas 基础'
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '表格数据';

UPDATE chapter SET title = '自动化脚本'
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '脚本化交付';

-- —— 2. 章节：补齐 8 章并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '文件与路径', 1 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '文件与路径');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '文件与路径' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '网络与接口', 2 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '网络与接口');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '网络与接口' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'pandas 基础', 3 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'pandas 基础');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = 'pandas 基础' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数据处理进阶', 4 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数据处理进阶');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '数据处理进阶' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '自动化脚本', 5 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '自动化脚本');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '自动化脚本' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '报表与图表', 6 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '报表与图表');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '报表与图表' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '办公与系统自动化', 7 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '办公与系统自动化');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '办公与系统自动化' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '工程化', 8 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '工程化');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND title = '工程化' AND sort_order <> 8;

-- —— 3. 课时 ——
-- 文件与路径 / pathlib 与文件读写
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-paths-files', 'pathlib 与文件读写', 1,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与路径'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-paths-files');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与路径'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-paths-files'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与路径'));

-- 文件与路径 / 文本、编码与逐行处理
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-text-encoding', '文本、编码与逐行处理', 2,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与路径'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-text-encoding');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与路径'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-text-encoding'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与路径'));

-- 文件与路径 / CSV 与 Excel 的读写
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-csv-excel', 'CSV 与 Excel 的读写', 3,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与路径'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-csv-excel');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与路径'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-csv-excel'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与路径'));

-- 文件与路径 / JSON、YAML 与配置管理
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-json-yaml-config', 'JSON、YAML 与配置管理', 4,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与路径'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-json-yaml-config');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与路径'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-json-yaml-config'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与路径'));

-- 网络与接口 / requests：超时、重试与分页
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-requests-api', 'requests：超时、重试与分页', 1,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与接口'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-requests-api');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与接口'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-requests-api'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与接口'));

-- 网络与接口 / 鉴权、重试与限流
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-requests-auth-retry', '鉴权、重试与限流', 2,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与接口'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-requests-auth-retry');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与接口'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-requests-auth-retry'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与接口'));

-- 网络与接口 / 解析 HTML 与结构化抓取
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-html-parse', '解析 HTML 与结构化抓取', 3,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与接口'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-html-parse');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与接口'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-html-parse'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与接口'));

-- 网络与接口 / Webhook 与消息通知
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-webhook-notify', 'Webhook 与消息通知', 4,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与接口'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-webhook-notify');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与接口'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-webhook-notify'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与接口'));

-- pandas 基础 / DataFrame：读取与筛选
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-dataframe-basics', 'DataFrame：读取与筛选', 1,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'pandas 基础'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-dataframe-basics');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-dataframe-basics'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'));

-- pandas 基础 / 索引、loc/iloc 与条件筛选
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-index-select', '索引、loc/iloc 与条件筛选', 2,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'pandas 基础'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-index-select');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-index-select'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'));

-- pandas 基础 / 缺失值、类型与分组聚合
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-clean-groupby', '缺失值、类型与分组聚合', 3,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'pandas 基础'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-clean-groupby');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-clean-groupby'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'));

-- pandas 基础 / merge、concat 与关联对齐
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-merge-concat', 'merge、concat 与关联对齐', 4,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'pandas 基础'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-merge-concat');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-merge-concat'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'));

-- pandas 基础 / 时间序列与重采样
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-time-series', '时间序列与重采样', 5,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'pandas 基础'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-time-series');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'), sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-time-series'
  AND (sort_order <> 5 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'pandas 基础'));

-- 数据处理进阶 / 透视表与 apply/agg
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-pivot-apply', '透视表与 apply/agg', 1,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据处理进阶'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-pivot-apply');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据处理进阶'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-pivot-apply'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据处理进阶'));

-- 数据处理进阶 / 类型、缺失值与内存占用
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-dtype-memory', '类型、缺失值与内存占用', 2,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据处理进阶'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-dtype-memory');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据处理进阶'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-dtype-memory'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据处理进阶'));

-- 数据处理进阶 / parquet、SQL 与分块读取
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-io-formats', 'parquet、SQL 与分块读取', 3,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据处理进阶'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-io-formats');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据处理进阶'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-io-formats'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据处理进阶'));

-- 数据处理进阶 / 数据校验与异常值处理
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-data-quality', '数据校验与异常值处理', 4,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据处理进阶'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-data-quality');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据处理进阶'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-data-quality'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据处理进阶'));

-- 自动化脚本 / 用 argparse 写可复用脚本
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-cli-argparse', '用 argparse 写可复用脚本', 1,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自动化脚本'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-cli-argparse');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自动化脚本'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-cli-argparse'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自动化脚本'));

-- 自动化脚本 / 日志与失败可重跑
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-logging-rerun', '日志与失败可重跑', 2,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自动化脚本'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-logging-rerun');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自动化脚本'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-logging-rerun'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自动化脚本'));

-- 自动化脚本 / 配置、密钥与环境隔离
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-config-env', '配置、密钥与环境隔离', 3,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自动化脚本'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-config-env');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自动化脚本'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-config-env'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自动化脚本'));

-- 自动化脚本 / 定时任务与守护运行
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-schedule-tasks', '定时任务与守护运行', 4,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自动化脚本'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-schedule-tasks');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自动化脚本'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-schedule-tasks'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自动化脚本'));

-- 报表与图表 / 用 openpyxl 生成带格式的报表
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-excel-report', '用 openpyxl 生成带格式的报表', 1,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '报表与图表'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-excel-report');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '报表与图表'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-excel-report'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '报表与图表'));

-- 报表与图表 / matplotlib 出图与中文显示
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-matplotlib', 'matplotlib 出图与中文显示', 2,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '报表与图表'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-matplotlib');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '报表与图表'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-matplotlib'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '报表与图表'));

-- 报表与图表 / 生成 HTML 报表与邮件正文
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-html-report', '生成 HTML 报表与邮件正文', 3,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '报表与图表'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-html-report');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '报表与图表'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-html-report'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '报表与图表'));

-- 办公与系统自动化 / 发邮件与附件
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-email-attach', '发邮件与附件', 1,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '办公与系统自动化'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-email-attach');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '办公与系统自动化'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-email-attach'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '办公与系统自动化'));

-- 办公与系统自动化 / Word、PDF 与批量改名
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-office-docs', 'Word、PDF 与批量改名', 2,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '办公与系统自动化'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-office-docs');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '办公与系统自动化'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-office-docs'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '办公与系统自动化'));

-- 办公与系统自动化 / 调用系统命令与子进程
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-subprocess-shell', '调用系统命令与子进程', 3,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '办公与系统自动化'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-subprocess-shell');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '办公与系统自动化'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-subprocess-shell'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '办公与系统自动化'));

-- 工程化 / 脚本项目结构与依赖管理
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-project-layout', '脚本项目结构与依赖管理', 1,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-project-layout');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-project-layout'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化'));

-- 工程化 / pytest 与接口打桩
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-test-mock', 'pytest 与接口打桩', 2,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-test-mock');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-test-mock'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化'));

-- 工程化 / 部署：容器、cron 与失败告警
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-deploy-run', '部署：容器、cron 与失败告警', 3,
       'https://www.runoob.com/pandas/pandas-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-deploy-run');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-data-automation') AND slug = 'pd-deploy-run'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化'));

-- —— 4. 内容块 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Python 3 的 str 是 Unicode，open() 默认编码取决于系统区域设置（Windows 常是 GBK），跨平台脚本一定显式写 encoding="utf-8"。读大文件用逐行迭代或分块，不要一次 readlines()；写文件用 with 保证异常时也能关闭。编码错的典型症状是 UnicodeDecodeError 或乱码字符串。', NULL
FROM lesson l WHERE l.slug = 'pd-text-encoding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '安全读写与编码兜底',
       'from pathlib import Path

p = Path("data/report.csv")
text = p.read_text(encoding="utf-8")

# 编码不明时先探测再读，别直接 errors="ignore" 把数据丢掉
for enc in ("utf-8", "utf-8-sig", "gb18030"):
    try:
        lines = p.read_text(encoding=enc).splitlines()
        break
    except UnicodeDecodeError:
        continue
else:
    raise SystemExit("无法识别编码")

# 逐行处理大文件
with p.open(encoding="utf-8") as f:
    for i, line in enumerate(f, 1):
        if i > 10:
            break

# 写文件：newline="" 避免 Windows 下多出空行
with open("out.csv", "w", encoding="utf-8", newline="") as f:
    f.write("a,b\n")
', NULL
FROM lesson l WHERE l.slug = 'pd-text-encoding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'utf-8-sig 才吃 BOM',
       'Excel 导出的 CSV 常带 BOM，用 utf-8 读会在首个字段名前多出一个不可见字符，导致 df.columns 对不上。读外部 CSV 一律先试 utf-8-sig。写 CSV 给 Excel 打开时要加 BOM，否则中文乱码。', NULL
FROM lesson l WHERE l.slug = 'pd-text-encoding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'pandas 的 read_csv 参数很多，最常用的是 sep、encoding、usecols、dtype、parse_dates、na_values。dtype 显式指定能避免「订单号被读成整数丢了前导零」这类事故；usecols 只读需要的列，大文件能省一半时间。Excel 文件要用 openpyxl 引擎，多 sheet 用 sheet_name 指定。', NULL
FROM lesson l WHERE l.slug = 'pd-csv-excel'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '读写的稳妥写法',
       'import pandas as pd

df = pd.read_csv(
    "orders.csv",
    encoding="utf-8-sig",
    usecols=["order_no", "user_id", "amount", "created_at"],
    dtype={"order_no": str, "user_id": "Int64"},
    parse_dates=["created_at"],
    na_values=["", "NULL", "-"],
)

# 多 sheet
sheets = pd.read_excel("2026-11.xlsx", sheet_name=None)   # dict[str, DataFrame]
df.to_excel("out.xlsx", index=False, sheet_name="明细")

# 追加写多个 sheet
with pd.ExcelWriter("report.xlsx", engine="openpyxl") as w:
    df.to_excel(w, index=False, sheet_name="明细")
    summary.to_excel(w, index=False, sheet_name="汇总")
', NULL
FROM lesson l WHERE l.slug = 'pd-csv-excel'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'index=False 别忘',
       'to_csv/to_excel 默认会把行索引写成一列，打开看到多出的 0,1,2。另外 to_excel 一次只能写一个 sheet，要多个 sheet 必须用 ExcelWriter，且写入大量数据时 openpyxl 明显慢于 xlsxwriter。', NULL
FROM lesson l WHERE l.slug = 'pd-csv-excel'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JSON 适合接口数据与机器交换，YAML 适合人写的配置（支持注释、多行字符串）。嵌套结构用 json.loads 后按需取字段，转成表用 pd.json_normalize 把嵌套键摊平成列。配置里的密钥不要写进代码或仓库，用环境变量或独立的 secrets 文件并加进 .gitignore。', NULL
FROM lesson l WHERE l.slug = 'pd-json-yaml-config'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '解析与摊平',
       'import json, yaml
from pathlib import Path

raw = json.loads(Path("resp.json").read_text(encoding="utf-8"))
rows = raw["data"]["items"]

df = pd.json_normalize(rows, sep=".")   # a.b 形式的扁平列

conf = yaml.safe_load(Path("config.yml").read_text(encoding="utf-8"))
timeout = conf.get("http", {}).get("timeout", 10)

# 落盘时保留中文
Path("out.json").write_text(
    json.dumps(df.to_dict("records"), ensure_ascii=False, indent=2),
    encoding="utf-8",
)
', NULL
FROM lesson l WHERE l.slug = 'pd-json-yaml-config'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'yaml.safe_load 不是可选项',
       'yaml.load 默认能构造任意 Python 对象，等于把配置文件当代码执行；一律 safe_load。JSON 里的 NaN/Infinity 不是标准 JSON，跨语言传会失败，落盘前先用 df.replace([float("inf")], None)。', NULL
FROM lesson l WHERE l.slug = 'pd-json-yaml-config'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '调外部接口要假设它会失败：连接超时、读超时分开设，5xx 与 429 才重试，4xx 重试没有意义。重试用指数退避加随机抖动，避免重试风暴。鉴权 token 放 header 而不是 URL（URL 会进日志），过期要能自动刷新。', NULL
FROM lesson l WHERE l.slug = 'pd-requests-auth-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '带重试的会话',
       'import time, random, requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

s = requests.Session()
s.headers.update({"Authorization": "Bearer " + token})
s.mount("https://", HTTPAdapter(max_retries=Retry(
    total=3, backoff_factor=0.5,
    status_forcelist=(429, 500, 502, 503, 504),
    allowed_methods=frozenset(["GET", "POST"]),
)))

def get_json(url, **kw):
    for attempt in range(4):
        r = s.get(url, timeout=(3.05, 10), **kw)
        if r.status_code == 429:
            time.sleep(float(r.headers.get("Retry-After", 1)) + random.random())
            continue
        r.raise_for_status()
        return r.json()
    raise RuntimeError("限流持续，放弃")
', NULL
FROM lesson l WHERE l.slug = 'pd-requests-auth-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'timeout 一定要写',
       'requests 默认没有超时，对端不响应时脚本会永久挂住，定时任务会越积越多。元组 (连接超时, 读超时) 是最实用的写法。Session 复用连接，批量请求比每次 requests.get 快得多。', NULL
FROM lesson l WHERE l.slug = 'pd-requests-auth-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '静态页面用 requests 拿 HTML 再解析，解析库优先 BeautifulSoup（容错好）或 lxml（快）。表格类页面可以直接 pd.read_html。抓取前看清 robots.txt 与使用条款，控制频率，别把对方站点当压测目标。动态渲染的页面 requests 拿不到，需要浏览器自动化或找到背后的接口。', NULL
FROM lesson l WHERE l.slug = 'pd-html-parse'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '解析表格与列表',
       'import pandas as pd, requests
from bs4 import BeautifulSoup

html = requests.get(url, timeout=10).text
soup = BeautifulSoup(html, "html.parser")

# 页面上第一张表
tables = pd.read_html(html)
df = tables[0]

# 按结构取字段，比正则稳
rows = []
for tr in soup.select("table.list tbody tr"):
    tds = [td.get_text(strip=True) for td in tr.find_all("td")]
    if len(tds) >= 3:
        rows.append({"name": tds[0], "price": tds[1], "stock": tds[2]})
', NULL
FROM lesson l WHERE l.slug = 'pd-html-parse'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '优先找接口，别硬解析 DOM',
       '页面结构一改解析就废。打开开发者工具的 Network，多数列表页背后有 JSON 接口，直接请求接口更稳也更快。真要解析 DOM，给选择器加断言（找不到就抛错），别静默产出空表。', NULL
FROM lesson l WHERE l.slug = 'pd-html-parse'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '自动化脚本跑完要有人知道结果：成功发摘要，失败发告警。Webhook 就是一个 POST JSON 的地址（企业微信、钉钉、Slack 都是这个模式），比配 SMTP 简单。告警要带足够上下文：哪个任务、哪台机器、错误摘要、日志链接，否则收到告警也不知道该干什么。', NULL
FROM lesson l WHERE l.slug = 'pd-webhook-notify'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '发一条消息',
       'import requests

def notify(text, level="INFO"):
    payload = {
        "msgtype": "markdown",
        "markdown": {"content": f"**[{level}]** 数据同步\n{text}"},
    }
    r = requests.post(WEBHOOK_URL, json=payload, timeout=5)
    r.raise_for_status()

try:
    n = sync()
    notify(f"完成，写入 {n} 行")
except Exception as e:
    notify(f"失败：{type(e).__name__}: {e}", level="ERROR")
    raise
', NULL
FROM lesson l WHERE l.slug = 'pd-webhook-notify'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '通知本身也会失败',
       'webhook 挂了不该让主流程失败，包一层 try/except 并打日志。告警要防轰炸：同一个错误连续触发时做合并或降频，不然真出大事时群消息已经被刷没了。', NULL
FROM lesson l WHERE l.slug = 'pd-webhook-notify'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'loc 按标签，iloc 按位置，两者都是「先行后列」。链式赋值 df[df.a > 1]["b"] = 0 会触发 SettingWithCopyWarning 且可能改不到原表，正确写法是一步到位的 df.loc[条件, "b"] = 0。条件组合用 & | ~，每个条件都要加括号。', NULL
FROM lesson l WHERE l.slug = 'pd-index-select'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '选取与赋值',
       'df = df.set_index("order_no")

df.loc["A1001", "amount"]          # 标签
df.iloc[0, 1]                      # 第 0 行第 1 列
df.loc["A1001":"A1005"]            # 标签切片，包含两端

mask = (df["amount"] > 100) & (df["status"] == "PAID")
df.loc[mask, "flag"] = "big"       # 一步到位，不产生副本
df.loc[df["amount"].isna(), "amount"] = 0

# 按类型选列
nums = df.select_dtypes("number")
', NULL
FROM lesson l WHERE l.slug = 'pd-index-select'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'reset_index 之后 loc 语义就变了',
       '设过索引再 reset_index 会多出一列 index，后面的 loc 按位置取容易错位。中间结果尽量用 .copy() 明确意图，避免在切片上原地修改。', NULL
FROM lesson l WHERE l.slug = 'pd-index-select'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'merge 是 SQL 的 JOIN，how 取 inner/left/right/outer，on 指定键，键的类型必须一致（int64 与 object 关联不上）。concat 是纵向堆叠（axis=0）或横向拼接（axis=1），列名不一致会产生 NaN。关联后行数变多通常是右表键重复，用 validate="1:m" 让 pandas 直接报错。', NULL
FROM lesson l WHERE l.slug = 'pd-merge-concat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '关联与校验',
       'orders = pd.DataFrame({"uid": [1, 2], "amt": [100, 200]})
users = pd.DataFrame({"id": [1, 2], "city": ["北京", "上海"]})

m = orders.merge(users, left_on="uid", right_on="id",
                 how="left", validate="m:1")
assert len(m) == len(orders), "右表键重复导致行数膨胀"

# 纵向堆叠，列取并集
all_rows = pd.concat([nov, dec], ignore_index=True)

# 只看两边都有的键
both = set(orders.uid) & set(users.id)
', NULL
FROM lesson l WHERE l.slug = 'pd-merge-concat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'merge 前后都数一下行数',
       'left join 后行数暴涨几乎都是右表键不唯一。用 validate 参数把假设写进代码，比事后对账便宜得多。on 的键有空格或类型不一致时，merge 会静默产生空结果。', NULL
FROM lesson l WHERE l.slug = 'pd-merge-concat'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '时间列先 pd.to_datetime 再设为索引，之后的 resample、rolling、按周期切片才有意义。resample("D") 按天聚合，("W") 按周（默认周日结束），("MS") 是月初。rolling(7).mean() 是滑动窗口，与 resample 的固定分桶不同，做趋势线时别混用。', NULL
FROM lesson l WHERE l.slug = 'pd-time-series'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '按天聚合与同比',
       'df["created_at"] = pd.to_datetime(df["created_at"])
daily = (df.set_index("created_at")
           .resample("D")["amount"]
           .agg(["sum", "count"])
           .fillna(0))

# 7 日滑动均值，平滑掉周末波动
daily["ma7"] = daily["sum"].rolling(7, min_periods=1).mean()

# 按月汇总并做同比
monthly = df.set_index("created_at")["amount"].resample("MS").sum()
yoy = monthly.pct_change(12).round(3)

# 取某个月
df.loc["2026-11"]
', NULL
FROM lesson l WHERE l.slug = 'pd-time-series'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '时区与格式',
       'to_datetime 对 "2026/12/01"、"2026-12-01 10:00:00" 都能解析，混杂格式要加 format 或 errors="coerce" 找出坏行。跨时区数据统一先转 UTC 再转本地，否则跨年聚合会差一天。', NULL
FROM lesson l WHERE l.slug = 'pd-time-series'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'pivot_table 做交叉汇总，index/columns/values/aggfunc 四件套；groupby().agg() 可以对不同列用不同函数。apply 是逐行/逐组调用 Python 函数，灵活但慢；能用向量化表达式或 agg 内建函数就别用 apply。', NULL
FROM lesson l WHERE l.slug = 'pd-pivot-apply'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '汇总的两种姿势',
       'pivot = df.pivot_table(
    index="city", columns="status", values="amount",
    aggfunc="sum", fill_value=0, margins=True,
)

agg = df.groupby("city").agg(
    orders=("order_no", "count"),
    gmv=("amount", "sum"),
    avg=("amount", "mean"),
    users=("uid", "nunique"),
)

# 逐组计算复杂指标
def margin(g):
    return (g["amount"].sum() - g["cost"].sum()) / g["amount"].sum()

rate = df.groupby("city").apply(margin, include_groups=False)
', NULL
FROM lesson l WHERE l.slug = 'pd-pivot-apply'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'apply 的返回形状要一致',
       '函数有时返回 Series、有时返回标量，pandas 会给出难以理解的层级索引。固定返回标量并在外面统一命名。百万行以上的 apply 通常慢十倍以上，先想能不能用 np.where 或 merge 替代。', NULL
FROM lesson l WHERE l.slug = 'pd-pivot-apply'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'pandas 默认把整数读成 int64、字符串读成 object，内存开销很大。category 适合低基数列（城市、状态），能省 90% 内存；可空整数用 Int64（大写 I），能同时表达缺失与整数。df.info(memory_usage="deep") 看真实占用，别猜。', NULL
FROM lesson l WHERE l.slug = 'pd-dtype-memory'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '降内存的常规操作',
       'df.info(memory_usage="deep")

df["city"] = df["city"].astype("category")
df["uid"] = df["uid"].astype("Int64")          # 可空整数
df["flag"] = df["flag"].astype("boolean")      # 可空布尔

# 数值降精度（确认范围后）
df["qty"] = pd.to_numeric(df["qty"], downcast="integer")

# 缺失值处理
df["amount"] = df["amount"].fillna(0)
df = df.dropna(subset=["order_no"])

# 分块读大文件
for chunk in pd.read_csv("huge.csv", chunksize=200_000):
    process(chunk)
', NULL
FROM lesson l WHERE l.slug = 'pd-dtype-memory'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'NaN 与 None 不是一回事',
       '数值列的缺失是 NaN（float），对象列是 None，读进来混用会让类型退化成 object。判断缺失统一用 isna()，别用 == None。astype(int) 遇到 NaN 会直接报错，先 fillna 或用 Int64。', NULL
FROM lesson l WHERE l.slug = 'pd-dtype-memory'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '中间结果不要反复落 CSV：parquet 列式存储、带类型、压缩率高，读回来 dtypes 不变，速度通常是 CSV 的数倍。与数据库交互用 read_sql + SQLAlchemy 引擎，一次取需要的列并下推过滤条件，别把整表拉到内存再筛。', NULL
FROM lesson l WHERE l.slug = 'pd-io-formats'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '交换格式与数据库',
       'df.to_parquet("stage/orders.parquet", index=False, compression="zstd")
back = pd.read_parquet("stage/orders.parquet", columns=["uid", "amount"])

from sqlalchemy import create_engine
engine = create_engine("mysql+pymysql://user:pwd@host:3306/db?charset=utf8mb4")

df = pd.read_sql(
    "SELECT uid, amount FROM orders WHERE created_at >= %(d)s",
    engine, params={"d": "2026-11-01"},
)

# 分批写入
df.to_sql("ods_orders", engine, if_exists="append", index=False, chunksize=5000)
', NULL
FROM lesson l WHERE l.slug = 'pd-io-formats'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'to_sql 慢是常态',
       '逐行 INSERT 拼装导致慢，chunksize 调大能缓解；百万行以上建议先落 CSV/parquet 再用 LOAD DATA 导入。参数化查询必须用 params，字符串拼接既慢又有注入风险。', NULL
FROM lesson l WHERE l.slug = 'pd-io-formats'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '自动化流程最怕「静默产出错误结果」。要在关键节点加断言：行数不为 0、主键唯一、金额非负、枚举值在允许集合内、今日数据量与昨日偏差不超过阈值。校验失败就中断并告警，比生成一份看起来正常的报表安全得多。', NULL
FROM lesson l WHERE l.slug = 'pd-data-quality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '一组可复用的校验',
       'def validate(df, prev_count=None):
    assert not df.empty, "结果为空"
    assert df["order_no"].is_unique, "主键重复"

    bad = df.loc[~df["status"].isin({"PAID", "SHIPPED", "DONE"}), "status"]
    assert bad.empty, f"非法状态: {bad.unique()[:5]}"

    assert (df["amount"] >= 0).all(), "存在负金额"

    if prev_count:
        delta = abs(len(df) - prev_count) / prev_count
        assert delta < 0.3, f"行数波动 {delta:.0%}，疑似上游异常"

# 异常值：用分位数截断而不是直接删
lo, hi = df["amount"].quantile([0.01, 0.99])
df["amount_clip"] = df["amount"].clip(lo, hi)
', NULL
FROM lesson l WHERE l.slug = 'pd-data-quality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '异常值先问来源再处理',
       '把 99 分位之外的都删掉，可能正好删掉了大客户订单。先看分布与业务含义，再决定截断、分层统计还是保留。校验规则要写进文档，否则下一个人不知道为什么这里有个阈值。', NULL
FROM lesson l WHERE l.slug = 'pd-data-quality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '同一份脚本要在本地、测试、生产跑，差异只在配置：数据库地址、目录、开关。把配置从代码里挪出来（环境变量 + 一个带默认值的读取函数），密钥只放环境变量或密钥管理服务，绝不进仓库。启动时打印「生效配置摘要」（脱敏），比事后猜省事。', NULL
FROM lesson l WHERE l.slug = 'pd-config-env'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '读出配置并校验',
       'import os
from dataclasses import dataclass

@dataclass(frozen=True)
class Conf:
    db_url: str
    out_dir: str
    dry_run: bool

def load_conf():
    missing = [k for k in ("DB_URL", "OUT_DIR") if not os.getenv(k)]
    if missing:
        raise SystemExit("缺少环境变量: " + ", ".join(missing))
    return Conf(
        db_url=os.environ["DB_URL"],
        out_dir=os.environ["OUT_DIR"],
        dry_run=os.getenv("DRY_RUN", "0") == "1",
    )

# .env 只用于本地开发，生产由部署平台注入
', NULL
FROM lesson l WHERE l.slug = 'pd-config-env'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '密钥不要打印到日志',
       '连接串带密码时，日志里要打码（只保留 host 与库名）。.env 必须进 .gitignore，而且一旦提交过就要当作已泄露，换掉密钥而不是只删文件。', NULL
FROM lesson l WHERE l.slug = 'pd-config-env'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Python 脚本的定时执行优先交给系统：cron（Linux）或计划任务（Windows），比在脚本里 sleep 循环可靠得多——进程崩了系统会按周期再拉起。脚本自身要幂等：同一天重复跑不产生重复数据，靠「先删当天分区再写入」或唯一键约束实现。', NULL
FROM lesson l WHERE l.slug = 'pd-schedule-tasks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', 'cron 里的调用方式',
       '# 每天 6:10 跑，输出重定向到日志
10 6 * * * cd /opt/etl && /opt/etl/.venv/bin/python -m etl.daily >> /var/log/etl.log 2>&1

# 手动补跑某一天
/opt/etl/.venv/bin/python -m etl.daily --date 2026-11-30

# 用 flock 防止上一轮没跑完就重入
*/10 * * * * flock -n /tmp/etl.lock /opt/etl/.venv/bin/python -m etl.hourly
', NULL
FROM lesson l WHERE l.slug = 'pd-schedule-tasks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '虚拟环境的解释器写绝对路径',
       'cron 的 PATH 里没有你的 venv，写 python 会用系统解释器导致 ModuleNotFoundError。用 flock -n 防重入，比在脚本里判断锁文件简单可靠。', NULL
FROM lesson l WHERE l.slug = 'pd-schedule-tasks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'to_excel 只负责写数据，要做「好看」的报表得再用 openpyxl 加工：列宽、表头样式、数字格式、冻结首行、条件格式。顺序是先写数据得到 workbook，再打开加工，最后保存——两者可以共用同一个 ExcelWriter。', NULL
FROM lesson l WHERE l.slug = 'pd-excel-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '表头、列宽与数字格式',
       'from openpyxl.styles import Font, PatternFill, Alignment

with pd.ExcelWriter("report.xlsx", engine="openpyxl") as w:
    df.to_excel(w, index=False, sheet_name="明细")
    ws = w.sheets["明细"]

    header = PatternFill("solid", fgColor="EEF2F7")
    for cell in ws[1]:
        cell.font = Font(bold=True)
        cell.fill = header
        cell.alignment = Alignment(horizontal="center")

    for col, width in {"A": 18, "B": 12, "C": 14}.items():
        ws.column_dimensions[col].width = width
    for row in ws.iter_rows(min_row=2, min_col=3, max_col=3):
        for c in row:
            c.number_format = "#,##0.00"

    ws.freeze_panes = "A2"
', NULL
FROM lesson l WHERE l.slug = 'pd-excel-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '日期列不要写字符串',
       'to_excel 前把日期列转成 datetime，number_format 设 yyyy-mm-dd，Excel 里才能排序筛选。整列写文本格式的日期是报表被吐槽的第一名。行数超过几万时 openpyxl 会明显变慢，考虑 xlsxwriter 的常量内存模式。', NULL
FROM lesson l WHERE l.slug = 'pd-excel-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'matplotlib 默认字体不含中文，直接画会显示成方块。设置 rcParams 的 font.sans-serif 与 axes.unicode_minus 即可。做自动化报表用面向对象接口（fig, ax = plt.subplots()）比 pyplot 全局状态可控，多图时不会串。', NULL
FROM lesson l WHERE l.slug = 'pd-matplotlib'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '一张折线图',
       'import matplotlib
matplotlib.use("Agg")           # 无界面环境必须放最前
import matplotlib.pyplot as plt

plt.rcParams["font.sans-serif"] = ["Microsoft YaHei", "Noto Sans CJK SC"]
plt.rcParams["axes.unicode_minus"] = False

fig, ax = plt.subplots(figsize=(8, 3.6), dpi=140)
ax.plot(daily.index, daily["sum"], label="日 GMV")
ax.plot(daily.index, daily["ma7"], linestyle="--", label="7 日均值")
ax.set_title("近 30 天成交趋势")
ax.legend(frameon=False)
ax.grid(alpha=0.25)
fig.autofmt_xdate()
fig.tight_layout()
fig.savefig("trend.png")
', NULL
FROM lesson l WHERE l.slug = 'pd-matplotlib'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'Agg 后端要在 import pyplot 之前设置',
       '在服务器上不设 Agg 会报 no display name 或尝试连 X server。font.sans-serif 要写系统里真实存在的字体名，容器镜像默认没中文字体，需要装 fonts-noto-cjk。', NULL
FROM lesson l WHERE l.slug = 'pd-matplotlib'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'HTML 报表比 Excel 更适合「发出去就要能看」：一封邮件里带表格、带图、带结论。DataFrame.to_html 能直接出表格，但要控制列数、加样式类；整份报表用字符串模板拼出来最省事。图可以内嵌成 base64，避免收件人看不到外部图片。', NULL
FROM lesson l WHERE l.slug = 'pd-html-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '拼一份日报 HTML',
       'import base64
from pathlib import Path

b64 = base64.b64encode(Path("trend.png").read_bytes()).decode()

table = df.head(20).to_html(index=False, border=0, classes="tbl", justify="left")

html = f"""
<h3>2026-12-01 数据日报</h3>
<p>GMV {gmv:,.0f} 元，环比 {delta:+.1%}；订单 {cnt} 笔。</p>
<img src="data:image/png;base64,{b64}" width="640">
{table}
<style>
.tbl {{ border-collapse: collapse; font-size: 13px; }}
.tbl th, .tbl td {{ border-bottom: 1px solid #e5e7eb; padding: 6px 10px; }}
</style>
"""
Path("report.html").write_text(html, encoding="utf-8")
', NULL
FROM lesson l WHERE l.slug = 'pd-html-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '邮件客户端会吃掉样式',
       'Outlook 对 flex/grid 支持很差，报表用 table 布局最稳；外部 CSS 会被剥离，样式写内联。内嵌图片会让邮件变大，控制在几百 KB 内，图多就给链接。', NULL
FROM lesson l WHERE l.slug = 'pd-html-report'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '用标准库 smtplib + email 就够了：构造 MIMEMultipart，正文与附件分开 add，附件要 base64 编码并指定文件名。企业邮箱通常要授权码而不是登录密码，端口 465 走 SSL、587 走 STARTTLS，别混。', NULL
FROM lesson l WHERE l.slug = 'pd-email-attach'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '带附件的邮件',
       'import smtplib
from email.message import EmailMessage
from pathlib import Path

msg = EmailMessage()
msg["Subject"] = "12-01 数据日报"
msg["From"] = SENDER
msg["To"] = ", ".join(RECEIVERS)
msg.set_content("见附件。")
msg.add_alternative(html, subtype="html")

for p in [Path("report.xlsx"), Path("trend.png")]:
    msg.add_attachment(p.read_bytes(), maintype="application",
                       subtype="octet-stream", filename=p.name)

with smtplib.SMTP_SSL("smtp.example.com", 465) as s:
    s.login(SENDER, AUTH_CODE)
    s.send_message(msg)
', NULL
FROM lesson l WHERE l.slug = 'pd-email-attach'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '收件人多了要防被判垃圾',
       '同一域名大批量发送要控制频率并配 SPF/DKIM，否则进垃圾箱。附件名用英文或先做编码，中文名在某些客户端会乱码；附件总大小注意邮箱上限（常见 20~25MB）。', NULL
FROM lesson l WHERE l.slug = 'pd-email-attach'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '批量处理 Office 文档用 python-docx（读段落与表格）、openpyxl（Excel）、pypdf（拆分合并与抽取文本）。批量改名是最常见的自动化需求：先 dry-run 打印新旧对照，确认无误再真正重命名，且要能处理重名。', NULL
FROM lesson l WHERE l.slug = 'pd-office-docs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '批量改名与读文档',
       'from pathlib import Path
import re
from docx import Document

# 先干跑，确认映射关系
plan = []
for p in Path("inbox").glob("*.docx"):
    m = re.search(r"(\d{8})", p.stem)
    if m:
        plan.append((p, p.with_name(m.group(1) + "_" + p.stem.replace(m.group(1), "").strip("_") + ".docx")))

for old, new in plan[:5]:
    print(old.name, "->", new.name)

for old, new in plan:
    if new.exists():
        print("跳过（已存在）", new.name)
        continue
    old.rename(new)

doc = Document("report.docx")
paras = [p.text for p in doc.paragraphs if p.text.strip()]
', NULL
FROM lesson l WHERE l.slug = 'pd-office-docs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'rename 会覆盖同名文件',
       'Path.rename 在部分平台会直接覆盖，覆盖等于丢数据；先判断 exists，或用 shutil.move 到归档目录。改名前把原始清单写成 CSV 留档，出问题还能倒推。', NULL
FROM lesson l WHERE l.slug = 'pd-office-docs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'subprocess.run 传参数列表而不是字符串（shell=False 默认），这样文件名里有空格、引号都不会出问题，也不会被注入。要拿输出就 capture_output=True + text=True，超时要设 timeout，否则子进程挂住会把整个任务拖死。', NULL
FROM lesson l WHERE l.slug = 'pd-subprocess-shell'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '安全地调外部命令',
       'import subprocess

def run(cmd: list[str], timeout=60):
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    if r.returncode != 0:
        raise RuntimeError(f"命令失败 {cmd[0]}: {r.stderr[:400]}")
    return r.stdout

size = run(["du", "-sh", "/data/export"]).split()[0]
run(["gzip", "-f", "/data/export/dump.csv"])

# 需要 shell 特性时才开 shell，且参数必须自己转义
subprocess.run("ls -1 *.csv | wc -l", shell=True, check=True, text=True,
               capture_output=True)
', NULL
FROM lesson l WHERE l.slug = 'pd-subprocess-shell'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'shell=True 是注入入口',
       '拼接用户输入进 shell=True 的命令等于给攻击者一个 shell。优先用列表参数；确实需要管道时可以拆成两步，或用 shlex.quote 处理参数。check=True 让失败变成异常，比手工判 returncode 不容易漏。', NULL
FROM lesson l WHERE l.slug = 'pd-subprocess-shell'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单个 .py 文件长到几百行就该拆包：etl/ 下分 extract、transform、load，公共函数放 utils，入口用 `python -m etl.daily` 而不是 `python daily.py`（保证包内相对导入可用）。依赖用 venv + requirements.txt 或 pyproject.toml 锁版本，别依赖机器上全局装了什么。', NULL
FROM lesson l WHERE l.slug = 'pd-project-layout'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '目录与依赖',
       'etl/
  __init__.py
  config.py
  extract.py
  transform.py
  load.py
  daily.py        # 入口，argparse 在这里
tests/
  test_transform.py
pyproject.toml

python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
pip freeze > requirements.lock
', NULL
FROM lesson l WHERE l.slug = 'pd-project-layout'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别把脚本放 /tmp 跑业务',
       '/tmp 可能被系统清理，重启就没了。代码放固定目录，输出写到明确的 data 目录并按日期分子目录，否则两三个月后没人知道哪个文件是最终版。', NULL
FROM lesson l WHERE l.slug = 'pd-project-layout'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '数据脚本最值得测的是转换逻辑：给一小段固定的输入，断言输出。外部依赖（接口、数据库）用 monkeypatch 或 responses 打桩，让测试不联网、可重复。pytest 的 fixture 适合准备样例 DataFrame，tmp_path 提供临时目录。', NULL
FROM lesson l WHERE l.slug = 'pd-test-mock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '测转换函数',
       'import pandas as pd
import pytest

def test_clean_drops_invalid():
    raw = pd.DataFrame({
        "order_no": ["A1", "A1", None],
        "amount": [100, 100, 50],
    })
    out = clean(raw)
    assert out["order_no"].is_unique
    assert len(out) == 1

def test_fetch_uses_stub(monkeypatch):
    monkeypatch.setattr(etl.extract, "get_json", lambda url, **kw: {"data": []})
    assert etl.extract.orders("2026-11-30") == []

def test_write_tmp(tmp_path):
    out = write(pd.DataFrame({"a": [1]}), tmp_path / "o.csv")
    assert out.exists()
', NULL
FROM lesson l WHERE l.slug = 'pd-test-mock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '给脏数据写用例',
       '真正的 bug 来自空表、全 NULL 列、日期格式混用、金额带千分位。把这些做成夹具比写一百个正常路径的断言有用。测试里不要连生产库，一次误操作代价太大。', NULL
FROM lesson l WHERE l.slug = 'pd-test-mock'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '交付方式看环境：临时任务用 cron + venv，长期服务用容器或 systemd。容器里跑定时任务要处理时区（默认 UTC）和「容器退出即结束」的问题。失败告警要包含任务名、时间、退出码与日志位置，最好带一键重跑命令。', NULL
FROM lesson l WHERE l.slug = 'pd-deploy-run'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '一个最小的定时任务镜像',
       'FROM python:3.12-slim
ENV TZ=Asia/Shanghai PYTHONUNBUFFERED=1
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY etl ./etl
# 容器内用 cron 时，前台进程必须是 cron 本身
RUN apt-get update && apt-get install -y --no-install-recommends cron \
 && rm -rf /var/lib/apt/lists/*
COPY crontab /etc/cron.d/etl
RUN chmod 0644 /etc/cron.d/etl
CMD ["cron", "-f"]
', NULL
FROM lesson l WHERE l.slug = 'pd-deploy-run'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'PYTHONUNBUFFERED 必加',
       '不加的话标准输出被缓冲，日志延迟到进程结束才出现，容器里看起来像「卡住了」。任务要能被重复触发而不产生重复数据，否则重跑本身就是事故。', NULL
FROM lesson l WHERE l.slug = 'pd-deploy-run'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- —— 5. 知识点归属 ——
INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l JOIN knowledge_point kp ON kp.code = 'python.data'
WHERE l.slug IN ('pd-paths-files', 'pd-text-encoding', 'pd-csv-excel', 'pd-json-yaml-config', 'pd-requests-api', 'pd-requests-auth-retry', 'pd-html-parse', 'pd-webhook-notify', 'pd-dataframe-basics', 'pd-index-select', 'pd-clean-groupby', 'pd-merge-concat', 'pd-time-series', 'pd-pivot-apply', 'pd-dtype-memory', 'pd-io-formats', 'pd-data-quality', 'pd-cli-argparse', 'pd-logging-rerun', 'pd-config-env', 'pd-schedule-tasks', 'pd-excel-report', 'pd-matplotlib', 'pd-html-report', 'pd-email-attach', 'pd-office-docs', 'pd-subprocess-shell', 'pd-project-layout', 'pd-test-mock', 'pd-deploy-run')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

-- —— 6. 课程摘要 ——
UPDATE course SET summary = '用 pathlib、requests 与 pandas 把杂乱的表格和接口数据整理成可复用、可定时、可交付的自动化流程',
       updated_at = CURRENT_TIMESTAMP
WHERE slug = 'python-data-automation';
