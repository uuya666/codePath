-- 校招面试流程复盘 课时大纲补全：8 章 16 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '项目讲解'
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '实践清单';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '流程与复盘', 1 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '流程与复盘');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '流程与复盘' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '简历怎么过筛', 2 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '简历怎么过筛');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '简历怎么过筛' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '项目讲解', 3 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '项目讲解');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '项目讲解' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '技术面怎么打', 4 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '技术面怎么打');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '技术面怎么打' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '算法与测评', 5 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '算法与测评');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '算法与测评' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '行为面与 HR', 6 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '行为面与 HR');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '行为面与 HR' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '复盘与心态', 7 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '复盘与心态');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '复盘与心态' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '清单与衔接', 8 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '清单与衔接');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '清单与衔接' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'interview-flow-anonymous', '校招流程（匿名化）', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流程与复盘'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-flow-anonymous');
UPDATE lesson SET title = '校招流程（匿名化）', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流程与复盘')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'interview-flow-anonymous';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'interview-calendar', '时间线与投递节奏', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流程与复盘'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-calendar');
UPDATE lesson SET title = '时间线与投递节奏', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流程与复盘')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'interview-calendar';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'resume-for-campus', '校招简历要点', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '简历怎么过筛'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'resume-for-campus');
UPDATE lesson SET title = '校招简历要点', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '简历怎么过筛')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'resume-for-campus';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'resume-project-bullets', '项目子弹怎么写', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '简历怎么过筛'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'resume-project-bullets');
UPDATE lesson SET title = '项目子弹怎么写', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '简历怎么过筛')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'resume-project-bullets';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'star-project-story', '项目讲解 STAR', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '项目讲解'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'star-project-story');
UPDATE lesson SET title = '项目讲解 STAR', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '项目讲解')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'star-project-story';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'project-deep-dive', '深挖时怎么接', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '项目讲解'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'project-deep-dive');
UPDATE lesson SET title = '深挖时怎么接', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '项目讲解')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'project-deep-dive';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'tech-round-basics', '一面基础怎么答', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '技术面怎么打'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'tech-round-basics');
UPDATE lesson SET title = '一面基础怎么答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '技术面怎么打')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'tech-round-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'tech-round-system', '二面与设计题', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '技术面怎么打'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'tech-round-system');
UPDATE lesson SET title = '二面与设计题', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '技术面怎么打')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'tech-round-system';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'algo-interview-pace', '手撕与机试节奏', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '算法与测评'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'algo-interview-pace');
UPDATE lesson SET title = '手撕与机试节奏', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '算法与测评')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'algo-interview-pace';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'online-assessment-tips', '笔试与测评注意', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '算法与测评'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'online-assessment-tips');
UPDATE lesson SET title = '笔试与测评注意', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '算法与测评')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'online-assessment-tips';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'hr-and-behavior', '动机与行为问题', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '行为面与 HR'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'hr-and-behavior');
UPDATE lesson SET title = '动机与行为问题', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '行为面与 HR')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'hr-and-behavior';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'offer-and-choice', '意向与选择', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '行为面与 HR'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'offer-and-choice');
UPDATE lesson SET title = '意向与选择', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '行为面与 HR')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'offer-and-choice';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'interview-retro', '每场后面的复盘', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '复盘与心态'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-retro');
UPDATE lesson SET title = '每场后面的复盘', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '复盘与心态')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'interview-retro';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'interview-mindset', '压力与节奏', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '复盘与心态'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-mindset');
UPDATE lesson SET title = '压力与节奏', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '复盘与心态')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'interview-mindset';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'campus-interview-checklist', '开面前日清单', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '清单与衔接'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'campus-interview-checklist');
UPDATE lesson SET title = '开面前日清单', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '清单与衔接')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'campus-interview-checklist';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'campus-interview-wrap', '经验课收束', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '清单与衔接'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'campus-interview-wrap');
UPDATE lesson SET title = '经验课收束', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '清单与衔接')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'campus-interview-wrap';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '本节为授权后的匿名化经验总结，不包含姓名、联系方式或未公开内部信息。校招常见链路：网申 / 内推 → 测评 → 一面（基础+项目）→ 二面（深度/系统设计入门）→ HR → 意向与谈薪。公司之间顺序会变，但准备维度相近。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '本节为授权后的匿名化经验总结，不包含姓名、联系方式或未公开内部信息。校招常见链路：网申 / 内推 → 测评 → 一面（基础+项目）→ 二面（深度/系统设计入门）→ HR → 意向与谈薪。公司之间顺序会变，但准备维度相近。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '阶段与准备重点',
       '| 阶段 | 你要证明什么 |
| --- | --- |
| 简历筛选 | 匹配度、可核验项目 |
| 测评 | 基础题速度与准确 |
| 技术一面 | 基础扎实、表达清楚 |
| 技术二面 | 深度、权衡、学习力 |
| HR | 动机、稳定性、沟通 |

把精力按阶段分配，避免「只刷题不练讲述」或反过来。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '阶段与准备重点', body_md = '| 阶段 | 你要证明什么 |
| --- | --- |
| 简历筛选 | 匹配度、可核验项目 |
| 测评 | 基础题速度与准确 |
| 技术一面 | 基础扎实、表达清楚 |
| 技术二面 | 深度、权衡、学习力 |
| HR | 动机、稳定性、沟通 |

把精力按阶段分配，避免「只刷题不练讲述」或反过来。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '时间线',
       '秋招高峰前 2～3 个月：简历定稿 + 项目可讲 + 高频基础过一遍。临时抱佛脚只能碰运气。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '时间线', body_md = '秋招高峰前 2～3 个月：简历定稿 + 项目可讲 + 高频基础过一遍。临时抱佛脚只能碰运气。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '早批 / 正式批 / 补录节奏不同。先投「练手向」再投目标司可以，但不要把唯一心仪岗位当第一次技术面。同一周多场时，预留复盘与休息，避免连环失误。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-calendar'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '早批 / 正式批 / 补录节奏不同。先投「练手向」再投目标司可以，但不要把唯一心仪岗位当第一次技术面。同一周多场时，预留复盘与休息，避免连环失误。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-calendar') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '投递清单',
       '| 项 | 建议 |
| --- | --- |
| 简历版本 | 按方向微调（后端/全栈） |
| 内推 | 有则用，仍要过筛选 |
| 记录 | 表格记进度与反馈 |
| 冲突 | 多 offer 时间先对齐 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-calendar'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '投递清单', body_md = '| 项 | 建议 |
| --- | --- |
| 简历版本 | 按方向微调（后端/全栈） |
| 内推 | 有则用，仍要过筛选 |
| 记录 | 表格记进度与反馈 |
| 冲突 | 多 offer 时间先对齐 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-calendar') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '记录模板',
       '公司 | 轮次 | 问了什么 | 卡点 | 下次怎么改——面试后当天写。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-calendar'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '记录模板', body_md = '公司 | 轮次 | 问了什么 | 卡点 | 下次怎么改——面试后当天写。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-calendar') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-calendar') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '一页优先。项目写清：背景、你的职责、技术栈、可量化结果、难点。课程作业与「跟着教程敲」要诚实标注，夸大容易在深挖时崩。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '一页优先。项目写清：背景、你的职责、技术栈、可量化结果、难点。课程作业与「跟着教程敲」要诚实标注，夸大容易在深挖时崩。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常见减分',
       '| 问题 | 后果 |
| --- | --- |
| 技术名词堆砌 | 深挖答不上 |
| 无结果数字 | 像实训报告 |
| 职责含糊「参与」 | 分不清你做了啥 |
| 错别字 / 排版乱 | 细节印象差 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见减分', body_md = '| 问题 | 后果 |
| --- | --- |
| 技术名词堆砌 | 深挖答不上 |
| 无结果数字 | 像实训报告 |
| 职责含糊「参与」 | 分不清你做了啥 |
| 错别字 / 排版乱 | 细节印象差 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '对照 JD',
       '每投一家，用 JD 关键词检查项目描述是否对齐，但不要伪造经验。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '对照 JD', body_md = '每投一家，用 JD 关键词检查项目描述是否对齐，但不要伪造经验。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '一条子弹尽量：动作 + 对象 + 手段 + 结果。例：「将判题排队改为异步，p95 等待从 12s 降到 3s」。没有生产数据就写实验环境与对比条件，别编造。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '一条子弹尽量：动作 + 对象 + 手段 + 结果。例：「将判题排队改为异步，p95 等待从 12s 降到 3s」。没有生产数据就写实验环境与对比条件，别编造。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '改写示例',
       '# 弱
- 负责后端开发，使用 Spring Boot

# 强
- 设计提交状态机（PENDING/RUNNING/SUCCESS/FAIL），用消息队列解耦判题，失败可重试且幂等', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '改写示例', body_md = '# 弱
- 负责后端开发，使用 Spring Boot

# 强
- 设计提交状态机（PENDING/RUNNING/SUCCESS/FAIL），用消息队列解耦判题，失败可重试且幂等'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '每条都能被追问',
       '写上去的技术，要能讲原理、取舍与踩过的坑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '每条都能被追问', body_md = '写上去的技术，要能讲原理、取舍与踩过的坑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'STAR：Situation（背景）→ Task（任务）→ Action（你做了什么）→ Result（结果）。校招场景下 Action 要具体到模块与决策，避免「我们团队完成了…」全程复数。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'STAR：Situation（背景）→ Task（任务）→ Action（你做了什么）→ Result（结果）。校招场景下 Action 要具体到模块与决策，避免「我们团队完成了…」全程复数。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '90 秒骨架',
       'S：学习站需要异步判题，同步接口会拖垮 API
T：我负责提交接入与状态回传
A：引入队列 + 状态机；超时与重复投递做幂等键
R：压测下 API p95 下降；失败可追踪
（预留 1 个深挖点：幂等怎么做）', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '90 秒骨架', body_md = 'S：学习站需要异步判题，同步接口会拖垮 API
T：我负责提交接入与状态回传
A：引入队列 + 状态机；超时与重复投递做幂等键
R：压测下 API p95 下降；失败可追踪
（预留 1 个深挖点：幂等怎么做）'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '准备 2～3 个项目：一个主讲、一个备用、一个课程/竞赛补充。主讲项目要能撑住 15～20 分钟追问。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '准备 2～3 个项目：一个主讲、一个备用、一个课程/竞赛补充。主讲项目要能撑住 15～20 分钟追问。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '练出声',
       '对着录音讲三遍，删掉口头禅与过长铺垫。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '练出声', body_md = '对着录音讲三遍，删掉口头禅与过长铺垫。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '面试官深挖通常沿着：为什么选这方案 → 还有哪些方案 → 如何验证 → 出了问题怎么办。不会就说边界与学习计划，不要硬编源码细节。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '面试官深挖通常沿着：为什么选这方案 → 还有哪些方案 → 如何验证 → 出了问题怎么办。不会就说边界与学习计划，不要硬编源码细节。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '深挖类型',
       '| 类型 | 应对 |
| --- | --- |
| 原理 | 先结论再分层展开 |
| 对比 | 列 2～3 方案与取舍 |
| 故障 | 现象 → 排查 → 修复 → 预防 |
| 数据 | 给出量级与测量方法 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '深挖类型', body_md = '| 类型 | 应对 |
| --- | --- |
| 原理 | 先结论再分层展开 |
| 对比 | 列 2～3 方案与取舍 |
| 故障 | 现象 → 排查 → 修复 → 预防 |
| 数据 | 给出量级与测量方法 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '画图',
       '请求链路、状态机、表关系——白板上能画出来加分明显。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '画图', body_md = '请求链路、状态机、表关系——白板上能画出来加分明显。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '基础题先给结论，再补条件与例外。答「HashMap」不要只背结构，要能连到扩容、树化、并发问题。算法题先沟通思路与复杂度，再写代码。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '基础题先给结论，再补条件与例外。答「HashMap」不要只背结构，要能连到扩容、树化、并发问题。算法题先沟通思路与复杂度，再写代码。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '表达结构',
       '| 步骤 | 内容 |
| --- | --- |
| 1 | 一句话结论 |
| 2 | 关键机制 / 复杂度 |
| 3 | 适用与不适用 |
| 4 | 一句追问预判 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '表达结构', body_md = '| 步骤 | 内容 |
| --- | --- |
| 1 | 一句话结论 |
| 2 | 关键机制 / 复杂度 |
| 3 | 适用与不适用 |
| 4 | 一句追问预判 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '不会的题',
       '复述题意 → 说已知 → 问约束 → 给暴力解。沉默过久比错误思路更减分。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不会的题', body_md = '复述题意 → 说已知 → 问约束 → 给暴力解。沉默过久比错误思路更减分。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '校招设计题多为「迷你系统」：短链、题库提交、피드。先澄清：规模、一致性、读写比、延迟。再画模块，再谈存储与瓶颈。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '校招设计题多为「迷你系统」：短链、题库提交、피드。先澄清：规模、一致性、读写比、延迟。再画模块，再谈存储与瓶颈。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '设计题开场',
       '1. 澄清：QPS？是否要登录？数据保留多久？
2. 目标：可用性 / 一致性偏哪边？
3. 模块：接入 → 服务 → 存储 → 异步
4. 瓶颈：哪里会先挂，怎么扩', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '设计题开场', body_md = '1. 澄清：QPS？是否要登录？数据保留多久？
2. 目标：可用性 / 一致性偏哪边？
3. 模块：接入 → 服务 → 存储 → 异步
4. 瓶颈：哪里会先挂，怎么扩'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别一上来上微服务',
       '单体 + 清晰模块边界往往更合适；提到分布式要能讲代价。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别一上来上微服务', body_md = '单体 + 清晰模块边界往往更合适；提到分布式要能讲代价。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '机试：先过样例再优化；注意输入输出格式。白板/共享文档：先思路后代码，边写边解释。常见主题：数组字符串、哈希、双指针、树、BFS/DFS、堆与排序。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'algo-interview-pace'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '机试：先过样例再优化；注意输入输出格式。白板/共享文档：先思路后代码，边写边解释。常见主题：数组字符串、哈希、双指针、树、BFS/DFS、堆与排序。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'algo-interview-pace') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '临场清单',
       '| 项 | 做 |
| --- | --- |
| 边界 | 空、单元素、重复、溢出 |
| 复杂度 | 说清时间空间 |
| 可读 | 命名与小函数 |
| 自测 | 口述 2 组用例 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'algo-interview-pace'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '临场清单', body_md = '| 项 | 做 |
| --- | --- |
| 边界 | 空、单元素、重复、溢出 |
| 复杂度 | 说清时间空间 |
| 可读 | 命名与小函数 |
| 自测 | 口述 2 组用例 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'algo-interview-pace') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '与本站练习联动',
       '用题库按标签刷，并练「讲解给你的橡皮鸭听」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'algo-interview-pace'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '与本站练习联动', body_md = '用题库按标签刷，并练「讲解给你的橡皮鸭听」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'algo-interview-pace') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'algo-interview-pace') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '行测 / 性格测评按要求完成即可，不要过度解读。编程笔试注意语言版本与库限制；作弊被抓得不偿失。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'online-assessment-tips'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '行测 / 性格测评按要求完成即可，不要过度解读。编程笔试注意语言版本与库限制；作弊被抓得不偿失。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'online-assessment-tips') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '环境',
       '提前试摄像头、IDE、网络；备用热点能救急。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'online-assessment-tips'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '环境', body_md = '提前试摄像头、IDE、网络；备用热点能救急。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'online-assessment-tips') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'online-assessment-tips') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '常见问：为何投我们、职业规划、最难的冲突、失败经历。用事实说话，避免贬低前东家或同学。技术岗也要能讲协作：怎么对齐需求、怎么 Code Review。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '常见问：为何投我们、职业规划、最难的冲突、失败经历。用事实说话，避免贬低前东家或同学。技术岗也要能讲协作：怎么对齐需求、怎么 Code Review。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '回答要点',
       '| 问题 | 要点 |
| --- | --- |
| 为何本公司 | 业务/技术匹配，具体到点 |
| 优缺点 | 缺点带改进动作 |
| 失败 | 归因可改，有复盘 |
| 薪资 | 有区间与依据，别先跳价 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '回答要点', body_md = '| 问题 | 要点 |
| --- | --- |
| 为何本公司 | 业务/技术匹配，具体到点 |
| 优缺点 | 缺点带改进动作 |
| 失败 | 归因可改，有复盘 |
| 薪资 | 有区间与依据，别先跳价 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '一致性',
       '简历、自我介绍、HR 叙述要同一套故事，细节对得上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '一致性', body_md = '简历、自我介绍、HR 叙述要同一套故事，细节对得上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '比较：业务方向、团队培养、技术栈、地点、总包与试用。问清楚岗位画像；必要时可礼貌要时间。毁约有成本，决定前核对劳动合同关键条款。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '比较：业务方向、团队培养、技术栈、地点、总包与试用。问清楚岗位画像；必要时可礼貌要时间。毁约有成本，决定前核对劳动合同关键条款。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '信息来源',
       '优先官网、学长学姐一手信息；匿名帖当作参考而非唯一依据。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '信息来源', body_md = '优先官网、学长学姐一手信息；匿名帖当作参考而非唯一依据。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '当天记下：问到的知识点、卡壳题、表达问题。归类：知识缺口 / 表达结构 / 临场心态。缺口补进学习计划；表达问题靠再练 STAR 与录音。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '当天记下：问到的知识点、卡壳题、表达问题。归类：知识缺口 / 表达结构 / 临场心态。缺口补进学习计划；表达问题靠再练 STAR 与录音。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '复盘四问',
       '1. 哪个回答可以更短更清晰？
2. 哪道题下次怎么答？
3. 项目哪段被追问最深？
4. 明天只改一件事是什么？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '复盘四问', body_md = '1. 哪个回答可以更短更清晰？
2. 哪道题下次怎么答？
3. 项目哪段被追问最深？
4. 明天只改一件事是什么？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '不要只加时长',
       '无效加时刷题不如针对性补一个薄弱模块。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要只加时长', body_md = '无效加时刷题不如针对性补一个薄弱模块。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '连续挂很常见。把单场当采样，不把自我价值绑死在一次结果上。睡眠与运动直接影响临场表现；病了就改期。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '连续挂很常见。把单场当采样，不把自我价值绑死在一次结果上。睡眠与运动直接影响临场表现；病了就改期。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '模拟面',
       '找同学互面或对着题单计时，比只看题解更接近实战。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '模拟面', body_md = '找同学互面或对着题单计时，比只看题解更接近实战。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '开面前后对照本清单，减少低级失误。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '开面前后对照本清单，减少低级失误。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '清单',
       '| 项 | 完成？ |
| --- | --- |
| 简历与投递岗位一致 | |
| 主项目 STAR 90 秒 | |
| 深挖点 3 个可讲 | |
| 高频基础过轮 | |
| 算法计时模拟 | |
| 设备与网络 | |
| 复盘表格已建 | |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '清单', body_md = '| 项 | 完成？ |
| --- | --- |
| 简历与投递岗位一致 | |
| 主项目 STAR 90 秒 | |
| 深挖点 3 个可讲 | |
| 高频基础过轮 | |
| 算法计时模拟 | |
| 设备与网络 | |
| 复盘表格已建 | |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '与题库课衔接',
       '具体题解见《高频面试题精选》；本课专注流程与表达。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '与题库课衔接', body_md = '具体题解见《高频面试题精选》；本课专注流程与表达。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流程可预期，表现靠准备。把项目讲清楚、基础答明白、每场有复盘，比追逐小道消息更有效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流程可预期，表现靠准备。把项目讲清楚、基础答明白、每场有复盘，比追逐小道消息更有效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '作品沉淀',
       '集训营与题库练习能变成可讲项目；边做边记「难点与结果」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '作品沉淀', body_md = '集训营与题库练习能变成可讲项目；边做边记「难点与结果」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap') AND sort_order > 2;

