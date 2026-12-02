-- 前端页面基础 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '页面是怎么变成画面的'
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = '页面与脚本';

UPDATE chapter SET title = '联调与上线'
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = '实战清单';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '页面是怎么变成画面的', 1 FROM course co
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '页面是怎么变成画面的');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = '页面是怎么变成画面的' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'HTML 语义与可访问性', 2 FROM course co
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'HTML 语义与可访问性');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = 'HTML 语义与可访问性' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'CSS 布局', 3 FROM course co
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'CSS 布局');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = 'CSS 布局' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'JavaScript 与浏览器', 4 FROM course co
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'JavaScript 与浏览器');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = 'JavaScript 与浏览器' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '组件化与状态', 5 FROM course co
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '组件化与状态');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = '组件化与状态' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '工程化', 6 FROM course co
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '工程化');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = '工程化' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '性能与体验', 7 FROM course co
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '性能与体验');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = '性能与体验' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '联调与上线', 8 FROM course co
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '联调与上线');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND title = '联调与上线' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'html-css-js-overview', '三层职责', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '页面是怎么变成画面的'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'html-css-js-overview');
UPDATE lesson SET title = '三层职责', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '页面是怎么变成画面的')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'html-css-js-overview';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'browser-render-pipeline', '渲染流水线', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '页面是怎么变成画面的'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'browser-render-pipeline');
UPDATE lesson SET title = '渲染流水线', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '页面是怎么变成画面的')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'browser-render-pipeline';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'dom-event-model', 'DOM 与事件模型', 3,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '页面是怎么变成画面的'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'dom-event-model');
UPDATE lesson SET title = 'DOM 与事件模型', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '页面是怎么变成画面的')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'dom-event-model';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'html-semantic', '语义化标签', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'HTML 语义与可访问性'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'html-semantic');
UPDATE lesson SET title = '语义化标签', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'HTML 语义与可访问性')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'html-semantic';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'html-form', '表单与校验', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'HTML 语义与可访问性'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'html-form');
UPDATE lesson SET title = '表单与校验', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'HTML 语义与可访问性')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'html-form';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'a11y-basics', '可访问性基础', 3,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'HTML 语义与可访问性'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'a11y-basics');
UPDATE lesson SET title = '可访问性基础', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'HTML 语义与可访问性')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'a11y-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'css-box-model', '盒模型与层叠', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'CSS 布局'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'css-box-model');
UPDATE lesson SET title = '盒模型与层叠', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'CSS 布局')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'css-box-model';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'css-layout', 'Flex 与 Grid', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'CSS 布局'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'css-layout');
UPDATE lesson SET title = 'Flex 与 Grid', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'CSS 布局')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'css-layout';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'css-responsive', '响应式与断点', 3,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'CSS 布局'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'css-responsive');
UPDATE lesson SET title = '响应式与断点', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'CSS 布局')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'css-responsive';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-dom-manipulation', '操作 DOM', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JavaScript 与浏览器'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-dom-manipulation');
UPDATE lesson SET title = '操作 DOM', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JavaScript 与浏览器')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'js-dom-manipulation';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-fetch-async', 'fetch 与异步', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JavaScript 与浏览器'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-fetch-async');
UPDATE lesson SET title = 'fetch 与异步', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JavaScript 与浏览器')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'js-fetch-async';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spa-state-overview', 'SPA 与状态', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组件化与状态'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spa-state-overview');
UPDATE lesson SET title = 'SPA 与状态', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '组件化与状态')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'spa-state-overview';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'component-thinking', '组件拆分', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组件化与状态'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'component-thinking');
UPDATE lesson SET title = '组件拆分', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '组件化与状态')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'component-thinking';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'frontend-routing', '前端路由', 3,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组件化与状态'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'frontend-routing');
UPDATE lesson SET title = '前端路由', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '组件化与状态')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'frontend-routing';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'build-tooling', '构建工具与开发服务器', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'build-tooling');
UPDATE lesson SET title = '构建工具与开发服务器', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'build-tooling';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'frontend-quality', '代码质量与类型', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'frontend-quality');
UPDATE lesson SET title = '代码质量与类型', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'frontend-quality';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'web-performance', '核心指标与优化', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '性能与体验'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'web-performance');
UPDATE lesson SET title = '核心指标与优化', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '性能与体验')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'web-performance';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'frontend-loading', '加载态与错误态', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '性能与体验'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'frontend-loading');
UPDATE lesson SET title = '加载态与错误态', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '性能与体验')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'frontend-loading';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'frontend-api-proxy', '接口联调与代理', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '联调与上线'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'frontend-api-proxy');
UPDATE lesson SET title = '接口联调与代理', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '联调与上线')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'frontend-api-proxy';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'frontend-deploy', '构建与部署', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web', '演示内容·基于 MDN 文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '联调与上线'
WHERE co.slug = 'frontend-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'frontend-deploy');
UPDATE lesson SET title = '构建与部署', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '联调与上线')
WHERE course_id = (SELECT id FROM course WHERE slug = 'frontend-web-basics') AND slug = 'frontend-deploy';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '一个页面由三种语言分工完成：HTML 描述结构（有什么），CSS 描述表现（长什么样），JavaScript 描述行为（做什么）。这个分工不是学术洁癖，而是可维护性的基础——结构写在 HTML 里，搜索引擎和无障碍工具才读得到；样式写在 CSS 里，改主题只用改一处；行为写在 JS 里，才不会和内容纠缠在一起。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '一个页面由三种语言分工完成：HTML 描述结构（有什么），CSS 描述表现（长什么样），JavaScript 描述行为（做什么）。这个分工不是学术洁癖，而是可维护性的基础——结构写在 HTML 里，搜索引擎和无障碍工具才读得到；样式写在 CSS 里，改主题只用改一处；行为写在 JS 里，才不会和内容纠缠在一起。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三层各管什么',
       '| 层 | 语言 | 负责 | 写错的典型后果 |
| --- | --- | --- | --- |
| 结构 | HTML | 语义、层级、可访问性 | 屏幕阅读器读不出重点 |
| 表现 | CSS | 布局、颜色、响应式 | 改一处崩三处 |
| 行为 | JS | 交互、数据、状态 | 逻辑散落，难测试 |

最常见的越界是「用 div 加 onclick 做按钮」：键盘按不了、读屏读不出、右键没有「在新标签打开」。一个 `<button>` 免费带来这些能力。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三层各管什么', body_md = '| 层 | 语言 | 负责 | 写错的典型后果 |
| --- | --- | --- | --- |
| 结构 | HTML | 语义、层级、可访问性 | 屏幕阅读器读不出重点 |
| 表现 | CSS | 布局、颜色、响应式 | 改一处崩三处 |
| 行为 | JS | 交互、数据、状态 | 逻辑散落，难测试 |

最常见的越界是「用 div 加 onclick 做按钮」：键盘按不了、读屏读不出、右键没有「在新标签打开」。一个 `<button>` 免费带来这些能力。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'html', '同一块内容的三种写法',
       '<!-- 结构：语义清楚，默认就可访问 -->
<button class="btn" type="button" aria-label="关闭对话框">×</button>

<!-- 表现：写在 CSS 里，不写在标签上 -->
<style>
  .btn { padding: 6px 12px; border-radius: 6px; }
  .btn:focus-visible { outline: 2px solid #1c4ed8; }
</style>

<!-- 行为：监听而不是内联 -->
<script>
  document.querySelector(".btn").addEventListener("click", close);
</script>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '同一块内容的三种写法', body_md = '<!-- 结构：语义清楚，默认就可访问 -->
<button class="btn" type="button" aria-label="关闭对话框">×</button>

<!-- 表现：写在 CSS 里，不写在标签上 -->
<style>
  .btn { padding: 6px 12px; border-radius: 6px; }
  .btn:focus-visible { outline: 2px solid #1c4ed8; }
</style>

<!-- 行为：监听而不是内联 -->
<script>
  document.querySelector(".btn").addEventListener("click", close);
</script>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '现代框架把这层分工藏了起来：写的是组件，产出的是三者混合的结构。但底层规则没变——最终浏览器拿到的还是 HTML、CSS、JS。理解这三层怎么协作，才能在「样式不生效」「事件不触发」时找到真正的原因，而不是在框架的抽象层里猜。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '现代框架把这层分工藏了起来：写的是组件，产出的是三者混合的结构。但底层规则没变——最终浏览器拿到的还是 HTML、CSS、JS。理解这三层怎么协作，才能在「样式不生效」「事件不触发」时找到真正的原因，而不是在框架的抽象层里猜。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先写结构，再写样式，最后加行为',
       '顺序反过来（先想交互再补结构）最容易产出「一堆 div 加事件监听」的页面。先把 HTML 写成语义完整的骨架，去掉 CSS 也能读，这个页面就已经具备可访问性和 SEO 的基础了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先写结构，再写样式，最后加行为', body_md = '顺序反过来（先想交互再补结构）最容易产出「一堆 div 加事件监听」的页面。先把 HTML 写成语义完整的骨架，去掉 CSS 也能读，这个页面就已经具备可访问性和 SEO 的基础了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-css-js-overview') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '浏览器拿到 HTML 字节后，要经过解析、样式计算、布局、绘制、合成五步才画出像素。每一步都可能被阻塞，也都可能被优化。理解这条流水线，就能解释很多「看起来莫名其妙」的现象：为什么 CSS 放头部更好、为什么 `script` 会卡住首屏、为什么改 `top` 比改 `transform` 卡。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '浏览器拿到 HTML 字节后，要经过解析、样式计算、布局、绘制、合成五步才画出像素。每一步都可能被阻塞，也都可能被优化。理解这条流水线，就能解释很多「看起来莫名其妙」的现象：为什么 CSS 放头部更好、为什么 `script` 会卡住首屏、为什么改 `top` 比改 `transform` 卡。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, '图 1 · 从 HTML 到像素的渲染流水线',
       'browser-render-pipeline', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = '图 1 · 从 HTML 到像素的渲染流水线', body_md = 'browser-render-pipeline'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '两个关键路径要记住：**CSS 阻塞渲染**，**JS 阻塞解析**。浏览器要等 CSSOM 建好才能确定每个元素长什么样，所以样式表没下载完就不敢画；而 `<script>` 默认会暂停 HTML 解析去执行，因为脚本可能 `document.write`。这就是「CSS 放 head、JS 放 body 末尾」这条老规矩的由来。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '两个关键路径要记住：**CSS 阻塞渲染**，**JS 阻塞解析**。浏览器要等 CSSOM 建好才能确定每个元素长什么样，所以样式表没下载完就不敢画；而 `<script>` 默认会暂停 HTML 解析去执行，因为脚本可能 `document.write`。这就是「CSS 放 head、JS 放 body 末尾」这条老规矩的由来。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, 'html', '三种脚本加载方式',
       '<!-- 默认：立即下载并执行，阻塞 HTML 解析 -->
<script src="/app.js"></script>

<!-- async：下载不阻塞，下载完立刻执行（顺序不确定） -->
<script async src="/analytics.js"></script>

<!-- defer：下载不阻塞，DOM 解析完后按顺序执行 -->
<script defer src="/app.js"></script>

<!-- 现代写法：入口脚本一律 defer + type=module -->
<script type="module" src="/src/main.ts"></script>

<!-- 统计类脚本用 async，业务入口用 defer -->
<!-- 千万别给业务入口用 async：依赖顺序会乱 -->', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '三种脚本加载方式', body_md = '<!-- 默认：立即下载并执行，阻塞 HTML 解析 -->
<script src="/app.js"></script>

<!-- async：下载不阻塞，下载完立刻执行（顺序不确定） -->
<script async src="/analytics.js"></script>

<!-- defer：下载不阻塞，DOM 解析完后按顺序执行 -->
<script defer src="/app.js"></script>

<!-- 现代写法：入口脚本一律 defer + type=module -->
<script type="module" src="/src/main.ts"></script>

<!-- 统计类脚本用 async，业务入口用 defer -->
<!-- 千万别给业务入口用 async：依赖顺序会乱 -->'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 5, NULL, '改动触发哪一步',
       '| 改动 | 触发 | 代价 |
| --- | --- | --- |
| 改 width/height/margin | 布局 + 绘制 | 高，整棵子树重排 |
| 改 color/background | 绘制 | 中 |
| 改 transform/opacity | 合成 | 低，可走 GPU |
| 改 filter/blur | 合成 + 重绘 | 中高 |

动画卡顿的常见原因就是用 `top/left` 做位移——每帧都要重新布局。换成 `transform: translate()`，布局与绘制都省了，只做合成。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '改动触发哪一步', body_md = '| 改动 | 触发 | 代价 |
| --- | --- | --- |
| 改 width/height/margin | 布局 + 绘制 | 高，整棵子树重排 |
| 改 color/background | 绘制 | 中 |
| 改 transform/opacity | 合成 | 低，可走 GPU |
| 改 filter/blur | 合成 + 重绘 | 中高 |

动画卡顿的常见原因就是用 `top/left` 做位移——每帧都要重新布局。换成 `transform: translate()`，布局与绘制都省了，只做合成。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 6, NULL, '别在循环里读布局属性',
       '`offsetHeight`、`getBoundingClientRect()` 会强制浏览器立刻完成布局（强制同步布局）。在循环里交替「读-写-读-写」，每一轮都触发一次重排，性能直接掉一个数量级。正确做法是先批量读、再批量写。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 6);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在循环里读布局属性', body_md = '`offsetHeight`、`getBoundingClientRect()` 会强制浏览器立刻完成布局（强制同步布局）。在循环里交替「读-写-读-写」，每一轮都触发一次重排，性能直接掉一个数量级。正确做法是先批量读、再批量写。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline') AND sort_order = 6;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'browser-render-pipeline') AND sort_order > 6;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'DOM 是浏览器把 HTML 解析成的一棵树，JS 通过它读写页面。事件则沿着这棵树传播：从 `window` 向下到目标（捕获阶段），再从目标向上回到 `window`（冒泡阶段）。理解这两个阶段，才能解释「为什么点按钮却触发了外层的关闭逻辑」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'DOM 是浏览器把 HTML 解析成的一棵树，JS 通过它读写页面。事件则沿着这棵树传播：从 `window` 向下到目标（捕获阶段），再从目标向上回到 `window`（冒泡阶段）。理解这两个阶段，才能解释「为什么点按钮却触发了外层的关闭逻辑」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三个阶段',
       '| 阶段 | 方向 | 用途 |
| --- | --- | --- |
| 捕获 | window → target | 提前拦截，少见 |
| 目标 | target | 处理本身 |
| 冒泡 | target → window | 事件委托，最常用 |

`addEventListener(type, fn, true)` 的第三个参数为 `true` 时监听捕获阶段。不写就是冒泡阶段——这也是绝大多数代码的默认行为。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三个阶段', body_md = '| 阶段 | 方向 | 用途 |
| --- | --- | --- |
| 捕获 | window → target | 提前拦截，少见 |
| 目标 | target | 处理本身 |
| 冒泡 | target → window | 事件委托，最常用 |

`addEventListener(type, fn, true)` 的第三个参数为 `true` 时监听捕获阶段。不写就是冒泡阶段——这也是绝大多数代码的默认行为。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'js', '事件委托：一个监听管所有行',
       '// 每行都绑监听：1000 行 = 1000 个函数，删行还要解绑
rows.forEach(r => r.addEventListener("click", onRowClick));

// 事件委托：绑在容器上，靠冒泡收事件
table.addEventListener("click", (e) => {
  const row = e.target.closest("tr[data-id]");
  if (!row) return;                 // 点到表头/空白就忽略
  onRowClick(row.dataset.id);
});

// 好处：动态新增的行自动生效，不用重新绑定
// 注意：e.target 可能是单元格里的 span，要用 closest 找行', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '事件委托：一个监听管所有行', body_md = '// 每行都绑监听：1000 行 = 1000 个函数，删行还要解绑
rows.forEach(r => r.addEventListener("click", onRowClick));

// 事件委托：绑在容器上，靠冒泡收事件
table.addEventListener("click", (e) => {
  const row = e.target.closest("tr[data-id]");
  if (!row) return;                 // 点到表头/空白就忽略
  onRowClick(row.dataset.id);
});

// 好处：动态新增的行自动生效，不用重新绑定
// 注意：e.target 可能是单元格里的 span，要用 closest 找行'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '`e.preventDefault()` 阻止默认行为（表单提交、链接跳转），`e.stopPropagation()` 阻止继续传播。两者常被混用：想让「点弹窗内部不关闭弹窗」，该在内部元素上 `stopPropagation`，而不是 `preventDefault`——后者只影响浏览器默认动作，跟冒泡无关。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`e.preventDefault()` 阻止默认行为（表单提交、链接跳转），`e.stopPropagation()` 阻止继续传播。两者常被混用：想让「点弹窗内部不关闭弹窗」，该在内部元素上 `stopPropagation`，而不是 `preventDefault`——后者只影响浏览器默认动作，跟冒泡无关。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '滚动监听加 passive',
       '`addEventListener("scroll", fn, { passive: true })` 告诉浏览器「我不会 `preventDefault`」，浏览器就不用等回调执行完再滚动，滚动明显更顺。现代浏览器对 `touchstart`/`wheel` 默认就是 passive，显式写上更保险。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '滚动监听加 passive', body_md = '`addEventListener("scroll", fn, { passive: true })` 告诉浏览器「我不会 `preventDefault`」，浏览器就不用等回调执行完再滚动，滚动明显更顺。现代浏览器对 `touchstart`/`wheel` 默认就是 passive，显式写上更保险。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'dom-event-model') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '语义化标签的价值不在「看起来更专业」，而在三件具体的事：读屏软件能按地标跳转、搜索引擎能判断内容主次、浏览器能给出正确的默认行为（比如 `<button>` 自带键盘支持）。全用 `<div>` 也能做出一样的视觉效果，代价是把这三样都丢了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '语义化标签的价值不在「看起来更专业」，而在三件具体的事：读屏软件能按地标跳转、搜索引擎能判断内容主次、浏览器能给出正确的默认行为（比如 `<button>` 自带键盘支持）。全用 `<div>` 也能做出一样的视觉效果，代价是把这三样都丢了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常用语义标签',
       '| 标签 | 含义 | 替代的 div 写法 |
| --- | --- | --- |
| `header` | 页头/区块头 | `div class="header"` |
| `nav` | 导航 | `div class="nav"` |
| `main` | 主内容（全页唯一） | `div id="content"` |
| `article` | 独立可分发的内容 | `div class="post"` |
| `section` | 有主题的分组 | `div class="section"` |
| `aside` | 附属内容 | `div class="sidebar"` |
| `footer` | 页脚 | `div class="footer"` |

`main` 一页只能有一个。`section` 要带标题（`h2`~`h6`），否则它只是个 div——语义标签的意义在于「能被概括」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用语义标签', body_md = '| 标签 | 含义 | 替代的 div 写法 |
| --- | --- | --- |
| `header` | 页头/区块头 | `div class="header"` |
| `nav` | 导航 | `div class="nav"` |
| `main` | 主内容（全页唯一） | `div id="content"` |
| `article` | 独立可分发的内容 | `div class="post"` |
| `section` | 有主题的分组 | `div class="section"` |
| `aside` | 附属内容 | `div class="sidebar"` |
| `footer` | 页脚 | `div class="footer"` |

`main` 一页只能有一个。`section` 要带标题（`h2`~`h6`），否则它只是个 div——语义标签的意义在于「能被概括」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'html', '一个可读的页面骨架',
       '<body>
  <header>
    <h1>CodePath</h1>
    <nav aria-label="主导航">
      <a href="/courses">课程</a>
      <a href="/about">关于</a>
    </nav>
  </header>

  <main>
    <h2>最近更新</h2>
    <article>
      <h3>SSE 流式接口</h3>
      <p>一条连接上持续推送事件……</p>
    </article>
  </main>

  <footer><small>© 2026</small></footer>
</body>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '一个可读的页面骨架', body_md = '<body>
  <header>
    <h1>CodePath</h1>
    <nav aria-label="主导航">
      <a href="/courses">课程</a>
      <a href="/about">关于</a>
    </nav>
  </header>

  <main>
    <h2>最近更新</h2>
    <article>
      <h3>SSE 流式接口</h3>
      <p>一条连接上持续推送事件……</p>
    </article>
  </main>

  <footer><small>© 2026</small></footer>
</body>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '标题层级要连续：`h1` 之后是 `h2`，不要跳到 `h4`。读屏用户靠标题层级建立「页面地图」，跳级会让地图出现空洞。也不要为了字号去选标题——字号是 CSS 的事，标题只表达结构。「用 `h3` 因为看起来大小合适」是最常见的语义破坏。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '标题层级要连续：`h1` 之后是 `h2`，不要跳到 `h4`。读屏用户靠标题层级建立「页面地图」，跳级会让地图出现空洞。也不要为了字号去选标题——字号是 CSS 的事，标题只表达结构。「用 `h3` 因为看起来大小合适」是最常见的语义破坏。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '一个页面一个 h1',
       '多个 `h1` 不会报错，但会让「这个页面讲什么」变得模糊。组件库里的卡片标题应该用 `h2`/`h3`，由使用方决定层级，而不是在组件内部写死 `h1`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '一个页面一个 h1', body_md = '多个 `h1` 不会报错，但会让「这个页面讲什么」变得模糊。组件库里的卡片标题应该用 `h2`/`h3`，由使用方决定层级，而不是在组件内部写死 `h1`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-semantic') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '表单是前端最容易被做坏的部分：看着简单，细节极多——回车提交、错误提示、自动填充、移动端键盘类型、密码管理器识别。用原生 `<form>` 加正确的 `type`，这些能力大部分免费；用一堆 `div` 自己拼，就得一件件补。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '表单是前端最容易被做坏的部分：看着简单，细节极多——回车提交、错误提示、自动填充、移动端键盘类型、密码管理器识别。用原生 `<form>` 加正确的 `type`，这些能力大部分免费；用一堆 `div` 自己拼，就得一件件补。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', '一个可用的登录表单',
       '<form action="/api/v1/login" method="post" novalidate>
  <label for="email">邮箱</label>
  <input id="email" name="email" type="email"
         autocomplete="username" required
         aria-describedby="email-err">
  <p id="email-err" role="alert" hidden>请输入有效邮箱</p>

  <label for="pwd">密码</label>
  <input id="pwd" name="password" type="password"
         autocomplete="current-password" required minlength="8">

  <button type="submit">登录</button>
</form>

<!-- label 用 for 绑定 id：点文字也能聚焦输入框 -->
<!-- autocomplete 让密码管理器能正确识别与填充 -->
<!-- novalidate 关掉浏览器默认气泡，改用自定义提示 -->', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '一个可用的登录表单', body_md = '<form action="/api/v1/login" method="post" novalidate>
  <label for="email">邮箱</label>
  <input id="email" name="email" type="email"
         autocomplete="username" required
         aria-describedby="email-err">
  <p id="email-err" role="alert" hidden>请输入有效邮箱</p>

  <label for="pwd">密码</label>
  <input id="pwd" name="password" type="password"
         autocomplete="current-password" required minlength="8">

  <button type="submit">登录</button>
</form>

<!-- label 用 for 绑定 id：点文字也能聚焦输入框 -->
<!-- autocomplete 让密码管理器能正确识别与填充 -->
<!-- novalidate 关掉浏览器默认气泡，改用自定义提示 -->'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`autocomplete` 是最容易被忽略、收益最大的一行。写对 `username` / `current-password` / `new-password` / `one-time-code`，密码管理器才知道这是登录还是注册，用户不用手输。写错或不写，很多用户会以为「这个网站不支持保存密码」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`autocomplete` 是最容易被忽略、收益最大的一行。写对 `username` / `current-password` / `new-password` / `one-time-code`，密码管理器才知道这是登录还是注册，用户不用手输。写错或不写，很多用户会以为「这个网站不支持保存密码」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '输入类型决定移动端键盘',
       '| type | 键盘 | 用途 |
| --- | --- | --- |
| `email` | 带 @ 的键盘 | 邮箱 |
| `tel` | 数字键盘 | 手机号 |
| `number` | 数字 + 步进 | 数量（慎用，见下） |
| `url` | 带 / 的键盘 | 网址 |
| `search` | 带搜索键 | 搜索框 |

`type="number"` 有个坑：滚轮会误改数值，且 `value` 对非法输入返回空字符串。数量类字段更适合 `type="text"` + `inputmode="numeric"` + 自己校验。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '输入类型决定移动端键盘', body_md = '| type | 键盘 | 用途 |
| --- | --- | --- |
| `email` | 带 @ 的键盘 | 邮箱 |
| `tel` | 数字键盘 | 手机号 |
| `number` | 数字 + 步进 | 数量（慎用，见下） |
| `url` | 带 / 的键盘 | 网址 |
| `search` | 带搜索键 | 搜索框 |

`type="number"` 有个坑：滚轮会误改数值，且 `value` 对非法输入返回空字符串。数量类字段更适合 `type="text"` + `inputmode="numeric"` + 自己校验。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '错误提示要能被读屏读到',
       '`role="alert"` 让读屏在提示出现时主动播报，`aria-describedby` 把提示与输入框关联起来。只把红字显示出来，视觉用户能看到，读屏用户完全不知道发生了什么。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '错误提示要能被读屏读到', body_md = '`role="alert"` 让读屏在提示出现时主动播报，`aria-describedby` 把提示与输入框关联起来。只把红字显示出来，视觉用户能看到，读屏用户完全不知道发生了什么。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'html-form') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '可访问性不是「给少数人做的额外功能」，它同时改善所有人的体验：键盘操作让高级用户不用摸鼠标、对比度让强光下的手机能看清、字幕让嘈杂环境里的人也能看视频。而且它大多数时候不增加成本——只是把 `<div>` 换成正确的标签。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '可访问性不是「给少数人做的额外功能」，它同时改善所有人的体验：键盘操作让高级用户不用摸鼠标、对比度让强光下的手机能看清、字幕让嘈杂环境里的人也能看视频。而且它大多数时候不增加成本——只是把 `<div>` 换成正确的标签。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '四条最低要求',
       '| 项 | 要求 | 检查方法 |
| --- | --- | --- |
| 键盘可达 | 所有交互元素可 Tab 到 | 拔掉鼠标走一遍 |
| 焦点可见 | 聚焦时有明显轮廓 | 不要 `outline: none` |
| 对比度 | 正文 ≥ 4.5:1 | DevTools 取色器有对比度值 |
| 替代文本 | 图片有 `alt` | 关掉图片看页面是否还懂 |

第一条最容易被破坏：`<div onclick>` 天生不可聚焦，要么换成 `<button>`，要么补 `tabindex="0"` 与键盘事件——后者显然更麻烦。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '四条最低要求', body_md = '| 项 | 要求 | 检查方法 |
| --- | --- | --- |
| 键盘可达 | 所有交互元素可 Tab 到 | 拔掉鼠标走一遍 |
| 焦点可见 | 聚焦时有明显轮廓 | 不要 `outline: none` |
| 对比度 | 正文 ≥ 4.5:1 | DevTools 取色器有对比度值 |
| 替代文本 | 图片有 `alt` | 关掉图片看页面是否还懂 |

第一条最容易被破坏：`<div onclick>` 天生不可聚焦，要么换成 `<button>`，要么补 `tabindex="0"` 与键盘事件——后者显然更麻烦。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'css', '焦点样式要保留，而且要好看',
       '/* 错误：为了「干净」直接删掉焦点 */
/* *:focus { outline: none; } */

/* 正确：只在键盘操作时显示，且做得清楚 */
:focus-visible {
  outline: 2px solid #1c4ed8;
  outline-offset: 2px;
  border-radius: 4px;
}

/* 鼠标点击时不显示，键盘 Tab 时显示 */
/* 既照顾观感，也没有牺牲可访问性 */', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'css', title = '焦点样式要保留，而且要好看', body_md = '/* 错误：为了「干净」直接删掉焦点 */
/* *:focus { outline: none; } */

/* 正确：只在键盘操作时显示，且做得清楚 */
:focus-visible {
  outline: 2px solid #1c4ed8;
  outline-offset: 2px;
  border-radius: 4px;
}

/* 鼠标点击时不显示，键盘 Tab 时显示 */
/* 既照顾观感，也没有牺牲可访问性 */'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '`alt` 怎么写取决于图片的作用：有信息量的图写「图里表达了什么」，纯装饰的写 `alt=""`（空字符串，读屏会跳过），可点击的图写「点了会发生什么」。最差的是写「图片」「icon」——它既没提供信息，又占了一次播报。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`alt` 怎么写取决于图片的作用：有信息量的图写「图里表达了什么」，纯装饰的写 `alt=""`（空字符串，读屏会跳过），可点击的图写「点了会发生什么」。最差的是写「图片」「icon」——它既没提供信息，又占了一次播报。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先做「键盘走一遍」这一件事',
       '完整的可访问性改造工程量大，但「只用键盘能不能完成主要流程」这条检查，十分钟就能做完，而且能发现 80% 的严重问题：按钮点不到、弹窗关不掉、下拉选不了、焦点跑丢。从这一条开始，比读完整规范有效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先做「键盘走一遍」这一件事', body_md = '完整的可访问性改造工程量大，但「只用键盘能不能完成主要流程」这条检查，十分钟就能做完，而且能发现 80% 的严重问题：按钮点不到、弹窗关不掉、下拉选不了、焦点跑丢。从这一条开始，比读完整规范有效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'a11y-basics') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '每个元素都是一个盒子，由内容、内边距、边框、外边距四层组成。默认的 `content-box` 下，`width: 100px` 只是内容宽，加上 padding 和 border 会超过 100；`border-box` 下，`width` 是「连边框一起的总宽」，算起来符合直觉。几乎所有项目都会全局设成后者。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '每个元素都是一个盒子，由内容、内边距、边框、外边距四层组成。默认的 `content-box` 下，`width: 100px` 只是内容宽，加上 padding 和 border 会超过 100；`border-box` 下，`width` 是「连边框一起的总宽」，算起来符合直觉。几乎所有项目都会全局设成后者。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'css', '全局 border-box 与几个基础重置',
       '*, *::before, *::after {
  box-sizing: border-box;
}

body {
  margin: 0;
  line-height: 1.6;
  -webkit-font-smoothing: antialiased;
}

/* 图片默认是 inline，底部会有几像素空隙 */
img { display: block; max-width: 100%; height: auto; }

/* 表单控件默认不继承字体，要显式写 */
button, input, select, textarea { font: inherit; }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'css', title = '全局 border-box 与几个基础重置', body_md = '*, *::before, *::after {
  box-sizing: border-box;
}

body {
  margin: 0;
  line-height: 1.6;
  -webkit-font-smoothing: antialiased;
}

/* 图片默认是 inline，底部会有几像素空隙 */
img { display: block; max-width: 100%; height: auto; }

/* 表单控件默认不继承字体，要显式写 */
button, input, select, textarea { font: inherit; }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '外边距折叠是另一个高频困惑：相邻两个块级元素的上下 margin 会合并成较大的那个，而不是相加。父元素与第一个子元素之间也会发生折叠。这不是 bug，是 CSS 规范的行为。打破折叠的办法：给父元素加 padding 或 border、设 `overflow: hidden`、或者用 flex/grid 布局。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '外边距折叠是另一个高频困惑：相邻两个块级元素的上下 margin 会合并成较大的那个，而不是相加。父元素与第一个子元素之间也会发生折叠。这不是 bug，是 CSS 规范的行为。打破折叠的办法：给父元素加 padding 或 border、设 `overflow: hidden`、或者用 flex/grid 布局。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '层叠优先级',
       '| 权重 | 来源 | 例子 |
| --- | --- | --- |
| 1 | 行内 `!important` | 几乎不该用 |
| 2 | 作者样式 `!important` | 覆盖组件库时才用 |
| 3 | 行内 style | 动态计算值 |
| 4 | id 选择器 | `#app` |
| 5 | 类/属性/伪类 | `.btn:hover` |
| 6 | 元素/伪元素 | `div`、`::before` |

同权重时后面的覆盖前面的。样式不生效时先看优先级，再看「是不是根本没加载」，最后才怀疑选择器写错——这个顺序能省很多时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '层叠优先级', body_md = '| 权重 | 来源 | 例子 |
| --- | --- | --- |
| 1 | 行内 `!important` | 几乎不该用 |
| 2 | 作者样式 `!important` | 覆盖组件库时才用 |
| 3 | 行内 style | 动态计算值 |
| 4 | id 选择器 | `#app` |
| 5 | 类/属性/伪类 | `.btn:hover` |
| 6 | 元素/伪元素 | `div`、`::before` |

同权重时后面的覆盖前面的。样式不生效时先看优先级，再看「是不是根本没加载」，最后才怀疑选择器写错——这个顺序能省很多时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '用 DevTools 的 Computed 面板定位',
       '样式被覆盖时，Computed 里划掉的那一行会告诉你「哪条规则赢了」，点进去还能跳到源文件。比在代码里加一堆 `!important` 试错快得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用 DevTools 的 Computed 面板定位', body_md = '样式被覆盖时，Computed 里划掉的那一行会告诉你「哪条规则赢了」，点进去还能跳到源文件。比在代码里加一堆 `!important` 试错快得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-box-model') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Flex 是一维布局：一行或一列，元素按主轴排列、按交叉轴对齐。Grid 是二维布局：同时定义行与列，元素放进格子。选择标准很简单：只需要一个方向的排布用 Flex，需要同时控制行列用 Grid。两者不互斥，Grid 里的每个格子内部照样可以用 Flex。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Flex 是一维布局：一行或一列，元素按主轴排列、按交叉轴对齐。Grid 是二维布局：同时定义行与列，元素放进格子。选择标准很简单：只需要一个方向的排布用 Flex，需要同时控制行列用 Grid。两者不互斥，Grid 里的每个格子内部照样可以用 Flex。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'css', 'Flex 的五个常用属性',
       '.toolbar {
  display: flex;
  align-items: center;        /* 交叉轴对齐 */
  justify-content: space-between; /* 主轴分布 */
  gap: 12px;                  /* 间距，比 margin 干净 */
}

.toolbar .title { flex: 1 1 auto; min-width: 0; }  /* 可伸缩，允许被压缩 */
.toolbar .btn   { flex: 0 0 auto; }               /* 不伸不缩 */

/* min-width: 0 是关键：默认 min-width:auto 会让长文本
   撑破容器而不是省略号截断 */
.ellipsis { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'css', title = 'Flex 的五个常用属性', body_md = '.toolbar {
  display: flex;
  align-items: center;        /* 交叉轴对齐 */
  justify-content: space-between; /* 主轴分布 */
  gap: 12px;                  /* 间距，比 margin 干净 */
}

.toolbar .title { flex: 1 1 auto; min-width: 0; }  /* 可伸缩，允许被压缩 */
.toolbar .btn   { flex: 0 0 auto; }               /* 不伸不缩 */

/* min-width: 0 是关键：默认 min-width:auto 会让长文本
   撑破容器而不是省略号截断 */
.ellipsis { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`flex: 1` 的完整写法是 `flex: 1 1 0%`，意味着「可伸长、可收缩、基础宽度为 0」。而 `flex: auto` 是 `1 1 auto`，基础宽度取内容宽。两者在内容长度不一时表现完全不同——`flex:1` 会平均分配，`flex:auto` 会让内容多的占更宽。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`flex: 1` 的完整写法是 `flex: 1 1 0%`，意味着「可伸长、可收缩、基础宽度为 0」。而 `flex: auto` 是 `1 1 auto`，基础宽度取内容宽。两者在内容长度不一时表现完全不同——`flex:1` 会平均分配，`flex:auto` 会让内容多的占更宽。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常见布局与首选方案',
       '| 布局 | 方案 |
| --- | --- |
| 水平居中 | `display:flex; justify-content:center` |
| 两栏 + 固定侧栏 | Grid `grid-template-columns: 240px 1fr` |
| 卡片列表自动换行 | Grid `repeat(auto-fill, minmax(240px, 1fr))` |
| 页脚吸底 | Flex 列 + `margin-top:auto` |
| 圣杯布局 | Grid `grid-template-areas` |

`auto-fill` 与 `auto-fit` 的区别：前者保留空列，后者让已有元素拉伸填满。卡片少的时候，`auto-fit` 更好看。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常见布局与首选方案', body_md = '| 布局 | 方案 |
| --- | --- |
| 水平居中 | `display:flex; justify-content:center` |
| 两栏 + 固定侧栏 | Grid `grid-template-columns: 240px 1fr` |
| 卡片列表自动换行 | Grid `repeat(auto-fill, minmax(240px, 1fr))` |
| 页脚吸底 | Flex 列 + `margin-top:auto` |
| 圣杯布局 | Grid `grid-template-areas` |

`auto-fill` 与 `auto-fit` 的区别：前者保留空列，后者让已有元素拉伸填满。卡片少的时候，`auto-fit` 更好看。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别用 float 做布局了',
       '`float` 原本是给文字环绕图片用的，拿它做布局要清浮动、算宽度、处理高度塌陷。Flex/Grid 在所有现代浏览器都支持，没有理由再维护 float 布局。唯一还需要 `float` 的场景是「文字环绕图片」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别用 float 做布局了', body_md = '`float` 原本是给文字环绕图片用的，拿它做布局要清浮动、算宽度、处理高度塌陷。Flex/Grid 在所有现代浏览器都支持，没有理由再维护 float 布局。唯一还需要 `float` 的场景是「文字环绕图片」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-layout') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '响应式的第一步不是写媒体查询，是在 `<head>` 里加一行 viewport：`<meta name="viewport" content="width=device-width, initial-scale=1">`。少了它，手机浏览器会按 980px 的虚拟宽度渲染再缩小，所有媒体查询都按错误的宽度匹配，页面看起来「字特别小」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '响应式的第一步不是写媒体查询，是在 `<head>` 里加一行 viewport：`<meta name="viewport" content="width=device-width, initial-scale=1">`。少了它，手机浏览器会按 980px 的虚拟宽度渲染再缩小，所有媒体查询都按错误的宽度匹配，页面看起来「字特别小」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'css', '移动优先的断点写法',
       '/* 基础样式：手机 */
.grid { display: grid; gap: 16px; grid-template-columns: 1fr; }

/* 平板 */
@media (min-width: 640px) {
  .grid { grid-template-columns: repeat(2, 1fr); }
}

/* 桌面 */
@media (min-width: 1024px) {
  .grid { grid-template-columns: repeat(3, 1fr); }
}

/* 移动优先 = 用 min-width 逐级增强，
   而不是用 max-width 逐级修补 */', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'css', title = '移动优先的断点写法', body_md = '/* 基础样式：手机 */
.grid { display: grid; gap: 16px; grid-template-columns: 1fr; }

/* 平板 */
@media (min-width: 640px) {
  .grid { grid-template-columns: repeat(2, 1fr); }
}

/* 桌面 */
@media (min-width: 1024px) {
  .grid { grid-template-columns: repeat(3, 1fr); }
}

/* 移动优先 = 用 min-width 逐级增强，
   而不是用 max-width 逐级修补 */'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '移动优先的好处是「基础样式最少」，只加载手机需要的东西，大屏再逐步增强。反过来用 `max-width` 从桌面往下砍，基础样式会包含一堆手机上用不到的规则，越写越难维护。断点也不该按设备型号定，应该按「内容开始挤的位置」定。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '移动优先的好处是「基础样式最少」，只加载手机需要的东西，大屏再逐步增强。反过来用 `max-width` 从桌面往下砍，基础样式会包含一堆手机上用不到的规则，越写越难维护。断点也不该按设备型号定，应该按「内容开始挤的位置」定。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '更省事的三个现代工具',
       '| 工具 | 作用 | 例子 |
| --- | --- | --- |
| `clamp()` | 字号/间距自适应 | `font-size: clamp(16px, 2vw, 22px)` |
| `minmax()` | 网格弹性列 | `repeat(auto-fit, minmax(240px, 1fr))` |
| 容器查询 | 按父容器宽度适配 | `@container (min-width: 400px)` |

容器查询解决了「同一个卡片组件在侧栏和主区域要不同布局」的老问题——以前只能靠传不同的 class，现在组件可以自己感知容器宽度。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '更省事的三个现代工具', body_md = '| 工具 | 作用 | 例子 |
| --- | --- | --- |
| `clamp()` | 字号/间距自适应 | `font-size: clamp(16px, 2vw, 22px)` |
| `minmax()` | 网格弹性列 | `repeat(auto-fit, minmax(240px, 1fr))` |
| 容器查询 | 按父容器宽度适配 | `@container (min-width: 400px)` |

容器查询解决了「同一个卡片组件在侧栏和主区域要不同布局」的老问题——以前只能靠传不同的 class，现在组件可以自己感知容器宽度。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '用真机或 DevTools 的响应式模式验证',
       '只拖拽窗口宽度不够：移动端的视口、字体缩放、触摸目标大小都不一样。检查三件事：横向是否出现滚动条（`overflow-x`）、可点区域是否至少 44×44、长英文单词与长数字是否撑破容器。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用真机或 DevTools 的响应式模式验证', body_md = '只拖拽窗口宽度不够：移动端的视口、字体缩放、触摸目标大小都不一样。检查三件事：横向是否出现滚动条（`overflow-x`）、可点区域是否至少 44×44、长英文单词与长数字是否撑破容器。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'css-responsive') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JS 操作 DOM 有两个成本：查询（找元素）和修改（触发重排重绘）。性能问题几乎都出在「在循环里反复查询 + 反复修改」，把这两件事各自批量做一次，速度能差几十倍。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JS 操作 DOM 有两个成本：查询（找元素）和修改（触发重排重绘）。性能问题几乎都出在「在循环里反复查询 + 反复修改」，把这两件事各自批量做一次，速度能差几十倍。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '批量插入：别一条条 append',
       '// 慢：每次 append 都可能触发布局
items.forEach(i => list.appendChild(render(i)));

// 快：先在 DocumentFragment 里拼好，一次插入
const frag = document.createDocumentFragment();
items.forEach(i => frag.appendChild(render(i)));
list.appendChild(frag);

// 更快（结构简单时）：一次 innerHTML
list.innerHTML = items.map(renderHtml).join("");

// 但 innerHTML 有 XSS 风险：拼接了用户输入就必须转义', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '批量插入：别一条条 append', body_md = '// 慢：每次 append 都可能触发布局
items.forEach(i => list.appendChild(render(i)));

// 快：先在 DocumentFragment 里拼好，一次插入
const frag = document.createDocumentFragment();
items.forEach(i => frag.appendChild(render(i)));
list.appendChild(frag);

// 更快（结构简单时）：一次 innerHTML
list.innerHTML = items.map(renderHtml).join("");

// 但 innerHTML 有 XSS 风险：拼接了用户输入就必须转义'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`innerHTML` 会把字符串当 HTML 解析，用户输入里的 `<img onerror=...>` 会直接执行——这是最常见的 XSS 入口。插入纯文本用 `textContent`，插入结构用 DOM API 或模板 + 转义，确实需要渲染富文本时用经过配置的 sanitizer。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`innerHTML` 会把字符串当 HTML 解析，用户输入里的 `<img onerror=...>` 会直接执行——这是最常见的 XSS 入口。插入纯文本用 `textContent`，插入结构用 DOM API 或模板 + 转义，确实需要渲染富文本时用经过配置的 sanitizer。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '插入内容的三种方式',
       '| 方式 | 解析 HTML | XSS 风险 | 用途 |
| --- | --- | --- | --- |
| `textContent` | 否 | 无 | 纯文本 |
| `innerHTML` | 是 | 高 | 可信的静态模板 |
| `insertAdjacentHTML` | 是 | 高 | 局部插入可信片段 |
| `createElement` + `textContent` | 否 | 无 | 动态内容 |

记住一条：**只要字符串里可能含用户输入，就不能进 `innerHTML`**。这条规则能挡住绝大多数前端 XSS。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '插入内容的三种方式', body_md = '| 方式 | 解析 HTML | XSS 风险 | 用途 |
| --- | --- | --- | --- |
| `textContent` | 否 | 无 | 纯文本 |
| `innerHTML` | 是 | 高 | 可信的静态模板 |
| `insertAdjacentHTML` | 是 | 高 | 局部插入可信片段 |
| `createElement` + `textContent` | 否 | 无 | 动态内容 |

记住一条：**只要字符串里可能含用户输入，就不能进 `innerHTML`**。这条规则能挡住绝大多数前端 XSS。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '查询结果要缓存',
       '`document.querySelector(".item")` 在循环里调用，每次都要遍历 DOM。把结果存进变量，或者在插入前一次性 `querySelectorAll` 拿数组，是成本最低的优化。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '查询结果要缓存', body_md = '`document.querySelector(".item")` 在循环里调用，每次都要遍历 DOM。把结果存进变量，或者在插入前一次性 `querySelectorAll` 拿数组，是成本最低的优化。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-dom-manipulation') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`fetch` 是浏览器原生的请求 API，返回 Promise。它有一个反直觉的行为：**HTTP 4xx/5xx 不会让 Promise 失败**，只有网络层错误（断网、DNS 失败、CORS 拦截）才会 reject。所以「请求失败没进 catch」是这个 API 最常见的问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`fetch` 是浏览器原生的请求 API，返回 Promise。它有一个反直觉的行为：**HTTP 4xx/5xx 不会让 Promise 失败**，只有网络层错误（断网、DNS 失败、CORS 拦截）才会 reject。所以「请求失败没进 catch」是这个 API 最常见的问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '正确判断请求是否成功',
       '// 错误：以为 catch 能接住 500
try {
  const res = await fetch("/api/v1/orders");
  const data = await res.json();     // 500 时这里会抛 JSON 解析错误
} catch (e) { /* 以为能接住 500，其实接不住 */ }

// 正确：先看 res.ok
const res = await fetch("/api/v1/orders");
if (!res.ok) {
  const problem = await res.json().catch(() => ({}));
  throw new ApiError(res.status, problem.title ?? res.statusText);
}
const data = await res.json();

// 注意：204 No Content 没有 body，直接 res.json() 会抛错', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '正确判断请求是否成功', body_md = '// 错误：以为 catch 能接住 500
try {
  const res = await fetch("/api/v1/orders");
  const data = await res.json();     // 500 时这里会抛 JSON 解析错误
} catch (e) { /* 以为能接住 500，其实接不住 */ }

// 正确：先看 res.ok
const res = await fetch("/api/v1/orders");
if (!res.ok) {
  const problem = await res.json().catch(() => ({}));
  throw new ApiError(res.status, problem.title ?? res.statusText);
}
const data = await res.json();

// 注意：204 No Content 没有 body，直接 res.json() 会抛错'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '另一个高频问题是「请求没有超时」。`fetch` 没有 timeout 参数，网络卡住时会一直挂着，用户看到的是「按钮转圈转到天荒地老」。用 `AbortController` 加超时，是每个请求封装都该做的事。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '另一个高频问题是「请求没有超时」。`fetch` 没有 timeout 参数，网络卡住时会一直挂着，用户看到的是「按钮转圈转到天荒地老」。用 `AbortController` 加超时，是每个请求封装都该做的事。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, 'js', '超时与取消',
       'async function request(url, { timeout = 10000, ...opt } = {}) {
  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), timeout);
  try {
    return await fetch(url, { ...opt, signal: ctrl.signal });
  } finally {
    clearTimeout(timer);          // 无论成功失败都要清，否则定时器泄漏
  }
}

// abort 时抛的是 DOMException，name === "AbortError"
// 要和「真正的请求失败」区分开，否则超时会被当成业务错误弹提示', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '超时与取消', body_md = 'async function request(url, { timeout = 10000, ...opt } = {}) {
  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), timeout);
  try {
    return await fetch(url, { ...opt, signal: ctrl.signal });
  } finally {
    clearTimeout(timer);          // 无论成功失败都要清，否则定时器泄漏
  }
}

// abort 时抛的是 DOMException，name === "AbortError"
// 要和「真正的请求失败」区分开，否则超时会被当成业务错误弹提示'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '并发请求用 allSettled 而不是 all',
       '`Promise.all` 有一个失败就整体失败，其余结果拿不到。页面上同时拉多个模块的数据时，一个接口挂了不该让整页空白，用 `Promise.allSettled` 拿到每个结果，再分别渲染。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '并发请求用 allSettled 而不是 all', body_md = '`Promise.all` 有一个失败就整体失败，其余结果拿不到。页面上同时拉多个模块的数据时，一个接口挂了不该让整页空白，用 `Promise.allSettled` 拿到每个结果，再分别渲染。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'js-fetch-async') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '单页应用（SPA）把「换页面」变成了「换组件」，好处是不再整页刷新、交互连续；代价是原本由浏览器管的东西——路由、滚动位置、加载状态——全要自己管。状态管理本质上就是在处理这份「原本免费、现在要自己维护」的复杂度。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '单页应用（SPA）把「换页面」变成了「换组件」，好处是不再整页刷新、交互连续；代价是原本由浏览器管的东西——路由、滚动位置、加载状态——全要自己管。状态管理本质上就是在处理这份「原本免费、现在要自己维护」的复杂度。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三类状态，别混在一起',
       '| 类型 | 例子 | 放哪 |
| --- | --- | --- |
| 局部 UI 状态 | 弹窗开关、输入框内容 | 组件内部 |
| 全局 UI 状态 | 主题、登录用户、侧栏折叠 | 全局 store |
| 服务端状态 | 列表数据、详情 | 请求库缓存（如 TanStack Query） |

把服务端数据塞进全局 store 是最常见的误区：要自己实现缓存、失效、重试、并发去重，而这些请求库都做好了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三类状态，别混在一起', body_md = '| 类型 | 例子 | 放哪 |
| --- | --- | --- |
| 局部 UI 状态 | 弹窗开关、输入框内容 | 组件内部 |
| 全局 UI 状态 | 主题、登录用户、侧栏折叠 | 全局 store |
| 服务端状态 | 列表数据、详情 | 请求库缓存（如 TanStack Query） |

把服务端数据塞进全局 store 是最常见的误区：要自己实现缓存、失效、重试、并发去重，而这些请求库都做好了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'js', '一个够用的判断顺序',
       '// 1. 能算出来的，不要存
const fullName = computed(() => `${first.value} ${last.value}`);

// 2. 只有一个组件用的，留在组件里
const open = ref(false);

// 3. 兄弟组件共享的，提到最近公共父级
//    或用 provide/inject

// 4. 跨页面共享的，才进全局 store
const user = useUserStore();

// 5. 来自接口的，交给请求库管缓存
const { data, isLoading, error } = useQuery(["orders"], fetchOrders);', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '一个够用的判断顺序', body_md = '// 1. 能算出来的，不要存
const fullName = computed(() => `${first.value} ${last.value}`);

// 2. 只有一个组件用的，留在组件里
const open = ref(false);

// 3. 兄弟组件共享的，提到最近公共父级
//    或用 provide/inject

// 4. 跨页面共享的，才进全局 store
const user = useUserStore();

// 5. 来自接口的，交给请求库管缓存
const { data, isLoading, error } = useQuery(["orders"], fetchOrders);'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '「能算出来的不要存」这条规则能消掉一大半同步 bug。把 `total` 存成 state、再在每次增删时手动更新，迟早会出现「总数和列表对不上」。用 `computed` 从源数据推导，就永远不会不一致。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「能算出来的不要存」这条规则能消掉一大半同步 bug。把 `total` 存成 state、再在每次增删时手动更新，迟早会出现「总数和列表对不上」。用 `computed` 从源数据推导，就永远不会不一致。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'URL 也是状态',
       '筛选条件、页码、选中的标签页，都应该反映在 URL 上。这样刷新不丢、能分享、能前进后退。存在组件 state 里，用户按一下刷新就回到初始态——这是「体验差」里最容易被忽略的一条。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'URL 也是状态', body_md = '筛选条件、页码、选中的标签页，都应该反映在 URL 上。这样刷新不丢、能分享、能前进后退。存在组件 state 里，用户按一下刷新就回到初始态——这是「体验差」里最容易被忽略的一条。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'spa-state-overview') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '拆组件的标准不是「代码行数」，而是「变更的理由是否一致」。一个组件里同时有数据请求、格式化、布局、交互，任何一个原因改动都要碰它，它就会变成谁都不敢动的巨型文件。按「谁会因为什么原因改它」来切，比按行数切合理。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '拆组件的标准不是「代码行数」，而是「变更的理由是否一致」。一个组件里同时有数据请求、格式化、布局、交互，任何一个原因改动都要碰它，它就会变成谁都不敢动的巨型文件。按「谁会因为什么原因改它」来切，比按行数切合理。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '拆分的四个信号',
       '| 信号 | 说明 |
| --- | --- |
| 有多份独立状态 | 三块互不相关的数据挤在一起 |
| 模板里有明显分区 | 头部/列表/分页各自成型 |
| 同样的结构出现两次 | 该抽成组件了 |
| 测试需要大量准备 | 依赖太多，该拆出纯展示层 |

「同样的结构出现两次」是最可靠的信号：第二次复制粘贴时抽出来，成本最低，时机最好；等到第五次就改不动了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '拆分的四个信号', body_md = '| 信号 | 说明 |
| --- | --- |
| 有多份独立状态 | 三块互不相关的数据挤在一起 |
| 模板里有明显分区 | 头部/列表/分页各自成型 |
| 同样的结构出现两次 | 该抽成组件了 |
| 测试需要大量准备 | 依赖太多，该拆出纯展示层 |

「同样的结构出现两次」是最可靠的信号：第二次复制粘贴时抽出来，成本最低，时机最好；等到第五次就改不动了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'html', '容器组件与展示组件',
       '<!-- 容器：只管取数与状态 -->
<script setup>
const { data, isLoading } = useQuery(["orders"], fetchOrders);
</script>
<template>
  <OrderList :orders="data" :loading="isLoading" @select="goDetail" />
</template>

<!-- 展示：只吃 props、只发事件，可以单独在 Storybook 里看 -->
<script setup>
defineProps({ orders: Array, loading: Boolean });
defineEmits(["select"]);
</script>

<!-- 好处：展示组件没有网络依赖，测试与复用都简单 -->', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '容器组件与展示组件', body_md = '<!-- 容器：只管取数与状态 -->
<script setup>
const { data, isLoading } = useQuery(["orders"], fetchOrders);
</script>
<template>
  <OrderList :orders="data" :loading="isLoading" @select="goDetail" />
</template>

<!-- 展示：只吃 props、只发事件，可以单独在 Storybook 里看 -->
<script setup>
defineProps({ orders: Array, loading: Boolean });
defineEmits(["select"]);
</script>

<!-- 好处：展示组件没有网络依赖，测试与复用都简单 -->'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '数据流向要单向：父传子用 props，子告父用事件（或回调）。子组件直接改父组件的状态，短期省事，长期会让「谁改了这个值」无从追查。Vue 的 `v-model`、React 的受控组件，本质都是把这条单向流包装得更好用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '数据流向要单向：父传子用 props，子告父用事件（或回调）。子组件直接改父组件的状态，短期省事，长期会让「谁改了这个值」无从追查。Vue 的 `v-model`、React 的受控组件，本质都是把这条单向流包装得更好用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别为了复用而过度抽象',
       '三个页面各有一点点差异，不要立刻抽成一个带十个 props 的「万能组件」。先复制，等第三次出现时再抽象——这时的抽象才知道哪些是真共性。过早抽象比重复代码更难维护。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别为了复用而过度抽象', body_md = '三个页面各有一点点差异，不要立刻抽成一个带十个 props 的「万能组件」。先复制，等第三次出现时再抽象——这时的抽象才知道哪些是真共性。过早抽象比重复代码更难维护。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'component-thinking') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '前端路由做两件事：把 URL 映射到组件、在切换时更新 URL 而不刷新页面。两种实现：hash（`#/courses`，靠 `hashchange`）与 history（`/courses`，靠 `pushState`）。history 模式 URL 干净，但要求服务端把所有未知路径回退到 `index.html`，否则用户刷新就 404。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '前端路由做两件事：把 URL 映射到组件、在切换时更新 URL 而不刷新页面。两种实现：hash（`#/courses`，靠 `hashchange`）与 history（`/courses`，靠 `pushState`）。history 模式 URL 干净，但要求服务端把所有未知路径回退到 `index.html`，否则用户刷新就 404。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '两种模式',
       '| 维度 | hash | history |
| --- | --- | --- |
| URL 形态 | `/#/courses` | `/courses` |
| 服务端配置 | 不需要 | 需要回退到 index.html |
| 兼容性 | 极好 | 现代浏览器均可 |
| SEO | 差 | 好（配合 SSR 更好） |

「刷新 404」是 history 模式最常见的上线事故，原因是静态服务器按路径找文件，找不到就返回 404——而路由是前端的事，服务端并不知道。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '两种模式', body_md = '| 维度 | hash | history |
| --- | --- | --- |
| URL 形态 | `/#/courses` | `/courses` |
| 服务端配置 | 不需要 | 需要回退到 index.html |
| 兼容性 | 极好 | 现代浏览器均可 |
| SEO | 差 | 好（配合 SSR 更好） |

「刷新 404」是 history 模式最常见的上线事故，原因是静态服务器按路径找文件，找不到就返回 404——而路由是前端的事，服务端并不知道。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, NULL, 'Nginx 的 history 回退',
       'location / {
    try_files $uri $uri/ /index.html;
}

# 注意：/api 要单独 location 且不参与回退，
# 否则接口 404 会被替换成 index.html，
# 前端拿到一段 HTML 去 JSON.parse，报错信息完全误导

location /api/ {
    proxy_pass http://backend;
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = 'Nginx 的 history 回退', body_md = 'location / {
    try_files $uri $uri/ /index.html;
}

# 注意：/api 要单独 location 且不参与回退，
# 否则接口 404 会被替换成 index.html，
# 前端拿到一段 HTML 去 JSON.parse，报错信息完全误导

location /api/ {
    proxy_pass http://backend;
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '路由还要承担「权限」与「加载」两件事。未登录访问受保护页面时，路由守卫应重定向到登录并记住来源；按路由拆包（懒加载）能把首屏体积降下来。这两件事都放在路由层，比散落在组件里清楚。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '路由还要承担「权限」与「加载」两件事。未登录访问受保护页面时，路由守卫应重定向到登录并记住来源；按路由拆包（懒加载）能把首屏体积降下来。这两件事都放在路由层，比散落在组件里清楚。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '切换路由要处理滚动与焦点',
       'SPA 换页不会自动滚到顶部，用户点进详情页可能停在页面中间。在路由切换后主动 `scrollTo(0,0)`，并把焦点移到主标题上，既修了体验，也让读屏用户知道「页面变了」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '切换路由要处理滚动与焦点', body_md = 'SPA 换页不会自动滚到顶部，用户点进详情页可能停在页面中间。在路由切换后主动 `scrollTo(0,0)`，并把焦点移到主标题上，既修了体验，也让读屏用户知道「页面变了」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-routing') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '现代前端必须经过构建：把 `.vue`/`.tsx` 编译成 JS、把 CSS 预处理、把依赖打包或预构建、把资源加 hash。Vite 的开发服务器用原生 ESM 按需加载，启动是毫秒级；构建产物则交给 Rollup 做优化。理解这条「开发快、生产小」的分工，能解释大部分配置项。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '现代前端必须经过构建：把 `.vue`/`.tsx` 编译成 JS、把 CSS 预处理、把依赖打包或预构建、把资源加 hash。Vite 的开发服务器用原生 ESM 按需加载，启动是毫秒级；构建产物则交给 Rollup 做优化。理解这条「开发快、生产小」的分工，能解释大部分配置项。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '几个关键概念',
       '| 概念 | 作用 | 注意 |
| --- | --- | --- |
| 依赖预构建 | 把 CommonJS 依赖转成 ESM | 首次启动会做一次 |
| HMR | 改代码不刷新页面 | 状态可保留，但有时需要手动刷新 |
| 代码分割 | 按路由/动态导入拆包 | 首屏只加载需要的 |
| 资源 hash | 文件名带内容指纹 | 配合长缓存 |

HMR 失效时不要急着重启，先看控制台有没有「模块循环依赖」的警告——循环依赖常常表现为「改了没反应」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '几个关键概念', body_md = '| 概念 | 作用 | 注意 |
| --- | --- | --- |
| 依赖预构建 | 把 CommonJS 依赖转成 ESM | 首次启动会做一次 |
| HMR | 改代码不刷新页面 | 状态可保留，但有时需要手动刷新 |
| 代码分割 | 按路由/动态导入拆包 | 首屏只加载需要的 |
| 资源 hash | 文件名带内容指纹 | 配合长缓存 |

HMR 失效时不要急着重启，先看控制台有没有「模块循环依赖」的警告——循环依赖常常表现为「改了没反应」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'js', '一份够用的 vite 配置',
       '// vite.config.ts
export default defineConfig({
  server: {
    port: 5173,
    proxy: {
      "/api": { target: "http://localhost:8080", changeOrigin: true },
    },
  },
  build: {
    sourcemap: true,               // 线上排错靠它
    rollupOptions: {
      output: {
        manualChunks: { vendor: ["vue", "vue-router"] },
      },
    },
  },
});

// 环境变量必须以 VITE_ 开头才会注入前端
// 任何注入前端的变量都等于公开，不要放密钥', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '一份够用的 vite 配置', body_md = '// vite.config.ts
export default defineConfig({
  server: {
    port: 5173,
    proxy: {
      "/api": { target: "http://localhost:8080", changeOrigin: true },
    },
  },
  build: {
    sourcemap: true,               // 线上排错靠它
    rollupOptions: {
      output: {
        manualChunks: { vendor: ["vue", "vue-router"] },
      },
    },
  },
});

// 环境变量必须以 VITE_ 开头才会注入前端
// 任何注入前端的变量都等于公开，不要放密钥'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '环境变量的边界要划清楚：前端能读到的变量会被打包进 JS 文件，任何人打开 DevTools 都能看到。所以 `VITE_API_BASE` 可以放，`VITE_API_SECRET` 绝对不能。需要密钥的调用一律走后端代理。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '环境变量的边界要划清楚：前端能读到的变量会被打包进 JS 文件，任何人打开 DevTools 都能看到。所以 `VITE_API_BASE` 可以放，`VITE_API_SECRET` 绝对不能。需要密钥的调用一律走后端代理。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'sourcemap 要不要上线',
       '上线 sourcemap 能让线上报错的堆栈可读，但也等于公开源码结构。折中做法是生成 sourcemap 但不上传到静态目录，而是上传到错误监控平台，由它做符号化。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'sourcemap 要不要上线', body_md = '上线 sourcemap 能让线上报错的堆栈可读，但也等于公开源码结构。折中做法是生成 sourcemap 但不上传到静态目录，而是上传到错误监控平台，由它做符号化。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'build-tooling') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '前端质量工具分三类：格式化（Prettier，管空格引号）、静态检查（ESLint，管可疑写法）、类型检查（TypeScript / vue-tsc，管数据形状）。三者职责不重叠，一起用才完整——只上 Prettier 等于只解决了排版。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '前端质量工具分三类：格式化（Prettier，管空格引号）、静态检查（ESLint，管可疑写法）、类型检查（TypeScript / vue-tsc，管数据形状）。三者职责不重叠，一起用才完整——只上 Prettier 等于只解决了排版。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三类工具的分工',
       '| 工具 | 管什么 | 不管什么 |
| --- | --- | --- |
| Prettier | 缩进、引号、换行 | 逻辑问题 |
| ESLint | 未使用变量、hooks 依赖、可疑写法 | 类型 |
| TypeScript | 类型不匹配、属性缺失 | 运行时数据 |

TypeScript 只保证「编译期」，接口返回的数据在运行时仍可能是任何形状。所以类型断言要慎用，外部数据要校验。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三类工具的分工', body_md = '| 工具 | 管什么 | 不管什么 |
| --- | --- | --- |
| Prettier | 缩进、引号、换行 | 逻辑问题 |
| ESLint | 未使用变量、hooks 依赖、可疑写法 | 类型 |
| TypeScript | 类型不匹配、属性缺失 | 运行时数据 |

TypeScript 只保证「编译期」，接口返回的数据在运行时仍可能是任何形状。所以类型断言要慎用，外部数据要校验。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'ts', '别用 as 骗过编译器',
       '// 危险：编译器信了，运行时可能炸
const user = (await res.json()) as User;
user.profile.name;          // profile 可能是 undefined

// 安全：先校验再断言
const raw: unknown = await res.json();
if (!isUser(raw)) throw new Error("响应格式不符");
const user: User = raw;

function isUser(v: unknown): v is User {
  return typeof v === "object" && v !== null && "id" in v;
}

// 或者用 zod 之类的 schema 校验，顺手得到类型', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'ts', title = '别用 as 骗过编译器', body_md = '// 危险：编译器信了，运行时可能炸
const user = (await res.json()) as User;
user.profile.name;          // profile 可能是 undefined

// 安全：先校验再断言
const raw: unknown = await res.json();
if (!isUser(raw)) throw new Error("响应格式不符");
const user: User = raw;

function isUser(v: unknown): v is User {
  return typeof v === "object" && v !== null && "id" in v;
}

// 或者用 zod 之类的 schema 校验，顺手得到类型'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '把检查放进提交钩子，比靠自觉有效得多。`lint-staged` 只检查改动的文件，速度快，不会让人想跳过。关键是「报错就挡住提交」，一旦允许 `--no-verify`，规范就形同虚设。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '把检查放进提交钩子，比靠自觉有效得多。`lint-staged` 只检查改动的文件，速度快，不会让人想跳过。关键是「报错就挡住提交」，一旦允许 `--no-verify`，规范就形同虚设。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '类型报错不要一路 any',
       '`any` 会让类型检查在此处失效，还会传染给调用方。实在拿不准时用 `unknown` + 收窄，它强制你在使用前判断类型，比 `any` 安全一个量级。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '类型报错不要一路 any', body_md = '`any` 会让类型检查在此处失效，还会传染给调用方。实在拿不准时用 `unknown` + 收窄，它强制你在使用前判断类型，比 `any` 安全一个量级。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-quality') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '性能优化最容易犯的错是「凭感觉优化」。先看指标：LCP（最大内容绘制，管「多久看到主要内容」）、INP（交互到下次绘制，管「点了多久有反应」）、CLS（布局偏移，管「内容会不会乱跳」）。三个指标对应三类完全不同的优化手段。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '性能优化最容易犯的错是「凭感觉优化」。先看指标：LCP（最大内容绘制，管「多久看到主要内容」）、INP（交互到下次绘制，管「点了多久有反应」）、CLS（布局偏移，管「内容会不会乱跳」）。三个指标对应三类完全不同的优化手段。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三个指标与主要手段',
       '| 指标 | 衡量 | 主要手段 |
| --- | --- | --- |
| LCP | 首屏主要内容出现时间 | 减小图片、预加载关键资源、SSR |
| INP | 交互响应延迟 | 拆长任务、减少主线程阻塞 |
| CLS | 布局稳定性 | 图片定尺寸、字体预加载、预留占位 |

CLS 最容易被忽略：图片没写宽高、广告位后插入、字体替换，都会让内容「跳一下」，用户点到一半发现按错了地方。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三个指标与主要手段', body_md = '| 指标 | 衡量 | 主要手段 |
| --- | --- | --- |
| LCP | 首屏主要内容出现时间 | 减小图片、预加载关键资源、SSR |
| INP | 交互响应延迟 | 拆长任务、减少主线程阻塞 |
| CLS | 布局稳定性 | 图片定尺寸、字体预加载、预留占位 |

CLS 最容易被忽略：图片没写宽高、广告位后插入、字体替换，都会让内容「跳一下」，用户点到一半发现按错了地方。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'html', '三个立竿见影的改动',
       '<!-- 1. 图片写死尺寸 + 懒加载非首屏 -->
<img src="cover.webp" width="640" height="360"
     loading="lazy" decoding="async" alt="课程封面">

<!-- 2. 首屏关键资源预加载 -->
<link rel="preload" href="/fonts/inter.woff2" as="font"
      type="font/woff2" crossorigin>

<!-- 3. 字体用 font-display: swap，避免文字长时间不可见 -->
<style>
  @font-face { font-family: Inter; src: url(/fonts/inter.woff2);
               font-display: swap; }
</style>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '三个立竿见影的改动', body_md = '<!-- 1. 图片写死尺寸 + 懒加载非首屏 -->
<img src="cover.webp" width="640" height="360"
     loading="lazy" decoding="async" alt="课程封面">

<!-- 2. 首屏关键资源预加载 -->
<link rel="preload" href="/fonts/inter.woff2" as="font"
      type="font/woff2" crossorigin>

<!-- 3. 字体用 font-display: swap，避免文字长时间不可见 -->
<style>
  @font-face { font-family: Inter; src: url(/fonts/inter.woff2);
               font-display: swap; }
</style>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       'INP 差的根因通常是「主线程被长任务占住」。一个 300ms 的同步计算，会让这期间所有点击都排队。解法是把大任务切片（`requestIdleCallback`、`setTimeout` 分片）、把重计算挪到 Web Worker、或者减少首屏要执行的 JS。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'INP 差的根因通常是「主线程被长任务占住」。一个 300ms 的同步计算，会让这期间所有点击都排队。解法是把大任务切片（`requestIdleCallback`、`setTimeout` 分片）、把重计算挪到 Web Worker、或者减少首屏要执行的 JS。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先量再改，改完再量',
       'Lighthouse 的分数会随环境波动，别把它当唯一标准。用真实用户监控（RUM）看 P75，比实验室数据更接近体感。每次只改一项，确认指标动了，再改下一项——否则你不知道是哪项改动起了作用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先量再改，改完再量', body_md = 'Lighthouse 的分数会随环境波动，别把它当唯一标准。用真实用户监控（RUM）看 P75，比实验室数据更接近体感。每次只改一项，确认指标动了，再改下一项——否则你不知道是哪项改动起了作用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'web-performance') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '接口一定会慢、一定会失败。界面如果没有为这两种情况设计，用户看到的就是「白屏」和「转圈转到永远」。加载态、空状态、错误态，三者的设计成本很低，但决定了产品「靠不靠谱」的观感。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '接口一定会慢、一定会失败。界面如果没有为这两种情况设计，用户看到的就是「白屏」和「转圈转到永远」。加载态、空状态、错误态，三者的设计成本很低，但决定了产品「靠不靠谱」的观感。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '四种状态',
       '| 状态 | 界面 | 要求 |
| --- | --- | --- |
| 加载中 | 骨架屏或占位 | 与最终布局同尺寸，避免跳动 |
| 空 | 说明 + 引导操作 | 不要只显示「暂无数据」 |
| 失败 | 原因 + 重试按钮 | 保留已有内容 |
| 部分失败 | 局部降级 | 一块挂了不影响整页 |

「空」和「失败」必须区分：查询成功但没结果，和查询失败，用户该做的事完全不同。都显示「暂无数据」，用户会以为数据丢了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '四种状态', body_md = '| 状态 | 界面 | 要求 |
| --- | --- | --- |
| 加载中 | 骨架屏或占位 | 与最终布局同尺寸，避免跳动 |
| 空 | 说明 + 引导操作 | 不要只显示「暂无数据」 |
| 失败 | 原因 + 重试按钮 | 保留已有内容 |
| 部分失败 | 局部降级 | 一块挂了不影响整页 |

「空」和「失败」必须区分：查询成功但没结果，和查询失败，用户该做的事完全不同。都显示「暂无数据」，用户会以为数据丢了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'html', '骨架屏要和真实布局同尺寸',
       '<div class="card" aria-busy="true">
  <div class="skeleton" style="width:60%;height:20px"></div>
  <div class="skeleton" style="width:100%;height:14px;margin-top:12px"></div>
  <div class="skeleton" style="width:80%;height:14px;margin-top:8px"></div>
</div>

<!-- 关键：骨架的高度与最终内容一致，否则加载完会跳一下，CLS 直接变差 -->
<!-- 加 aria-busy 让读屏知道正在加载 -->', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '骨架屏要和真实布局同尺寸', body_md = '<div class="card" aria-busy="true">
  <div class="skeleton" style="width:60%;height:20px"></div>
  <div class="skeleton" style="width:100%;height:14px;margin-top:12px"></div>
  <div class="skeleton" style="width:80%;height:14px;margin-top:8px"></div>
</div>

<!-- 关键：骨架的高度与最终内容一致，否则加载完会跳一下，CLS 直接变差 -->
<!-- 加 aria-busy 让读屏知道正在加载 -->'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '错误态要给「可操作的下一步」，而不是只报错。「加载失败」让人无从下手；「加载失败，请检查网络后重试 [重试]」就有出路。如果是权限问题，还应该直接给「去登录」的入口。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '错误态要给「可操作的下一步」，而不是只报错。「加载失败」让人无从下手；「加载失败，请检查网络后重试 [重试]」就有出路。如果是权限问题，还应该直接给「去登录」的入口。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别用全局 loading 遮罩',
       '一个请求就把整页盖住，用户连已经加载好的内容都看不了。按区块给加载态，让页面「逐块亮起来」，体感快很多——而且某一块失败时，其余内容仍然可用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别用全局 loading 遮罩', body_md = '一个请求就把整页盖住，用户连已经加载好的内容都看不了。按区块给加载态，让页面「逐块亮起来」，体感快很多——而且某一块失败时，其余内容仍然可用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-loading') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '本地开发时，前端跑在 5173、后端跑在 8080，直接请求就是跨域。正确做法是用开发服务器代理：浏览器请求 `/api/...`（同源），由 Vite 转发到后端。这样浏览器看不到跨域，Cookie 也能正常带。比在服务端开 `Access-Control-Allow-Origin: *` 干净得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '本地开发时，前端跑在 5173、后端跑在 8080，直接请求就是跨域。正确做法是用开发服务器代理：浏览器请求 `/api/...`（同源），由 Vite 转发到后端。这样浏览器看不到跨域，Cookie 也能正常带。比在服务端开 `Access-Control-Allow-Origin: *` 干净得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '代理与 baseURL',
       '// vite.config.ts
server: {
  proxy: {
    "/api": {
      target: "http://localhost:8080",
      changeOrigin: true,      // 改写 Host 头，避免后端按 Host 校验失败
      // rewrite: p => p.replace(/^\/api/, ""),   // 后端没有 /api 前缀时才用
    },
  },
}

// 请求封装里只写相对路径
const base = import.meta.env.VITE_API_BASE ?? "";   // 生产留空，走同源
fetch(`${base}/api/v1/courses`);

// 关键：baseURL 不要硬编码成 http://localhost:8080
// 否则上线后请求打到用户自己的电脑', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '代理与 baseURL', body_md = '// vite.config.ts
server: {
  proxy: {
    "/api": {
      target: "http://localhost:8080",
      changeOrigin: true,      // 改写 Host 头，避免后端按 Host 校验失败
      // rewrite: p => p.replace(/^\/api/, ""),   // 后端没有 /api 前缀时才用
    },
  },
}

// 请求封装里只写相对路径
const base = import.meta.env.VITE_API_BASE ?? "";   // 生产留空，走同源
fetch(`${base}/api/v1/courses`);

// 关键：baseURL 不要硬编码成 http://localhost:8080
// 否则上线后请求打到用户自己的电脑'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '联调卡住时按顺序排查：路径前缀对不对（`/api` 有没有被重复拼）、方法对不对、`Content-Type` 有没有带、Cookie 有没有发出去。前三条用 curl 就能验证，第四条看 DevTools 的请求头里有没有 `Cookie`。代理模式下 Cookie 的 `Domain` 要留空，否则写不到 `localhost`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '联调卡住时按顺序排查：路径前缀对不对（`/api` 有没有被重复拼）、方法对不对、`Content-Type` 有没有带、Cookie 有没有发出去。前三条用 curl 就能验证，第四条看 DevTools 的请求头里有没有 `Cookie`。代理模式下 Cookie 的 `Domain` 要留空，否则写不到 `localhost`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '联调常见问题',
       '| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 404 且返回 HTML | 代理没配，打到前端服务器 | 检查 proxy 规则 |
| 405 | 方法不对 | 核对契约 |
| 401 | 没带 Cookie/Token | 看请求头 |
| 415 | 缺 Content-Type | 加上 `application/json` |
| 重复 `/api/api` | baseURL 与路径都有前缀 | 只留一处 |

「返回 HTML 的 404」是最有辨识度的信号：说明请求根本没到后端，而是被前端服务器当静态路径处理了。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '联调常见问题', body_md = '| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 404 且返回 HTML | 代理没配，打到前端服务器 | 检查 proxy 规则 |
| 405 | 方法不对 | 核对契约 |
| 401 | 没带 Cookie/Token | 看请求头 |
| 415 | 缺 Content-Type | 加上 `application/json` |
| 重复 `/api/api` | baseURL 与路径都有前缀 | 只留一处 |

「返回 HTML 的 404」是最有辨识度的信号：说明请求根本没到后端，而是被前端服务器当静态路径处理了。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '环境变量只在构建时生效',
       'Vite 的 `import.meta.env` 在构建时被替换成字面量，所以「同一个包切环境」是做不到的。需要运行时配置就用一个 `config.js` 在启动时加载，或者每个环境各构建一次。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '环境变量只在构建时生效', body_md = 'Vite 的 `import.meta.env` 在构建时被替换成字面量，所以「同一个包切环境」是做不到的。需要运行时配置就用一个 `config.js` 在启动时加载，或者每个环境各构建一次。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-api-proxy') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '前端部署的本质是「把构建产物放到能访问的地方」。产物是一堆静态文件：`index.html` + 带 hash 的 JS/CSS + 图片。部署的质量取决于两件事：缓存策略对不对、路由回退配没配。这两条错了，用户会看到白屏或旧版本。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '前端部署的本质是「把构建产物放到能访问的地方」。产物是一堆静态文件：`index.html` + 带 hash 的 JS/CSS + 图片。部署的质量取决于两件事：缓存策略对不对、路由回退配没配。这两条错了，用户会看到白屏或旧版本。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '缓存策略',
       '| 文件 | 缓存 | 原因 |
| --- | --- | --- |
| `index.html` | `no-cache` | 它指向最新的 hash 资源 |
| `app.[hash].js` | 一年 + immutable | 内容变则文件名变 |
| 图片/字体 | 长缓存 | 通常带 hash 或很少变 |

`index.html` 被缓存是「发版后用户还看到旧页面」的头号原因。它必须每次回源校验，才能拿到新的资源引用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '缓存策略', body_md = '| 文件 | 缓存 | 原因 |
| --- | --- | --- |
| `index.html` | `no-cache` | 它指向最新的 hash 资源 |
| `app.[hash].js` | 一年 + immutable | 内容变则文件名变 |
| 图片/字体 | 长缓存 | 通常带 hash 或很少变 |

`index.html` 被缓存是「发版后用户还看到旧页面」的头号原因。它必须每次回源校验，才能拿到新的资源引用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, NULL, 'Nginx 的静态托管配置',
       'server {
    root /var/www/app;
    index index.html;

    location /assets/ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    location = /index.html {
        add_header Cache-Control "no-cache";
    }

    location / {
        try_files $uri $uri/ /index.html;   # history 路由回退
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = 'Nginx 的静态托管配置', body_md = 'server {
    root /var/www/app;
    index index.html;

    location /assets/ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    location = /index.html {
        add_header Cache-Control "no-cache";
    }

    location / {
        try_files $uri $uri/ /index.html;   # history 路由回退
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '发版还有个隐蔽问题：用户已经打开了旧页面，此时新版本上线，旧页面去请求一个已被删除的 chunk，就会报`Failed to fetch dynamically imported module`。处理办法是监听这个错误并提示「有新版本，请刷新」，或者用 Service Worker 做原子更新。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '发版还有个隐蔽问题：用户已经打开了旧页面，此时新版本上线，旧页面去请求一个已被删除的 chunk，就会报`Failed to fetch dynamically imported module`。处理办法是监听这个错误并提示「有新版本，请刷新」，或者用 Service Worker 做原子更新。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '构建产物要能追溯版本',
       '在页面上（比如控制台或 meta 标签）写入构建时间与 commit id，排查「用户说有问题」时，第一句就能问「你看到的是哪个版本」。没有版本号，所有线上问题都只能靠猜。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '构建产物要能追溯版本', body_md = '在页面上（比如控制台或 meta 标签）写入构建时间与 commit id，排查「用户说有问题」时，第一句就能问「你看到的是哪个版本」。没有版本号，所有线上问题都只能靠猜。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'frontend-web-basics' AND l.slug = 'frontend-deploy') AND sort_order > 5;

