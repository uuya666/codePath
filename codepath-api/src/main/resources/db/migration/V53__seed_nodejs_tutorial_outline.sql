-- Node.js 教程大纲补全：8 章 38 节（新增 32 节）
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有 6 节课时保留 id 与 slug，只调整所属章节与排序

-- —— 1. 复用既有章节：改名并重排 ——
UPDATE chapter SET title = '运行机制与异步'
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = '运行时基础';

UPDATE chapter SET title = 'Web 服务与路由'
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = 'HTTP 服务';

UPDATE chapter SET title = '进程、打包与数据'
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = '数据与稳定性';

-- —— 2. 章节：补齐 8 章并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '上手与工具', 1 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '上手与工具');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = '上手与工具' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '运行机制与异步', 2 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '运行机制与异步');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = '运行机制与异步' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '模块与内置对象', 3 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '模块与内置对象');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = '模块与内置对象' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '流与文件', 4 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '流与文件');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = '流与文件' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Web 服务与路由', 5 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Web 服务与路由');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = 'Web 服务与路由' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Express 与 API', 6 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Express 与 API');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = 'Express 与 API' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '包管理与工程化', 7 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '包管理与工程化');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = '包管理与工程化' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '进程、打包与数据', 8 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '进程、打包与数据');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics') AND title = '进程、打包与数据' AND sort_order <> 8;

-- —— 3. 新增课时 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-concepts', 'Node.js 是什么、适合做什么', 1,
       'https://nodejs.org/en/learn/getting-started/introduction-to-nodejs',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上手与工具'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-concepts');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-install', '安装、版本与 PATH', 2,
       'https://nodejs.org/en/download',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上手与工具'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-install');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-vscode', 'VS Code 调试与工程配置', 3,
       'https://code.visualstudio.com/docs/nodejs/nodejs-debugging',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上手与工具'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-vscode');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-nvm', 'NVM 多版本管理', 4,
       'https://github.com/nvm-sh/nvm',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上手与工具'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-nvm');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-first-app', '创建第一个应用', 5,
       'https://nodejs.org/en/learn/getting-started/quick-start',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上手与工具'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-first-app');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-repl', 'REPL 与命令行实验', 6,
       'https://nodejs.org/en/learn/command-line/how-to-use-the-nodejs-repl',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上手与工具'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-repl');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-arch', '工作机制：单线程、事件驱动与 libuv', 1,
       'https://nodejs.org/en/learn/asynchronous-work/overview-of-blocking-vs-non-blocking',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运行机制与异步'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-arch');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-callback', '回调函数与 error-first 约定', 3,
       'https://nodejs.org/en/learn/asynchronous-work/javascript-asynchronous-programming-and-callbacks',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运行机制与异步'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-callback');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-promise', 'Promise 的状态与组合', 4,
       'https://nodejs.org/en/learn/asynchronous-work/discover-promises-in-nodejs',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运行机制与异步'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-promise');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-async-await', 'async/await 写法与陷阱', 5,
       'https://nodejs.org/en/learn/asynchronous-work/javascript-async-await-tutorial',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运行机制与异步'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-async-await');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-functions', '函数、闭包与回调风格', 7,
       'https://nodejs.org/en/learn/getting-started/javascript-and-nodejs',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运行机制与异步'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-functions');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-module-import', '模块导入：require 与 import', 2,
       'https://nodejs.org/api/esm.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模块与内置对象'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-module-import');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-globals', '全局对象与 process', 3,
       'https://nodejs.org/api/globals.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模块与内置对象'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-globals');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-builtin-tools', '常用工具：console 与调试', 4,
       'https://nodejs.org/api/console.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模块与内置对象'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-builtin-tools');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-util', 'util 模块：promisify 与 inspect', 5,
       'https://nodejs.org/api/util.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模块与内置对象'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-util');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-event-emitter', 'EventEmitter 与自定义事件', 6,
       'https://nodejs.org/api/events.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模块与内置对象'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-event-emitter');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-buffer', 'Buffer 与二进制数据', 7,
       'https://nodejs.org/api/buffer.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模块与内置对象'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-buffer');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-stream', 'Stream 四种流与背压', 1,
       'https://nodejs.org/api/stream.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流与文件'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-stream');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-fs', '文件系统：fs 与 fs/promises', 2,
       'https://nodejs.org/api/fs.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流与文件'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-fs');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-builtin-modules', '内置模块地图', 3,
       'https://nodejs.org/api/',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '流与文件'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-builtin-modules');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-routing', '路由：URL 解析与分发', 2,
       'https://nodejs.org/api/url.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Web 服务与路由'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-routing');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-get-post', 'GET/POST 请求与请求体解析', 3,
       'https://nodejs.org/api/http.html#class-httpincomingmessage',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Web 服务与路由'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-get-post');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-app', '应用结构：分层与配置', 4,
       'https://nodejs.org/en/learn/getting-started/nodejs-with-typescript',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Web 服务与路由'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-app');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-simple-app', '构建一个简单应用：待办清单', 5,
       'https://nodejs.org/en/learn/getting-started/quick-start',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Web 服务与路由'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-simple-app');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-restful', 'RESTful API 设计与实现', 2,
       'https://expressjs.com/en/guide/routing.html#route-methods',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Express 与 API'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-restful');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-quiz', '自测：Node.js 高频考点', 3,
       'https://nodejs.org/en/learn',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Express 与 API'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-quiz');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-npm', 'NPM：依赖、脚本与锁文件', 1,
       'https://docs.npmjs.com/cli/v10',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '包管理与工程化'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-npm');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-pnpm', 'PNPM 与 workspace', 2,
       'https://pnpm.io/motivation',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '包管理与工程化'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-pnpm');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-npx', 'npx 与一次性命令', 3,
       'https://docs.npmjs.com/cli/v10/commands/npx',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '包管理与工程化'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-npx');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-cluster', '多进程：cluster 与 worker_threads', 1,
       'https://nodejs.org/api/cluster.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进程、打包与数据'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-cluster');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-package', '打包与部署：JXcore 的现代替代', 2,
       'https://nodejs.org/api/single-executable-applications.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进程、打包与数据'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-package');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-mongodb', 'Node.js 与 MongoDB', 4,
       'https://www.mongodb.com/docs/drivers/node/current/',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进程、打包与数据'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-mongodb');

-- —— 4. 既有课时重新定位 ——
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'nodejs-server-basics' AND ch.title = '运行机制与异步'), sort_order = 2
WHERE slug = 'node-async-errors' AND course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'nodejs-server-basics' AND ch.title = '运行机制与异步'), sort_order = 6
WHERE slug = 'node-event-loop' AND course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'nodejs-server-basics' AND ch.title = '模块与内置对象'), sort_order = 1
WHERE slug = 'node-modules' AND course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'nodejs-server-basics' AND ch.title = 'Web 服务与路由'), sort_order = 1
WHERE slug = 'node-http-server' AND course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'nodejs-server-basics' AND ch.title = 'Express 与 API'), sort_order = 1
WHERE slug = 'node-express' AND course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics');

UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id WHERE co.slug = 'nodejs-server-basics' AND ch.title = '进程、打包与数据'), sort_order = 3
WHERE slug = 'node-db-pool' AND course_id = (SELECT id FROM course WHERE slug = 'nodejs-server-basics');

-- —— 5. 章节内容块 ——
-- 上手与工具 / Node.js 是什么、适合做什么
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Node.js 是「把 V8 引擎搬到服务端」的运行时：JavaScript 语法由 V8 编译执行，IO、网络、文件这些系统调用交给 libuv。它的特点不是「JS 跑在服务器上」这么简单，而是单线程事件驱动 + 非阻塞 IO——一个线程靠事件循环同时照看几千个连接。', NULL
FROM lesson l WHERE l.slug = 'node-concepts'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '最小可运行程序',
       'const http = require(''node:http'');

const server = http.createServer((req, res) => {
  res.writeHead(200, { ''Content-Type'': ''application/json'' });
  res.end(JSON.stringify({ ok: true, url: req.url }));
});

server.listen(3000, () => console.log(''http://localhost:3000''));
', NULL
FROM lesson l WHERE l.slug = 'node-concepts'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '适用边界比语法更重要',
       'IO 密集（HTTP 服务、BFF、网关、脚本、CLI、SSR）是 Node 的主场；纯 CPU 密集（图像编码、大矩阵运算）会堵死事件循环，要么丢给 worker_threads，要么干脆换语言。判断标准就一句：这个任务的时间花在等 IO 还是算 CPU。', NULL
FROM lesson l WHERE l.slug = 'node-concepts'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 上手与工具 / 安装、版本与 PATH
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '版本线只有两条：LTS（偶数版本，维护 30 个月）与 Current（奇数版本，尝鲜用）。生产与团队协作统一用 LTS；安装方式有三种——官网安装包、系统包管理器、nvm，同一个机器上只保留一种，混装最常见的后果是 PATH 里指向了旧版本。', NULL
FROM lesson l WHERE l.slug = 'node-install'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '安装后先自检',
       '# 三个版本号都要看：node、npm、以及 npx 是否可用
node -v
npm -v
npx --version

# 确认实际执行的是哪一个（多版本混装时这里最先暴露问题）
which node
which npm

# 项目约定的运行时版本写进 package.json 与 .nvmrc
# "engines": { "node": ">=20.11 <23" }
', NULL
FROM lesson l WHERE l.slug = 'node-install'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '版本不一致的典型症状',
       '报「Unsupported engine」「SyntaxError: Unexpected token ?」基本就是运行时比代码老。另外全局安装的 CLI（eslint、pm2）会跟 node 版本绑定，切版本后全局包要重装，否则报 MODULE_NOT_FOUND。', NULL
FROM lesson l WHERE l.slug = 'node-install'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 上手与工具 / VS Code 调试与工程配置
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'VS Code 的 Node 调试靠 launch.json：指定入口文件、参数、环境变量，就能打断点单步。比调试更值得先配好的是保存即格式化（Prettier）与静态检查（ESLint），这两样能把一半的低级错误挡在提交前。', NULL
FROM lesson l WHERE l.slug = 'node-vscode'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'json', '.vscode/launch.json',
       '{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "node",
      "request": "launch",
      "name": "调试当前文件",
      "program": "src/index.js",
      "env": { "NODE_ENV": "development" },
      "skipFiles": ["<node_internals>/**"]
    }
  ]
}
', NULL
FROM lesson l WHERE l.slug = 'node-vscode'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '断点打不进已经启动的进程',
       '连不上多半是端口没开：`node --inspect-brk=9229 app.js` 再在 VS Code 里 attach。另外 launch.json 里的路径是相对工作区根目录的，配错就是「调试器已连接但程序没停」，先确认 program 指向真实入口。', NULL
FROM lesson l WHERE l.slug = 'node-vscode'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 上手与工具 / NVM 多版本管理
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'nvm 不装第二个 node，而是把每个版本放在独立目录，通过改写 PATH 指向当前版本。于是「项目 A 要 18、项目 B 要 22」可以共存；配合 .nvmrc，进目录 nvm use 就切过去。', NULL
FROM lesson l WHERE l.slug = 'node-nvm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '版本切换与项目约定',
       'nvm install --lts
nvm install 20.11.1
nvm ls

# 项目根目录放 .nvmrc，内容只写版本号
echo "20.11.1" > .nvmrc
nvm use            # 读取 .nvmrc
nvm alias default 20.11.1
', NULL
FROM lesson l WHERE l.slug = 'node-nvm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'Windows 与 shell 的差异',
       'Windows 上是独立的 nvm-windows，命令是 nvm install 20.11.1 / nvm use 20.11.1，没有 --lts 这类参数。切换版本后 node_modules 里的原生模块（node-gyp 编译的）要重装，否则 ABI 不匹配报错。', NULL
FROM lesson l WHERE l.slug = 'node-nvm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 上手与工具 / 创建第一个应用
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '一个 Node 应用的最小构成是 package.json（名字、入口、脚本、依赖）加上入口文件。先 npm init，再决定模块格式：新项目建议 "type": "module" 直接写 ESM，老库生态还在 CommonJS 时再回退。', NULL
FROM lesson l WHERE l.slug = 'node-first-app'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '带路由的最小服务',
       'import { createServer } from ''node:http'';

const server = createServer((req, res) => {
  if (req.method === ''GET'' && req.url === ''/health'') {
    res.writeHead(200, { ''Content-Type'': ''text/plain'' });
    return res.end(''ok'');
  }
  res.writeHead(404).end();
});

const port = Number(process.env.PORT || 3000);
server.listen(port, () => console.log(''listening on '' + port));
', NULL
FROM lesson l WHERE l.slug = 'node-first-app'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '热重载别用 nodemon 了',
       'Node 18.11 起自带 `node --watch app.js`，改动后自动重启；8.0 时代的 nodemon 只在新项目不熟时才会装。另外 package.json 里记得写 "scripts": { "dev": "node --watch app.js" }，别让同事靠记忆敲命令。', NULL
FROM lesson l WHERE l.slug = 'node-first-app'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 上手与工具 / REPL 与命令行实验
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'REPL 是 Read-Eval-Print-Loop，直接敲 node 就进。它适合验证一个 API 的行为、试正则、看 Buffer 编码结果，不适合写超过十行的逻辑。node -e 与 node -p 则是「一次性执行」的两把快刀。', NULL
FROM lesson l WHERE l.slug = 'node-repl'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '三种实验方式',
       '# 交互式：支持顶层 await、.help 查看内置命令
node
> await fetch("https://example.com").then(r => r.status)

# 直接执行一段代码
node -e "console.log(process.version)"

# 求值并打印（适合算数、解析 JSON）
node -p "JSON.stringify({a:1}, null, 2)"
', NULL
FROM lesson l WHERE l.slug = 'node-repl'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'REPL 里最容易误判的两件事',
       '一是 require 有缓存，改了模块再 require 拿到的还是旧对象，要删缓存或用 ESM 动态 import 带查询串；二是 REPL 的顶层 this 与模块作用域不同，模块里顶层的 this 是 module.exports，REPL 里不是。', NULL
FROM lesson l WHERE l.slug = 'node-repl'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 运行机制与异步 / 工作机制：单线程、事件驱动与 libuv
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Node 的「单线程」指的是 JavaScript 执行线程只有一个，不是说整个进程只有一个线程：libuv 维护了一个线程池处理文件、DNS、加密等操作，网络 IO 走 epoll/kqueue 的事件通知。所以同步代码一旦阻塞，所有已连接的请求都会排队等它。', NULL
FROM lesson l WHERE l.slug = 'node-arch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '阻塞与非阻塞的差别',
       'import { readFile, readFileSync } from ''node:fs'';

// 阻塞：整个事件循环停在这里，其它请求全部排队
const a = readFileSync(''big.json'', ''utf8'');

// 非阻塞：交给 libuv 线程池，回调里拿结果
readFile(''big.json'', ''utf8'', (err, b) => {
  if (err) throw err;
  console.log(b.length);
});

console.log(''这一行会先打印'');
', NULL
FROM lesson l WHERE l.slug = 'node-arch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'CPU 密集是这套模型的死穴',
       '死循环、超大 JSON.parse、同步加密都会把事件循环钉住，表现为「服务没挂但所有请求超时」。排查看 eventLoopUtilization 或 --prof；解决用 worker_threads，而不是加机器。', NULL
FROM lesson l WHERE l.slug = 'node-arch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 运行机制与异步 / 回调函数与 error-first 约定
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Node 的经典回调约定是 error-first：回调的第一个参数是错误对象，成功时为 null，其余参数才是结果。这条约定让错误必须被显式处理，也带来了著名的回调地狱——嵌套三层以上就无法维护。', NULL
FROM lesson l WHERE l.slug = 'node-callback'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', 'error-first 与地狱的形状',
       'import { readFile } from ''node:fs'';

readFile(''a.txt'', ''utf8'', (err, a) => {
  if (err) return console.error(err);
  readFile(''b.txt'', ''utf8'', (err2, b) => {
    if (err2) return console.error(err2);
    readFile(''c.txt'', ''utf8'', (err3, c) => {
      if (err3) return console.error(err3);
      console.log(a + b + c);   // 每加一个文件就多一层
    });
  });
});
', NULL
FROM lesson l WHERE l.slug = 'node-callback'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '回调里 throw 抓不到',
       '回调由事件循环调用，外层 try/catch 包不住它，抛出的异常会变成 uncaughtException 并结束进程。另外回调风格 API 可以直接 util.promisify 包一层改成 Promise，别再手写嵌套。', NULL
FROM lesson l WHERE l.slug = 'node-callback'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 运行机制与异步 / Promise 的状态与组合
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Promise 只有三种状态：pending、fulfilled、rejected，一旦落定不可更改。它的价值不只是「写法好看」，而是把异步结果变成可以传递的值——于是能组合：all 全等、allSettled 全收、race 抢先、any 抢成功。', NULL
FROM lesson l WHERE l.slug = 'node-promise'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '四种组合的语义差别',
       'const tasks = [
  fetch(''https://a.example/1'').then((r) => r.json()),
  fetch(''https://b.example/2'').then((r) => r.json()),
];

await Promise.all(tasks);          // 任一失败即整体 reject
await Promise.allSettled(tasks);   // 全部等完，返回 status 与 value/reason
await Promise.race(tasks);         // 第一个落定的（成功或失败）
await Promise.any(tasks);          // 第一个成功的，全失败才 reject
', NULL
FROM lesson l WHERE l.slug = 'node-promise'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '未处理的 rejection 会杀进程',
       'Node 15 起未捕获的 Promise rejection 默认让进程退出（unhandled-rejections=throw），这在常驻服务里等于一次线上抖动。用 allSettled 收结果，或者在进程级监听 unhandledRejection 记录后退出，别静默吞掉。', NULL
FROM lesson l WHERE l.slug = 'node-promise'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 运行机制与异步 / async/await 写法与陷阱
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'async 函数永远返回 Promise，await 只是等它落定的语法糖：底层还是 Promise，只是把 then 链写成了顺序代码。最容易写错的地方是「本来能并行却写成串行」——循环里一行一个 await，耗时就是所有请求之和。', NULL
FROM lesson l WHERE l.slug = 'node-async-await'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '串行与并行',
       '// 串行：总耗时是三次之和
for (const id of ids) {
  const user = await getUser(id);
  results.push(user);
}

// 并行：总耗时约等于最慢的那一次
const results2 = await Promise.all(ids.map((id) => getUser(id)));

// 有限并发：每批 5 个，避免把下游打挂
const chunks = [];
for (let i = 0; i < ids.length; i += 5) chunks.push(ids.slice(i, i + 5));
for (const chunk of chunks) {
  await Promise.all(chunk.map((id) => getUser(id)));
}
', NULL
FROM lesson l WHERE l.slug = 'node-async-await'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '最贵的一个 bug：忘记 await',
       '函数调用了却没 await，错误不会抛到这里，异常变成 unhandledRejection，业务上表现为「偶发数据没写进去」。ESLint 的 no-floating-promises 规则能静态抓出这类问题，值得在项目里开启。', NULL
FROM lesson l WHERE l.slug = 'node-async-await'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 运行机制与异步 / 函数、闭包与回调风格
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Node 里的函数就是普通 JS 函数，但被两个场景放大：一是回调——函数作为参数在稍后被调用；二是模块作用域——每个文件是一个闭包，顶层变量不会泄漏到全局。理解这两点，很多「为什么这里拿不到值」就通了。', NULL
FROM lesson l WHERE l.slug = 'node-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '闭包缓存与 this 丢失',
       'function createCache() {
  const store = new Map();
  return (key, fn) => {
    if (!store.has(key)) store.set(key, fn());
    return store.get(key);
  };
}

const cache = createCache();
cache(''a'', () => 42);

const counter = {
  n: 0,
  inc() { this.n += 1; },
};
setTimeout(counter.inc, 0);            // this 丢失，n 不变
setTimeout(() => counter.inc(), 0);    // 箭头函数包一层才正确
', NULL
FROM lesson l WHERE l.slug = 'node-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '参数与默认值的两个细节',
       '默认参数只在 undefined 时生效，传 null 不会触发默认值；剩余参数 ...args 是数组，arguments 是类数组且箭头函数里没有。给回调传参时优先用箭头函数，避免 this 与 arguments 被意外改写。', NULL
FROM lesson l WHERE l.slug = 'node-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 模块与内置对象 / 模块导入：require 与 import
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'require 是运行时同步解析，import 是静态解析、加载前就确定依赖图。这让 ESM 能做事先优化，也带来一堆差异：ESM 必须写扩展名、默认严格模式、没有 __dirname，且导入的是「活绑定」而不是拷贝。', NULL
FROM lesson l WHERE l.slug = 'node-module-import'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', 'ESM 常用写法',
       'import { readFile } from ''node:fs/promises'';
import path from ''node:path'';
import pkg from ''./package.json'' with { type: ''json'' };

// ESM 里没有 __dirname，用 import.meta.url 换算
const here = path.dirname(new URL(import.meta.url).pathname);

// 需要加载 CommonJS 包时用默认导入
import lodash from ''lodash'';

// 反过来在 CJS 里加载 ESM 只能动态 import
const mod = await import(''./esm-only.mjs'');
', NULL
FROM lesson l WHERE l.slug = 'node-module-import'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '三个高频报错',
       '「Cannot use import statement outside a module」是缺 "type": "module" 或文件后缀不是 .mjs；「ERR_MODULE_NOT_FOUND」多半是相对路径没写扩展名；「__dirname is not defined」按上面的 import.meta.url 改。', NULL
FROM lesson l WHERE l.slug = 'node-module-import'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 模块与内置对象 / 全局对象与 process
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Node 的全局对象不多：global（相当于浏览器 window）、process、Buffer、以及 console、setTimeout 这类。真正天天用的是 process——环境变量、命令行参数、工作目录、退出码都在它身上。', NULL
FROM lesson l WHERE l.slug = 'node-globals'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', 'process 的常用面',
       'console.log(process.version);        // 运行时版本
console.log(process.env.NODE_ENV);   // 环境变量永远是字符串
console.log(process.argv.slice(2));  // 命令行参数（前两个是 node 与脚本路径）
console.log(process.cwd());          // 当前工作目录，不是脚本所在目录

process.on(''SIGTERM'', () => {
  server.close(() => process.exit(0));
});

process.exitCode = 1;                // 比 process.exit 安全：让事件循环自然结束
', NULL
FROM lesson l WHERE l.slug = 'node-globals'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'exit 与 exitCode 的区别',
       'process.exit() 立刻终止，正在写的日志、未 flush 的 stdout、未提交的事务都会被截断；exitCode 只设置退出码，等事件循环空了再退。服务关停流程里一律用后者，并配合 close 回调。', NULL
FROM lesson l WHERE l.slug = 'node-globals'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 模块与内置对象 / 常用工具：console 与调试
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'console 不只是 log：time/timeEnd 计时、table 打表格、group 分组、trace 打调用栈、count 计数。看对象时默认只展开两层，深了就用 util.inspect 指定 depth，或直接 JSON.stringify。', NULL
FROM lesson l WHERE l.slug = 'node-builtin-tools'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', 'console 的实用方法',
       'console.time(''query'');
await db.query(''SELECT 1'');
console.timeEnd(''query'');       // query: 12.345ms

console.table([{ id: 1, name: ''ada'' }, { id: 2, name: ''linus'' }]);

console.group(''request'');
console.log(''path'', req.url);
console.groupEnd();

console.count(''hit'');
', NULL
FROM lesson l WHERE l.slug = 'node-builtin-tools'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '生产日志不要直接 console',
       'console.log 写 stdout 是同步阻塞的，量大时明显拖慢请求；也拿不到级别、时间戳、追踪 ID。生产用 pino 这类结构化 logger，把级别与上下文带上，console 只留给本地调试。', NULL
FROM lesson l WHERE l.slug = 'node-builtin-tools'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 模块与内置对象 / util 模块：promisify 与 inspect
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'util 是「工具的工具」：把回调 API 转成 Promise（promisify）、把对象打印成可读字符串（inspect）、类型判断（types）、继承（inherits）、标记废弃（deprecate）。老模块迁移到 async/await 时，promisify 是最省事的一步。', NULL
FROM lesson l WHERE l.slug = 'node-util'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', 'promisify 与自定义',
       'import { promisify, inspect, types } from ''node:util'';
import { exec } from ''node:child_process'';

const execAsync = promisify(exec);
const { stdout } = await execAsync(''git rev-parse HEAD'');

// 自定义 promisify 行为（需要特殊处理返回值的库）
function readPair(a, b, cb) { cb(null, [a, b]); }
readPair[Symbol.for(''nodejs.util.promisify.custom'')] =
  async (a, b) => [a, b];

console.log(inspect({ a: { b: { c: 1 } } }, { depth: 5 }));
console.log(types.isPromise(Promise.resolve()));
', NULL
FROM lesson l WHERE l.slug = 'node-util'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'promisify 的前提',
       '被包装的函数必须满足「回调是最后一个参数 + error-first」。有些库的回调签名不是这样（比如带 options 在最后），promisify 会静默出错，这时老老实实自己包一层 Promise 更可靠。', NULL
FROM lesson l WHERE l.slug = 'node-util'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 模块与内置对象 / EventEmitter 与自定义事件
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'EventEmitter 是 Node 的发布订阅原语：on 注册、emit 触发、once 只触发一次、off 移除。http 的 request、stream 的 data 都是它。业务里用它做解耦（下单后发事件，积分、通知各自监听），但要小心内存与顺序。', NULL
FROM lesson l WHERE l.slug = 'node-event-emitter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '自定义事件与 error 约定',
       'import { EventEmitter } from ''node:events'';

class OrderService extends EventEmitter {
  pay(id) {
    // ... 业务逻辑
    this.emit(''paid'', { id, at: Date.now() });
  }
}

const svc = new OrderService();
svc.on(''paid'', (e) => console.log(''积分 +1'', e.id));
svc.once(''paid'', () => console.log(''只执行一次''));
svc.on(''error'', (err) => console.error(''兜底'', err.message));
svc.pay(''o-1'');
', NULL
FROM lesson l WHERE l.slug = 'node-event-emitter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'error 事件没有监听器会抛',
       'EventEmitter 对 error 有特殊约定：emit(''error'') 时若没有监听器，会直接抛出并结束进程。另外默认超过 10 个监听器就告警，说明可能有泄漏——用 setMaxListeners 调大只是掩盖问题，先查是不是每次请求都 on 了一次。', NULL
FROM lesson l WHERE l.slug = 'node-event-emitter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 模块与内置对象 / Buffer 与二进制数据
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Buffer 是定长的字节数组（Uint8Array 的子类），用来处理 TCP 数据、文件内容、图片、加密结果。字符串只是它的一种视图：转换必须指定编码，默认 utf8，乱码几乎都是两端编码不一致造成的。', NULL
FROM lesson l WHERE l.slug = 'node-buffer'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', 'Buffer 的基本操作',
       'import { Buffer } from ''node:buffer'';

const b = Buffer.from(''你好'', ''utf8'');
console.log(b.length);            // 6，一个汉字 3 字节
console.log(b.toString(''hex''));  // e4bda0e5a5bd

const head = Buffer.alloc(4);
head.writeUInt32BE(1024, 0);      // 大端写长度

const merged = Buffer.concat([head, b]);
console.log(merged.subarray(0, 4).readUInt32BE(0));
', NULL
FROM lesson l WHERE l.slug = 'node-buffer'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '两个隐蔽的坑',
       '一是 slice/subarray 共享同一块内存，改切片会改原 Buffer；要独立副本用 Buffer.from(buf)。二是 Buffer.from(string) 与 new Buffer() 不同——后者已废弃，而且不校验长度会带来安全问题。大文件不要整块读进 Buffer。', NULL
FROM lesson l WHERE l.slug = 'node-buffer'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 流与文件 / Stream 四种流与背压
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '流把数据切成块处理，内存占用与文件大小无关，这是它相对 readFile 的核心优势。四种形态：可读（Readable）、可写（Writable）、双工（Duplex）、转换（Transform）。pipe 会自动处理背压：下游写不过来时先暂停上游。', NULL
FROM lesson l WHERE l.slug = 'node-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', 'pipeline 复制并压缩',
       'import { createReadStream, createWriteStream } from ''node:fs'';
import { createGzip } from ''node:zlib'';
import { pipeline } from ''node:stream/promises'';

await pipeline(
  createReadStream(''access.log''),
  createGzip(),
  createWriteStream(''access.log.gz''),
);
console.log(''done'');
', NULL
FROM lesson l WHERE l.slug = 'node-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '用 pipeline 而不是手写 pipe',
       '手动 pipe 不会传递错误：中间某一环出错，其它环节不会关闭，句柄泄漏、进程不退。stream.pipeline（或 promises 版）负责在任意一环失败时销毁全部流并把错误抛出来，这是唯一推荐写法。', NULL
FROM lesson l WHERE l.slug = 'node-stream'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 流与文件 / 文件系统：fs 与 fs/promises
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'fs 有三套 API：回调版（fs.readFile）、同步版（readFileSync）、Promise 版（fs/promises）。服务端代码默认用 Promise 版；同步版只适合启动时读配置这种一次性场景，放在请求处理里就是灾难。', NULL
FROM lesson l WHERE l.slug = 'node-fs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '读写与原子替换',
       'import { mkdir, readFile, writeFile, rename, rm } from ''node:fs/promises'';
import path from ''node:path'';

const dir = path.join(process.cwd(), ''data'');
await mkdir(dir, { recursive: true });

// 先写临时文件再 rename：同分区下是原子操作，读方不会看到半个文件
const tmp = path.join(dir, ''.config.tmp'');
await writeFile(tmp, JSON.stringify({ port: 3000 }), { mode: 0o600 });
await rename(tmp, path.join(dir, ''config.json''));

const raw = await readFile(path.join(dir, ''config.json''), ''utf8'');
console.log(JSON.parse(raw));
', NULL
FROM lesson l WHERE l.slug = 'node-fs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '路径与权限',
       '拼接路径一律用 path.join，别手写斜杠（Windows 上是反斜杠）；相对路径参照的是 process.cwd() 而不是脚本位置。写敏感文件带 mode 0o600，临时文件放在同一分区才能保证 rename 原子。', NULL
FROM lesson l WHERE l.slug = 'node-fs'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 流与文件 / 内置模块地图
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Node 内置模块都以 node: 前缀引入（node:fs、node:path），加前缀能避免被同名第三方包劫持。日常用得最多的是 path、os、url、crypto、child_process 五个，剩下的按需查文档即可，不必背 API。', NULL
FROM lesson l WHERE l.slug = 'node-builtin-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常用内置模块',
       '| 模块 | 主要用途 | 备注 |
| --- | --- | --- |
| node:path | 路径拼接、解析、扩展名 | 跨平台必用，别手拼斜杠 |
| node:os | CPU、内存、平台信息 | 决定并发数的常用依据 |
| node:url | URL 解析与构造 | fileURLToPath 转换本地路径 |
| node:crypto | 哈希、HMAC、随机数 | 密码用 scrypt 或 argon2 |
| node:child_process | 起子进程执行命令 | 注意参数注入 |
| node:worker_threads | 真正的多线程 | CPU 密集任务首选 |
', NULL
FROM lesson l WHERE l.slug = 'node-builtin-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'child_process 的两个坑',
       '把用户输入拼进 exec 的命令串等于送一个 RCE；必须走 execFile 传参数数组，或用 spawn 且不经过 shell。另外 path.join 与 path.resolve 不同：前者只是拼接，后者会从根目录开始解析绝对路径。', NULL
FROM lesson l WHERE l.slug = 'node-builtin-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- Web 服务与路由 / 路由：URL 解析与分发
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '路由就是「方法 + 路径」到处理函数的映射。原生 http 只给你 req.url 字符串，分发要自己做：解析路径、匹配规则、区分 404 与 405，并把路径参数抽出来。', NULL
FROM lesson l WHERE l.slug = 'node-routing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '一张路由表',
       'import { createServer } from ''node:http'';

const routes = {
  ''GET /users'': () => ({ list: [] }),
  ''GET /health'': () => ({ ok: true }),
};

createServer((req, res) => {
  const { pathname } = new URL(req.url, ''http://localhost'');
  const key = req.method + '' '' + pathname;
  const handler = routes[key];

  if (!handler) {
    const allowed = Object.keys(routes).some((k) => k.endsWith('' '' + pathname));
    res.writeHead(allowed ? 405 : 404).end();
    return;
  }
  res.writeHead(200, { ''Content-Type'': ''application/json'' });
  res.end(JSON.stringify(handler()));
}).listen(3000);
', NULL
FROM lesson l WHERE l.slug = 'node-routing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '路径参数要先解码',
       'pathname 里含 %2e%2e 这类编码，直接拿来拼文件路径就是目录穿越漏洞；用 decodeURIComponent 后必须再校验是否落在允许目录内。匹配顺序也要注意：先精确、再前缀、最后通配，别让通配路由抢走静态资源。', NULL
FROM lesson l WHERE l.slug = 'node-routing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- Web 服务与路由 / GET/POST 请求与请求体解析
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'GET 的参数在查询串里（req.url 的 ? 之后），POST 的参数在请求体里。请求体是流，不会自动变成对象：必须自己收集数据块、判断 Content-Type、限制大小，否则一个几百兆的请求就能打爆内存。', NULL
FROM lesson l WHERE l.slug = 'node-get-post'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '安全的 JSON body 解析',
       'async function readJson(req, limit = 1024 * 1024) {
  let size = 0;
  const chunks = [];
  for await (const chunk of req) {
    size += chunk.length;
    if (size > limit) throw new Error(''payload too large'');
    chunks.push(chunk);
  }
  const text = Buffer.concat(chunks).toString(''utf8'');
  return text ? JSON.parse(text) : {};
}

// 查询串用 URLSearchParams，别自己 split(''&'')
const q = new URL(req.url, ''http://x'').searchParams;
console.log(q.get(''page''));
', NULL
FROM lesson l WHERE l.slug = 'node-get-post'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '三个必须做的事',
       '一是限制体积（上面的 limit），二是校验 Content-Type 再看 JSON.parse，三是 JSON.parse 失败返回 400 而不是让异常冒到进程级。表单提交则按 application/x-www-form-urlencoded 用 URLSearchParams 解析，别按 JSON 处理。', NULL
FROM lesson l WHERE l.slug = 'node-get-post'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- Web 服务与路由 / 应用结构：分层与配置
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '能跑的小脚本和能维护的服务差在结构：路由只负责解析与校验，服务层放业务，仓储层碰数据库；配置从环境变量来并在启动时校验；进程收到 SIGTERM 时先停止收新请求再退出。', NULL
FROM lesson l WHERE l.slug = 'node-app'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '配置校验与优雅关闭',
       'import { createServer } from ''node:http'';

const port = Number(process.env.PORT);
if (!Number.isInteger(port) || port <= 0) {
  throw new Error(''PORT 未配置或不是正整数'');
}

const server = createServer(app);
server.listen(port);

async function shutdown(signal) {
  console.log(''收到 '' + signal + ''，停止接收新请求'');
  server.close(async () => {
    await pool.end();
    process.exit(0);
  });
  setTimeout(() => process.exit(1), 10_000).unref();
}

process.on(''SIGTERM'', () => shutdown(''SIGTERM''));
process.on(''SIGINT'', () => shutdown(''SIGINT''));
', NULL
FROM lesson l WHERE l.slug = 'node-app'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '配置错就启动失败',
       '缺失的关键配置要在启动时报错，而不是等到第一个请求才 500。另外别忘了给关闭流程加超时：连接池里有卡住的查询时，server.close 可能永远等不到回调。', NULL
FROM lesson l WHERE l.slug = 'node-app'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- Web 服务与路由 / 构建一个简单应用：待办清单
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '把前面几节拼起来：一张路由表、一个内存仓储、一套 JSON 响应约定，就是能跑的 CRUD。这个例子的价值在于看清「框架帮你做了什么」——Express 只是把路由匹配、body 解析、错误处理封装好了。', NULL
FROM lesson l WHERE l.slug = 'node-simple-app'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '内存版 CRUD',
       'const todos = new Map();
let seq = 1;

export function list() {
  return [...todos.values()];
}

export function create(title) {
  const todo = { id: seq++, title, done: false };
  todos.set(todo.id, todo);
  return todo;
}

export function toggle(id) {
  const todo = todos.get(Number(id));
  if (!todo) return null;
  todo.done = !todo.done;
  return todo;
}
', NULL
FROM lesson l WHERE l.slug = 'node-simple-app'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '演示与生产的差距',
       '内存仓储重启即清空、多进程不共享，只适合演示。真要做下去，下一步是换成数据库、给 title 加长度校验、把 id 从自增换成 UUID，并把错误响应统一成 { code, message } 结构。', NULL
FROM lesson l WHERE l.slug = 'node-simple-app'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- Express 与 API / RESTful API 设计与实现
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'REST 的核心不是「用 JSON」，而是资源化 + 用 HTTP 语义表达动作：GET 查、POST 建、PUT 全量替换、PATCH 局部改、DELETE 删。路径用名词复数，状态码说清结果，列表接口带分页元信息。', NULL
FROM lesson l WHERE l.slug = 'node-restful'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '资源路由与错误中间件',
       'import express from ''express'';
const app = express();
app.use(express.json());

app.get(''/api/todos'', (req, res) => {
  const page = Number(req.query.page || 1);
  const size = Math.min(Number(req.query.size || 20), 100);
  res.json({ total, page, size, items: pageItems });
});

app.post(''/api/todos'', (req, res) => {
  if (!req.body?.title) return res.status(400).json({ message: ''title 必填'' });
  res.status(201).json(created);
});

app.delete(''/api/todos/:id'', (req, res) => {
  if (!removed) return res.status(404).json({ message: ''not found'' });
  res.status(204).end();
});

app.use((err, req, res, next) => {
  res.status(500).json({ message: err.message });
});
', NULL
FROM lesson l WHERE l.slug = 'node-restful'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '几个容易做错的语义',
       '创建成功返回 201 并带 Location；删除成功 204 无实体的说法最常见，返回 200 也不算错但别混用。PUT 必须幂等（同一个请求重复发结果一样），PATCH 才是局部更新；404 与 400 别混：找不到资源是 404，参数不合法是 400。', NULL
FROM lesson l WHERE l.slug = 'node-restful'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- Express 与 API / 自测：Node.js 高频考点
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '自测清单覆盖前面几章的核心考点。能不看笔记答出八成，日常写 Node 服务与面试问答就够用了；答不上的顺着目录回去补。', NULL
FROM lesson l WHERE l.slug = 'node-quiz'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '考点与要点',
       '| 考点 | 必须答出的要点 |
| --- | --- |
| 为什么高并发 | 单线程事件循环 + 非阻塞 IO，靠 libuv 回调 |
| 什么会阻塞 | 同步 IO、大 JSON.parse、死循环、同步加密 |
| 事件循环阶段 | timers、poll、check、close，微任务每阶段后清空 |
| nextTick 与 setImmediate | 前者当前操作后立即，后者 check 阶段 |
| 回调约定 | error-first，第一个参数是错误 |
| Promise 组合 | all 快失败、allSettled 全收、race 抢先、any 抢成功 |
| async 陷阱 | 忘 await 变成未处理 rejection；循环里串行 |
| 流的意义 | 分块处理，内存与文件大小无关，自动背压 |
| cluster 与 worker | 前者多进程共享端口，后者线程适合 CPU 密集 |
| 优雅关闭 | 停止收新请求、等在途请求、关连接池、超时兜底 |
', NULL
FROM lesson l WHERE l.slug = 'node-quiz'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '答不出「为什么」最致命',
       '问「Node 为什么适合 IO 密集」，只答「因为异步」不算过——要说清 libuv 线程池与事件通知的分工；问「Promise.all 与 allSettled 区别」，要能立刻给出一个该用后者的场景（批量校验，允许部分失败）。', NULL
FROM lesson l WHERE l.slug = 'node-quiz'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 包管理与工程化 / NPM：依赖、脚本与锁文件
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'npm 管三件事：依赖、脚本、发布。依赖分 dependencies（运行时需要）与 devDependencies（构建、测试用），装错位置的后果是生产镜像里多出一堆不该有的包。版本号遵循语义化：主版本破坏兼容，次版本加功能，修订修 bug。', NULL
FROM lesson l WHERE l.slug = 'node-npm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '日常命令',
       '# 按 package.json 精确安装（CI 与部署只用这个）
npm ci

# 加依赖：运行时 / 开发时
npm install dayjs
npm install -D vitest

# 跑脚本、看依赖树、审计
npm run build
npm ls --depth=0
npm audit
', NULL
FROM lesson l WHERE l.slug = 'node-npm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '锁文件与 ^ 的取舍',
       'package-lock.json 必须提交，它锁定整棵依赖树；CI 用 npm ci 而不是 npm install，后者可能悄悄升级。^1.2.3 允许升次版本，遇到不守规矩的包一样出问题，关键依赖可以写成精确版本。', NULL
FROM lesson l WHERE l.slug = 'node-npm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 包管理与工程化 / PNPM 与 workspace
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'pnpm 用内容寻址存储：所有版本只存一份，node_modules 里是指向全局存储的硬链接，因此装得快、占得少，而且默认不允许访问未声明的依赖（幽灵依赖会被拦下）。多包仓库靠 workspace 一次装齐。', NULL
FROM lesson l WHERE l.slug = 'node-pnpm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '常用命令',
       '# 严格按锁文件安装（CI 用）
pnpm install --frozen-lockfile

# 在 workspace 根目录给某个子包加依赖
pnpm --filter @app/web add react

# 所有子包一起跑脚本
pnpm -r run build

# 只在根加开发依赖
pnpm add -Dw typescript
', NULL
FROM lesson l WHERE l.slug = 'node-pnpm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别和 npm 混用',
       '同一个仓库里 npm install 与 pnpm install 交替执行，会把 node_modules 结构改坏，出现「本地能跑、CI 报找不到模块」。用 pnpm 就在 package.json 里写 "packageManager": "pnpm@9.x"，配合 corepack 固定版本。', NULL
FROM lesson l WHERE l.slug = 'node-pnpm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 包管理与工程化 / npx 与一次性命令
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'npx 用来执行包里的可执行文件：优先用本地 node_modules/.bin，找不到再去远程下载临时安装。它的价值是「用完即走」——脚手架、格式化、一次性脚本都不必全局装。', NULL
FROM lesson l WHERE l.slug = 'node-npx'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '常见用法',
       '# 本地已装：直接跑
npx vitest run

# 没装过：临时下载执行（--yes 跳过确认）
npx --yes create-vite@latest my-app

# 指定包版本，避免用到不兼容的新版
npx -p typescript@5.4 tsc --version
', NULL
FROM lesson l WHERE l.slug = 'node-npx'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '供应链风险',
       'npx 远程执行等于把未经审计的代码跑在本机或 CI 上，投毒事件大多出在这里。规范做法：CI 与生产禁用远程 npx（用 --no-install 或直接装成 devDependency），本地执行前确认包名与来源。', NULL
FROM lesson l WHERE l.slug = 'node-npx'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 进程、打包与数据 / 多进程：cluster 与 worker_threads
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单进程只能用上一个核，所以生产上要么多开几个进程（PM2、容器副本），要么用 cluster 在主进程里 fork 出多个 worker 共享同一端口。CPU 密集任务则应该用 worker_threads：线程间可以传 SharedArrayBuffer，比进程轻。', NULL
FROM lesson l WHERE l.slug = 'node-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', 'cluster 起多进程',
       'import cluster from ''node:cluster'';
import { cpus } from ''node:os'';
import { createServer } from ''node:http'';

if (cluster.isPrimary) {
  const n = Math.min(cpus().length, 8);
  for (let i = 0; i < n; i++) cluster.fork();
  cluster.on(''exit'', (worker) => {
    console.log(''worker '' + worker.process.pid + '' 退出，重启'');
    cluster.fork();
  });
} else {
  createServer((req, res) => res.end(''pid '' + process.pid)).listen(3000);
}
', NULL
FROM lesson l WHERE l.slug = 'node-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '多进程带来的新问题',
       '内存状态不再共享：内存缓存、内存限流、session 都会失效，要换成 Redis。另外不要 fork 超过核数的 worker，上下文切换的代价会把收益吃掉；容器里记得按 CPU limit 算而不是宿主机核数。', NULL
FROM lesson l WHERE l.slug = 'node-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 进程、打包与数据 / 打包与部署：JXcore 的现代替代
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '教程里常提到的 JXcore 早已停止维护，它的诉求（把 Node 应用打成单个可执行文件）现在有三条路：Node 官方的 SEA（Single Executable Applications）、pkg 这类第三方打包器、以及最主流的容器镜像。绝大多数服务端项目应该选容器，打包成二进制只在分发 CLI 时才有意义。', NULL
FROM lesson l WHERE l.slug = 'node-package'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '容器与进程守护',
       '# 构建镜像：多阶段，运行阶段只留生产依赖
docker build -t shop-api:1.0 .
docker run -p 3000:3000 -e NODE_ENV=production shop-api:1.0

# 传统虚拟机部署用 pm2 守护与滚动重启
pm2 start ecosystem.config.cjs --env production
pm2 reload shop-api
pm2 logs shop-api --lines 100
', NULL
FROM lesson l WHERE l.slug = 'node-package'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '为什么别急着打二进制',
       '原生的 node_modules（sharp、bcrypt 这类带编译产物的）在打包器里经常找不到 .node 文件；二进制还失去了「替换基础镜像就升级运行时」的能力。所以优先级是：容器 > pm2 > 二进制。', NULL
FROM lesson l WHERE l.slug = 'node-package'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- 进程、打包与数据 / Node.js 与 MongoDB
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'MongoDB 的官方 Node 驱动是 mongodb，一次 connect 拿到 client，之后所有操作复用这个连接池。文档用 BSON，主键是 ObjectId；它适合结构多变、需要按文档整体读写的场景，不适合强事务与复杂多表关联。', NULL
FROM lesson l WHERE l.slug = 'node-mongodb'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '连接与常用操作',
       'import { MongoClient, ObjectId } from ''mongodb'';

const client = new MongoClient(''mongodb://127.0.0.1:27017'', { maxPoolSize: 20 });
await client.connect();
const todos = client.db(''shop'').collection(''todos'');

await todos.insertOne({ title: ''写周报'', done: false, createdAt: new Date() });
await todos.updateOne({ _id: new ObjectId(id) }, { $set: { done: true } });
const list = await todos.find({ done: false }).sort({ createdAt: -1 }).limit(20).toArray();

await client.close();
', NULL
FROM lesson l WHERE l.slug = 'node-mongodb'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '连接与查询的两个常识',
       'client 要在应用启动时建一次并复用，每个请求 new 一个客户端是最常见的性能事故；更新时用 $set 只改指定字段，直接替换整个文档会丢掉并发写入的字段。查询条件里的字段记得建索引，否则全集合扫。', NULL
FROM lesson l WHERE l.slug = 'node-mongodb'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- —— 6. 知识点归属 ——
INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l JOIN knowledge_point kp ON kp.code = 'node.server'
WHERE l.slug IN ('node-concepts', 'node-install', 'node-vscode', 'node-nvm', 'node-first-app', 'node-repl', 'node-arch', 'node-async-errors', 'node-callback', 'node-promise', 'node-async-await', 'node-event-loop', 'node-functions', 'node-modules', 'node-module-import', 'node-globals', 'node-builtin-tools', 'node-util', 'node-event-emitter', 'node-buffer', 'node-stream', 'node-fs', 'node-builtin-modules', 'node-http-server', 'node-routing', 'node-get-post', 'node-app', 'node-simple-app', 'node-express', 'node-restful', 'node-quiz', 'node-npm', 'node-pnpm', 'node-npx', 'node-cluster', 'node-package', 'node-db-pool', 'node-mongodb')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

-- —— 7. 更新时间 ——
UPDATE course SET summary = '从运行时与事件循环到 Express、RESTful API、进程与数据持久化，覆盖 Node.js 服务端开发的主要环节',
       updated_at = CURRENT_TIMESTAMP
WHERE slug = 'nodejs-server-basics'
  AND summary = '事件循环、CommonJS 与 ESM、HTTP 服务与 Express，写出可上线的 Node 服务';
