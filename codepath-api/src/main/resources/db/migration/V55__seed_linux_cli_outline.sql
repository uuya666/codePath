-- Linux 与命令行实战 教程大纲补全：8 章 29 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '文件与权限'
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '文件与权限';

UPDATE chapter SET title = '进程与服务'
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '进程与网络';

UPDATE chapter SET title = '排障与自动化'
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '脚本与排障';

-- —— 2. 章节：补齐 8 章并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '入门与 Shell', 1 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '入门与 Shell');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '入门与 Shell' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '文件与权限', 2 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '文件与权限');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '文件与权限' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '文本处理', 3 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '文本处理');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '文本处理' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '进程与服务', 4 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '进程与服务');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '进程与服务' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '磁盘与归档', 5 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '磁盘与归档');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '磁盘与归档' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '网络与远程', 6 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '网络与远程');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '网络与远程' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '用户与环境', 7 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '用户与环境');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '用户与环境' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '排障与自动化', 8 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '排障与自动化');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND title = '排障与自动化' AND sort_order <> 8;

-- —— 3. 课时 ——
-- 入门与 Shell / Linux 是什么、发行版与内核
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-intro', 'Linux 是什么、发行版与内核', 1,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '入门与 Shell'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-intro');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '入门与 Shell'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-intro'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '入门与 Shell'));

-- 入门与 Shell / 终端、会话与常用快捷键
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-shell-session', '终端、会话与常用快捷键', 2,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '入门与 Shell'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-shell-session');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '入门与 Shell'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-shell-session'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '入门与 Shell'));

-- 入门与 Shell / man、help 与命令查找
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-help-man', 'man、help 与命令查找', 3,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '入门与 Shell'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-help-man');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '入门与 Shell'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-help-man'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '入门与 Shell'));

-- 文件与权限 / 目录结构与文件命令
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-fs-commands', '目录结构与文件命令', 1,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与权限'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-fs-commands');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-fs-commands'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'));

-- 文件与权限 / 查看文件：cat、less、tail -f
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-file-view', '查看文件：cat、less、tail -f', 2,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与权限'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-file-view');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-file-view'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'));

-- 文件与权限 / 查找文件与文本：find、grep
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-find-grep', '查找文件与文本：find、grep', 3,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与权限'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-find-grep');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-find-grep'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'));

-- 文件与权限 / 权限、属主与 chmod
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-permissions', '权限、属主与 chmod', 4,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与权限'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-permissions');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-permissions'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'));

-- 文件与权限 / 软硬链接与 inode
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-links-inode', '软硬链接与 inode', 5,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与权限'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-links-inode');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'), sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-links-inode'
  AND (sort_order <> 5 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文件与权限'));

-- 文本处理 / cut、sort、uniq、tr 与统计
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-text-tools', 'cut、sort、uniq、tr 与统计', 1,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文本处理'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-text-tools');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文本处理'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-text-tools'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文本处理'));

-- 文本处理 / awk 与 sed 的日常用法
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-awk-sed', 'awk 与 sed 的日常用法', 2,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文本处理'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-awk-sed');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文本处理'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-awk-sed'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文本处理'));

-- 文本处理 / 管道、重定向与 shell 脚本
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-pipe-script', '管道、重定向与 shell 脚本', 3,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文本处理'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-pipe-script');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文本处理'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-pipe-script'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '文本处理'));

-- 进程与服务 / 进程与资源：ps、top、kill
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-process', '进程与资源：ps、top、kill', 1,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进程与服务'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-process');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '进程与服务'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-process'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '进程与服务'));

-- 进程与服务 / 信号、前后台与 nohup
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-signals', '信号、前后台与 nohup', 2,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进程与服务'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-signals');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '进程与服务'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-signals'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '进程与服务'));

-- 进程与服务 / systemd 与 service 管理
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-systemd', 'systemd 与 service 管理', 3,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进程与服务'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-systemd');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '进程与服务'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-systemd'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '进程与服务'));

-- 进程与服务 / cron、at 与定时任务
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-cron', 'cron、at 与定时任务', 4,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进程与服务'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-cron');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '进程与服务'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-cron'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '进程与服务'));

-- 磁盘与归档 / df、du 与磁盘占用排查
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-disk-usage', 'df、du 与磁盘占用排查', 1,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '磁盘与归档'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-disk-usage');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '磁盘与归档'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-disk-usage'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '磁盘与归档'));

-- 磁盘与归档 / tar、zip 与压缩格式
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-tar-archive', 'tar、zip 与压缩格式', 2,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '磁盘与归档'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-tar-archive');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '磁盘与归档'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-tar-archive'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '磁盘与归档'));

-- 磁盘与归档 / 挂载、文件系统与 fstab
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-mount-fs', '挂载、文件系统与 fstab', 3,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '磁盘与归档'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-mount-fs');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '磁盘与归档'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-mount-fs'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '磁盘与归档'));

-- 网络与远程 / 端口与连通性：ss、curl
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-network', '端口与连通性：ss、curl', 1,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与远程'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-network');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与远程'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-network'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与远程'));

-- 网络与远程 / curl 与接口调试
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-curl-http', 'curl 与接口调试', 2,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与远程'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-curl-http');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与远程'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-curl-http'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与远程'));

-- 网络与远程 / SSH 登录、密钥与文件传输
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-ssh-scp', 'SSH 登录、密钥与文件传输', 3,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与远程'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-ssh-scp');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与远程'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-ssh-scp'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与远程'));

-- 网络与远程 / 防火墙与端口放行
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-firewall', '防火墙与端口放行', 4,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '网络与远程'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-firewall');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与远程'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-firewall'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '网络与远程'));

-- 用户与环境 / 用户、组与 sudo
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-users-groups', '用户、组与 sudo', 1,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '用户与环境'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-users-groups');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '用户与环境'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-users-groups'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '用户与环境'));

-- 用户与环境 / apt、yum 与软件源
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-package-mgr', 'apt、yum 与软件源', 2,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '用户与环境'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-package-mgr');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '用户与环境'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-package-mgr'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '用户与环境'));

-- 用户与环境 / 环境变量、PATH 与 profile
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-env-profile', '环境变量、PATH 与 profile', 3,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '用户与环境'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-env-profile');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '用户与环境'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-env-profile'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '用户与环境'));

-- 排障与自动化 / 日志、磁盘与内存排查
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-troubleshoot', '日志、磁盘与内存排查', 1,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '排障与自动化'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-troubleshoot');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与自动化'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-troubleshoot'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与自动化'));

-- 排障与自动化 / 日志定位：journalctl 与 /var/log
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-log-analysis', '日志定位：journalctl 与 /var/log', 2,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '排障与自动化'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-log-analysis');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与自动化'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-log-analysis'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与自动化'));

-- 排障与自动化 / 负载、IO 与内存：top、iostat、vmstat
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-perf-tools', '负载、IO 与内存：top、iostat、vmstat', 3,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '排障与自动化'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-perf-tools');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与自动化'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-perf-tools'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与自动化'));

-- 排障与自动化 / 把重复操作写成脚本
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-script-automation', '把重复操作写成脚本', 4,
       'https://www.runoob.com/linux/linux-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '排障与自动化'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-script-automation');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与自动化'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'linux-command-line') AND slug = 'linux-script-automation'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '排障与自动化'));

-- —— 4. 内容块 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Linux 严格说只是内核，日常说的「Linux 系统」是内核加上 GNU 工具、包管理器和桌面/服务组件构成的发行版。服务器上最常见的是 Debian 系（Ubuntu）与 RHEL 系（CentOS、Rocky、Alma），差别集中在包管理器、默认目录约定和服务管理方式。容器里通常只剩最小用户空间，很多命令压根没装。', NULL
FROM lesson l WHERE l.slug = 'linux-intro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '确认自己在什么系统上',
       'uname -a                # 内核版本与架构
cat /etc/os-release     # 发行版名称与版本
nproc                   # CPU 核数
free -h                 # 内存
df -h /                 # 根分区容量
which bash && bash --version
', NULL
FROM lesson l WHERE l.slug = 'linux-intro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别在容器里假设有 systemd',
       'alpine、distroless 这类镜像里没有 systemctl、没有包管理器、连 bash 都可能没有（只有 sh）。写部署脚本前先确认目标环境，用 `command -v xxx` 探测而不是直接调用。', NULL
FROM lesson l WHERE l.slug = 'linux-intro'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '终端（terminal）是窗口，Shell 是里面解释命令的程序，会话（session）是两者之间那条连接。SSH 断开时前台进程会收到 SIGHUP 而退出，长任务要用 tmux/screen 或 nohup 保活。快捷键里最值钱的是 Ctrl+C 中断、Ctrl+D 发送 EOF、Ctrl+Z 挂起、Ctrl+R 反向搜索历史。', NULL
FROM lesson l WHERE l.slug = 'linux-shell-session'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '会话与历史',
       'tmux new -s work        # 新建会话，断线后可 attach 回来
tmux ls
tmux attach -t work

history | tail -20       # 最近命令
history -c              # 清空当前会话历史
!!                      # 重跑上一条
sudo !!                 # 上一条加 sudo 重跑
Ctrl+R                  # 反向增量搜索历史命令
', NULL
FROM lesson l WHERE l.slug = 'linux-shell-session'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'Ctrl+Z 不是结束进程',
       'Ctrl+Z 只是把前台进程挂起（状态 T），它仍占着资源；恢复用 fg，送到后台用 bg，真结束用 kill %1。用 kill -9 之前先试 kill（SIGTERM），给进程清理连接和临时文件的机会。', NULL
FROM lesson l WHERE l.slug = 'linux-shell-session'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '查命令优先 man，按 q 退出、/ 搜索；内建命令（cd、echo）没有独立 man 页，用 help。--help 通常给最常用的参数摘要。type 能告诉你一个名字到底是别名、内建命令还是外部程序，command -v 给出可执行文件路径，是脚本里判断「有没有装」的标准写法。', NULL
FROM lesson l WHERE l.slug = 'linux-help-man'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '查文档的几条路',
       'man 5 crontab            # 第 5 节是配置文件格式
man -k "copy file"       # 按关键字搜手册页
help cd                  # 内建命令
ls --help | head -20

type -a python3          # 所有同名来源（别名/函数/文件）
command -v docker        # 有输出说明在 PATH 里
command -v jq >/dev/null || echo "jq 未安装"
', NULL
FROM lesson l WHERE l.slug = 'linux-help-man'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'man 分节，同名不同义',
       '第 1 节是用户命令，第 5 节是文件格式，第 8 节是系统管理命令。printf 同时是 shell 内建和 /usr/bin/printf，行为有细微差别，脚本里要确定性就用 command printf。', NULL
FROM lesson l WHERE l.slug = 'linux-help-man'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '小文件用 cat，大文件用 less（可翻页、可搜索、不会把终端刷爆），追日志用 tail -f。head/tail 支持 -n 指定行数，tail -f 默认跟随文件名，日志轮转后就断了；-F 会跟随文件名重新打开，是追生产日志的正确选择。', NULL
FROM lesson l WHERE l.slug = 'linux-file-view'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '查看与追踪',
       'cat -n app.log | head -20     # 带行号看前 20 行
less +F app.log               # 类似 tail -f，Ctrl+C 后可翻页搜索
tail -n 200 -F app.log        # 轮转后继续跟随

# 只看含 ERROR 的行，并显示行号
grep -n "ERROR" app.log | tail -50

# 二进制/编码不明的文件先探一下
file app.log
head -c 200 app.log | xxd | head
', NULL
FROM lesson l WHERE l.slug = 'linux-file-view'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'tail -f 与 less +F 的取舍',
       '排查正在发生的问题用 less +F：先实时跟，Ctrl+C 停下往回翻上下文，再按 Shift+F 继续跟。tail -f 一旦滚过去就找不回来了。日志文件特别大时别直接 cat，也别用编辑器打开。', NULL
FROM lesson l WHERE l.slug = 'linux-file-view'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'find 按路径与元数据找文件（名字、大小、时间、权限），grep 在文件内容里找字符串。两者常配合：find 产生文件列表，-exec 或 xargs 交给 grep 处理。find 的 -name 支持通配符但要加引号，否则被 shell 先展开。', NULL
FROM lesson l WHERE l.slug = 'linux-find-grep'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '常用组合',
       'find . -name "*.log" -size +100M           # 大于 100M 的日志
find /var/log -mtime +7 -name "*.log"      # 7 天前修改的
find . -type f -name "*.java" | wc -l

# 对找到的文件批量执行（-exec 结尾的 \; 是转义的分号）
find . -name "*.tmp" -exec rm -f {} \;

# 内容检索
grep -rn "TODO" --include="*.ts" src/
grep -rn -A3 -B3 "Exception" app.log       # 带上下文
grep -rIl "secret" .                       # 只列文件名，跳过二进制
', NULL
FROM lesson l WHERE l.slug = 'linux-find-grep'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'xargs 与文件名里的空格',
       'find ... | xargs grep 遇到带空格的文件名会被拆开，用 -print0 配 xargs -0。删除类操作先去掉 -exec 跑一遍看列表，确认无误再真正执行——find 配 rm 是最容易出事的一行命令。', NULL
FROM lesson l WHERE l.slug = 'linux-find-grep'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'inode 保存文件的元数据（权限、属主、大小、数据块位置），文件名只是目录里的一个映射。硬链接是同一个 inode 的另一个名字，不能跨文件系统、不能指向目录；软链接是独立的小文件，内容是指向路径的字符串，可以跨文件系统、也能指向不存在的目标（悬空链接）。', NULL
FROM lesson l WHERE l.slug = 'linux-links-inode'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '链接与 inode',
       'ln report.txt report-hard.txt     # 硬链接，同一 inode
ln -s /data/report.txt report.lnk # 软链接，绝对路径更稳
ls -li report.txt report-hard.txt # 第三列是 inode，相同

stat report.txt                   # 看 inode、块数、三个时间戳

# 软链接的相对路径是相对链接所在目录，不是当前目录
ln -s ../conf/app.yml ./app.yml
readlink -f app.yml               # 解析出真实路径
', NULL
FROM lesson l WHERE l.slug = 'linux-links-inode'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '删了文件磁盘没释放',
       '进程还占着句柄时，rm 只是删了目录项，空间要等进程关闭才回收。用 lsof +L1 或 lsof | grep deleted 找出来，重启或 kill 那个进程即可，不用急着重启机器。', NULL
FROM lesson l WHERE l.slug = 'linux-links-inode'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '日志分析八成的活是「切列、排序、去重、计数」。cut 按分隔符或字符位置切，sort 排序（-n 数值、-k 指定列、-r 倒序），uniq 只能处理相邻重复行所以必须先 sort，wc -l 计数。这条管道组合能解决大部分 TopN 需求。', NULL
FROM lesson l WHERE l.slug = 'linux-text-tools'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '访问日志 TopN',
       '# 统计访问量最高的 10 个 IP（假设 IP 在第一列）
awk ''{print $1}'' access.log | sort | uniq -c | sort -rn | head -10

# 按逗号切第 3 列，去重后计数
cut -d, -f3 data.csv | sort | uniq -c | sort -nr

# 行数、字节数
wc -l access.log
', NULL
FROM lesson l WHERE l.slug = 'linux-text-tools'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'uniq 之前必须 sort',
       'uniq 只合并相邻的重复行，没排序的输入会漏掉不连续的重复。uniq -c 的计数在前、内容在后，再看 sort -rn 才是按次数排序。cut 对连续分隔符会产生空字段，CSV 有引号嵌套时应该换 awk 或专门的 CSV 工具。', NULL
FROM lesson l WHERE l.slug = 'linux-text-tools'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'awk 是「按行读、按字段处理」的小语言：$1 到 $n 是字段，NR 是行号，-F 指定分隔符，END 块里做汇总。sed 是流编辑器，s/旧/新/g 做替换，-i 直接改文件（BSD/macOS 需要给 -i 一个参数）。两者都能在管道里处理大文件，不需要把整个文件读进内存。', NULL
FROM lesson l WHERE l.slug = 'linux-awk-sed'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '汇总与替换',
       '# 按状态码汇总请求数
awk ''{count[$9]++} END {for (k in count) print k, count[k]}'' access.log | sort -k2 -nr

# 求第 3 列之和，只处理匹配的行
awk -F, ''$1 == "paid" {sum += $3} END {print sum}'' orders.csv

# 打印第 2 列大于 100 的行
awk -F, ''$2 > 100 {print NR": "$0}'' data.csv

# 批量替换（先不加 -i 看 diff，确认再改）
sed ''s/8080/9090/g'' app.yml > app.new.yml
sed -i.bak ''s/8080/9090/g'' app.yml     # 留一份 .bak
', NULL
FROM lesson l WHERE l.slug = 'linux-awk-sed'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'sed -i 是就地覆盖',
       'sed -i 会重写文件，写错就没了；养成加 -i.bak 或先输出到临时文件的习惯。awk 的关联数组遍历顺序不保证，要稳定输出就自己 sort。中文环境下 awk 的字节/字符处理在部分实现里不一致，涉及字符数统计用 wc -m。', NULL
FROM lesson l WHERE l.slug = 'linux-awk-sed'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '信号是内核发给进程的异步通知。SIGTERM(15) 请求退出，进程可以捕获做清理；SIGKILL(9) 不可捕获、不可忽略，只在进程卡死时用；SIGHUP(1) 在终端断开时发送，nohup 的作用就是让它忽略。前台/后台只是终端的作业控制，不等于进程的生死。', NULL
FROM lesson l WHERE l.slug = 'linux-signals'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '作业与信号',
       './long-task.sh &        # 后台运行
jobs -l                 # 查看当前终端的后台作业
fg %1                   # 调回前台

nohup ./run.sh > run.log 2>&1 &   # 断开终端也不退出
disown -h %1                       # 让作业不受 SIGHUP 影响

kill -TERM 1234         # 优雅停止
kill -9 1234            # 最后手段
pkill -f "java -jar app.jar"
', NULL
FROM lesson l WHERE l.slug = 'linux-signals'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'kill -9 会跳过清理逻辑',
       '连接池不会优雅关闭、临时文件不会删、正在写的数据可能损坏。正确的顺序是 SIGTERM → 等几秒 → 还在才 SIGKILL。容器里 PID 1 必须能正确转发信号，否则 docker stop 会等满 10 秒再强杀。', NULL
FROM lesson l WHERE l.slug = 'linux-signals'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '现代发行版用 systemd 管理服务：unit 文件描述怎么启动、依赖谁、失败怎么重启，systemctl 控制启停与开机自启，journalctl 看日志。自己写的服务放在 /etc/systemd/system/ 下，改完要 daemon-reload 才生效。', NULL
FROM lesson l WHERE l.slug = 'linux-systemd'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '一个最小的 unit',
       '# /etc/systemd/system/codepath.service
[Unit]
Description=CodePath API
After=network.target

[Service]
Type=simple
User=app
WorkingDirectory=/opt/codepath
ExecStart=/usr/bin/java -jar app.jar
Restart=on-failure
RestartSec=3
Environment=SPRING_PROFILES_ACTIVE=prod

[Install]
WantedBy=multi-user.target

# 启用
sudo systemctl daemon-reload
sudo systemctl enable --now codepath
systemctl status codepath
journalctl -u codepath -f
', NULL
FROM lesson l WHERE l.slug = 'linux-systemd'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'Type=simple 与进程不退出',
       'Type=simple 认为 ExecStart 启动的就是主进程，它一退出服务就算结束；如果用启动脚本 fork 到后台，要写 Type=forking 并配 PIDFile，否则 systemd 会以为服务已死反复重启。环境变量别写在 shell 的 profile 里，systemd 不读。', NULL
FROM lesson l WHERE l.slug = 'linux-systemd'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'crontab 五个时间字段依次是分、时、日、月、周，支持 * 任意、*/n 每 n、a-b 区间、a,b 枚举。cron 的环境极简：PATH 只有 /usr/bin:/bin，没有登录 shell 的别名和变量，脚本里必须用绝对路径并把输出重定向到日志。', NULL
FROM lesson l WHERE l.slug = 'linux-cron'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '定时任务写法',
       'crontab -e          # 编辑当前用户的定时任务
crontab -l          # 查看

# 每 5 分钟跑一次，输出追加到日志
*/5 * * * * /opt/app/sync.sh >> /var/log/sync.log 2>&1

# 每天 3:10 备份，避开整点
10 3 * * * /opt/app/backup.sh

# 工作日 9 点到 18 点整点
0 9-18 * * 1-5 /opt/app/report.sh

# 一次性任务
echo "/opt/app/clean.sh" | at 02:30
atq
', NULL
FROM lesson l WHERE l.slug = 'linux-cron'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'cron 不执行的三类原因',
       '一是脚本里用了相对路径或 PATH 里没有的命令；二是脚本没有可执行权限或 shebang 写错；三是时区不对（容器默认 UTC，cron 按容器时区算）。排查时在任务里加 `date >> /tmp/cron.log` 先确认它到底跑没跑。', NULL
FROM lesson l WHERE l.slug = 'linux-cron'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'df 看文件系统整体容量（从超级块读，快），du 递归统计目录实际占用（要遍历，慢）。两者对不上通常是「已删除但仍被进程占用的文件」或挂载点覆盖。排查顺序：df 找满的分区 → du 逐层下钻 → 定位大文件。', NULL
FROM lesson l WHERE l.slug = 'linux-disk-usage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '定位磁盘占用',
       'df -h                       # 各分区使用率
df -i                       # inode 是否耗尽（小文件太多）

du -h --max-depth=1 /var | sort -h | tail -10
du -sh /var/log/* | sort -h | tail

find / -xdev -type f -size +500M -exec ls -lh {} \; 2>/dev/null

# 已删除但被占用的文件
lsof +L1 | head
', NULL
FROM lesson l WHERE l.slug = 'linux-disk-usage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'inode 满了也是「磁盘满」',
       'df -h 显示还有空间但写不进去，先看 df -i。大量小文件（session、缓存碎片）会把 inode 用尽，删文件才能恢复。日志记得配 logrotate，不然迟早要手工清。', NULL
FROM lesson l WHERE l.slug = 'linux-disk-usage'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'tar 只打包不压缩，靠 -z(gzip)、-j(bzip2)、-J(xz)、--zstd 压缩。参数记忆法：-c 创建、-x 解开、-t 列表、-f 指定文件（必须紧跟文件名）、-v 显示过程。解包前先 -t 看一眼内容，避免把文件散到当前目录。', NULL
FROM lesson l WHERE l.slug = 'linux-tar-archive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '打包与解包',
       'tar -czf backup.tar.gz /opt/app       # 打包并 gzip
tar -tzf backup.tar.gz | head         # 先看内容
tar -xzf backup.tar.gz -C /tmp/restore

# 只解某个文件
tar -xzf backup.tar.gz opt/app/app.yml

# 排除目录
tar -czf app.tar.gz --exclude=node_modules --exclude=.git .

# zip 与系统间交换
zip -r logs.zip /var/log/app
unzip -l logs.zip
', NULL
FROM lesson l WHERE l.slug = 'linux-tar-archive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '备份要验证可解包',
       'tar 打包成功不代表能恢复：权限、属主、符号链接、稀疏文件都可能出问题。定期做一次「在临时目录解包并启动」的演练，比多留几份压缩包有用。跨系统传文件用 zip，纯 Linux 内部用 tar.gz 或 zstd。', NULL
FROM lesson l WHERE l.slug = 'linux-tar-archive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Linux 一切皆文件，磁盘要先挂载到某个目录才能访问。mount 查看当前挂载，lsblk 看块设备树，df -T 看文件系统类型。fstab 决定开机自动挂载，写错会导致系统起不来——改完先用 mount -a 验证。', NULL
FROM lesson l WHERE l.slug = 'linux-mount-fs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '挂载一块数据盘',
       'lsblk -f                     # 设备、文件系统、UUID、挂载点
sudo mkfs.ext4 /dev/vdb1     # 只在空盘上做，会清数据
sudo mkdir -p /data
sudo mount /dev/vdb1 /data
df -hT /data

# 用 UUID 写 fstab，设备名可能变
sudo blkid /dev/vdb1
# UUID=xxxx /data ext4 defaults,nofail 0 2
sudo mount -a                # 验证 fstab 没写错
', NULL
FROM lesson l WHERE l.slug = 'linux-mount-fs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'fstab 写错会进急救模式',
       'nofail 让挂载失败不影响开机，数据盘尤其要加。容器里挂载目录要确认宿主机路径真实存在，否则 Docker 会静默创建一个空目录覆盖镜像内容，看起来像「数据丢了」。', NULL
FROM lesson l WHERE l.slug = 'linux-mount-fs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'curl 是命令行里的 HTTP 客户端，调试接口比装 Postman 快。常用参数：-i 带响应头、-v 看握手细节、-X 指定方法、-H 加头、-d 传表单或 JSON、-o 存文件、-w 自定义输出耗时。HTTPS 证书问题先别急着 -k，看清是哪张证书不对。', NULL
FROM lesson l WHERE l.slug = 'linux-curl-http'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '调接口的常用姿势',
       'curl -sS -i https://api.example.com/health

curl -sS -X POST https://api.example.com/login \
  -H "Content-Type: application/json" \
  -d ''{"user":"ada","pwd":"***"}''

# 只看耗时分解
curl -sS -o /dev/null -w "dns=%{time_namelookup} connect=%{time_connect} total=%{time_total}\n" \
  https://api.example.com/health

# 跟随重定向并保留 cookie
curl -sSL -c cookie.txt -b cookie.txt https://example.com/dashboard
', NULL
FROM lesson l WHERE l.slug = 'linux-curl-http'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '排查分三段',
       '连不上看 connect 耗时（DNS、防火墙、端口没监听）；连上但慢看 time_starttransfer（服务端处理）；偶发失败加 --retry 并检查是否被限流。生产别用 -k 跳过证书校验，那等于关掉了中间人防护。', NULL
FROM lesson l WHERE l.slug = 'linux-curl-http'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'SSH 用密钥登录比密码安全，也比密码方便。ssh-keygen 生成密钥，把公钥放进目标机 ~/.ssh/authorized_keys。~/.ssh 权限必须是 700、authorized_keys 是 600，权限过宽 sshd 会直接拒绝。scp 适合少量文件，rsync 适合目录同步与断点续传。', NULL
FROM lesson l WHERE l.slug = 'linux-ssh-scp'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '密钥与同步',
       'ssh-keygen -t ed25519 -C "ada@laptop"
ssh-copy-id -i ~/.ssh/id_ed25519.pub app@10.0.0.8

# ~/.ssh/config 起别名
# Host prod
#   HostName 10.0.0.8
#   User app
#   IdentityFile ~/.ssh/id_ed25519
ssh prod

rsync -avz --delete ./dist/ app@10.0.0.8:/opt/app/dist/
scp app@10.0.0.8:/var/log/app.log ./app.log
', NULL
FROM lesson l WHERE l.slug = 'linux-ssh-scp'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '端口转发是本机调试利器',
       'ssh -L 13306:127.0.0.1:3306 prod 把远端的 MySQL 映射到本机，不用对公网开数据库端口。--delete 会删掉目标端多余文件，先加 -n 干跑一次看清楚要删什么。', NULL
FROM lesson l WHERE l.slug = 'linux-ssh-scp'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「端口不通」有三层可能：服务没监听（ss -lntp 看不到）、本机防火墙拦了（ufw/firewalld/iptables）、云厂商安全组没放行。按这个顺序查，比反复重启服务有效。容器场景还要多一层：docker 会自己写 iptables 规则，绕过 ufw。', NULL
FROM lesson l WHERE l.slug = 'linux-firewall'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '定位与放行',
       'ss -lntp | grep 8080          # 有没有进程在听、听在哪个地址
ss -lntp | grep 127.0.0.1     # 只听本地，外部当然连不上

# Ubuntu
sudo ufw status verbose
sudo ufw allow 8080/tcp

# RHEL 系
sudo firewall-cmd --list-ports
sudo firewall-cmd --add-port=8080/tcp --permanent && sudo firewall-cmd --reload

# 从外部验证
nc -vz 10.0.0.8 8080
', NULL
FROM lesson l WHERE l.slug = 'linux-firewall'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '只听 127.0.0.1 的坑',
       '服务配置里绑定地址写成 localhost 或 127.0.0.1，只接受本机连接，前面有没有 Nginx 决定它是否可用。容器内监听 127.0.0.1 更常见——容器外永远连不进去，必须监听 0.0.0.0。', NULL
FROM lesson l WHERE l.slug = 'linux-firewall'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '每个进程都以某个用户身份运行，权限判断看的是 UID/GID 而不是用户名。useradd 建用户、usermod -aG 加组、id 查看归属。sudo 按 /etc/sudoers 授权，用 visudo 编辑（会做语法检查），给具体命令而不是 ALL，减少误操作面。', NULL
FROM lesson l WHERE l.slug = 'linux-users-groups'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '用户与授权',
       'id app                         # uid、gid、附加组
sudo useradd -r -s /sbin/nologin app   # 服务账号，不允许登录
sudo usermod -aG docker app
sudo chown -R app:app /opt/codepath
sudo chmod 750 /opt/codepath

# sudoers 片段（用 visudo -f /etc/sudoers.d/app 编辑）
# app ALL=(root) NOPASSWD: /bin/systemctl restart codepath
', NULL
FROM lesson l WHERE l.slug = 'linux-users-groups'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '服务不要用 root 跑',
       '应用被攻破时进程权限就是攻击者的权限。用专用低权限用户 + 只给它需要的目录写权限。另外 chmod 777 不是「解决问题」，是把问题变成别人的问题。', NULL
FROM lesson l WHERE l.slug = 'linux-users-groups'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Debian 系用 apt（底層 dpkg，包格式 .deb），RHEL 系用 dnf/yum（底层 rpm）。装之前先 update 索引，装完确认版本；生产环境锁定版本，别让一次 update 把运行时升上去。第三方源要加 GPG key，否则 apt 会拒绝。', NULL
FROM lesson l WHERE l.slug = 'linux-package-mgr'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '常用命令对照',
       '# Debian / Ubuntu
sudo apt update && sudo apt install -y curl jq
apt list --installed | grep openjdk
sudo apt remove --purge nginx
dpkg -L nginx | head            # 这个包装了哪些文件

# RHEL / Rocky
sudo dnf install -y curl jq
rpm -qa | grep java
sudo dnf remove nginx
', NULL
FROM lesson l WHERE l.slug = 'linux-package-mgr'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '容器里别用包管理器装运行时',
       '镜像体积会翻几倍，还会把构建工具带进生产。运行时用官方基础镜像或 SDK 镜像的多阶段构建，包管理器只用来装系统级依赖（如字体、时区数据）。', NULL
FROM lesson l WHERE l.slug = 'linux-package-mgr'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'PATH 是一串用冒号分隔的目录，Shell 按顺序找可执行文件。登录 shell 读 /etc/profile 与 ~/.bash_profile，非登录交互 shell 读 ~/.bashrc，非交互脚本两个都不读。所以「我本地能跑、cron 跑不了」八成是环境变量没继承。', NULL
FROM lesson l WHERE l.slug = 'linux-env-profile'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '查看与设置',
       'echo $PATH | tr '':'' ''\n''         # 逐行看 PATH
export JAVA_HOME=/usr/lib/jvm/java-17
export PATH="$JAVA_HOME/bin:$PATH"

# 永久生效（bash）
echo ''export PATH="$HOME/.local/bin:$PATH"'' >> ~/.bashrc

# 脚本里显式设置，不依赖调用环境
env | sort | head
printenv JAVA_HOME
', NULL
FROM lesson l WHERE l.slug = 'linux-env-profile'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '不要往 /etc/profile 里塞应用配置',
       '那是所有用户所有 shell 的公共文件，改错会影响登录。应用配置用环境变量文件（systemd 的 EnvironmentFile、Docker 的 --env-file、Node 的 .env），与系统环境隔离。', NULL
FROM lesson l WHERE l.slug = 'linux-env-profile'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'systemd 管的服务日志进 journal，用 journalctl 按服务、时间、级别过滤；应用自己的日志一般在 /var/log 或应用目录。排查先定时间窗，再按 traceId 串起来，最后才看代码。', NULL
FROM lesson l WHERE l.slug = 'linux-log-analysis'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '按时间与关键字定位',
       'journalctl -u codepath --since "10 min ago" -p err
journalctl -u codepath --since "2026-12-01 09:00" --until "2026-12-01 10:00"
journalctl -u codepath -f

grep -n "9f3a1c" /var/log/app/*.log          # 按 traceId 串
awk ''/09:1[0-9]:/ && /ERROR/'' app.log | head -30

dmesg -T | tail -30                          # 内核日志（OOM 通常在这）
', NULL
FROM lesson l WHERE l.slug = 'linux-log-analysis'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'OOM 会先杀进程再留日志',
       '容器被 kill -9 且应用日志没有异常时，先查 dmesg 里的 Out of memory 和 docker inspect 的 OOMKilled。JVM 的内存上限要留出堆外与元空间，按容器限制的 75% 设 -Xmx。', NULL
FROM lesson l WHERE l.slug = 'linux-log-analysis'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '排查性能先分清是 CPU、内存、磁盘 IO 还是网络。uptime 看负载（load average 与核数比较才有意义），top 看谁在吃 CPU，vmstat 看上下文切换与 swap，iostat 看磁盘利用率与等待。', NULL
FROM lesson l WHERE l.slug = 'linux-perf-tools'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '四类资源快查',
       'uptime                                # 1/5/15 分钟负载
top -b -n1 -o %CPU | head -15         # CPU 排行
free -h && vmstat 1 5                 # 内存、si/so 是否有换页
iostat -xz 1 3                        # %util、await 高的盘
pidstat -d 1 3                        # 按进程看磁盘读写

# 网络
ss -s
sar -n DEV 1 3                        # 需要 sysstat
', NULL
FROM lesson l WHERE l.slug = 'linux-perf-tools'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'load 高不等于 CPU 忙',
       '大量 IO 等待或不可中断睡眠的进程也会把 load 拉高，这时 CPU 使用率可能很低。vmstat 里 r 列是运行队列、b 列是阻塞进程，b 高而 CPU 不高就是 IO 或锁的问题。', NULL
FROM lesson l WHERE l.slug = 'linux-perf-tools'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '值得脚本化的操作有三个特征：重复、步骤固定、出错代价高。写脚本的底线是 `set -euo pipefail`（遇错退出、未定义变量报错、管道错误不吞），加日志、加幂等、加 --dry-run，让它在生产上也能安全重跑。', NULL
FROM lesson l WHERE l.slug = 'linux-script-automation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '一个能上生产的骨架',
       '#!/usr/bin/env bash
set -euo pipefail

LOG=/var/log/deploy.log
DRY_RUN=0
for arg in "$@"; do
  [ "$arg" = "--dry-run" ] && DRY_RUN=1
done
log() { printf ''%s [%s] %s\n'' "$(date -Is)" "$1" "$2" | tee -a "$LOG"; }

run() {
  if [[ "$DRY_RUN" == "1" ]]; then
    log DRY "$*"
  else
    log RUN "$*"
    "$@"
  fi
}

main() {
  log INFO "开始部署"
  run rsync -a --delete ./dist/ /opt/app/dist/
  run systemctl restart codepath
  log INFO "完成"
}
main "$@"
', NULL
FROM lesson l WHERE l.slug = 'linux-script-automation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '管道里的失败默认被吞',
       'set -e 不管管道中间的命令，必须 set -o pipefail 才会让 `a | b` 中 a 失败也退出。脚本里读用户输入要判断是否交互（[[ -t 0 ]），否则 cron 环境下会卡住。', NULL
FROM lesson l WHERE l.slug = 'linux-script-automation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- —— 5. 知识点归属 ——
INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l JOIN knowledge_point kp ON kp.code = 'linux.cli'
WHERE l.slug IN ('linux-intro', 'linux-shell-session', 'linux-help-man', 'linux-fs-commands', 'linux-file-view', 'linux-find-grep', 'linux-permissions', 'linux-links-inode', 'linux-text-tools', 'linux-awk-sed', 'linux-pipe-script', 'linux-process', 'linux-signals', 'linux-systemd', 'linux-cron', 'linux-disk-usage', 'linux-tar-archive', 'linux-mount-fs', 'linux-network', 'linux-curl-http', 'linux-ssh-scp', 'linux-firewall', 'linux-users-groups', 'linux-package-mgr', 'linux-env-profile', 'linux-troubleshoot', 'linux-log-analysis', 'linux-perf-tools', 'linux-script-automation')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

-- —— 6. 课程摘要 ——
UPDATE course SET summary = '从 Shell 会话、文件权限到进程、网络与排障，把命令行变成日常开发与线上问题的第一工具',
       updated_at = CURRENT_TIMESTAMP
WHERE slug = 'linux-command-line';
