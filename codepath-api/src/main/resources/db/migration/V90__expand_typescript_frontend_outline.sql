-- TypeScript 前端基础 课时大纲补全：8 章 16 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '类型怎么帮你'
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND title = '类型基础';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '类型怎么帮你', 1 FROM course co
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '类型怎么帮你');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND title = '类型怎么帮你' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '对象、数组与函数', 2 FROM course co
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '对象、数组与函数');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND title = '对象、数组与函数' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '收窄与守卫', 3 FROM course co
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '收窄与守卫');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND title = '收窄与守卫' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '与 Vue 配合', 4 FROM course co
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '与 Vue 配合');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND title = '与 Vue 配合' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '泛型与工具类型', 5 FROM course co
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '泛型与工具类型');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND title = '泛型与工具类型' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '对接 API', 6 FROM course co
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '对接 API');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND title = '对接 API' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '工程配置', 7 FROM course co
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '工程配置');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND title = '工程配置' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '自测与面试', 8 FROM course co
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '自测与面试');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND title = '自测与面试' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-why-types', '为什么前端需要类型', 1,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '类型怎么帮你'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-why-types');
UPDATE lesson SET title = '为什么前端需要类型', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '类型怎么帮你')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-why-types';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-primitives-union', '原始类型与联合类型', 2,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '类型怎么帮你'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-primitives-union');
UPDATE lesson SET title = '原始类型与联合类型', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '类型怎么帮你')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-primitives-union';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-objects-arrays', '接口与类型别名', 1,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '对象、数组与函数'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-objects-arrays');
UPDATE lesson SET title = '接口与类型别名', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象、数组与函数')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-objects-arrays';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-functions', '函数类型与回调', 2,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '对象、数组与函数'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-functions');
UPDATE lesson SET title = '函数类型与回调', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象、数组与函数')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-functions';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-narrowing', '控制流收窄', 1,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '收窄与守卫'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-narrowing');
UPDATE lesson SET title = '控制流收窄', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '收窄与守卫')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-narrowing';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-nullish', '空值与可选链', 2,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '收窄与守卫'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-nullish');
UPDATE lesson SET title = '空值与可选链', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '收窄与守卫')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-nullish';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-props-typing', '给组件 Props 写类型', 1,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '与 Vue 配合'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-props-typing');
UPDATE lesson SET title = '给组件 Props 写类型', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '与 Vue 配合')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-props-typing';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-ref-reactive-types', 'ref 与路由的类型', 2,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '与 Vue 配合'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-ref-reactive-types');
UPDATE lesson SET title = 'ref 与路由的类型', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '与 Vue 配合')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-ref-reactive-types';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-generics-basics', '泛型入门', 1,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '泛型与工具类型'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-generics-basics');
UPDATE lesson SET title = '泛型入门', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '泛型与工具类型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-generics-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-utility-types', '常用工具类型', 2,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '泛型与工具类型'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-utility-types');
UPDATE lesson SET title = '常用工具类型', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '泛型与工具类型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-utility-types';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-api-typing', '给接口响应建模', 1,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '对接 API'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-api-typing');
UPDATE lesson SET title = '给接口响应建模', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对接 API')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-api-typing';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-json-boundary', 'JSON 边界校验', 2,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '对接 API'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-json-boundary');
UPDATE lesson SET title = 'JSON 边界校验', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对接 API')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-json-boundary';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'tsconfig-basics', 'tsconfig 关键项', 1,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程配置'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'tsconfig-basics');
UPDATE lesson SET title = 'tsconfig 关键项', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程配置')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'tsconfig-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-vue-tsc', 'vue-tsc 与编辑器', 2,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程配置'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-vue-tsc');
UPDATE lesson SET title = 'vue-tsc 与编辑器', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '工程配置')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-vue-tsc';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-checklist', '自测清单', 1,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自测与面试'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-checklist');
UPDATE lesson SET title = '自测清单', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自测与面试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-checklist';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'ts-interview-qa', '面试常问', 2,
       'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html', '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '自测与面试'
WHERE co.slug = 'typescript-frontend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'ts-interview-qa');
UPDATE lesson SET title = '面试常问', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '自测与面试')
WHERE course_id = (SELECT id FROM course WHERE slug = 'typescript-frontend-basics') AND slug = 'ts-interview-qa';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JavaScript 灵活，也容易在「运行时才发现 undefined」。TypeScript 把一部分错误前移到编辑与编译期：改字段名时调用方立刻报错，接口契约写在类型里而不是口头约定。它不是要消灭所有动态性，而是让边界（组件 props、API 响应、配置）变硬。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JavaScript 灵活，也容易在「运行时才发现 undefined」。TypeScript 把一部分错误前移到编辑与编译期：改字段名时调用方立刻报错，接口契约写在类型里而不是口头约定。它不是要消灭所有动态性，而是让边界（组件 props、API 响应、配置）变硬。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '类型能挡什么',
       '| 问题 | 无类型时 | 有类型时 |
| --- | --- | --- |
| 字段拼错 | 运行才炸 | 编辑器红线 |
| 可选值没判空 | 偶发白屏 | 强制收窄 |
| 枚举写飞 | 静默逻辑错 | 联合类型拒绝 |
| 重构改名 | 靠全局搜 | 编译器列清单 |

类型的成本是「多写一点声明」；收益是「少开几次生产事故会」。校招项目里，能讲清这个取舍比背语法清单更加分。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '类型能挡什么', body_md = '| 问题 | 无类型时 | 有类型时 |
| --- | --- | --- |
| 字段拼错 | 运行才炸 | 编辑器红线 |
| 可选值没判空 | 偶发白屏 | 强制收窄 |
| 枚举写飞 | 静默逻辑错 | 联合类型拒绝 |
| 重构改名 | 靠全局搜 | 编译器列清单 |

类型的成本是「多写一点声明」；收益是「少开几次生产事故会」。校招项目里，能讲清这个取舍比背语法清单更加分。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'typescript', '同一逻辑的对比',
       '// JS：调用方传错要到点击才发现
function label(d) {
  return d.toLowerCase()
}
label(undefined) // 运行时 TypeError

// TS：非法值进不来
type Difficulty = ''BEGINNER'' | ''INTERMEDIATE'' | ''ADVANCED''
function labelTs(d: Difficulty) {
  return d.toLowerCase()
}
// labelTs(''easy'') // 编译错误', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '同一逻辑的对比', body_md = '// JS：调用方传错要到点击才发现
function label(d) {
  return d.toLowerCase()
}
label(undefined) // 运行时 TypeError

// TS：非法值进不来
type Difficulty = ''BEGINNER'' | ''INTERMEDIATE'' | ''ADVANCED''
function labelTs(d: Difficulty) {
  return d.toLowerCase()
}
// labelTs(''easy'') // 编译错误'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '渐进采用：可以先 `allowJs`，给边界文件加类型；不必第一天全量 `strict`。但新代码建议开 `strictNullChecks`，否则 `null` 问题大半还在。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '渐进采用：可以先 `allowJs`，给边界文件加类型；不必第一天全量 `strict`。但新代码建议开 `strictNullChecks`，否则 `null` 问题大半还在。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '类型是文档的一部分',
       '好的类型能让读代码的人少翻一层 README。如果类型全是 `any`，等于没写。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '类型是文档的一部分', body_md = '好的类型能让读代码的人少翻一层 README。如果类型全是 `any`，等于没写。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-why-types') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`string` / `number` / `boolean` / `bigint` / `symbol` 是原始类型。联合类型（union）用 `|` 列出合法取值；字面量联合（`''easy'' | ''hard''`）比宽泛的 `string` 更能表达业务枚举。`unknown` 表示「有值但先别用」，必须收窄；`any` 关闭检查，尽量少用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`string` / `number` / `boolean` / `bigint` / `symbol` 是原始类型。联合类型（union）用 `|` 列出合法取值；字面量联合（`''easy'' | ''hard''`）比宽泛的 `string` 更能表达业务枚举。`unknown` 表示「有值但先别用」，必须收窄；`any` 关闭检查，尽量少用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', '联合与收窄',
       'type Difficulty = ''BEGINNER'' | ''INTERMEDIATE'' | ''ADVANCED''

function label(d: Difficulty) {
  return d.toLowerCase()
}

function parse(input: unknown): Difficulty {
  if (input === ''BEGINNER'' || input === ''INTERMEDIATE'' || input === ''ADVANCED'') {
    return input
  }
  return ''BEGINNER''
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '联合与收窄', body_md = 'type Difficulty = ''BEGINNER'' | ''INTERMEDIATE'' | ''ADVANCED''

function label(d: Difficulty) {
  return d.toLowerCase()
}

function parse(input: unknown): Difficulty {
  if (input === ''BEGINNER'' || input === ''INTERMEDIATE'' || input === ''ADVANCED'') {
    return input
  }
  return ''BEGINNER''
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, 'unknown vs any',
       '| | unknown | any |
| --- | --- | --- |
| 赋值给别人 | 需先收窄 | 随意 |
| 调方法 | 先判断类型 | 随意 |
| 含义 | 暂时未知 | 放弃检查 |

从 JSON / 外部输入进来的值，优先标 `unknown` 再校验。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'unknown vs any', body_md = '| | unknown | any |
| --- | --- | --- |
| 赋值给别人 | 需先收窄 | 随意 |
| 调方法 | 先判断类型 | 随意 |
| 含义 | 暂时未知 | 放弃检查 |

从 JSON / 外部输入进来的值，优先标 `unknown` 再校验。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '`null` 与 `undefined` 在 `strictNullChecks` 下不能赋给普通类型，可选属性写成 `title?: string`（可能是 `undefined`）。需要「明确空」时用 `string | null`，别和可选混用到说不清。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`null` 与 `undefined` 在 `strictNullChecks` 下不能赋给普通类型，可选属性写成 `title?: string`（可能是 `undefined`）。需要「明确空」时用 `string | null`，别和可选混用到说不清。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '能用字面量联合就别用魔法字符串',
       '散落的 `''BEGINNER''` 字符串改名困难。抽成 `type` 或 `as const` 对象，一处改处处提示。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '能用字面量联合就别用魔法字符串', body_md = '散落的 `''BEGINNER''` 字符串改名困难。抽成 `type` 或 `as const` 对象，一处改处处提示。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-primitives-union') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`interface` 与 `type` 都能描述对象形状。接口可声明合并，适合对外库扩展；类型别名更适合联合、元组、映射类型。团队里二选一并保持一致即可，不必教条。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-objects-arrays'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`interface` 与 `type` 都能描述对象形状。接口可声明合并，适合对外库扩展；类型别名更适合联合、元组、映射类型。团队里二选一并保持一致即可，不必教条。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-objects-arrays') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', '描述一道题',
       'interface Problem {
  id: number
  slug: string
  title: string
  difficulty: ''EASY'' | ''MEDIUM'' | ''HARD''
  tags?: string[]
}

type ProblemId = Problem[''id'']
type PublicProblem = Pick<Problem, ''slug'' | ''title'' | ''difficulty''>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-objects-arrays'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '描述一道题', body_md = 'interface Problem {
  id: number
  slug: string
  title: string
  difficulty: ''EASY'' | ''MEDIUM'' | ''HARD''
  tags?: string[]
}

type ProblemId = Problem[''id'']
type PublicProblem = Pick<Problem, ''slug'' | ''title'' | ''difficulty''>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-objects-arrays') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '数组写 `string[]` 或 `Array<string>` 等价。只读数组用 `readonly string[]`，防止 `push` 误改共享数据。元组 `[string, number]` 表达固定长度与位置含义。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-objects-arrays'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '数组写 `string[]` 或 `Array<string>` 等价。只读数组用 `readonly string[]`，防止 `push` 误改共享数据。元组 `[string, number]` 表达固定长度与位置含义。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-objects-arrays') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '先建模再堆字段',
       '接口膨胀到二十个可选字段时，往往该拆成多个类型或用组合，而不是继续加 `?`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-objects-arrays'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先建模再堆字段', body_md = '接口膨胀到二十个可选字段时，往往该拆成多个类型或用组合，而不是继续加 `?`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-objects-arrays') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-objects-arrays') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '给函数参数和返回值写类型，比给中间变量打注解更值钱。回调类型抽成别名，避免在 props 里复制长签名。返回值若可能失败，用联合（`Result | null`）或 Result 对象，不要悄悄返回 `any`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '给函数参数和返回值写类型，比给中间变量打注解更值钱。回调类型抽成别名，避免在 props 里复制长签名。返回值若可能失败，用联合（`Result | null`）或 Result 对象，不要悄悄返回 `any`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-functions') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', '回调与泛型函数',
       'type Mapper<T, R> = (item: T) => R

function mapIds<T extends { id: number }>(rows: T[]): number[] {
  return rows.map((r) => r.id)
}

async function loadProblem(slug: string): Promise<Problem | null> {
  const res = await fetch(`/api/v1/problems/${slug}`)
  if (!res.ok) return null
  return (await res.json()) as Problem
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '回调与泛型函数', body_md = 'type Mapper<T, R> = (item: T) => R

function mapIds<T extends { id: number }>(rows: T[]): number[] {
  return rows.map((r) => r.id)
}

async function loadProblem(slug: string): Promise<Problem | null> {
  const res = await fetch(`/api/v1/problems/${slug}`)
  if (!res.ok) return null
  return (await res.json()) as Problem
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-functions') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '`as` 断言是「我比编译器更懂」——偶尔用于边界，频繁使用说明校验缺失。能 `satisfies` 或收窄就别断言。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`as` 断言是「我比编译器更懂」——偶尔用于边界，频繁使用说明校验缺失。能 `satisfies` 或收窄就别断言。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-functions') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, 'Promise 要写结果类型',
       '`async` 函数省略返回类型时，错误会沿调用链扩散。对对外 API 包装函数显式写出 `Promise<...>`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'Promise 要写结果类型', body_md = '`async` 函数省略返回类型时，错误会沿调用链扩散。对对外 API 包装函数显式写出 `Promise<...>`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-functions') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-functions') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '收窄（narrowing）让联合类型在分支里变成更具体的类型。`typeof`、`in`、等值判断、`instanceof` 都能触发。写好收窄，模板与业务代码里的可选链会少很多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-narrowing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '收窄（narrowing）让联合类型在分支里变成更具体的类型。`typeof`、`in`、等值判断、`instanceof` 都能触发。写好收窄，模板与业务代码里的可选链会少很多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-narrowing') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', '判别联合',
       'type Ok = { ok: true; data: string }
type Err = { ok: false; error: string }
type Result = Ok | Err

function message(r: Result) {
  if (r.ok) return r.data
  return r.error
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-narrowing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '判别联合', body_md = 'type Ok = { ok: true; data: string }
type Err = { ok: false; error: string }
type Result = Ok | Err

function message(r: Result) {
  if (r.ok) return r.data
  return r.error
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-narrowing') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '自定义类型守卫：`function isProblem(x: unknown): x is Problem`。返回 `true` 时，TS 在该分支把 `x` 当成 `Problem`。守卫里要真做字段检查，不要恒返回 true。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-narrowing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '自定义类型守卫：`function isProblem(x: unknown): x is Problem`。返回 `true` 时，TS 在该分支把 `x` 当成 `Problem`。守卫里要真做字段检查，不要恒返回 true。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-narrowing') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '早返回让收窄更清晰',
       '先处理失败/空值再写主路径，比深层嵌套 if-else 更易读，也更利收窄。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-narrowing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '早返回让收窄更清晰', body_md = '先处理失败/空值再写主路径，比深层嵌套 if-else 更易读，也更利收窄。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-narrowing') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-narrowing') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`?.` 可选链在前置为 `null/undefined` 时短路；`??` 空值合并只在 `null/undefined` 时用右侧（`0` 和 `''''` 保留）。别把 `||` 当默认值工具——它会把合法的 `0` 吃掉。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-nullish'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`?.` 可选链在前置为 `null/undefined` 时短路；`??` 空值合并只在 `null/undefined` 时用右侧（`0` 和 `''''` 保留）。别把 `||` 当默认值工具——它会把合法的 `0` 吃掉。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-nullish') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', '?? 与 ||',
       'const page = input.page ?? 1
const title = input.title ?? ''未命名''

// 坏：score 为 0 时被当成缺省
// const score = input.score || 100', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-nullish'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '?? 与 ||', body_md = 'const page = input.page ?? 1
const title = input.title ?? ''未命名''

// 坏：score 为 0 时被当成缺省
// const score = input.score || 100'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-nullish') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '非空断言 `!` 告诉编译器「这里一定有值」。只有刚刚做过检查或框架保证存在时才用；乱用等于把空指针延期到运行时。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-nullish'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '非空断言 `!` 告诉编译器「这里一定有值」。只有刚刚做过检查或框架保证存在时才用；乱用等于把空指针延期到运行时。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-nullish') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, 'UI 层把空状态画出来',
       '类型允许 `null` 时，界面要有对应空态，不要只在类型上「允许空」却假设永远有数据。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-nullish'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'UI 层把空状态画出来', body_md = '类型允许 `null` 时，界面要有对应空态，不要只在类型上「允许空」却假设永远有数据。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-nullish') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-nullish') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '在 `<script setup lang="ts">` 里用 `defineProps<T>()` 描述 props。类型是契约：改字段先改类型，再改所有调用方。事件用 `defineEmits<{ change: [id: number] }>()`（元组语法）声明载荷。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-props-typing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '在 `<script setup lang="ts">` 里用 `defineProps<T>()` 描述 props。类型是契约：改字段先改类型，再改所有调用方。事件用 `defineEmits<{ change: [id: number] }>()`（元组语法）声明载荷。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-props-typing') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'html', 'Vue SFC 中的 props 类型',
       '<script setup lang="ts">
export interface Props {
  title: string
  count?: number
}
const props = withDefaults(defineProps<Props>(), {
  count: 0,
})
const emit = defineEmits<{ select: [id: number] }>()
</script>

<template>
  <button type="button" @click="emit(''select'', props.count)">
    {{ title }}
  </button>
</template>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-props-typing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'html', title = 'Vue SFC 中的 props 类型', body_md = '<script setup lang="ts">
export interface Props {
  title: string
  count?: number
}
const props = withDefaults(defineProps<Props>(), {
  count: 0,
})
const emit = defineEmits<{ select: [id: number] }>()
</script>

<template>
  <button type="button" @click="emit(''select'', props.count)">
    {{ title }}
  </button>
</template>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-props-typing') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '运行时仍可能收到错误 props（尤其来自 JS 调用方）。类型挡开发期；对关键路径可再加运行时校验或默认值。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-props-typing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '运行时仍可能收到错误 props（尤其来自 JS 调用方）。类型挡开发期；对关键路径可再加运行时校验或默认值。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-props-typing') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '导出 Props 接口',
       '把 `Props` 导出，父组件或测试可以 `Partial<Props>` 复用，避免两处手写漂移。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-props-typing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '导出 Props 接口', body_md = '把 `Props` 导出，父组件或测试可以 `Partial<Props>` 复用，避免两处手写漂移。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-props-typing') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-props-typing') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`ref(0)` 可推断为 `Ref<number>`；起始为 `null` 时写 `ref<Problem | null>(null)`。`reactive` 的类型跟对象字面量走；解构用 `toRefs` 保留类型。路由参数默认是 `string | string[]`，要用时自己收窄。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-ref-reactive-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`ref(0)` 可推断为 `Ref<number>`；起始为 `null` 时写 `ref<Problem | null>(null)`。`reactive` 的类型跟对象字面量走；解构用 `toRefs` 保留类型。路由参数默认是 `string | string[]`，要用时自己收窄。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-ref-reactive-types') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', 'ref 与 route.params',
       'import { ref } from ''vue''
import { useRoute } from ''vue-router''

const problem = ref<Problem | null>(null)
const route = useRoute()
const slug = String(route.params.slug || '''')', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-ref-reactive-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = 'ref 与 route.params', body_md = 'import { ref } from ''vue''
import { useRoute } from ''vue-router''

const problem = ref<Problem | null>(null)
const route = useRoute()
const slug = String(route.params.slug || '''')'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-ref-reactive-types') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '为路由加 `RouteRecordRaw` 与命名路由类型可增强补全；中小项目先保证 params 收窄与 props 类型即可。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-ref-reactive-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '为路由加 `RouteRecordRaw` 与命名路由类型可增强补全；中小项目先保证 params 收窄与 props 类型即可。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-ref-reactive-types') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '别给整个组件标 any',
       '一个 `any` 会污染推导链。局部实在推不出时，用更窄的 `unknown` + 守卫。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-ref-reactive-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别给整个组件标 any', body_md = '一个 `any` 会污染推导链。局部实在推不出时，用更窄的 `unknown` + 守卫。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-ref-reactive-types') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-ref-reactive-types') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '泛型把「类型」参数化：同一个函数能处理多种形状，又保持关联。`T extends { id: number }` 约束 T 必须有 id。没有约束的泛型容易写成暗藏的 `any`。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-generics-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '泛型把「类型」参数化：同一个函数能处理多种形状，又保持关联。`T extends { id: number }` 约束 T 必须有 id。没有约束的泛型容易写成暗藏的 `any`。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-generics-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', '列表响应泛型',
       'interface Page<T> {
  items: T[]
  total: number
}

async function getPage<T>(url: string): Promise<Page<T>> {
  const res = await fetch(url)
  return res.json() as Promise<Page<T>>
}

// const data = await getPage<Problem>(''/api/v1/problems'')', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-generics-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '列表响应泛型', body_md = 'interface Page<T> {
  items: T[]
  total: number
}

async function getPage<T>(url: string): Promise<Page<T>> {
  const res = await fetch(url)
  return res.json() as Promise<Page<T>>
}

// const data = await getPage<Problem>(''/api/v1/problems'')'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-generics-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '组件里少见「为泛型而泛型」。优先在工具函数、容器类型、API 客户端上使用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-generics-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '组件里少见「为泛型而泛型」。优先在工具函数、容器类型、API 客户端上使用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-generics-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '先写两个具体例子再抽象',
       '过早泛型会让签名难读。出现第三处复制粘贴再抽泛型通常更准。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-generics-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先写两个具体例子再抽象', body_md = '过早泛型会让签名难读。出现第三处复制粘贴再抽泛型通常更准。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-generics-basics') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-generics-basics') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '标准库提供 `Partial`、`Pick`、`Omit`、`Record`、`Required` 等。用它们从已有模型派生变体，避免复制接口。`Readonly` 适合配置对象，防止运行中被改。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-utility-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '标准库提供 `Partial`、`Pick`、`Omit`、`Record`、`Required` 等。用它们从已有模型派生变体，避免复制接口。`Readonly` 适合配置对象，防止运行中被改。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-utility-types') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', '从 Problem 派生',
       'type ProblemDraft = Partial<Problem> & { title: string }
type ProblemCard = Pick<Problem, ''slug'' | ''title'' | ''difficulty''>
type WithoutId = Omit<Problem, ''id''>
type DiffLabel = Record<Problem[''difficulty''], string>', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-utility-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '从 Problem 派生', body_md = 'type ProblemDraft = Partial<Problem> & { title: string }
type ProblemCard = Pick<Problem, ''slug'' | ''title'' | ''difficulty''>
type WithoutId = Omit<Problem, ''id''>
type DiffLabel = Record<Problem[''difficulty''], string>'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-utility-types') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '速查',
       '| 工具类型 | 作用 |
| --- | --- |
| Partial&lt;T&gt; | 所有字段可选 |
| Required&lt;T&gt; | 所有字段必填 |
| Pick&lt;T,K&gt; | 取子集 |
| Omit&lt;T,K&gt; | 去掉部分字段 |
| Record&lt;K,V&gt; | 键值映射 |

表格里的尖括号在正文用 HTML 实体，避免被当成标签。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-utility-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '速查', body_md = '| 工具类型 | 作用 |
| --- | --- |
| Partial&lt;T&gt; | 所有字段可选 |
| Required&lt;T&gt; | 所有字段必填 |
| Pick&lt;T,K&gt; | 取子集 |
| Omit&lt;T,K&gt; | 去掉部分字段 |
| Record&lt;K,V&gt; | 键值映射 |

表格里的尖括号在正文用 HTML 实体，避免被当成标签。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-utility-types') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '派生而不是平行维护',
       '两份手写接口改一处忘一处是类型债务。能 `Pick/Omit` 就别复制粘贴。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-utility-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '派生而不是平行维护', body_md = '两份手写接口改一处忘一处是类型债务。能 `Pick/Omit` 就别复制粘贴。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-utility-types') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-utility-types') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '前端类型应描述「约定契约」，不是后端随便返回的超集。为每个资源建类型，再为列表/详情/错误体分别建模。运行时仍建议对关键字段做校验（或 zod 等），因为网络另一端不受你编译器约束。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-api-typing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '前端类型应描述「约定契约」，不是后端随便返回的超集。为每个资源建类型，再为列表/详情/错误体分别建模。运行时仍建议对关键字段做校验（或 zod 等），因为网络另一端不受你编译器约束。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-api-typing') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', '统一包裹与错误',
       'interface ApiResponse<T> {
  code: number
  message?: string
  data: T
}

async function apiGet<T>(url: string): Promise<T> {
  const res = await fetch(url)
  const body = (await res.json()) as ApiResponse<T>
  if (!res.ok || body.code !== 0) {
    throw new Error(body.message || ''request failed'')
  }
  return body.data
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-api-typing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '统一包裹与错误', body_md = 'interface ApiResponse<T> {
  code: number
  message?: string
  data: T
}

async function apiGet<T>(url: string): Promise<T> {
  const res = await fetch(url)
  const body = (await res.json()) as ApiResponse<T>
  if (!res.ok || body.code !== 0) {
    throw new Error(body.message || ''request failed'')
  }
  return body.data
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-api-typing') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '错误不要用 `any` 接住再忽略。业务错误与网络错误分开处理，UI 才能给出可操作提示。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-api-typing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '错误不要用 `any` 接住再忽略。业务错误与网络错误分开处理，UI 才能给出可操作提示。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-api-typing') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, 'DTO 与页面模型可分离',
       '接口字段丑陋时，在适配层映射成页面友好模型，别让脏结构渗透到所有组件。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-api-typing'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'DTO 与页面模型可分离', body_md = '接口字段丑陋时，在适配层映射成页面友好模型，别让脏结构渗透到所有组件。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-api-typing') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-api-typing') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`JSON.parse` 的结果是 `any`（严格项目可当作 `unknown`）。边界上写守卫或 schema，通过后再交给业务。这是「类型安全」真正落地的地方——单靠断言不够。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-json-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`JSON.parse` 的结果是 `any`（严格项目可当作 `unknown`）。边界上写守卫或 schema，通过后再交给业务。这是「类型安全」真正落地的地方——单靠断言不够。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-json-boundary') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'typescript', '最小运行时守卫',
       'function isProblem(x: unknown): x is Problem {
  if (!x || typeof x !== ''object'') return false
  const o = x as Record<string, unknown>
  return typeof o.slug === ''string'' && typeof o.title === ''string''
}

const raw: unknown = JSON.parse(text)
if (!isProblem(raw)) throw new Error(''bad problem'')
// 此后 raw 是 Problem', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-json-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'typescript', title = '最小运行时守卫', body_md = 'function isProblem(x: unknown): x is Problem {
  if (!x || typeof x !== ''object'') return false
  const o = x as Record<string, unknown>
  return typeof o.slug === ''string'' && typeof o.title === ''string''
}

const raw: unknown = JSON.parse(text)
if (!isProblem(raw)) throw new Error(''bad problem'')
// 此后 raw 是 Problem'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-json-boundary') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '本地存储同样是边界',
       '`localStorage` 里的字符串也可能被用户或旧版本污染，读出来按 `unknown` 处理再校验。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-json-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '本地存储同样是边界', body_md = '`localStorage` 里的字符串也可能被用户或旧版本污染，读出来按 `unknown` 处理再校验。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-json-boundary') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-json-boundary') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`tsconfig.json` 决定检查严格度与模块解析。前端 Vite 项目常用 `strict: true`、`moduleResolution: bundler`、`jsx` 按框架设置。`skipLibCheck` 可加快检查，但不要用它掩盖自己的类型错误。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'tsconfig-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`tsconfig.json` 决定检查严格度与模块解析。前端 Vite 项目常用 `strict: true`、`moduleResolution: bundler`、`jsx` 按框架设置。`skipLibCheck` 可加快检查，但不要用它掩盖自己的类型错误。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'tsconfig-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'json', '精简示例',
       '{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "strict": true,
    "noUnusedLocals": true,
    "paths": { "@/*": ["src/*"] }
  },
  "include": ["src/**/*.ts", "src/**/*.vue"]
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'tsconfig-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '精简示例', body_md = '{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "strict": true,
    "noUnusedLocals": true,
    "paths": { "@/*": ["src/*"] }
  },
  "include": ["src/**/*.ts", "src/**/*.vue"]
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'tsconfig-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'CI 里跑 `vue-tsc --noEmit`（或 `tsc -b`），避免「本地侥幸通过、合并后类型烂掉」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'tsconfig-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'CI 里跑 `vue-tsc --noEmit`（或 `tsc -b`），避免「本地侥幸通过、合并后类型烂掉」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'tsconfig-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '一次只拧紧一档',
       '老项目开 `strict` 会有大量报错。可先 `strictNullChecks`，清完再开下一档。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'tsconfig-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '一次只拧紧一档', body_md = '老项目开 `strict` 会有大量报错。可先 `strictNullChecks`，清完再开下一档。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'tsconfig-basics') AND sort_order = 4;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'tsconfig-basics') AND sort_order > 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`vue-tsc` 理解 `.vue` 文件，把模板里的类型错误也报出来。VS Code / Cursor 装好 Vue 与 TS 插件后，模板里用错 props 会直接红线——这是日常最高频的反馈环。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-vue-tsc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`vue-tsc` 理解 `.vue` 文件，把模板里的类型错误也报出来。VS Code / Cursor 装好 Vue 与 TS 插件后，模板里用错 props 会直接红线——这是日常最高频的反馈环。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-vue-tsc') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 2, NULL, NULL,
       '遇到「类型很慢」：缩小项目引用、避免巨型联合、少用深度交叉类型。过慢本身也是设计信号。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-vue-tsc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '遇到「类型很慢」：缩小项目引用、避免巨型联合、少用深度交叉类型。过慢本身也是设计信号。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-vue-tsc') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '红线不要留过夜',
       '用 `// @ts-ignore` 堆债会指数增长。临时忽略要写原因与拆除条件。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-vue-tsc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '红线不要留过夜', body_md = '用 `// @ts-ignore` 堆债会指数增长。临时忽略要写原因与拆除条件。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-vue-tsc') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-vue-tsc') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '学完应能：为列表接口建类型、给 Vue 组件写 props/emits、用收窄处理联合、在边界校验 JSON，并在 CI 跑类型检查。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '学完应能：为列表接口建类型、给 Vue 组件写 props/emits、用收窄处理联合、在边界校验 JSON，并在 CI 跑类型检查。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '能力清单',
       '| 能力 | 自测 |
| --- | --- |
| 联合类型 | 能否挡住非法枚举？ |
| 收窄 | 判别联合写得出吗？ |
| Vue props | defineProps&lt;T&gt; 会用吗？ |
| 泛型 | 写得出 Page&lt;T&gt; 吗？ |
| 边界 | JSON.parse 后有守卫吗？ |
| 工程 | CI 是否跑 vue-tsc？ |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '能力清单', body_md = '| 能力 | 自测 |
| --- | --- |
| 联合类型 | 能否挡住非法枚举？ |
| 收窄 | 判别联合写得出吗？ |
| Vue props | defineProps&lt;T&gt; 会用吗？ |
| 泛型 | 写得出 Page&lt;T&gt; 吗？ |
| 边界 | JSON.parse 后有守卫吗？ |
| 工程 | CI 是否跑 vue-tsc？ |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-checklist') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '练手题',
       '把题库列表页的 `any` 全部去掉：Problem、Page、ApiResponse 三类建齐。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '练手题', body_md = '把题库列表页的 `any` 全部去掉：Problem、Page、ApiResponse 三类建齐。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-checklist') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-checklist') AND sort_order > 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '面试常问：`any` vs `unknown`、接口 vs 类型别名、泛型约束、如何给第三方库补类型、为何生产环境仍可能类型躺平（断言、错误建模）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '面试常问：`any` vs `unknown`、接口 vs 类型别名、泛型约束、如何给第三方库补类型、为何生产环境仍可能类型躺平（断言、错误建模）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-interview-qa') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '提纲',
       '| 问题 | 要点 |
| --- | --- |
| any / unknown | 放弃检查 vs 强制收窄 |
| interface / type | 合并 vs 联合/映射更强 |
| never | 穷尽检查、不可能的值 |
| 断言 | 边界谨慎用，勿掩盖错误 |
| 严格空值 | 把空指针前移到编译期 |
', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '提纲', body_md = '| 问题 | 要点 |
| --- | --- |
| any / unknown | 放弃检查 vs 强制收窄 |
| interface / type | 合并 vs 联合/映射更强 |
| never | 穷尽检查、不可能的值 |
| 断言 | 边界谨慎用，勿掩盖错误 |
| 严格空值 | 把空指针前移到编译期 |
'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-interview-qa') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '用项目说话',
       '准备一个「去掉 any 后抓到真实 bug」的故事，比背概念更有说服力。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-interview-qa'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '用项目说话', body_md = '准备一个「去掉 any 后抓到真实 bug」的故事，比背概念更有说服力。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-interview-qa') AND sort_order = 3;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'typescript-frontend-basics' AND l.slug = 'ts-interview-qa') AND sort_order > 3;

