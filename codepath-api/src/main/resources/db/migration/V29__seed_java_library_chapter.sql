-- 「Java 常用类库」章节：6 节课时（日期时间 / 正则 / Scanner / Object / 文档注释 / 常用类库）

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, v.slug, v.title, v.sort_order, v.source_url,
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM (VALUES
  ('java-date-time', 'Java 日期时间', 1, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/time/package-summary.html'),
  ('java-regex', 'Java 正则表达式', 2, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/regex/Pattern.html'),
  ('java-scanner', 'Java Scanner 类', 3, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/Scanner.html'),
  ('java-object', 'Java Object 类', 4, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/lang/Object.html'),
  ('java-javadoc', 'Java 文档注释', 5, 'https://docs.oracle.com/en/java/javase/17/docs/specs/man/javadoc.html'),
  ('java-common-libs', 'Java 常用类库', 6, 'https://docs.oracle.com/en/java/javase/17/docs/api/')
) AS v(slug, title, sort_order, source_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java 常用类库'
WHERE NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = v.slug);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, v.block_type, v.sort_order, v.language, v.title, v.body_md, v.external_url
FROM (VALUES
  ('java-date-time', 'PARAGRAPH', 1, NULL, NULL,
   'java.time 取代了 Date 与 Calendar：LocalDate / LocalTime / LocalDateTime 表示不带时区的日期时间，Instant 表示时间轴上的一个点，ZonedDateTime 带时区。所有类型都不可变，任何运算都返回新对象。', NULL),
  ('java-date-time', 'CODE', 2, 'java', '常用写法',
   'LocalDate today = LocalDate.now();
LocalDate due = today.plusDays(7);
long days = ChronoUnit.DAYS.between(today, due);

DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
Instant start = Instant.now();
ZonedDateTime beijing = start.atZone(ZoneId.of("Asia/Shanghai"));
System.out.println(beijing.format(fmt));', NULL),
  ('java-date-time', 'TIP', 3, NULL, '选型与坑',
   '数据库 DATETIME 对应 LocalDateTime，跨时区存储用 Instant 配 TIMESTAMP。SimpleDateFormat 非线程安全，新代码别用；月份从 1 开始（旧 Calendar 从 0 开始，别混）。', NULL),
  ('java-date-time', 'LINK', 4, NULL, 'java.time 包说明',
   'LocalDate、Duration、ZoneId 等类的官方文档', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/time/package-summary.html'),

  ('java-regex', 'PARAGRAPH', 1, NULL, NULL,
   '正则用 Pattern 编译、Matcher 匹配，String 的 matches / replaceAll / split 内部也是这套。写正则先确认要匹配的边界，再加分组，最后才考虑量词。', NULL),
  ('java-regex', 'CODE', 2, 'java', '校验与分组提取',
   'Pattern phone = Pattern.compile("^1[3-9]\\d{9}$");
boolean ok = phone.matcher("13800138000").matches();

Matcher m = Pattern.compile("(\\w+)=(\\d+)").matcher("a=1, b=22");
while (m.find()) {
    System.out.println(m.group(1) + " -> " + m.group(2));
}', NULL),
  ('java-regex', 'TIP', 3, NULL, '两个高频错误',
   'split 的参数是正则，按点号切分要写 split("\\.")，否则点号被当成「任意字符」。matches 要求整串匹配，find 才是查找子串；能不用正则就别用，复杂模式会回溯爆炸。', NULL),
  ('java-regex', 'LINK', 4, NULL, 'Pattern 类文档',
   '元字符、分组、贪婪与懒惰匹配的完整语法', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/regex/Pattern.html'),

  ('java-scanner', 'PARAGRAPH', 1, NULL, NULL,
   'Scanner 从 InputStream、文件或字符串按分隔符读取 token，适合命令行交互和简单的文本解析。它会缓冲输入，所以 nextInt 之后直接 nextLine 常常读到空串。', NULL),
  ('java-scanner', 'CODE', 2, 'java', '混用 nextInt 与 nextLine',
   'try (Scanner sc = new Scanner(System.in)) {
    int n = sc.nextInt();
    sc.nextLine();                 // 吃掉数字后面残留的换行
    String line = sc.nextLine();
    System.out.println(n + " / " + line);
}', NULL),
  ('java-scanner', 'TIP', 3, NULL, '性能与边界',
   '读大量数据时 Scanner 偏慢，改用 BufferedReader 加 split。取值前先 hasNextInt() 判断，避免 InputMismatchException；Scanner 也要关闭，否则文件句柄泄漏。', NULL),
  ('java-scanner', 'LINK', 4, NULL, 'Scanner 类文档',
   'next / hasNext 系列方法与分隔符设置', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/Scanner.html'),

  ('java-object', 'PARAGRAPH', 1, NULL, NULL,
   'Object 是所有类的根，equals / hashCode / toString 决定了对象在集合与日志里的表现。约定是：equals 相等则 hashCode 必须相等，反之不要求。', NULL),
  ('java-object', 'CODE', 2, 'java', '三个方法一起重写',
   'public final class Point {
    private final int x, y;
    public Point(int x, int y) { this.x = x; this.y = y; }

    @Override public boolean equals(Object o) {
        return o instanceof Point p && p.x == x && p.y == y;
    }
    @Override public int hashCode() { return Objects.hash(x, y); }
    @Override public String toString() { return "Point(" + x + ", " + y + ")"; }
}', NULL),
  ('java-object', 'TIP', 3, NULL, '只重写 equals 是定时炸弹',
   '只重写 equals 不重写 hashCode，对象放进 HashMap 会取不出来。允许子类相等用 instanceof，要求严格同类型用 getClass；JDK 16 起 record 会自动生成这三个方法。', NULL),
  ('java-object', 'LINK', 4, NULL, 'Object 类文档',
   'equals、hashCode、toString、getClass 的契约', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/lang/Object.html'),

  ('java-javadoc', 'PARAGRAPH', 1, NULL, NULL,
   '文档注释 /** ... */ 写在类、方法、字段前，用 @param / @return / @throws / @since 描述契约，javadoc 工具据此生成 HTML。它是唯一会被工具消费的注释，普通注释不会。', NULL),
  ('java-javadoc', 'CODE', 2, 'java', '写契约而不是写实现',
   '/**
 * 按订单号查询订单。
 *
 * @param orderNo 订单号，不能为空
 * @return 订单快照，不存在时返回 Optional.empty()
 * @throws IllegalArgumentException 订单号格式非法
 */
public Optional<Order> findByNo(String orderNo) { ... }', NULL),
  ('java-javadoc', 'TIP', 3, NULL, '文档过期比没有更糟',
   '改代码要同步改注释。生成文档：javadoc -d docs -encoding UTF-8 src/main/java。团队规范里应把 public 方法必须带 @param / @return 写进检查项。', NULL),
  ('java-javadoc', 'LINK', 4, NULL, 'javadoc 工具文档',
   '标签用法与文档生成参数', 'https://docs.oracle.com/en/java/javase/17/docs/specs/man/javadoc.html'),

  ('java-common-libs', 'PARAGRAPH', 1, NULL, NULL,
   '标准库够用的场景不要引三方包：字符串、集合、日期、文件读写都有官方实现。判断标准是「三行代码能写完的不引依赖」，引依赖前先看维护状态与体积。', NULL),
  ('java-common-libs', 'TABLE', 2, NULL, '常用包速查',
   '| 包 | 常用类 | 用途 |
| --- | --- | --- |
| java.lang | String、Math、System、Thread | 无需导入的基础类 |
| java.util | List、Map、Optional、Objects | 集合与工具方法 |
| java.time | LocalDate、Duration、Instant | 日期时间计算 |
| java.nio.file | Path、Files | 文件与目录操作 |
| java.util.concurrent | ExecutorService、ConcurrentHashMap | 并发容器与线程池 |', NULL),
  ('java-common-libs', 'TIP', 3, NULL, '两个省事的工具类',
   'Objects.requireNonNull / equals / hash 能省掉大量判空与样板；Optional 只用于返回值表达「可能没有」，不要当字段或参数类型用。', NULL),
  ('java-common-libs', 'LINK', 4, NULL, 'Java SE 17 API 索引',
   '全部标准库包与类的检索入口', 'https://docs.oracle.com/en/java/javase/17/docs/api/')
) AS v(lesson_slug, block_type, sort_order, language, title, body_md, external_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.lesson_slug
WHERE NOT EXISTS (
  SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = v.sort_order
);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.datetime', '日期与时间', 'backend', 'java.time 的不可变时间模型'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.datetime');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, k.id
FROM (VALUES
  ('java-date-time', 'java.datetime'),
  ('java-regex', 'java.string'),
  ('java-scanner', 'java.syntax'),
  ('java-object', 'java.oop'),
  ('java-javadoc', 'java.jdk'),
  ('java-common-libs', 'java.jdk')
) AS v(slug, code)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.slug
JOIN knowledge_point k ON k.code = v.code
WHERE NOT EXISTS (
  SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = k.id
);
