-- 校招面试流程复盘 课时大纲补全：8 章 24 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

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
SELECT ch.id, co.id, 'interview-self-intro', '自我介绍怎么讲', 3,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流程与复盘'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-self-intro');
UPDATE lesson SET title = '自我介绍怎么讲', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流程与复盘')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'interview-self-intro';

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
SELECT ch.id, co.id, 'resume-project-bullets', '项目经历怎么写', 3,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '简历怎么过筛'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'resume-project-bullets');
UPDATE lesson SET title = '项目经历怎么写', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '简历怎么过筛')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'resume-project-bullets';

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
SELECT ch.id, co.id, 'project-story-pitfalls', '深挖时别踩的坑', 3,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '项目讲解'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'project-story-pitfalls');
UPDATE lesson SET title = '深挖时别踩的坑', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '项目讲解')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'project-story-pitfalls';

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
SELECT ch.id, co.id, 'practice-project-modules', '该练哪些模块', 3,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '练手项目'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'practice-project-modules');
UPDATE lesson SET title = '该练哪些模块', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '练手项目')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'practice-project-modules';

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
SELECT ch.id, co.id, 'tech-round-algo', '手撕与机试节奏', 3,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '技术面怎么打'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'tech-round-algo');
UPDATE lesson SET title = '手撕与机试节奏', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '技术面怎么打')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'tech-round-algo';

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
SELECT ch.id, co.id, 'hr-salary-talk', '谈薪注意', 3,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '行为面与 HR'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'hr-salary-talk');
UPDATE lesson SET title = '谈薪注意', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '行为面与 HR')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'hr-salary-talk';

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
SELECT ch.id, co.id, 'interview-prep-plan', '准备节奏建议', 3,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '复盘与心态'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'interview-prep-plan');
UPDATE lesson SET title = '准备节奏建议', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '复盘与心态')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'interview-prep-plan';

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

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'campus-kb-map', '与专题知识库的对应', 3,
       'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验与公开面试方法论整理·非第三方课件原文·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '清单与衔接'
WHERE co.slug = 'campus-interview-flow'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'campus-kb-map');
UPDATE lesson SET title = '与专题知识库的对应', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '清单与衔接')
WHERE course_id = (SELECT id FROM course WHERE slug = 'campus-interview-flow') AND slug = 'campus-kb-map';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '本节为授权后的匿名化经验总结，不含姓名、联系方式或未公开内部信息。常见链路：简历过筛 → 测评/机试 → 技术一面 → 二面/交叉 → HR。石沉大海常见原因：市场供需、关键词不匹配、技能写了聊不深。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '本节为授权后的匿名化经验总结，不含姓名、联系方式或未公开内部信息。常见链路：简历过筛 → 测评/机试 → 技术一面 → 二面/交叉 → HR。石沉大海常见原因：市场供需、关键词不匹配、技能写了聊不深。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '两道筛',
       '| 关卡 | 看什么 |
| --- | --- |
| HR / 招聘平台 | 学历院校、经验年限、跳槽频率、关键词 |
| 业务负责人 | 技术栈贴项目、业务背景、高并发/云等加分 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两道筛', body_md = '| 关卡 | 看什么 |
| --- | --- |
| HR / 招聘平台 | 学历院校、经验年限、跳槽频率、关键词 |
| 业务负责人 | 技术栈贴项目、业务背景、高并发/云等加分 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '目标定高一档',
       '想进中厂按大厂标准准备；目标薪资按更高一档补短板。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '目标定高一档', body_md = '想进中厂按大厂标准准备；目标薪资按更高一档补短板。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-flow-anonymous') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单轮技术、两轮技术+HR、多轮交叉因公司而异。资深开发偏基础与项目深度；业务负责人偏思考与抗压；HR 看动机、沟通、协作、稳定性。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '单轮技术、两轮技术+HR、多轮交叉因公司而异。资深开发偏基础与项目深度；业务负责人偏思考与抗压；HR 看动机、沟通、协作、稳定性。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '当场结构',
       '| 环节 | 重点 |
| --- | --- |
| 自我介绍 | 阶段清晰、导向项目 |
| 项目介绍 | 总分结构 |
| 模块深挖 | 业务 + 实现 |
| 基础题 | 结论→机制→边界 |
| HR | 故事一致 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '当场结构', body_md = '| 环节 | 重点 |
| --- | --- |
| 自我介绍 | 阶段清晰、导向项目 |
| 项目介绍 | 总分结构 |
| 模块深挖 | 业务 + 实现 |
| 基础题 | 结论→机制→边界 |
| HR | 故事一致 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '准备+复盘',
       '简历上每个模块预演追问：做什么、用什么技术、边界与指标。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '准备+复盘', body_md = '简历上每个模块预演追问：做什么、用什么技术、边界与指标。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-format-roles') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '60～90 秒：身份 → 2～3 段经历/项目 → 与岗位匹配点 → 收束。总分结构；避免流水账从小学讲起。技术面自我介绍要埋下希望被问的项目钩子。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-self-intro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '60～90 秒：身份 → 2～3 段经历/项目 → 与岗位匹配点 → 收束。总分结构；避免流水账从小学讲起。技术面自我介绍要埋下希望被问的项目钩子。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-self-intro') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '骨架',
       '我是…，方向后端。
最近一段：负责…模块，技术栈…，结果…
之前：…
和贵司…方向匹配，今天想重点聊聊…', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-self-intro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '骨架', body_md = '我是…，方向后端。
最近一段：负责…模块，技术栈…，结果…
之前：…
和贵司…方向匹配，今天想重点聊聊…'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-self-intro') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '录音三遍',
       '删口头禅；数字与简历一致。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-self-intro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '录音三遍', body_md = '删口头禅；数字与简历一致。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-self-intro') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-self-intro') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '结构：基本信息、教育、意向、经历、职业技能、项目、优势/荣誉。真实前提下突出难点与亮点；夸张到讲不清等于挖坑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '结构：基本信息、教育、意向、经历、职业技能、项目、优势/荣誉。真实前提下突出难点与亮点；夸张到讲不清等于挖坑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '减分',
       '| 问题 | 后果 |
| --- | --- |
| 技能不能聊 | 深挖崩 |
| 无指标无职责 | 像实训报告 |
| 与 JD 不对齐 | 直接滤掉 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '减分', body_md = '| 问题 | 后果 |
| --- | --- |
| 技能不能聊 | 深挖崩 |
| 无指标无职责 | 像实训报告 |
| 与 JD 不对齐 | 直接滤掉 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '黄金位置',
       '职业技能放在 HR 扫视区。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '黄金位置', body_md = '职业技能放在 HR 扫视区。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-for-campus') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '写上的必须能聊。公式直觉：必要技术（Spring Boot + DB + Redis 等）+ 差异化技术（MQ/JVM/微服务等）。按年限控制「能展开」的条数，避免名词堆砌。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '写上的必须能聊。公式直觉：必要技术（Spring Boot + DB + Redis 等）+ 差异化技术（MQ/JVM/微服务等）。按年限控制「能展开」的条数，避免名词堆砌。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '力度对比',
       '# 弱：熟悉 Redis
# 强：能说明缓存场景与穿透/击穿/雪崩取舍；锁用过 SET NX+过期，知误删与续期问题', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '力度对比', body_md = '# 弱：熟悉 Redis
# 强：能说明缓存场景与穿透/击穿/雪崩取舍；锁用过 SET NX+过期，知误删与续期问题'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '引导提问',
       '写法引导面试官问你准备好的点。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '引导提问', body_md = '写法引导面试官问你准备好的点。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-skills-formula') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '名称、周期、技术栈、简介、负责模块。体现主导设计（0-1 或 1-2）与指标（QPS、数据量、耗时）。旧项目可只留标题；写上的必须能聊。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '名称、周期、技术栈、简介、负责模块。体现主导设计（0-1 或 1-2）与指标（QPS、数据量、耗时）。旧项目可只留标题；写上的必须能聊。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '子弹',
       '- 设计提交状态机，队列解耦判题；失败可重试且幂等
- 热点接口 Cache-Aside，过期打散，p95 从 … 到 …（测条件写清）', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '子弹', body_md = '- 设计提交状态机，队列解耦判题；失败可重试且幂等
- 热点接口 Cache-Aside，过期打散，p95 从 … 到 …（测条件写清）'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '业务或技术深度',
       '二选一写透，比样样浅更好。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '业务或技术深度', body_md = '二选一写透，比样样浅更好。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'resume-project-bullets') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Situation → Task → Action → Result。Action 用「我」；预留 2～3 个深挖点。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Situation → Task → Action → Result。Action 用「我」；预留 2～3 个深挖点。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '90 秒',
       'S：同步判题拖垮 API
T：提交接入与状态回传
A：队列 + 状态机 + 幂等键
R：API p95 下降；失败可追踪', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '90 秒', body_md = 'S：同步判题拖垮 API
T：提交接入与状态回传
A：队列 + 状态机 + 幂等键
R：API p95 下降；失败可追踪'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '练出声',
       '录音删废话。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '练出声', body_md = '录音删废话。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'star-project-story') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '每模块三问：功能怎么实现、常见问题、如何扩展高可用。例权限：登录方式与 RBAC、token 刷新与 XSS、扩展性。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '每模块三问：功能怎么实现、常见问题、如何扩展高可用。例权限：登录方式与 RBAC、token 刷新与 XSS、扩展性。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '高价值模块',
       '| 模块 | 易挖点 |
| --- | --- |
| 权限 | 认证鉴权 |
| 缓存/秒杀 | 并发一致 |
| 搜索/消息 | 中间件 |
| 订单/支付 | 幂等闭环 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '高价值模块', body_md = '| 模块 | 易挖点 |
| --- | --- |
| 权限 | 认证鉴权 |
| 缓存/秒杀 | 并发一致 |
| 搜索/消息 | 中间件 |
| 订单/支付 | 幂等闭环 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '画图',
       '链路、状态机、表关系。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '画图', body_md = '链路、状态机、表关系。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-deep-dive') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '不会就说边界与学习计划，勿编源码细节。团队复数「我们」过多会被追问职责。数字说不清测量方法等于没说。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-story-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '不会就说边界与学习计划，勿编源码细节。团队复数「我们」过多会被追问职责。数字说不清测量方法等于没说。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-story-pitfalls') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '冲突资料',
       '方案对比：列 2～3 选项与取舍，比唯一正确答案更像做过。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-story-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '冲突资料', body_md = '方案对比：列 2～3 选项与取舍，比唯一正确答案更像做过。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-story-pitfalls') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'project-story-pitfalls') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '开源仓库、完整教学项目、站内集训营。先跑通 Debug，再选 1～2 点深挖。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '开源仓库、完整教学项目、站内集训营。先跑通 Debug，再选 1～2 点深挖。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '程度',
       '| 级 | 标准 |
| --- | --- |
| 初级 | 跑通主流程 |
| 中级 | 讲清模块与表 |
| 加分 | 能改方案说取舍 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '程度', body_md = '| 级 | 标准 |
| --- | --- |
| 初级 | 跑通主流程 |
| 中级 | 讲清模块与表 |
| 加分 | 能改方案说取舍 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '通用模块',
       '权限、缓存、消息易嵌进不同项目叙述。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '通用模块', body_md = '权限、缓存、消息易嵌进不同项目叙述。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-source') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '文档 + 源码路径 + 同类实现 + 故障文。输出：架构图、追问清单、踩坑记录。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '文档 + 源码路径 + 同类实现 + 故障文。输出：架构图、追问清单、踩坑记录。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, 'CodePath',
       '官方营物料可直接变成可讲项目。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'CodePath', body_md = '官方营物料可直接变成可讲项目。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-depth') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '目标：简历模块有业务深度与真实度。优先：权限、缓存、订单、消息、搜索、文件、日志。秒杀/支付有则加分，无则勿硬编。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '目标：简历模块有业务深度与真实度。优先：权限、缓存、订单、消息、搜索、文件、日志。秒杀/支付有则加分，无则勿硬编。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-modules') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '一课一模块',
       '两周吃透一个，胜过十个只跑通。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '一课一模块', body_md = '两周吃透一个，胜过十个只跑通。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-modules') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'practice-project-modules') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '结论 → 机制 → 边界 → 追问预判。集合/并发/MySQL/Redis/Spring 见题库课。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '结论 → 机制 → 边界 → 追问预判。集合/并发/MySQL/Redis/Spring 见题库课。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '不会时',
       '复述 → 已知 → 约束 → 暴力解。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不会时', body_md = '复述 → 已知 → 约束 → 暴力解。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-basics') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '从简历切入：「Redis 用在哪」验证真实性并打开深挖。设计题先澄清规模与一致性，再画模块。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '从简历切入：「Redis 用在哪」验证真实性并打开深挖。设计题先澄清规模与一致性，再画模块。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '开场',
       '1. 澄清 QPS/一致性/读写比
2. 接入→服务→存储→异步
3. 瓶颈与降级
4. 别一上来微服务', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '开场', body_md = '1. 澄清 QPS/一致性/读写比
2. 接入→服务→存储→异步
3. 瓶颈与降级
4. 别一上来微服务'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '诚实',
       '没用过的集群模式不要写。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '诚实', body_md = '没用过的集群模式不要写。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-system') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '先思路与复杂度，再写码；边界与自测用例口述。机注意 IO 格式与语言版本。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-algo'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '先思路与复杂度，再写码；边界与自测用例口述。机注意 IO 格式与语言版本。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-algo') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '联动题库',
       '站内练习按标签刷，并练讲解。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-algo'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '联动题库', body_md = '站内练习按标签刷，并练讲解。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-algo') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'tech-round-algo') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '为何本公司、规划、冲突、失败——用事实，不贬低他人。技术叙事与 HR 叙事一致。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '为何本公司、规划、冲突、失败——用事实，不贬低他人。技术叙事与 HR 叙事一致。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '优缺点',
       '缺点带改进动作。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '优缺点', body_md = '缺点带改进动作。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-and-behavior') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '业务、培养、技术栈、地点、总包、试用条款。多 offer 对齐时间；核对合同。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '业务、培养、技术栈、地点、总包、试用条款。多 offer 对齐时间；核对合同。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '信息源',
       '官网与学长优先。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '信息源', body_md = '官网与学长优先。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'offer-and-choice') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '有区间与市场依据；先问清岗位级别与总包结构。业务负责人常影响薪资空间，表现与项目深度仍关键。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-salary-talk'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '有区间与市场依据；先问清岗位级别与总包结构。业务负责人常影响薪资空间，表现与项目深度仍关键。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-salary-talk') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '别先跳价',
       '无信息时先了解带宽。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-salary-talk'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别先跳价', body_md = '无信息时先了解带宽。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-salary-talk') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'hr-salary-talk') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '记：问到的点、卡壳、表达问题。归类知识/表达/心态；明天只改一件事。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '记：问到的点、卡壳、表达问题。归类知识/表达/心态；明天只改一件事。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'text', '四问',
       '1. 哪段可更短？
2. 哪题下次怎么答？
3. 项目哪段挖最深？
4. 明天补哪一块？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'text', title = '四问', body_md = '1. 哪段可更短？
2. 哪题下次怎么答？
3. 项目哪段挖最深？
4. 明天补哪一块？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '针对性',
       '补缺口比无差别海刷有效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '针对性', body_md = '补缺口比无差别海刷有效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-retro') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '连续挂常见；单场是采样。学历短期难改时，用可验证技术深度说话。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '连续挂常见；单场是采样。学历短期难改时，用可验证技术深度说话。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '模拟面',
       '互面或计时口述。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '模拟面', body_md = '互面或计时口述。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-mindset') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '高峰前 2～3 月：简历定稿、主项目可讲、高频基础过轮。每周：题库口述 + 项目深挖 + 1 次模拟。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-prep-plan'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '高峰前 2～3 月：简历定稿、主项目可讲、高频基础过轮。每周：题库口述 + 项目深挖 + 1 次模拟。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-prep-plan') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '求其上',
       '按更高目标准备，落到中间档的概率更大。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-prep-plan'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '求其上', body_md = '按更高目标准备，落到中间档的概率更大。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-prep-plan') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'interview-prep-plan') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 1, NULL, '清单',
       '| 项 | ✓ |
| --- | --- |
| 技能条条能聊 | |
| 主项目 STAR+三问 | |
| 缓存/锁/事务/集合过轮 | |
| 算法计时 | |
| 设备网络 | |
| 复盘表 | |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '清单', body_md = '| 项 | ✓ |
| --- | --- |
| 技能条条能聊 | |
| 主项目 STAR+三问 | |
| 缓存/锁/事务/集合过轮 | |
| 算法计时 | |
| 设备网络 | |
| 复盘表 | |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '题库课',
       '集合→并发→JVM→Redis→MySQL→Spring→MQ→微服务。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '题库课', body_md = '集合→并发→JVM→Redis→MySQL→Spring→MQ→微服务。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-checklist') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '过筛靠真实与关键词；过技术靠项目与基础；过 HR 靠一致。流程课 + 题库课 + 站内专题课一起用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '过筛靠真实与关键词；过技术靠项目与基础；过 HR 靠一致。流程课 + 题库课 + 站内专题课一起用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '作品',
       '集训营与练习记成难点+结果。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '作品', body_md = '集训营与练习记成难点+结果。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-interview-wrap') AND sort_order > 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '本课对应「面试准备」；技术细题在《高频面试题精选》按专题展开。学习站其它课（Redis/MySQL/Spring 等）用于把提纲补成可演示深度。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-kb-map'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '本课对应「面试准备」；技术细题在《高频面试题精选》按专题展开。学习站其它课（Redis/MySQL/Spring 等）用于把提纲补成可演示深度。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-kb-map') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 2, NULL, '勿只背题',
       '能画图、能结合项目，才是大厂面的加分项。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-kb-map'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '勿只背题', body_md = '能画图、能结合项目，才是大厂面的加分项。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-kb-map') AND sort_order = 2;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'campus-interview-flow' AND l.slug = 'campus-kb-map') AND sort_order > 2;

