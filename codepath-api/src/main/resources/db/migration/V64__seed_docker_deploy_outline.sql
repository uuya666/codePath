-- Docker 部署实战 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '从镜像到容器'
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = '容器基础';

UPDATE chapter SET title = 'Compose 编排'
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = '实践清单';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '从镜像到容器', 1 FROM course co
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '从镜像到容器');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = '从镜像到容器' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '写出能上线的镜像', 2 FROM course co
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '写出能上线的镜像');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = '写出能上线的镜像' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数据与网络', 3 FROM course co
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数据与网络');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = '数据与网络' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Compose 编排', 4 FROM course co
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Compose 编排');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = 'Compose 编排' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '配置与密钥', 5 FROM course co
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '配置与密钥');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = '配置与密钥' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '镜像仓库与发布', 6 FROM course co
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '镜像仓库与发布');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = '镜像仓库与发布' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '日志与排障', 7 FROM course co
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '日志与排障');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = '日志与排障' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '上线与运行', 8 FROM course co
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '上线与运行');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND title = '上线与运行' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'image-and-container', '镜像与容器', 1,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从镜像到容器'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'image-and-container');
UPDATE lesson SET title = '镜像与容器', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从镜像到容器')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'image-and-container';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'container-lifecycle', '生命周期与退出码', 2,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从镜像到容器'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'container-lifecycle');
UPDATE lesson SET title = '生命周期与退出码', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从镜像到容器')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'container-lifecycle';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'dockerfile-multistage', '多阶段构建', 1,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '写出能上线的镜像'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'dockerfile-multistage');
UPDATE lesson SET title = '多阶段构建', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '写出能上线的镜像')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'dockerfile-multistage';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'image-layer-cache', '层缓存与构建速度', 2,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '写出能上线的镜像'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'image-layer-cache');
UPDATE lesson SET title = '层缓存与构建速度', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '写出能上线的镜像')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'image-layer-cache';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'image-size-security', '镜像安全基线', 3,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '写出能上线的镜像'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'image-size-security');
UPDATE lesson SET title = '镜像安全基线', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '写出能上线的镜像')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'image-size-security';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'volume-and-bind', '卷与绑定挂载', 1,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据与网络'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'volume-and-bind');
UPDATE lesson SET title = '卷与绑定挂载', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据与网络')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'volume-and-bind';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'docker-network', '网络模式与容器互通', 2,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据与网络'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'docker-network');
UPDATE lesson SET title = '网络模式与容器互通', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据与网络')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'docker-network';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'container-dns', '服务发现与 DNS 细节', 3,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据与网络'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'container-dns');
UPDATE lesson SET title = '服务发现与 DNS 细节', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据与网络')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'container-dns';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'compose-healthcheck', 'Compose 与健康检查', 1,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Compose 编排'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'compose-healthcheck');
UPDATE lesson SET title = 'Compose 与健康检查', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Compose 编排')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'compose-healthcheck';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'compose-depends', '启动顺序与依赖', 2,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Compose 编排'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'compose-depends');
UPDATE lesson SET title = '启动顺序与依赖', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Compose 编排')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'compose-depends';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'compose-env-config', '环境变量与多环境', 3,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Compose 编排'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'compose-env-config');
UPDATE lesson SET title = '环境变量与多环境', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'Compose 编排')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'compose-env-config';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'config-env-secret', '配置外置的原则', 1,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '配置与密钥'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'config-env-secret');
UPDATE lesson SET title = '配置外置的原则', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '配置与密钥')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'config-env-secret';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'secret-management', '密钥的轮换与治理', 2,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '配置与密钥'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'secret-management');
UPDATE lesson SET title = '密钥的轮换与治理', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '配置与密钥')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'secret-management';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'registry-push-pull', '镜像仓库与拉取', 1,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '镜像仓库与发布'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'registry-push-pull');
UPDATE lesson SET title = '镜像仓库与拉取', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '镜像仓库与发布')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'registry-push-pull';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'image-tag-version', '标签与版本策略', 2,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '镜像仓库与发布'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'image-tag-version');
UPDATE lesson SET title = '标签与版本策略', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '镜像仓库与发布')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'image-tag-version';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'container-logs', '日志该往哪写', 1,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '日志与排障'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'container-logs');
UPDATE lesson SET title = '日志该往哪写', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '日志与排障')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'container-logs';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'container-debug-exec', '容器内排障', 2,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '日志与排障'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'container-debug-exec');
UPDATE lesson SET title = '容器内排障', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '日志与排障')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'container-debug-exec';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'container-resource-limit', '资源限制与 OOM', 3,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '日志与排障'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'container-resource-limit');
UPDATE lesson SET title = '资源限制与 OOM', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '日志与排障')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'container-resource-limit';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'deploy-checklist', '上线前的检查清单', 1,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上线与运行'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'deploy-checklist');
UPDATE lesson SET title = '上线前的检查清单', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '上线与运行')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'deploy-checklist';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rolling-update-basics', '滚动更新与回滚', 2,
       'https://docs.docker.com/get-started/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上线与运行'
WHERE co.slug = 'docker-deploy-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rolling-update-basics');
UPDATE lesson SET title = '滚动更新与回滚', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '上线与运行')
WHERE course_id = (SELECT id FROM course WHERE slug = 'docker-deploy-basics') AND slug = 'rolling-update-basics';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '镜像是一份只读的、分层的文件系统快照；容器是镜像加上一层可写层后的运行实例。理解「分层」这两个字，很多行为就顺了：为什么第二次构建很快（复用了缓存层）、为什么改一个文件会让某一层之后全部重建、为什么容器删掉数据就没了（可写层随容器销毁）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '镜像是一份只读的、分层的文件系统快照；容器是镜像加上一层可写层后的运行实例。理解「分层」这两个字，很多行为就顺了：为什么第二次构建很快（复用了缓存层）、为什么改一个文件会让某一层之后全部重建、为什么容器删掉数据就没了（可写层随容器销毁）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, '图 1 · 镜像只读层与容器可写层',
       'image-and-container', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = '图 1 · 镜像只读层与容器可写层', body_md = 'image-and-container'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'bash', '跑起来、看进去、连上去',
       '# 拉取基础镜像并查看本地镜像
docker pull eclipse-temurin:17-jre
docker images

# 后台运行，把容器 8080 映射到宿主机 8080
docker run -d --name demo -p 8080:8080 demo-api:0.1.0

# 看运行中的容器；-a 才包含已退出的
docker ps

# 进容器里看一眼（镜像里得有 sh 或 bash）
docker exec -it demo sh

# 停掉并删除容器；镜像还在
docker stop demo && docker rm demo', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '跑起来、看进去、连上去', body_md = '# 拉取基础镜像并查看本地镜像
docker pull eclipse-temurin:17-jre
docker images

# 后台运行，把容器 8080 映射到宿主机 8080
docker run -d --name demo -p 8080:8080 demo-api:0.1.0

# 看运行中的容器；-a 才包含已退出的
docker ps

# 进容器里看一眼（镜像里得有 sh 或 bash）
docker exec -it demo sh

# 停掉并删除容器；镜像还在
docker stop demo && docker rm demo'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       'run 后面的参数顺序就是它的语义：-d 后台、--name 起名、-p 宿主机端口:容器端口、最后才是镜像名。注意 docker ps 只列运行中的，-a 才包含已退出的——排障时第一件事就是 docker ps -a，看到容器状态是 Exited (1) 说明启动就挂，这时候日志才有意义。容器删了可写层就没了，任何需要留存的东西都必须落在卷或外部存储上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'run 后面的参数顺序就是它的语义：-d 后台、--name 起名、-p 宿主机端口:容器端口、最后才是镜像名。注意 docker ps 只列运行中的，-a 才包含已退出的——排障时第一件事就是 docker ps -a，看到容器状态是 Exited (1) 说明启动就挂，这时候日志才有意义。容器删了可写层就没了，任何需要留存的东西都必须落在卷或外部存储上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 5, NULL, '常用命令速查',
       '| 需求 | 命令 | 备注 |
| --- | --- | --- |
| 构建镜像 | docker build -t app:1.0 . | 末尾的点是构建上下文 |
| 运行容器 | docker run -d -p 8080:8080 app:1.0 | 端口格式是 宿主:容器 |
| 查看日志 | docker logs -f --tail 100 容器名 | -f 持续跟随 |
| 进入容器 | docker exec -it 容器名 sh | 用 exec 不要用 attach |
| 查看详情 | docker inspect 容器名 | JSON，含 IP、挂载、退出码 |
| 清理 | docker system prune -a | 慎用，会删掉未使用的镜像 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用命令速查', body_md = '| 需求 | 命令 | 备注 |
| --- | --- | --- |
| 构建镜像 | docker build -t app:1.0 . | 末尾的点是构建上下文 |
| 运行容器 | docker run -d -p 8080:8080 app:1.0 | 端口格式是 宿主:容器 |
| 查看日志 | docker logs -f --tail 100 容器名 | -f 持续跟随 |
| 进入容器 | docker exec -it 容器名 sh | 用 exec 不要用 attach |
| 查看详情 | docker inspect 容器名 | JSON，含 IP、挂载、退出码 |
| 清理 | docker system prune -a | 慎用，会删掉未使用的镜像 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 6, NULL, '别把容器当虚拟机',
       '进容器装个 vim 改配置、手动启动进程，这套操作在容器里全是错的：容器一重建，改动全丢。所有变更都应该回到 Dockerfile 或编排文件里，通过重新构建生效。容器是「一次性的进程包装」，不是「一台小服务器」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 6);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别把容器当虚拟机', body_md = '进容器装个 vim 改配置、手动启动进程，这套操作在容器里全是错的：容器一重建，改动全丢。所有变更都应该回到 Dockerfile 或编排文件里，通过重新构建生效。容器是「一次性的进程包装」，不是「一台小服务器」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container') AND sort_order = 6;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-and-container') AND sort_order > 6;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '容器的主进程（PID 1）退出，容器就结束。这一点决定了容器的所有行为：你的 Java 进程崩了，容器就 Exited；你的启动脚本跑完最后一行没保持前台，容器也 Exited(0)。很多人第一次写 Dockerfile 就踩这个坑——用 nohup 或后台启动，容器立刻「成功退出」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '容器的主进程（PID 1）退出，容器就结束。这一点决定了容器的所有行为：你的 Java 进程崩了，容器就 Exited；你的启动脚本跑完最后一行没保持前台，容器也 Exited(0)。很多人第一次写 Dockerfile 就踩这个坑——用 nohup 或后台启动，容器立刻「成功退出」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'dockerfile', '正确的前台启动写法',
       '# 错误：后台启动，脚本结束容器就退
# RUN nohup java -jar app.jar &
# CMD service nginx start

# 正确一：exec 形式，Java 进程直接成为 PID 1
ENTRYPOINT ["java", "-jar", "/app/app.jar"]

# 正确二：需要初始化脚本时用 exec 移交信号
# 脚本最后一行必须是 exec java -jar /app/app.jar

# 需要优雅停机时，SIGTERM 会被转发到 PID 1
STOPSIGNAL SIGTERM', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'dockerfile', title = '正确的前台启动写法', body_md = '# 错误：后台启动，脚本结束容器就退
# RUN nohup java -jar app.jar &
# CMD service nginx start

# 正确一：exec 形式，Java 进程直接成为 PID 1
ENTRYPOINT ["java", "-jar", "/app/app.jar"]

# 正确二：需要初始化脚本时用 exec 移交信号
# 脚本最后一行必须是 exec java -jar /app/app.jar

# 需要优雅停机时，SIGTERM 会被转发到 PID 1
STOPSIGNAL SIGTERM'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '退出码是最快的诊断线索：0 表示正常结束（对常驻服务通常意味着「它不该退出」）、1 是应用异常、137 是被 SIGKILL 杀掉（几乎总是 OOM 或 docker stop 超时后被强杀）、143 是收到 SIGTERM 正常停机。看到 137 不要先怀疑代码，先 docker inspect 看 OOMKilled 字段。另外 exec 形式和 shell 形式的区别在于信号能否被转发：shell 形式会多一层 sh，SIGTERM 到不了 Java 进程，停机时只能等超时被强杀，优雅停机彻底失效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '退出码是最快的诊断线索：0 表示正常结束（对常驻服务通常意味着「它不该退出」）、1 是应用异常、137 是被 SIGKILL 杀掉（几乎总是 OOM 或 docker stop 超时后被强杀）、143 是收到 SIGTERM 正常停机。看到 137 不要先怀疑代码，先 docker inspect 看 OOMKilled 字段。另外 exec 形式和 shell 形式的区别在于信号能否被转发：shell 形式会多一层 sh，SIGTERM 到不了 Java 进程，停机时只能等超时被强杀，优雅停机彻底失效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '退出码与常见原因',
       '| 退出码 | 含义 | 常见原因 | 排查方向 |
| --- | --- | --- | --- |
| 0 | 正常结束 | 启动脚本跑完没保持前台 | 检查 CMD 是否前台运行 |
| 1 | 应用异常 | 启动报错、配置缺失、端口占用 | docker logs 看首屏堆栈 |
| 137 | SIGKILL | OOM、stop 超时强杀 | docker inspect 看 OOMKilled |
| 143 | SIGTERM | 正常停机流程 | 一般无需处理 |
| 126 | 无执行权限 | 脚本没 chmod +x | 检查文件权限 |
| 127 | 命令不存在 | 基础镜像里没有该命令 | 换镜像或补装 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '退出码与常见原因', body_md = '| 退出码 | 含义 | 常见原因 | 排查方向 |
| --- | --- | --- | --- |
| 0 | 正常结束 | 启动脚本跑完没保持前台 | 检查 CMD 是否前台运行 |
| 1 | 应用异常 | 启动报错、配置缺失、端口占用 | docker logs 看首屏堆栈 |
| 137 | SIGKILL | OOM、stop 超时强杀 | docker inspect 看 OOMKilled |
| 143 | SIGTERM | 正常停机流程 | 一般无需处理 |
| 126 | 无执行权限 | 脚本没 chmod +x | 检查文件权限 |
| 127 | 命令不存在 | 基础镜像里没有该命令 | 换镜像或补装 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '优雅停机要两边配合',
       '容器停机时先发 SIGTERM，默认等 10 秒后 SIGKILL。这个 10 秒常常不够：Spring Boot 要等在途请求跑完、连接池要关闭、消息要确认。两边都要调：应用侧 server.shutdown=graceful 加 spring.lifecycle.timeout-per-shutdown-phase，容器侧 stop_grace_period（或 docker stop -t 30）。只调一边，另一边照样被硬杀。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '优雅停机要两边配合', body_md = '容器停机时先发 SIGTERM，默认等 10 秒后 SIGKILL。这个 10 秒常常不够：Spring Boot 要等在途请求跑完、连接池要关闭、消息要确认。两边都要调：应用侧 server.shutdown=graceful 加 spring.lifecycle.timeout-per-shutdown-phase，容器侧 stop_grace_period（或 docker stop -t 30）。只调一边，另一边照样被硬杀。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-lifecycle') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Java 应用的镜像如果直接把 Maven、JDK、源码全塞进去，动辄 800MB 以上，其中真正运行需要的只有 JRE 和那个 jar。多阶段构建就是「在构建阶段装好一切，只把产物复制到运行阶段」，最终镜像通常能压到 200MB 以内。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Java 应用的镜像如果直接把 Maven、JDK、源码全塞进去，动辄 800MB 以上，其中真正运行需要的只有 JRE 和那个 jar。多阶段构建就是「在构建阶段装好一切，只把产物复制到运行阶段」，最终镜像通常能压到 200MB 以内。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'dockerfile', '两阶段：编译留下产物，运行只要 JRE',
       '# 第一阶段：编译，产物留在这一层，不进最终镜像
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /src
# 先拷依赖描述，装依赖，再拷源码——这一步决定了缓存是否有效
COPY pom.xml .
RUN mvn -B -ntp dependency:go-offline
COPY src ./src
RUN mvn -B -ntp package -DskipTests

# 第二阶段：运行，只带 JRE 和 jar
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN addgroup -S app && adduser -S app -G app
COPY --from=build /src/target/*.jar app.jar
USER app
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'dockerfile', title = '两阶段：编译留下产物，运行只要 JRE', body_md = '# 第一阶段：编译，产物留在这一层，不进最终镜像
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /src
# 先拷依赖描述，装依赖，再拷源码——这一步决定了缓存是否有效
COPY pom.xml .
RUN mvn -B -ntp dependency:go-offline
COPY src ./src
RUN mvn -B -ntp package -DskipTests

# 第二阶段：运行，只带 JRE 和 jar
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN addgroup -S app && adduser -S app -G app
COPY --from=build /src/target/*.jar app.jar
USER app
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'COPY --from=build 是关键：它从指定阶段（或外部镜像）复制文件，别的什么都不带。最终镜像里没有 Maven、没有源码、没有 .git，攻击面小了一大截。注意 USER app 要放在 COPY 之后并对目录有权限，否则应用写日志时会 Permission denied——这类问题在本地用 root 跑永远发现不了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'COPY --from=build 是关键：它从指定阶段（或外部镜像）复制文件，别的什么都不带。最终镜像里没有 Maven、没有源码、没有 .git，攻击面小了一大截。注意 USER app 要放在 COPY 之后并对目录有权限，否则应用写日志时会 Permission denied——这类问题在本地用 root 跑永远发现不了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '镜像瘦身的几个手段',
       '| 手段 | 效果 | 代价 |
| --- | --- | --- |
| 多阶段构建 | 去掉编译工具链，常见降 500MB+ | 构建稍复杂 |
| 换 alpine 或 distroless 基础镜像 | 基础层从 400MB 降到 50MB 以下 | alpine 用 musl，个别 native 库不兼容 |
| .dockerignore 排除 .git / target | 减少上下文传输与误拷 | 无 |
| 合并 RUN 并清理缓存 | 少一层、少几十 MB | 可读性略降 |
| jlink 裁剪 JDK 模块 | 再省 30~50MB | 需要分析模块依赖 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '镜像瘦身的几个手段', body_md = '| 手段 | 效果 | 代价 |
| --- | --- | --- |
| 多阶段构建 | 去掉编译工具链，常见降 500MB+ | 构建稍复杂 |
| 换 alpine 或 distroless 基础镜像 | 基础层从 400MB 降到 50MB 以下 | alpine 用 musl，个别 native 库不兼容 |
| .dockerignore 排除 .git / target | 减少上下文传输与误拷 | 无 |
| 合并 RUN 并清理缓存 | 少一层、少几十 MB | 可读性略降 |
| jlink 裁剪 JDK 模块 | 再省 30~50MB | 需要分析模块依赖 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'alpine 不是万能药',
       'alpine 用 musl libc，Netty 的 native transport、某些 JNI 库、glibc 编译的二进制都会出问题，典型症状是启动时报 UnsatisfiedLinkError 或 DNS 解析异常。如果遇到，退回 eclipse-temurin:17-jre（Debian 系）即可，别在 musl 上硬调。体积差异（约 70MB）远不如一次线上故障的代价大。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'alpine 不是万能药', body_md = 'alpine 用 musl libc，Netty 的 native transport、某些 JNI 库、glibc 编译的二进制都会出问题，典型症状是启动时报 UnsatisfiedLinkError 或 DNS 解析异常。如果遇到，退回 eclipse-temurin:17-jre（Debian 系）即可，别在 musl 上硬调。体积差异（约 70MB）远不如一次线上故障的代价大。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'dockerfile-multistage') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Docker 构建时逐条执行指令，每条产生一层，命中缓存就直接复用。缓存失效的规则只有一条：某条指令的输入变了，它和它之后所有层全部重建。所以 Dockerfile 里指令的顺序不是风格问题，直接决定每次构建是 20 秒还是 5 分钟。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Docker 构建时逐条执行指令，每条产生一层，命中缓存就直接复用。缓存失效的规则只有一条：某条指令的输入变了，它和它之后所有层全部重建。所以 Dockerfile 里指令的顺序不是风格问题，直接决定每次构建是 20 秒还是 5 分钟。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'dockerfile', '把变化慢的放前面',
       '# 好：依赖装一次，之后改代码只重建最后两层
COPY pom.xml .
RUN mvn -B -ntp dependency:go-offline
COPY src ./src
RUN mvn -B -ntp package -DskipTests

# 坏：任何源码改动都让 COPY 失效，依赖全部重下
COPY . .
RUN mvn -B -ntp package -DskipTests

# 构建时强制不用缓存（依赖升级排查时用）
# docker build --no-cache -t app:1.0 .

# 只用指定镜像作为缓存源（CI 里跨机器复用）
# docker build --cache-from app:latest -t app:1.0 .', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'dockerfile', title = '把变化慢的放前面', body_md = '# 好：依赖装一次，之后改代码只重建最后两层
COPY pom.xml .
RUN mvn -B -ntp dependency:go-offline
COPY src ./src
RUN mvn -B -ntp package -DskipTests

# 坏：任何源码改动都让 COPY 失效，依赖全部重下
COPY . .
RUN mvn -B -ntp package -DskipTests

# 构建时强制不用缓存（依赖升级排查时用）
# docker build --no-cache -t app:1.0 .

# 只用指定镜像作为缓存源（CI 里跨机器复用）
# docker build --cache-from app:latest -t app:1.0 .'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'COPY . . 之所以是万恶之源，是因为它把 .git、target、node_modules 全算进上下文，任何一个文件的修改时间或内容变化都会让这一层失效。正确顺序永远是：拷依赖描述文件 → 装依赖 → 拷源码 → 编译。另外 .dockerignore 要写上 .git、target、node_modules、*.log，既加快上下文传输，也避免把本地构建产物带进镜像。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'COPY . . 之所以是万恶之源，是因为它把 .git、target、node_modules 全算进上下文，任何一个文件的修改时间或内容变化都会让这一层失效。正确顺序永远是：拷依赖描述文件 → 装依赖 → 拷源码 → 编译。另外 .dockerignore 要写上 .git、target、node_modules、*.log，既加快上下文传输，也避免把本地构建产物带进镜像。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '缓存失效的常见触发点',
       '| 指令 | 失效条件 | 规避方式 |
| --- | --- | --- |
| COPY | 被拷文件内容变化 | 缩小拷贝范围、调整顺序 |
| RUN | 命令行字符串变化 | 命令写稳定，别拼时间戳 |
| ADD 远程 URL | 远端内容变化 | 用 COPY + 固定版本 |
| ARG | 构建参数值变化 | 别把版本号之外的变量传进来 |
| FROM | 基础镜像更新 | 固定 digest 或明确 tag |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '缓存失效的常见触发点', body_md = '| 指令 | 失效条件 | 规避方式 |
| --- | --- | --- |
| COPY | 被拷文件内容变化 | 缩小拷贝范围、调整顺序 |
| RUN | 命令行字符串变化 | 命令写稳定，别拼时间戳 |
| ADD 远程 URL | 远端内容变化 | 用 COPY + 固定版本 |
| ARG | 构建参数值变化 | 别把版本号之外的变量传进来 |
| FROM | 基础镜像更新 | 固定 digest 或明确 tag |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'CI 里缓存默认是不通的',
       '本地构建有缓存，CI 每次都是全新机器，默认从零开始。要真正复用，得把镜像层推到 registry 再用 --cache-from 拉回来，或者用 BuildKit 的 --cache-to type=registry。不做这一步，「多阶段构建让 CI 变快」的预期往往落空——省的是镜像体积，不是构建时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'CI 里缓存默认是不通的', body_md = '本地构建有缓存，CI 每次都是全新机器，默认从零开始。要真正复用，得把镜像层推到 registry 再用 --cache-from 拉回来，或者用 BuildKit 的 --cache-to type=registry。不做这一步，「多阶段构建让 CI 变快」的预期往往落空——省的是镜像体积，不是构建时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-layer-cache') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '镜像安全有三件事最值得做：不用 root 跑、基础镜像别用 latest、定期扫漏洞。前两件是写 Dockerfile 时就能定下来的，第三件要接进 CI。其中「不用 root」收益最大——容器逃逸的绝大部分利用链都要求进程有 root 权限。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '镜像安全有三件事最值得做：不用 root 跑、基础镜像别用 latest、定期扫漏洞。前两件是写 Dockerfile 时就能定下来的，第三件要接进 CI。其中「不用 root」收益最大——容器逃逸的绝大部分利用链都要求进程有 root 权限。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'dockerfile', '最小权限与非 root 运行',
       '# 明确固定版本，不用 latest
FROM eclipse-temurin:17.0.10_7-jre-jammy

# 建普通用户并切过去
RUN groupadd -r app && useradd -r -g app app
WORKDIR /app
COPY --chown=app:app target/app.jar app.jar
USER app

# 只读根文件系统（运行时用 --read-only 配合可写卷）
# docker run --read-only --tmpfs /tmp -p 8080:8080 app:1.0

# 扫漏洞：CI 里跑，退出码非 0 即失败
# trivy image --severity HIGH,CRITICAL --exit-code 1 app:1.0', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'dockerfile', title = '最小权限与非 root 运行', body_md = '# 明确固定版本，不用 latest
FROM eclipse-temurin:17.0.10_7-jre-jammy

# 建普通用户并切过去
RUN groupadd -r app && useradd -r -g app app
WORKDIR /app
COPY --chown=app:app target/app.jar app.jar
USER app

# 只读根文件系统（运行时用 --read-only 配合可写卷）
# docker run --read-only --tmpfs /tmp -p 8080:8080 app:1.0

# 扫漏洞：CI 里跑，退出码非 0 即失败
# trivy image --severity HIGH,CRITICAL --exit-code 1 app:1.0'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'COPY --chown 比先 COPY 再 RUN chown 好：后者会多产生一层，而且那一层里文件仍是 root 所有，只是被上层覆盖，体积也白增。固定基础镜像版本同理——latest 会在某天悄悄变成一个新版本，构建结果不可复现，出问题时连「换回昨天那版」都做不到。扫描工具建议用 Trivy 或 Grype，接在构建之后、推送之前。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'COPY --chown 比先 COPY 再 RUN chown 好：后者会多产生一层，而且那一层里文件仍是 root 所有，只是被上层覆盖，体积也白增。固定基础镜像版本同理——latest 会在某天悄悄变成一个新版本，构建结果不可复现，出问题时连「换回昨天那版」都做不到。扫描工具建议用 Trivy 或 Grype，接在构建之后、推送之前。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '镜像安全的检查项',
       '| 检查项 | 为什么重要 | 怎么落地 |
| --- | --- | --- |
| 非 root 运行 | 限制逃逸后的权限 | USER 指令 + --chown |
| 固定基础镜像版本 | 构建可复现 | 用明确 tag 或 digest |
| 无高危漏洞 | 已知 CVE 会被利用 | CI 里 trivy --exit-code |
| 不带密钥与 .git | 泄露风险 | .dockerignore + 构建期注入 |
| 最小安装 | 减少攻击面 | 多阶段 + distroless |
| 只读根文件系统 | 阻止落地恶意文件 | --read-only + tmpfs |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '镜像安全的检查项', body_md = '| 检查项 | 为什么重要 | 怎么落地 |
| --- | --- | --- |
| 非 root 运行 | 限制逃逸后的权限 | USER 指令 + --chown |
| 固定基础镜像版本 | 构建可复现 | 用明确 tag 或 digest |
| 无高危漏洞 | 已知 CVE 会被利用 | CI 里 trivy --exit-code |
| 不带密钥与 .git | 泄露风险 | .dockerignore + 构建期注入 |
| 最小安装 | 减少攻击面 | 多阶段 + distroless |
| 只读根文件系统 | 阻止落地恶意文件 | --read-only + tmpfs |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '扫描结果要能拦住合并',
       '只跑扫描不设阈值，等于没做：日志里一堆 CVE，没人看。正确做法是 --exit-code 1 配合 --severity HIGH,CRITICAL，让有高危漏洞的镜像构建失败、PR 变红。同时维护一份 .trivyignore，把「确认无法修复或不受影响」的条目连原因一起记下来，否则两周后大家就会习惯性忽略红色。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '扫描结果要能拦住合并', body_md = '只跑扫描不设阈值，等于没做：日志里一堆 CVE，没人看。正确做法是 --exit-code 1 配合 --severity HIGH,CRITICAL，让有高危漏洞的镜像构建失败、PR 变红。同时维护一份 .trivyignore，把「确认无法修复或不受影响」的条目连原因一起记下来，否则两周后大家就会习惯性忽略红色。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-size-security') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '容器可写层随容器删除而消失，任何需要留存的数据（数据库文件、上传目录、日志）都必须落到容器之外。Docker 提供两种方式：volume（由 Docker 管理的命名卷）和 bind mount（直接挂宿主机目录）。选错的典型后果是「数据库重启后数据没了」，或者「本地开发改了代码容器里不生效」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '容器可写层随容器删除而消失，任何需要留存的数据（数据库文件、上传目录、日志）都必须落到容器之外。Docker 提供两种方式：volume（由 Docker 管理的命名卷）和 bind mount（直接挂宿主机目录）。选错的典型后果是「数据库重启后数据没了」，或者「本地开发改了代码容器里不生效」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '两种挂载的实际写法',
       '# 命名卷：Docker 管理存储位置，适合数据库等持久数据
docker volume create pgdata
docker run -d --name pg \
  -v pgdata:/var/lib/postgresql/data \
  -e POSTGRES_PASSWORD=secret postgres:16

# 绑定挂载：直接用宿主机路径，适合开发时挂源码或配置
docker run -d --name api \
  -v "$(pwd)/config:/app/config:ro" \
  -p 8080:8080 demo-api:0.1.0

# 看卷实际存在哪、被谁用
docker volume inspect pgdata
docker volume ls', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '两种挂载的实际写法', body_md = '# 命名卷：Docker 管理存储位置，适合数据库等持久数据
docker volume create pgdata
docker run -d --name pg \
  -v pgdata:/var/lib/postgresql/data \
  -e POSTGRES_PASSWORD=secret postgres:16

# 绑定挂载：直接用宿主机路径，适合开发时挂源码或配置
docker run -d --name api \
  -v "$(pwd)/config:/app/config:ro" \
  -p 8080:8080 demo-api:0.1.0

# 看卷实际存在哪、被谁用
docker volume inspect pgdata
docker volume ls'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '命名卷的优势是不依赖宿主机路径，跨平台一致，备份用 docker run --rm -v pgdata:/data alpine tar 即可，而且不会被误删（docker rm -v 才会连带删卷）。绑定挂载的优势是所见即所得，改宿主机文件容器立刻看到。生产用卷，开发用绑定，这条经验基本不会错。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '命名卷的优势是不依赖宿主机路径，跨平台一致，备份用 docker run --rm -v pgdata:/data alpine tar 即可，而且不会被误删（docker rm -v 才会连带删卷）。绑定挂载的优势是所见即所得，改宿主机文件容器立刻看到。生产用卷，开发用绑定，这条经验基本不会错。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '卷与绑定挂载对比',
       '| 维度 | 命名卷 | 绑定挂载 |
| --- | --- | --- |
| 存储位置 | Docker 管理目录 | 你指定的宿主机路径 |
| 跨平台 | 一致 | 路径写法因系统而异 |
| 性能（macOS/Windows） | 较好 | 较慢，文件同步开销大 |
| 备份 | docker run 挂载后打包 | 直接拷目录 |
| 适用场景 | 数据库、上传文件 | 开发挂源码、挂配置 |
| 权限控制 | 继承镜像内用户 | 受宿主机 uid 影响 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '卷与绑定挂载对比', body_md = '| 维度 | 命名卷 | 绑定挂载 |
| --- | --- | --- |
| 存储位置 | Docker 管理目录 | 你指定的宿主机路径 |
| 跨平台 | 一致 | 路径写法因系统而异 |
| 性能（macOS/Windows） | 较好 | 较慢，文件同步开销大 |
| 备份 | docker run 挂载后打包 | 直接拷目录 |
| 适用场景 | 数据库、上传文件 | 开发挂源码、挂配置 |
| 权限控制 | 继承镜像内用户 | 受宿主机 uid 影响 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'Linux 上 uid 不匹配很常见',
       '镜像里用 uid 1000 的 app 用户，绑定的宿主机目录属于 uid 1001，写文件就 Permission denied。macOS 上因为文件系统虚拟化感知不到，一到 Linux 服务器就炸。解法：启动时用 --user "$(id -u):$(id -g)" 覆盖，或者在镜像里把 uid 对齐，别用 chmod 777 糊过去。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'Linux 上 uid 不匹配很常见', body_md = '镜像里用 uid 1000 的 app 用户，绑定的宿主机目录属于 uid 1001，写文件就 Permission denied。macOS 上因为文件系统虚拟化感知不到，一到 Linux 服务器就炸。解法：启动时用 --user "$(id -u):$(id -g)" 覆盖，或者在镜像里把 uid 对齐，别用 chmod 777 糊过去。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'volume-and-bind') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '默认情况下每个容器在 bridge 网络上，有自己的 IP，但容器之间不能靠名字互访——除非它们在同一个自定义网络上。自定义 bridge 网络自带内嵌 DNS，容器名就是主机名，这是 compose 里 api 能直接连 db 的原因。理解这一点，就不会写出「在代码里写死 172.17.0.3」这种一重启就失效的配置。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '默认情况下每个容器在 bridge 网络上，有自己的 IP，但容器之间不能靠名字互访——除非它们在同一个自定义网络上。自定义 bridge 网络自带内嵌 DNS，容器名就是主机名，这是 compose 里 api 能直接连 db 的原因。理解这一点，就不会写出「在代码里写死 172.17.0.3」这种一重启就失效的配置。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '建网络、连通、排查',
       '# 建一个自定义 bridge 网络
docker network create app-net

# 两个容器接入同一网络，可直接用容器名互访
docker run -d --name db --network app-net postgres:16
docker run -d --name api --network app-net -p 8080:8080 demo-api:0.1.0

# 从 api 里验证能通（镜像里要有 ping 或 nc）
docker exec api getent hosts db

# 看网络里有哪些容器
docker network inspect app-net --format ''{{range .Containers}}{{.Name}} {{end}}''

# host 模式：容器直接用宿主机网络栈，无端口映射
docker run --network host nginx', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '建网络、连通、排查', body_md = '# 建一个自定义 bridge 网络
docker network create app-net

# 两个容器接入同一网络，可直接用容器名互访
docker run -d --name db --network app-net postgres:16
docker run -d --name api --network app-net -p 8080:8080 demo-api:0.1.0

# 从 api 里验证能通（镜像里要有 ping 或 nc）
docker exec api getent hosts db

# 看网络里有哪些容器
docker network inspect app-net --format ''{{range .Containers}}{{.Name}} {{end}}''

# host 模式：容器直接用宿主机网络栈，无端口映射
docker run --network host nginx'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'host 模式省掉一次 NAT，性能略好，但端口直接占用宿主机，多实例会冲突，一般只用于对网络性能敏感或需要监听大量端口的场景。none 模式则完全断网，适合纯计算任务。排障顺序建议固定：先 getent hosts 看 DNS 通不通，再 nc -zv 看端口通不通，最后才看应用日志——大多数「连不上」是前两步的问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'host 模式省掉一次 NAT，性能略好，但端口直接占用宿主机，多实例会冲突，一般只用于对网络性能敏感或需要监听大量端口的场景。none 模式则完全断网，适合纯计算任务。排障顺序建议固定：先 getent hosts 看 DNS 通不通，再 nc -zv 看端口通不通，最后才看应用日志——大多数「连不上」是前两步的问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '五种网络模式',
       '| 模式 | 隔离性 | 典型用途 | 注意 |
| --- | --- | --- | --- |
| bridge（默认） | 中 | 单机多容器 | 默认网络无 DNS，需自定义网络 |
| host | 无 | 高性能、需真实客户端 IP | 端口冲突风险 |
| none | 完全 | 纯计算、安全敏感 | 无网络 |
| container:名 | 共享 | 边车共享网络栈 | 生命周期要绑定 |
| overlay | 跨主机 | Swarm 多机集群 | 需要 Swarm 环境 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '五种网络模式', body_md = '| 模式 | 隔离性 | 典型用途 | 注意 |
| --- | --- | --- | --- |
| bridge（默认） | 中 | 单机多容器 | 默认网络无 DNS，需自定义网络 |
| host | 无 | 高性能、需真实客户端 IP | 端口冲突风险 |
| none | 完全 | 纯计算、安全敏感 | 无网络 |
| container:名 | 共享 | 边车共享网络栈 | 生命周期要绑定 |
| overlay | 跨主机 | Swarm 多机集群 | 需要 Swarm 环境 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别用 --link，它已经过时',
       '--link 是 Docker 早期的容器互联方案，只能单向、不支持动态扩缩容，官方早已标记为遗留特性。现在统一用自定义网络：docker network create 之后 --network 接入，DNS 自动生效，容器扩到几个副本都能解析。看到老教程里的 --link，直接跳过。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别用 --link，它已经过时', body_md = '--link 是 Docker 早期的容器互联方案，只能单向、不支持动态扩缩容，官方早已标记为遗留特性。现在统一用自定义网络：docker network create 之后 --network 接入，DNS 自动生效，容器扩到几个副本都能解析。看到老教程里的 --link，直接跳过。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'docker-network') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '容器内的 DNS 解析链比虚拟机复杂：先看 /etc/hosts，再问 Docker 内嵌 DNS（127.0.0.11），最后转发到宿主机配置的上游。这条链上任何一环出问题，表现都是「偶尔解析失败」或「启动时连不上，过一会又好了」，排查起来非常费劲。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '容器内的 DNS 解析链比虚拟机复杂：先看 /etc/hosts，再问 Docker 内嵌 DNS（127.0.0.11），最后转发到宿主机配置的上游。这条链上任何一环出问题，表现都是「偶尔解析失败」或「启动时连不上，过一会又好了」，排查起来非常费劲。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '按顺序排查解析链',
       '# 1. 看容器里的 DNS 配置
docker exec api cat /etc/resolv.conf
# 正常应看到 nameserver 127.0.0.11

# 2. 测 Docker 内嵌 DNS 能否解析服务名
docker exec api getent hosts db

# 3. 测外部域名（判断上游转发是否正常）
docker exec api getent hosts registry.npmjs.org

# 4. 自定义上游 DNS（公司内网域名场景）
docker run -d --dns 10.0.0.2 --dns-search corp.local nginx

# 5. compose 里给服务起别名
# networks: { default: { aliases: [database] } }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '按顺序排查解析链', body_md = '# 1. 看容器里的 DNS 配置
docker exec api cat /etc/resolv.conf
# 正常应看到 nameserver 127.0.0.11

# 2. 测 Docker 内嵌 DNS 能否解析服务名
docker exec api getent hosts db

# 3. 测外部域名（判断上游转发是否正常）
docker exec api getent hosts registry.npmjs.org

# 4. 自定义上游 DNS（公司内网域名场景）
docker run -d --dns 10.0.0.2 --dns-search corp.local nginx

# 5. compose 里给服务起别名
# networks: { default: { aliases: [database] } }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '最常见的问题是「应用启动太快」：数据库容器还没起来，应用去解析 db 失败，直接退出。这不是 DNS 的问题，是启动顺序的问题，要靠 healthcheck + depends_on condition 解决（下一章讲）。第二常见的是自定义 --dns 把 127.0.0.11 顶掉了，导致服务名全解析不了——要加外部 DNS 时，用 --dns 追加即可，Docker 会自动把内嵌 DNS 放第一位。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '最常见的问题是「应用启动太快」：数据库容器还没起来，应用去解析 db 失败，直接退出。这不是 DNS 的问题，是启动顺序的问题，要靠 healthcheck + depends_on condition 解决（下一章讲）。第二常见的是自定义 --dns 把 127.0.0.11 顶掉了，导致服务名全解析不了——要加外部 DNS 时，用 --dns 追加即可，Docker 会自动把内嵌 DNS 放第一位。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'DNS 相关故障对照',
       '| 现象 | 可能原因 | 处理 |
| --- | --- | --- |
| 服务名解析不了 | 不在同一自定义网络 | 接入同一 network |
| 外部域名解析失败 | 上游 DNS 不可达 | 检查宿主机 resolv.conf |
| 启动时连不上，稍后正常 | 依赖未就绪 | healthcheck + depends_on |
| 解析到旧 IP | 容器重建但连接池缓存了地址 | 缩短 DNS 缓存 / 用连接池健康检查 |
| 内网域名解析不了 | 未配 --dns-search | 补 search 域 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'DNS 相关故障对照', body_md = '| 现象 | 可能原因 | 处理 |
| --- | --- | --- |
| 服务名解析不了 | 不在同一自定义网络 | 接入同一 network |
| 外部域名解析失败 | 上游 DNS 不可达 | 检查宿主机 resolv.conf |
| 启动时连不上，稍后正常 | 依赖未就绪 | healthcheck + depends_on |
| 解析到旧 IP | 容器重建但连接池缓存了地址 | 缩短 DNS 缓存 / 用连接池健康检查 |
| 内网域名解析不了 | 未配 --dns-search | 补 search 域 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'IP 是会变的，永远用名字',
       '容器重启后 IP 可能变，写死 IP 的配置迟早失效。连数据库、连缓存、连下游服务，一律用服务名。如果确实需要固定地址（比如白名单），用 --ip 配合自定义网络的 subnet，但要知道这等于放弃了调度灵活性。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'IP 是会变的，永远用名字', body_md = '容器重启后 IP 可能变，写死 IP 的配置迟早失效。连数据库、连缓存、连下游服务，一律用服务名。如果确实需要固定地址（比如白名单），用 --ip 配合自定义网络的 subnet，但要知道这等于放弃了调度灵活性。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-dns') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '一条 docker run 能跑一个容器，但一个服务通常要 API、数据库、缓存三个容器。Compose 用一份 YAML 把「有哪些服务、怎么连、谁先起」写清楚，一条命令拉起整套环境。它的定位是单机编排——本地开发和中小规模部署够用，跨机器集群才需要 Kubernetes。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '一条 docker run 能跑一个容器，但一个服务通常要 API、数据库、缓存三个容器。Compose 用一份 YAML 把「有哪些服务、怎么连、谁先起」写清楚，一条命令拉起整套环境。它的定位是单机编排——本地开发和中小规模部署够用，跨机器集群才需要 Kubernetes。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '一份能直接用的 compose 文件',
       'services:
  api:
    build: .
    image: demo-api:0.1.0
    ports:
      - "8080:8080"
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://db:5432/app
      SPRING_DATA_REDIS_HOST: cache
    depends_on:
      db:
        condition: service_healthy
      cache:
        condition: service_started
    healthcheck:
      test: ["CMD", "curl", "-fsS", "http://localhost:8080/actuator/health"]
      interval: 10s
      timeout: 3s
      retries: 5
      start_period: 30s

  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD: secret
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      retries: 10

  cache:
    image: redis:7-alpine

volumes:
  pgdata:', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '一份能直接用的 compose 文件', body_md = 'services:
  api:
    build: .
    image: demo-api:0.1.0
    ports:
      - "8080:8080"
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://db:5432/app
      SPRING_DATA_REDIS_HOST: cache
    depends_on:
      db:
        condition: service_healthy
      cache:
        condition: service_started
    healthcheck:
      test: ["CMD", "curl", "-fsS", "http://localhost:8080/actuator/health"]
      interval: 10s
      timeout: 3s
      retries: 5
      start_period: 30s

  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD: secret
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      retries: 10

  cache:
    image: redis:7-alpine

volumes:
  pgdata:'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'healthcheck 的五个参数各有分工：test 是探测命令，interval 是间隔，timeout 是单次超时，retries 是连续失败几次判为不健康，start_period 是启动宽限期——这段时间内失败不计入 retries。start_period 最容易被忽略，JVM 应用启动要 20~40 秒，不设它，前几次探测全失败，容器被标记 unhealthy，依赖它的服务启动不了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'healthcheck 的五个参数各有分工：test 是探测命令，interval 是间隔，timeout 是单次超时，retries 是连续失败几次判为不健康，start_period 是启动宽限期——这段时间内失败不计入 retries。start_period 最容易被忽略，JVM 应用启动要 20~40 秒，不设它，前几次探测全失败，容器被标记 unhealthy，依赖它的服务启动不了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'Compose 常用字段速查',
       '| 字段 | 作用 | 备注 |
| --- | --- | --- |
| build | 从 Dockerfile 构建 | 与 image 同写则构建后打这个 tag |
| ports | 端口映射 宿主:容器 | 只写容器端口则随机映射宿主端口 |
| environment | 环境变量 | 敏感值用 env_file 或 secrets |
| depends_on | 启动依赖 | 要配 condition 才有等待语义 |
| healthcheck | 健康探测 | start_period 对 JVM 必设 |
| restart | 重启策略 | 生产用 unless-stopped |
| deploy.resources | 资源限制 | Compose v2 已支持 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'Compose 常用字段速查', body_md = '| 字段 | 作用 | 备注 |
| --- | --- | --- |
| build | 从 Dockerfile 构建 | 与 image 同写则构建后打这个 tag |
| ports | 端口映射 宿主:容器 | 只写容器端口则随机映射宿主端口 |
| environment | 环境变量 | 敏感值用 env_file 或 secrets |
| depends_on | 启动依赖 | 要配 condition 才有等待语义 |
| healthcheck | 健康探测 | start_period 对 JVM 必设 |
| restart | 重启策略 | 生产用 unless-stopped |
| deploy.resources | 资源限制 | Compose v2 已支持 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'depends_on 不等于依赖就绪',
       '默认的 depends_on 只保证「启动顺序」，不保证「服务能用」。数据库进程起来了但还没接受连接，应用照样连不上。要真正等待，必须写 condition: service_healthy 并给对方配 healthcheck。如果对端镜像里没有 curl，用 CMD-SHELL 加一个 nc 或 wget 探测，别为了探测去装一堆工具。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'depends_on 不等于依赖就绪', body_md = '默认的 depends_on 只保证「启动顺序」，不保证「服务能用」。数据库进程起来了但还没接受连接，应用照样连不上。要真正等待，必须写 condition: service_healthy 并给对方配 healthcheck。如果对端镜像里没有 curl，用 CMD-SHELL 加一个 nc 或 wget 探测，别为了探测去装一堆工具。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-healthcheck') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '启动顺序问题在本地开发时最容易被忽略：机器快、服务少，偶尔撞上一次「启动时连不上」重启一下就好了。一到 CI 或部署环境，机器慢、并发高，这个问题就变成稳定复现的失败。正确的做法不是加重试，而是把依赖关系显式声明出来。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '启动顺序问题在本地开发时最容易被忽略：机器快、服务少，偶尔撞上一次「启动时连不上」重启一下就好了。一到 CI 或部署环境，机器慢、并发高，这个问题就变成稳定复现的失败。正确的做法不是加重试，而是把依赖关系显式声明出来。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '三种处理依赖的方式',
       '# 方式一：等待健康（最推荐）
depends_on:
  db:
    condition: service_healthy

# 方式二：等待一次性任务跑完（迁移、初始化）
  migrate:
    condition: service_completed_successfully

# 方式三：应用侧容错（兜底，不是替代）
# spring.datasource.hikari.initialization-fail-timeout=60000
# 让连接池在启动时最多等 60 秒，而不是立刻失败

# 一次性任务本身
  migrate:
    image: demo-api:0.1.0
    command: ["java", "-cp", "/app/app.jar", "org.flywaydb.commandline.Main", "migrate"]
    depends_on:
      db:
        condition: service_healthy', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '三种处理依赖的方式', body_md = '# 方式一：等待健康（最推荐）
depends_on:
  db:
    condition: service_healthy

# 方式二：等待一次性任务跑完（迁移、初始化）
  migrate:
    condition: service_completed_successfully

# 方式三：应用侧容错（兜底，不是替代）
# spring.datasource.hikari.initialization-fail-timeout=60000
# 让连接池在启动时最多等 60 秒，而不是立刻失败

# 一次性任务本身
  migrate:
    image: demo-api:0.1.0
    command: ["java", "-cp", "/app/app.jar", "org.flywaydb.commandline.Main", "migrate"]
    depends_on:
      db:
        condition: service_healthy'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'service_completed_successfully 是给迁移任务用的：Flyway 跑完退出码 0，主服务才开始启动。这比「在应用启动时自动迁移」更可控——迁移失败时主服务根本不会起来，而不是起来一半。应用侧的重试和等待是兜底，不能替代声明式依赖：它能救一次偶发，救不了架构上的顺序错误。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'service_completed_successfully 是给迁移任务用的：Flyway 跑完退出码 0，主服务才开始启动。这比「在应用启动时自动迁移」更可控——迁移失败时主服务根本不会起来，而不是起来一半。应用侧的重试和等待是兜底，不能替代声明式依赖：它能救一次偶发，救不了架构上的顺序错误。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三种 condition 的语义',
       '| condition | 何时放行 | 适用 |
| --- | --- | --- |
| service_started | 容器进程已启动 | 无健康检查的轻量服务 |
| service_healthy | healthcheck 通过 | 数据库、缓存、下游 API |
| service_completed_successfully | 退出码为 0 | 迁移、初始化脚本 |
| 不写 condition | 仅按启动顺序 | 不推荐用于有依赖的服务 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种 condition 的语义', body_md = '| condition | 何时放行 | 适用 |
| --- | --- | --- |
| service_started | 容器进程已启动 | 无健康检查的轻量服务 |
| service_healthy | healthcheck 通过 | 数据库、缓存、下游 API |
| service_completed_successfully | 退出码为 0 | 迁移、初始化脚本 |
| 不写 condition | 仅按启动顺序 | 不推荐用于有依赖的服务 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别用 sleep 兜底',
       'entrypoint 里写 sleep 10 再启动，是最常见的错误做法：机器快时白等 10 秒，机器慢时 10 秒不够照样挂。它把不确定性从「偶发失败」换成了「必然变慢」，问题只是被掩盖。正确姿势是探测目标端口或健康端点，探到就继续，探不到就在超时后失败并打印原因。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别用 sleep 兜底', body_md = 'entrypoint 里写 sleep 10 再启动，是最常见的错误做法：机器快时白等 10 秒，机器慢时 10 秒不够照样挂。它把不确定性从「偶发失败」换成了「必然变慢」，问题只是被掩盖。正确姿势是探测目标端口或健康端点，探到就继续，探不到就在超时后失败并打印原因。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-depends') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '同一份镜像要跑在开发、测试、生产三套环境，差异只能在启动时注入，不能打进镜像。这是 12-Factor 里的「配置与代码分离」。Compose 提供了三层：.env 文件做变量替换、environment 直接写值、env_file 引入整份文件。用对了，一份 compose 文件能覆盖所有环境。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '同一份镜像要跑在开发、测试、生产三套环境，差异只能在启动时注入，不能打进镜像。这是 12-Factor 里的「配置与代码分离」。Compose 提供了三层：.env 文件做变量替换、environment 直接写值、env_file 引入整份文件。用对了，一份 compose 文件能覆盖所有环境。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '一份文件覆盖多环境',
       '# compose.yaml（基础），用表达式做变量替换
services:
  api:
    image: demo-api:${TAG:-latest}
    environment:
      SPRING_PROFILES_ACTIVE: ${PROFILE:-dev}
    env_file:
      - .env.${PROFILE:-dev}

# 冒号加横线是默认值语法：变量没设时用后面的值
# 启动时指定环境
# PROFILE=prod TAG=1.2.0 docker compose up -d

# .env.prod 内容（不要提交到仓库）
# SPRING_DATASOURCE_URL=jdbc:postgresql://db:5432/app
# SPRING_DATASOURCE_PASSWORD=xxx

# 用 override 文件叠加差异（compose 会自动合并）
# docker compose -f compose.yaml -f compose.prod.yaml up -d', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '一份文件覆盖多环境', body_md = '# compose.yaml（基础），用表达式做变量替换
services:
  api:
    image: demo-api:${TAG:-latest}
    environment:
      SPRING_PROFILES_ACTIVE: ${PROFILE:-dev}
    env_file:
      - .env.${PROFILE:-dev}

# 冒号加横线是默认值语法：变量没设时用后面的值
# 启动时指定环境
# PROFILE=prod TAG=1.2.0 docker compose up -d

# .env.prod 内容（不要提交到仓库）
# SPRING_DATASOURCE_URL=jdbc:postgresql://db:5432/app
# SPRING_DATASOURCE_PASSWORD=xxx

# 用 override 文件叠加差异（compose 会自动合并）
# docker compose -f compose.yaml -f compose.prod.yaml up -d'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '注意 environment 的优先级高于 env_file，两者同时存在时 environment 生效——所以别在两处写同一个变量，排障时会怀疑人生。另外 .env 是给 compose 自己做变量替换用的，env_file 是注入给容器进程的，这两个不是一回事：前者在宿主机解析，后者在容器内生效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '注意 environment 的优先级高于 env_file，两者同时存在时 environment 生效——所以别在两处写同一个变量，排障时会怀疑人生。另外 .env 是给 compose 自己做变量替换用的，env_file 是注入给容器进程的，这两个不是一回事：前者在宿主机解析，后者在容器内生效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '配置来源与优先级',
       '| 来源 | 解析位置 | 优先级 | 用途 |
| --- | --- | --- | --- |
| docker compose run -e | 命令行 | 最高 | 临时覆盖 |
| environment | compose 文件 | 高 | 明确的关键配置 |
| env_file | 独立文件 | 中 | 成套配置、按环境分文件 |
| .env | compose 解析期 | 仅做替换 | 镜像 tag、profile 名 |
| 镜像内默认值 | 镜像 | 最低 | 兜底 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '配置来源与优先级', body_md = '| 来源 | 解析位置 | 优先级 | 用途 |
| --- | --- | --- | --- |
| docker compose run -e | 命令行 | 最高 | 临时覆盖 |
| environment | compose 文件 | 高 | 明确的关键配置 |
| env_file | 独立文件 | 中 | 成套配置、按环境分文件 |
| .env | compose 解析期 | 仅做替换 | 镜像 tag、profile 名 |
| 镜像内默认值 | 镜像 | 最低 | 兜底 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '.env 千万别提交',
       '.env 和 .env.prod 里全是密码，必须进 .gitignore。仓库里只放 .env.example，写清楚有哪些键、格式是什么、不给真实值。如果已经提交过，改密码并清理历史——只删文件不够，git 历史里还在。生产环境更推荐用 secrets 而不是环境变量，原因见下一节。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '.env 千万别提交', body_md = '.env 和 .env.prod 里全是密码，必须进 .gitignore。仓库里只放 .env.example，写清楚有哪些键、格式是什么、不给真实值。如果已经提交过，改密码并清理历史——只删文件不够，git 历史里还在。生产环境更推荐用 secrets 而不是环境变量，原因见下一节。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'compose-env-config') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「配置」和「密钥」要分开对待。普通配置（端口、日志级别、超时）放环境变量没问题；密钥（数据库密码、API key、证书私钥）放环境变量有三个隐患：会出现在 docker inspect 里、会被子进程继承、会被日志框架顺手打出来。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「配置」和「密钥」要分开对待。普通配置（端口、日志级别、超时）放环境变量没问题；密钥（数据库密码、API key、证书私钥）放环境变量有三个隐患：会出现在 docker inspect 里、会被子进程继承、会被日志框架顺手打出来。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '三种注入方式的差别',
       '# 方式一：环境变量——docker inspect 就能看到明文
docker run -e DB_PASSWORD=secret demo-api:1.0
docker inspect demo --format ''{{.Config.Env}}''

# 方式二：文件挂载，应用读文件
docker run -v /run/secrets/db_pass:/run/secrets/db_pass:ro demo-api:1.0

# 方式三：Compose secrets（v2 支持文件来源）
# secrets:
#   db_password:
#     file: ./secrets/db_password.txt
# services:
#   api:
#     secrets: [db_password]
# 容器内出现在 /run/secrets/db_password

# 用完即弃：只在构建期用，不留在镜像层
# RUN --mount=type=secret,id=mvn_token mvn ...', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '三种注入方式的差别', body_md = '# 方式一：环境变量——docker inspect 就能看到明文
docker run -e DB_PASSWORD=secret demo-api:1.0
docker inspect demo --format ''{{.Config.Env}}''

# 方式二：文件挂载，应用读文件
docker run -v /run/secrets/db_pass:/run/secrets/db_pass:ro demo-api:1.0

# 方式三：Compose secrets（v2 支持文件来源）
# secrets:
#   db_password:
#     file: ./secrets/db_password.txt
# services:
#   api:
#     secrets: [db_password]
# 容器内出现在 /run/secrets/db_password

# 用完即弃：只在构建期用，不留在镜像层
# RUN --mount=type=secret,id=mvn_token mvn ...'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '环境变量的核心问题是「它属于进程环境，谁都看得到」：docker inspect、/proc/1/environ、崩溃时打印的环境快照、甚至某些 APM 探针，都可能把它带出去。文件挂载则只在应用主动读的时候才暴露，权限可以收到 0400，泄露面小得多。Spring Boot 支持 spring.config.import=optional:file:/run/secrets/，可以直接把密钥文件当配置源。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '环境变量的核心问题是「它属于进程环境，谁都看得到」：docker inspect、/proc/1/environ、崩溃时打印的环境快照、甚至某些 APM 探针，都可能把它带出去。文件挂载则只在应用主动读的时候才暴露，权限可以收到 0400，泄露面小得多。Spring Boot 支持 spring.config.import=optional:file:/run/secrets/，可以直接把密钥文件当配置源。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '密钥注入方式对比',
       '| 方式 | 泄露面 | 轮换成本 | 适用 |
| --- | --- | --- | --- |
| 环境变量 | 大（inspect/进程环境） | 重启容器 | 低敏感配置 |
| 挂载文件 | 小 | 更新文件 + 重启 | 生产推荐的起步方案 |
| Compose secrets | 小 | 同上 | 单机编排 |
| 外部密钥管理 | 最小 | 自动 | Vault、KMS、云厂商 Secrets Manager |
| 构建期 secret | 无（不进层） | 重新构建 | 拉私有依赖的 token |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '密钥注入方式对比', body_md = '| 方式 | 泄露面 | 轮换成本 | 适用 |
| --- | --- | --- | --- |
| 环境变量 | 大（inspect/进程环境） | 重启容器 | 低敏感配置 |
| 挂载文件 | 小 | 更新文件 + 重启 | 生产推荐的起步方案 |
| Compose secrets | 小 | 同上 | 单机编排 |
| 外部密钥管理 | 最小 | 自动 | Vault、KMS、云厂商 Secrets Manager |
| 构建期 secret | 无（不进层） | 重新构建 | 拉私有依赖的 token |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '构建期密钥绝不能写在 RUN 里',
       'RUN git clone https://token@github.com/... 会把 token 永久写进镜像层，docker history 就能翻出来，删了下一条指令也没用——层还在。正确做法是 RUN --mount=type=secret，挂载的密钥只在这次 RUN 内可见，不写入任何层。BuildKit 默认开启，直接用就行。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '构建期密钥绝不能写在 RUN 里', body_md = 'RUN git clone https://token@github.com/... 会把 token 永久写进镜像层，docker history 就能翻出来，删了下一条指令也没用——层还在。正确做法是 RUN --mount=type=secret，挂载的密钥只在这次 RUN 内可见，不写入任何层。BuildKit 默认开启，直接用就行。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'config-env-secret') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '密钥管理的难点不是「怎么存」，而是「怎么换」。一个从没轮换过的密钥，等于没有管理：离职的人手里可能还有、日志里可能已经泄露过、合规审计也过不了。设计时要假设密钥一定会泄露，问自己「多久能换完、换的时候要不要停服」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '密钥管理的难点不是「怎么存」，而是「怎么换」。一个从没轮换过的密钥，等于没有管理：离职的人手里可能还有、日志里可能已经泄露过、合规审计也过不了。设计时要假设密钥一定会泄露，问自己「多久能换完、换的时候要不要停服」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '可轮换的密钥设计',
       '# 关键点一：应用支持从文件读，且能热加载
# management.endpoint.refresh.enabled=true
# 改文件后 POST /actuator/refresh 即生效，不用重启

# 关键点二：双密钥并行期，新旧都能验
# jwt:
#   active-kid: k2
#   keys:
#     k1: <old>
#     k2: <new>
# 先加新密钥、切签发、等旧 token 过期，最后才删旧密钥

# 关键点三：数据库账号分权，应用账号不给 DDL
# CREATE USER app_rw WITH PASSWORD ...;
# GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO app_rw;

# 关键点四：定期检查谁在用老密钥
# Vault: vault token lookup / 审计日志按 accessor 查', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '可轮换的密钥设计', body_md = '# 关键点一：应用支持从文件读，且能热加载
# management.endpoint.refresh.enabled=true
# 改文件后 POST /actuator/refresh 即生效，不用重启

# 关键点二：双密钥并行期，新旧都能验
# jwt:
#   active-kid: k2
#   keys:
#     k1: <old>
#     k2: <new>
# 先加新密钥、切签发、等旧 token 过期，最后才删旧密钥

# 关键点三：数据库账号分权，应用账号不给 DDL
# CREATE USER app_rw WITH PASSWORD ...;
# GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO app_rw;

# 关键点四：定期检查谁在用老密钥
# Vault: vault token lookup / 审计日志按 accessor 查'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '轮换的顺序很重要：先让新密钥生效（新旧并存），再切流量，最后才下掉旧密钥。反过来做一定会有一段时间全部失败。JWT 这类带有效期的凭证尤其要注意，旧密钥必须保留到「用旧密钥签发的 token 全部过期」之后才能删，否则用户会被集体踢下线。数据库账号则应该拆成应用账号和迁移账号两个，应用账号永远不给 DDL 权限。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '轮换的顺序很重要：先让新密钥生效（新旧并存），再切流量，最后才下掉旧密钥。反过来做一定会有一段时间全部失败。JWT 这类带有效期的凭证尤其要注意，旧密钥必须保留到「用旧密钥签发的 token 全部过期」之后才能删，否则用户会被集体踢下线。数据库账号则应该拆成应用账号和迁移账号两个，应用账号永远不给 DDL 权限。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '密钥治理清单',
       '| 项目 | 做法 | 检查频率 |
| --- | --- | --- |
| 存储 | 密钥管理服务，不进仓库 | 持续 |
| 权限 | 最小权限，按服务分账号 | 每季度 |
| 轮换 | 定期 + 泄露时立即 | 90 天 |
| 审计 | 记录谁在何时读取 | 持续 |
| 备份 | 加密备份，离线保存 | 变更时 |
| 撤销 | 有明确的下线流程 | 人员变动时 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '密钥治理清单', body_md = '| 项目 | 做法 | 检查频率 |
| --- | --- | --- |
| 存储 | 密钥管理服务，不进仓库 | 持续 |
| 权限 | 最小权限，按服务分账号 | 每季度 |
| 轮换 | 定期 + 泄露时立即 | 90 天 |
| 审计 | 记录谁在何时读取 | 持续 |
| 备份 | 加密备份，离线保存 | 变更时 |
| 撤销 | 有明确的下线流程 | 人员变动时 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '泄露后的第一件事是换，不是查',
       '发现密钥泄露，先轮换再调查：调查可能要几小时，这段时间攻击者一直在用。换完再通过审计日志回溯影响范围。另外要顺手检查一遍「这个密钥还能访问什么」——很多时候一个数据库密码同时是备份脚本、监控采集、BI 报表在用的，只换应用侧等于没换。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '泄露后的第一件事是换，不是查', body_md = '发现密钥泄露，先轮换再调查：调查可能要几小时，这段时间攻击者一直在用。换完再通过审计日志回溯影响范围。另外要顺手检查一遍「这个密钥还能访问什么」——很多时候一个数据库密码同时是备份脚本、监控采集、BI 报表在用的，只换应用侧等于没换。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'secret-management') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '镜像要跑到别的机器上，必须经过仓库（registry）中转：build 之后 push，目标机器 pull。公共镜像用 Docker Hub，企业内部一般自建 Harbor 或用云厂商的镜像服务。这条链路上最常见的三个问题是：没登录、拉不到（私有仓库权限）、拉得慢（网络与缓存）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '镜像要跑到别的机器上，必须经过仓库（registry）中转：build 之后 push，目标机器 pull。公共镜像用 Docker Hub，企业内部一般自建 Harbor 或用云厂商的镜像服务。这条链路上最常见的三个问题是：没登录、拉不到（私有仓库权限）、拉得慢（网络与缓存）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '打标、登录、推送、拉取',
       '# 登录（密码建议用 access token 而不是账号密码）
docker login registry.example.com -u ci-bot

# 打标：仓库地址/项目/镜像:版本
docker tag demo-api:0.1.0 registry.example.com/team/demo-api:0.1.0

# 推送
docker push registry.example.com/team/demo-api:0.1.0

# 目标机器拉取
docker pull registry.example.com/team/demo-api:0.1.0

# 内网 HTTPS 自签证书时，把 CA 放到这个目录
# /etc/docker/certs.d/registry.example.com/ca.crt

# 清理本地不再使用的镜像
docker image prune -a --filter "until=168h"', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '打标、登录、推送、拉取', body_md = '# 登录（密码建议用 access token 而不是账号密码）
docker login registry.example.com -u ci-bot

# 打标：仓库地址/项目/镜像:版本
docker tag demo-api:0.1.0 registry.example.com/team/demo-api:0.1.0

# 推送
docker push registry.example.com/team/demo-api:0.1.0

# 目标机器拉取
docker pull registry.example.com/team/demo-api:0.1.0

# 内网 HTTPS 自签证书时，把 CA 放到这个目录
# /etc/docker/certs.d/registry.example.com/ca.crt

# 清理本地不再使用的镜像
docker image prune -a --filter "until=168h"'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '镜像名必须带仓库地址，否则默认推 Docker Hub，很容易把内部镜像误推到公网（或者反过来，推失败还以为是网络问题）。这里还有一个容易忽略的点：docker tag 是给同一个镜像 ID 起别名，不复制数据，所以本地看到两个 tag 指向同一 ID 是正常的。自建仓库一定要配 HTTPS，Docker 默认拒绝往非 HTTPS 仓库推送，除非在 daemon.json 里显式加 insecure-registries。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '镜像名必须带仓库地址，否则默认推 Docker Hub，很容易把内部镜像误推到公网（或者反过来，推失败还以为是网络问题）。这里还有一个容易忽略的点：docker tag 是给同一个镜像 ID 起别名，不复制数据，所以本地看到两个 tag 指向同一 ID 是正常的。自建仓库一定要配 HTTPS，Docker 默认拒绝往非 HTTPS 仓库推送，除非在 daemon.json 里显式加 insecure-registries。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '仓库相关的常见故障',
       '| 现象 | 原因 | 处理 |
| --- | --- | --- |
| denied: requested access | 未登录或无推送权限 | docker login + 检查项目权限 |
| http: server gave HTTP response | 仓库是 HTTP | 配 HTTPS 或加 insecure-registries |
| x509: certificate signed by unknown authority | 自签证书未信任 | 放 CA 到 certs.d 目录 |
| 拉取极慢 | 跨境网络 | 用内网镜像加速或同步 |
| manifest unknown | tag 不存在或架构不匹配 | 确认 tag 与 --platform |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '仓库相关的常见故障', body_md = '| 现象 | 原因 | 处理 |
| --- | --- | --- |
| denied: requested access | 未登录或无推送权限 | docker login + 检查项目权限 |
| http: server gave HTTP response | 仓库是 HTTP | 配 HTTPS 或加 insecure-registries |
| x509: certificate signed by unknown authority | 自签证书未信任 | 放 CA 到 certs.d 目录 |
| 拉取极慢 | 跨境网络 | 用内网镜像加速或同步 |
| manifest unknown | tag 不存在或架构不匹配 | 确认 tag 与 --platform |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'Apple Silicon 上构建的镜像在服务器跑不了',
       'M 系列芯片默认构建 arm64 镜像，推到 x86 服务器上会报 exec format error。要构建多架构镜像：docker buildx build --platform linux/amd64,linux/arm64 --push。只写 --platform linux/amd64 也能用，但本地跑不起来（除非开模拟）。CI 里如果 runner 是 amd64，这个问题不会出现，本地构建再推才会踩。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'Apple Silicon 上构建的镜像在服务器跑不了', body_md = 'M 系列芯片默认构建 arm64 镜像，推到 x86 服务器上会报 exec format error。要构建多架构镜像：docker buildx build --platform linux/amd64,linux/arm64 --push。只写 --platform linux/amd64 也能用，但本地跑不起来（除非开模拟）。CI 里如果 runner 是 amd64，这个问题不会出现，本地构建再推才会踩。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'registry-push-pull') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '标签是镜像的版本号，也是回滚的依据。用 latest 意味着「我永远不知道线上跑的是哪一版」，出问题时连「回到上一个好版本」都做不到——因为 latest 已经被覆盖了。可靠的策略是：每次构建产出一个不可变的标签，latest 只作为「最新版」的指针存在。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '标签是镜像的版本号，也是回滚的依据。用 latest 意味着「我永远不知道线上跑的是哪一版」，出问题时连「回到上一个好版本」都做不到——因为 latest 已经被覆盖了。可靠的策略是：每次构建产出一个不可变的标签，latest 只作为「最新版」的指针存在。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '一套可回滚的标签方案',
       '# 提交短哈希：唯一、可追溯到代码
SHA=$(git rev-parse --short HEAD)
docker build -t registry.example.com/team/demo-api:$SHA .

# 语义版本：人可读、对客户有意义
docker tag registry.example.com/team/demo-api:$SHA \
           registry.example.com/team/demo-api:1.4.2

# 环境指针：部署时用这个，回滚就是改指针
docker tag registry.example.com/team/demo-api:$SHA \
           registry.example.com/team/demo-api:prod

# 推送全部标签
docker push --all-tags registry.example.com/team/demo-api

# 回滚：把 prod 指回上一个 SHA
docker tag registry.example.com/team/demo-api:9f3c1ab \
           registry.example.com/team/demo-api:prod
docker push registry.example.com/team/demo-api:prod', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '一套可回滚的标签方案', body_md = '# 提交短哈希：唯一、可追溯到代码
SHA=$(git rev-parse --short HEAD)
docker build -t registry.example.com/team/demo-api:$SHA .

# 语义版本：人可读、对客户有意义
docker tag registry.example.com/team/demo-api:$SHA \
           registry.example.com/team/demo-api:1.4.2

# 环境指针：部署时用这个，回滚就是改指针
docker tag registry.example.com/team/demo-api:$SHA \
           registry.example.com/team/demo-api:prod

# 推送全部标签
docker push --all-tags registry.example.com/team/demo-api

# 回滚：把 prod 指回上一个 SHA
docker tag registry.example.com/team/demo-api:9f3c1ab \
           registry.example.com/team/demo-api:prod
docker push registry.example.com/team/demo-api:prod'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '三种标签各有分工：SHA 保证唯一性和可追溯（能从镜像反查到代码），语义版本给人看（发布说明里写 1.4.2），环境指针给部署用（k8s 或 compose 里只引用 prod，切换环境版本就是重打这个标签）。注意环境指针是可变标签，它会被覆盖——这正是它的用途，但也意味着不能用它做审计，审计要记 SHA。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '三种标签各有分工：SHA 保证唯一性和可追溯（能从镜像反查到代码），语义版本给人看（发布说明里写 1.4.2），环境指针给部署用（k8s 或 compose 里只引用 prod，切换环境版本就是重打这个标签）。注意环境指针是可变标签，它会被覆盖——这正是它的用途，但也意味着不能用它做审计，审计要记 SHA。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '标签策略对比',
       '| 标签形式 | 唯一性 | 可读性 | 用途 |
| --- | --- | --- | --- |
| latest | 无 | 无 | 仅本地试验，生产禁用 |
| git SHA | 强 | 低 | 追溯、审计、精确回滚 |
| 语义版本 1.4.2 | 强 | 高 | 发布、对外说明 |
| 环境指针 prod | 弱（可变） | 高 | 部署引用 |
| 日期 20261201 | 弱 | 中 | 定时构建的兜底 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '标签策略对比', body_md = '| 标签形式 | 唯一性 | 可读性 | 用途 |
| --- | --- | --- | --- |
| latest | 无 | 无 | 仅本地试验，生产禁用 |
| git SHA | 强 | 低 | 追溯、审计、精确回滚 |
| 语义版本 1.4.2 | 强 | 高 | 发布、对外说明 |
| 环境指针 prod | 弱（可变） | 高 | 部署引用 |
| 日期 20261201 | 弱 | 中 | 定时构建的兜底 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别在同一台机器上反复覆盖 tag',
       '本地覆盖同名 tag 后，旧镜像会变成 dangling（none:none），既占空间又容易误删。清理用 docker image prune，不要用 docker rmi 硬删——如果有容器还在用旧镜像，rmi 会失败；容器停了但没删，镜像就一直占着。CI 机器上更要定期清，磁盘满经常是这个原因。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在同一台机器上反复覆盖 tag', body_md = '本地覆盖同名 tag 后，旧镜像会变成 dangling（none:none），既占空间又容易误删。清理用 docker image prune，不要用 docker rmi 硬删——如果有容器还在用旧镜像，rmi 会失败；容器停了但没删，镜像就一直占着。CI 机器上更要定期清，磁盘满经常是这个原因。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'image-tag-version') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '容器的日志约定是「打到标准输出和标准错误」，由 Docker 收集。在容器里写 /var/log/app.log 是最常见的错误：文件留在可写层里，容器一删就没了，docker logs 也永远看不到——排障时第一反应是「日志是空的」，其实日志在另一个地方。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '容器的日志约定是「打到标准输出和标准错误」，由 Docker 收集。在容器里写 /var/log/app.log 是最常见的错误：文件留在可写层里，容器一删就没了，docker logs 也永远看不到——排障时第一反应是「日志是空的」，其实日志在另一个地方。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '看日志与配置日志驱动',
       '# 看最近 100 行并持续跟随
docker logs -f --tail 100 demo-api

# 带时间戳（容器内没打时间时用）
docker logs -t --since 10m demo-api

# 默认 json-file 驱动会无限增长，必须限制
# /etc/docker/daemon.json
# {
#   "log-driver": "json-file",
#   "log-opts": { "max-size": "50m", "max-file": "3" }
# }

# 单个容器覆盖（compose 里同样可用）
docker run --log-opt max-size=50m --log-opt max-file=3 demo-api:1.0

# 日志直接转发到集中式收集
docker run --log-driver=fluentd --log-opt fluentd-address=localhost:24224 nginx', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '看日志与配置日志驱动', body_md = '# 看最近 100 行并持续跟随
docker logs -f --tail 100 demo-api

# 带时间戳（容器内没打时间时用）
docker logs -t --since 10m demo-api

# 默认 json-file 驱动会无限增长，必须限制
# /etc/docker/daemon.json
# {
#   "log-driver": "json-file",
#   "log-opts": { "max-size": "50m", "max-file": "3" }
# }

# 单个容器覆盖（compose 里同样可用）
docker run --log-opt max-size=50m --log-opt max-file=3 demo-api:1.0

# 日志直接转发到集中式收集
docker run --log-driver=fluentd --log-opt fluentd-address=localhost:24224 nginx'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'json-file 驱动默认不轮转，一个话痨服务几天就能把磁盘写满，而磁盘满的表现往往是「所有容器突然一起挂」，很难联想到日志。生产环境要么配 max-size 轮转，要么直接换 fluentd / loki 这类驱动转发出去。应用侧则应该把日志写成结构化 JSON 到 stdout，时间、级别、traceId 都在字段里，收集端不用再写正则去解析。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'json-file 驱动默认不轮转，一个话痨服务几天就能把磁盘写满，而磁盘满的表现往往是「所有容器突然一起挂」，很难联想到日志。生产环境要么配 max-size 轮转，要么直接换 fluentd / loki 这类驱动转发出去。应用侧则应该把日志写成结构化 JSON 到 stdout，时间、级别、traceId 都在字段里，收集端不用再写正则去解析。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '日志驱动选择',
       '| 驱动 | 存储位置 | 适用 | 注意 |
| --- | --- | --- | --- |
| json-file | 宿主机文件 | 单机、本地开发 | 必须配 max-size |
| local | 宿主机（压缩） | 单机省空间 | 不支持 docker logs 的部分功能 |
| fluentd / loki | 外部系统 | 集中收集 | 需要额外组件 |
| journald | systemd | 已用 systemd 的环境 | 查询用 journalctl |
| none | 不存 | 极端的性能场景 | 出问题无日志可查 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '日志驱动选择', body_md = '| 驱动 | 存储位置 | 适用 | 注意 |
| --- | --- | --- | --- |
| json-file | 宿主机文件 | 单机、本地开发 | 必须配 max-size |
| local | 宿主机（压缩） | 单机省空间 | 不支持 docker logs 的部分功能 |
| fluentd / loki | 外部系统 | 集中收集 | 需要额外组件 |
| journald | systemd | 已用 systemd 的环境 | 查询用 journalctl |
| none | 不存 | 极端的性能场景 | 出问题无日志可查 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '多行日志会被拆成多条',
       '异常堆栈是多行的，json-file 逐行记录，收集端看到的是一堆独立事件，按 traceId 也串不起来。两个解法：应用直接输出单行 JSON（堆栈转义进一个字段），或者在收集端配 multiline 解析规则（按时间戳或异常前缀聚合）。前者更可靠，后者依赖正则、容易误判。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '多行日志会被拆成多条', body_md = '异常堆栈是多行的，json-file 逐行记录，收集端看到的是一堆独立事件，按 traceId 也串不起来。两个解法：应用直接输出单行 JSON（堆栈转义进一个字段），或者在收集端配 multiline 解析规则（按时间戳或异常前缀聚合）。前者更可靠，后者依赖正则、容易误判。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-logs') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '容器出问题时，能进去看一眼比猜十次快。但生产镜像往往是 alpine 或 distroless，里面连 ps、curl、netstat 都没有，「进得去但什么都查不了」。这时候要么用带工具的临时容器共享网络排查，要么在构建时留一套调试工具（不推荐进生产镜像）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '容器出问题时，能进去看一眼比猜十次快。但生产镜像往往是 alpine 或 distroless，里面连 ps、curl、netstat 都没有，「进得去但什么都查不了」。这时候要么用带工具的临时容器共享网络排查，要么在构建时留一套调试工具（不推荐进生产镜像）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '没有工具时的排障手段',
       '# 1. 进容器（distroless 没有 shell，会失败）
docker exec -it demo-api sh

# 2. 起一个带工具的临时容器，共享目标容器的网络命名空间
docker run --rm -it --network container:demo-api \
  nicolaka/netshoot
# 里面可以直接 curl localhost:8080、dig、tcpdump

# 3. 共享进程命名空间，看到目标容器的进程
docker run --rm -it --pid container:demo-api --privileged \
  nicolaka/netshoot ps aux

# 4. 不进去也能看：复制文件、看资源、看事件
docker cp demo-api:/app/logs/app.log ./app.log
docker stats --no-stream demo-api
docker events --filter container=demo-api --since 10m', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '没有工具时的排障手段', body_md = '# 1. 进容器（distroless 没有 shell，会失败）
docker exec -it demo-api sh

# 2. 起一个带工具的临时容器，共享目标容器的网络命名空间
docker run --rm -it --network container:demo-api \
  nicolaka/netshoot
# 里面可以直接 curl localhost:8080、dig、tcpdump

# 3. 共享进程命名空间，看到目标容器的进程
docker run --rm -it --pid container:demo-api --privileged \
  nicolaka/netshoot ps aux

# 4. 不进去也能看：复制文件、看资源、看事件
docker cp demo-api:/app/logs/app.log ./app.log
docker stats --no-stream demo-api
docker events --filter container=demo-api --since 10m'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'netshoot 这类工具镜像里装了 curl、dig、tcpdump、iftop、ps、strace，用 --network container:xxx 共享网络栈后，看到的 localhost 就是目标容器的 localhost，能直接验证「服务到底有没有在监听」。这个手法比在生产镜像里装工具安全得多，也不会让镜像体积失控。排查完 --rm 自动清理，不留痕迹。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'netshoot 这类工具镜像里装了 curl、dig、tcpdump、iftop、ps、strace，用 --network container:xxx 共享网络栈后，看到的 localhost 就是目标容器的 localhost，能直接验证「服务到底有没有在监听」。这个手法比在生产镜像里装工具安全得多，也不会让镜像体积失控。排查完 --rm 自动清理，不留痕迹。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常见症状与第一步动作',
       '| 症状 | 第一步 | 命令 |
| --- | --- | --- |
| 容器起不来 | 看退出码与日志 | docker ps -a / docker logs |
| 端口连不上 | 确认进程在监听 | netshoot 里 curl localhost |
| 内存持续上涨 | 看内存曲线与 GC | docker stats / jstat |
| 磁盘满 | 查日志与卷占用 | du -sh /var/lib/docker |
| 时好时坏 | 看事件与重启次数 | docker events / inspect |
| 网络超时 | 分层探测 DNS/端口 | getent hosts / nc -zv |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见症状与第一步动作', body_md = '| 症状 | 第一步 | 命令 |
| --- | --- | --- |
| 容器起不来 | 看退出码与日志 | docker ps -a / docker logs |
| 端口连不上 | 确认进程在监听 | netshoot 里 curl localhost |
| 内存持续上涨 | 看内存曲线与 GC | docker stats / jstat |
| 磁盘满 | 查日志与卷占用 | du -sh /var/lib/docker |
| 时好时坏 | 看事件与重启次数 | docker events / inspect |
| 网络超时 | 分层探测 DNS/端口 | getent hosts / nc -zv |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别在生产容器里 apt install',
       '临时装工具能解决问题，但会污染容器、改变运行态，而且下次重建就没了。用 sidecar 或 netshoot 共享命名空间，一行命令搞定且可复用。如果确实需要长期调试能力，做成一个 debug 变体的镜像（同代码、多工具），需要时切过去，而不是往生产镜像里加。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在生产容器里 apt install', body_md = '临时装工具能解决问题，但会污染容器、改变运行态，而且下次重建就没了。用 sidecar 或 netshoot 共享命名空间，一行命令搞定且可复用。如果确实需要长期调试能力，做成一个 debug 变体的镜像（同代码、多工具），需要时切过去，而不是往生产镜像里加。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-debug-exec') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '容器默认不限制资源，一个内存泄漏的服务能把整台机器的内存吃光，把同机的其他服务一起拖死。设置限制是必须的，但设多少、怎么让 JVM 感知到限制，是另一个坑：JDK 8 早期版本看不到 cgroup 限制，会按宿主机内存算堆大小，容器一启动就被 OOM Kill。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '容器默认不限制资源，一个内存泄漏的服务能把整台机器的内存吃光，把同机的其他服务一起拖死。设置限制是必须的，但设多少、怎么让 JVM 感知到限制，是另一个坑：JDK 8 早期版本看不到 cgroup 限制，会按宿主机内存算堆大小，容器一启动就被 OOM Kill。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '限制资源并让 JVM 正确感知',
       '# 限制内存与 CPU（CPU 用核数表示，0.5 表示半个核）
docker run -d --name api \
  --memory 1g --memory-swap 1g \
  --cpus 1.5 \
  -p 8080:8080 demo-api:1.0

# JDK 10+ 默认 UseContainerSupport=true，按 cgroup 限制算堆
# 想显式控制比例（堆占容器内存 75%）
docker run -e JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75" \
  --memory 1g demo-api:1.0

# 看是否被 OOM Kill 过
docker inspect api --format ''{{.State.OOMKilled}} {{.State.ExitCode}}''

# 看实时资源占用
docker stats --no-stream', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '限制资源并让 JVM 正确感知', body_md = '# 限制内存与 CPU（CPU 用核数表示，0.5 表示半个核）
docker run -d --name api \
  --memory 1g --memory-swap 1g \
  --cpus 1.5 \
  -p 8080:8080 demo-api:1.0

# JDK 10+ 默认 UseContainerSupport=true，按 cgroup 限制算堆
# 想显式控制比例（堆占容器内存 75%）
docker run -e JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75" \
  --memory 1g demo-api:1.0

# 看是否被 OOM Kill 过
docker inspect api --format ''{{.State.OOMKilled}} {{.State.ExitCode}}''

# 看实时资源占用
docker stats --no-stream'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '--memory-swap 要显式设成和 --memory 一样，否则容器可以用 swap，内存压力下变成疯狂换页、响应时间暴涨，比直接 OOM 更难排查。JVM 这边，MaxRAMPercentage=75 是经验值：剩下 25% 留给元空间、线程栈、直接内存（Netty 的 off-heap 很能吃）。堆设到 90% 看起来更「充分利用」，实际会被 off-heap 挤爆，表现还是 OOMKilled。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '--memory-swap 要显式设成和 --memory 一样，否则容器可以用 swap，内存压力下变成疯狂换页、响应时间暴涨，比直接 OOM 更难排查。JVM 这边，MaxRAMPercentage=75 是经验值：剩下 25% 留给元空间、线程栈、直接内存（Netty 的 off-heap 很能吃）。堆设到 90% 看起来更「充分利用」，实际会被 off-heap 挤爆，表现还是 OOMKilled。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '资源限制参数',
       '| 参数 | 作用 | 建议 |
| --- | --- | --- |
| --memory | 内存硬上限 | 按压测峰值 × 1.5 |
| --memory-swap | 内存 + swap 总上限 | 等于 --memory，禁用 swap |
| --cpus | CPU 核数上限 | 按实际需要，别给 0.1 |
| --memory-reservation | 软限制 | 一般不用 |
| --oom-kill-disable | 禁止 OOM Kill | 不要用，会导致整机挂 |
| MaxRAMPercentage | JVM 堆占比 | 70~75 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '资源限制参数', body_md = '| 参数 | 作用 | 建议 |
| --- | --- | --- |
| --memory | 内存硬上限 | 按压测峰值 × 1.5 |
| --memory-swap | 内存 + swap 总上限 | 等于 --memory，禁用 swap |
| --cpus | CPU 核数上限 | 按实际需要，别给 0.1 |
| --memory-reservation | 软限制 | 一般不用 |
| --oom-kill-disable | 禁止 OOM Kill | 不要用，会导致整机挂 |
| MaxRAMPercentage | JVM 堆占比 | 70~75 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'OOMKilled 不等于内存泄漏',
       '看到 137 和 OOMKilled，先分清是三件事：真泄漏（堆持续上涨不回落）、堆外内存超限（Netty direct buffer、JNI、压缩库）、限制设太小（压测峰值没算够）。看 GC 日志判断堆是否健康：堆稳定但进程被杀，基本是堆外；堆一路上涨，才是泄漏。别一上来就调大限制，那只是把问题推迟。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'OOMKilled 不等于内存泄漏', body_md = '看到 137 和 OOMKilled，先分清是三件事：真泄漏（堆持续上涨不回落）、堆外内存超限（Netty direct buffer、JNI、压缩库）、限制设太小（压测峰值没算够）。看 GC 日志判断堆是否健康：堆稳定但进程被杀，基本是堆外；堆一路上涨，才是泄漏。别一上来就调大限制，那只是把问题推迟。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'container-resource-limit') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '容器化部署出问题，八成不是 Docker 本身的问题，而是「本地能跑、线上不能」的那类差异：配置没注入、时区不对、文件权限不足、依赖没就绪、健康检查路径写错。把这些做成分层的检查清单，每次上线照着过一遍，比事后救火省事得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '容器化部署出问题，八成不是 Docker 本身的问题，而是「本地能跑、线上不能」的那类差异：配置没注入、时区不对、文件权限不足、依赖没就绪、健康检查路径写错。把这些做成分层的检查清单，每次上线照着过一遍，比事后救火省事得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '上线前跑一遍',
       '# 1. 镜像能在干净环境跑起来（不依赖本地缓存与挂载）
docker run --rm -p 8080:8080 registry.example.com/team/demo-api:1.0

# 2. 非 root、只读根文件系统也能跑
docker run --rm --read-only --tmpfs /tmp -p 8080:8080 demo-api:1.0

# 3. 时区正确
docker run --rm demo-api:1.0 date
docker run --rm -e TZ=Asia/Shanghai demo-api:1.0 date

# 4. 健康检查真的能通
curl -fsS http://localhost:8080/actuator/health

# 5. 优雅停机：发 SIGTERM 后观察是否等在途请求
docker stop -t 30 demo-api

# 6. 镜像大小与漏洞
docker images demo-api --format ''{{.Size}}''
trivy image --severity HIGH,CRITICAL demo-api:1.0', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '上线前跑一遍', body_md = '# 1. 镜像能在干净环境跑起来（不依赖本地缓存与挂载）
docker run --rm -p 8080:8080 registry.example.com/team/demo-api:1.0

# 2. 非 root、只读根文件系统也能跑
docker run --rm --read-only --tmpfs /tmp -p 8080:8080 demo-api:1.0

# 3. 时区正确
docker run --rm demo-api:1.0 date
docker run --rm -e TZ=Asia/Shanghai demo-api:1.0 date

# 4. 健康检查真的能通
curl -fsS http://localhost:8080/actuator/health

# 5. 优雅停机：发 SIGTERM 后观察是否等在途请求
docker stop -t 30 demo-api

# 6. 镜像大小与漏洞
docker images demo-api --format ''{{.Size}}''
trivy image --severity HIGH,CRITICAL demo-api:1.0'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '第 2 条最容易被跳过：本地用 root 跑一切正常，上了 --read-only 才发现应用要往工作目录写临时文件。第 3 条时区问题很隐蔽——容器默认 UTC，日志时间比本地早 8 小时，排查时对不上时间线，会浪费大量时间在「这个时间点发生了什么」上。第 5 条也一样，不停一次永远不知道优雅停机配没配对。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '第 2 条最容易被跳过：本地用 root 跑一切正常，上了 --read-only 才发现应用要往工作目录写临时文件。第 3 条时区问题很隐蔽——容器默认 UTC，日志时间比本地早 8 小时，排查时对不上时间线，会浪费大量时间在「这个时间点发生了什么」上。第 5 条也一样，不停一次永远不知道优雅停机配没配对。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '上线检查清单',
       '| 层面 | 检查项 | 不通过的表现 |
| --- | --- | --- |
| 镜像 | 干净环境可启动 | 依赖本地挂载或缓存 |
| 权限 | 非 root、只读根可跑 | Permission denied |
| 配置 | 全部来自环境变量或文件 | 用到了镜像内默认值 |
| 时区 | TZ 显式设置 | 日志时间差 8 小时 |
| 健康 | 探测端点返回 200 | 流量进来了但服务没就绪 |
| 停机 | SIGTERM 后优雅退出 | 请求被硬中断 |
| 安全 | 无高危漏洞、无密钥 | 扫描告警 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '上线检查清单', body_md = '| 层面 | 检查项 | 不通过的表现 |
| --- | --- | --- |
| 镜像 | 干净环境可启动 | 依赖本地挂载或缓存 |
| 权限 | 非 root、只读根可跑 | Permission denied |
| 配置 | 全部来自环境变量或文件 | 用到了镜像内默认值 |
| 时区 | TZ 显式设置 | 日志时间差 8 小时 |
| 健康 | 探测端点返回 200 | 流量进来了但服务没就绪 |
| 停机 | SIGTERM 后优雅退出 | 请求被硬中断 |
| 安全 | 无高危漏洞、无密钥 | 扫描告警 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '清单要能自动跑',
       '手写清单一定会漏，尤其在赶发布的时候。把能自动化的部分（镜像扫描、只读模式启动、健康检查、时区断言）写成一个 smoke test 脚本，接在 CI 的构建之后、推送之前。跑不过就不让推。人工只保留「看发布说明、确认回滚方案」这类判断性的事。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '清单要能自动跑', body_md = '手写清单一定会漏，尤其在赶发布的时候。把能自动化的部分（镜像扫描、只读模式启动、健康检查、时区断言）写成一个 smoke test 脚本，接在 CI 的构建之后、推送之前。跑不过就不让推。人工只保留「看发布说明、确认回滚方案」这类判断性的事。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'deploy-checklist') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单机 Compose 没有真正的滚动更新能力，docker compose up -d 会先停旧容器再起新的，中间有一段服务不可用。要零停机，要么用多副本 + 反向代理做蓝绿/滚动，要么上编排系统。理解这个边界，才不会误以为「用了 Docker 就天然高可用」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '单机 Compose 没有真正的滚动更新能力，docker compose up -d 会先停旧容器再起新的，中间有一段服务不可用。要零停机，要么用多副本 + 反向代理做蓝绿/滚动，要么上编排系统。理解这个边界，才不会误以为「用了 Docker 就天然高可用」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '单机零停机的两种做法',
       '# 做法一：Compose 多副本 + 反代（scale 到 2 个实例）
docker compose up -d --scale api=2 --no-recreate
# 然后逐个替换：先停一个，起新的，健康后再动下一个

# 做法二：蓝绿——两套容器，切反代上游
docker run -d --name api-blue  -p 8081:8080 demo-api:1.0
docker run -d --name api-green -p 8082:8080 demo-api:1.1
# 健康检查 green 通过后，把 nginx upstream 指向 8082 并 reload
nginx -s reload

# 回滚：把 upstream 切回 blue，旧容器还在，秒级完成

# Compose 更新单服务（会重建容器）
docker compose up -d --no-deps api', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '单机零停机的两种做法', body_md = '# 做法一：Compose 多副本 + 反代（scale 到 2 个实例）
docker compose up -d --scale api=2 --no-recreate
# 然后逐个替换：先停一个，起新的，健康后再动下一个

# 做法二：蓝绿——两套容器，切反代上游
docker run -d --name api-blue  -p 8081:8080 demo-api:1.0
docker run -d --name api-green -p 8082:8080 demo-api:1.1
# 健康检查 green 通过后，把 nginx upstream 指向 8082 并 reload
nginx -s reload

# 回滚：把 upstream 切回 blue，旧容器还在，秒级完成

# Compose 更新单服务（会重建容器）
docker compose up -d --no-deps api'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '蓝绿的核心是「旧版本先别删」：回滚就是切回上游，不需要重新拉镜像、重新启动，秒级完成。代价是要双份资源。滚动更新省资源，但回滚要重新拉起旧版本，慢一些，而且中间存在新旧版本同时对外服务的窗口——接口不兼容时会出问题。不管哪种，前提都是镜像版本打好了不可变标签，否则「回滚到上一版」无从谈起。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '蓝绿的核心是「旧版本先别删」：回滚就是切回上游，不需要重新拉镜像、重新启动，秒级完成。代价是要双份资源。滚动更新省资源，但回滚要重新拉起旧版本，慢一些，而且中间存在新旧版本同时对外服务的窗口——接口不兼容时会出问题。不管哪种，前提都是镜像版本打好了不可变标签，否则「回滚到上一版」无从谈起。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '发布策略对比',
       '| 策略 | 资源 | 回滚速度 | 适用 |
| --- | --- | --- | --- |
| 停机更新 | 1 份 | 需重新启动 | 内部工具、可接受短暂中断 |
| 滚动 | 1.x 份 | 中 | 无状态服务、接口兼容 |
| 蓝绿 | 2 份 | 秒级 | 关键服务、要求快速回滚 |
| 金丝雀 | 1.x 份 | 秒级（切流量） | 需要小流量验证 |
| 单机 Compose | 1 份 | 慢 | 开发与中小规模 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '发布策略对比', body_md = '| 策略 | 资源 | 回滚速度 | 适用 |
| --- | --- | --- | --- |
| 停机更新 | 1 份 | 需重新启动 | 内部工具、可接受短暂中断 |
| 滚动 | 1.x 份 | 中 | 无状态服务、接口兼容 |
| 蓝绿 | 2 份 | 秒级 | 关键服务、要求快速回滚 |
| 金丝雀 | 1.x 份 | 秒级（切流量） | 需要小流量验证 |
| 单机 Compose | 1 份 | 慢 | 开发与中小规模 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '回滚方案要在发布前验证',
       '每次发布前问一句「如果现在要回滚，命令是什么、多久能生效」，答不上来就别发。更稳的做法是预发环境真的回滚一次，确认旧镜像还在仓库、配置能兼容。另外注意数据库迁移：新版本加了字段，回滚到旧版本时代码不认识新字段通常没事；但如果是删字段或改语义，回滚就会失败——这类变更必须拆成「先兼容、再切换、后清理」三步。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '回滚方案要在发布前验证', body_md = '每次发布前问一句「如果现在要回滚，命令是什么、多久能生效」，答不上来就别发。更稳的做法是预发环境真的回滚一次，确认旧镜像还在仓库、配置能兼容。另外注意数据库迁移：新版本加了字段，回滚到旧版本时代码不认识新字段通常没事；但如果是删字段或改语义，回滚就会失败——这类变更必须拆成「先兼容、再切换、后清理」三步。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'docker-deploy-basics' AND l.slug = 'rolling-update-basics') AND sort_order > 5;

