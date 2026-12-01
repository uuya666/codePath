-- Git 协作与 CI 流水线 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '提交与分支'
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND title = '协作与流水线';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '提交与分支', 1 FROM course co
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '提交与分支');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND title = '提交与分支' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '冲突与回退', 2 FROM course co
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '冲突与回退');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND title = '冲突与回退' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '协作流程', 3 FROM course co
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '协作流程');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND title = '协作流程' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '流水线基础', 4 FROM course co
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '流水线基础');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND title = '流水线基础' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '质量门禁', 5 FROM course co
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '质量门禁');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND title = '质量门禁' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '构建与产物', 6 FROM course co
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '构建与产物');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND title = '构建与产物' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '发布与部署', 7 FROM course co
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '发布与部署');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND title = '发布与部署' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '流水线排障', 8 FROM course co
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '流水线排障');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND title = '流水线排障' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'git-commit-branch', '提交信息与分支', 1,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '提交与分支'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'git-commit-branch');
UPDATE lesson SET title = '提交信息与分支', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '提交与分支')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'git-commit-branch';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'branch-strategy', '分支模型怎么选', 2,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '提交与分支'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'branch-strategy');
UPDATE lesson SET title = '分支模型怎么选', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '提交与分支')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'branch-strategy';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'git-rebase-merge', '变基与合并的选择', 3,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '提交与分支'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'git-rebase-merge');
UPDATE lesson SET title = '变基与合并的选择', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '提交与分支')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'git-rebase-merge';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'merge-conflict-resolve', '冲突的正确处理方式', 1,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '冲突与回退'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'merge-conflict-resolve');
UPDATE lesson SET title = '冲突的正确处理方式', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '冲突与回退')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'merge-conflict-resolve';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'git-undo-revert', '撤销、回退与找回', 2,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '冲突与回退'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'git-undo-revert');
UPDATE lesson SET title = '撤销、回退与找回', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '冲突与回退')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'git-undo-revert';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pr-review-flow', 'PR 与代码评审', 1,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '协作流程'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pr-review-flow');
UPDATE lesson SET title = 'PR 与代码评审', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '协作流程')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'pr-review-flow';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'git-tag-release', '标签与发布记录', 2,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '协作流程'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'git-tag-release');
UPDATE lesson SET title = '标签与发布记录', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '协作流程')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'git-tag-release';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'git-hooks', '钩子与本地防线', 3,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '协作流程'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'git-hooks');
UPDATE lesson SET title = '钩子与本地防线', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '协作流程')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'git-hooks';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ci-min-pipeline', '最小 CI：构建与测试', 1,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流水线基础'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ci-min-pipeline');
UPDATE lesson SET title = '最小 CI：构建与测试', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流水线基础')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'ci-min-pipeline';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ci-pipeline-stages', '阶段划分与并行', 2,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流水线基础'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ci-pipeline-stages');
UPDATE lesson SET title = '阶段划分与并行', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流水线基础')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'ci-pipeline-stages';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ci-cache-artifact', '缓存与产物传递', 3,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流水线基础'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ci-cache-artifact');
UPDATE lesson SET title = '缓存与产物传递', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流水线基础')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'ci-cache-artifact';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'lint-test-gate', '把检查变成门禁', 1,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '质量门禁'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'lint-test-gate');
UPDATE lesson SET title = '把检查变成门禁', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '质量门禁')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'lint-test-gate';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'coverage-gate', '覆盖率该怎么用', 2,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '质量门禁'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'coverage-gate');
UPDATE lesson SET title = '覆盖率该怎么用', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '质量门禁')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'coverage-gate';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'build-artifact', '构建产物的管理', 1,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '构建与产物'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'build-artifact');
UPDATE lesson SET title = '构建产物的管理', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '构建与产物')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'build-artifact';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'image-build-ci', '在 CI 里构建镜像', 2,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '构建与产物'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'image-build-ci');
UPDATE lesson SET title = '在 CI 里构建镜像', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '构建与产物')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'image-build-ci';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cd-deploy-stage', '从 CI 到部署', 1,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '发布与部署'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cd-deploy-stage');
UPDATE lesson SET title = '从 CI 到部署', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '发布与部署')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'cd-deploy-stage';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'release-rollback', '回滚的可靠性', 2,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '发布与部署'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'release-rollback');
UPDATE lesson SET title = '回滚的可靠性', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '发布与部署')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'release-rollback';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'version-tagging', '版本号与发布说明', 3,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '发布与部署'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'version-tagging');
UPDATE lesson SET title = '版本号与发布说明', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '发布与部署')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'version-tagging';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ci-debug-fail', '流水线挂了怎么查', 1,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流水线排障'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ci-debug-fail');
UPDATE lesson SET title = '流水线挂了怎么查', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流水线排障')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'ci-debug-fail';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ci-security', '流水线自身的安全', 2,
       'https://docs.github.com/en/actions', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流水线排障'
WHERE co.slug = 'git-ci-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ci-security');
UPDATE lesson SET title = '流水线自身的安全', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '流水线排障')
WHERE course_id = (SELECT id FROM course WHERE slug = 'git-ci-basics') AND slug = 'ci-security';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '提交信息不是写给自己看的。半年后排查「这行为什么改成这样」的人是别人，也可能是不记得当时想法的你。一条好的提交信息应该让人不看代码就知道「改了什么范围、为什么改」，而分支的作用是把「正在做的这件事」和「已经稳定的主干」隔开。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '提交信息不是写给自己看的。半年后排查「这行为什么改成这样」的人是别人，也可能是不记得当时想法的你。一条好的提交信息应该让人不看代码就知道「改了什么范围、为什么改」，而分支的作用是把「正在做的这件事」和「已经稳定的主干」隔开。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '一次规范的提交过程',
       '# 从最新主干拉一个短分支，名字带类型和意图
git switch main
git pull --ff-only
git switch -c fix/cache-ttl-wrong

# 改完先看自己动了什么，避免夹带无关改动
git status --short
git diff

# 提交：标题 50 字内，空一行写正文说明动机
git commit -m "fix(cache): 修正 TTL 单位误用导致缓存永不过期" \
  -m "setExpire 传的是毫秒，调用方按秒传了 300，实际生效 0.3 秒。" \
  -m "改为 Duration.ofSeconds(300)，并补一条断言 TTL 的测试。"', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '一次规范的提交过程', body_md = '# 从最新主干拉一个短分支，名字带类型和意图
git switch main
git pull --ff-only
git switch -c fix/cache-ttl-wrong

# 改完先看自己动了什么，避免夹带无关改动
git status --short
git diff

# 提交：标题 50 字内，空一行写正文说明动机
git commit -m "fix(cache): 修正 TTL 单位误用导致缓存永不过期" \
  -m "setExpire 传的是毫秒，调用方按秒传了 300，实际生效 0.3 秒。" \
  -m "改为 Duration.ofSeconds(300)，并补一条断言 TTL 的测试。"'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '第一条 -m 是标题（50 字符内、祈使句、不带句号），第二条 -m 是正文，两者之间 git 会自动空一行。标题里 fix(cache) 的括号是「范围」，指明影响哪个模块，这一条让 git log --oneline 变成可读的变更索引。分支名带类型前缀（feat/fix/chore）的好处是列表里一眼能分出轻重，也方便按前缀批量清理。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '第一条 -m 是标题（50 字符内、祈使句、不带句号），第二条 -m 是正文，两者之间 git 会自动空一行。标题里 fix(cache) 的括号是「范围」，指明影响哪个模块，这一条让 git log --oneline 变成可读的变更索引。分支名带类型前缀（feat/fix/chore）的好处是列表里一眼能分出轻重，也方便按前缀批量清理。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '提交类型与分支命名',
       '| 类型 | 用途 | 示例 |
| --- | --- | --- |
| feat | 新增功能 | feat(order): 支持按时间区间导出 |
| fix | 修复缺陷 | fix(cache): 修正 TTL 单位 |
| refactor | 重构不改行为 | refactor(user): 拆出校验逻辑 |
| docs | 文档 | docs(api): 补分页参数说明 |
| test | 测试 | test(order): 补边界用例 |
| chore | 杂项 | chore(deps): 升级 spring 到 3.2.5 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提交类型与分支命名', body_md = '| 类型 | 用途 | 示例 |
| --- | --- | --- |
| feat | 新增功能 | feat(order): 支持按时间区间导出 |
| fix | 修复缺陷 | fix(cache): 修正 TTL 单位 |
| refactor | 重构不改行为 | refactor(user): 拆出校验逻辑 |
| docs | 文档 | docs(api): 补分页参数说明 |
| test | 测试 | test(order): 补边界用例 |
| chore | 杂项 | chore(deps): 升级 spring 到 3.2.5 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '提交习惯上的五个坑',
       '① 一次提交混多个主题：review 时无法判断哪部分该看、回滚时只能整块回退，一个提交只做一件事。② 提交「wip」「fix」「update」这类无信息标题：等于没写，三个月后自己都看不懂。③ 把格式化改动和逻辑改动混在一起：diff 全是空白变化，真正的改动被淹没，应该单独一个 style 提交。④ 提交了不该提交的文件：target、node_modules、IDE 配置，先配好 .gitignore。⑤ 直接往 main 提交：一旦要紧急回滚，会把别人的提交一起带走。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '提交习惯上的五个坑', body_md = '① 一次提交混多个主题：review 时无法判断哪部分该看、回滚时只能整块回退，一个提交只做一件事。② 提交「wip」「fix」「update」这类无信息标题：等于没写，三个月后自己都看不懂。③ 把格式化改动和逻辑改动混在一起：diff 全是空白变化，真正的改动被淹没，应该单独一个 style 提交。④ 提交了不该提交的文件：target、node_modules、IDE 配置，先配好 .gitignore。⑤ 直接往 main 提交：一旦要紧急回滚，会把别人的提交一起带走。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-commit-branch') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '分支模型的复杂度应该匹配团队的发布节奏。三个人的内部工具用 Git Flow 是自找麻烦，两百人、每周发版的产品用纯 trunk-based 又容易互相阻塞。判断标准只有两条：多久发一次版、有多少人同时改同一块代码。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '分支模型的复杂度应该匹配团队的发布节奏。三个人的内部工具用 Git Flow 是自找麻烦，两百人、每周发版的产品用纯 trunk-based 又容易互相阻塞。判断标准只有两条：多久发一次版、有多少人同时改同一块代码。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '主干开发的实际操作',
       '# 主干开发：分支存活不超过两天
git switch main && git pull --ff-only
git switch -c feat/order-export

# 做完就推，开 PR，小步合入
git push -u origin feat/order-export

# 主干更新了，先变基再推（保持线性历史）
git fetch origin
git rebase origin/main
git push --force-with-lease

# 发版：从主干打 tag，而不是从分支
git tag -a v1.4.2 -m "release 1.4.2"
git push origin v1.4.2', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '主干开发的实际操作', body_md = '# 主干开发：分支存活不超过两天
git switch main && git pull --ff-only
git switch -c feat/order-export

# 做完就推，开 PR，小步合入
git push -u origin feat/order-export

# 主干更新了，先变基再推（保持线性历史）
git fetch origin
git rebase origin/main
git push --force-with-lease

# 发版：从主干打 tag，而不是从分支
git tag -a v1.4.2 -m "release 1.4.2"
git push origin v1.4.2'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '主干开发的关键纪律是「分支短命」：一个分支活过三天，冲突概率就指数上升，而且它承载的改动越大，review 越敷衍。配套要求是功能开关（feature flag）——没做完的功能用开关关掉合进主干，而不是让它躺在分支上等。release 分支只在需要「同时维护两个版本」时才有价值，比如要给老客户持续打补丁。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '主干开发的关键纪律是「分支短命」：一个分支活过三天，冲突概率就指数上升，而且它承载的改动越大，review 越敷衍。配套要求是功能开关（feature flag）——没做完的功能用开关关掉合进主干，而不是让它躺在分支上等。release 分支只在需要「同时维护两个版本」时才有价值，比如要给老客户持续打补丁。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三种主流模型',
       '| 模型 | 分支数 | 适合团队 | 代价 |
| --- | --- | --- | --- |
| 主干开发 | 1 条 + 短分支 | 有自动化测试、发版频繁 | 需要功能开关 |
| GitHub Flow | 1 条 + 短分支 + PR | 大多数团队 | 同上 |
| Git Flow | main/develop/release/hotfix | 版本化交付、多版本并存 | 流程重、合并多 |
| 发布火车 | 固定周期切分支 | 大团队、需固定节奏 | 未完成功能要摘出去 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种主流模型', body_md = '| 模型 | 分支数 | 适合团队 | 代价 |
| --- | --- | --- | --- |
| 主干开发 | 1 条 + 短分支 | 有自动化测试、发版频繁 | 需要功能开关 |
| GitHub Flow | 1 条 + 短分支 + PR | 大多数团队 | 同上 |
| Git Flow | main/develop/release/hotfix | 版本化交付、多版本并存 | 流程重、合并多 |
| 发布火车 | 固定周期切分支 | 大团队、需固定节奏 | 未完成功能要摘出去 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别为了「规范」引入用不上的复杂度',
       'Git Flow 是 2010 年为桌面软件（多版本并存、发布周期长）设计的，现在大多数 Web 服务一天发好几次，develop 分支纯属多余。选模型时问：我们真的需要同时维护两个线上版本吗？不需要就别要 release 分支。流程的价值在于减少沟通成本，多了就是负担。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别为了「规范」引入用不上的复杂度', body_md = 'Git Flow 是 2010 年为桌面软件（多版本并存、发布周期长）设计的，现在大多数 Web 服务一天发好几次，develop 分支纯属多余。选模型时问：我们真的需要同时维护两个线上版本吗？不需要就别要 release 分支。流程的价值在于减少沟通成本，多了就是负担。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'branch-strategy') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'merge 和 rebase 都能把两个分支的改动合到一起，区别在历史长什么样：merge 保留分叉，产生一个合并提交；rebase 把提交「搬」到新基点上，历史是一条直线。团队里常见的争论其实是「要不要保留分叉」，而不是哪个更正确。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'merge 和 rebase 都能把两个分支的改动合到一起，区别在历史长什么样：merge 保留分叉，产生一个合并提交；rebase 把提交「搬」到新基点上，历史是一条直线。团队里常见的争论其实是「要不要保留分叉」，而不是哪个更正确。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '两种方式的差别',
       '# 合并：保留分叉，产生 merge commit
git switch main
git merge --no-ff feat/order-export

# 变基：把自己的提交搬到 main 最新提交之后
git switch feat/order-export
git rebase main

# 交互式变基：整理自己的提交历史（合并、改消息、重排）
git rebase -i HEAD~3

# 合并时压成一个提交（适合琐碎的过程提交）
git merge --squash feat/order-export
git commit -m "feat(order): 支持按时间区间导出"', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '两种方式的差别', body_md = '# 合并：保留分叉，产生 merge commit
git switch main
git merge --no-ff feat/order-export

# 变基：把自己的提交搬到 main 最新提交之后
git switch feat/order-export
git rebase main

# 交互式变基：整理自己的提交历史（合并、改消息、重排）
git rebase -i HEAD~3

# 合并时压成一个提交（适合琐碎的过程提交）
git merge --squash feat/order-export
git commit -m "feat(order): 支持按时间区间导出"'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '一条实用的规则：**只对自己的、还没被别人基于其开发的分支做变基**。已经推送到共享分支并被别人拉取过的提交，变基会重写哈希，别人再拉就会产生重复提交和莫名冲突。所以本地整理用 rebase，合入主干用 merge（或平台上的 squash merge），这样既不污染历史也不伤害协作。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '一条实用的规则：**只对自己的、还没被别人基于其开发的分支做变基**。已经推送到共享分支并被别人拉取过的提交，变基会重写哈希，别人再拉就会产生重复提交和莫名冲突。所以本地整理用 rebase，合入主干用 merge（或平台上的 squash merge），这样既不污染历史也不伤害协作。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'merge 与 rebase 对比',
       '| 维度 | merge | rebase |
| --- | --- | --- |
| 历史形状 | 保留分叉与合并点 | 线性 |
| 是否改写哈希 | 否 | 是 |
| 安全性 | 高，任何时候都能用 | 仅限私有分支 |
| 冲突处理次数 | 一次合并解决 | 每个提交都可能冲突 |
| 适用 | 合入共享分支 | 本地整理、同步主干 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'merge 与 rebase 对比', body_md = '| 维度 | merge | rebase |
| --- | --- | --- |
| 历史形状 | 保留分叉与合并点 | 线性 |
| 是否改写哈希 | 否 | 是 |
| 安全性 | 高，任何时候都能用 | 仅限私有分支 |
| 冲突处理次数 | 一次合并解决 | 每个提交都可能冲突 |
| 适用 | 合入共享分支 | 本地整理、同步主干 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '--force 要换成 --force-with-lease',
       '变基后推送必须强推，但 git push --force 会无条件覆盖远端——如果同事刚好推了新提交，就被你静默删掉了。--force-with-lease 会先检查远端是否还是你上次看到的样子，不是就拒绝。这是唯一该用的强推形式，值得写进团队规范。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '--force 要换成 --force-with-lease', body_md = '变基后推送必须强推，但 git push --force 会无条件覆盖远端——如果同事刚好推了新提交，就被你静默删掉了。--force-with-lease 会先检查远端是否还是你上次看到的样子，不是就拒绝。这是唯一该用的强推形式，值得写进团队规范。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-rebase-merge') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '冲突不是错误，是「两个人改了同一处」的正常信号。真正危险的是「冲突解决得看起来没问题」——把别人的改动误删、把两个逻辑拼成一个四不像，编译能过、测试也可能过，但行为已经错了。所以解决冲突的重点不是让冲突消失，而是理解两边为什么这么改。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '冲突不是错误，是「两个人改了同一处」的正常信号。真正危险的是「冲突解决得看起来没问题」——把别人的改动误删、把两个逻辑拼成一个四不像，编译能过、测试也可能过，但行为已经错了。所以解决冲突的重点不是让冲突消失，而是理解两边为什么这么改。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '定位、理解、验证',
       '# 看哪些文件冲突
git status

# 冲突标记长这样，上下两段要人工判断
# <<<<<<< HEAD
# 本地这一版
# =======
# 对方那一版
# >>>>>>> feat/order-export

# 用三方对比看清「共同祖先」是什么样
git mergetool

# 只想看自己这侧的改动
git diff --ours path/to/File.java
# 只想看对方那侧的
git diff --theirs path/to/File.java

# 解决后标记并继续
git add path/to/File.java
git commit', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '定位、理解、验证', body_md = '# 看哪些文件冲突
git status

# 冲突标记长这样，上下两段要人工判断
# <<<<<<< HEAD
# 本地这一版
# =======
# 对方那一版
# >>>>>>> feat/order-export

# 用三方对比看清「共同祖先」是什么样
git mergetool

# 只想看自己这侧的改动
git diff --ours path/to/File.java
# 只想看对方那侧的
git diff --theirs path/to/File.java

# 解决后标记并继续
git add path/to/File.java
git commit'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '理解冲突的关键是「共同祖先」：三方差分（base / ours / theirs）能看出两边各自改了什么，很多冲突其实是「一边重命名、一边改内容」，正确答案是保留重命名同时应用内容改动，而不是二选一。解决完必须做两件事：跑一遍测试，以及搜一遍冲突标记（<<<<<<< 之类）有没有漏在文件里被提交。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '理解冲突的关键是「共同祖先」：三方差分（base / ours / theirs）能看出两边各自改了什么，很多冲突其实是「一边重命名、一边改内容」，正确答案是保留重命名同时应用内容改动，而不是二选一。解决完必须做两件事：跑一遍测试，以及搜一遍冲突标记（<<<<<<< 之类）有没有漏在文件里被提交。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '冲突的常见形态',
       '| 形态 | 表现 | 处理要点 |
| --- | --- | --- |
| 同段不同改 | 两边都改了同一行 | 判断语义，可能要合并两者 |
| 一方重命名 | 文件改名 vs 内容修改 | 用 git mv 保留重命名 |
| 一方删除 | 删除 vs 修改 | 确认删除意图，别盲目保留 |
| 大量格式冲突 | 缩进/换行差异 | 统一格式化工具，单独提交 |
| 二进制冲突 | 图片、jar | 只能二选一，需人工确认 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '冲突的常见形态', body_md = '| 形态 | 表现 | 处理要点 |
| --- | --- | --- |
| 同段不同改 | 两边都改了同一行 | 判断语义，可能要合并两者 |
| 一方重命名 | 文件改名 vs 内容修改 | 用 git mv 保留重命名 |
| 一方删除 | 删除 vs 修改 | 确认删除意图，别盲目保留 |
| 大量格式冲突 | 缩进/换行差异 | 统一格式化工具，单独提交 |
| 二进制冲突 | 图片、jar | 只能二选一，需人工确认 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '冲突越早解决越便宜',
       '分支活三天和活三周，冲突量差一个数量级。养成习惯：每天开工先 git fetch + rebase 主干，把小冲突当场解决，别攒到合并前一次性面对二十个文件。另外格式统一（.editorconfig + 格式化工具）能消掉一大半「假冲突」——那些只是缩进和换行不同的冲突，纯粹浪费时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '冲突越早解决越便宜', body_md = '分支活三天和活三周，冲突量差一个数量级。养成习惯：每天开工先 git fetch + rebase 主干，把小冲突当场解决，别攒到合并前一次性面对二十个文件。另外格式统一（.editorconfig + 格式化工具）能消掉一大半「假冲突」——那些只是缩进和换行不同的冲突，纯粹浪费时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'merge-conflict-resolve') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'git 的「撤销」有五个层级，用错层级的后果从「丢一行改动」到「污染共享历史」不等。判断依据只有两条：改动提交了没有、推送了没有。已推送到共享分支的提交，永远用 revert 而不是 reset——reset 会重写历史，别人拉取后一片混乱。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'git 的「撤销」有五个层级，用错层级的后果从「丢一行改动」到「污染共享历史」不等。判断依据只有两条：改动提交了没有、推送了没有。已推送到共享分支的提交，永远用 revert 而不是 reset——reset 会重写历史，别人拉取后一片混乱。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '按场景选命令',
       '# 1. 工作区改了但没 add：丢弃
git restore path/to/File.java

# 2. 已 add 但没 commit：取消暂存，改动还在
git restore --staged path/to/File.java

# 3. 已 commit 但没推：软回退，改动回到暂存区
git reset --soft HEAD~1

# 4. 已推送：反向提交，历史保留，最安全
git revert 9f3c1ab

# 5. 手滑 reset 丢了提交：从 reflog 找回
git reflog
git reset --hard HEAD@{2}

# 只想把某个文件恢复到某个版本
git checkout 9f3c1ab -- path/to/File.java', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '按场景选命令', body_md = '# 1. 工作区改了但没 add：丢弃
git restore path/to/File.java

# 2. 已 add 但没 commit：取消暂存，改动还在
git restore --staged path/to/File.java

# 3. 已 commit 但没推：软回退，改动回到暂存区
git reset --soft HEAD~1

# 4. 已推送：反向提交，历史保留，最安全
git revert 9f3c1ab

# 5. 手滑 reset 丢了提交：从 reflog 找回
git reflog
git reset --hard HEAD@{2}

# 只想把某个文件恢复到某个版本
git checkout 9f3c1ab -- path/to/File.java'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'reflog 是最后的保险：只要提交过，哪怕 reset 到很早的位置，reflog 里都留着那条记录（默认保留 90 天）。很多人以为「reset 了就没了」，其实只是 HEAD 移走了，提交对象还在。--hard 是唯一真正危险的操作——它会覆盖工作区未提交的改动，那些东西 reflog 救不回来。用 --hard 之前先 git stash 或确认工作区干净。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'reflog 是最后的保险：只要提交过，哪怕 reset 到很早的位置，reflog 里都留着那条记录（默认保留 90 天）。很多人以为「reset 了就没了」，其实只是 HEAD 移走了，提交对象还在。--hard 是唯一真正危险的操作——它会覆盖工作区未提交的改动，那些东西 reflog 救不回来。用 --hard 之前先 git stash 或确认工作区干净。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '撤销命令对照',
       '| 场景 | 命令 | 是否改写历史 | 风险 |
| --- | --- | --- | --- |
| 丢弃工作区改动 | git restore 文件 | 否 | 未提交内容丢失 |
| 取消暂存 | git restore --staged | 否 | 无 |
| 撤销本地提交 | git reset --soft/--mixed | 是 | 仅限未推送 |
| 撤销已推送提交 | git revert | 否 | 无，推荐 |
| 找回丢失提交 | git reflog + reset | 视情况 | 90 天内有效 |
| 暂存现场 | git stash | 否 | 容易忘，记得 pop |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '撤销命令对照', body_md = '| 场景 | 命令 | 是否改写历史 | 风险 |
| --- | --- | --- | --- |
| 丢弃工作区改动 | git restore 文件 | 否 | 未提交内容丢失 |
| 取消暂存 | git restore --staged | 否 | 无 |
| 撤销本地提交 | git reset --soft/--mixed | 是 | 仅限未推送 |
| 撤销已推送提交 | git revert | 否 | 无，推荐 |
| 找回丢失提交 | git reflog + reset | 视情况 | 90 天内有效 |
| 暂存现场 | git stash | 否 | 容易忘，记得 pop |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'revert 一个合并提交要带 -m',
       '合并提交有两个父提交，git 不知道你要回到哪一边，直接 revert 会报错。git revert -m 1 <merge-commit> 表示「保留第一父（主干）那一侧」。但要注意：revert 掉合并后再想把那个分支合进来，git 会认为「已经合过了」，需要先 revert 掉那次 revert。这类操作最好在群里说一声，别一个人默默改历史。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'revert 一个合并提交要带 -m', body_md = '合并提交有两个父提交，git 不知道你要回到哪一边，直接 revert 会报错。git revert -m 1 <merge-commit> 表示「保留第一父（主干）那一侧」。但要注意：revert 掉合并后再想把那个分支合进来，git 会认为「已经合过了」，需要先 revert 掉那次 revert。这类操作最好在群里说一声，别一个人默默改历史。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-undo-revert') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'PR 的价值不只是「找人看一遍代码」，它是把「改动意图、验证证据、影响范围」三件事固定下来的载体。一个好的 PR 应该让评审者不用问就能知道：为什么要改、改了哪些地方、怎么验证的、有什么风险。描述写得敷衍的 PR，评审质量一定也敷衍。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'PR 的价值不只是「找人看一遍代码」，它是把「改动意图、验证证据、影响范围」三件事固定下来的载体。一个好的 PR 应该让评审者不用问就能知道：为什么要改、改了哪些地方、怎么验证的、有什么风险。描述写得敷衍的 PR，评审质量一定也敷衍。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'markdown', '一份能被高效评审的 PR 描述',
       '## 做了什么
订单导出接口支持按时间区间筛选，导出上限从 1000 条放宽到 10000 条（异步任务）。

## 为什么
客户反馈月度对账要分十次导，每次都要重新选条件。关联工单 #4821。

## 怎么验证
- [x] 单测：区间边界、跨月、空结果三个用例
- [x] 本地起服务，用 12000 条数据验证分批与进度回调
- [ ] 预发环境回归（待部署后补）

## 风险与回滚
异步导出走新的线程池，已配独立队列与超时；出问题可关开关 order.export.async=false 回退到同步。

## 截图
（导出进度页面）', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'markdown', title = '一份能被高效评审的 PR 描述', body_md = '## 做了什么
订单导出接口支持按时间区间筛选，导出上限从 1000 条放宽到 10000 条（异步任务）。

## 为什么
客户反馈月度对账要分十次导，每次都要重新选条件。关联工单 #4821。

## 怎么验证
- [x] 单测：区间边界、跨月、空结果三个用例
- [x] 本地起服务，用 12000 条数据验证分批与进度回调
- [ ] 预发环境回归（待部署后补）

## 风险与回滚
异步导出走新的线程池，已配独立队列与超时；出问题可关开关 order.export.async=false 回退到同步。

## 截图
（导出进度页面）'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '这份描述的结构值得照抄：做了什么（结论先行）、为什么（动机与工单）、怎么验证（可核对的证据）、风险与回滚（评审者最关心的部分）。「怎么验证」这一栏最关键——它把「我觉得没问题」变成「我做了这些检查」，评审者可以直接判断检查是否充分，而不是重新跑一遍。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '这份描述的结构值得照抄：做了什么（结论先行）、为什么（动机与工单）、怎么验证（可核对的证据）、风险与回滚（评审者最关心的部分）。「怎么验证」这一栏最关键——它把「我觉得没问题」变成「我做了这些检查」，评审者可以直接判断检查是否充分，而不是重新跑一遍。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '评审关注点与常见问题',
       '| 关注点 | 该看什么 | 常见问题 |
| --- | --- | --- |
| 正确性 | 边界、空值、异常路径 | 只测了正常流程 |
| 影响面 | 改了公共方法、全局配置 | 没评估其他调用方 |
| 可读性 | 命名、函数长度、注释 | 一个方法 200 行 |
| 测试 | 是否覆盖新分支 | 只改实现没加测试 |
| 安全 | 输入校验、权限、日志脱敏 | 把密码打进日志 |
| 性能 | N+1 查询、循环里调远程 | 列表页逐条查详情 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '评审关注点与常见问题', body_md = '| 关注点 | 该看什么 | 常见问题 |
| --- | --- | --- |
| 正确性 | 边界、空值、异常路径 | 只测了正常流程 |
| 影响面 | 改了公共方法、全局配置 | 没评估其他调用方 |
| 可读性 | 命名、函数长度、注释 | 一个方法 200 行 |
| 测试 | 是否覆盖新分支 | 只改实现没加测试 |
| 安全 | 输入校验、权限、日志脱敏 | 把密码打进日志 |
| 性能 | N+1 查询、循环里调远程 | 列表页逐条查详情 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'PR 要小，评审要及时',
       '超过 400 行的 PR，评审质量会断崖式下降——人看不完，最后只能「看起来没问题」点通过。把大改动拆成「先加能力（不接线）、再接线、再删旧代码」几个 PR，每个都能在半小时内看完。另外评审别拖过一天：拖久了作者已经开始做下一件事，改起来成本翻倍，你也失去了上下文。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'PR 要小，评审要及时', body_md = '超过 400 行的 PR，评审质量会断崖式下降——人看不完，最后只能「看起来没问题」点通过。把大改动拆成「先加能力（不接线）、再接线、再删旧代码」几个 PR，每个都能在半小时内看完。另外评审别拖过一天：拖久了作者已经开始做下一件事，改起来成本翻倍，你也失去了上下文。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '标签是「发布」这件事在 git 里的锚点。它把「某个时刻的代码」固定下来，让「线上跑的是哪份代码」这个问题有确定的答案。轻量标签只是一个指针，附注标签带作者、时间、说明，还能签名——发布必须用附注标签。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '标签是「发布」这件事在 git 里的锚点。它把「某个时刻的代码」固定下来，让「线上跑的是哪份代码」这个问题有确定的答案。轻量标签只是一个指针，附注标签带作者、时间、说明，还能签名——发布必须用附注标签。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '打一个可追溯的发布标签',
       '# 附注标签（推荐）：带说明，可签名
git tag -a v1.4.2 -m "1.4.2 订单导出支持时间区间"

# 签名标签：能验证「这个 tag 确实是某人打的」
git tag -s v1.4.3 -m "1.4.3 修复缓存 TTL"

# 推送标签（普通 push 不会推标签）
git push origin v1.4.2
git push --tags

# 查看标签指向哪个提交
git show v1.4.2 --stat

# 从标签生成发布说明：两个标签之间的提交
git log --oneline v1.4.1..v1.4.2

# 删错了的标签（本地与远端都要删）
git tag -d v1.4.2
git push origin :refs/tags/v1.4.2', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '打一个可追溯的发布标签', body_md = '# 附注标签（推荐）：带说明，可签名
git tag -a v1.4.2 -m "1.4.2 订单导出支持时间区间"

# 签名标签：能验证「这个 tag 确实是某人打的」
git tag -s v1.4.3 -m "1.4.3 修复缓存 TTL"

# 推送标签（普通 push 不会推标签）
git push origin v1.4.2
git push --tags

# 查看标签指向哪个提交
git show v1.4.2 --stat

# 从标签生成发布说明：两个标签之间的提交
git log --oneline v1.4.1..v1.4.2

# 删错了的标签（本地与远端都要删）
git tag -d v1.4.2
git push origin :refs/tags/v1.4.2'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '发布说明不用手写，git log 两个标签之间的提交就是素材。前提是提交信息本身规范（上一章讲的那套），否则生成出来是一堆「update」「fix bug」。标签命名统一带 v 前缀、语义化版本三段，排序和工具识别都省事。注意普通 git push 不会推标签，很多人打完标签以为发出去了，CI 里却找不到。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '发布说明不用手写，git log 两个标签之间的提交就是素材。前提是提交信息本身规范（上一章讲的那套），否则生成出来是一堆「update」「fix bug」。标签命名统一带 v 前缀、语义化版本三段，排序和工具识别都省事。注意普通 git push 不会推标签，很多人打完标签以为发出去了，CI 里却找不到。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '标签使用要点',
       '| 事项 | 做法 | 原因 |
| --- | --- | --- |
| 类型 | 用 -a 附注标签 | 带元信息，可追溯 |
| 时机 | 发布动作发生时 | 与线上版本一一对应 |
| 位置 | 打在主干上 | 不从分支发布 |
| 推送 | git push origin 标签名 | 普通 push 不推标签 |
| 删除 | 本地与远端都删 | 否则下次 fetch 又回来 |
| 不可变 | 打过就不改 | 改标签等于篡改发布记录 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '标签使用要点', body_md = '| 事项 | 做法 | 原因 |
| --- | --- | --- |
| 类型 | 用 -a 附注标签 | 带元信息，可追溯 |
| 时机 | 发布动作发生时 | 与线上版本一一对应 |
| 位置 | 打在主干上 | 不从分支发布 |
| 推送 | git push origin 标签名 | 普通 push 不推标签 |
| 删除 | 本地与远端都删 | 否则下次 fetch 又回来 |
| 不可变 | 打过就不改 | 改标签等于篡改发布记录 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要移动已发布的标签',
       '发现 1.4.2 有问题，正确做法是发 1.4.3，而不是把 1.4.2 的标签挪到新提交上。标签一旦被 CI 用过、被部署记录引用过，移动它就让「1.4.2 对应哪份代码」永久失去意义，线上出问题时无法复现当时的构建。这是少数几个「历史不可改写」的硬规矩。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要移动已发布的标签', body_md = '发现 1.4.2 有问题，正确做法是发 1.4.3，而不是把 1.4.2 的标签挪到新提交上。标签一旦被 CI 用过、被部署记录引用过，移动它就让「1.4.2 对应哪份代码」永久失去意义，线上出问题时无法复现当时的构建。这是少数几个「历史不可改写」的硬规矩。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-tag-release') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '钩子（hooks）是在 git 动作前后自动执行的脚本，最有用的是 pre-commit（提交前）和 pre-push（推送前）。它能把「格式没跑、测试没跑、调试代码没删」这类低级问题挡在本地，省掉一次 CI 往返的五分钟，也省掉一次被评审指出的尴尬。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '钩子（hooks）是在 git 动作前后自动执行的脚本，最有用的是 pre-commit（提交前）和 pre-push（推送前）。它能把「格式没跑、测试没跑、调试代码没删」这类低级问题挡在本地，省掉一次 CI 往返的五分钟，也省掉一次被评审指出的尴尬。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '用 husky 管理钩子',
       '# 安装（Node 项目最常见；Java 项目可用 pre-commit 框架）
npm i -D husky lint-staged
npx husky init

# .husky/pre-commit：只检查暂存的文件，快
npx lint-staged

# package.json 里配 lint-staged
# "lint-staged": {
#   "*.{ts,tsx}": ["eslint --fix", "prettier --write"],
#   "*.java": ["mvn -q spotless:apply"]
# }

# .husky/commit-msg：校验提交信息格式
# npx commitlint --edit "$1"

# 紧急情况跳过（别养成习惯）
git commit --no-verify -m "hotfix: ..."', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '用 husky 管理钩子', body_md = '# 安装（Node 项目最常见；Java 项目可用 pre-commit 框架）
npm i -D husky lint-staged
npx husky init

# .husky/pre-commit：只检查暂存的文件，快
npx lint-staged

# package.json 里配 lint-staged
# "lint-staged": {
#   "*.{ts,tsx}": ["eslint --fix", "prettier --write"],
#   "*.java": ["mvn -q spotless:apply"]
# }

# .husky/commit-msg：校验提交信息格式
# npx commitlint --edit "$1"

# 紧急情况跳过（别养成习惯）
git commit --no-verify -m "hotfix: ..."'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '钩子的设计原则是「快」：pre-commit 超过 5 秒，人就会开始用 --no-verify，钩子等于失效。所以只跑 lint-staged（仅暂存文件）和格式化，全量测试放 pre-push 或干脆只放 CI。另一个常见错误是把钩子写成「自动 git add」——它会让你的提交里混进没打算提交的改动，review 时非常难解释。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '钩子的设计原则是「快」：pre-commit 超过 5 秒，人就会开始用 --no-verify，钩子等于失效。所以只跑 lint-staged（仅暂存文件）和格式化，全量测试放 pre-push 或干脆只放 CI。另一个常见错误是把钩子写成「自动 git add」——它会让你的提交里混进没打算提交的改动，review 时非常难解释。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常用钩子与耗时预算',
       '| 钩子 | 时机 | 该做什么 | 耗时上限 |
| --- | --- | --- | --- |
| pre-commit | 提交前 | 格式化、lint 暂存文件 | 5 秒 |
| commit-msg | 提交信息写完 | 校验格式 | 1 秒 |
| pre-push | 推送前 | 跑单元测试 | 60 秒 |
| pre-rebase | 变基前 | 保护主干 | 1 秒 |
| post-merge | 合并后 | 装依赖、跑迁移 | 30 秒 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用钩子与耗时预算', body_md = '| 钩子 | 时机 | 该做什么 | 耗时上限 |
| --- | --- | --- | --- |
| pre-commit | 提交前 | 格式化、lint 暂存文件 | 5 秒 |
| commit-msg | 提交信息写完 | 校验格式 | 1 秒 |
| pre-push | 推送前 | 跑单元测试 | 60 秒 |
| pre-rebase | 变基前 | 保护主干 | 1 秒 |
| post-merge | 合并后 | 装依赖、跑迁移 | 30 秒 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '钩子不能当门禁',
       '钩子只在本地生效，可以被 --no-verify 跳过，也可以因为新同事没装而完全不存在。所以它是「加速器」，不是「守门员」：真正必须通过的检查（测试、扫描、构建）必须在 CI 上再跑一遍。两层都有，本地快速反馈、CI 兜底，这是唯一可靠的组合。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '钩子不能当门禁', body_md = '钩子只在本地生效，可以被 --no-verify 跳过，也可以因为新同事没装而完全不存在。所以它是「加速器」，不是「守门员」：真正必须通过的检查（测试、扫描、构建）必须在 CI 上再跑一遍。两层都有，本地快速反馈、CI 兜底，这是唯一可靠的组合。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'git-hooks') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '持续集成的最小形态只有三步：拉代码、装依赖、跑构建和测试。它的价值不在「自动化」本身，而在于把「能不能合」的判定从人变成机器，并且让这个判定在每次推送后几分钟内给出。没有这层判定，主干是否可用就只能靠运气。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '持续集成的最小形态只有三步：拉代码、装依赖、跑构建和测试。它的价值不在「自动化」本身，而在于把「能不能合」的判定从人变成机器，并且让这个判定在每次推送后几分钟内给出。没有这层判定，主干是否可用就只能靠运气。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, '图 1 · 最小可用流水线的六个阶段',
       'ci-min-pipeline', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = '图 1 · 最小可用流水线的六个阶段', body_md = 'ci-min-pipeline'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'yaml', '一份最小可用的流水线',
       'name: ci
on:
  push:
    branches: [main]
  pull_request:
concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          java-version: "17"
          cache: maven
      - run: mvn -B -ntp verify
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: surefire-reports
          path: target/surefire-reports/', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '一份最小可用的流水线', body_md = 'name: ci
on:
  push:
    branches: [main]
  pull_request:
concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          java-version: "17"
          cache: maven
      - run: mvn -B -ntp verify
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: surefire-reports
          path: target/surefire-reports/'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '几个关键决定。on 同时监听 push 到 main 和所有 pull_request，前者保证主干始终可发布，后者让 PR 在合并前就被拦住。concurrency 让同一分支的新推送取消旧的运行——连续推三次时只跑最后一次，省机器也省等待。if: always() 让测试报告在失败时也上传，否则最需要报告的时候恰好没有。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '几个关键决定。on 同时监听 push 到 main 和所有 pull_request，前者保证主干始终可发布，后者让 PR 在合并前就被拦住。concurrency 让同一分支的新推送取消旧的运行——连续推三次时只跑最后一次，省机器也省等待。if: always() 让测试报告在失败时也上传，否则最需要报告的时候恰好没有。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 5, NULL, '流水线阶段与耗时预算',
       '| 阶段 | 做什么 | 典型耗时 | 失败后怎么办 |
| --- | --- | --- | --- |
| 检出 | checkout 代码 | 5 到 10 秒 | 检查权限与网络 |
| 装依赖 | 下载 maven/npm 包 | 30 秒到 2 分 | 看缓存是否命中 |
| 编译 | 编译主代码 | 30 到 60 秒 | 看首个编译错误 |
| 测试 | 单元测试 | 1 到 5 分 | 看失败用例与报告 |
| 打包 | 产出 jar/镜像 | 30 秒 | 看打包插件配置 |
| 上报 | 上传产物与报告 | 10 秒 | 检查路径与权限 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '流水线阶段与耗时预算', body_md = '| 阶段 | 做什么 | 典型耗时 | 失败后怎么办 |
| --- | --- | --- | --- |
| 检出 | checkout 代码 | 5 到 10 秒 | 检查权限与网络 |
| 装依赖 | 下载 maven/npm 包 | 30 秒到 2 分 | 看缓存是否命中 |
| 编译 | 编译主代码 | 30 到 60 秒 | 看首个编译错误 |
| 测试 | 单元测试 | 1 到 5 分 | 看失败用例与报告 |
| 打包 | 产出 jar/镜像 | 30 秒 | 看打包插件配置 |
| 上报 | 上传产物与报告 | 10 秒 | 检查路径与权限 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 6, NULL, '让流水线真正有用的五个要点',
       '① 本地一条命令必须能复现流水线：命令、参数、JDK 版本全部对齐，否则「本地能过线上挂」会反复发生。② 测试必须是确定性的：依赖当前时间、随机数、网络、执行顺序的测试要修掉，不稳定测试比没有测试更糟。③ 缓存依赖：maven 的 ~/.m2 和 npm 的 node_modules 不缓存，光下载就占一半时间。④ 失败必须能定位：上传测试报告和日志，别让人去翻原始输出。⑤ 主干必须始终绿：红了立刻修或回滚，允许红着过夜等于宣布 CI 失效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 6);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '让流水线真正有用的五个要点', body_md = '① 本地一条命令必须能复现流水线：命令、参数、JDK 版本全部对齐，否则「本地能过线上挂」会反复发生。② 测试必须是确定性的：依赖当前时间、随机数、网络、执行顺序的测试要修掉，不稳定测试比没有测试更糟。③ 缓存依赖：maven 的 ~/.m2 和 npm 的 node_modules 不缓存，光下载就占一半时间。④ 失败必须能定位：上传测试报告和日志，别让人去翻原始输出。⑤ 主干必须始终绿：红了立刻修或回滚，允许红着过夜等于宣布 CI 失效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline') AND sort_order = 6;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-min-pipeline') AND sort_order > 6;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单个 job 串行跑所有事，时间会线性叠加。合理的做法是按「依赖关系」切成多个 job，能并行的并行、能提前失败的提前失败。一个常见的划分是：快速检查（lint、类型检查）→ 编译 → 测试（并行分片）→ 打包 → 集成测试。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '单个 job 串行跑所有事，时间会线性叠加。合理的做法是按「依赖关系」切成多个 job，能并行的并行、能提前失败的提前失败。一个常见的划分是：快速检查（lint、类型检查）→ 编译 → 测试（并行分片）→ 打包 → 集成测试。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '按依赖切 job，能并行就并行',
       'jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B -ntp spotless:check

  test:
    needs: lint
    runs-on: ubuntu-latest
    strategy:
      matrix:
        shard: [1, 2, 3]
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B -ntp test -Dshard=${{ matrix.shard }}

  package:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B -ntp package -DskipTests', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '按依赖切 job，能并行就并行', body_md = 'jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B -ntp spotless:check

  test:
    needs: lint
    runs-on: ubuntu-latest
    strategy:
      matrix:
        shard: [1, 2, 3]
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B -ntp test -Dshard=${{ matrix.shard }}

  package:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mvn -B -ntp package -DskipTests'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'needs 决定依赖，没有 needs 关系的 job 会并行。把 lint 放最前面单独一个 job，是因为它最便宜最快（十几秒），格式错了立刻失败，不用等编译和测试。测试分片（matrix + 分片参数）能把 10 分钟压到 4 分钟，代价是要按分片切分用例集（按类名哈希或按测试标签），不然各分片负载不均，快的等慢的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'needs 决定依赖，没有 needs 关系的 job 会并行。把 lint 放最前面单独一个 job，是因为它最便宜最快（十几秒），格式错了立刻失败，不用等编译和测试。测试分片（matrix + 分片参数）能把 10 分钟压到 4 分钟，代价是要按分片切分用例集（按类名哈希或按测试标签），不然各分片负载不均，快的等慢的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '阶段划分原则',
       '| 原则 | 做法 | 收益 |
| --- | --- | --- |
| 越快越前 | lint、类型检查先跑 | 十几秒给出反馈 |
| 无依赖就并行 | 多个模块同时构建 | 时间不叠加 |
| 失败即停 | needs 链式依赖 | 不浪费后续资源 |
| 重活分片 | 测试矩阵并行 | 线性缩短时间 |
| 产物传递 | artifact 而非重跑 | 避免重复构建 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '阶段划分原则', body_md = '| 原则 | 做法 | 收益 |
| --- | --- | --- |
| 越快越前 | lint、类型检查先跑 | 十几秒给出反馈 |
| 无依赖就并行 | 多个模块同时构建 | 时间不叠加 |
| 失败即停 | needs 链式依赖 | 不浪费后续资源 |
| 重活分片 | 测试矩阵并行 | 线性缩短时间 |
| 产物传递 | artifact 而非重跑 | 避免重复构建 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别为了并行把简单的事搞复杂',
       '三个 job 能压到 3 分钟的流水线，拆成八个 job 可能只剩 2 分钟，但排障难度翻倍——到底哪一步挂的要挨个点开看。先测出真实瓶颈（多数时候是依赖下载和集成测试），只优化那一段。总时长 5 分钟以内就别折腾并行了，人力成本比机器贵。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别为了并行把简单的事搞复杂', body_md = '三个 job 能压到 3 分钟的流水线，拆成八个 job 可能只剩 2 分钟，但排障难度翻倍——到底哪一步挂的要挨个点开看。先测出真实瓶颈（多数时候是依赖下载和集成测试），只优化那一段。总时长 5 分钟以内就别折腾并行了，人力成本比机器贵。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-pipeline-stages') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'CI 每次都是干净的机器，所有东西都要重新下载。缓存（cache）解决「依赖重复下载」，产物（artifact）解决「job 之间传递构建结果」。这两个概念经常被混用，用错了要么缓存不命中，要么产物拿不到。区分很简单：cache 是「下次还用得上」，artifact 是「下一步马上要用」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'CI 每次都是干净的机器，所有东西都要重新下载。缓存（cache）解决「依赖重复下载」，产物（artifact）解决「job 之间传递构建结果」。这两个概念经常被混用，用错了要么缓存不命中，要么产物拿不到。区分很简单：cache 是「下次还用得上」，artifact 是「下一步马上要用」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '缓存依赖、传递产物',
       '# 缓存：key 里带上锁文件的哈希，依赖变了自动失效
- uses: actions/cache@v4
  with:
    path: ~/.m2/repository
    key: m2-${{ hashFiles(''**/pom.xml'') }}
    restore-keys: |
      m2-

# 产物：job 之间传构建结果
- uses: actions/upload-artifact@v4
  with:
    name: app-jar
    path: target/*.jar
    retention-days: 7

# 下游 job 取用
- uses: actions/download-artifact@v4
  with:
    name: app-jar
    path: target/', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '缓存依赖、传递产物', body_md = '# 缓存：key 里带上锁文件的哈希，依赖变了自动失效
- uses: actions/cache@v4
  with:
    path: ~/.m2/repository
    key: m2-${{ hashFiles(''**/pom.xml'') }}
    restore-keys: |
      m2-

# 产物：job 之间传构建结果
- uses: actions/upload-artifact@v4
  with:
    name: app-jar
    path: target/*.jar
    retention-days: 7

# 下游 job 取用
- uses: actions/download-artifact@v4
  with:
    name: app-jar
    path: target/'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '缓存的 key 设计是关键：用 pom.xml 的哈希，依赖没变就命中，变了就重建——这比用固定 key 正确得多（固定 key 一旦写入就不再更新，依赖升级后仍用旧缓存）。restore-keys 是前缀匹配的兜底，哈希对不上时退而求其次用最近一次的缓存，虽然可能不全，但比从零下载快。产物则有明确的生命周期，默认保留几天，别拿它当长期存储。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '缓存的 key 设计是关键：用 pom.xml 的哈希，依赖没变就命中，变了就重建——这比用固定 key 正确得多（固定 key 一旦写入就不再更新，依赖升级后仍用旧缓存）。restore-keys 是前缀匹配的兜底，哈希对不上时退而求其次用最近一次的缓存，虽然可能不全，但比从零下载快。产物则有明确的生命周期，默认保留几天，别拿它当长期存储。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '缓存与产物的区别',
       '| 维度 | cache | artifact |
| --- | --- | --- |
| 目的 | 加速后续运行 | 在 job 之间传文件 |
| 生命周期 | 可跨多次运行，有容量上限 | 单次运行内，按天保留 |
| key | 需要显式设计 | 按名字取 |
| 命中失败 | 静默重建，不影响正确性 | 下游直接报错 |
| 典型内容 | 依赖目录、构建缓存 | jar、测试报告、镜像 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '缓存与产物的区别', body_md = '| 维度 | cache | artifact |
| --- | --- | --- |
| 目的 | 加速后续运行 | 在 job 之间传文件 |
| 生命周期 | 可跨多次运行，有容量上限 | 单次运行内，按天保留 |
| key | 需要显式设计 | 按名字取 |
| 命中失败 | 静默重建，不影响正确性 | 下游直接报错 |
| 典型内容 | 依赖目录、构建缓存 | jar、测试报告、镜像 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '缓存不要缓存 node_modules',
       'node_modules 里有大量平台相关的二进制和符号链接，跨机器还原后经常出现「模块找不到」或「binding 版本不对」。正确做法是缓存包管理器的下载缓存（~/.npm、~/.m2、~/.gradle），安装步骤仍然执行——它很快，因为包已经在本地缓存里。缓存安装结果看起来省了几秒，出问题时排查要几小时。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '缓存不要缓存 node_modules', body_md = 'node_modules 里有大量平台相关的二进制和符号链接，跨机器还原后经常出现「模块找不到」或「binding 版本不对」。正确做法是缓存包管理器的下载缓存（~/.npm、~/.m2、~/.gradle），安装步骤仍然执行——它很快，因为包已经在本地缓存里。缓存安装结果看起来省了几秒，出问题时排查要几小时。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-cache-artifact') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「跑一下 lint」和「lint 不过就不许合」是两个完全不同的事。前者是建议，后者才是门禁。门禁的意义在于把标准从「靠人记得」变成「靠系统强制」——新人不需要知道规范，提交时自然被纠正。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「跑一下 lint」和「lint 不过就不许合」是两个完全不同的事。前者是建议，后者才是门禁。门禁的意义在于把标准从「靠人记得」变成「靠系统强制」——新人不需要知道规范，提交时自然被纠正。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '把检查接成必需状态',
       'jobs:
  quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      # 格式：不通过就失败，而不是只报告
      - run: mvn -B -ntp spotless:check

      # 静态分析：只对新增问题失败
      - run: mvn -B -ntp spotbugs:check

      # 测试 + 覆盖率阈值
      - run: mvn -B -ntp verify

      # 依赖漏洞
      - run: mvn -B -ntp org.owasp:dependency-check-maven:check

# 仓库设置里把这些 job 设为 required status checks
# 并在 main 分支开启「Require status checks to pass」', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '把检查接成必需状态', body_md = 'jobs:
  quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      # 格式：不通过就失败，而不是只报告
      - run: mvn -B -ntp spotless:check

      # 静态分析：只对新增问题失败
      - run: mvn -B -ntp spotbugs:check

      # 测试 + 覆盖率阈值
      - run: mvn -B -ntp verify

      # 依赖漏洞
      - run: mvn -B -ntp org.owasp:dependency-check-maven:check

# 仓库设置里把这些 job 设为 required status checks
# 并在 main 分支开启「Require status checks to pass」'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '只写了 workflow 还不够，必须到仓库设置里把它设为必需检查，否则红的 PR 照样能合。另一个关键是「历史债务」：一个从没跑过 lint 的老项目全量开启会立刻几千个错误，没人会去修。这时候要么用增量检查（只检查改动行），要么先生成基线文件把现存问题冻结，新增的才失败。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '只写了 workflow 还不够，必须到仓库设置里把它设为必需检查，否则红的 PR 照样能合。另一个关键是「历史债务」：一个从没跑过 lint 的老项目全量开启会立刻几千个错误，没人会去修。这时候要么用增量检查（只检查改动行），要么先生成基线文件把现存问题冻结，新增的才失败。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '几类门禁的取舍',
       '| 检查 | 严格程度 | 建议 |
| --- | --- | --- |
| 格式化 | 全量强制、可自动修 | 直接开，配 --fix 让本地自己修 |
| 静态分析 | 只对新增问题 | 老项目容易积压，用基线 |
| 单测 | 必须全绿 | 不稳定测试必须修或删 |
| 覆盖率 | 只设下限不设上限 | 增量覆盖率比整体覆盖率有意义 |
| 依赖漏洞 | 只拦高危 | 全拦会因一个传递依赖卡死 |
| 性能测试 | 只做趋势不做门禁 | 波动太大，容易误报 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '几类门禁的取舍', body_md = '| 检查 | 严格程度 | 建议 |
| --- | --- | --- |
| 格式化 | 全量强制、可自动修 | 直接开，配 --fix 让本地自己修 |
| 静态分析 | 只对新增问题 | 老项目容易积压，用基线 |
| 单测 | 必须全绿 | 不稳定测试必须修或删 |
| 覆盖率 | 只设下限不设上限 | 增量覆盖率比整体覆盖率有意义 |
| 依赖漏洞 | 只拦高危 | 全拦会因一个传递依赖卡死 |
| 性能测试 | 只做趋势不做门禁 | 波动太大，容易误报 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '门禁红了要能一眼看出怎么修',
       '报错信息里直接给出修复命令（mvn spotless:apply），比一句「格式不符合规范」有用十倍。门禁的目标是让人快速通过，不是证明他错了。如果某个检查每次都要人手动绕过，说明它的规则和团队实际做法脱节，应该改规则，而不是要求大家更自律。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '门禁红了要能一眼看出怎么修', body_md = '报错信息里直接给出修复命令（mvn spotless:apply），比一句「格式不符合规范」有用十倍。门禁的目标是让人快速通过，不是证明他错了。如果某个检查每次都要人手动绕过，说明它的规则和团队实际做法脱节，应该改规则，而不是要求大家更自律。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'lint-test-gate') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '覆盖率是「测了多少代码」，不是「测得对不对」。一个把所有断言都删掉的测试套件也能跑到 90% 覆盖率。所以覆盖率适合当「发现盲区」的探照灯，不适合当「质量达标」的奖状。把它设成硬门禁时，必须清楚它在防什么：防的是「新写的代码完全没测」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '覆盖率是「测了多少代码」，不是「测得对不对」。一个把所有断言都删掉的测试套件也能跑到 90% 覆盖率。所以覆盖率适合当「发现盲区」的探照灯，不适合当「质量达标」的奖状。把它设成硬门禁时，必须清楚它在防什么：防的是「新写的代码完全没测」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '生成并检查覆盖率',
       '# 生成报告（JaCoCo）
mvn -B -ntp test jacoco:report
# 报告在 target/site/jacoco/index.html

# 设置下限：低于阈值构建失败
mvn -B -ntp jacoco:check \
  -Djacoco.haltOnFailure=true \
  -Djacoco.rules.rule.element=CLASS \
  -Djacoco.rules.rule.limits.limit.minimum=0.60

# 更有用的是「增量覆盖率」：只看这次改动涉及的行
# 很多平台（SonarQube、Codecov）原生支持

# 看哪个包最差，优先补
grep -o ''Total[^%]*%'' target/site/jacoco/index.html | head', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '生成并检查覆盖率', body_md = '# 生成报告（JaCoCo）
mvn -B -ntp test jacoco:report
# 报告在 target/site/jacoco/index.html

# 设置下限：低于阈值构建失败
mvn -B -ntp jacoco:check \
  -Djacoco.haltOnFailure=true \
  -Djacoco.rules.rule.element=CLASS \
  -Djacoco.rules.rule.limits.limit.minimum=0.60

# 更有用的是「增量覆盖率」：只看这次改动涉及的行
# 很多平台（SonarQube、Codecov）原生支持

# 看哪个包最差，优先补
grep -o ''Total[^%]*%'' target/site/jacoco/index.html | head'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '整体覆盖率有个致命问题：老代码的高覆盖率会掩盖新代码的零覆盖。一个 80% 的项目，新加一个模块完全没测，整体只掉到 79%，门禁照样通过。所以真正有效的指标是「本次改动行的覆盖率」，通常设 70%~80%。对老项目来说，这个指标还能让覆盖率自然爬升，不用专门做「补测试」的专项。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '整体覆盖率有个致命问题：老代码的高覆盖率会掩盖新代码的零覆盖。一个 80% 的项目，新加一个模块完全没测，整体只掉到 79%，门禁照样通过。所以真正有效的指标是「本次改动行的覆盖率」，通常设 70%~80%。对老项目来说，这个指标还能让覆盖率自然爬升，不用专门做「补测试」的专项。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '覆盖率指标的用法',
       '| 指标 | 防什么 | 局限 |
| --- | --- | --- |
| 行覆盖率 | 代码完全没执行 | 执行了不等于验证了 |
| 分支覆盖率 | 只测了 if 的一半 | 计算复杂，容易被忽略 |
| 增量覆盖率 | 新代码没测 | 依赖工具支持 |
| 变异测试 | 断言是否有效 | 极慢，只适合核心模块 |
| 整体覆盖率 | 大致水位 | 老代码会掩盖新问题 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '覆盖率指标的用法', body_md = '| 指标 | 防什么 | 局限 |
| --- | --- | --- |
| 行覆盖率 | 代码完全没执行 | 执行了不等于验证了 |
| 分支覆盖率 | 只测了 if 的一半 | 计算复杂，容易被忽略 |
| 增量覆盖率 | 新代码没测 | 依赖工具支持 |
| 变异测试 | 断言是否有效 | 极慢，只适合核心模块 |
| 整体覆盖率 | 大致水位 | 老代码会掩盖新问题 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别为覆盖率写无断言测试',
       '门禁一设，就有人写「调用一下方法，不报错就算过」的测试来凑数。这类测试让覆盖率好看，但一个 bug 都抓不到，还增加了维护成本（改接口就得改它们）。评审时专门盯这类测试：没有断言的、只断言不为 null 的、mock 掉一切只验证调用次数的。覆盖率的价值在「有没有想清楚要验证什么」，不在数字。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别为覆盖率写无断言测试', body_md = '门禁一设，就有人写「调用一下方法，不报错就算过」的测试来凑数。这类测试让覆盖率好看，但一个 bug 都抓不到，还增加了维护成本（改接口就得改它们）。评审时专门盯这类测试：没有断言的、只断言不为 null 的、mock 掉一切只验证调用次数的。覆盖率的价值在「有没有想清楚要验证什么」，不在数字。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'coverage-gate') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '构建产物（jar、war、前端静态文件、镜像）应该「一次构建、多处部署」，而不是「每个环境重新构建一次」。重新构建意味着环境不同、依赖版本可能漂移、构建时间不同，最后「测试环境通过、生产失败」的原因可能只是那次构建恰好拉到了新版依赖。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '构建产物（jar、war、前端静态文件、镜像）应该「一次构建、多处部署」，而不是「每个环境重新构建一次」。重新构建意味着环境不同、依赖版本可能漂移、构建时间不同，最后「测试环境通过、生产失败」的原因可能只是那次构建恰好拉到了新版依赖。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '可复现的构建',
       '# 固定版本、跳过动态解析，构建结果才可复现
mvn -B -ntp -Dreproducible \
    -Dproject.build.outputTimestamp=2026-01-01T00:00:00Z \
    package

# 产物命名带版本与提交号，一眼能追溯
# app-1.4.2-9f3c1ab.jar

# 校验产物完整性
sha256sum target/app-1.4.2.jar > app-1.4.2.jar.sha256

# 把 jar 与校验文件一起上传为产物
# 部署时先校验再启动
sha256sum -c app-1.4.2.jar.sha256', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '可复现的构建', body_md = '# 固定版本、跳过动态解析，构建结果才可复现
mvn -B -ntp -Dreproducible \
    -Dproject.build.outputTimestamp=2026-01-01T00:00:00Z \
    package

# 产物命名带版本与提交号，一眼能追溯
# app-1.4.2-9f3c1ab.jar

# 校验产物完整性
sha256sum target/app-1.4.2.jar > app-1.4.2.jar.sha256

# 把 jar 与校验文件一起上传为产物
# 部署时先校验再启动
sha256sum -c app-1.4.2.jar.sha256'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '可复现构建的关键是消除不确定性：时间戳（outputTimestamp）、文件顺序、依赖版本范围。Maven 默认会把构建时间写进 jar，导致同样代码两次构建的哈希不同，「这个产物是不是那次提交的」就无法用哈希验证。固定时间戳后，同代码同依赖必然产出同一个哈希，这才叫可复现。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '可复现构建的关键是消除不确定性：时间戳（outputTimestamp）、文件顺序、依赖版本范围。Maven 默认会把构建时间写进 jar，导致同样代码两次构建的哈希不同，「这个产物是不是那次提交的」就无法用哈希验证。固定时间戳后，同代码同依赖必然产出同一个哈希，这才叫可复现。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '产物管理要点',
       '| 要点 | 做法 | 收益 |
| --- | --- | --- |
| 一次构建 | 构建一次，产物推到各环境 | 避免环境差异 |
| 命名可追溯 | 版本 + 提交短哈希 | 线上问题能定位代码 |
| 完整性校验 | 附 sha256 | 传输损坏可发现 |
| 保留策略 | 按发布保留 N 个版本 | 支持回滚又不爆存储 |
| 不可变 | 同一版本不覆盖 | 与标签策略一致 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '产物管理要点', body_md = '| 要点 | 做法 | 收益 |
| --- | --- | --- |
| 一次构建 | 构建一次，产物推到各环境 | 避免环境差异 |
| 命名可追溯 | 版本 + 提交短哈希 | 线上问题能定位代码 |
| 完整性校验 | 附 sha256 | 传输损坏可发现 |
| 保留策略 | 按发布保留 N 个版本 | 支持回滚又不爆存储 |
| 不可变 | 同一版本不覆盖 | 与标签策略一致 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别在部署机器上构建',
       '「登录服务器 git pull && mvn package」是中小团队常见的做法，问题很多：服务器上装了编译工具链（攻击面变大）、构建过程消耗生产资源、构建失败时线上处于半更新状态、无法确认产物与代码的对应关系。正确流程是 CI 构建 → 推仓库 → 部署只做拉取和替换。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在部署机器上构建', body_md = '「登录服务器 git pull && mvn package」是中小团队常见的做法，问题很多：服务器上装了编译工具链（攻击面变大）、构建过程消耗生产资源、构建失败时线上处于半更新状态、无法确认产物与代码的对应关系。正确流程是 CI 构建 → 推仓库 → 部署只做拉取和替换。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'build-artifact') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '在 CI 里构建镜像和本地构建有两处关键差异：缓存默认不存在、需要登录仓库才能推。如果不处理，每次 CI 都要从零拉基础镜像、重下依赖，构建时间可能是本地的五倍。现代方案是用 BuildKit 的 registry 缓存，把层缓存存到镜像仓库里跨机器复用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '在 CI 里构建镜像和本地构建有两处关键差异：缓存默认不存在、需要登录仓库才能推。如果不处理，每次 CI 都要从零拉基础镜像、重下依赖，构建时间可能是本地的五倍。现代方案是用 BuildKit 的 registry 缓存，把层缓存存到镜像仓库里跨机器复用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '带缓存的镜像构建',
       '- name: 构建并推送镜像
  uses: docker/build-push-action@v6
  with:
    context: .
    push: true
    tags: |
      registry.example.com/team/api:${{ github.sha }}
      registry.example.com/team/api:latest
    cache-from: type=registry,ref=registry.example.com/team/api:buildcache
    cache-to: type=registry,ref=registry.example.com/team/api:buildcache,mode=max
    platforms: linux/amd64
    provenance: true

# 登录（token 放 secrets，别写明文）
# docker/login-action@v3 配 username + password', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '带缓存的镜像构建', body_md = '- name: 构建并推送镜像
  uses: docker/build-push-action@v6
  with:
    context: .
    push: true
    tags: |
      registry.example.com/team/api:${{ github.sha }}
      registry.example.com/team/api:latest
    cache-from: type=registry,ref=registry.example.com/team/api:buildcache
    cache-to: type=registry,ref=registry.example.com/team/api:buildcache,mode=max
    platforms: linux/amd64
    provenance: true

# 登录（token 放 secrets，别写明文）
# docker/login-action@v3 配 username + password'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'cache-from 和 cache-to 指向同一个 tag，第一次构建时是空的（等于没缓存），之后就一直在用。mode=max 会把中间层也缓存，比默认的 min 命中率高，代价是存储更多。provenance: true 生成构建来源证明（谁在什么时间用什么源码构建的），供应链安全审计会看这个。跨架构构建记得指定 platforms，否则在 arm 的 runner 上构建出 arm 镜像。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'cache-from 和 cache-to 指向同一个 tag，第一次构建时是空的（等于没缓存），之后就一直在用。mode=max 会把中间层也缓存，比默认的 min 命中率高，代价是存储更多。provenance: true 生成构建来源证明（谁在什么时间用什么源码构建的），供应链安全审计会看这个。跨架构构建记得指定 platforms，否则在 arm 的 runner 上构建出 arm 镜像。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'CI 构建镜像的检查项',
       '| 项目 | 做法 | 不做的后果 |
| --- | --- | --- |
| 层缓存 | registry cache | 每次构建 5 到 10 分钟 |
| 登录 | token 存 secrets | 推送 401 |
| 平台 | 显式 --platform | arm 镜像跑不了 x86 |
| 标签 | SHA + 环境指针 | 无法回滚 |
| 扫描 | 推送前 trivy | 带漏洞镜像上线 |
| 来源证明 | provenance | 审计无法追溯 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'CI 构建镜像的检查项', body_md = '| 项目 | 做法 | 不做的后果 |
| --- | --- | --- |
| 层缓存 | registry cache | 每次构建 5 到 10 分钟 |
| 登录 | token 存 secrets | 推送 401 |
| 平台 | 显式 --platform | arm 镜像跑不了 x86 |
| 标签 | SHA + 环境指针 | 无法回滚 |
| 扫描 | 推送前 trivy | 带漏洞镜像上线 |
| 来源证明 | provenance | 审计无法追溯 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '缓存 tag 要单独一个',
       '不要把 buildcache 和应用镜像用同一个 tag——缓存层数据会和应用镜像混在一起，镜像体积变大，而且每次构建都在改这个 tag，回滚时看起来「同一个 tag 对应不同内容」。用 api:buildcache 这样的独立 tag，与应用镜像完全分开。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '缓存 tag 要单独一个', body_md = '不要把 buildcache 和应用镜像用同一个 tag——缓存层数据会和应用镜像混在一起，镜像体积变大，而且每次构建都在改这个 tag，回滚时看起来「同一个 tag 对应不同内容」。用 api:buildcache 这样的独立 tag，与应用镜像完全分开。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'image-build-ci') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'CI 到 CD 的分界线是「动生产环境」。多数团队的安全做法是分环境推进：合入主干自动部署到测试环境，打标签后部署到预发，人工确认再上生产。每一步都要有明确的门槛和可回退点，而不是一条流水线直通到底。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'CI 到 CD 的分界线是「动生产环境」。多数团队的安全做法是分环境推进：合入主干自动部署到测试环境，打标签后部署到预发，人工确认再上生产。每一步都要有明确的门槛和可回退点，而不是一条流水线直通到底。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '分环境推进的流水线',
       'jobs:
  deploy-staging:
    if: github.ref == ''refs/heads/main''
    needs: build
    environment: staging
    runs-on: ubuntu-latest
    steps:
      - run: ./deploy.sh staging ${{ github.sha }}

  deploy-prod:
    if: startsWith(github.ref, ''refs/tags/v'')
    needs: deploy-staging
    environment:
      name: production
      url: https://app.example.com
    runs-on: ubuntu-latest
    steps:
      # 这里会等待人工审批（environment 配 reviewers）
      - run: ./deploy.sh prod ${{ github.sha }}
      - run: ./smoke-test.sh https://app.example.com', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '分环境推进的流水线', body_md = 'jobs:
  deploy-staging:
    if: github.ref == ''refs/heads/main''
    needs: build
    environment: staging
    runs-on: ubuntu-latest
    steps:
      - run: ./deploy.sh staging ${{ github.sha }}

  deploy-prod:
    if: startsWith(github.ref, ''refs/tags/v'')
    needs: deploy-staging
    environment:
      name: production
      url: https://app.example.com
    runs-on: ubuntu-latest
    steps:
      # 这里会等待人工审批（environment 配 reviewers）
      - run: ./deploy.sh prod ${{ github.sha }}
      - run: ./smoke-test.sh https://app.example.com'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'environment 配了 reviewers 之后，这个 job 会停在「等待审批」，有人点了 Approve 才继续——这就是人工闸门，比在群里喊「谁来点一下」可靠。if 条件把「部署测试」绑定到主干推送、「部署生产」绑定到打标签，两个动作的语义就分开了：前者是「代码合了」，后者是「决定发布」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'environment 配了 reviewers 之后，这个 job 会停在「等待审批」，有人点了 Approve 才继续——这就是人工闸门，比在群里喊「谁来点一下」可靠。if 条件把「部署测试」绑定到主干推送、「部署生产」绑定到打标签，两个动作的语义就分开了：前者是「代码合了」，后者是「决定发布」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '环境推进的门槛',
       '| 环境 | 触发条件 | 门槛 | 回滚方式 |
| --- | --- | --- | --- |
| 开发 | 任意分支推送 | 无 | 无需 |
| 测试 | 合入主干 | 构建与单测通过 | 重新部署上一版 |
| 预发 | 打标签或手动 | 集成测试通过 | 重新部署上一版 |
| 生产 | 人工审批 | 冒烟通过、有回滚方案 | 切回上一版镜像 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '环境推进的门槛', body_md = '| 环境 | 触发条件 | 门槛 | 回滚方式 |
| --- | --- | --- | --- |
| 开发 | 任意分支推送 | 无 | 无需 |
| 测试 | 合入主干 | 构建与单测通过 | 重新部署上一版 |
| 预发 | 打标签或手动 | 集成测试通过 | 重新部署上一版 |
| 生产 | 人工审批 | 冒烟通过、有回滚方案 | 切回上一版镜像 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '部署脚本要幂等且可重入',
       '部署中途失败（网络断、机器重启）后重跑，脚本必须能继续或安全地重来，而不是留下半新半旧的状态。做法：每一步先检查当前状态再决定是否执行，版本标记写在显眼的地方（比如 /opt/app/CURRENT_VERSION），重跑时能看出「已经部署到哪一步」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '部署脚本要幂等且可重入', body_md = '部署中途失败（网络断、机器重启）后重跑，脚本必须能继续或安全地重来，而不是留下半新半旧的状态。做法：每一步先检查当前状态再决定是否执行，版本标记写在显眼的地方（比如 /opt/app/CURRENT_VERSION），重跑时能看出「已经部署到哪一步」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'cd-deploy-stage') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '回滚能力决定了你敢不敢快速发布。一个「回滚要半小时、还得改数据库」的系统，团队会本能地减少发布频率，问题积压，最后一次性大爆炸。所以回滚不是应急手段，是要在架构和流程里预先设计好的能力。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '回滚能力决定了你敢不敢快速发布。一个「回滚要半小时、还得改数据库」的系统，团队会本能地减少发布频率，问题积压，最后一次性大爆炸。所以回滚不是应急手段，是要在架构和流程里预先设计好的能力。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '可执行的回滚脚本',
       '#!/usr/bin/env bash
set -euo pipefail

# 回滚 = 把版本指针切回上一个已知good版本
CURRENT=$(cat /opt/app/CURRENT_VERSION)
PREVIOUS=$(cat /opt/app/PREVIOUS_VERSION)

echo "从 $CURRENT 回滚到 $PREVIOUS"

# 1. 拉取旧镜像（应该在本地或仓库里还在）
docker pull registry.example.com/team/api:$PREVIOUS

# 2. 切换
docker compose up -d --no-deps api

# 3. 验证
for i in $(seq 1 30); do
  if curl -fsS http://localhost:8080/actuator/health; then
    echo "回滚成功"; echo "$PREVIOUS" > /opt/app/CURRENT_VERSION
    exit 0
  fi
  sleep 2
done
echo "回滚后健康检查失败，需要人工介入" >&2
exit 1', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '可执行的回滚脚本', body_md = '#!/usr/bin/env bash
set -euo pipefail

# 回滚 = 把版本指针切回上一个已知good版本
CURRENT=$(cat /opt/app/CURRENT_VERSION)
PREVIOUS=$(cat /opt/app/PREVIOUS_VERSION)

echo "从 $CURRENT 回滚到 $PREVIOUS"

# 1. 拉取旧镜像（应该在本地或仓库里还在）
docker pull registry.example.com/team/api:$PREVIOUS

# 2. 切换
docker compose up -d --no-deps api

# 3. 验证
for i in $(seq 1 30); do
  if curl -fsS http://localhost:8080/actuator/health; then
    echo "回滚成功"; echo "$PREVIOUS" > /opt/app/CURRENT_VERSION
    exit 0
  fi
  sleep 2
done
echo "回滚后健康检查失败，需要人工介入" >&2
exit 1'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '这个脚本的核心是「记录两个版本指针」：每次正常部署时把当前版本写入 PREVIOUS，新版本写入 CURRENT。回滚就是把 PREVIOUS 部署回去。没有这层记录，回滚时就只能凭记忆「大概是昨天那版」，很容易滚错。脚本里必须包含验证步骤——回滚本身也可能失败，失败要立刻告警而不是静默退出。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '这个脚本的核心是「记录两个版本指针」：每次正常部署时把当前版本写入 PREVIOUS，新版本写入 CURRENT。回滚就是把 PREVIOUS 部署回去。没有这层记录，回滚时就只能凭记忆「大概是昨天那版」，很容易滚错。脚本里必须包含验证步骤——回滚本身也可能失败，失败要立刻告警而不是静默退出。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '回滚可能失败的原因',
       '| 原因 | 表现 | 预防 |
| --- | --- | --- |
| 旧镜像被清理 | pull 不到 | 保留最近 N 个版本 |
| 数据库已迁移 | 旧代码读不了新表 | 迁移分「兼容/切换/清理」三步 |
| 配置已改 | 旧代码不认识新配置 | 配置向后兼容，未知键忽略 |
| 缓存格式变了 | 反序列化失败 | 缓存加版本前缀，或直接清 |
| 依赖服务已升级 | 接口不兼容 | 接口版本化，保留旧版本一段时间 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '回滚可能失败的原因', body_md = '| 原因 | 表现 | 预防 |
| --- | --- | --- |
| 旧镜像被清理 | pull 不到 | 保留最近 N 个版本 |
| 数据库已迁移 | 旧代码读不了新表 | 迁移分「兼容/切换/清理」三步 |
| 配置已改 | 旧代码不认识新配置 | 配置向后兼容，未知键忽略 |
| 缓存格式变了 | 反序列化失败 | 缓存加版本前缀，或直接清 |
| 依赖服务已升级 | 接口不兼容 | 接口版本化，保留旧版本一段时间 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '数据库迁移是回滚的最大障碍',
       '代码回滚是一分钟的事，数据库回滚可能是一小时加丢数据。所以迁移必须遵守「扩展-收缩」模式：先加新字段（新旧代码都能跑），再切读写到新字段，确认稳定后才删旧字段。任何「直接改字段类型/重命名」的迁移都会让回滚变成不可能，必须拆成多次发布。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '数据库迁移是回滚的最大障碍', body_md = '代码回滚是一分钟的事，数据库回滚可能是一小时加丢数据。所以迁移必须遵守「扩展-收缩」模式：先加新字段（新旧代码都能跑），再切读写到新字段，确认稳定后才删旧字段。任何「直接改字段类型/重命名」的迁移都会让回滚变成不可能，必须拆成多次发布。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'release-rollback') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '版本号是团队和外界沟通「这次改了什么性质的东西」的压缩编码。语义化版本（主.次.补丁）的约定是：不兼容改动升主版本、向后兼容的新功能升次版本、修 bug 升补丁。它的价值在于让人看到版本号就能判断「升级要不要改代码」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '版本号是团队和外界沟通「这次改了什么性质的东西」的压缩编码。语义化版本（主.次.补丁）的约定是：不兼容改动升主版本、向后兼容的新功能升次版本、修 bug 升补丁。它的价值在于让人看到版本号就能判断「升级要不要改代码」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '版本号的产生与校验',
       '# 从提交历史判断该升哪一位
git log --oneline v1.4.1..HEAD
# 有 feat 提交 -> 升次版本 1.5.0
# 只有 fix 提交 -> 升补丁 1.4.2
# 有 BREAKING CHANGE -> 升主版本 2.0.0

# 用工具自动算（conventional commits + standard-version）
npx standard-version --release-as minor

# 生成变更日志
npx conventional-changelog -p angular -i CHANGELOG.md -s

# 校验当前版本与 tag 一致
grep "<version>" pom.xml
git describe --tags --abbrev=0', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '版本号的产生与校验', body_md = '# 从提交历史判断该升哪一位
git log --oneline v1.4.1..HEAD
# 有 feat 提交 -> 升次版本 1.5.0
# 只有 fix 提交 -> 升补丁 1.4.2
# 有 BREAKING CHANGE -> 升主版本 2.0.0

# 用工具自动算（conventional commits + standard-version）
npx standard-version --release-as minor

# 生成变更日志
npx conventional-changelog -p angular -i CHANGELOG.md -s

# 校验当前版本与 tag 一致
grep "<version>" pom.xml
git describe --tags --abbrev=0'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '手工判断版本号一定会出错，尤其在有几十个提交的发布里。把提交信息规范（feat/fix/BREAKING CHANGE）和版本号自动推导接起来，版本号就变成提交历史的推论，而不是某个人的判断。0.x 阶段的库可以宽松些，但一旦对外的 API 稳定，就应该严格守约定。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '手工判断版本号一定会出错，尤其在有几十个提交的发布里。把提交信息规范（feat/fix/BREAKING CHANGE）和版本号自动推导接起来，版本号就变成提交历史的推论，而不是某个人的判断。0.x 阶段的库可以宽松些，但一旦对外的 API 稳定，就应该严格守约定。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '版本号变更规则',
       '| 改动性质 | 版本变化 | 示例 |
| --- | --- | --- |
| 不兼容的 API 变更 | 主版本 +1 | 1.4.2 → 2.0.0 |
| 向后兼容的新功能 | 次版本 +1 | 1.4.2 → 1.5.0 |
| 向后兼容的修复 | 补丁 +1 | 1.4.2 → 1.4.3 |
| 仅内部重构 | 补丁 +1 或不发版 | 视是否影响产物 |
| 预发布 | 加后缀 | 1.5.0-rc.1 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '版本号变更规则', body_md = '| 改动性质 | 版本变化 | 示例 |
| --- | --- | --- |
| 不兼容的 API 变更 | 主版本 +1 | 1.4.2 → 2.0.0 |
| 向后兼容的新功能 | 次版本 +1 | 1.4.2 → 1.5.0 |
| 向后兼容的修复 | 补丁 +1 | 1.4.2 → 1.4.3 |
| 仅内部重构 | 补丁 +1 或不发版 | 视是否影响产物 |
| 预发布 | 加后缀 | 1.5.0-rc.1 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '发布说明写给用户，不是写给 git',
       'CHANGELOG 直接从提交信息生成时，会出现「fix: 修正 TTL 单位」这种内部视角的条目，用户看不懂。发布说明应该按「影响」组织：新增了什么能力、修了哪个用户能感知的问题、有没有需要用户配合的变更（配置项、接口、数据格式）。生成之后要人工过一遍，这是少数值得手工打磨的文档。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '发布说明写给用户，不是写给 git', body_md = 'CHANGELOG 直接从提交信息生成时，会出现「fix: 修正 TTL 单位」这种内部视角的条目，用户看不懂。发布说明应该按「影响」组织：新增了什么能力、修了哪个用户能感知的问题、有没有需要用户配合的变更（配置项、接口、数据格式）。生成之后要人工过一遍，这是少数值得手工打磨的文档。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'version-tagging') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流水线失败分三类：代码真的有问题、环境不一致、流水线自身配置错。排查顺序应该是「先在本地复现」，因为本地有调试器、有完整日志、可以反复试。只有在本地跑不出问题时，才去怀疑环境和配置。上来就改 YAML 是最费时的做法。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流水线失败分三类：代码真的有问题、环境不一致、流水线自身配置错。排查顺序应该是「先在本地复现」，因为本地有调试器、有完整日志、可以反复试。只有在本地跑不出问题时，才去怀疑环境和配置。上来就改 YAML 是最费时的做法。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '按顺序缩小范围',
       '# 1. 本地用完全一样的命令跑
mvn -B -ntp verify

# 2. 一致就查环境：JDK 版本、Maven 版本、操作系统
java -version && mvn -v

# 3. 依赖差异：CI 是干净缓存，本地可能有脏缓存
mvn -B -ntp -U clean verify

# 4. 测试顺序依赖：本地单跑过、全量跑挂
mvn -B -ntp test -Dsurefire.runOrder=alphabetical

# 5. 时区与locale差异
TZ=UTC LANG=C mvn -B -ntp verify

# 6. 并发问题：本地单线程，CI 多核
mvn -B -ntp test -DforkCount=4', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '按顺序缩小范围', body_md = '# 1. 本地用完全一样的命令跑
mvn -B -ntp verify

# 2. 一致就查环境：JDK 版本、Maven 版本、操作系统
java -version && mvn -v

# 3. 依赖差异：CI 是干净缓存，本地可能有脏缓存
mvn -B -ntp -U clean verify

# 4. 测试顺序依赖：本地单跑过、全量跑挂
mvn -B -ntp test -Dsurefire.runOrder=alphabetical

# 5. 时区与locale差异
TZ=UTC LANG=C mvn -B -ntp verify

# 6. 并发问题：本地单线程，CI 多核
mvn -B -ntp test -DforkCount=4'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '「本地能过、CI 挂」最常见的四个原因：JDK 版本不同（本地 21、CI 17）、时区不同（本地东八区、CI 是 UTC，涉及日期边界的测试就挂）、测试之间有隐藏依赖（本地按某种顺序跑恰好通过）、以及依赖缓存脏（本地有旧版本、CI 拉到新版）。一条条排下来，比盯着 CI 日志猜要快得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「本地能过、CI 挂」最常见的四个原因：JDK 版本不同（本地 21、CI 17）、时区不同（本地东八区、CI 是 UTC，涉及日期边界的测试就挂）、测试之间有隐藏依赖（本地按某种顺序跑恰好通过）、以及依赖缓存脏（本地有旧版本、CI 拉到新版）。一条条排下来，比盯着 CI 日志猜要快得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '失败类型与定位方法',
       '| 现象 | 可能原因 | 定位方法 |
| --- | --- | --- |
| 本地能过 CI 挂 | 环境差异 | 对齐 JDK、TZ、LANG |
| 偶发失败（flaky） | 并发、时间、网络 | 重复跑 10 次看概率 |
| 只在 PR 上挂 | 分支落后主干 | 先 rebase 再跑 |
| 依赖下载失败 | 仓库限流或网络 | 加重试或用镜像 |
| 超时 | 步骤确实变慢 | 看各步骤耗时趋势 |
| 权限拒绝 | token 过期 | 检查 secrets 有效期 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '失败类型与定位方法', body_md = '| 现象 | 可能原因 | 定位方法 |
| --- | --- | --- |
| 本地能过 CI 挂 | 环境差异 | 对齐 JDK、TZ、LANG |
| 偶发失败（flaky） | 并发、时间、网络 | 重复跑 10 次看概率 |
| 只在 PR 上挂 | 分支落后主干 | 先 rebase 再跑 |
| 依赖下载失败 | 仓库限流或网络 | 加重试或用镜像 |
| 超时 | 步骤确实变慢 | 看各步骤耗时趋势 |
| 权限拒绝 | token 过期 | 检查 secrets 有效期 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '偶发失败必须修，不能重跑糊过去',
       '「重跑一次就过了」是流水线最常见的慢性病。每次重跑都在训练团队忽略红灯，等到真问题出现时也没人当回事。正确做法是给 flaky 测试打标记并排期修，修不好就先隔离（从必需检查里摘出来但单独跑），绝不能让它留在主流程里制造噪音。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '偶发失败必须修，不能重跑糊过去', body_md = '「重跑一次就过了」是流水线最常见的慢性病。每次重跑都在训练团队忽略红灯，等到真问题出现时也没人当回事。正确做法是给 flaky 测试打标记并排期修，修不好就先隔离（从必需检查里摘出来但单独跑），绝不能让它留在主流程里制造噪音。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-debug-fail') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流水线手里握着部署凭据、镜像仓库密码、生产环境访问权，它本身就是高价值目标。最常见的攻击面是「来自 fork 的 PR」：外部贡献者提交的代码会在你的 runner 上执行，如果那个 job 能拿到 secrets，凭据就直接泄露了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '流水线手里握着部署凭据、镜像仓库密码、生产环境访问权，它本身就是高价值目标。最常见的攻击面是「来自 fork 的 PR」：外部贡献者提交的代码会在你的 runner 上执行，如果那个 job 能拿到 secrets，凭据就直接泄露了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '收紧权限',
       '# 默认只读，需要写的 job 单独提权
permissions:
  contents: read

jobs:
  test:
    # PR 来自 fork 时不注入任何 secret
    if: github.event.pull_request.head.repo.full_name == github.repository
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          persist-credentials: false
      - run: mvn -B -ntp verify

  deploy:
    # 只在主干或标签上部署
    if: github.ref == ''refs/heads/main''
    permissions:
      contents: read
      id-token: write
    steps:
      # 用 OIDC 换短期凭据，不存长期密钥
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123:role/deploy
          aws-region: ap-east-1', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '收紧权限', body_md = '# 默认只读，需要写的 job 单独提权
permissions:
  contents: read

jobs:
  test:
    # PR 来自 fork 时不注入任何 secret
    if: github.event.pull_request.head.repo.full_name == github.repository
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          persist-credentials: false
      - run: mvn -B -ntp verify

  deploy:
    # 只在主干或标签上部署
    if: github.ref == ''refs/heads/main''
    permissions:
      contents: read
      id-token: write
    steps:
      # 用 OIDC 换短期凭据，不存长期密钥
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123:role/deploy
          aws-region: ap-east-1'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '三层防护缺一不可：权限默认最小（permissions: contents: read）、fork 的 PR 不接触 secrets（if 判断仓库归属）、部署凭据用 OIDC 换短期令牌而不是长期 AK。persist-credentials: false 也很重要——checkout 默认会把 token 写进 .git/config，后续任何脚本都能读到，不该给的时候别给。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '三层防护缺一不可：权限默认最小（permissions: contents: read）、fork 的 PR 不接触 secrets（if 判断仓库归属）、部署凭据用 OIDC 换短期令牌而不是长期 AK。persist-credentials: false 也很重要——checkout 默认会把 token 写进 .git/config，后续任何脚本都能读到，不该给的时候别给。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '流水线安全要点',
       '| 风险 | 防护 | 说明 |
| --- | --- | --- |
| fork PR 偷 secrets | 判断仓库归属 | 外部 PR 只跑只读任务 |
| 长期密钥泄露 | OIDC 短期令牌 | 不落地、自动过期 |
| 权限过大 | permissions 最小化 | 默认只读 |
| 第三方 action 被投毒 | 固定到 commit SHA | 不用 @main |
| 日志泄露敏感值 | 用 secrets 并掩码 | 别 echo 出来 |
| 构建产物被替换 | 签名与校验 | provenance + sha256 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '流水线安全要点', body_md = '| 风险 | 防护 | 说明 |
| --- | --- | --- |
| fork PR 偷 secrets | 判断仓库归属 | 外部 PR 只跑只读任务 |
| 长期密钥泄露 | OIDC 短期令牌 | 不落地、自动过期 |
| 权限过大 | permissions 最小化 | 默认只读 |
| 第三方 action 被投毒 | 固定到 commit SHA | 不用 @main |
| 日志泄露敏感值 | 用 secrets 并掩码 | 别 echo 出来 |
| 构建产物被替换 | 签名与校验 | provenance + sha256 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '第三方 action 要固定到 SHA',
       'uses: some/action@v1 的 v1 是可变标签，作者改了这个标签，你的流水线就跑上了新代码——这是供应链攻击的常见路径。正确做法是固定到完整 commit SHA（uses: some/action@a1b2c3d...），再用 Dependabot 之类的工具在需要时提醒升级。麻烦一点，但这是唯一能防的手段。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '第三方 action 要固定到 SHA', body_md = 'uses: some/action@v1 的 v1 是可变标签，作者改了这个标签，你的流水线就跑上了新代码——这是供应链攻击的常见路径。正确做法是固定到完整 commit SHA（uses: some/action@a1b2c3d...），再用 Dependabot 之类的工具在需要时提醒升级。麻烦一点，但这是唯一能防的手段。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'git-ci-basics' AND l.slug = 'ci-security') AND sort_order > 5;

