-- Java 进阶教程大纲（第一组）：新增五个章节骨架，并补「Java 异常处理」课时
-- 顺序调整：新增章占据 3~7，原「工程与面向对象 / 分层与数据访问 / 进阶要点」依次后移到 8~10

UPDATE chapter SET sort_order = 8
WHERE title = '工程与面向对象' AND sort_order = 3
  AND course_id = (SELECT id FROM course WHERE slug = 'java-backend-basics');

UPDATE chapter SET sort_order = 9
WHERE title = '分层与数据访问' AND sort_order = 4
  AND course_id = (SELECT id FROM course WHERE slug = 'java-backend-basics');

UPDATE chapter SET sort_order = 10
WHERE title = '进阶要点' AND sort_order = 5
  AND course_id = (SELECT id FROM course WHERE slug = 'java-backend-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Java 面向对象', 3
FROM course co
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Java 面向对象');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Java 常用类库', 4
FROM course co
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Java 常用类库');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Java 集合与泛型', 5
FROM course co
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Java 集合与泛型');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Java IO、网络与并发', 6
FROM course co
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Java IO、网络与并发');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Java 新特性与数据库', 7
FROM course co
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Java 新特性与数据库');

-- —— 异常处理：接在「Java 语言核心」末尾 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'java-exception', 'Java 异常处理', 14,
       'https://docs.oracle.com/javase/tutorial/essential/exceptions/',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java 语言核心'
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'java-exception');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, v.block_type, v.sort_order, v.language, v.title, v.body_md, v.external_url
FROM (VALUES
  ('java-exception', 'PARAGRAPH', 1, NULL, NULL,
   'Throwable 分成两支：Error 表示 JVM 层面的严重问题（内存耗尽、栈溢出），业务代码不该捕获；Exception 又分受检异常（IOException、SQLException，编译期强制处理）和运行时异常（NullPointerException、IllegalArgumentException，多为编程缺陷）。捕获的原则是只处理能恢复的，处理不了就带上上下文往上抛。', NULL),
  ('java-exception', 'TABLE', 2, NULL, '三类 Throwable 的处理方式',
   '| 类型 | 代表 | 编译器要求 |
| --- | --- | --- |
| 受检异常 | IOException、SQLException | 必须 try-catch 或声明 throws |
| 运行时异常 | NullPointerException、IllegalStateException | 不强制捕获，先修代码 |
| Error | OutOfMemoryError、StackOverflowError | 不要捕获，交给进程退出 |', NULL),
  ('java-exception', 'CODE', 3, 'java', 'try-with-resources 与异常包装',
   'try (BufferedReader reader = Files.newBufferedReader(path)) {
    return reader.readLine();
} catch (NoSuchFileException e) {
    log.warn("配置文件不存在，使用默认值: {}", path);
    return defaultValue;
} catch (IOException e) {
    throw new UncheckedIOException("读取配置失败: " + path, e);
}', NULL),
  ('java-exception', 'TIP', 4, NULL, '别把异常吞掉',
   'catch 里只写 e.printStackTrace() 等于没处理；catch (Exception e) 一把抓会掩盖真正的缺陷。包装异常时把 cause 传进去（new XxxException(msg, e)），否则堆栈断链。finally 里不要写 return，会覆盖 try 中的返回值。', NULL),
  ('java-exception', 'LINK', 5, NULL, 'Oracle 异常处理教程',
   '受检异常、自定义异常与 try-with-resources 的官方说明', 'https://docs.oracle.com/javase/tutorial/essential/exceptions/')
) AS v(lesson_slug, block_type, sort_order, language, title, body_md, external_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.lesson_slug
WHERE NOT EXISTS (
  SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = v.sort_order
);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.exception', '异常处理', 'backend', '受检异常、运行时异常与异常传播'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.exception');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, k.id
FROM (VALUES ('java-exception', 'java.exception')) AS v(slug, code)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.slug
JOIN knowledge_point k ON k.code = v.code
WHERE NOT EXISTS (
  SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = k.id
);
