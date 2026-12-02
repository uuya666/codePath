-- JavaScript 语言核心 教程大纲补全：8 章 31 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '语言基础'
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '类型与作用域';

UPDATE chapter SET title = '函数与作用域'
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '函数与对象';

UPDATE chapter SET title = '异步编程'
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '异步与模块';

-- —— 2. 章节：补齐 8 章并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '语言基础', 1 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '语言基础');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '语言基础' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '函数与作用域', 2 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '函数与作用域');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '函数与作用域' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '对象与原型', 3 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '对象与原型');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '对象与原型' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数组与迭代', 4 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数组与迭代');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '数组与迭代' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '字符串与正则', 5 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '字符串与正则');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '字符串与正则' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '异步编程', 6 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '异步编程');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '异步编程' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '模块与运行时', 7 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '模块与运行时');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '模块与运行时' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '浏览器与接口', 8 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '浏览器与接口');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND title = '浏览器与接口' AND sort_order <> 8;

-- —— 3. 课时 ——
-- 语言基础 / 语法、语句与严格模式
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-syntax-basics', '语法、语句与严格模式', 1,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '语言基础'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-syntax-basics');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-syntax-basics'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'));

-- 语言基础 / 类型、转换与相等
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-types-equality', '类型、转换与相等', 2,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '语言基础'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-types-equality');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-types-equality'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'));

-- 语言基础 / var、let、const 与暂时性死区
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-var-let-const', 'var、let、const 与暂时性死区', 3,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '语言基础'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-var-let-const');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-var-let-const'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'));

-- 语言基础 / 运算符、比较与隐式转换
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-operators-compare', '运算符、比较与隐式转换', 4,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '语言基础'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-operators-compare');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-operators-compare'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'));

-- 语言基础 / 条件、循环与提前返回
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-control-flow', '条件、循环与提前返回', 5,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '语言基础'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-control-flow');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'), sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-control-flow'
  AND (sort_order <> 5 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '语言基础'));

-- 函数与作用域 / 函数声明、表达式与参数
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-functions', '函数声明、表达式与参数', 1,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与作用域'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-functions');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '函数与作用域'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-functions'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '函数与作用域'));

-- 函数与作用域 / 作用域、提升与闭包
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-scope-closure', '作用域、提升与闭包', 2,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与作用域'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-scope-closure');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '函数与作用域'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-scope-closure'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '函数与作用域'));

-- 函数与作用域 / this 与四种绑定
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-this-binding', 'this 与四种绑定', 3,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与作用域'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-this-binding');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '函数与作用域'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-this-binding'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '函数与作用域'));

-- 函数与作用域 / 箭头函数、高阶函数与柯里化
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-arrow-hof', '箭头函数、高阶函数与柯里化', 4,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与作用域'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-arrow-hof');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '函数与作用域'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-arrow-hof'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '函数与作用域'));

-- 对象与原型 / 对象字面量、属性与解构
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-object-basics', '对象字面量、属性与解构', 1,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '对象与原型'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-object-basics');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-object-basics'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'));

-- 对象与原型 / 数组与对象的常用方法
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-array-object', '数组与对象的常用方法', 2,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '对象与原型'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-array-object');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-array-object'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'));

-- 对象与原型 / 原型链与继承
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-prototype-chain', '原型链与继承', 3,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '对象与原型'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-prototype-chain');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-prototype-chain'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'));

-- 对象与原型 / class、字段与私有成员
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-class-fields', 'class、字段与私有成员', 4,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '对象与原型'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-class-fields');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-class-fields'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'));

-- 对象与原型 / Map、Set 与 Weak 系列
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-map-set', 'Map、Set 与 Weak 系列', 5,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '对象与原型'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-map-set');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'), sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-map-set'
  AND (sort_order <> 5 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '对象与原型'));

-- 数组与迭代 / 数组方法：map、filter、reduce 与排序
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-array-methods', '数组方法：map、filter、reduce 与排序', 1,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数组与迭代'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-array-methods');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数组与迭代'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-array-methods'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数组与迭代'));

-- 数组与迭代 / 迭代器与生成器
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-iterator-generator', '迭代器与生成器', 2,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数组与迭代'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-iterator-generator');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数组与迭代'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-iterator-generator'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数组与迭代'));

-- 数组与迭代 / 浅拷贝、深拷贝与 structuredClone
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-copy-deep', '浅拷贝、深拷贝与 structuredClone', 3,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数组与迭代'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-copy-deep');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数组与迭代'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-copy-deep'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数组与迭代'));

-- 数组与迭代 / JSON、序列化与日期处理
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-json-date', 'JSON、序列化与日期处理', 4,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数组与迭代'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-json-date');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数组与迭代'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-json-date'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数组与迭代'));

-- 字符串与正则 / 字符串方法与 Unicode
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-string-methods', '字符串方法与 Unicode', 1,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '字符串与正则'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-string-methods');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '字符串与正则'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-string-methods'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '字符串与正则'));

-- 字符串与正则 / 正则表达式：分组与命名捕获
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-regexp', '正则表达式：分组与命名捕获', 2,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '字符串与正则'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-regexp');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '字符串与正则'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-regexp'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '字符串与正则'));

-- 字符串与正则 / 模板字符串与标签模板
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-template-tag', '模板字符串与标签模板', 3,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '字符串与正则'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-template-tag');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '字符串与正则'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-template-tag'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '字符串与正则'));

-- 异步编程 / 回调、错误优先与回调地狱
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-callback-error', '回调、错误优先与回调地狱', 1,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步编程'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-callback-error');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步编程'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-callback-error'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步编程'));

-- 异步编程 / 回调、Promise 与 async/await
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-promise-async', '回调、Promise 与 async/await', 2,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步编程'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-promise-async');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步编程'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-promise-async'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步编程'));

-- 异步编程 / 微任务、宏任务与执行顺序
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-microtask-order', '微任务、宏任务与执行顺序', 3,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步编程'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-microtask-order');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步编程'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-microtask-order'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步编程'));

-- 异步编程 / 并发控制、超时与取消
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-concurrency-limit', '并发控制、超时与取消', 4,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步编程'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-concurrency-limit');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步编程'), sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-concurrency-limit'
  AND (sort_order <> 4 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步编程'));

-- 模块与运行时 / ESM 与事件循环
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-event-loop', 'ESM 与事件循环', 1,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模块与运行时'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-event-loop');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '模块与运行时'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-event-loop'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '模块与运行时'));

-- 模块与运行时 / 错误类型、捕获与全局兜底
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-error-handling', '错误类型、捕获与全局兜底', 2,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模块与运行时'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-error-handling');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '模块与运行时'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-error-handling'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '模块与运行时'));

-- 模块与运行时 / 模块解析、循环依赖与打包
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-module-resolution', '模块解析、循环依赖与打包', 3,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '模块与运行时'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-module-resolution');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '模块与运行时'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-module-resolution'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '模块与运行时'));

-- 浏览器与接口 / DOM 操作与事件委托
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-dom-events', 'DOM 操作与事件委托', 1,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '浏览器与接口'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-dom-events');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '浏览器与接口'), sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-dom-events'
  AND (sort_order <> 1 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '浏览器与接口'));

-- 浏览器与接口 / fetch、超时与接口封装
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-fetch-http', 'fetch、超时与接口封装', 2,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '浏览器与接口'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-fetch-http');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '浏览器与接口'), sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-fetch-http'
  AND (sort_order <> 2 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '浏览器与接口'));

-- 浏览器与接口 / XSS、CSRF 与前端安全边界
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-security-xss', 'XSS、CSRF 与前端安全边界', 3,
       'https://www.runoob.com/js/js-tutorial.html',
       '演示内容·基于公开教程目录重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '浏览器与接口'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-security-xss');
UPDATE lesson SET chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '浏览器与接口'), sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'javascript-core') AND slug = 'js-security-xss'
  AND (sort_order <> 3 OR chapter_id <> (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '浏览器与接口'));

-- —— 4. 内容块 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JS 的语句以分号分隔但可省略，靠自动分号插入（ASI）补全；省略带来的坑集中在「行首是 ( [ ` + - /」时，上一行会被当成表达式延续。团队里统一「写分号 + 行首不用裸括号」，比争论 ASI 规则更省事。严格模式（"use strict" 或 ES 模块默认严格）禁掉隐式全局变量、静默失败的赋值与八进制字面量，现代代码没有理由不开。', NULL
FROM lesson l WHERE l.slug = 'js-syntax-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '严格模式拦下的三类错误',
       '"use strict"

// 1. 未声明就赋值：报 ReferenceError，而不是偷偷挂到 window
// total = 1

// 2. 给只读属性赋值：报 TypeError，而不是静默失败
// Object.freeze(obj).name = "x"

// 3. 删除变量或函数：报 SyntaxError
// delete x

// 反例：非严格模式下这三件事都不会报错，bug 会飘到很远的地方才炸
const total = 1
console.log(total)
', NULL
FROM lesson l WHERE l.slug = 'js-syntax-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别在函数里写 "use strict"',
       '把 "use strict" 写在函数体里只对那个函数生效，很容易漏。整个文件放第一行，或者直接用 ES 模块（模块天然严格）。旧脚本用 IIFE 包一层时，指令要贴在函数体第一行，注释可以写在它前面，代码不行。', NULL
FROM lesson l WHERE l.slug = 'js-syntax-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'var 是函数作用域且会提升为 undefined，let/const 是块级作用域，声明前访问直接抛 ReferenceError——这段「声明前不可用」的区间叫暂时性死区（TDZ）。提升本身没有消失，只是 let/const 被提升后处于未初始化状态。const 约束的是绑定不可重新赋值，不是值不可变：对象和数组内部照样能改。', NULL
FROM lesson l WHERE l.slug = 'js-var-let-const'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '作用域与 TDZ',
       'console.log(a)      // undefined，var 提升了
// console.log(b)   // ReferenceError，TDZ

var a = 1
let b = 2

if (true) {
  let b = 3         // 块级，不影响外层
  var c = 4         // 函数级，漏到外面
}
console.log(b, c)   // 2 4

const conf = { retry: 3 }
conf.retry = 5      // 允许
// conf = {}        // TypeError
', NULL
FROM lesson l WHERE l.slug = 'js-var-let-const'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '循环里的闭包变量',
       'for (var i...) 里注册的回调共享同一个 i，全部打印最终值；换 let 后每次迭代生成新的绑定。这个差异不是「let 更好」这么简单，而是 var 没有块级作用域导致的捕获对象不同。需要兼容老环境时，用 IIFE 把 i 传进去。', NULL
FROM lesson l WHERE l.slug = 'js-var-let-const'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '== 会先做类型转换再比较，=== 不做转换。规则细节不用背，记住结论：除了「与 null/undefined 比较」这一种场景，一律用 ===。+ 既做加法又做拼接，只要有一侧是字符串就转成字符串；-, *, / 只会做数值运算，会把字符串转数字。', NULL
FROM lesson l WHERE l.slug = 'js-operators-compare'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '几个必须知道的比较结果',
       ''''' == 0            // true，空串转成 0
''0'' == false       // true
null == undefined  // true，唯一推荐用 == 的场景
null == 0          // false
NaN === NaN        // false，判 NaN 用 Number.isNaN

1 + ''2''            // ''12''
1 - ''2''            // -1
[] + {}            // ''[object Object]''

// 安全的空值判断
const v = 0
if (v ?? ''default'') { /* 0 保留 */ }
', NULL
FROM lesson l WHERE l.slug = 'js-operators-compare'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '|| 和 ?? 不能混用',
       '|| 会把 0、空串、false 都当假值，配置项里写 port: p || 8080 会把 0 当成没填；?? 只在 null/undefined 时兜底。两者不加括号混写是语法错误：a ?? b || c 直接抛 SyntaxError。', NULL
FROM lesson l WHERE l.slug = 'js-operators-compare'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'if/else、switch、for、while、for...of 是骨架。真正影响可读性的是控制流的组织方式：嵌套超过三层就该用提前返回（guard clause）摊平，switch 记得每个 case 都 break 或 return，否则会穿透到下一个分支。', NULL
FROM lesson l WHERE l.slug = 'js-control-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '提前返回替代嵌套',
       'function price(user, item) {
  if (!user) return 0
  if (!item || item.stock === 0) return 0
  if (user.vip) return item.price * 0.8
  return item.price
}

// for...of 拿值，for...in 拿键（还会遍历原型链，别用在数组上）
for (const line of lines) {
  if (line.startsWith("#")) continue
  parse(line)
}

// label 跳出多层循环
outer: for (const row of rows) {
  for (const cell of row) {
    if (cell === target) break outer
  }
}
', NULL
FROM lesson l WHERE l.slug = 'js-control-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'switch 的穿透是有意设计',
       '多个 case 共享同一段逻辑时穿透是正确用法（case 1: case 2: doIt()），但忘了 break 也会穿透。用 ESLint 的 no-fallthrough 规则约束，比靠人眼查靠谱。数组遍历别用 for...in，它会把 length 之外的扩展属性和原型属性也带出来。', NULL
FROM lesson l WHERE l.slug = 'js-control-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '函数声明会整体提升，可以在定义前调用；函数表达式赋给变量则遵循变量规则（const 声明前调用报错）。参数默认值只在实参为 undefined 时生效，传 null 不会触发默认值。剩余参数 ...args 收集成真数组，arguments 是类数组且是旧写法。', NULL
FROM lesson l WHERE l.slug = 'js-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '参数与返回值',
       'function connect({ host = "127.0.0.1", port = 3306 } = {}) {
  return host + ":" + port
}
connect()                        // 127.0.0.1:3306
connect({ port: 3307 })          // 127.0.0.1:3307
connect({ port: null })          // 127.0.0.1:null，null 不触发默认值

const sum = (...nums) => nums.reduce((a, b) => a + b, 0)
console.log(sum(1, 2, 3))        // 6

// 返回多个值用对象解构，比返回数组更好读
const parse = (s) => ({ ok: Boolean(s), value: s?.trim() })
', NULL
FROM lesson l WHERE l.slug = 'js-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '默认值不要用可变对象',
       '写成 function f(list = []) 是安全的，每次调用都新建数组；写成 const D = []; function f(list = D) 会让所有调用共享同一个数组，一个地方 push 全都脏。参数超过三个就换成对象，调用处自带字段名。', NULL
FROM lesson l WHERE l.slug = 'js-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '箭头函数没有自己的 this、arguments 和 prototype，它的 this 来自定义时所在的词法作用域。这决定了它适合做回调和工具函数，不适合做对象方法或构造函数。高阶函数指接收或返回函数的函数，柯里化是其中一种：把多参函数拆成单参链，便于复用与部分应用。', NULL
FROM lesson l WHERE l.slug = 'js-arrow-hof'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '箭头函数不能用的场景',
       'const counter = {
  n: 0,
  // 方法简写：this 指向 counter
  inc() { this.n++ },
  // 箭头：this 指向外层（模块里是 undefined）
  bad: () => { /* this 不是 counter */ },
}

// 构造函数：箭头函数没有 prototype，new 会失败
// const P = () => {}; new P()  -> TypeError

// 柯里化
const curried = (a) => (b) => (c) => a + b + c
curried(1)(2)(3)

const pick = (key) => (obj) => obj[key]
users.map(pick("name"))
', NULL
FROM lesson l WHERE l.slug = 'js-arrow-hof'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '不要用箭头函数去"省 function"',
       '需要 arguments、需要被 new、需要动态 this（如 Vue 选项式方法、jQuery 回调里指向 DOM）时都必须用普通函数。箭头函数做事件监听时 this 不会指向元素，这是排查「this 拿不到」时最先要看的地方。', NULL
FROM lesson l WHERE l.slug = 'js-arrow-hof'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '对象的键都是字符串或 Symbol，数字键会被转成字符串并按数值顺序枚举。取值时 obj.a 与 obj["a"] 等价，但键名带空格或连字符只能用方括号。可选链 ?. 在中间环节为 null/undefined 时短路返回 undefined，配合 ?? 给默认值，比层层 && 干净得多。', NULL
FROM lesson l WHERE l.slug = 'js-object-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '读写与解构',
       'const user = { id: 1, name: "Ada", tags: ["js", "sql"] }

const { name, tags: [first], ...rest } = user
console.log(name, first, rest)   // Ada js { id: 1 }

// 计算属性名与简写
const key = "role"
const patch = { [key]: "admin", name }

// 合并与可选链
const merged = { ...user, ...patch }
const city = merged.address?.city ?? "未填写"

// 冻结只是浅层
Object.freeze(merged)
', NULL
FROM lesson l WHERE l.slug = 'js-object-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'delete 不是删除元素的正确姿势',
       'delete obj.key 会破坏对象形状（隐藏类），在热点代码里让 V8 降级；要移除键就构造新对象。对数组用 delete 会留下空洞，正确做法是 filter 或 splice。Object.assign 只拷贝可枚举自有属性，getter 会被求值成普通值。', NULL
FROM lesson l WHERE l.slug = 'js-object-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '每个对象都有内部属性 [[Prototype]]，属性查找沿这条链向上，直到 null 为止。函数有 prototype 属性，用 new 调用时新对象的 [[Prototype]] 指向它，这就是原型继承。instanceof 判断的是「构造函数的 prototype 是否在原型链上」，所以跨 iframe 或跨包时经常判不准。', NULL
FROM lesson l WHERE l.slug = 'js-prototype-chain'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '原型链的实际样子',
       'function Animal(name) { this.name = name }
Animal.prototype.speak = function () {
  return this.name + " makes a sound"
}

const dog = new Animal("Rex")
dog.speak()
Object.getPrototypeOf(dog) === Animal.prototype        // true
Object.getPrototypeOf(Animal.prototype) === Object.prototype  // true
Object.getPrototypeOf(Object.prototype)                // null

// 用 Object.create 做纯净的原型继承，不执行构造函数
const base = { greet() { return "hi" } }
const child = Object.create(base)
', NULL
FROM lesson l WHERE l.slug = 'js-prototype-chain'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别直接改内置原型',
       '给 Array.prototype 加方法会污染所有数组，和第三方库冲突时极难排查。要扩展能力就写独立工具函数或子类。判断属性是否自有用 Object.hasOwn(obj, k)，obj.hasOwnProperty 在 Object.create(null) 上会报错。', NULL
FROM lesson l WHERE l.slug = 'js-prototype-chain'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'class 是原型继承的语法糖，但语义更严格：默认严格模式、方法不可枚举、必须用 new 调用。实例字段写在类体里，每个实例各有一份；static 挂在类本身；# 前缀是真正的私有，外部访问直接语法错误，编译期就拦下，比 _ 前缀的约定强得多。', NULL
FROM lesson l WHERE l.slug = 'js-class-fields'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '类字段与私有成员',
       'class Retry {
  #attempts = 0
  static MAX = 3

  constructor(fn) { this.fn = fn }

  async run() {
    while (this.#attempts < Retry.MAX) {
      try { return await this.fn() } catch (e) {
        this.#attempts++
      }
    }
    throw new Error("重试次数用尽")
  }

  get attempts() { return this.#attempts }
}

// 子类构造器里必须先 super() 才能用 this
class TimedRetry extends Retry {
  constructor(fn) { super(fn); this.startedAt = Date.now() }
}
', NULL
FROM lesson l WHERE l.slug = 'js-class-fields'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '私有字段不能用 JSON.stringify',
       '序列化时 # 字段不参与，需要显式提供 toJSON()。另外把方法当回调传出去（setTimeout(this.tick)）会丢 this，用箭头字段或在构造器里 bind 一次。字段初始化顺序是「父类字段 → 父类构造器 → 子类字段」，子类字段覆盖同名父类字段时要心里有数。', NULL
FROM lesson l WHERE l.slug = 'js-class-fields'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Map 的键可以是任意类型且保持插入顺序，size 是属性不是方法；Object 的键只能是字符串/Symbol，还要自己 Object.keys().length。Set 用于去重与存在性判断，has 是 O(1)。WeakMap/WeakSet 的键是弱引用，键被回收后条目自动消失，适合给对象挂私有数据或做缓存。', NULL
FROM lesson l WHERE l.slug = 'js-map-set'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '选型对照',
       'const m = new Map([["a", 1]])
m.set({ id: 1 }, "对象也能当键")
m.size          // 2
m.get("a")      // 1

const seen = new Set()
if (!seen.has(id)) seen.add(id)

const cache = new WeakMap()
function meta(obj) {
  if (!cache.has(obj)) cache.set(obj, compute(obj))
  return cache.get(obj)
}
// obj 被回收后缓存条目自动释放，不会内存泄漏
', NULL
FROM lesson l WHERE l.slug = 'js-map-set'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'JSON 不认识 Map 和 Set',
       'JSON.stringify(new Map()) 得到 "{}"。要落库或走接口先转成数组 [...m.entries()]。另一个坑是 NaN 在 Set 里被视为同一个值（SameValueZero），而 indexOf 找不到 NaN。', NULL
FROM lesson l WHERE l.slug = 'js-map-set'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '这几个方法都返回新数组（reduce 除外），不改原数组；sort、reverse、splice 才是原地修改。sort 默认按字符串比较，[10, 9].sort() 得到 [10, 9]，数字排序必须传比较函数。reduce 的第二参数是初始值，不传时首元素当初始值且空数组直接抛错。', NULL
FROM lesson l WHERE l.slug = 'js-array-methods'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '排序与归约',
       'const rows = [{ n: "b", v: 10 }, { n: "a", v: 9 }]

rows.sort((x, y) => x.v - y.v)        // 数字升序
rows.sort((x, y) => x.n.localeCompare(y.n, "zh"))  // 中文按拼音

const total = rows.reduce((acc, r) => acc + r.v, 0)
const byName = rows.reduce((acc, r) => {
  acc[r.n] = r.v
  return acc
}, {})

// 分组（ES2024 的 Object.groupBy 可直接用）
const group = rows.reduce((acc, r) => {
  (acc[r.v > 9 ? "big" : "small"] ??= []).push(r)
  return acc
}, {})
', NULL
FROM lesson l WHERE l.slug = 'js-array-methods'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'sort 会改原数组',
       'react/vue 的 props 里拿到的数组直接 sort 是经典事故，先 [...arr].sort()。比较函数返回 NaN（比如字段缺失相减）会让排序结果不稳定，先过滤或用 (a.x ?? 0) - (b.x ?? 0)。forEach 不能中途 break，需要提前退出就用 for...of 或 some。', NULL
FROM lesson l WHERE l.slug = 'js-array-methods'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '可迭代对象实现了 [Symbol.iterator] 方法，返回带 next() 的迭代器；for...of、展开运算符、解构、Array.from 都依赖这个协议。生成器 function* 用 yield 暂停，天然实现惰性求值，适合处理大文件行、分页拉取、无限序列。', NULL
FROM lesson l WHERE l.slug = 'js-iterator-generator'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '惰性分页迭代器',
       'function* pages(fetchPage, size = 100) {
  let page = 1
  while (true) {
    const rows = await fetchPage(page, size)
    if (rows.length === 0) return
    yield* rows
    if (rows.length < size) return
    page++
  }
}

for await (const row of pages(api.list)) {
  if (row.done) break
  handle(row)
}

// 手写一个可迭代对象
const range = {
  from: 1, to: 3,
  *[Symbol.iterator]() {
    for (let i = this.from; i <= this.to; i++) yield i
  },
}
console.log([...range])   // [1, 2, 3]
', NULL
FROM lesson l WHERE l.slug = 'js-iterator-generator'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '生成器是单次的',
       '生成器对象只能遍历一次，遍历完再 for...of 什么都不会发生；要多次使用就每次调用函数拿新的。async 生成器必须用 for await...of 消费，普通 for...of 拿到的是 Promise 包装的迭代器。', NULL
FROM lesson l WHERE l.slug = 'js-iterator-generator'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '展开、Object.assign、slice 都是浅拷贝：第一层新建，嵌套对象仍共享引用。深拷贝现在首选 structuredClone，它支持 Map、Set、Date、TypedArray、循环引用，但不支持函数、Symbol 和 class 的原型方法。JSON.parse(JSON.stringify(x)) 的老写法会丢 undefined、Date 变字符串、NaN 变 null。', NULL
FROM lesson l WHERE l.slug = 'js-copy-deep'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '三种拷贝的差异',
       'const src = { d: new Date(), fn() {}, n: undefined, arr: [1, 2] }

const shallow = { ...src }
shallow.arr === src.arr          // true，共享

const json = JSON.parse(JSON.stringify(src))
// d 变字符串，fn 消失，n 消失

const deep = structuredClone(src)
// d 仍是 Date，arr 是副本；但 fn 会抛 DataCloneError

// 只拷贝可序列化数据时，用 JSON 反而更可控
const plain = structuredClone(JSON.parse(JSON.stringify(src)))
', NULL
FROM lesson l WHERE l.slug = 'js-copy-deep'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '深拷贝不等于不可变',
       'structuredClone 之后两份彻底独立，但也意味着之后的状态同步要自己做。前端状态管理里更常见的是「不可变更新」（展开生成新对象）而不是深拷贝整个 store，后者在数据量大时是明显的性能负担。', NULL
FROM lesson l WHERE l.slug = 'js-copy-deep'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JSON 只认双引号、不支持注释和尾逗号，undefined、函数、Symbol 在序列化时被丢弃，循环引用直接抛错。Date 的 toJSON 会转成 ISO 字符串（UTC），反序列化后是字符串不是 Date，要么手动 new Date(s)，要么在 reviver 里还原。', NULL
FROM lesson l WHERE l.slug = 'js-json-date'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '序列化与日期',
       'const payload = { at: new Date("2026-12-01T10:00:00+08:00"), n: NaN }
JSON.stringify(payload)
// {"at":"2026-12-01T02:00:00.000Z","n":null}

// reviver 还原日期
JSON.parse(text, (k, v) =>
  k.endsWith("At") && typeof v === "string" ? new Date(v) : v)

// 格式化成北京时间不要用 toLocaleString 拼字符串
const fmt = new Intl.DateTimeFormat("zh-CN", {
  timeZone: "Asia/Shanghai", dateStyle: "short", timeStyle: "short",
})
fmt.format(new Date())
', NULL
FROM lesson l WHERE l.slug = 'js-json-date'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '时间只存 UTC，显示再转本地',
       '接口里传 ISO 字符串（带 Z），前端按用户时区渲染，别在后端算好 "2026-12-01 10:00" 这种无时区的串。计算时长用时间戳相减，不要对 Date 做加减运算（setMonth 遇到月末会溢出到下一月）。', NULL
FROM lesson l WHERE l.slug = 'js-json-date'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '字符串不可变，所有「修改」方法都返回新串。length 数的是 UTF-16 码元，emoji 和部分汉字算两个，用 [...str].length 或 Intl.Segmenter 按字素计数。includes/startsWith/padStart/replaceAll 比 indexOf 拼逻辑更直白。', NULL
FROM lesson l WHERE l.slug = 'js-string-methods'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '常用方法与计数陷阱',
       '"abc".length                     // 3
"👍".length                      // 2，代理对
[..."👍"].length                 // 1

"a,b,,c".split(",")              // 4 项，含空串
"2026-12-01".replaceAll("-", "/")
"7".padStart(2, "0")             // "07"

// 按用户可见字符切分
const seg = new Intl.Segmenter("zh", { granularity: "grapheme" })
[...seg.segment("你好👍")].length  // 3

const slug = " Hello World ".trim().toLowerCase().replace(/\s+/g, "-")
', NULL
FROM lesson l WHERE l.slug = 'js-string-methods'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'slice 和 substring 的负数差异',
       'slice(-3) 从末尾取三位，substring 把负数当 0。substr 已废弃别用。字符串拼接在循环里用数组 push 再 join，V8 虽然优化了字符串拼接，但跨函数累积仍会退化。', NULL
FROM lesson l WHERE l.slug = 'js-string-methods'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '字面量 /pattern/flags 在编译期创建，new RegExp 适合动态拼模式。常用标志：g 全局、i 忽略大小写、m 多行、s 让 . 匹配换行、u 按 Unicode 处理。命名捕获组 (?<name>...) 通过 groups.name 取值，比按序号取值可维护。g 标志会让 test/exec 记住 lastIndex，同一正则复用会出现「隔一次才 true」。', NULL
FROM lesson l WHERE l.slug = 'js-regexp'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '解析日志行',
       'const RE = /^(?<level>\w+)\s+\[(?<svc>[\w-]+)\]\s+(?<msg>.+)$/u

const m = RE.exec("ERROR [order-api] timeout after 3000ms")
m.groups.level      // "ERROR"
m.groups.svc        // "order-api"

// 全局替换用回调拿分组
const norm = "a=1 b=2".replace(/(\w)=(\d)/g, (_, k, v) => k + "=" + v)

// 拆开写便于测试，注意 g 标志与 lastIndex
const isEmail = (s) => /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(s)
', NULL
FROM lesson l WHERE l.slug = 'js-regexp'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别用正则解析 HTML 和 JSON',
       '嵌套结构用正则会写出无法维护的表达式，HTML 用 DOMParser，JSON 用 JSON.parse。写完正则务必拿真实样本测：回溯爆炸（(a+)+$ 一类）能让单线程的 JS 直接卡死，长度设上限或用原子组式的写法规避。', NULL
FROM lesson l WHERE l.slug = 'js-regexp'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '模板字符串支持多行、插值和嵌套，插值里放表达式而不是语句。标签模板（tag`...`）把字符串片段和插值分开传入，天然适合做转义、SQL 拼接校验和 i18n —— 这也是很多库能防注入的原因：拼接由库掌控，用户数据永远走参数位。', NULL
FROM lesson l WHERE l.slug = 'js-template-tag'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '标签模板做转义',
       'function esc(strings, ...values) {
  return strings.reduce((out, s, i) =>
    out + s + (i < values.length ? escapeHtml(values[i]) : ""), "")
}

const name = "<img src=x onerror=alert(1)>"

// 标签模板的调用形式就是 esc(字符串片段数组, ...插值)
// 写成反引号形式时，插值位置会被拆成独立的参数
const html = esc(["<p>", "</p>"], name)
// <p>&lt;img src=x onerror=alert(1)&gt;</p>

// 字符串片段是只读的 frozen 数组，还带一个 raw 属性保存原始转义字符
console.log(esc(["a", "b"], "x"))
', NULL
FROM lesson l WHERE l.slug = 'js-template-tag'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '标签模板的价值在「拿到未拼接的片段」',
       '普通函数只能拿到拼好的字符串，无法区分哪部分是模板、哪部分是数据；标签模板把两者分开传入，库才能对数据统一做转义，这也是不少 SQL 模板库能防注入的原因。', NULL
FROM lesson l WHERE l.slug = 'js-template-tag'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Node 风格回调约定第一个参数是错误对象，成功时为 null。这种约定让错误必须显式检查，但层层嵌套后错误处理和业务逻辑混在一起，就是「回调地狱」。更隐蔽的问题是回调要么被调用两次、要么永远不调用，调用方无从得知。', NULL
FROM lesson l WHERE l.slug = 'js-callback-error'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '错误优先回调的样子',
       'function readConfig(path, cb) {
  fs.readFile(path, "utf8", (err, text) => {
    if (err) return cb(err)          // 必须 return，否则继续往下执行
    let conf
    try { conf = JSON.parse(text) } catch (e) { return cb(e) }
    cb(null, conf)
  })
}

readConfig("./app.json", (err, conf) => {
  if (err) return console.error(err)
  readConfig(conf.next, (err2, next) => {   // 嵌套开始
    if (err2) return console.error(err2)
    // ...
  })
})
', NULL
FROM lesson l WHERE l.slug = 'js-callback-error'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '回调要么同步抛、要么异步给',
       '同一个函数有时同步抛错、有时异步回调错误，调用方无法统一处理（try/catch 抓不到异步的）。API 设计上统一成异步回调，或者干脆返回 Promise。第三方回调没做 return 时错误会被吞掉，是线上最难查的一类 bug。', NULL
FROM lesson l WHERE l.slug = 'js-callback-error'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '同步代码先跑完，然后清空微任务队列（Promise.then、queueMicrotask、MutationObserver），再取一个宏任务（setTimeout、setInterval、I/O、MessageChannel），每取一个宏任务后再次清空微任务。await 之后的部分等价于 then 回调，所以也在微任务里执行。', NULL
FROM lesson l WHERE l.slug = 'js-microtask-order'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '输出顺序判断',
       'console.log(1)

setTimeout(() => console.log(2), 0)

Promise.resolve().then(() => console.log(3))

queueMicrotask(() => console.log(4))

;(async () => {
  console.log(5)
  await null           // 后面进微任务
  console.log(6)
})()

console.log(7)
// 1 5 7 3 4 6 2
', NULL
FROM lesson l WHERE l.slug = 'js-microtask-order'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'await 不等于让出线程',
       'await 只是把后续代码挂到微任务，CPU 密集的循环照样卡住渲染。需要让浏览器有机会绘制就用 setTimeout / requestAnimationFrame 分片，或放到 Worker 里。循环里连续 await 是串行执行，要并行就 Promise.all。', NULL
FROM lesson l WHERE l.slug = 'js-microtask-order'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Promise.all 一失败就整体失败，allSettled 等全部结束并返回状态，race 取最快（无论成败），any 取最快成功的。批量请求要限并发，否则一次性打出上千个请求既拖垮自己也被对端限流。超时用 AbortController 传 signal，比 Promise.race 超时更干净——底层请求真的会被取消。', NULL
FROM lesson l WHERE l.slug = 'js-concurrency-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '限并发 + 超时',
       'async function pool(tasks, limit = 5) {
  const ret = new Array(tasks.length)
  let i = 0
  const workers = Array.from({ length: Math.min(limit, tasks.length) }, async () => {
    while (i < tasks.length) {
      const idx = i++
      ret[idx] = await tasks[idx]()
    }
  })
  await Promise.all(workers)
  return ret
}

async function withTimeout(fn, ms) {
  const ac = new AbortController()
  const timer = setTimeout(() => ac.abort(), ms)
  try { return await fn(ac.signal) } finally { clearTimeout(timer) }
}

await pool(urls.map((u) => () => withTimeout((s) => fetch(u, { signal: s }), 3000)))
', NULL
FROM lesson l WHERE l.slug = 'js-concurrency-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'allSettled 才是批量的默认选择',
       'Promise.all 里有一个 404，其余结果全丢，还留下未处理的 rejection 警告。批量任务用 allSettled 再按 status 分别处理。并发数别拍脑袋，按对端 QPS 限额和自己的连接池大小取小值，5 到 10 是常见起点。', NULL
FROM lesson l WHERE l.slug = 'js-concurrency-limit'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Error 有 message、stack、name，还有 cause 可以挂原始错误。自定义错误要继承 Error 并修正 name，否则 instanceof 判断会失效。try/catch 只能抓同步错误和 await 抛出的错误，回调里的异步错误抓不到，要靠 unhandledrejection 和 uncaughtException 兜底。', NULL
FROM lesson l WHERE l.slug = 'js-error-handling'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '自定义错误与兜底',
       'class ApiError extends Error {
  constructor(message, { status, cause } = {}) {
    super(message, { cause })
    this.name = "ApiError"
    this.status = status
  }
}

try {
  await call()
} catch (e) {
  if (e instanceof ApiError && e.status === 404) return null
  throw new ApiError("调用失败", { status: 500, cause: e })
}

process.on("unhandledRejection", (e) => { logger.fatal(e); process.exit(1) })
process.on("uncaughtException", (e) => { logger.fatal(e); process.exit(1) })
', NULL
FROM lesson l WHERE l.slug = 'js-error-handling'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'catch 里别再吞掉错误',
       'catch (e) {} 空实现让问题彻底消失，至少打日志并保留原始堆栈。包装错误时把原始错误放进 cause，不然堆栈断在上层。浏览器里 window.onerror 拿不到跨域脚本的细节，需要服务端返回 CORS 头并提供 sourcemap。', NULL
FROM lesson l WHERE l.slug = 'js-error-handling'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ESM 是静态分析：import 必须在顶层、路径要能静态确定，因此支持 tree-shaking 和提前报错。CommonJS 是运行时 require，可以写在条件里，导出的是值的拷贝（对基本类型）。ESM 导出的是绑定，值变了导入方也能看到。循环依赖在 ESM 里表现为「暂时拿不到初始化值」，在 CJS 里表现为拿到半成品对象。', NULL
FROM lesson l WHERE l.slug = 'js-module-resolution'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '两种模块的差别',
       '// CommonJS：运行时求值，导出的是当时的快照
const { name } = require("./user")   // name 之后变化不会同步
module.exports = { start }

// ESM：静态解析，导出的是活的绑定
import { name } from "./user.js"     // 用的时候才取值
export default function start() {}

// 动态导入按需加载，返回 Promise
const { parse } = await import("./parser.js")

// 顶层 await 只在 ESM 里可用
const conf = await loadConfig()
', NULL
FROM lesson l WHERE l.slug = 'js-module-resolution'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'type=module 之后的变化',
       'package.json 加 "type": "module" 后，相对导入必须写扩展名，__dirname 不存在（用 import.meta.url 换算），require 也不能直接用。混用两种模块最容易出现「默认导出多了一层 default」，排查时先 console.log 模块对象。', NULL
FROM lesson l WHERE l.slug = 'js-module-resolution'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'DOM 操作的核心成本在「改结构触发布局」，批量修改用 DocumentFragment 或在离屏节点上拼好再插入。事件委托利用冒泡，把监听器挂在父容器上，通过 event.target.closest 判断来源，列表增删时不用反复绑定解绑。', NULL
FROM lesson l WHERE l.slug = 'js-dom-events'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '事件委托与防抖',
       'list.addEventListener("click", (e) => {
  const btn = e.target.closest("button[data-id]")
  if (!btn || !list.contains(btn)) return
  remove(btn.dataset.id)
})

// 频繁事件用防抖/节流
delegate(input, "input", debounce((e) => search(e.target.value), 300))

// 批量插入
const frag = document.createDocumentFragment()
rows.forEach((r) => frag.appendChild(render(r)))
list.replaceChildren(frag)
', NULL
FROM lesson l WHERE l.slug = 'js-dom-events'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '读写 DOM 要分开批处理',
       '在一个循环里交替读 offsetHeight 再写样式，会触发多次强制同步布局（layout thrashing）。先集中读、再集中写。移除元素前先移除监听器不是必须的（元素被回收时监听器一起回收），但挂在 window/document 上的监听必须手动清理。', NULL
FROM lesson l WHERE l.slug = 'js-dom-events'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'fetch 只在网络层失败时 reject，404/500 也算成功，必须自己检查 response.ok。它默认不带 cookie（需要 credentials: "include"），也不会自动序列化 JSON。封装一层统一的请求函数，处理 baseURL、超时、鉴权头、错误归一化和 401 跳登录，是前端项目最先该做的事。', NULL
FROM lesson l WHERE l.slug = 'js-fetch-http'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '一个够用的请求封装',
       'async function request(path, { method = "GET", body, timeout = 8000 } = {}) {
  const ac = new AbortController()
  const timer = setTimeout(() => ac.abort(), timeout)
  try {
    const res = await fetch("/api" + path, {
      method,
      headers: { "Content-Type": "application/json", ...authHeader() },
      body: body ? JSON.stringify(body) : undefined,
      credentials: "include",
      signal: ac.signal,
    })
    if (!res.ok) throw new HttpError(res.status, await res.text())
    return res.status === 204 ? null : await res.json()
  } finally {
    clearTimeout(timer)
  }
}
', NULL
FROM lesson l WHERE l.slug = 'js-fetch-http'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '上传大文件别用 JSON',
       '文件走 FormData（不要手动设 Content-Type，浏览器要自己补 boundary）。并发请求共享一个 AbortController 可以在路由切换时整体取消，避免旧响应覆盖新页面状态。', NULL
FROM lesson l WHERE l.slug = 'js-fetch-http'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'XSS 的本质是「用户数据被当成代码执行」。防御的第一原则是上下文正确的编码：HTML 文本用 textContent，属性用框架绑定，URL 用 encodeURIComponent。innerHTML 只在内容可信或已过白名单清洗时使用。CSRF 靠 SameSite Cookie + 关键操作校验 Origin/Token，纯前端拿不到真正的安全边界。', NULL
FROM lesson l WHERE l.slug = 'js-security-xss'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '危险与安全的写法',
       '// 危险：拼字符串进 innerHTML
el.innerHTML = "<span>" + userInput + "</span>"

// 安全：文本用 textContent
el.textContent = userInput

// 需要富文本时用白名单清洗
import DOMPurify from "dompurify"
el.innerHTML = DOMPurify.sanitize(html, { ALLOWED_TAGS: ["b", "i", "p"] })

// URL 拼接要编码
location.href = "/search?q=" + encodeURIComponent(q)

// 别把敏感 token 放 localStorage 给 XSS 直接读
', NULL
FROM lesson l WHERE l.slug = 'js-security-xss'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '前端校验不是安全边界',
       '任何前端校验都能被绕过，权限与数据校验必须在服务端再做一遍。eval 和 new Function 在现代代码里没有正当用途，CSP 加上 script-src 白名单能挡住大部分注入执行。', NULL
FROM lesson l WHERE l.slug = 'js-security-xss'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- —— 5. 知识点归属 ——
INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l JOIN knowledge_point kp ON kp.code = 'js.core'
WHERE l.slug IN ('js-syntax-basics', 'js-types-equality', 'js-var-let-const', 'js-operators-compare', 'js-control-flow', 'js-functions', 'js-scope-closure', 'js-this-binding', 'js-arrow-hof', 'js-object-basics', 'js-array-object', 'js-prototype-chain', 'js-class-fields', 'js-map-set', 'js-array-methods', 'js-iterator-generator', 'js-copy-deep', 'js-json-date', 'js-string-methods', 'js-regexp', 'js-template-tag', 'js-callback-error', 'js-promise-async', 'js-microtask-order', 'js-concurrency-limit', 'js-event-loop', 'js-error-handling', 'js-module-resolution', 'js-dom-events', 'js-fetch-http', 'js-security-xss')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

-- —— 6. 课程摘要 ——
UPDATE course SET summary = '从语法、类型、作用域与原型链讲到异步模型、模块与浏览器接口，建立可迁移的 JS 语言底座',
       updated_at = CURRENT_TIMESTAMP
WHERE slug = 'javascript-core';
