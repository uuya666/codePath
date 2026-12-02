-- Spring Web 入门 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '从容器开始'
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND title = 'Web 层入门';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '从容器开始', 1 FROM course co
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '从容器开始');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND title = '从容器开始' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '请求如何进来', 2 FROM course co
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '请求如何进来');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND title = '请求如何进来' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '响应与错误', 3 FROM course co
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '响应与错误');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND title = '响应与错误' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '横切关注点', 4 FROM course co
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '横切关注点');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND title = '横切关注点' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数据层衔接', 5 FROM course co
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数据层衔接');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND title = '数据层衔接' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '配置与多环境', 6 FROM course co
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '配置与多环境');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND title = '配置与多环境' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '测试 Web 层', 7 FROM course co
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '测试 Web 层');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND title = '测试 Web 层' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '上线前', 8 FROM course co
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '上线前');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND title = '上线前' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-di-basics', '依赖注入基础', 1,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从容器开始'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-di-basics');
UPDATE lesson SET title = '依赖注入基础', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从容器开始')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-di-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-ioc-container', 'IoC 容器与 Bean 生命周期', 2,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '从容器开始'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-ioc-container');
UPDATE lesson SET title = 'IoC 容器与 Bean 生命周期', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '从容器开始')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-ioc-container';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-restcontroller', 'RestController 与映射', 1,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求如何进来'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-restcontroller');
UPDATE lesson SET title = 'RestController 与映射', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '请求如何进来')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-restcontroller';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-dispatcher-servlet', '一次请求的完整链路', 2,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求如何进来'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-dispatcher-servlet');
UPDATE lesson SET title = '一次请求的完整链路', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '请求如何进来')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-dispatcher-servlet';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-param-binding', '参数绑定与校验', 3,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求如何进来'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-param-binding');
UPDATE lesson SET title = '参数绑定与校验', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '请求如何进来')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-param-binding';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-response-envelope', '统一响应体设计', 1,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '响应与错误'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-response-envelope');
UPDATE lesson SET title = '统一响应体设计', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '响应与错误')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-response-envelope';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-exception-handler', '全局异常处理', 2,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '响应与错误'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-exception-handler');
UPDATE lesson SET title = '全局异常处理', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '响应与错误')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-exception-handler';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-json-serialization', 'JSON 序列化与字段裁剪', 3,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '响应与错误'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-json-serialization');
UPDATE lesson SET title = 'JSON 序列化与字段裁剪', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '响应与错误')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-json-serialization';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-filter-interceptor-aop', '过滤器、拦截器与 AOP 的分工', 1,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '横切关注点'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-filter-interceptor-aop');
UPDATE lesson SET title = '过滤器、拦截器与 AOP 的分工', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '横切关注点')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-filter-interceptor-aop';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-cors-headers', '跨域与安全响应头', 2,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '横切关注点'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-cors-headers');
UPDATE lesson SET title = '跨域与安全响应头', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '横切关注点')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-cors-headers';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-request-logging', '请求日志与链路 ID', 3,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '横切关注点'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-request-logging');
UPDATE lesson SET title = '请求日志与链路 ID', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '横切关注点')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-request-logging';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-jdbc-datasource', '数据源与 JdbcTemplate', 1,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据层衔接'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-jdbc-datasource');
UPDATE lesson SET title = '数据源与 JdbcTemplate', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据层衔接')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-jdbc-datasource';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-transaction-boundary', '声明式事务与失效场景', 2,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据层衔接'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-transaction-boundary');
UPDATE lesson SET title = '声明式事务与失效场景', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据层衔接')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-transaction-boundary';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-pagination-query', '分页、排序与查询参数', 3,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据层衔接'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-pagination-query');
UPDATE lesson SET title = '分页、排序与查询参数', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '数据层衔接')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-pagination-query';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-config-binding', '配置绑定与校验', 1,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '配置与多环境'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-config-binding');
UPDATE lesson SET title = '配置绑定与校验', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '配置与多环境')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-config-binding';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-profile-env', 'Profile 与环境隔离', 2,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '配置与多环境'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-profile-env');
UPDATE lesson SET title = 'Profile 与环境隔离', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '配置与多环境')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-profile-env';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-mockmvc', '用 MockMvc 测接口', 1,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '测试 Web 层'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-mockmvc');
UPDATE lesson SET title = '用 MockMvc 测接口', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '测试 Web 层')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-mockmvc';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-slice-test', '切片测试与测试替身', 2,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '测试 Web 层'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-slice-test');
UPDATE lesson SET title = '切片测试与测试替身', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '测试 Web 层')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-slice-test';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-package-run', '打包、启动参数与可执行 jar', 1,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上线前'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-package-run');
UPDATE lesson SET title = '打包、启动参数与可执行 jar', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '上线前')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-package-run';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-health-graceful', '健康检查与优雅停机', 2,
       'https://docs.spring.io/spring-framework/reference/web/webmvc.html', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '上线前'
WHERE co.slug = 'spring-web-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-health-graceful');
UPDATE lesson SET title = '健康检查与优雅停机', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '上线前')
WHERE course_id = (SELECT id FROM course WHERE slug = 'spring-web-basics') AND slug = 'spring-health-graceful';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '依赖注入（DI）要解决的问题很朴素：一个类需要另一个类，不要自己 new，而是让外部把实例递进来。好处是替换实现、延迟初始化、统一生命周期都变得可能。Spring 用构造器注入作为首选：字段声明成 final，依赖明确、不可变、单测时直接传 Mock 对象，不需要反射注入。setter 注入只在「可选依赖」或「需要打破循环依赖」时才用，字段注入（@Autowired 直接标在字段上）应当避免——它让类无法在容器外被正确构造，也让依赖关系藏在实现里。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '依赖注入（DI）要解决的问题很朴素：一个类需要另一个类，不要自己 new，而是让外部把实例递进来。好处是替换实现、延迟初始化、统一生命周期都变得可能。Spring 用构造器注入作为首选：字段声明成 final，依赖明确、不可变、单测时直接传 Mock 对象，不需要反射注入。setter 注入只在「可选依赖」或「需要打破循环依赖」时才用，字段注入（@Autowired 直接标在字段上）应当避免——它让类无法在容器外被正确构造，也让依赖关系藏在实现里。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '构造器注入的写法',
       'import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class OrderService {

    private final OrderRepository orderRepository;
    private final InventoryClient inventoryClient;

    // 只有一个构造器时 @Autowired 可以省略
    public OrderService(OrderRepository orderRepository,
                        InventoryClient inventoryClient) {
        this.orderRepository = orderRepository;
        this.inventoryClient = inventoryClient;
    }

    @Transactional
    public Long place(PlaceOrderCommand cmd) {
        inventoryClient.reserve(cmd.sku(), cmd.qty());
        return orderRepository.save(Order.from(cmd)).getId();
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '构造器注入的写法', body_md = 'import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class OrderService {

    private final OrderRepository orderRepository;
    private final InventoryClient inventoryClient;

    // 只有一个构造器时 @Autowired 可以省略
    public OrderService(OrderRepository orderRepository,
                        InventoryClient inventoryClient) {
        this.orderRepository = orderRepository;
        this.inventoryClient = inventoryClient;
    }

    @Transactional
    public Long place(PlaceOrderCommand cmd) {
        inventoryClient.reserve(cmd.sku(), cmd.qty());
        return orderRepository.save(Order.from(cmd)).getId();
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '容器启动时会扫描组件、实例化 Bean、按类型完成装配。装配规则是「先按类型找，类型不唯一再按名字」。同一个接口有多个实现时，用 @Primary 指定默认，或者用 @Qualifier 精确选择；更清晰的做法是用 @Configuration 显式声明每个场景该注入哪一个 Bean，把「选哪个实现」这件事收敛到一处配置里，而不是散落在使用方。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '容器启动时会扫描组件、实例化 Bean、按类型完成装配。装配规则是「先按类型找，类型不唯一再按名字」。同一个接口有多个实现时，用 @Primary 指定默认，或者用 @Qualifier 精确选择；更清晰的做法是用 @Configuration 显式声明每个场景该注入哪一个 Bean，把「选哪个实现」这件事收敛到一处配置里，而不是散落在使用方。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三种注入方式的取舍',
       '| 方式 | 写法 | 优点 | 隐患 |
| --- | --- | --- | --- |
| 构造器注入 | 构造器参数 + final 字段 | 依赖不可变、可空校验、单测最自然 | 构造器参数超过 4 个说明职责过重 |
| setter 注入 | @Autowired 标在 setter | 支持可选依赖、可后期替换 | 对象可能处于「半装配」状态 |
| 字段注入 | @Autowired 标在字段 | 代码最短 | 无法用 final、容器外 new 出来依赖为 null |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种注入方式的取舍', body_md = '| 方式 | 写法 | 优点 | 隐患 |
| --- | --- | --- | --- |
| 构造器注入 | 构造器参数 + final 字段 | 依赖不可变、可空校验、单测最自然 | 构造器参数超过 4 个说明职责过重 |
| setter 注入 | @Autowired 标在 setter | 支持可选依赖、可后期替换 | 对象可能处于「半装配」状态 |
| 字段注入 | @Autowired 标在字段 | 代码最短 | 无法用 final、容器外 new 出来依赖为 null |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '单测里不启动容器',
       '写单测时直接 new OrderService(mockRepo, mockClient)，不要为了注依赖去起 Spring 上下文。一旦测试里出现 @SpringBootTest，整类测试都要付容器启动的代价（通常 2~5 秒），一个模块几十个测试类就是几分钟。只有确实需要验证 Bean 装配关系时才用容器级测试。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '单测里不启动容器', body_md = '写单测时直接 new OrderService(mockRepo, mockClient)，不要为了注依赖去起 Spring 上下文。一旦测试里出现 @SpringBootTest，整类测试都要付容器启动的代价（通常 2~5 秒），一个模块几十个测试类就是几分钟。只有确实需要验证 Bean 装配关系时才用容器级测试。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-di-basics') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'IoC 容器（ApplicationContext）负责三件事：读配置、建对象、管对象。读配置的来源包括类路径扫描、@Configuration 类、外部配置文件；建对象受「作用域」控制，默认 singleton 全局一个实例，prototype 每次取都新建；管对象则是回调钩子与销毁。理解生命周期，才能在正确的位置做初始化——很多「配置没生效」「连接池没预热」的 bug 都出在阶段搞错。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'IoC 容器（ApplicationContext）负责三件事：读配置、建对象、管对象。读配置的来源包括类路径扫描、@Configuration 类、外部配置文件；建对象受「作用域」控制，默认 singleton 全局一个实例，prototype 每次取都新建；管对象则是回调钩子与销毁。理解生命周期，才能在正确的位置做初始化——很多「配置没生效」「连接池没预热」的 bug 都出在阶段搞错。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '生命周期钩子的顺序',
       'import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import org.springframework.beans.factory.DisposableBean;

public class ReportCache implements DisposableBean {

    private final ReportRepository repository;
    private volatile Map<String, Report> snapshot = Map.of();

    public ReportCache(ReportRepository repository) {
        this.repository = repository;
        // 此时依赖已注入，但容器还没就绪，不要在这里发远程调用
    }

    @PostConstruct
    public void warmUp() {
        // 依赖齐了、Bean 已代理完成，适合做本地预热
        this.snapshot = repository.loadAllAsMap();
    }

    @Override
    public void destroy() {
        // 容器关闭时释放资源，顺序与创建相反
        this.snapshot = Map.of();
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '生命周期钩子的顺序', body_md = 'import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import org.springframework.beans.factory.DisposableBean;

public class ReportCache implements DisposableBean {

    private final ReportRepository repository;
    private volatile Map<String, Report> snapshot = Map.of();

    public ReportCache(ReportRepository repository) {
        this.repository = repository;
        // 此时依赖已注入，但容器还没就绪，不要在这里发远程调用
    }

    @PostConstruct
    public void warmUp() {
        // 依赖齐了、Bean 已代理完成，适合做本地预热
        this.snapshot = repository.loadAllAsMap();
    }

    @Override
    public void destroy() {
        // 容器关闭时释放资源，顺序与创建相反
        this.snapshot = Map.of();
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '启动顺序可以记成一条链：读元数据 → 实例化 → 依赖注入 → BeanPostProcessor 的前置处理 → 初始化方法（@PostConstruct，然后 InitializingBean） → 后置处理（此时 AOP 代理生成） → 使用 → 销毁（@PreDestroy，然后 DisposableBean）。关键结论有两条：构造器里拿到的依赖可能还是原始对象而不是代理，所以事务、缓存注解在构造器调用链里不生效；@PostConstruct 里可以放心用 @Transactional 吗——也不能，因为代理虽已生成，但事务拦截需要经过代理调用，直接 this 调用同样会失效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '启动顺序可以记成一条链：读元数据 → 实例化 → 依赖注入 → BeanPostProcessor 的前置处理 → 初始化方法（@PostConstruct，然后 InitializingBean） → 后置处理（此时 AOP 代理生成） → 使用 → 销毁（@PreDestroy，然后 DisposableBean）。关键结论有两条：构造器里拿到的依赖可能还是原始对象而不是代理，所以事务、缓存注解在构造器调用链里不生效；@PostConstruct 里可以放心用 @Transactional 吗——也不能，因为代理虽已生成，但事务拦截需要经过代理调用，直接 this 调用同样会失效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '作用域与典型用途',
       '| 作用域 | 实例数量 | 典型场景 | 注意事项 |
| --- | --- | --- | --- |
| singleton | 每容器 1 个 | Service、Repository、配置类 | 必须无状态，不能存请求数据 |
| prototype | 每次获取新建 | 有状态的计算器、Builder | 容器不负责销毁，调用方自己管 |
| request | 每个 HTTP 请求 1 个 | 请求级上下文 | 只在 Web 环境有效，注入到单例需用代理 |
| session | 每个会话 1 个 | 登录态、购物车 | 分布式部署要配 Session 共享 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '作用域与典型用途', body_md = '| 作用域 | 实例数量 | 典型场景 | 注意事项 |
| --- | --- | --- | --- |
| singleton | 每容器 1 个 | Service、Repository、配置类 | 必须无状态，不能存请求数据 |
| prototype | 每次获取新建 | 有状态的计算器、Builder | 容器不负责销毁，调用方自己管 |
| request | 每个 HTTP 请求 1 个 | 请求级上下文 | 只在 Web 环境有效，注入到单例需用代理 |
| session | 每个会话 1 个 | 登录态、购物车 | 分布式部署要配 Session 共享 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '循环依赖别靠 @Lazy 掩盖',
       'A 依赖 B、B 依赖 A 时，Spring 能用「三级缓存」提前暴露半成品对象救回来，但这通常意味着设计有问题：要么职责边界糊了，要么该抽出第三个类。用 @Lazy 只是把异常推迟到首次调用，而且是代理调用，@Transactional 一样会失效。正确做法是重新划分边界，或者用事件解耦。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '循环依赖别靠 @Lazy 掩盖', body_md = 'A 依赖 B、B 依赖 A 时，Spring 能用「三级缓存」提前暴露半成品对象救回来，但这通常意味着设计有问题：要么职责边界糊了，要么该抽出第三个类。用 @Lazy 只是把异常推迟到首次调用，而且是代理调用，@Transactional 一样会失效。正确做法是重新划分边界，或者用事件解耦。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-ioc-container') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '@RestController 等于 @Controller + @ResponseBody：返回值不再当视图名去解析模板，而是交给消息转换器直接写进响应体。映射注解负责「哪条 URL、哪个方法、什么 Content-Type」三件事：@GetMapping 等是 @RequestMapping 的快捷写法，类上写公共前缀，方法上写具体路径，路径变量用花括号加 @PathVariable 取。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '@RestController 等于 @Controller + @ResponseBody：返回值不再当视图名去解析模板，而是交给消息转换器直接写进响应体。映射注解负责「哪条 URL、哪个方法、什么 Content-Type」三件事：@GetMapping 等是 @RequestMapping 的快捷写法，类上写公共前缀，方法上写具体路径，路径变量用花括号加 @PathVariable 取。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一个符合 HTTP 语义的控制器',
       'import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/products")
public class ProductController {

    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping("/{id}")
    public ProductResponse get(@PathVariable long id) {
        return ProductResponse.from(productService.get(id));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ProductResponse create(@RequestBody @Valid CreateProductRequest req) {
        return ProductResponse.from(productService.create(req));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable long id) {
        productService.delete(id);
        return ResponseEntity.noContent().build();
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一个符合 HTTP 语义的控制器', body_md = 'import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/products")
public class ProductController {

    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping("/{id}")
    public ProductResponse get(@PathVariable long id) {
        return ProductResponse.from(productService.get(id));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ProductResponse create(@RequestBody @Valid CreateProductRequest req) {
        return ProductResponse.from(productService.create(req));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable long id) {
        productService.delete(id);
        return ResponseEntity.noContent().build();
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '映射冲突是启动期就能发现的问题：两个方法映射到同一个「路径 + 方法 + 消费类型」组合，Spring 会在启动时抛 ambiguous mapping 而不是运行时随机命中，这是好事。但有一类冲突它发现不了——路径变量与固定路径混用，比如 /api/products/latest 和 /api/products/{id}，两者都能匹配 /api/products/latest，Spring 会优先选更具体的固定路径，可一旦有人把 id 写成字符串就会走进 get 方法然后转换失败。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '映射冲突是启动期就能发现的问题：两个方法映射到同一个「路径 + 方法 + 消费类型」组合，Spring 会在启动时抛 ambiguous mapping 而不是运行时随机命中，这是好事。但有一类冲突它发现不了——路径变量与固定路径混用，比如 /api/products/latest 和 /api/products/{id}，两者都能匹配 /api/products/latest，Spring 会优先选更具体的固定路径，可一旦有人把 id 写成字符串就会走进 get 方法然后转换失败。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常用映射注解对照',
       '| 注解 | 等价写法 | 语义 | 幂等 |
| --- | --- | --- | --- |
| @GetMapping | @RequestMapping(method = GET) | 读取资源 | 是 |
| @PostMapping | @RequestMapping(method = POST) | 创建资源 | 否 |
| @PutMapping | @RequestMapping(method = PUT) | 整体替换 | 是 |
| @PatchMapping | @RequestMapping(method = PATCH) | 局部更新 | 否 |
| @DeleteMapping | @RequestMapping(method = DELETE) | 删除资源 | 是 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用映射注解对照', body_md = '| 注解 | 等价写法 | 语义 | 幂等 |
| --- | --- | --- | --- |
| @GetMapping | @RequestMapping(method = GET) | 读取资源 | 是 |
| @PostMapping | @RequestMapping(method = POST) | 创建资源 | 否 |
| @PutMapping | @RequestMapping(method = PUT) | 整体替换 | 是 |
| @PatchMapping | @RequestMapping(method = PATCH) | 局部更新 | 否 |
| @DeleteMapping | @RequestMapping(method = DELETE) | 删除资源 | 是 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '控制器只做三件事',
       '接收与校验参数、调用服务、组装响应。业务判断、事务、远程调用都不该出现在控制器里。控制器一胖，最先出问题的是测试：想验证一条业务规则，却要构造整个 MVC 环境。把逻辑下沉到 Service 后，控制器的单测只剩「参数有没有正确传给服务」这一件事。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '控制器只做三件事', body_md = '接收与校验参数、调用服务、组装响应。业务判断、事务、远程调用都不该出现在控制器里。控制器一胖，最先出问题的是测试：想验证一条业务规则，却要构造整个 MVC 环境。把逻辑下沉到 Service 后，控制器的单测只剩「参数有没有正确传给服务」这一件事。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-restcontroller') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Spring MVC 的核心是前端控制器 DispatcherServlet：所有请求先到它这里，由它分派给具体的处理器。链路是：Servlet 容器（Tomcat）→ Filter 链 → DispatcherServlet → HandlerMapping 找到处理方法 → HandlerAdapter 执行（期间做参数解析、数据绑定、校验）→ 返回值经 HttpMessageConverter 写出 → 异常则走 HandlerExceptionResolver。把这条链记住，排查问题时就能判断「值在哪一步丢的」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Spring MVC 的核心是前端控制器 DispatcherServlet：所有请求先到它这里，由它分派给具体的处理器。链路是：Servlet 容器（Tomcat）→ Filter 链 → DispatcherServlet → HandlerMapping 找到处理方法 → HandlerAdapter 执行（期间做参数解析、数据绑定、校验）→ 返回值经 HttpMessageConverter 写出 → 异常则走 HandlerExceptionResolver。把这条链记住，排查问题时就能判断「值在哪一步丢的」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, '一次 HTTP 请求在 Spring MVC 里的流转',
       'spring-mvc-request-flow', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = '一次 HTTP 请求在 Spring MVC 里的流转', body_md = 'spring-mvc-request-flow'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '几个容易混淆的点。Filter 是 Servlet 规范的东西，拿不到控制器方法的信息，但能包住整个请求包括静态资源；Interceptor 是 Spring MVC 的，能拿到 HandlerMethod，适合做鉴权、日志、耗时统计；AOP 切的是 Bean 方法，连非 Web 调用也会被切。三者顺序是 Filter → Interceptor → AOP → Controller。另一个点：@RequestBody 的解析发生在 HandlerAdapter 内部，如果 JSON 格式错，异常在进入方法体之前就抛了，所以方法里的 try-catch 抓不到它，必须用 @RestControllerAdvice 处理。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '几个容易混淆的点。Filter 是 Servlet 规范的东西，拿不到控制器方法的信息，但能包住整个请求包括静态资源；Interceptor 是 Spring MVC 的，能拿到 HandlerMethod，适合做鉴权、日志、耗时统计；AOP 切的是 Bean 方法，连非 Web 调用也会被切。三者顺序是 Filter → Interceptor → AOP → Controller。另一个点：@RequestBody 的解析发生在 HandlerAdapter 内部，如果 JSON 格式错，异常在进入方法体之前就抛了，所以方法里的 try-catch 抓不到它，必须用 @RestControllerAdvice 处理。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '链路各环节能拿到什么',
       '| 环节 | 能拿到请求 | 能拿到处理方法 | 能改响应体 | 典型用途 |
| --- | --- | --- | --- | --- |
| Filter | 是（原始 Servlet 请求） | 否 | 可以包装 | 编码、跨域、全链路 TraceId |
| Interceptor | 是 | 是（HandlerMethod） | 否 | 登录校验、接口耗时 |
| AOP | 否 | 否（只有方法签名与参数） | 否 | 事务、缓存、审计日志 |
| Controller | 是（已解析的参数） | 就是自己 | 是 | 业务编排 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '链路各环节能拿到什么', body_md = '| 环节 | 能拿到请求 | 能拿到处理方法 | 能改响应体 | 典型用途 |
| --- | --- | --- | --- | --- |
| Filter | 是（原始 Servlet 请求） | 否 | 可以包装 | 编码、跨域、全链路 TraceId |
| Interceptor | 是 | 是（HandlerMethod） | 否 | 登录校验、接口耗时 |
| AOP | 否 | 否（只有方法签名与参数） | 否 | 事务、缓存、审计日志 |
| Controller | 是（已解析的参数） | 就是自己 | 是 | 业务编排 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '404 与 405 的定位思路',
       '404 说明 HandlerMapping 没找到匹配：先确认类上的 @RequestMapping 前缀、方法上的路径、以及是否被 context-path 影响。405 说明路径匹配上了但方法不允许：常见于只写了 @PostMapping 却用 GET 调，或者网关层把方法改写了。两者都不会进你的控制器，所以打日志要在 Filter 或 Interceptor 层做，控制器里的日志看不到它们。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '404 与 405 的定位思路', body_md = '404 说明 HandlerMapping 没找到匹配：先确认类上的 @RequestMapping 前缀、方法上的路径、以及是否被 context-path 影响。405 说明路径匹配上了但方法不允许：常见于只写了 @PostMapping 却用 GET 调，或者网关层把方法改写了。两者都不会进你的控制器，所以打日志要在 Filter 或 Interceptor 层做，控制器里的日志看不到它们。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-dispatcher-servlet') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Spring 的参数绑定靠一组 HandlerMethodArgumentResolver：@RequestParam 取查询串，@PathVariable 取路径片段，@RequestBody 交给 Jackson 反序列化请求体，@RequestHeader 取请求头，不带注解的简单类型按名字匹配，复杂对象则按字段名逐个绑定（表单场景）。绑定失败会抛 BindException 或 MethodArgumentNotValidException，都是 400 的来源。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Spring 的参数绑定靠一组 HandlerMethodArgumentResolver：@RequestParam 取查询串，@PathVariable 取路径片段，@RequestBody 交给 Jackson 反序列化请求体，@RequestHeader 取请求头，不带注解的简单类型按名字匹配，复杂对象则按字段名逐个绑定（表单场景）。绑定失败会抛 BindException 或 MethodArgumentNotValidException，都是 400 的来源。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '带校验的请求对象',
       'import jakarta.validation.constraints.*;

public record CreateProductRequest(
        @NotBlank @Size(max = 64) String name,
        @NotNull @Positive Long priceCents,
        @Min(0) @Max(9999) int stock,
        @Pattern(regexp = "^[A-Z]{2}-[0-9]{4}$") String sku) {
}

// 控制器方法上必须加 @Valid（或 @Validated）才会触发校验
// @PostMapping public ProductResponse create(@RequestBody @Valid CreateProductRequest req)

// 查询参数用对象接收时，校验要写在类上再配 @Validated
// public record PageQuery(@Min(1) int page, @Max(100) int size) {}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '带校验的请求对象', body_md = 'import jakarta.validation.constraints.*;

public record CreateProductRequest(
        @NotBlank @Size(max = 64) String name,
        @NotNull @Positive Long priceCents,
        @Min(0) @Max(9999) int stock,
        @Pattern(regexp = "^[A-Z]{2}-[0-9]{4}$") String sku) {
}

// 控制器方法上必须加 @Valid（或 @Validated）才会触发校验
// @PostMapping public ProductResponse create(@RequestBody @Valid CreateProductRequest req)

// 查询参数用对象接收时，校验要写在类上再配 @Validated
// public record PageQuery(@Min(1) int page, @Max(100) int size) {}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '三个高频坑。第一，@Valid 漏写，注解全白写，请求照常进业务层。第二，分组校验没配 @Validated(Group.class)，导致「创建时必填、更新时选填」的字段在更新接口上仍然报错。第三，字符串到日期的转换：默认只认 ISO 格式，前端传 2026/12/01 会直接 400，要么加 @DateTimeFormat(pattern = "yyyy/MM/dd")，要么在全局配 Converter。另外 @RequestParam 的 required 默认是 true，可选参数必须显式写 required = false 或给 defaultValue。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '三个高频坑。第一，@Valid 漏写，注解全白写，请求照常进业务层。第二，分组校验没配 @Validated(Group.class)，导致「创建时必填、更新时选填」的字段在更新接口上仍然报错。第三，字符串到日期的转换：默认只认 ISO 格式，前端传 2026/12/01 会直接 400，要么加 @DateTimeFormat(pattern = "yyyy/MM/dd")，要么在全局配 Converter。另外 @RequestParam 的 required 默认是 true，可选参数必须显式写 required = false 或给 defaultValue。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常用校验注解',
       '| 注解 | 作用对象 | 说明 |
| --- | --- | --- |
| @NotNull / @Null | 任意 | 只判 null，空字符串算通过 |
| @NotEmpty | 字符串、集合 | 长度大于 0 |
| @NotBlank | 字符串 | 去空格后非空 |
| @Size(min, max) | 字符串、集合、数组 | 长度区间 |
| @Min / @Max | 数值 | 闭区间边界 |
| @Pattern | 字符串 | 正则匹配，注意 Java 里反斜杠要双写 |
| @Email | 字符串 | 宽松的邮箱格式校验 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用校验注解', body_md = '| 注解 | 作用对象 | 说明 |
| --- | --- | --- |
| @NotNull / @Null | 任意 | 只判 null，空字符串算通过 |
| @NotEmpty | 字符串、集合 | 长度大于 0 |
| @NotBlank | 字符串 | 去空格后非空 |
| @Size(min, max) | 字符串、集合、数组 | 长度区间 |
| @Min / @Max | 数值 | 闭区间边界 |
| @Pattern | 字符串 | 正则匹配，注意 Java 里反斜杠要双写 |
| @Email | 字符串 | 宽松的邮箱格式校验 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '校验错误要一次性返回',
       '默认异常里只带第一条或全部错误，取决于你怎么取。推荐在统一异常处理里把 BindingResult 的所有字段错误收集成 {field, message} 列表返回，前端才能一次性标红所有输入框。只回第一条会导致用户改一个提交一次，体验很差。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '校验错误要一次性返回', body_md = '默认异常里只带第一条或全部错误，取决于你怎么取。推荐在统一异常处理里把 BindingResult 的所有字段错误收集成 {field, message} 列表返回，前端才能一次性标红所有输入框。只回第一条会导致用户改一个提交一次，体验很差。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-param-binding') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '统一响应体要解决的是「前端怎么判断这次调用成不成功」。业界有两条路：一条是 HTTP 状态码表达结果、body 只放业务数据（RESTful 派）；另一条是状态码永远 200、body 里放 code 字段（业务码派）。两条都能用，最怕的是混着来——有的接口失败回 200 + code，有的回 500，前端就得写两套判断。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '统一响应体要解决的是「前端怎么判断这次调用成不成功」。业界有两条路：一条是 HTTP 状态码表达结果、body 只放业务数据（RESTful 派）；另一条是状态码永远 200、body 里放 code 字段（业务码派）。两条都能用，最怕的是混着来——有的接口失败回 200 + code，有的回 500，前端就得写两套判断。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '泛型响应体',
       'public record ApiResponse<T>(int code, String message, T data) {

    public static <T> ApiResponse<T> ok(T data) {
        return new ApiResponse<>(0, "ok", data);
    }

    public static ApiResponse<Void> fail(int code, String message) {
        return new ApiResponse<>(code, message, null);
    }
}

// 分页数据单独建模，别把 list 和 total 平铺进 data
public record PageResult<T>(List<T> items, long total, int page, int size) {

    public static <T> PageResult<T> of(Page<T> page) {
        return new PageResult<>(page.getContent(), page.getTotalElements(),
                page.getNumber() + 1, page.getSize());
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '泛型响应体', body_md = 'public record ApiResponse<T>(int code, String message, T data) {

    public static <T> ApiResponse<T> ok(T data) {
        return new ApiResponse<>(0, "ok", data);
    }

    public static ApiResponse<Void> fail(int code, String message) {
        return new ApiResponse<>(code, message, null);
    }
}

// 分页数据单独建模，别把 list 和 total 平铺进 data
public record PageResult<T>(List<T> items, long total, int page, int size) {

    public static <T> PageResult<T> of(Page<T> page) {
        return new PageResult<>(page.getContent(), page.getTotalElements(),
                page.getNumber() + 1, page.getSize());
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '选型建议：对外 API 用 HTTP 状态码 + 简洁 body，让网关、监控、SDK 都能按标准语义处理；内部前后端项目用 200 + 业务码更省事，因为前端拦截器能统一弹提示。但无论选哪种，必须做到「一个项目只有一种」并由统一异常处理器兜底，否则总会出现某个接口忘了包 ApiResponse 直接返回裸对象，前端解析报错。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '选型建议：对外 API 用 HTTP 状态码 + 简洁 body，让网关、监控、SDK 都能按标准语义处理；内部前后端项目用 200 + 业务码更省事，因为前端拦截器能统一弹提示。但无论选哪种，必须做到「一个项目只有一种」并由统一异常处理器兜底，否则总会出现某个接口忘了包 ApiResponse 直接返回裸对象，前端解析报错。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '状态码与业务码的分工',
       '| 场景 | HTTP 状态码 | 业务码 | 说明 |
| --- | --- | --- | --- |
| 成功 | 200 / 201 | 0 | 创建成功用 201 更准确 |
| 参数错误 | 400 | 1001 | 校验失败、格式不对 |
| 未登录 | 401 | 2001 | 需要重新登录 |
| 无权限 | 403 | 2003 | 已登录但没资格 |
| 资源不存在 | 404 | 3001 | 按 id 查不到 |
| 业务规则冲突 | 409 或 422 | 4001 | 库存不足、状态不允许 |
| 服务端异常 | 500 | 9001 | 不要暴露堆栈 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '状态码与业务码的分工', body_md = '| 场景 | HTTP 状态码 | 业务码 | 说明 |
| --- | --- | --- | --- |
| 成功 | 200 / 201 | 0 | 创建成功用 201 更准确 |
| 参数错误 | 400 | 1001 | 校验失败、格式不对 |
| 未登录 | 401 | 2001 | 需要重新登录 |
| 无权限 | 403 | 2003 | 已登录但没资格 |
| 资源不存在 | 404 | 3001 | 按 id 查不到 |
| 业务规则冲突 | 409 或 422 | 4001 | 库存不足、状态不允许 |
| 服务端异常 | 500 | 9001 | 不要暴露堆栈 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '错误消息别直接抛给用户',
       '给前端的 message 要能直接展示，给日志的堆栈要完整。所以异常里要区分「用户可读文案」和「技术细节」：业务异常带中文文案，系统异常统一回「服务繁忙，请稍后重试」，真实原因写日志并用 traceId 关联。否则用户会看到 NullPointerException，既不安全也没法排查。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '错误消息别直接抛给用户', body_md = '给前端的 message 要能直接展示，给日志的堆栈要完整。所以异常里要区分「用户可读文案」和「技术细节」：业务异常带中文文案，系统异常统一回「服务繁忙，请稍后重试」，真实原因写日志并用 traceId 关联。否则用户会看到 NullPointerException，既不安全也没法排查。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-response-envelope') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '@RestControllerAdvice + @ExceptionHandler 是集中处理异常的地方。它的价值不只是「少写 try-catch」，而是把「什么异常对应什么状态码、什么文案」变成一份可审查的映射表。没有它，每个控制器各自 catch，同一个业务错误在不同接口返回不同结构，前端无法统一处理。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '@RestControllerAdvice + @ExceptionHandler 是集中处理异常的地方。它的价值不只是「少写 try-catch」，而是把「什么异常对应什么状态码、什么文案」变成一份可审查的映射表。没有它，每个控制器各自 catch，同一个业务错误在不同接口返回不同结构，前端无法统一处理。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一份能落地的异常处理器',
       'import org.springframework.http.HttpStatus;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(BizException.class)
    public ResponseEntity<ApiResponse<Void>> handleBiz(BizException e) {
        return ResponseEntity.status(e.getStatus())
                .body(ApiResponse.fail(e.getCode(), e.getMessage()));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiResponse<List<FieldError>>> handleInvalid(
            MethodArgumentNotValidException e) {
        List<FieldError> errors = e.getBindingResult().getFieldErrors().stream()
                .map(f -> new FieldError(f.getField(), f.getDefaultMessage()))
                .toList();
        return ResponseEntity.badRequest()
                .body(new ApiResponse<>(1001, "参数校验失败", errors));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiResponse<Void>> handleUnknown(Exception e, HttpServletRequest req) {
        String traceId = MDC.get("traceId");
        log.error("unhandled exception, traceId={}, uri={}", traceId, req.getRequestURI(), e);
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(ApiResponse.fail(9001, "服务繁忙，请稍后重试（" + traceId + "）"));
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一份能落地的异常处理器', body_md = 'import org.springframework.http.HttpStatus;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(BizException.class)
    public ResponseEntity<ApiResponse<Void>> handleBiz(BizException e) {
        return ResponseEntity.status(e.getStatus())
                .body(ApiResponse.fail(e.getCode(), e.getMessage()));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiResponse<List<FieldError>>> handleInvalid(
            MethodArgumentNotValidException e) {
        List<FieldError> errors = e.getBindingResult().getFieldErrors().stream()
                .map(f -> new FieldError(f.getField(), f.getDefaultMessage()))
                .toList();
        return ResponseEntity.badRequest()
                .body(new ApiResponse<>(1001, "参数校验失败", errors));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiResponse<Void>> handleUnknown(Exception e, HttpServletRequest req) {
        String traceId = MDC.get("traceId");
        log.error("unhandled exception, traceId={}, uri={}", traceId, req.getRequestURI(), e);
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(ApiResponse.fail(9001, "服务繁忙，请稍后重试（" + traceId + "）"));
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '顺序很关键：Spring 会挑「最具体」的处理器，所以 Exception.class 那条必须兜底但不会抢走 BizException。真正的坑在四处。第一，处理器自己抛异常（比如序列化失败）会掉进容器默认错误页，返回 HTML，前端解析崩。第二，被 catch 后状态码丢失，全变 200，监控看不到错误率。第三，ResponseStatusException 与自定义异常同时存在时优先级要捋清。第四，Filter 层抛出的异常进不了 @RestControllerAdvice，因为那时还没到 DispatcherServlet，要用 HandlerExceptionResolver 或 Filter 内自行包装。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '顺序很关键：Spring 会挑「最具体」的处理器，所以 Exception.class 那条必须兜底但不会抢走 BizException。真正的坑在四处。第一，处理器自己抛异常（比如序列化失败）会掉进容器默认错误页，返回 HTML，前端解析崩。第二，被 catch 后状态码丢失，全变 200，监控看不到错误率。第三，ResponseStatusException 与自定义异常同时存在时优先级要捋清。第四，Filter 层抛出的异常进不了 @RestControllerAdvice，因为那时还没到 DispatcherServlet，要用 HandlerExceptionResolver 或 Filter 内自行包装。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '异常与处理位置',
       '| 异常来源 | 能否被 @RestControllerAdvice 捕获 | 兜底方案 |
| --- | --- | --- |
| 控制器方法体 | 能 | — |
| 参数绑定、JSON 反序列化 | 能 | — |
| 拦截器 preHandle | 能 | — |
| Filter 内 | 不能 | Filter 自己 try-catch 写响应 |
| 异步线程、定时任务 | 不能 | 线程内自行捕获或配 AsyncUncaughtExceptionHandler |
| 响应写出阶段 | 不能 | 只能记日志，连接已提交 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '异常与处理位置', body_md = '| 异常来源 | 能否被 @RestControllerAdvice 捕获 | 兜底方案 |
| --- | --- | --- |
| 控制器方法体 | 能 | — |
| 参数绑定、JSON 反序列化 | 能 | — |
| 拦截器 preHandle | 能 | — |
| Filter 内 | 不能 | Filter 自己 try-catch 写响应 |
| 异步线程、定时任务 | 不能 | 线程内自行捕获或配 AsyncUncaughtExceptionHandler |
| 响应写出阶段 | 不能 | 只能记日志，连接已提交 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别用异常做流程控制',
       '「查不到就抛 NotFoundException」在对外接口层是合理的语义表达，但在内部循环里用异常跳出是性能灾难：构造异常要抓栈，成本是普通返回的千倍。批量查询时用返回空集合，不要每条记录抛一次。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别用异常做流程控制', body_md = '「查不到就抛 NotFoundException」在对外接口层是合理的语义表达，但在内部循环里用异常跳出是性能灾难：构造异常要抓栈，成本是普通返回的千倍。批量查询时用返回空集合，不要每条记录抛一次。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-exception-handler') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Spring Boot 默认用 Jackson。序列化看似透明，实则决定了三件事：字段名（驼峰转下划线还是保持原样）、空值是否输出、日期怎么表示。这三件事不统一，前端就要为每个接口写特例。最佳实践是全局配置一次，实体类上再用注解做局部覆盖。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Spring Boot 默认用 Jackson。序列化看似透明，实则决定了三件事：字段名（驼峰转下划线还是保持原样）、空值是否输出、日期怎么表示。这三件事不统一，前端就要为每个接口写特例。最佳实践是全局配置一次，实体类上再用注解做局部覆盖。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '全局序列化配置',
       'spring:
  jackson:
    default-property-inclusion: non_null   # 不输出 null 字段
    serialization:
      write-dates-as-timestamps: false     # 日期用 ISO-8601 而不是时间戳
      fail-on-empty-beans: false
    deserialization:
      fail-on-unknown-properties: false    # 前端多传字段不报错
    time-zone: Asia/Shanghai', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '全局序列化配置', body_md = 'spring:
  jackson:
    default-property-inclusion: non_null   # 不输出 null 字段
    serialization:
      write-dates-as-timestamps: false     # 日期用 ISO-8601 而不是时间戳
      fail-on-empty-beans: false
    deserialization:
      fail-on-unknown-properties: false    # 前端多传字段不报错
    time-zone: Asia/Shanghai'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '字段裁剪比配置更重要。实体直接返回会带来两个问题：泄露内部字段（密码哈希、手机号、内部状态机），以及循环引用（订单里有用户、用户里有订单列表，序列化直接栈溢出）。正确做法是请求和响应各用一套 DTO，实体永不出控制器；必须复用实体时，用 @JsonIgnore 屏蔽敏感字段，用 @JsonView 或 @JsonInclude 做多场景裁剪。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '字段裁剪比配置更重要。实体直接返回会带来两个问题：泄露内部字段（密码哈希、手机号、内部状态机），以及循环引用（订单里有用户、用户里有订单列表，序列化直接栈溢出）。正确做法是请求和响应各用一套 DTO，实体永不出控制器；必须复用实体时，用 @JsonIgnore 屏蔽敏感字段，用 @JsonView 或 @JsonInclude 做多场景裁剪。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常用 Jackson 注解',
       '| 注解 | 位置 | 用途 |
| --- | --- | --- |
| @JsonProperty | 字段 | 指定序列化名，适配前端命名习惯 |
| @JsonIgnore | 字段 | 双向忽略，敏感字段必加 |
| @JsonFormat | 字段 | 日期格式与时区 |
| @JsonInclude | 类或字段 | 控制 null、空集合是否输出 |
| @JsonView | 类与字段 | 同一实体按场景输出不同字段 |
| @JsonManagedReference / @JsonBackReference | 关联字段 | 打断双向关联的循环 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用 Jackson 注解', body_md = '| 注解 | 位置 | 用途 |
| --- | --- | --- |
| @JsonProperty | 字段 | 指定序列化名，适配前端命名习惯 |
| @JsonIgnore | 字段 | 双向忽略，敏感字段必加 |
| @JsonFormat | 字段 | 日期格式与时区 |
| @JsonInclude | 类或字段 | 控制 null、空集合是否输出 |
| @JsonView | 类与字段 | 同一实体按场景输出不同字段 |
| @JsonManagedReference / @JsonBackReference | 关联字段 | 打断双向关联的循环 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'Long 型 id 会被 JS 精度吃掉',
       'JavaScript 的 Number 只有 53 位安全整数，雪花算法生成的 19 位 Long 传到前端会变成近似值，再传回来就查不到数据。最省事的解法是全局把 Long 序列化成字符串（Jackson 配 ToStringSerializer），或者前端统一用字符串接收 id。这个问题在测试环境用自增 id 时完全不会暴露，上线才炸。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'Long 型 id 会被 JS 精度吃掉', body_md = 'JavaScript 的 Number 只有 53 位安全整数，雪花算法生成的 19 位 Long 传到前端会变成近似值，再传回来就查不到数据。最省事的解法是全局把 Long 序列化成字符串（Jackson 配 ToStringSerializer），或者前端统一用字符串接收 id。这个问题在测试环境用自增 id 时完全不会暴露，上线才炸。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-json-serialization') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '三者都能「在处理请求前后插一段逻辑」，但作用范围完全不同，选错位置会让功能半残。判断标准只有一条：这段逻辑需要什么信息。只需要原始 HTTP 请求就用 Filter；需要知道是哪个控制器方法、哪个注解就用 Interceptor；需要在 Service 层复用、与 HTTP 无关就用 AOP。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '三者都能「在处理请求前后插一段逻辑」，但作用范围完全不同，选错位置会让功能半残。判断标准只有一条：这段逻辑需要什么信息。只需要原始 HTTP 请求就用 Filter；需要知道是哪个控制器方法、哪个注解就用 Interceptor；需要在 Service 层复用、与 HTTP 无关就用 AOP。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '拦截器实现接口耗时统计',
       'import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.web.servlet.HandlerInterceptor;

public class TimingInterceptor implements HandlerInterceptor {

    private static final String START = "req.start";

    @Override
    public boolean preHandle(HttpServletRequest req, HttpServletResponse resp, Object handler) {
        req.setAttribute(START, System.nanoTime());
        return true;   // 返回 false 直接中断，不会进控制器
    }

    @Override
    public void afterCompletion(HttpServletRequest req, HttpServletResponse resp,
                                Object handler, Exception ex) {
        long costMs = (System.nanoTime() - (long) req.getAttribute(START)) / 1_000_000;
        if (costMs > 500) {
            log.warn("slow request {} {} {}ms", req.getMethod(), req.getRequestURI(), costMs);
        }
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '拦截器实现接口耗时统计', body_md = 'import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.web.servlet.HandlerInterceptor;

public class TimingInterceptor implements HandlerInterceptor {

    private static final String START = "req.start";

    @Override
    public boolean preHandle(HttpServletRequest req, HttpServletResponse resp, Object handler) {
        req.setAttribute(START, System.nanoTime());
        return true;   // 返回 false 直接中断，不会进控制器
    }

    @Override
    public void afterCompletion(HttpServletRequest req, HttpServletResponse resp,
                                Object handler, Exception ex) {
        long costMs = (System.nanoTime() - (long) req.getAttribute(START)) / 1_000_000;
        if (costMs > 500) {
            log.warn("slow request {} {} {}ms", req.getMethod(), req.getRequestURI(), costMs);
        }
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '注册拦截器要通过 WebMvcConfigurer 的 addInterceptors，并显式写 includePathPatterns 与 excludePathPatterns——不写 include 等于对所有路径生效，很容易把健康检查、静态资源、Swagger 文档也拦下来。另一个细节：preHandle 抛异常不会走 afterCompletion，但会走 afterCompletion 的异常版本吗？不会，异常直接交给异常解析器，所以计时要用 try-finally 或在 afterCompletion 里判空。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '注册拦截器要通过 WebMvcConfigurer 的 addInterceptors，并显式写 includePathPatterns 与 excludePathPatterns——不写 include 等于对所有路径生效，很容易把健康检查、静态资源、Swagger 文档也拦下来。另一个细节：preHandle 抛异常不会走 afterCompletion，但会走 afterCompletion 的异常版本吗？不会，异常直接交给异常解析器，所以计时要用 try-finally 或在 afterCompletion 里判空。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '按需求选位置',
       '| 需求 | Filter | Interceptor | AOP |
| --- | --- | --- | --- |
| 读取并修改原始请求体 | 是 | 否（流已被读） | 否 |
| 需要 HandlerMethod 或注解 | 否 | 是 | 是（方法上的注解） |
| 覆盖静态资源与 404 | 是 | 否 | 否 |
| 在 Service 方法上复用 | 否 | 否 | 是 |
| 改变响应头/状态码 | 是 | 部分 | 否 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '按需求选位置', body_md = '| 需求 | Filter | Interceptor | AOP |
| --- | --- | --- | --- |
| 读取并修改原始请求体 | 是 | 否（流已被读） | 否 |
| 需要 HandlerMethod 或注解 | 否 | 是 | 是（方法上的注解） |
| 覆盖静态资源与 404 | 是 | 否 | 否 |
| 在 Service 方法上复用 | 否 | 否 | 是 |
| 改变响应头/状态码 | 是 | 部分 | 否 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'Filter 里读 body 会把它读空',
       '请求体是流，只能读一次。在 Filter 里为了打日志读 body，控制器就再也拿不到了（表现为 @RequestBody 为 null 或 JSON 解析失败）。要用 ContentCachingRequestWrapper 包一层再读，它会缓存已读内容供后续重复读取。这个坑在加「请求日志」功能时几乎人人踩一次。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'Filter 里读 body 会把它读空', body_md = '请求体是流，只能读一次。在 Filter 里为了打日志读 body，控制器就再也拿不到了（表现为 @RequestBody 为 null 或 JSON 解析失败）。要用 ContentCachingRequestWrapper 包一层再读，它会缓存已读内容供后续重复读取。这个坑在加「请求日志」功能时几乎人人踩一次。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-filter-interceptor-aop') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '浏览器的同源策略规定：协议、域名、端口三者任一不同即为跨域，跨域的 XHR / fetch 默认被拦。CORS 是服务端主动声明「我允许哪些来源访问」的机制，通过响应头实现。关键点：预检请求（OPTIONS）不带 Cookie，也不带业务参数，所以鉴权逻辑不能拦它。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '浏览器的同源策略规定：协议、域名、端口三者任一不同即为跨域，跨域的 XHR / fetch 默认被拦。CORS 是服务端主动声明「我允许哪些来源访问」的机制，通过响应头实现。关键点：预检请求（OPTIONS）不带 Cookie，也不带业务参数，所以鉴权逻辑不能拦它。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', 'CORS 配置',
       'import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
                .allowedOriginPatterns("https://app.example.com", "http://localhost:[*]")
                .allowedMethods("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS")
                .allowedHeaders("*")
                .exposedHeaders("X-Trace-Id")
                .allowCredentials(true)
                .maxAge(3600);
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = 'CORS 配置', body_md = 'import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
                .allowedOriginPatterns("https://app.example.com", "http://localhost:[*]")
                .allowedMethods("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS")
                .allowedHeaders("*")
                .exposedHeaders("X-Trace-Id")
                .allowCredentials(true)
                .maxAge(3600);
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '三个高频错误。第一，allowedOrigins("*") 与 allowCredentials(true) 不能同时用，浏览器会拒绝——正确写法是 allowedOriginPatterns 列具体来源。第二，只配了后端没配网关，请求先到 Nginx 被拦掉，或者 Nginx 把 Origin 头丢了导致后端判定为不允许。第三，前端在开发环境用 Vite 代理绕过了跨域，上线后才发现没配 CORS，这种「本地正常线上报错」的问题最费时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '三个高频错误。第一，allowedOrigins("*") 与 allowCredentials(true) 不能同时用，浏览器会拒绝——正确写法是 allowedOriginPatterns 列具体来源。第二，只配了后端没配网关，请求先到 Nginx 被拦掉，或者 Nginx 把 Origin 头丢了导致后端判定为不允许。第三，前端在开发环境用 Vite 代理绕过了跨域，上线后才发现没配 CORS，这种「本地正常线上报错」的问题最费时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '安全响应头清单',
       '| 响应头 | 建议值 | 作用 |
| --- | --- | --- |
| X-Content-Type-Options | nosniff | 禁止浏览器猜测类型 |
| X-Frame-Options | DENY | 防点击劫持（内嵌场景用 SAMEORIGIN） |
| Referrer-Policy | strict-origin-when-cross-origin | 控制来源信息泄露 |
| Content-Security-Policy | default-src self | 限制脚本与资源来源 |
| Strict-Transport-Security | max-age=31536000 | 强制 HTTPS（仅 HTTPS 下生效） |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '安全响应头清单', body_md = '| 响应头 | 建议值 | 作用 |
| --- | --- | --- |
| X-Content-Type-Options | nosniff | 禁止浏览器猜测类型 |
| X-Frame-Options | DENY | 防点击劫持（内嵌场景用 SAMEORIGIN） |
| Referrer-Policy | strict-origin-when-cross-origin | 控制来源信息泄露 |
| Content-Security-Policy | default-src self | 限制脚本与资源来源 |
| Strict-Transport-Security | max-age=31536000 | 强制 HTTPS（仅 HTTPS 下生效） |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '预检缓存能省一半请求',
       'maxAge 让浏览器在指定秒数内复用预检结果，否则每个非简单请求前都要多一次 OPTIONS，移动端高延迟下这是实打实的几百毫秒。但改了 CORS 策略后浏览器仍用旧缓存，调试时会怀疑「改了没生效」，先清缓存或用无痕窗口验证。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '预检缓存能省一半请求', body_md = 'maxAge 让浏览器在指定秒数内复用预检结果，否则每个非简单请求前都要多一次 OPTIONS，移动端高延迟下这是实打实的几百毫秒。但改了 CORS 策略后浏览器仍用旧缓存，调试时会怀疑「改了没生效」，先清缓存或用无痕窗口验证。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-cors-headers') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '线上排障的第一步不是看代码，而是把一次请求的完整路径串起来。做法是给每个进入系统的请求分配一个 TraceId，放进 MDC，让这一条线程打出的所有日志都自动带上它。日志格式里加 %X{traceId} 即可，业务代码不用改一行。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '线上排障的第一步不是看代码，而是把一次请求的完整路径串起来。做法是给每个进入系统的请求分配一个 TraceId，放进 MDC，让这一条线程打出的所有日志都自动带上它。日志格式里加 %X{traceId} 即可，业务代码不用改一行。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', 'TraceId 过滤器',
       'import org.slf4j.MDC;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
public class TraceIdFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse resp,
                                    FilterChain chain) throws IOException, ServletException {
        String traceId = req.getHeader("X-Trace-Id");
        if (traceId == null || traceId.isBlank()) {
            traceId = UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        }
        MDC.put("traceId", traceId);
        resp.setHeader("X-Trace-Id", traceId);
        try {
            chain.doFilter(req, resp);
        } finally {
            MDC.remove("traceId");   // 线程池复用，必须清理
        }
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = 'TraceId 过滤器', body_md = 'import org.slf4j.MDC;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
public class TraceIdFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse resp,
                                    FilterChain chain) throws IOException, ServletException {
        String traceId = req.getHeader("X-Trace-Id");
        if (traceId == null || traceId.isBlank()) {
            traceId = UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        }
        MDC.put("traceId", traceId);
        resp.setHeader("X-Trace-Id", traceId);
        try {
            chain.doFilter(req, resp);
        } finally {
            MDC.remove("traceId");   // 线程池复用，必须清理
        }
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '两个细节决定这套机制能不能用。第一，finally 里必须 MDC.remove，否则线程池复用线程时会把上一个请求的 TraceId 带给下一个，日志串得莫名其妙。第二，异步线程不会继承 MDC（ThreadLocal），要么用 TaskDecorator 传递上下文，要么用阿里 TransmittableThreadLocal 一类的方案。日志级别也要分层：正常请求打 INFO 一行摘要（方法、路径、状态码、耗时），异常打 ERROR 带堆栈，请求与响应体只在 DEBUG 或采样时打，否则日志量会拖垮磁盘。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '两个细节决定这套机制能不能用。第一，finally 里必须 MDC.remove，否则线程池复用线程时会把上一个请求的 TraceId 带给下一个，日志串得莫名其妙。第二，异步线程不会继承 MDC（ThreadLocal），要么用 TaskDecorator 传递上下文，要么用阿里 TransmittableThreadLocal 一类的方案。日志级别也要分层：正常请求打 INFO 一行摘要（方法、路径、状态码、耗时），异常打 ERROR 带堆栈，请求与响应体只在 DEBUG 或采样时打，否则日志量会拖垮磁盘。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '日志该记什么',
       '| 内容 | 级别 | 是否必记 | 说明 |
| --- | --- | --- | --- |
| 方法、路径、状态码、耗时 | INFO | 是 | 一行摘要，用于统计与慢请求发现 |
| TraceId | 全部 | 是 | 放到 MDC，格式里统一输出 |
| 入参与出参 | DEBUG | 采样 | 含敏感字段要先脱敏 |
| 异常堆栈 | ERROR | 是 | 必须带 TraceId 才能关联 |
| 用户标识 | INFO | 是 | 用内部 userId，不要记手机号与身份证 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '日志该记什么', body_md = '| 内容 | 级别 | 是否必记 | 说明 |
| --- | --- | --- | --- |
| 方法、路径、状态码、耗时 | INFO | 是 | 一行摘要，用于统计与慢请求发现 |
| TraceId | 全部 | 是 | 放到 MDC，格式里统一输出 |
| 入参与出参 | DEBUG | 采样 | 含敏感字段要先脱敏 |
| 异常堆栈 | ERROR | 是 | 必须带 TraceId 才能关联 |
| 用户标识 | INFO | 是 | 用内部 userId，不要记手机号与身份证 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '日志脱敏要落在输出层',
       '手机号、身份证、银行卡、密码这些字段，最稳的做法是在日志输出的 encoder 层做正则替换，而不是指望每个开发记得脱敏。因为总有一次会忘，而日志文件往往权限最松、流转最广。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '日志脱敏要落在输出层', body_md = '手机号、身份证、银行卡、密码这些字段，最稳的做法是在日志输出的 encoder 层做正则替换，而不是指望每个开发记得脱敏。因为总有一次会忘，而日志文件往往权限最松、流转最广。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-request-logging') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Spring 的数据访问抽象分三层：DataSource 管连接，JdbcTemplate 管「开连接、绑参数、关资源、转异常」，ORM 框架再往上管对象映射。理解 DataSource 比会用 JdbcTemplate 更重要，因为连接池配错会表现为「偶发超时」「连接泄漏」「压测上不去」，而代码看起来毫无问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Spring 的数据访问抽象分三层：DataSource 管连接，JdbcTemplate 管「开连接、绑参数、关资源、转异常」，ORM 框架再往上管对象映射。理解 DataSource 比会用 JdbcTemplate 更重要，因为连接池配错会表现为「偶发超时」「连接泄漏」「压测上不去」，而代码看起来毫无问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', 'HikariCP 关键参数',
       'spring:
  datasource:
    url: jdbc:mysql://db:3306/app?useUnicode=true&characterEncoding=utf8
    username: app
    password: change-me
    hikari:
      maximum-pool-size: 20          # 不是越大越好
      minimum-idle: 5
      connection-timeout: 3000       # 取连接超时，必须小于接口超时
      idle-timeout: 600000
      max-lifetime: 1700000          # 要比数据库 wait_timeout 小
      pool-name: app-pool', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = 'HikariCP 关键参数', body_md = 'spring:
  datasource:
    url: jdbc:mysql://db:3306/app?useUnicode=true&characterEncoding=utf8
    username: app
    password: change-me
    hikari:
      maximum-pool-size: 20          # 不是越大越好
      minimum-idle: 5
      connection-timeout: 3000       # 取连接超时，必须小于接口超时
      idle-timeout: 600000
      max-lifetime: 1700000          # 要比数据库 wait_timeout 小
      pool-name: app-pool'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'maximum-pool-size 的常见误区是「调大能提升并发」。数据库连接是重资源，每个连接占内存、占后端线程，池子过大反而让数据库在上下文切换上耗尽 CPU。经验公式是「CPU 核数 × 2 + 磁盘数」，多数业务 10~20 就够。真正的瓶颈通常是慢 SQL，不是连接数。max-lifetime 必须小于 MySQL 的 wait_timeout（默认 8 小时），否则会拿到被服务端单方面关闭的死连接，报 Communications link failure。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'maximum-pool-size 的常见误区是「调大能提升并发」。数据库连接是重资源，每个连接占内存、占后端线程，池子过大反而让数据库在上下文切换上耗尽 CPU。经验公式是「CPU 核数 × 2 + 磁盘数」，多数业务 10~20 就够。真正的瓶颈通常是慢 SQL，不是连接数。max-lifetime 必须小于 MySQL 的 wait_timeout（默认 8 小时），否则会拿到被服务端单方面关闭的死连接，报 Communications link failure。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '连接池参数速查',
       '| 参数 | 含义 | 配置原则 |
| --- | --- | --- |
| maximum-pool-size | 最大连接数 | 从 10 起压测，看数据库 CPU 而非盲目加大 |
| connection-timeout | 取连接等待上限 | 小于接口超时，快速失败 |
| idle-timeout | 空闲连接回收 | 小于 max-lifetime |
| max-lifetime | 连接最长存活 | 小于数据库 wait_timeout |
| leak-detection-threshold | 泄漏检测阈值 | 测试环境开 5 秒，生产慎用 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '连接池参数速查', body_md = '| 参数 | 含义 | 配置原则 |
| --- | --- | --- |
| maximum-pool-size | 最大连接数 | 从 10 起压测，看数据库 CPU 而非盲目加大 |
| connection-timeout | 取连接等待上限 | 小于接口超时，快速失败 |
| idle-timeout | 空闲连接回收 | 小于 max-lifetime |
| max-lifetime | 连接最长存活 | 小于数据库 wait_timeout |
| leak-detection-threshold | 泄漏检测阈值 | 测试环境开 5 秒，生产慎用 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先怀疑连接泄漏',
       '压测一段时间后接口全部超时、日志报「连接池已耗尽」，八成是某处拿了连接没关。打开 leak-detection-threshold 能在日志里指出泄漏的调用栈。用 JdbcTemplate 一般不会泄漏，手写 DriverManager.getConnection 或手动管理 Connection 才会。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先怀疑连接泄漏', body_md = '压测一段时间后接口全部超时、日志报「连接池已耗尽」，八成是某处拿了连接没关。打开 leak-detection-threshold 能在日志里指出泄漏的调用栈。用 JdbcTemplate 一般不会泄漏，手写 DriverManager.getConnection 或手动管理 Connection 才会。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-jdbc-datasource') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '@Transactional 靠 AOP 代理实现：调用方拿到的是代理对象，代理在方法前后开事务、提交或回滚。所有「事务不生效」的根因都指向同一件事——调用没有经过代理。记住这条，比背十条失效场景有用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '@Transactional 靠 AOP 代理实现：调用方拿到的是代理对象，代理在方法前后开事务、提交或回滚。所有「事务不生效」的根因都指向同一件事——调用没有经过代理。记住这条，比背十条失效场景有用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '事务的正确用法与自调用陷阱',
       '@Service
public class TransferService {

    private final AccountRepository repository;

    public TransferService(AccountRepository repository) {
        this.repository = repository;
    }

    @Transactional(rollbackFor = Exception.class)
    public void transfer(long from, long to, long cents) {
        repository.debit(from, cents);
        repository.credit(to, cents);
        // 受检异常默认不回滚，必须显式写 rollbackFor
    }

    // 反例：同类内调用，this.transfer 不经过代理，事务注解失效
    public void batchTransfer(List<TransferCmd> cmds) {
        for (TransferCmd cmd : cmds) {
            this.transfer(cmd.from(), cmd.to(), cmd.cents());
        }
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '事务的正确用法与自调用陷阱', body_md = '@Service
public class TransferService {

    private final AccountRepository repository;

    public TransferService(AccountRepository repository) {
        this.repository = repository;
    }

    @Transactional(rollbackFor = Exception.class)
    public void transfer(long from, long to, long cents) {
        repository.debit(from, cents);
        repository.credit(to, cents);
        // 受检异常默认不回滚，必须显式写 rollbackFor
    }

    // 反例：同类内调用，this.transfer 不经过代理，事务注解失效
    public void batchTransfer(List<TransferCmd> cmds) {
        for (TransferCmd cmd : cmds) {
            this.transfer(cmd.from(), cmd.to(), cmd.cents());
        }
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '失效场景清单：同类内部调用（最常见）、方法不是 public（Spring 5 后部分场景支持，但别赌）、异常被自己 catch 没往外抛、抛的是受检异常而没配 rollbackFor、数据库引擎不支持事务（MyISAM）、多数据源没配对事务管理器、在异步线程里调用（事务上下文不跨线程）。自调用要拆到另一个 Bean 里，或者注入自身代理（@Lazy 注入自己）——后者能work但可读性差，推荐前者。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '失效场景清单：同类内部调用（最常见）、方法不是 public（Spring 5 后部分场景支持，但别赌）、异常被自己 catch 没往外抛、抛的是受检异常而没配 rollbackFor、数据库引擎不支持事务（MyISAM）、多数据源没配对事务管理器、在异步线程里调用（事务上下文不跨线程）。自调用要拆到另一个 Bean 里，或者注入自身代理（@Lazy 注入自己）——后者能work但可读性差，推荐前者。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '事务传播行为',
       '| 传播行为 | 有外层事务时 | 无外层事务时 | 典型用途 |
| --- | --- | --- | --- |
| REQUIRED（默认） | 加入 | 新建 | 绝大多数业务方法 |
| REQUIRES_NEW | 挂起外层，新建 | 新建 | 记操作日志，主流程回滚也要留下 |
| NESTED | 建保存点 | 新建 | 部分失败可单独回滚 |
| SUPPORTS | 加入 | 不用事务 | 只读查询 |
| NOT_SUPPORTED | 挂起外层 | 不用事务 | 长耗时的外部调用 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '事务传播行为', body_md = '| 传播行为 | 有外层事务时 | 无外层事务时 | 典型用途 |
| --- | --- | --- | --- |
| REQUIRED（默认） | 加入 | 新建 | 绝大多数业务方法 |
| REQUIRES_NEW | 挂起外层，新建 | 新建 | 记操作日志，主流程回滚也要留下 |
| NESTED | 建保存点 | 新建 | 部分失败可单独回滚 |
| SUPPORTS | 加入 | 不用事务 | 只读查询 |
| NOT_SUPPORTED | 挂起外层 | 不用事务 | 长耗时的外部调用 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '事务里不要做远程调用',
       '事务持有数据库连接与行锁，期间调第三方接口（哪怕 200ms）会把锁持有时间放大几十倍，高并发下直接演变成锁等待超时。正确顺序是：先在事务外做远程调用并拿到结果，再开短事务写库，或者用本地消息表 + 异步补偿保证最终一致。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '事务里不要做远程调用', body_md = '事务持有数据库连接与行锁，期间调第三方接口（哪怕 200ms）会把锁持有时间放大几十倍，高并发下直接演变成锁等待超时。正确顺序是：先在事务外做远程调用并拿到结果，再开短事务写库，或者用本地消息表 + 异步补偿保证最终一致。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-transaction-boundary') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '分页接口是「看起来最简单、出事最多」的一类。需要固定三件事：页码从 1 还是 0 开始、每页最大多少条、总数怎么算。前端传 page=0&size=100000 的请求必须有上限拦截，否则一次查询能把数据库拖垮。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '分页接口是「看起来最简单、出事最多」的一类。需要固定三件事：页码从 1 还是 0 开始、每页最大多少条、总数怎么算。前端传 page=0&size=100000 的请求必须有上限拦截，否则一次查询能把数据库拖垮。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '带边界的分页参数',
       'import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;

@GetMapping
public PageResult<ProductResponse> list(
        @RequestParam(defaultValue = "1") int page,
        @RequestParam(defaultValue = "20") int size,
        @RequestParam(defaultValue = "createdAt,desc") String sort,
        @RequestParam(required = false) String keyword) {

    int safePage = Math.max(page, 1);
    int safeSize = Math.min(Math.max(size, 1), 100);   // 硬上限 100

    String[] parts = sort.split(",");
    Sort.Direction dir = parts.length > 1 && "asc".equalsIgnoreCase(parts[1])
            ? Sort.Direction.ASC : Sort.Direction.DESC;

    // Spring Data 的页码从 0 开始，对外从 1 开始，这里做一次转换
    PageRequest request = PageRequest.of(safePage - 1, safeSize, Sort.by(dir, parts[0]));
    return PageResult.of(productService.search(keyword, request));
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '带边界的分页参数', body_md = 'import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;

@GetMapping
public PageResult<ProductResponse> list(
        @RequestParam(defaultValue = "1") int page,
        @RequestParam(defaultValue = "20") int size,
        @RequestParam(defaultValue = "createdAt,desc") String sort,
        @RequestParam(required = false) String keyword) {

    int safePage = Math.max(page, 1);
    int safeSize = Math.min(Math.max(size, 1), 100);   // 硬上限 100

    String[] parts = sort.split(",");
    Sort.Direction dir = parts.length > 1 && "asc".equalsIgnoreCase(parts[1])
            ? Sort.Direction.ASC : Sort.Direction.DESC;

    // Spring Data 的页码从 0 开始，对外从 1 开始，这里做一次转换
    PageRequest request = PageRequest.of(safePage - 1, safeSize, Sort.by(dir, parts[0]));
    return PageResult.of(productService.search(keyword, request));
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '深分页是另一个必踩的坑：LIMIT 100000, 20 需要先扫描并丢弃前 10 万行，页码越大越慢。优化手段有三条：用游标分页（记住上一页最后一条的 id 或时间戳，改成 WHERE id > ? LIMIT 20）；用覆盖索引让扫描发生在索引上而不是回表；业务上限制最大可翻页数（比如只允许看前 100 页）。排序字段必须走索引，否则每次分页都要 filesort 全表。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '深分页是另一个必踩的坑：LIMIT 100000, 20 需要先扫描并丢弃前 10 万行，页码越大越慢。优化手段有三条：用游标分页（记住上一页最后一条的 id 或时间戳，改成 WHERE id > ? LIMIT 20）；用覆盖索引让扫描发生在索引上而不是回表；业务上限制最大可翻页数（比如只允许看前 100 页）。排序字段必须走索引，否则每次分页都要 filesort 全表。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '分页方案对比',
       '| 方案 | 实现 | 优点 | 局限 |
| --- | --- | --- | --- |
| 偏移分页 LIMIT offset, n | 最简单 | 能跳页、能显示总数 | 深分页慢 |
| 游标分页 WHERE id > lastId | 索引定位 | 任意深度都快 | 不能跳页 |
| 搜索引擎分页 | ES from/size | 支持复杂检索 | 深分页有 max_result_window 限制 |
| 预计算快照 | 定时物化 | 极快 | 数据有延迟 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '分页方案对比', body_md = '| 方案 | 实现 | 优点 | 局限 |
| --- | --- | --- | --- |
| 偏移分页 LIMIT offset, n | 最简单 | 能跳页、能显示总数 | 深分页慢 |
| 游标分页 WHERE id > lastId | 索引定位 | 任意深度都快 | 不能跳页 |
| 搜索引擎分页 | ES from/size | 支持复杂检索 | 深分页有 max_result_window 限制 |
| 预计算快照 | 定时物化 | 极快 | 数据有延迟 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '排序参数绝不能拼接',
       '把前端传来的 sort 字段直接拼进 ORDER BY 是 SQL 注入的经典入口。必须用白名单校验（只允许 createdAt、price 等已知列），或者走框架的 Sort 对象它会做转义。这个漏洞在代码扫描工具里常被漏掉，因为看起来「只是个排序」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '排序参数绝不能拼接', body_md = '把前端传来的 sort 字段直接拼进 ORDER BY 是 SQL 注入的经典入口。必须用白名单校验（只允许 createdAt、price 等已知列），或者走框架的 Sort 对象它会做转义。这个漏洞在代码扫描工具里常被漏掉，因为看起来「只是个排序」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-pagination-query') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '@Value 适合取单个值，成组的配置应当用 @ConfigurationProperties 绑定到一个类型化的类上。后者能获得 IDE 补全、类型转换、嵌套结构、以及启动期校验——配置写错时应用直接起不来，而不是运行时抛 NullPointerException。这是「快速失败」原则最有价值的一处应用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '@Value 适合取单个值，成组的配置应当用 @ConfigurationProperties 绑定到一个类型化的类上。后者能获得 IDE 补全、类型转换、嵌套结构、以及启动期校验——配置写错时应用直接起不来，而不是运行时抛 NullPointerException。这是「快速失败」原则最有价值的一处应用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '带校验的配置类',
       'import jakarta.validation.constraints.*;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "app.payment")
public record PaymentProperties(
        @NotBlank String endpoint,
        @NotBlank String merchantId,
        @Min(1000) @Max(60000) int timeoutMillis,
        @NotNull Retry retry) {

    public record Retry(@Min(0) @Max(5) int maxAttempts,
                        @Min(100) long backoffMillis) {
    }
}

// yaml 里对应：
// app.payment.endpoint / merchant-id / timeout-millis / retry.max-attempts', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '带校验的配置类', body_md = 'import jakarta.validation.constraints.*;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "app.payment")
public record PaymentProperties(
        @NotBlank String endpoint,
        @NotBlank String merchantId,
        @Min(1000) @Max(60000) int timeoutMillis,
        @NotNull Retry retry) {

    public record Retry(@Min(0) @Max(5) int maxAttempts,
                        @Min(100) long backoffMillis) {
    }
}

// yaml 里对应：
// app.payment.endpoint / merchant-id / timeout-millis / retry.max-attempts'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '要想让 @ConfigurationProperties 生效，需要 @EnableConfigurationProperties 或 @ConfigurationPropertiesScan 扫到它。宽松绑定是一条容易忽略的规则：yaml 里的 kebab-case（max-attempts）、环境变量里的下划线大写（APP_PAYMENT_MAX_ATTEMPTS）、都能绑到 maxAttempts 上，所以同一个配置在不同来源写法不同也能生效——这既是便利也是坑，排查「为什么我改了没生效」时要记得看环境变量优先级。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '要想让 @ConfigurationProperties 生效，需要 @EnableConfigurationProperties 或 @ConfigurationPropertiesScan 扫到它。宽松绑定是一条容易忽略的规则：yaml 里的 kebab-case（max-attempts）、环境变量里的下划线大写（APP_PAYMENT_MAX_ATTEMPTS）、都能绑到 maxAttempts 上，所以同一个配置在不同来源写法不同也能生效——这既是便利也是坑，排查「为什么我改了没生效」时要记得看环境变量优先级。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '配置来源优先级（从高到低）',
       '| 优先级 | 来源 | 典型用途 |
| --- | --- | --- |
| 1 | 命令行参数 | 临时覆盖、调试 |
| 2 | 环境变量 | 容器部署注入密钥 |
| 3 | 外部配置文件 | 挂载到容器里的 application-prod.yml |
| 4 | jar 内 application-{profile}.yml | 各环境默认值 |
| 5 | jar 内 application.yml | 公共默认值 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '配置来源优先级（从高到低）', body_md = '| 优先级 | 来源 | 典型用途 |
| --- | --- | --- |
| 1 | 命令行参数 | 临时覆盖、调试 |
| 2 | 环境变量 | 容器部署注入密钥 |
| 3 | 外部配置文件 | 挂载到容器里的 application-prod.yml |
| 4 | jar 内 application-{profile}.yml | 各环境默认值 |
| 5 | jar 内 application.yml | 公共默认值 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '密钥不要写进配置文件',
       '数据库密码、第三方 key 一律走环境变量或配置中心，配置文件里只写占位。如果一定要有默认值，用空字符串并让 @NotBlank 在启动时拦下来，绝不要为了「本地方便」把真实密码提交进仓库——历史提交是清不掉的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '密钥不要写进配置文件', body_md = '数据库密码、第三方 key 一律走环境变量或配置中心，配置文件里只写占位。如果一定要有默认值，用空字符串并让 @NotBlank 在启动时拦下来，绝不要为了「本地方便」把真实密码提交进仓库——历史提交是清不掉的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-config-binding') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Profile 解决的是「同一份代码在不同环境跑出不同行为」。约定是 application.yml 放公共配置，application-dev.yml / application-prod.yml 放差异部分，通过 spring.profiles.active 选择。原则只有一条：差异必须能被一眼看出，不要用大量的 if 判断在代码里做环境分支。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Profile 解决的是「同一份代码在不同环境跑出不同行为」。约定是 application.yml 放公共配置，application-dev.yml / application-prod.yml 放差异部分，通过 spring.profiles.active 选择。原则只有一条：差异必须能被一眼看出，不要用大量的 if 判断在代码里做环境分支。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '多环境配置组织',
       '# application.yml —— 只放与环境无关的公共项
spring:
  application:
    name: codepath-api
  profiles:
    active: dev          # 本地默认；容器里用环境变量覆盖

---
# application-dev.yml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/app_dev
logging:
  level:
    root: info
    com.codepath: debug

---
# application-prod.yml
spring:
  datasource:
    url: jdbc:mysql://db:3306/app
logging:
  level:
    root: warn', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '多环境配置组织', body_md = '# application.yml —— 只放与环境无关的公共项
spring:
  application:
    name: codepath-api
  profiles:
    active: dev          # 本地默认；容器里用环境变量覆盖

---
# application-dev.yml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/app_dev
logging:
  level:
    root: info
    com.codepath: debug

---
# application-prod.yml
spring:
  datasource:
    url: jdbc:mysql://db:3306/app
logging:
  level:
    root: warn'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '切换方式有三种：启动参数 --spring.profiles.active=prod、环境变量 SPRING_PROFILES_ACTIVE、以及配置文件里的 spring.profiles.active。优先级是命令行 > 环境变量 > 配置文件。常见事故是在打包时把 dev 设成了默认值，上线忘了覆盖，结果连到了测试库。防御手段是让生产配置在缺少必填项时直接启动失败——用 @NotBlank 校验数据库地址，而不是给个默认值。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '切换方式有三种：启动参数 --spring.profiles.active=prod、环境变量 SPRING_PROFILES_ACTIVE、以及配置文件里的 spring.profiles.active。优先级是命令行 > 环境变量 > 配置文件。常见事故是在打包时把 dev 设成了默认值，上线忘了覆盖，结果连到了测试库。防御手段是让生产配置在缺少必填项时直接启动失败——用 @NotBlank 校验数据库地址，而不是给个默认值。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'Profile 常见用法',
       '| 用法 | 写法 | 说明 |
| --- | --- | --- |
| 激活多个 | --spring.profiles.active=prod,cache | 后者覆盖前者的同名项 |
| 条件注册 Bean | @Profile("dev") | 只在指定环境注册 |
| 条件装配 | @ConditionalOnProperty | 按开关装配，比 Profile 更细 |
| 分组 | spring.profiles.group.prod=db,log | 简化多 profile 组合 |
| 包含 | spring.profiles.include | 无条件追加（Boot 2.4 后语义有变） |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'Profile 常见用法', body_md = '| 用法 | 写法 | 说明 |
| --- | --- | --- |
| 激活多个 | --spring.profiles.active=prod,cache | 后者覆盖前者的同名项 |
| 条件注册 Bean | @Profile("dev") | 只在指定环境注册 |
| 条件装配 | @ConditionalOnProperty | 按开关装配，比 Profile 更细 |
| 分组 | spring.profiles.group.prod=db,log | 简化多 profile 组合 |
| 包含 | spring.profiles.include | 无条件追加（Boot 2.4 后语义有变） |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '配置外置优先于 Profile',
       '容器化部署时，更推荐「镜像只打一份、配置全从外部挂载」而不是打多个 profile 的镜像。前者镜像可复用、配置变更不用重新构建；后者容易出现「镜像 tag 与环境不匹配」。Profile 适合本地开发与差异化逻辑，环境差异尽量交给外部配置。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '配置外置优先于 Profile', body_md = '容器化部署时，更推荐「镜像只打一份、配置全从外部挂载」而不是打多个 profile 的镜像。前者镜像可复用、配置变更不用重新构建；后者容易出现「镜像 tag 与环境不匹配」。Profile 适合本地开发与差异化逻辑，环境差异尽量交给外部配置。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-profile-env') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'MockMvc 不启动真实服务器，但会走完整的 Spring MVC 链路：路由匹配、参数绑定、校验、序列化、异常处理。这正是它比「直接调控制器方法」有价值的地方——后者绕过了绑定与序列化，测不出 @Valid 忘写、日期格式不对、返回值没被包装这类问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'MockMvc 不启动真实服务器，但会走完整的 Spring MVC 链路：路由匹配、参数绑定、校验、序列化、异常处理。这正是它比「直接调控制器方法」有价值的地方——后者绕过了绑定与序列化，测不出 @Valid 忘写、日期格式不对、返回值没被包装这类问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', 'MockMvc 测试',
       'import static org.mockito.ArgumentMatchers.any;
import static org.mockito.BDDMockito.given;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(ProductController.class)
class ProductControllerTest {

    @Autowired MockMvc mvc;
    @MockitoBean ProductService productService;

    @Test
    void createReturns201() throws Exception {
        given(productService.create(any())).willReturn(new Product(1L, "键盘", 39900, 10));

        mvc.perform(post("/api/products")
                        .contentType("application/json")
                        .content("{\"name\":\"键盘\",\"priceCents\":39900,\"stock\":10,\"sku\":\"KB-0001\"}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.name").value("键盘"));
    }

    @Test
    void blankNameReturns400WithFieldError() throws Exception {
        mvc.perform(post("/api/products")
                        .contentType("application/json")
                        .content("{\"name\":\"\",\"priceCents\":1,\"stock\":1}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.data[0].field").value("name"));
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = 'MockMvc 测试', body_md = 'import static org.mockito.ArgumentMatchers.any;
import static org.mockito.BDDMockito.given;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(ProductController.class)
class ProductControllerTest {

    @Autowired MockMvc mvc;
    @MockitoBean ProductService productService;

    @Test
    void createReturns201() throws Exception {
        given(productService.create(any())).willReturn(new Product(1L, "键盘", 39900, 10));

        mvc.perform(post("/api/products")
                        .contentType("application/json")
                        .content("{\"name\":\"键盘\",\"priceCents\":39900,\"stock\":10,\"sku\":\"KB-0001\"}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.name").value("键盘"));
    }

    @Test
    void blankNameReturns400WithFieldError() throws Exception {
        mvc.perform(post("/api/products")
                        .contentType("application/json")
                        .content("{\"name\":\"\",\"priceCents\":1,\"stock\":1}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.data[0].field").value("name"));
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '@WebMvcTest 只装载 Web 层相关的 Bean，Service 要用 @MockitoBean（Spring Boot 3.4 前是 @MockBean）替换，比 @SpringBootTest 快一个数量级。它的局限是不加载 @Configuration 里的自定义组件与数据源，所以安全配置、拦截器、全局异常处理器需要显式 @Import。MockMvc 也测不出真实网络层的问题：Tomcat 的编码、Nginx 的超时、跨域预检都测不到，这些要靠集成测试或联调覆盖。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '@WebMvcTest 只装载 Web 层相关的 Bean，Service 要用 @MockitoBean（Spring Boot 3.4 前是 @MockBean）替换，比 @SpringBootTest 快一个数量级。它的局限是不加载 @Configuration 里的自定义组件与数据源，所以安全配置、拦截器、全局异常处理器需要显式 @Import。MockMvc 也测不出真实网络层的问题：Tomcat 的编码、Nginx 的超时、跨域预检都测不到，这些要靠集成测试或联调覆盖。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '测试注解选型',
       '| 注解 | 加载范围 | 启动耗时 | 适用 |
| --- | --- | --- | --- |
| @WebMvcTest | 仅 Web 层 | 约 0.5~1 秒 | 控制器、参数绑定、异常处理 |
| @DataJpaTest | 仅 JPA + 内嵌库 | 约 1 秒 | Repository 查询、映射 |
| @SpringBootTest | 整个上下文 | 2~10 秒 | 跨层集成、事务行为 |
| 纯单元测试 | 无容器 | 毫秒级 | Service 业务逻辑、工具类 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '测试注解选型', body_md = '| 注解 | 加载范围 | 启动耗时 | 适用 |
| --- | --- | --- | --- |
| @WebMvcTest | 仅 Web 层 | 约 0.5~1 秒 | 控制器、参数绑定、异常处理 |
| @DataJpaTest | 仅 JPA + 内嵌库 | 约 1 秒 | Repository 查询、映射 |
| @SpringBootTest | 整个上下文 | 2~10 秒 | 跨层集成、事务行为 |
| 纯单元测试 | 无容器 | 毫秒级 | Service 业务逻辑、工具类 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'JSON 断言用 jsonPath 而不是字符串比对',
       '断言整个响应字符串会因字段顺序、空格、时间格式变化而脆断，改一个字段就要重写测试。用 jsonPath 只断言关心的字段，再配合 status() 与 header() 校验契约，测试才稳。如果结构复杂，可以用 JSONAssert 的 LENIENT 模式，它忽略顺序与多余字段。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'JSON 断言用 jsonPath 而不是字符串比对', body_md = '断言整个响应字符串会因字段顺序、空格、时间格式变化而脆断，改一个字段就要重写测试。用 jsonPath 只断言关心的字段，再配合 status() 与 header() 校验契约，测试才稳。如果结构复杂，可以用 JSONAssert 的 LENIENT 模式，它忽略顺序与多余字段。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-mockmvc') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「切片测试」指只启动被测层相关的容器部分。Spring Boot 提供了一组 TestSlice 注解：@WebMvcTest 切 Web 层、@DataJpaTest 切持久层、@JsonTest 只测序列化、@RestClientTest 只测 HTTP 客户端。用切片的动机很实际：@SpringBootTest 每加一个就多一次完整上下文启动，几十个测试类就是几分钟。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「切片测试」指只启动被测层相关的容器部分。Spring Boot 提供了一组 TestSlice 注解：@WebMvcTest 切 Web 层、@DataJpaTest 切持久层、@JsonTest 只测序列化、@RestClientTest 只测 HTTP 客户端。用切片的动机很实际：@SpringBootTest 每加一个就多一次完整上下文启动，几十个测试类就是几分钟。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', 'DataJpaTest 的技巧',
       '@DataJpaTest
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)  // 用真实库方言
class ProductRepositoryTest {

    @Autowired ProductRepository repository;
    @Autowired TestEntityManager em;

    @Test
    void searchByPriceRangeReturnsSorted() {
        em.persist(new Product("A", 100, 1));
        em.persist(new Product("B", 300, 1));

        List<Product> found = repository.findByPriceCentsBetweenOrderByPriceCentsAsc(100, 400);

        assertThat(found).extracting(Product::getName).containsExactly("A", "B");
    }
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = 'DataJpaTest 的技巧', body_md = '@DataJpaTest
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)  // 用真实库方言
class ProductRepositoryTest {

    @Autowired ProductRepository repository;
    @Autowired TestEntityManager em;

    @Test
    void searchByPriceRangeReturnsSorted() {
        em.persist(new Product("A", 100, 1));
        em.persist(new Product("B", 300, 1));

        List<Product> found = repository.findByPriceCentsBetweenOrderByPriceCentsAsc(100, 400);

        assertThat(found).extracting(Product::getName).containsExactly("A", "B");
    }
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '切片测试默认是「每个测试方法跑在事务里，结束后回滚」，所以测试之间没有污染，不用手工清库。但如果被测代码自己开了 REQUIRES_NEW 事务，或用了异步执行，回滚就不彻底，会出现「单跑通过、全跑失败」。另一个坑是 @DataJpaTest 默认替换成内存库，只有写上 Replace.NONE 才会连着真实数据库跑——这两种选择各有代价：内存库快但方言不一致，真实库准但慢且要管理状态。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '切片测试默认是「每个测试方法跑在事务里，结束后回滚」，所以测试之间没有污染，不用手工清库。但如果被测代码自己开了 REQUIRES_NEW 事务，或用了异步执行，回滚就不彻底，会出现「单跑通过、全跑失败」。另一个坑是 @DataJpaTest 默认替换成内存库，只有写上 Replace.NONE 才会连着真实数据库跑——这两种选择各有代价：内存库快但方言不一致，真实库准但慢且要管理状态。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '测试替身的选择',
       '| 替身 | 行为 | 适用 | 代价 |
| --- | --- | --- | --- |
| Stub | 返回固定值 | 只需让流程走下去 | 不验证交互 |
| Mock | 可验证调用次数与参数 | 验证「有没有正确调用依赖」 | 与实现耦合 |
| Fake | 轻量真实实现（内存版） | 仓储、消息队列 | 要自己维护 |
| 真实依赖 | 容器或真实服务 | 集成验证 | 慢、不稳定 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '测试替身的选择', body_md = '| 替身 | 行为 | 适用 | 代价 |
| --- | --- | --- | --- |
| Stub | 返回固定值 | 只需让流程走下去 | 不验证交互 |
| Mock | 可验证调用次数与参数 | 验证「有没有正确调用依赖」 | 与实现耦合 |
| Fake | 轻量真实实现（内存版） | 仓储、消息队列 | 要自己维护 |
| 真实依赖 | 容器或真实服务 | 集成验证 | 慢、不稳定 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别为每个依赖都写 Mock',
       '一个 Service 如果注入了 6 个依赖，测试里要配 6 个 Mock 才跑得起来，这本身说明类太胖了。Mock 越多，测试越像在复述实现细节，重构时全线崩。优先用 Fake 替代基础设施依赖（仓储、缓存、消息），只在验证交互时才用 Mock。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别为每个依赖都写 Mock', body_md = '一个 Service 如果注入了 6 个依赖，测试里要配 6 个 Mock 才跑得起来，这本身说明类太胖了。Mock 越多，测试越像在复述实现细节，重构时全线崩。优先用 Fake 替代基础设施依赖（仓储、缓存、消息），只在验证交互时才用 Mock。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-slice-test') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Spring Boot 的 spring-boot-maven-plugin 会把依赖一起打进 jar，形成可执行包（内部是 BOOT-INF/lib 的结构）。常见误区是「jar 越大启动越慢」——真正影响启动时间的是扫描的类数量与 Bean 数量，依赖多只是包大，但类路径扫描确实会变慢，尤其配合 @ComponentScan 的基础包开得过大时。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Spring Boot 的 spring-boot-maven-plugin 会把依赖一起打进 jar，形成可执行包（内部是 BOOT-INF/lib 的结构）。常见误区是「jar 越大启动越慢」——真正影响启动时间的是扫描的类数量与 Bean 数量，依赖多只是包大，但类路径扫描确实会变慢，尤其配合 @ComponentScan 的基础包开得过大时。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '构建与启动',
       '# 打包：跳过测试只在流水线里做，本地别养成习惯
mvn -B clean package -DskipTests

# 启动并限制堆内存，容器里必须显式设置
java -Xms512m -Xmx512m -XX:MaxMetaspaceSize=256m \
     -jar app.jar \
     --spring.profiles.active=prod \
     --server.port=8080

# 看启动耗时与自动配置报告
java -jar app.jar --debug 2>&1 | grep -E "Started|Auto-configuration"', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '构建与启动', body_md = '# 打包：跳过测试只在流水线里做，本地别养成习惯
mvn -B clean package -DskipTests

# 启动并限制堆内存，容器里必须显式设置
java -Xms512m -Xmx512m -XX:MaxMetaspaceSize=256m \
     -jar app.jar \
     --spring.profiles.active=prod \
     --server.port=8080

# 看启动耗时与自动配置报告
java -jar app.jar --debug 2>&1 | grep -E "Started|Auto-configuration"'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '容器化部署时要特别注意两点。第一，JVM 要认得容器的内存限制：JDK 8u191 之后默认开启 UseContainerSupport，但如果手动写了 -Xmx 就会覆盖掉自动计算，容易 OOMKilled。第二，不要把 fat jar 解压后跑（java -cp），除非你清楚依赖顺序；老实 java -jar 最稳。如果启动慢，可以开启分层打包（layered jar）让依赖层被缓存，镜像更新只传业务层。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '容器化部署时要特别注意两点。第一，JVM 要认得容器的内存限制：JDK 8u191 之后默认开启 UseContainerSupport，但如果手动写了 -Xmx 就会覆盖掉自动计算，容易 OOMKilled。第二，不要把 fat jar 解压后跑（java -cp），除非你清楚依赖顺序；老实 java -jar 最稳。如果启动慢，可以开启分层打包（layered jar）让依赖层被缓存，镜像更新只传业务层。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '常用启动参数',
       '| 参数 | 作用 | 建议 |
| --- | --- | --- |
| -Xms / -Xmx | 堆初始 / 最大 | 容器里设为相同值，减少扩缩开销 |
| -XX:MaxMetaspaceSize | 元空间上限 | 256m 起，防类加载泄漏吃满内存 |
| -XX:+HeapDumpOnOutOfMemoryError | OOM 时导堆 | 生产必开，配合 -XX:HeapDumpPath |
| -Dspring.profiles.active | 指定环境 | 优先用环境变量 SPRING_PROFILES_ACTIVE |
| --server.port | 端口 | 容器里保持默认，由编排映射 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用启动参数', body_md = '| 参数 | 作用 | 建议 |
| --- | --- | --- |
| -Xms / -Xmx | 堆初始 / 最大 | 容器里设为相同值，减少扩缩开销 |
| -XX:MaxMetaspaceSize | 元空间上限 | 256m 起，防类加载泄漏吃满内存 |
| -XX:+HeapDumpOnOutOfMemoryError | OOM 时导堆 | 生产必开，配合 -XX:HeapDumpPath |
| -Dspring.profiles.active | 指定环境 | 优先用环境变量 SPRING_PROFILES_ACTIVE |
| --server.port | 端口 | 容器里保持默认，由编排映射 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '启动慢先看自动配置',
       '加 --debug 能看到「哪些自动配置生效、哪些因为条件不满足被排除」，这是排查「为什么多了个没用的 Bean」「为什么配置没生效」最快的入口。Spring Boot 3 还可以用 spring-boot-properties-migrator 检查废弃配置项。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '启动慢先看自动配置', body_md = '加 --debug 能看到「哪些自动配置生效、哪些因为条件不满足被排除」，这是排查「为什么多了个没用的 Bean」「为什么配置没生效」最快的入口。Spring Boot 3 还可以用 spring-boot-properties-migrator 检查废弃配置项。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-package-run') AND sort_order = 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '健康检查不是「有个 /health 返回 200」就够了。编排系统要靠它决定是否把流量打进来、是否重启容器，所以它必须区分两件事：存活（进程还在跑吗）与就绪（能接流量吗）。把两者混在一个接口上，会导致启动期间还没连上数据库就被判定为「不健康」然后被反复杀掉。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '健康检查不是「有个 /health 返回 200」就够了。编排系统要靠它决定是否把流量打进来、是否重启容器，所以它必须区分两件事：存活（进程还在跑吗）与就绪（能接流量吗）。把两者混在一个接口上，会导致启动期间还没连上数据库就被判定为「不健康」然后被反复杀掉。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '探针配置',
       'management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  endpoint:
    health:
      show-details: when-authorized
      probes:
        enabled: true          # 开启 liveness / readiness 分组
  health:
    livenessstate:
      enabled: true
    readinessstate:
      enabled: true

server:
  shutdown: graceful           # 收到 SIGTERM 后先停止接收新请求
spring:
  lifecycle:
    timeout-per-shutdown-phase: 30s', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '探针配置', body_md = 'management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  endpoint:
    health:
      show-details: when-authorized
      probes:
        enabled: true          # 开启 liveness / readiness 分组
  health:
    livenessstate:
      enabled: true
    readinessstate:
      enabled: true

server:
  shutdown: graceful           # 收到 SIGTERM 后先停止接收新请求
spring:
  lifecycle:
    timeout-per-shutdown-phase: 30s'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '优雅停机的完整链条是：编排系统发 SIGTERM → Spring 把 readiness 置为 REFUSING_TRAFFIC（此时负载均衡停止转发新请求）→ 等待在途请求完成（最长 timeout-per-shutdown-phase）→ 关闭连接池、线程池 → 进程退出。这里有个时序问题：如果进程直接退出而不先摘流量，在途请求会被硬断，用户看到 502。所以 k8s 里要配合 preStop 睡眠几秒，给负载均衡摘流的时间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '优雅停机的完整链条是：编排系统发 SIGTERM → Spring 把 readiness 置为 REFUSING_TRAFFIC（此时负载均衡停止转发新请求）→ 等待在途请求完成（最长 timeout-per-shutdown-phase）→ 关闭连接池、线程池 → 进程退出。这里有个时序问题：如果进程直接退出而不先摘流量，在途请求会被硬断，用户看到 502。所以 k8s 里要配合 preStop 睡眠几秒，给负载均衡摘流的时间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '健康检查的三个层次',
       '| 检查项 | 判断依据 | 失败后果 |
| --- | --- | --- |
| Liveness | 应用线程是否卡死 | 重启容器 |
| Readiness | 依赖是否就绪（库、缓存、下游） | 摘除流量，不重启 |
| Startup | 首次启动是否完成 | 启动期豁免 liveness，避免误杀 |
| 深度检查 | 关键依赖逐个探活 | 慎用：一个非核心依赖抖动会摘掉全站 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '健康检查的三个层次', body_md = '| 检查项 | 判断依据 | 失败后果 |
| --- | --- | --- |
| Liveness | 应用线程是否卡死 | 重启容器 |
| Readiness | 依赖是否就绪（库、缓存、下游） | 摘除流量，不重启 |
| Startup | 首次启动是否完成 | 启动期豁免 liveness，避免误杀 |
| 深度检查 | 关键依赖逐个探活 | 慎用：一个非核心依赖抖动会摘掉全站 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '健康检查不要查太多东西',
       '把 Redis、MQ、第三方接口全塞进 readiness，会让一个边缘依赖的抖动放大成全站不可用。原则是：只检查「缺了它业务就完全不能服务」的依赖。其余依赖的故障应该由熔断降级处理，而不是让整个实例被摘流。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '健康检查不要查太多东西', body_md = '把 Redis、MQ、第三方接口全塞进 readiness，会让一个边缘依赖的抖动放大成全站不可用。原则是：只检查「缺了它业务就完全不能服务」的依赖。其余依赖的故障应该由熔断降级处理，而不是让整个实例被摘流。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'spring-web-basics' AND l.slug = 'spring-health-graceful') AND sort_order = 5;

