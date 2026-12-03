-- Vue 组件与状态入门 课时大纲补全：8 章 18 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '从组件开始看'
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '组件基础';

UPDATE chapter SET title = '响应式核心'
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '状态与组合';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '从组件开始看', 1 FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '从组件开始看');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '从组件开始看' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '响应式核心', 2 FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '响应式核心');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '响应式核心' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '组件通信', 3 FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '组件通信');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '组件通信' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '组合式 API', 4 FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '组合式 API');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '组合式 API' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '插槽与内置能力', 5 FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '插槽与内置能力');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '插槽与内置能力' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '路由与页面', 6 FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '路由与页面');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '路由与页面' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '工程化入门', 7 FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '工程化入门');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '工程化入门' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '自测与面试', 8 FROM course co
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '自测与面试');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND title = '自测与面试' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-sfc-props', '单文件组件与 Props', 1,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从组件开始看'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-sfc-props');
UPDATE lesson SET title = '单文件组件与 Props', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从组件开始看')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-sfc-props';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-template-basics', '模板语法与条件列表', 2,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从组件开始看'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-template-basics');
UPDATE lesson SET title = '模板语法与条件列表', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从组件开始看')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-template-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-emit-events', '事件向上通知', 3,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从组件开始看'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-emit-events');
UPDATE lesson SET title = '事件向上通知', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从组件开始看')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-emit-events';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-reactivity-basics', '响应式与计算属性', 1,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '响应式核心'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-reactivity-basics');
UPDATE lesson SET title = '响应式与计算属性', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '响应式核心')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-reactivity-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-computed-watch', 'watch 与 watchEffect', 2,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '响应式核心'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-computed-watch');
UPDATE lesson SET title = 'watch 与 watchEffect', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '响应式核心')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-computed-watch';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-reactive-pitfalls', '响应式常见坑', 3,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '响应式核心'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-reactive-pitfalls');
UPDATE lesson SET title = '响应式常见坑', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '响应式核心')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-reactive-pitfalls';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-props-emit-flow', '单向数据流', 1,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组件通信'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-props-emit-flow');
UPDATE lesson SET title = '单向数据流', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '组件通信')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-props-emit-flow';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-provide-inject', 'provide 与 inject', 2,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组件通信'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-provide-inject');
UPDATE lesson SET title = 'provide 与 inject', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '组件通信')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-provide-inject';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-script-setup', 'script setup 写法', 1,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组合式 API'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-script-setup');
UPDATE lesson SET title = 'script setup 写法', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '组合式 API')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-script-setup';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-composables', '抽取 composable', 2,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '组合式 API'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-composables');
UPDATE lesson SET title = '抽取 composable', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '组合式 API')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-composables';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-slots-basics', '默认插槽与具名插槽', 1,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '插槽与内置能力'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-slots-basics');
UPDATE lesson SET title = '默认插槽与具名插槽', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '插槽与内置能力')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-slots-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-teleport-keepalive', 'Teleport 与 KeepAlive', 2,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '插槽与内置能力'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-teleport-keepalive');
UPDATE lesson SET title = 'Teleport 与 KeepAlive', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '插槽与内置能力')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-teleport-keepalive';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-router-basics', 'Vue Router 基础', 1,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '路由与页面'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-router-basics');
UPDATE lesson SET title = 'Vue Router 基础', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '路由与页面')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-router-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-route-guards', '导航守卫与元信息', 2,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '路由与页面'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-route-guards');
UPDATE lesson SET title = '导航守卫与元信息', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '路由与页面')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-route-guards';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-vite-project', 'Vite 创建与目录', 1,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化入门'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-vite-project');
UPDATE lesson SET title = 'Vite 创建与目录', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化入门')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-vite-project';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-style-and-assets', '样式与资源', 2,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化入门'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-style-and-assets');
UPDATE lesson SET title = '样式与资源', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程化入门')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-style-and-assets';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-checklist', '自测清单', 1,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自测与面试'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-checklist');
UPDATE lesson SET title = '自测清单', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自测与面试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-checklist';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'vue-interview-qa', '面试常问', 2,
       'https://vuejs.org/guide/essentials/component-basics.html', '演示内容·基于 Vue 官方文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自测与面试'
WHERE co.slug = 'vue-component-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'vue-interview-qa');
UPDATE lesson SET title = '面试常问', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自测与面试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'vue-component-basics') AND slug = 'vue-interview-qa';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Vue 的基本单位是组件：一块可复用的界面 + 状态 + 行为。单文件组件（SFC）把模板、脚本、样式放在同一个 `.vue` 文件里，构建工具再拆成浏览器能跑的模块。父组件通过 Props 向下传只读数据，子组件用 emit 向上通知事件——这是 Vue 里最稳、也最该先练熟的数据流。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Vue 的基本单位是组件：一块可复用的界面 + 状态 + 行为。单文件组件（SFC）把模板、脚本、样式放在同一个 `.vue` 文件里，构建工具再拆成浏览器能跑的模块。父组件通过 Props 向下传只读数据，子组件用 emit 向上通知事件——这是 Vue 里最稳、也最该先练熟的数据流。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', '最小 SFC',
       '<script setup>
const props = defineProps({
  title: { type: String, required: true },
  count: { type: Number, default: 0 },
})
const emit = defineEmits([''select''])
</script>

<template>
  <button type="button" @click="emit(''select'', props.count)">
    {{ title }} · {{ count }}
  </button>
</template>

<!-- Props 是只读输入；不要在子组件里改 props.title -->', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '最小 SFC', body_md = '<script setup>
const props = defineProps({
  title: { type: String, required: true },
  count: { type: Number, default: 0 },
})
const emit = defineEmits([''select''])
</script>

<template>
  <button type="button" @click="emit(''select'', props.count)">
    {{ title }} · {{ count }}
  </button>
</template>

<!-- Props 是只读输入；不要在子组件里改 props.title -->'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, 'Props 声明要点',
       '| 项 | 建议 | 原因 |
| --- | --- | --- |
| 类型 | 写 `type` | 开发期警告，少踩静默 undefined |
| 必填 | `required: true` | 缺传立刻暴露调用方错误 |
| 默认值 | 对象/数组用工厂函数 | 避免多实例共享同一引用 |
| 校验 | `validator` | 枚举、范围等业务约束 |

默认值若写成 `default: []`，所有组件实例会共享同一个数组引用，一改全改——这是最常见的 Props 坑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'Props 声明要点', body_md = '| 项 | 建议 | 原因 |
| --- | --- | --- |
| 类型 | 写 `type` | 开发期警告，少踩静默 undefined |
| 必填 | `required: true` | 缺传立刻暴露调用方错误 |
| 默认值 | 对象/数组用工厂函数 | 避免多实例共享同一引用 |
| 校验 | `validator` | 枚举、范围等业务约束 |

默认值若写成 `default: []`，所有组件实例会共享同一个数组引用，一改全改——这是最常见的 Props 坑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '模板里用 `{{ title }}` 或 `props.title` 都可以；`script setup` 里必须通过 `props.xxx` 访问，不能直接写未解构的裸名字（除非你显式解构并接受失去响应式的代价）。需要解构又要保持响应式时，用 `toRefs(props)`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '模板里用 `{{ title }}` 或 `props.title` 都可以；`script setup` 里必须通过 `props.xxx` 访问，不能直接写未解构的裸名字（除非你显式解构并接受失去响应式的代价）。需要解构又要保持响应式时，用 `toRefs(props)`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先把边界画清楚',
       '组件边界问题九成出在「子组件偷偷改了父数据」。约定：Props 只读；要改状态就 emit 事件，让持有状态的那一层改。这一条练熟了，再学 provide/inject、Pinia 都不容易乱。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先把边界画清楚', body_md = '组件边界问题九成出在「子组件偷偷改了父数据」。约定：Props 只读；要改状态就 emit 事件，让持有状态的那一层改。这一条练熟了，再学 provide/inject、Pinia 都不容易乱。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-sfc-props') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '模板是声明式的：你描述「界面和状态的关系」，Vue 负责在状态变化时更新 DOM。常用指令：`v-if` / `v-else` 做条件渲染，`v-show` 只切 CSS 显示，`v-for` 遍历列表，`v-bind`（`:attr`）绑属性，`v-on`（`@event`）绑事件。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '模板是声明式的：你描述「界面和状态的关系」，Vue 负责在状态变化时更新 DOM。常用指令：`v-if` / `v-else` 做条件渲染，`v-show` 只切 CSS 显示，`v-for` 遍历列表，`v-bind`（`:attr`）绑属性，`v-on`（`@event`）绑事件。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', '条件与列表',
       '<script setup>
import { ref } from ''vue''
const show = ref(true)
const items = ref([
  { id: 1, name: ''Java'' },
  { id: 2, name: ''Vue'' },
])
</script>

<template>
  <p v-if="show">可见</p>
  <p v-else>隐藏逻辑分支</p>
  <ul>
    <li v-for="it in items" :key="it.id">{{ it.name }}</li>
  </ul>
</template>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '条件与列表', body_md = '<script setup>
import { ref } from ''vue''
const show = ref(true)
const items = ref([
  { id: 1, name: ''Java'' },
  { id: 2, name: ''Vue'' },
])
</script>

<template>
  <p v-if="show">可见</p>
  <p v-else>隐藏逻辑分支</p>
  <ul>
    <li v-for="it in items" :key="it.id">{{ it.name }}</li>
  </ul>
</template>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, 'v-if 与 v-show',
       '| | v-if | v-show |
| --- | --- | --- |
| DOM | 条件为假时不渲染 | 始终在 DOM，用 display 切换 |
| 切换成本 | 高（销毁/重建） | 低 |
| 首次成本 | 低（可能根本不创建） | 高（总要渲染） |
| 适用 | 很少切换、含重逻辑 | 频繁显隐的小块 UI |

`v-for` 的 `:key` 必须稳定且唯一。用 index 当 key，列表插入/删除时状态会错位到错误的那一行。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'v-if 与 v-show', body_md = '| | v-if | v-show |
| --- | --- | --- |
| DOM | 条件为假时不渲染 | 始终在 DOM，用 display 切换 |
| 切换成本 | 高（销毁/重建） | 低 |
| 首次成本 | 低（可能根本不创建） | 高（总要渲染） |
| 适用 | 很少切换、含重逻辑 | 频繁显隐的小块 UI |

`v-for` 的 `:key` 必须稳定且唯一。用 index 当 key，列表插入/删除时状态会错位到错误的那一行。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '事件修饰符能少写样板代码：`@click.stop` 阻止冒泡，`@submit.prevent` 阻止表单默认提交，`@keyup.enter` 只响应回车。表单上优先用 `.prevent`，比在处理函数第一行写 `e.preventDefault()` 更直观。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '事件修饰符能少写样板代码：`@click.stop` 阻止冒泡，`@submit.prevent` 阻止表单默认提交，`@keyup.enter` 只响应回车。表单上优先用 `.prevent`，比在处理函数第一行写 `e.preventDefault()` 更直观。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '列表 key 选业务 id',
       '接口返回的主键、slug、稳定 UUID 都适合当 key。只有静态、不会重排的列表才勉强用 index——一旦涉及动画、局部状态或排序，立刻换成业务 id。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '列表 key 选业务 id', body_md = '接口返回的主键、slug、稳定 UUID 都适合当 key。只有静态、不会重排的列表才勉强用 index——一旦涉及动画、局部状态或排序，立刻换成业务 id。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-template-basics') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '子组件不该直接改父状态，而是「说出发生了什么」。`defineEmits` 声明事件名，模板里 `$emit` / `emit(...)` 触发。父组件用 `@event-name` 监听。事件名建议用过去式或动词短语：`update:modelValue`、`select`、`submit`，避免 `onClick` 这种像原生句柄的名字。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '子组件不该直接改父状态，而是「说出发生了什么」。`defineEmits` 声明事件名，模板里 `$emit` / `emit(...)` 触发。父组件用 `@event-name` 监听。事件名建议用过去式或动词短语：`update:modelValue`、`select`、`submit`，避免 `onClick` 这种像原生句柄的名字。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', '自定义事件 + 校验载荷',
       '<script setup>
const emit = defineEmits({
  select: (id) => typeof id === ''number'' && id > 0,
})
function onPick(id) {
  emit(''select'', id)
}
</script>

<!-- 父组件 -->
<!-- <ChildList @select="openDetail" /> -->', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '自定义事件 + 校验载荷', body_md = '<script setup>
const emit = defineEmits({
  select: (id) => typeof id === ''number'' && id > 0,
})
function onPick(id) {
  emit(''select'', id)
}
</script>

<!-- 父组件 -->
<!-- <ChildList @select="openDetail" /> -->'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`v-model` 是语法糖：子组件声明 `modelValue` prop + `update:modelValue` 事件，父组件写 `v-model="x"` 就等于 `:modelValue="x" @update:modelValue="x = $event"`。Vue 3.4+ 可用 `defineModel()` 进一步缩短样板，但原理没变——仍是 props + emit。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`v-model` 是语法糖：子组件声明 `modelValue` prop + `update:modelValue` 事件，父组件写 `v-model="x"` 就等于 `:modelValue="x" @update:modelValue="x = $event"`。Vue 3.4+ 可用 `defineModel()` 进一步缩短样板，但原理没变——仍是 props + emit。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, 'javascript', 'defineModel 等价写法',
       '// 子组件
const model = defineModel({ type: String, default: '''' })
// 模板：<input v-model="model" />

// 展开后等价于：
// const props = defineProps({ modelValue: String })
// const emit = defineEmits([''update:modelValue''])
// 改 model 会自动 emit(''update:modelValue'', next)', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = 'javascript', title = 'defineModel 等价写法', body_md = '// 子组件
const model = defineModel({ type: String, default: '''' })
// 模板：<input v-model="model" />

// 展开后等价于：
// const props = defineProps({ modelValue: String })
// const emit = defineEmits([''update:modelValue''])
// 改 model 会自动 emit(''update:modelValue'', next)'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '事件载荷保持小而明确',
       '优先传 id、枚举、简单对象，不要把整个组件实例或巨大列表塞进事件。载荷越大，父组件越难测，也越容易形成隐式耦合。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '事件载荷保持小而明确', body_md = '优先传 id、枚举、简单对象，不要把整个组件实例或巨大列表塞进事件。载荷越大，父组件越难测，也越容易形成隐式耦合。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-emit-events') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '响应式是 Vue 的发动机：改了状态，依赖它的界面自动更新。`ref` 包装基本类型与任意值（模板里自动解包，脚本里用 `.value`）；`reactive` 包装对象。`computed` 根据其它状态派生只读（或带 getter/setter）值，带缓存——依赖不变就不重算。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '响应式是 Vue 的发动机：改了状态，依赖它的界面自动更新。`ref` 包装基本类型与任意值（模板里自动解包，脚本里用 `.value`）；`reactive` 包装对象。`computed` 根据其它状态派生只读（或带 getter/setter）值，带缓存——依赖不变就不重算。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', 'ref / reactive / computed',
       'import { ref, reactive, computed } from ''vue''

const count = ref(0)
const user = reactive({ name: ''Ada'', score: 0 })

const label = computed(() => `得分 ${user.score}`)
const doubled = computed({
  get: () => count.value * 2,
  set: (v) => { count.value = Math.floor(v / 2) },
})

count.value++
user.score = 10', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'javascript', title = 'ref / reactive / computed', body_md = 'import { ref, reactive, computed } from ''vue''

const count = ref(0)
const user = reactive({ name: ''Ada'', score: 0 })

const label = computed(() => `得分 ${user.score}`)
const doubled = computed({
  get: () => count.value * 2,
  set: (v) => { count.value = Math.floor(v / 2) },
})

count.value++
user.score = 10'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, 'ref 与 reactive 怎么选',
       '| | ref | reactive |
| --- | --- | --- |
| 基本类型 | 首选 | 不适合 |
| 对象 | 可以 | 可以 |
| 整体替换 | `x.value = next` | 不能直接换根对象 |
| 解构 | 要 `toRefs` | 要 `toRefs` |

团队规范里常见做法：基本类型与「可能整体替换」的值用 `ref`，表单对象用 `reactive` 或 `ref({})` 二选一，但不要混到难以预测。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'ref 与 reactive 怎么选', body_md = '| | ref | reactive |
| --- | --- | --- |
| 基本类型 | 首选 | 不适合 |
| 对象 | 可以 | 可以 |
| 整体替换 | `x.value = next` | 不能直接换根对象 |
| 解构 | 要 `toRefs` | 要 `toRefs` |

团队规范里常见做法：基本类型与「可能整体替换」的值用 `ref`，表单对象用 `reactive` 或 `ref({})` 二选一，但不要混到难以预测。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '模板中 `ref` 会自动解包，所以写 `{{ count }}` 而不是 `{{ count.value }}`。在 `script` 里忘记 `.value` 是新手第一高频 bug：比较的是 Ref 对象本身，永远不等于数字。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '模板中 `ref` 会自动解包，所以写 `{{ count }}` 而不是 `{{ count.value }}`。在 `script` 里忘记 `.value` 是新手第一高频 bug：比较的是 Ref 对象本身，永远不等于数字。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '能 computed 就不要 watch 拼结果',
       '派生展示文案、过滤列表、拼 class，优先 `computed`。`watch` 适合「状态变了要发请求、写本地存储、跟外部系统同步」这类副作用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '能 computed 就不要 watch 拼结果', body_md = '派生展示文案、过滤列表、拼 class，优先 `computed`。`watch` 适合「状态变了要发请求、写本地存储、跟外部系统同步」这类副作用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactivity-basics') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`watch` 显式指定依赖源，回调里拿 (newVal, oldVal)。`watchEffect` 自动收集回调里用到的响应式依赖，立刻执行一次。两者都能返回停止函数；组件卸载时若在 `setup` 里创建，会自动停。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`watch` 显式指定依赖源，回调里拿 (newVal, oldVal)。`watchEffect` 自动收集回调里用到的响应式依赖，立刻执行一次。两者都能返回停止函数；组件卸载时若在 `setup` 里创建，会自动停。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '三种常见写法',
       'import { ref, watch, watchEffect } from ''vue''

const q = ref('''')
const page = ref(1)

// 1) 侦听单个 ref
watch(q, (next, prev) => {
  console.log(''query'', prev, ''->'', next)
})

// 2) 侦听多个源
watch([q, page], () => {
  // 重新拉列表
})

// 3) 自动收集依赖
watchEffect(() => {
  document.title = q.value ? `搜 ${q.value}` : ''题库''
})', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'javascript', title = '三种常见写法', body_md = 'import { ref, watch, watchEffect } from ''vue''

const q = ref('''')
const page = ref(1)

// 1) 侦听单个 ref
watch(q, (next, prev) => {
  console.log(''query'', prev, ''->'', next)
})

// 2) 侦听多个源
watch([q, page], () => {
  // 重新拉列表
})

// 3) 自动收集依赖
watchEffect(() => {
  document.title = q.value ? `搜 ${q.value}` : ''题库''
})'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, 'watch 选项',
       '| 选项 | 作用 |
| --- | --- |
| `immediate` | 立刻以当前值跑一次回调 |
| `deep` | 深侦听对象内部变化 |
| `flush: ''post''` | DOM 更新后再跑（量尺寸时常用） |
| `once` | 只触发一次（Vue 3.4+） |

对 `ref(对象)` 默认侦听的是 `.value` 引用变化；要盯对象字段，传 getter：`watch(() => state.foo, ...)` 或开 `deep`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'watch 选项', body_md = '| 选项 | 作用 |
| --- | --- |
| `immediate` | 立刻以当前值跑一次回调 |
| `deep` | 深侦听对象内部变化 |
| `flush: ''post''` | DOM 更新后再跑（量尺寸时常用） |
| `once` | 只触发一次（Vue 3.4+） |

对 `ref(对象)` 默认侦听的是 `.value` 引用变化；要盯对象字段，传 getter：`watch(() => state.foo, ...)` 或开 `deep`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '异步请求务必处理竞态：后发的请求先返回时，用序号或 AbortController 丢弃过期结果。否则搜索框输入「ab」时，「a」的结果可能覆盖「ab」的结果。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '异步请求务必处理竞态：后发的请求先返回时，用序号或 AbortController 丢弃过期结果。否则搜索框输入「ab」时，「a」的结果可能覆盖「ab」的结果。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '清理副作用',
       '`watch` 回调若启动定时器或订阅，返回一个清理函数，或在下次回调前手动清。组件卸载后仍跑的请求是内存泄漏与报错的温床。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '清理副作用', body_md = '`watch` 回调若启动定时器或订阅，返回一个清理函数，或在下次回调前手动清。组件卸载后仍跑的请求是内存泄漏与报错的温床。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-computed-watch') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '响应式「不更新」十有八九是丢了追踪：解构切断了代理、用普通变量存中间结果、或直接替换了 `reactive` 的根对象。先确认「读」发生在效果函数或渲染过程中，再确认「写」写的是同一个代理。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '响应式「不更新」十有八九是丢了追踪：解构切断了代理、用普通变量存中间结果、或直接替换了 `reactive` 的根对象。先确认「读」发生在效果函数或渲染过程中，再确认「写」写的是同一个代理。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '会丢响应式的写法',
       'import { reactive, toRefs, ref } from ''vue''

const state = reactive({ n: 1 })
// 坏：解构后 n 是普通 number
let { n } = state
n++  // 界面不更新

// 好：保留响应式引用
const { n: nRef } = toRefs(state)
nRef.value++

// 坏：替换 reactive 根
// state = reactive({ n: 2 })
// 好：用 Object.assign 或改用 ref
const box = ref({ n: 1 })
box.value = { n: 2 }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'javascript', title = '会丢响应式的写法', body_md = 'import { reactive, toRefs, ref } from ''vue''

const state = reactive({ n: 1 })
// 坏：解构后 n 是普通 number
let { n } = state
n++  // 界面不更新

// 好：保留响应式引用
const { n: nRef } = toRefs(state)
nRef.value++

// 坏：替换 reactive 根
// state = reactive({ n: 2 })
// 好：用 Object.assign 或改用 ref
const box = ref({ n: 1 })
box.value = { n: 2 }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '排障清单',
       '| 现象 | 先查 |
| --- | --- |
| 改了值界面不动 | 是否忘了 `.value` / 是否解构丢代理 |
| 只更新一次 | watch 是否写错依赖；请求是否被竞态覆盖 |
| 数组变更无感 | 是否用下标赋值老坑（Vue 3 已支持）；是否换了新数组没赋回 |
| 大对象卡顿 | 是否 deep watch 过大；能否拆细状态 |

Vue DevTools 的组件面板能看到当前 props/state，比在模板里盲目加 `console.log` 快。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '排障清单', body_md = '| 现象 | 先查 |
| --- | --- |
| 改了值界面不动 | 是否忘了 `.value` / 是否解构丢代理 |
| 只更新一次 | watch 是否写错依赖；请求是否被竞态覆盖 |
| 数组变更无感 | 是否用下标赋值老坑（Vue 3 已支持）；是否换了新数组没赋回 |
| 大对象卡顿 | 是否 deep watch 过大；能否拆细状态 |

Vue DevTools 的组件面板能看到当前 props/state，比在模板里盲目加 `console.log` 快。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '把「不可序列化」的东西（Map、类实例、带循环引用的对象）硬塞进 `reactive`，有时能跑，但持久化、SSR、时间旅行调试会痛苦。这类对象更适合放进 `shallowRef`，由你显式触发更新。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '把「不可序列化」的东西（Map、类实例、带循环引用的对象）硬塞进 `reactive`，有时能跑，但持久化、SSR、时间旅行调试会痛苦。这类对象更适合放进 `shallowRef`，由你显式触发更新。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先复现再加魔法',
       '遇到不更新，先做一个最小复现：一个 ref、一个按钮、一行模板。能复现就是用法问题；不能复现就往「异步时序 / 组件销毁」上查。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先复现再加魔法', body_md = '遇到不更新，先做一个最小复现：一个 ref、一个按钮、一行模板。能复现就是用法问题；不能复现就往「异步时序 / 组件销毁」上查。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-reactive-pitfalls') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Vue 推荐单向数据流：状态向下，事件向上。跨越多层时，要么层层传 props/emit（繁琐但清晰），要么把状态上提，要么用 provide/inject 或状态库。选型标准不是「哪种时髦」，而是「谁拥有这份状态的写入权」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Vue 推荐单向数据流：状态向下，事件向上。跨越多层时，要么层层传 props/emit（繁琐但清晰），要么把状态上提，要么用 provide/inject 或状态库。选型标准不是「哪种时髦」，而是「谁拥有这份状态的写入权」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', '中间层只做转发',
       '<!-- Parent -->
<FilterBar :query="q" @update:query="q = $event" />

<!-- FilterBar 内部再包 Input -->
<SearchInput :model-value="query" @update:model-value="$emit(''update:query'', $event)" />', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '中间层只做转发', body_md = '<!-- Parent -->
<FilterBar :query="q" @update:query="q = $event" />

<!-- FilterBar 内部再包 Input -->
<SearchInput :model-value="query" @update:model-value="$emit(''update:query'', $event)" />'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '中间组件若只是转发 v-model，可用 `defineModel` 或显式透传。不要在中间层「顺便改一下」再往下传——隐式变换会让调试时对不上输入输出。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '中间组件若只是转发 v-model，可用 `defineModel` 或显式透传。不要在中间层「顺便改一下」再往下传——隐式变换会让调试时对不上输入输出。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '通信手段怎么选',
       '| 场景 | 手段 |
| --- | --- |
| 父子 | props / emit / v-model |
| 隔代但局部 | provide / inject |
| 跨路由、多入口共享 | Pinia（或等价 store） |
| 偶发广播 | 慎用事件总线；优先状态上提 |

事件总线能通，但依赖关系从模板里消失，三个月后没人敢删。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '通信手段怎么选', body_md = '| 场景 | 手段 |
| --- | --- |
| 父子 | props / emit / v-model |
| 隔代但局部 | provide / inject |
| 跨路由、多入口共享 | Pinia（或等价 store） |
| 偶发广播 | 慎用事件总线；优先状态上提 |

事件总线能通，但依赖关系从模板里消失，三个月后没人敢删。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '状态放在「改它的理由所在」那一层',
       '搜索词属于列表页，就放列表页；主题属于整站，就放根布局或 store。放错层会导致无意义的透传或到处读取全局。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '状态放在「改它的理由所在」那一层', body_md = '搜索词属于列表页，就放列表页；主题属于整站，就放根布局或 store。放错层会导致无意义的透传或到处读取全局。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-props-emit-flow') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`provide` / `inject` 让祖先向后代注入依赖，中间组件不必知情。适合主题、当前用户、表单上下文这类「整棵子树都需要」的值。注入的若是响应式对象，后代改字段会影响祖先——权限要约定清楚。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-provide-inject'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`provide` / `inject` 让祖先向后代注入依赖，中间组件不必知情。适合主题、当前用户、表单上下文这类「整棵子树都需要」的值。注入的若是响应式对象，后代改字段会影响祖先——权限要约定清楚。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-provide-inject') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '注入响应式主题',
       '// 祖先
import { provide, ref } from ''vue''
const theme = ref(''light'')
provide(''theme'', theme)

// 任意后代
import { inject } from ''vue''
const theme = inject(''theme'', ref(''light'')) // 第二参是默认值

// 建议用 Symbol 当 key，避免字符串冲突
export const ThemeKey = Symbol(''theme'')
provide(ThemeKey, theme)
inject(ThemeKey)', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-provide-inject'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'javascript', title = '注入响应式主题', body_md = '// 祖先
import { provide, ref } from ''vue''
const theme = ref(''light'')
provide(''theme'', theme)

// 任意后代
import { inject } from ''vue''
const theme = inject(''theme'', ref(''light'')) // 第二参是默认值

// 建议用 Symbol 当 key，避免字符串冲突
export const ThemeKey = Symbol(''theme'')
provide(ThemeKey, theme)
inject(ThemeKey)'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-provide-inject') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '默认值很重要：库组件被单独挂载时不应崩溃。`inject` 找不到 key 又没有默认值会得到 `undefined`，后续解包 `.value` 就会炸。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-provide-inject'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '默认值很重要：库组件被单独挂载时不应崩溃。`inject` 找不到 key 又没有默认值会得到 `undefined`，后续解包 `.value` 就会炸。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-provide-inject') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '不要用它替代明确的 props',
       '两个组件的明确契约仍应用 props。provide/inject 是「跨层的环境」，不是「省事的全局变量」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-provide-inject'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要用它替代明确的 props', body_md = '两个组件的明确契约仍应用 props。provide/inject 是「跨层的环境」，不是「省事的全局变量」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-provide-inject') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-provide-inject') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`<script setup>` 是 Vue 3 单文件组件的推荐写法：顶层绑定自动暴露给模板，组件更短，TypeScript 也更顺。仍可用普通 `<script>` 声明具名导出或跑仅一次的副作用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`<script setup>` 是 Vue 3 单文件组件的推荐写法：顶层绑定自动暴露给模板，组件更短，TypeScript 也更顺。仍可用普通 `<script>` 声明具名导出或跑仅一次的副作用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', 'setup 与普通 script 并存',
       '<script>
export default { name: ''UserCard'' }
</script>

<script setup>
import { ref } from ''vue''
const open = ref(false)
</script>

<template>
  <div v-if="open">...</div>
</template>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = 'setup 与普通 script 并存', body_md = '<script>
export default { name: ''UserCard'' }
</script>

<script setup>
import { ref } from ''vue''
const open = ref(false)
</script>

<template>
  <div v-if="open">...</div>
</template>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '常用编译宏',
       '| 宏 | 作用 |
| --- | --- |
| `defineProps` | 声明 props |
| `defineEmits` | 声明事件 |
| `defineModel` | v-model 简写 |
| `defineExpose` | 向父组件暴露方法/字段 |
| `withDefaults` | 给类型声明式 props 补默认值 |

这些宏只在编译期存在，不必从 `vue` 里 import。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用编译宏', body_md = '| 宏 | 作用 |
| --- | --- |
| `defineProps` | 声明 props |
| `defineEmits` | 声明事件 |
| `defineModel` | v-model 简写 |
| `defineExpose` | 向父组件暴露方法/字段 |
| `withDefaults` | 给类型声明式 props 补默认值 |

这些宏只在编译期存在，不必从 `vue` 里 import。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '`defineExpose` 默认不暴露任何东西——这是好事。父组件用 `ref` 调子方法应是例外（聚焦输入框、重置表单），而不是日常数据通道。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`defineExpose` 默认不暴露任何东西——这是好事。父组件用 `ref` 调子方法应是例外（聚焦输入框、重置表单），而不是日常数据通道。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '一个文件一件事',
       'SFC 超过三四百行，通常该拆子组件或抽 composable。setup 不是把所有逻辑堆进一个文件的许可证。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '一个文件一件事', body_md = 'SFC 超过三四百行，通常该拆子组件或抽 composable。setup 不是把所有逻辑堆进一个文件的许可证。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-script-setup') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'composable 是「带响应式的工具函数」，约定以 `useXxx` 命名。把可复用的状态与副作用挪出去，组件只保留编排。和混入（mixin）不同，依赖关系一目了然，也没有隐式合并冲突。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-composables'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'composable 是「带响应式的工具函数」，约定以 `useXxx` 命名。把可复用的状态与副作用挪出去，组件只保留编排。和混入（mixin）不同，依赖关系一目了然，也没有隐式合并冲突。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-composables') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', 'useToggle 示例',
       'import { ref } from ''vue''

export function useToggle(initial = false) {
  const on = ref(initial)
  function toggle() { on.value = !on.value }
  function open() { on.value = true }
  function close() { on.value = false }
  return { on, toggle, open, close }
}

// 组件内
// const { on, toggle } = useToggle()', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-composables'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'javascript', title = 'useToggle 示例', body_md = 'import { ref } from ''vue''

export function useToggle(initial = false) {
  const on = ref(initial)
  function toggle() { on.value = !on.value }
  function open() { on.value = true }
  function close() { on.value = false }
  return { on, toggle, open, close }
}

// 组件内
// const { on, toggle } = useToggle()'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-composables') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'composable 内部创建的 `watch` / 生命周期钩子，会绑定到调用它的组件实例。因此只能在 `setup` 同步调用链里使用，不要塞进异步回调再调用 `useXxx()`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-composables'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'composable 内部创建的 `watch` / 生命周期钩子，会绑定到调用它的组件实例。因此只能在 `setup` 同步调用链里使用，不要塞进异步回调再调用 `useXxx()`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-composables') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '返回值保持稳定结构',
       '始终返回同一形状的对象或元组，方便解构。不要有时返回 ref、有时返回裸值，调用方会疯。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-composables'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '返回值保持稳定结构', body_md = '始终返回同一形状的对象或元组，方便解构。不要有时返回 ref、有时返回裸值，调用方会疯。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-composables') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-composables') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '插槽让父组件把一块模板「填进」子组件预留的坑位。默认插槽写在子组件的 `<slot>`；具名插槽用 `<slot name="footer">`，父侧用 `<template #footer>`。作用域插槽还能把子组件的数据回传给父模板。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-slots-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '插槽让父组件把一块模板「填进」子组件预留的坑位。默认插槽写在子组件的 `<slot>`；具名插槽用 `<slot name="footer">`，父侧用 `<template #footer>`。作用域插槽还能把子组件的数据回传给父模板。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-slots-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', '卡片插槽',
       '<!-- Card.vue -->
<article class="card">
  <header><slot name="title">标题</slot></header>
  <div class="body"><slot /></div>
  <footer><slot name="footer" /></footer>
</article>

<!-- 父组件 -->
<Card>
  <template #title>本周计划</template>
  <p>完成两道题</p>
  <template #footer>
    <button type="button">开始</button>
  </template>
</Card>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-slots-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '卡片插槽', body_md = '<!-- Card.vue -->
<article class="card">
  <header><slot name="title">标题</slot></header>
  <div class="body"><slot /></div>
  <footer><slot name="footer" /></footer>
</article>

<!-- 父组件 -->
<Card>
  <template #title>本周计划</template>
  <p>完成两道题</p>
  <template #footer>
    <button type="button">开始</button>
  </template>
</Card>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-slots-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'html', '作用域插槽',
       '<!-- List.vue -->
<ul>
  <li v-for="row in rows" :key="row.id">
    <slot name="row" :row="row" :index="row.id" />
  </li>
</ul>

<!-- 父：拿到 row 自己决定怎么渲染 -->
<List :rows="rows">
  <template #row="{ row }">
    <strong>{{ row.title }}</strong>
  </template>
</List>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-slots-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '作用域插槽', body_md = '<!-- List.vue -->
<ul>
  <li v-for="row in rows" :key="row.id">
    <slot name="row" :row="row" :index="row.id" />
  </li>
</ul>

<!-- 父：拿到 row 自己决定怎么渲染 -->
<List :rows="rows">
  <template #row="{ row }">
    <strong>{{ row.title }}</strong>
  </template>
</List>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-slots-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '插槽默认内容当文档',
       '给 `<slot>` 写上合理的默认内容，既是降级 UI，也是给使用者的示例。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-slots-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '插槽默认内容当文档', body_md = '给 `<slot>` 写上合理的默认内容，既是降级 UI，也是给使用者的示例。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-slots-basics') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-slots-basics') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`Teleport` 把组件 DOM 挂到别处（常见是 `body`），解决弹层被 `overflow: hidden` 裁切的问题。`KeepAlive` 缓存动态组件实例，切走不销毁，再回来保留状态——适合 tab、多步骤表单，但要控制缓存数量与内存。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-teleport-keepalive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`Teleport` 把组件 DOM 挂到别处（常见是 `body`），解决弹层被 `overflow: hidden` 裁切的问题。`KeepAlive` 缓存动态组件实例，切走不销毁，再回来保留状态——适合 tab、多步骤表单，但要控制缓存数量与内存。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-teleport-keepalive') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', '模态框传送到 body',
       '<Teleport to="body">
  <div v-if="open" class="modal" role="dialog">...</div>
</Teleport>

<KeepAlive :max="5">
  <component :is="current" />
</KeepAlive>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-teleport-keepalive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = '模态框传送到 body', body_md = '<Teleport to="body">
  <div v-if="open" class="modal" role="dialog">...</div>
</Teleport>

<KeepAlive :max="5">
  <component :is="current" />
</KeepAlive>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-teleport-keepalive') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '被 `KeepAlive` 缓存的组件会多两个钩子：`onActivated` / `onDeactivated`。把「每次可见都要刷新」的逻辑放进 `onActivated`，不要只写在 `onMounted`——第二次进入不会再次挂载。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-teleport-keepalive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '被 `KeepAlive` 缓存的组件会多两个钩子：`onActivated` / `onDeactivated`。把「每次可见都要刷新」的逻辑放进 `onActivated`，不要只写在 `onMounted`——第二次进入不会再次挂载。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-teleport-keepalive') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '弹层记得补无障碍',
       'Teleport 出去的对话框要有 `role`、焦点陷阱与 Esc 关闭，否则键盘与读屏用户会卡在背景页。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-teleport-keepalive'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '弹层记得补无障碍', body_md = 'Teleport 出去的对话框要有 `role`、焦点陷阱与 Esc 关闭，否则键盘与读屏用户会卡在背景页。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-teleport-keepalive') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-teleport-keepalive') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '前端路由把 URL 映射到组件，不靠整页刷新。Vue Router 支持历史模式与 hash 模式；历史模式需要服务端把未知路径回退到 `index.html`。路由表集中管理页面入口，比到处 `if (path)` 清晰。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-router-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '前端路由把 URL 映射到组件，不靠整页刷新。Vue Router 支持历史模式与 hash 模式；历史模式需要服务端把未知路径回退到 `index.html`。路由表集中管理页面入口，比到处 `if (path)` 清晰。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-router-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '最小路由表',
       'import { createRouter, createWebHistory } from ''vue-router''

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: ''/'', component: () => import(''./Home.vue'') },
    { path: ''/problems/:slug'', component: () => import(''./Problem.vue''), props: true },
  ],
})

export default router', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-router-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'javascript', title = '最小路由表', body_md = 'import { createRouter, createWebHistory } from ''vue-router''

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: ''/'', component: () => import(''./Home.vue'') },
    { path: ''/problems/:slug'', component: () => import(''./Problem.vue''), props: true },
  ],
})

export default router'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-router-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`props: true` 把路由参数当成组件 props 传入，组件更易测。懒加载用动态 `import()`，首包更小；注意加载态与错误边界。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-router-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`props: true` 把路由参数当成组件 props 传入，组件更易测。懒加载用动态 `import()`，首包更小；注意加载态与错误边界。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-router-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '命名路由少写死路径',
       '`router.push({ name: ''problem'', params: { slug } })` 比拼字符串路径更抗重构。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-router-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '命名路由少写死路径', body_md = '`router.push({ name: ''problem'', params: { slug } })` 比拼字符串路径更抗重构。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-router-basics') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-router-basics') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '守卫在导航确认前后插入逻辑：登录校验、未保存提示、埋点。`meta` 字段可挂 `requiresAuth`、标题等，守卫里统一读取。异步守卫记得调用 `next` 或返回明确结果，否则导航会挂起。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-route-guards'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '守卫在导航确认前后插入逻辑：登录校验、未保存提示、埋点。`meta` 字段可挂 `requiresAuth`、标题等，守卫里统一读取。异步守卫记得调用 `next` 或返回明确结果，否则导航会挂起。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-route-guards') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '全局前置守卫',
       'router.beforeEach((to) => {
  if (to.meta.requiresAuth && !isLogin()) {
    return { path: ''/login'', query: { redirect: to.fullPath } }
  }
})

// 路由表
// { path: ''/account'', meta: { requiresAuth: true }, component: Account }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-route-guards'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'javascript', title = '全局前置守卫', body_md = 'router.beforeEach((to) => {
  if (to.meta.requiresAuth && !isLogin()) {
    return { path: ''/login'', query: { redirect: to.fullPath } }
  }
})

// 路由表
// { path: ''/account'', meta: { requiresAuth: true }, component: Account }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-route-guards') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '组件内守卫 `onBeforeRouteLeave` 适合「表单脏了就确认」。不要在守卫里做超长请求；慢逻辑放页面内并给取消按钮。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-route-guards'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '组件内守卫 `onBeforeRouteLeave` 适合「表单脏了就确认」。不要在守卫里做超长请求；慢逻辑放页面内并给取消按钮。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-route-guards') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, 'redirect 防开放重定向',
       '登录后跳回 `redirect` 时校验必须是站内相对路径，拒绝 `//evil.com` 这类协议相对 URL。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-route-guards'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'redirect 防开放重定向', body_md = '登录后跳回 `redirect` 时校验必须是站内相对路径，拒绝 `//evil.com` 这类协议相对 URL。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-route-guards') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-route-guards') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '官方推荐用 Vite 创建 Vue 项目：开发时按需编译，冷启动快。常见目录：`src/views` 页面、`src/components` 复用组件、`src/composables` 逻辑复用、`src/router`、`src/stores`。别把所有东西平铺在 `components` 里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-vite-project'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '官方推荐用 Vite 创建 Vue 项目：开发时按需编译，冷启动快。常见目录：`src/views` 页面、`src/components` 复用组件、`src/composables` 逻辑复用、`src/router`、`src/stores`。别把所有东西平铺在 `components` 里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-vite-project') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', 'vite.config 片段',
       'import { defineConfig } from ''vite''
import vue from ''@vitejs/plugin-vue''
import path from ''node:path''

export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: { ''@'': path.resolve(__dirname, ''src'') },
  },
  server: { port: 5173, proxy: { ''/api'': ''http://localhost:8080'' } },
})', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-vite-project'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'javascript', title = 'vite.config 片段', body_md = 'import { defineConfig } from ''vite''
import vue from ''@vitejs/plugin-vue''
import path from ''node:path''

export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: { ''@'': path.resolve(__dirname, ''src'') },
  },
  server: { port: 5173, proxy: { ''/api'': ''http://localhost:8080'' } },
})'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-vite-project') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '环境变量以 `VITE_` 前缀暴露给前端；不要把密钥写进可被打包的变量。接口基址、特性开关可以进 env；数据库密码永远不行。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-vite-project'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '环境变量以 `VITE_` 前缀暴露给前端；不要把密钥写进可被打包的变量。接口基址、特性开关可以进 env；数据库密码永远不行。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-vite-project') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '代理只服务本地开发',
       '生产环境由网关或同域反代处理 `/api`，不要假设浏览器还能读到 Vite 的 `server.proxy`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-vite-project'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '代理只服务本地开发', body_md = '生产环境由网关或同域反代处理 `/api`，不要假设浏览器还能读到 Vite 的 `server.proxy`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-vite-project') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-vite-project') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'SFC 里 `<style scoped>` 给选择器加唯一属性，降低样式泄漏。改子组件根元素可用 `:deep()`；全局样式放单独入口 CSS。静态资源放 `public/`（按原样拷贝）或 `src/assets/`（经构建处理）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-style-and-assets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'SFC 里 `<style scoped>` 给选择器加唯一属性，降低样式泄漏。改子组件根元素可用 `:deep()`；全局样式放单独入口 CSS。静态资源放 `public/`（按原样拷贝）或 `src/assets/`（经构建处理）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-style-and-assets') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', 'scoped 与 deep',
       '<style scoped>
.card { padding: 12px; }
.card :deep(a) { color: var(--brand); }
</style>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-style-and-assets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = 'scoped 与 deep', body_md = '<style scoped>
.card { padding: 12px; }
.card :deep(a) { color: var(--brand); }
</style>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-style-and-assets') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '主题色、字号用 CSS 变量集中管理，组件内少写死色值。这样深色模式与品牌换肤只改一层变量。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-style-and-assets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '主题色、字号用 CSS 变量集中管理，组件内少写死色值。这样深色模式与品牌换肤只改一层变量。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-style-and-assets') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '图片给宽高或 aspect-ratio',
       '避免布局抖动；大图用合适分辨率，列表缩略图不要塞原图。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-style-and-assets'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '图片给宽高或 aspect-ratio', body_md = '避免布局抖动；大图用合适分辨率，列表缩略图不要塞原图。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-style-and-assets') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-style-and-assets') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '学完本课，不看笔记应能独立完成：拆一个列表+详情、用 v-model 做筛选、抽一个 composable、配一条需登录的路由。下列清单用于查漏，不会的回去对应章节补。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '学完本课，不看笔记应能独立完成：拆一个列表+详情、用 v-model 做筛选、抽一个 composable、配一条需登录的路由。下列清单用于查漏，不会的回去对应章节补。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '能力清单',
       '| 能力 | 自测问题 |
| --- | --- |
| Props/Emit | 能否不改 props 完成父子同步？ |
| 响应式 | ref 与 reactive 各适合什么？ |
| computed/watch | 派生用哪个？副作用用哪个？ |
| 插槽 | 具名与作用域插槽区别？ |
| 路由 | 懒加载怎么写？守卫里如何跳登录？ |
| 工程 | Vite 别名与 env 前缀规则？ |

答不上来的条目，对着章节做一道小练习再往下。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '能力清单', body_md = '| 能力 | 自测问题 |
| --- | --- |
| Props/Emit | 能否不改 props 完成父子同步？ |
| 响应式 | ref 与 reactive 各适合什么？ |
| computed/watch | 派生用哪个？副作用用哪个？ |
| 插槽 | 具名与作用域插槽区别？ |
| 路由 | 懒加载怎么写？守卫里如何跳登录？ |
| 工程 | Vite 别名与 env 前缀规则？ |

答不上来的条目，对着章节做一道小练习再往下。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-checklist') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '练习建议：把「计数器」扩成「可筛选的题目列表」，状态放页面，筛选条做成子组件，详情路由带 slug。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '练习建议：把「计数器」扩成「可筛选的题目列表」，状态放页面，筛选条做成子组件，详情路由带 slug。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-checklist') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '用真实小项目收口',
       '文档例子都会，不等于会排错。自己从零搭一页，比再看一遍教程有效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用真实小项目收口', body_md = '文档例子都会，不等于会排错。自己从零搭一页，比再看一遍教程有效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-checklist') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-checklist') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '面试官常从「原理 + 实践取舍」两边问。答响应式时能说到依赖收集与触发更新即可，不必背源码行号；答组件通信时要能说明为什么优先单向数据流。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '面试官常从「原理 + 实践取舍」两边问。答响应式时能说到依赖收集与触发更新即可，不必背源码行号；答组件通信时要能说明为什么优先单向数据流。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '高频问答提纲',
       '| 问题 | 回答要点 |
| --- | --- |
| ref vs reactive | 基本类型与可整体替换用 ref；注意解构 |
| computed vs watch | 派生缓存 vs 副作用 |
| key 的作用 | 复用/重排身份；勿滥用 index |
| v-if vs v-show | 销毁重建 vs CSS 显隐 |
| 为何不用事件总线 | 依赖隐式，难维护 |
| KeepAlive | 缓存实例；activated 钩子 |

追问常落在「你在项目里怎么踩坑再修好」——准备一个真实例子。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '高频问答提纲', body_md = '| 问题 | 回答要点 |
| --- | --- |
| ref vs reactive | 基本类型与可整体替换用 ref；注意解构 |
| computed vs watch | 派生缓存 vs 副作用 |
| key 的作用 | 复用/重排身份；勿滥用 index |
| v-if vs v-show | 销毁重建 vs CSS 显隐 |
| 为何不用事件总线 | 依赖隐式，难维护 |
| KeepAlive | 缓存实例；activated 钩子 |

追问常落在「你在项目里怎么踩坑再修好」——准备一个真实例子。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-interview-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '项目经历里谈 Vue，请落到可验证事实：包体积优化了多少、首屏指标、如何拆路由与组件边界。空泛的「熟练使用 Vue3」没有区分度。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '项目经历里谈 Vue，请落到可验证事实：包体积优化了多少、首屏指标、如何拆路由与组件边界。空泛的「熟练使用 Vue3」没有区分度。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-interview-qa') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '别背版本号清单',
       '记清你用过的特性（script setup、defineModel、Pinia）和取舍原因，比背「Vue 3.x 有哪些 API」更有用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别背版本号清单', body_md = '记清你用过的特性（script setup、defineModel、Pinia）和取舍原因，比背「Vue 3.x 有哪些 API」更有用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-interview-qa') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'vue-component-basics' AND l.slug = 'vue-interview-qa') AND sort_order > 4;

