-- 七类内容域（README 用户明确要求）+ 可发布的演示课程（含来源/审核元数据）

INSERT INTO course_category (id, code, name, sort_order, visible, description) VALUES
 (1, 'frontend',  '前端',     1, TRUE, '浏览器与页面开发、前端框架、状态管理、工程化和性能'),
 (2, 'backend',   '后端',     2, TRUE, '编程语言、服务端框架、业务分层、数据访问和异步任务'),
 (3, 'interview', '面试经验', 3, TRUE, '面试流程、项目讲解、问题拆解、复盘方法'),
 (4, 'api',       '接口',     4, TRUE, 'HTTP、REST、SSE、接口契约、鉴权与错误处理'),
 (5, 'middleware','中间件',   5, TRUE, '缓存、消息队列、搜索、异步通信与可靠性'),
 (6, 'ops',       '运维',     6, TRUE, '容器、部署、配置、监控、日志与发布'),
 (7, 'testing',   '测试',     7, TRUE, '单元、集成、端到端、性能测试与质量保障');

INSERT INTO learning_path (id, name, target_role, prepare_weeks, description) VALUES
 (1, 'Java 后端校招基础路线', 'Java后端', 12, '覆盖后端、接口、中间件与面试经验的基础闭环');

INSERT INTO course_tag (id, name) VALUES (1, 'Java'), (2, 'HTTP'), (3, '校招');

INSERT INTO course (id, category_id, slug, title, summary, difficulty, status, updated_at) VALUES
 (1, 2, 'java-backend-basics', 'Java 后端入门', '从语言基础到分层架构的校招入门课程', 'BEGINNER', 'PUBLISHED', CURRENT_TIMESTAMP),
 (2, 4, 'http-rest-basics', 'HTTP 与 REST 基础', '请求方法、状态码、契约与错误处理', 'BEGINNER', 'PUBLISHED', CURRENT_TIMESTAMP),
 (3, 1, 'frontend-web-basics', '前端页面基础', 'HTML/CSS/JS 与现代框架入门概览', 'BEGINNER', 'PUBLISHED', CURRENT_TIMESTAMP),
 (4, 5, 'redis-cache-basics', 'Redis 缓存入门', '缓存模式、过期与常见坑', 'INTERMEDIATE', 'PUBLISHED', CURRENT_TIMESTAMP),
 (5, 6, 'docker-deploy-basics', 'Docker 部署入门', '镜像、容器与 Compose 基础', 'BEGINNER', 'PUBLISHED', CURRENT_TIMESTAMP),
 (6, 7, 'junit-basics', '单元测试入门', 'JUnit 断言、用例设计与可复现条件', 'BEGINNER', 'PUBLISHED', CURRENT_TIMESTAMP),
 (7, 3, 'campus-interview-flow', '校招面试流程复盘', '匿名化经验整理：流程、项目讲解与复盘', 'BEGINNER', 'PUBLISHED', CURRENT_TIMESTAMP);

INSERT INTO course_tag_rel (course_id, tag_id) VALUES (1,1),(1,3),(2,2),(2,3);

INSERT INTO chapter (id, course_id, title, sort_order) VALUES
 (1, 1, '环境与语言基础', 1),
 (2, 1, '分层与数据访问', 2),
 (3, 2, 'HTTP 协议要点', 1),
 (4, 3, '页面与脚本', 1),
 (5, 4, '缓存基础', 1),
 (6, 5, '容器基础', 1),
 (7, 6, '测试基础', 1),
 (8, 7, '流程与复盘', 1);

INSERT INTO lesson (id, chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status) VALUES
 (1, 1, 1, 'jdk-and-tooling', 'JDK 与构建工具', 1,
  'https://docs.oracle.com/en/java/javase/17/', '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'),
 (2, 1, 1, 'oop-basics', '面向对象基础', 2,
  'https://docs.oracle.com/javase/tutorial/java/concepts/', '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'),
 (3, 2, 1, 'layered-architecture', '业务分层概览', 1,
  'https://spring.io/guides', '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'),
 (4, 3, 2, 'http-methods-status', '方法与状态码', 1,
  'https://www.rfc-editor.org/rfc/rfc9110', '演示内容·基于公开 RFC 摘要·仅供训练', '0.1.0', 'seed-reviewer',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'),
 (5, 4, 3, 'html-css-js-overview', '页面三件套概览', 1,
  'https://developer.mozilla.org/en-US/docs/Web', '演示内容·基于 MDN 公开文档摘要·仅供训练', '0.1.0', 'seed-reviewer',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'),
 (6, 5, 4, 'redis-what-and-when', '何时使用缓存', 1,
  'https://redis.io/docs/', '演示内容·基于 Redis 官方文档摘要·仅供训练', '0.1.0', 'seed-reviewer',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'),
 (7, 6, 5, 'image-and-container', '镜像与容器', 1,
  'https://docs.docker.com/', '演示内容·基于 Docker 官方文档摘要·仅供训练', '0.1.0', 'seed-reviewer',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'),
 (8, 7, 6, 'junit-first-test', '第一个单元测试', 1,
  'https://junit.org/junit5/docs/current/user-guide/', '演示内容·基于 JUnit 5 用户指南摘要·仅供训练', '0.1.0', 'seed-reviewer',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'),
 (9, 8, 7, 'interview-flow-anonymous', '校招流程（匿名化）', 1,
  'internal://authorized-anonymous-experience', '演示内容·授权匿名化经验整理·非原始面试原文', '0.1.0', 'seed-reviewer',
  CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url) VALUES
 (1, 'PARAGRAPH', 1, NULL, NULL, '本课介绍 Java 17 开发环境与构建工具的基本概念。技术结论以官方文档为依据。', NULL),
 (1, 'TIP', 2, NULL, '提示', '示例运行环境：OpenJDK 17。首版种子内容已完成人工核对。', NULL),
 (1, 'CODE', 3, 'java', 'Hello 示例', 'public class Hello {\n  public static void main(String[] args) {\n    System.out.println("CodePath");\n  }\n}', NULL),
 (1, 'LINK', 4, NULL, 'Java 17 文档', '官方参考手册', 'https://docs.oracle.com/en/java/javase/17/'),
 (2, 'PARAGRAPH', 1, NULL, NULL, '封装、继承与多态是校招常考基础。回答时要能举出边界与取舍。', NULL),
 (3, 'PARAGRAPH', 1, NULL, NULL, '常见分层：接入层、应用层、领域层与基础设施层。模块间通过公开 API 调用。', NULL),
 (4, 'PARAGRAPH', 1, NULL, NULL, 'GET/POST/PUT/DELETE 语义与 2xx/4xx/5xx 状态码是接口课的起点。', NULL),
 (4, 'TABLE', 2, NULL, '常见状态码', '| 码 | 含义 |\n| --- | --- |\n| 200 | OK |\n| 400 | Bad Request |\n| 401 | Unauthorized |', NULL),
 (5, 'PARAGRAPH', 1, NULL, NULL, 'HTML 负责结构，CSS 负责呈现，JavaScript 负责交互。深入细节请查阅 MDN。', NULL),
 (6, 'PARAGRAPH', 1, NULL, NULL, '缓存适合读多写少且可容忍短暂不一致的数据；必须明确过期与穿透策略。', NULL),
 (7, 'PARAGRAPH', 1, NULL, NULL, '镜像是只读模板，容器是运行实例。命令与版本以 Docker 官方文档为准。', NULL),
 (8, 'PARAGRAPH', 1, NULL, NULL, '单元测试应可复现：固定输入、明确断言、不依赖外部环境。', NULL),
 (9, 'PARAGRAPH', 1, NULL, NULL, '本节为授权后的匿名化经验总结，不包含姓名、联系方式或未公开内部信息。', NULL);

INSERT INTO knowledge_point (id, code, name, category_code, description) VALUES
 (1, 'java.jdk', 'JDK 基础', 'backend', '运行时与工具链'),
 (2, 'java.oop', '面向对象', 'backend', '封装继承多态'),
 (3, 'arch.layer', '分层架构', 'backend', '模块边界'),
 (4, 'http.basics', 'HTTP 基础', 'api', '方法与状态码');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id) VALUES (1,1),(2,2),(3,3),(4,4);

INSERT INTO problem (id, slug, title, difficulty, description_md, time_limit_ms, memory_limit_mb,
                     source_url, license_info, content_version, reviewer, reviewed_at, status) VALUES
 (1, 'sum-two-numbers', '两数之和（演示）', 'EASY',
  '输入两个整数 a、b，输出 a+b。\n\n**输入**\n\n一行两个整数。\n\n**输出**\n\n一行一个整数。',
  2000, 256, 'https://example.invalid/demo-problem', '演示题目·原创', '0.1.0', 'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED');

INSERT INTO problem_knowledge (problem_id, knowledge_point_id) VALUES (1, 1);
INSERT INTO lesson_problem (lesson_id, problem_id) VALUES (1, 1);

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version) VALUES
 (1, 1, '1 2\n', '3\n', TRUE, 1, '0.1.0'),
 (1, 2, '10 -3\n', '7\n', FALSE, 1, '0.1.0');

INSERT INTO cp_user (id, username, password_hash, display_name, role, target_role, prepare_weeks, learning_path_id) VALUES
 (1, 'demo', '{noop}demo123', '演示用户', 'USER', 'Java后端', 12, 1),
 (2, 'admin', '{noop}admin123', '管理员', 'ADMIN', NULL, NULL, NULL);
