-- 校招面试流程复盘 课时大纲补全：8 章 16 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '项目讲解'
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '实践清单';

UPDATE chapter SET title = '练手项目'
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '算法与测评';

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
SELECT co.id, '练手项目', 4 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '练手项目');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '练手项目' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '技术面怎么打', 5 FROM course co
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '技术面怎么打');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND title = '技术面怎么打' AND sort_order <> 5;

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
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流程与复盘'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-flow-anonymous');
UPDATE lesson SET title = '校招流程（匿名化）', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流程与复盘')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'interview-flow-anonymous';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'interview-format-roles', '面试形式与角色', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流程与复盘'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-format-roles');
UPDATE lesson SET title = '面试形式与角色', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流程与复盘')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'interview-format-roles';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'resume-for-campus', '简历结构与注意事项', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '简历怎么过筛'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'resume-for-campus');
UPDATE lesson SET title = '简历结构与注意事项', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '简历怎么过筛')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'resume-for-campus';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'resume-skills-formula', '职业技能怎么写', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '简历怎么过筛'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'resume-skills-formula');
UPDATE lesson SET title = '职业技能怎么写', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '简历怎么过筛')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'resume-skills-formula';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'star-project-story', '项目讲解 STAR', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '项目讲解'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'star-project-story');
UPDATE lesson SET title = '项目讲解 STAR', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '项目讲解')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'star-project-story';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'project-deep-dive', '模块如何吃透', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '项目讲解'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'project-deep-dive');
UPDATE lesson SET title = '模块如何吃透', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '项目讲解')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'project-deep-dive';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'practice-project-source', '应届生项目从哪来', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '练手项目'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'practice-project-source');
UPDATE lesson SET title = '应届生项目从哪来', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '练手项目')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'practice-project-source';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'practice-project-depth', '如何深挖一个模块', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '练手项目'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'practice-project-depth');
UPDATE lesson SET title = '如何深挖一个模块', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '练手项目')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'practice-project-depth';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'tech-round-basics', '一面基础怎么答', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '技术面怎么打'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'tech-round-basics');
UPDATE lesson SET title = '一面基础怎么答', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '技术面怎么打')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'tech-round-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'tech-round-system', '二面与场景题', 2,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '技术面怎么打'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'tech-round-system');
UPDATE lesson SET title = '二面与场景题', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '技术面怎么打')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'tech-round-system';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'hr-and-behavior', '动机与行为问题', 1,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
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
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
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
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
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
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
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
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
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
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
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
       '本节为授权后的匿名化经验总结，不包含姓名、联系方式或未公开内部信息。大厂后端校招常见链路：简历过筛 → 测评/机试 → 技术一面 → 技术二面/交叉 → HR。轮次因公司而异，但准备维度一致：简历可聊、项目可挖、基础能讲清。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '本节为授权后的匿名化经验总结，不包含姓名、联系方式或未公开内部信息。大厂后端校招常见链路：简历过筛 → 测评/机试 → 技术一面 → 技术二面/交叉 → HR。轮次因公司而异，但准备维度一致：简历可聊、项目可挖、基础能讲清。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '筛选两道门',
       '| 关卡 | 看什么 |
| --- | --- |
| HR / 平台筛 | 学历院校、经验匹配、跳槽频率、关键词命中 |
| 业务负责人 | 技术栈是否贴项目、业务背景、高并发/云等加分项 |

石沉大海常见原因：市场供需、简历关键词不对、技能写了聊不深。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '筛选两道门', body_md = '| 关卡 | 看什么 |
| --- | --- |
| HR / 平台筛 | 学历院校、经验匹配、跳槽频率、关键词命中 |
| 业务负责人 | 技术栈是否贴项目、业务背景、高并发/云等加分项 |

石沉大海常见原因：市场供需、简历关键词不对、技能写了聊不深。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '目标定高一档',
       '想进中厂，按大厂标准准备；想要目标薪资，按更高一档补齐短板。准备与复盘比「海投数量」更决定结果。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '目标定高一档', body_md = '想进中厂，按大厂标准准备；想要目标薪资，按更高一档补齐短板。准备与复盘比「海投数量」更决定结果。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '形式：单轮技术、两轮技术 + HR、多轮交叉。角色：资深开发偏基础与项目深度；业务负责人偏思考与抗压；HR 看动机、沟通、协作与稳定性。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '形式：单轮技术、两轮技术 + HR、多轮交叉。角色：资深开发偏基础与项目深度；业务负责人偏思考与抗压；HR 看动机、沟通、协作与稳定性。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '当场在考什么',
       '| 环节 | 重点 |
| --- | --- |
| 自我介绍 | 阶段清晰、导向项目 |
| 项目介绍 | 总分结构、可追问点 |
| 模块深挖 | 业务 + 技术实现 |
| 基础题 | 结论→机制→边界 |
| HR | 故事一致、无硬伤 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '当场在考什么', body_md = '| 环节 | 重点 |
| --- | --- |
| 自我介绍 | 阶段清晰、导向项目 |
| 项目介绍 | 总分结构、可追问点 |
| 模块深挖 | 业务 + 技术实现 |
| 基础题 | 结论→机制→边界 |
| HR | 故事一致、无硬伤 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '准备 + 复盘',
       '写在简历上的模块，提前准备「审核什么 / 用什么技术 / 延时怎么做」这类追问。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '准备 + 复盘', body_md = '写在简历上的模块，提前准备「审核什么 / 用什么技术 / 延时怎么做」这类追问。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '完整结构通常含：基本信息、教育、求职意向、经历、职业技能、项目、优势/荣誉。真实前提下可突出难点与亮点，不要夸张到自己讲不清。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '完整结构通常含：基本信息、教育、求职意向、经历、职业技能、项目、优势/荣誉。真实前提下可突出难点与亮点，不要夸张到自己讲不清。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '减分项',
       '| 问题 | 后果 |
| --- | --- |
| 技能堆砌不能聊 | 深挖崩盘 |
| 项目无指标无职责 | 像实训报告 |
| 与 JD 完全不对齐 | HR 直接滤掉 |
| 排版错字 | 细节印象差 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '减分项', body_md = '| 问题 | 后果 |
| --- | --- |
| 技能堆砌不能聊 | 深挖崩盘 |
| 项目无指标无职责 | 像实训报告 |
| 与 JD 完全不对齐 | HR 直接滤掉 |
| 排版错字 | 细节印象差 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '黄金位置',
       '职业技能放在 HR 扫视区；公式可以理解为「必要技术 + 差异化技术」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '黄金位置', body_md = '职业技能放在 HR 扫视区；公式可以理解为「必要技术 + 差异化技术」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '写在简历上的必须能聊。校招/初中级：Spring Boot + 数据访问 + Redis/MySQL 打底，再按年限加 2～4 项能展开的（MQ、JVM、并发、微服务、检索等）。同一技术分档描述：会用 / 理解机制 / 能讲集群与踩坑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '写在简历上的必须能聊。校招/初中级：Spring Boot + 数据访问 + Redis/MySQL 打底，再按年限加 2～4 项能展开的（MQ、JVM、并发、微服务、检索等）。同一技术分档描述：会用 / 理解机制 / 能讲集群与踩坑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '描述力度对比',
       '# 弱
熟悉 Redis

# 强（须自己真能讲）
理解 Redis 常见数据结构与缓存场景；能说明穿透/击穿/雪崩与双写一致性的取舍；分布式锁用过 SET NX + 过期，知道误删与续期问题', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '描述力度对比', body_md = '# 弱
熟悉 Redis

# 强（须自己真能讲）
理解 Redis 常见数据结构与缓存场景；能说明穿透/击穿/雪崩与双写一致性的取舍；分布式锁用过 SET NX + 过期，知道误删与续期问题'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '引导提问',
       '技能写法可以引导面试官问你准备好的点，而不是随机深挖盲区。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '引导提问', body_md = '技能写法可以引导面试官问你准备好的点，而不是随机深挖盲区。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'STAR：Situation → Task → Action → Result。项目描述要有名称、周期、技术栈、简介、负责模块。尽量写出主导设计（0-1 或 1-2）与可核对指标（QPS、数据量、耗时）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'STAR：Situation → Task → Action → Result。项目描述要有名称、周期、技术栈、简介、负责模块。尽量写出主导设计（0-1 或 1-2）与可核对指标（QPS、数据量、耗时）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '90 秒骨架',
       'S：学习站需要异步判题，同步会拖垮 API
T：我负责提交接入与状态回传
A：队列 + 状态机；超时与重复投递做幂等
R：压测下 API p95 下降；失败可追踪
深挖点：幂等键 / 死信 / 可观测', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '90 秒骨架', body_md = 'S：学习站需要异步判题，同步会拖垮 API
T：我负责提交接入与状态回传
A：队列 + 状态机；超时与重复投递做幂等
R：压测下 API p95 下降；失败可追踪
深挖点：幂等键 / 死信 / 可观测'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '练出声',
       '对着录音讲三遍；删掉「然后然后」和过长铺垫。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '练出声', body_md = '对着录音讲三遍；删掉「然后然后」和过长铺垫。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '每个主打模块按三问准备：功能怎么实现、常见问题有哪些、系统设计如何扩展。例：权限——登录方式与 RBAC、token 刷新与 XSS、扩展与可用性。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '每个主打模块按三问准备：功能怎么实现、常见问题有哪些、系统设计如何扩展。例：权限——登录方式与 RBAC、token 刷新与 XSS、扩展与可用性。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '高价值通用模块',
       '| 模块 | 为何加分 |
| --- | --- |
| 权限认证 | 几乎所有业务都有 |
| 缓存 / 秒杀 | 易挖并发与一致性 |
| 搜索 / 消息 | 展示中间件真实度 |
| 订单 / 支付 | 业务闭环与幂等 |
| 文件 / 日志 | 工程完整性 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '高价值通用模块', body_md = '| 模块 | 为何加分 |
| --- | --- |
| 权限认证 | 几乎所有业务都有 |
| 缓存 / 秒杀 | 易挖并发与一致性 |
| 搜索 / 消息 | 展示中间件真实度 |
| 订单 / 支付 | 业务闭环与幂等 |
| 文件 / 日志 | 工程完整性 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '画图',
       '请求链路、状态机、表关系能画出来，深挖更稳。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '画图', body_md = '请求链路、状态机、表关系能画出来，深挖更稳。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '来源：开源仓库、完整教学项目、站内集训营物料。标准：能本地跑通、能 Debug、能独立复述业务，再选 1～2 点深挖。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '来源：开源仓库、完整教学项目、站内集训营物料。标准：能本地跑通、能 Debug、能独立复述业务，再选 1～2 点深挖。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '学习程度',
       '| 级别 | 标准 |
| --- | --- |
| 初级 | 跑通主流程 |
| 中级 | 讲清模块与表 |
| 加分 | 能改方案并说明取舍 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '学习程度', body_md = '| 级别 | 标准 |
| --- | --- |
| 初级 | 跑通主流程 |
| 中级 | 讲清模块与表 |
| 加分 | 能改方案并说明取舍 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '嵌得进简历',
       '优先通用模块（权限、缓存、消息），方便嵌到不同项目叙述里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '嵌得进简历', body_md = '优先通用模块（权限、缓存、消息），方便嵌到不同项目叙述里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '多方位参考：官方文档、源码关键路径、同类开源实现、故障博客。输出物：一页架构图 + 追问清单 + 自己踩过的坑。避免「只看视频不会改代码」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '多方位参考：官方文档、源码关键路径、同类开源实现、故障博客。输出物：一页架构图 + 追问清单 + 自己踩过的坑。避免「只看视频不会改代码」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '与 CodePath 联动',
       '官方营 ERP/WMS/客服等可直接变成可讲项目；记下指标与决策。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '与 CodePath 联动', body_md = '官方营 ERP/WMS/客服等可直接变成可讲项目；记下指标与决策。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '先结论，再机制，再边界。集合 / 并发 / MySQL / Redis / Spring 是大厂后端高频；细题见《高频面试题精选》，本课管表达结构。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '先结论，再机制，再边界。集合 / 并发 / MySQL / Redis / Spring 是大厂后端高频；细题见《高频面试题精选》，本课管表达结构。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '表达四步',
       '| 步 | 内容 |
| --- | --- |
| 1 | 一句话结论 |
| 2 | 关键机制 |
| 3 | 适用 / 不适用 |
| 4 | 一句追问预判 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '表达四步', body_md = '| 步 | 内容 |
| --- | --- |
| 1 | 一句话结论 |
| 2 | 关键机制 |
| 3 | 适用 / 不适用 |
| 4 | 一句追问预判 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '不会时',
       '复述题意 → 已知 → 约束 → 暴力解；沉默过久更减分。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不会时', body_md = '复述题意 → 已知 → 约束 → 暴力解；沉默过久更减分。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '场景题常从简历技术切入：「项目里 Redis 用在哪」——既验证真实性，又打开穿透/锁/集群追问。先结合项目说场景，再答通用方案。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '场景题常从简历技术切入：「项目里 Redis 用在哪」——既验证真实性，又打开穿透/锁/集群追问。先结合项目说场景，再答通用方案。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '设计题开场',
       '1. 澄清 QPS、一致性、读写比
2. 画模块：接入 → 服务 → 存储 → 异步
3. 说瓶颈与降级
4. 别一上来上微服务', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '设计题开场', body_md = '1. 澄清 QPS、一致性、读写比
2. 画模块：接入 → 服务 → 存储 → 异步
3. 说瓶颈与降级
4. 别一上来上微服务'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '技术栈诚实',
       '没用过的集群模式不要写；被追问主从脑裂时硬编风险极大。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '技术栈诚实', body_md = '没用过的集群模式不要写；被追问主从脑裂时硬编风险极大。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'HR 辅助考察性格、沟通、协作、学习力。技术叙事与 HR 叙事必须一致；缺点要带改进动作。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'HR 辅助考察性格、沟通、协作、学习力。技术叙事与 HR 叙事必须一致；缺点要带改进动作。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '薪资',
       '有区间与依据；先问清岗位与总包结构再谈数字。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '薪资', body_md = '有区间与依据；先问清岗位与总包结构再谈数字。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '比较业务、团队培养、技术栈、地点、总包与试用条款。多 offer 对齐时间；决定前核对合同关键点。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '比较业务、团队培养、技术栈、地点、总包与试用条款。多 offer 对齐时间；决定前核对合同关键点。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '信息源',
       '官网与学长学姐一手信息优先；匿名帖仅作参考。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '信息源', body_md = '官网与学长学姐一手信息优先；匿名帖仅作参考。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '当天记录：问到的点、卡壳题、表达问题。归类为知识缺口 / 表达 / 心态，明天只改一件事。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '当天记录：问到的点、卡壳题、表达问题。归类为知识缺口 / 表达 / 心态，明天只改一件事。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '复盘四问',
       '1. 哪段可以更短更清晰？
2. 哪题下次怎么答？
3. 项目哪段挖得最深？
4. 明天只补哪一块？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '复盘四问', body_md = '1. 哪段可以更短更清晰？
2. 哪题下次怎么答？
3. 项目哪段挖得最深？
4. 明天只补哪一块？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '针对性补强',
       '找出不足再补，比无差别海刷更有效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '针对性补强', body_md = '找出不足再补，比无差别海刷更有效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '连续挂很常见。把单场当采样。学历短期难改时，用可验证的技术深度说话；睡眠与模拟面直接影响发挥。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '连续挂很常见。把单场当采样。学历短期难改时，用可验证的技术深度说话；睡眠与模拟面直接影响发挥。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '模拟面',
       '互面或计时口述，比只看题解更接近实战。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '模拟面', body_md = '互面或计时口述，比只看题解更接近实战。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 1, NULL, '清单',
       '| 项 | 完成？ |
| --- | --- |
| 技能条条能聊 | |
| 主项目 STAR + 三问 | |
| 缓存/锁/事务等高频过轮 | |
| 算法计时模拟 | |
| 设备网络 | |
| 复盘表已建 | |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '清单', body_md = '| 项 | 完成？ |
| --- | --- |
| 技能条条能聊 | |
| 主项目 STAR + 三问 | |
| 缓存/锁/事务等高频过轮 | |
| 算法计时模拟 | |
| 设备网络 | |
| 复盘表已建 | |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '衔接题库课',
       '专题细题按《高频面试题精选》的集合 / 并发 / JVM / Redis / MySQL / 框架 / MQ / 微服务章推进。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '衔接题库课', body_md = '专题细题按《高频面试题精选》的集合 / 并发 / JVM / Redis / MySQL / 框架 / MQ / 微服务章推进。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '过筛靠简历真实与关键词；过技术靠项目深度与基础表达；过 HR 靠一致与沟通。三门课（流程 / 题库 / 站内专题课）一起用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '过筛靠简历真实与关键词；过技术靠项目深度与基础表达；过 HR 靠一致与沟通。三门课（流程 / 题库 / 站内专题课）一起用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '作品沉淀',
       '集训营与题库练习记成「难点 + 结果」，面试时直接复用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '作品沉淀', body_md = '集训营与题库练习记成「难点 + 结果」，面试时直接复用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap') AND sort_order > 2;

