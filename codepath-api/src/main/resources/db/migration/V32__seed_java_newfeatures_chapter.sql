-- 「Java 新特性与数据库」章节：4 节课时（Java 8 新特性 / Java 9 新特性 / MySQL 连接 / 测验）

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, v.slug, v.title, v.sort_order, v.source_url,
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM (VALUES
  ('java8-features', 'Java 8 新特性', 1, 'https://docs.oracle.com/javase/8/docs/technotes/guides/language/enhancements.html'),
  ('java9-features', 'Java 9 新特性', 2, 'https://openjdk.org/projects/jdk9/'),
  ('java-mysql-jdbc', 'Java MySQL 连接', 3, 'https://dev.mysql.com/doc/connector-j/en/'),
  ('java-self-check', 'Java 测验', 4, 'https://docs.oracle.com/javase/tutorial/')
) AS v(slug, title, sort_order, source_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java 新特性与数据库'
WHERE NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = v.slug);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, v.block_type, v.sort_order, v.language, v.title, v.body_md, v.external_url
FROM (VALUES
  ('java8-features', 'PARAGRAPH', 1, NULL, NULL,
   'Java 8 是使用面最广的版本：Lambda 与函数式接口、Stream、Optional、接口默认方法、新的 java.time、CompletableFuture。它把「集合批量处理」从外部循环改成了声明式管道。', NULL),
  ('java8-features', 'CODE', 2, 'java', 'Stream 管道',
   'List<String> names = users.stream()
        .filter(u -> u.active())
        .map(User::name)
        .sorted()
        .collect(Collectors.toList());

Optional<User> admin = users.stream().filter(User::isAdmin).findFirst();', NULL),
  ('java8-features', 'TIP', 3, NULL, '流是惰性的',
   '没有终止操作（collect、forEach、count）之前，中间操作不会执行；一条流只能消费一次。parallelStream 默认用公共 ForkJoinPool，IO 任务不要用它。', NULL),
  ('java8-features', 'LINK', 4, NULL, 'Java 8 语言增强',
   'Lambda、方法引用、默认方法与 Stream 的官方汇总', 'https://docs.oracle.com/javase/8/docs/technotes/guides/language/enhancements.html'),

  ('java9-features', 'PARAGRAPH', 1, NULL, NULL,
   'Java 9 带来模块系统（JPMS）、JShell、集合工厂方法 List.of、Stream 的 takeWhile / dropWhile、Optional.ifPresentOrElse 与私有接口方法。模块化对库作者影响最大，多数业务项目仍跑在 classpath 上。', NULL),
  ('java9-features', 'CODE', 2, 'java', '模块声明与集合工厂',
   'module com.example.app {
    requires java.sql;
    exports com.example.app.api;
}

List<String> fixed = List.of("a", "b");                 // 不可变
Stream.of(1, 2, 3, 4).takeWhile(n -> n < 3).forEach(System.out::println);', NULL),
  ('java9-features', 'TIP', 3, NULL, '别急着切模块',
   'module-info.java 必须放在源码根目录；模块化后反射访问非导出包会失败，需要 opens 声明。升级到 9+ 时先只升语法与依赖，模块化单独排期。', NULL),
  ('java9-features', 'LINK', 4, NULL, 'JDK 9 项目页',
   '模块系统、JShell 与新 API 的变更清单', 'https://openjdk.org/projects/jdk9/'),

  ('java-mysql-jdbc', 'PARAGRAPH', 1, NULL, NULL,
   'JDBC 是 Java 访问关系库的标准：通过 DataSource 拿连接，PreparedStatement 执行参数化 SQL，ResultSet 取结果。实际项目用连接池（如 HikariCP），不要每次请求新建连接。', NULL),
  ('java-mysql-jdbc', 'CODE', 2, 'java', '参数化查询与资源关闭',
   'String sql = "SELECT id, name FROM users WHERE status = ?";
try (Connection conn = dataSource.getConnection();
     PreparedStatement ps = conn.prepareStatement(sql)) {
    ps.setString(1, "ACTIVE");
    try (ResultSet rs = ps.executeQuery()) {
        while (rs.next()) {
            System.out.println(rs.getLong("id") + " " + rs.getString("name"));
        }
    }
}', NULL),
  ('java-mysql-jdbc', 'TIP', 3, NULL, '注入与版本差异',
   '永远不要拼接 SQL，用 ? 占位符。资源和连接按开启的逆序关闭。MySQL 8 的驱动类是 com.mysql.cj.jdbc.Driver，URL 要带 serverTimezone 与 useSSL 参数。', NULL),
  ('java-mysql-jdbc', 'LINK', 4, NULL, 'MySQL Connector/J 文档',
   '驱动配置、连接参数与类型映射', 'https://dev.mysql.com/doc/connector-j/en/'),

  ('java-self-check', 'PARAGRAPH', 1, NULL, NULL,
   '把前面几章串起来自测：语法与类型、面向对象四大特性、集合选型、异常分类、IO 与并发。能不看资料说清每条区别，再写最小示例验证，才算真的掌握。', NULL),
  ('java-self-check', 'TABLE', 2, NULL, '五个高频考点自测',
   '| 考点 | 自测问题 |
| --- | --- |
| 重写与重载 | 分别发生在哪里，绑定时机有何不同 |
| 接口与抽象类 | 各自能有什么成员，什么场景该用哪个 |
| ArrayList 与 LinkedList | 随机访问与中间插入的复杂度差异 |
| HashMap 与 HashSet | 去重依赖哪两个方法，为什么必须成对重写 |
| 受检异常与运行时异常 | 编译器强制要求有何不同 |', NULL),
  ('java-self-check', 'TIP', 3, NULL, '以能写出示例为准',
   '不要停留在背定义，每条都要能写出十行以内可运行的示例。答不上来的记到错题本，按知识点回看对应课时，一周后再测一次。', NULL),
  ('java-self-check', 'LINK', 4, NULL, 'Java Tutorials 总目录',
   '按主题回看官方教程与示例', 'https://docs.oracle.com/javase/tutorial/')
) AS v(lesson_slug, block_type, sort_order, language, title, body_md, external_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.lesson_slug
WHERE NOT EXISTS (
  SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = v.sort_order
);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.newfeatures', '版本新特性', 'backend', 'Java 8 与 9 的语言与 API 变化'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.newfeatures');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.jdbc', 'JDBC 与数据库访问', 'backend', '连接池、参数化 SQL 与结果集处理'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.jdbc');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, k.id
FROM (VALUES
  ('java8-features', 'java.newfeatures'),
  ('java9-features', 'java.newfeatures'),
  ('java-mysql-jdbc', 'java.jdbc'),
  ('java-self-check', 'java.syntax')
) AS v(slug, code)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.slug
JOIN knowledge_point k ON k.code = v.code
WHERE NOT EXISTS (
  SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = k.id
);

-- 课程卡片按 updated_at 展示最近更新时间，补数据后刷新一下
UPDATE course SET updated_at = CURRENT_TIMESTAMP WHERE slug = 'java-backend-basics';
