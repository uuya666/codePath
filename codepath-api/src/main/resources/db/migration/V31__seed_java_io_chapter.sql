-- 「Java IO、网络与并发」章节：7 节课时（Stream/File/IO / NIO Files / 序列化 / 网络编程 / 发送邮件 / 多线程编程 / Applet 基础）

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, v.slug, v.title, v.sort_order, v.source_url,
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM (VALUES
  ('java-stream-io', 'Java Stream、File、IO', 1, 'https://docs.oracle.com/javase/tutorial/essential/io/'),
  ('java-nio-files', 'Java NIO Files', 2, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/nio/file/Files.html'),
  ('java-serialization', 'Java 序列化', 3, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/io/Serializable.html'),
  ('java-network', 'Java 网络编程', 4, 'https://docs.oracle.com/javase/tutorial/networking/index.html'),
  ('java-mail', 'Java 发送邮件', 5, 'https://jakarta.ee/specifications/mail/'),
  ('java-threading', 'Java 多线程编程', 6, 'https://docs.oracle.com/javase/tutorial/essential/concurrency/'),
  ('java-applet', 'Java Applet 基础', 7, 'https://docs.oracle.com/javase/tutorial/deployment/applet/')
) AS v(slug, title, sort_order, source_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java IO、网络与并发'
WHERE NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = v.slug);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, v.block_type, v.sort_order, v.language, v.title, v.body_md, v.external_url
FROM (VALUES
  ('java-stream-io', 'PARAGRAPH', 1, NULL, NULL,
   'IO 流按方向分输入输出，按单位分字节流（InputStream / OutputStream）与字符流（Reader / Writer）。二进制用字节流，文本用字符流并显式指定编码；套一层缓冲流能显著减少系统调用。', NULL),
  ('java-stream-io', 'CODE', 2, 'java', '带缓冲的逐行读写',
   'try (BufferedReader reader = Files.newBufferedReader(path, StandardCharsets.UTF_8);
     BufferedWriter writer = Files.newBufferedWriter(out, StandardCharsets.UTF_8)) {
    String line;
    while ((line = reader.readLine()) != null) {
        writer.write(line.toUpperCase());
        writer.newLine();
    }
}', NULL),
  ('java-stream-io', 'TIP', 3, NULL, '编码与资源',
   '流必须用 try-with-resources 关闭，否则文件句柄泄漏。不要依赖平台默认编码，读写两端都写 StandardCharsets.UTF_8。大文件用缓冲，别一次 readAllBytes 把内存撑爆。', NULL),
  ('java-stream-io', 'LINK', 4, NULL, 'Basic I/O 教程',
   '字节流、字符流、缓冲流与对象流', 'https://docs.oracle.com/javase/tutorial/essential/io/'),

  ('java-nio-files', 'PARAGRAPH', 1, NULL, NULL,
   'NIO 的 Path 加 Files 取代了老 File：一次静态调用就能读写、复制、遍历、查属性，路径拼接也不再依赖平台分隔符。', NULL),
  ('java-nio-files', 'CODE', 2, 'java', '建目录、写文件、遍历',
   'Path dir = Path.of("data", "logs");
Files.createDirectories(dir);
Files.writeString(dir.resolve("a.log"), "hello\n", StandardCharsets.UTF_8);

try (Stream<Path> files = Files.list(dir)) {
    files.filter(p -> p.toString().endsWith(".log"))
         .forEach(System.out::println);
}', NULL),
  ('java-nio-files', 'TIP', 3, NULL, '流要关，删目录要递归',
   'Files.list 与 Files.walk 返回的 Stream 必须关闭（用 try-with-resources）。Files.delete 只能删空目录，递归删除要配合 walkFileTree，或 walk 后按路径长度倒序删除。', NULL),
  ('java-nio-files', 'LINK', 4, NULL, 'Files 类文档',
   '路径操作、属性读取与目录遍历', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/nio/file/Files.html'),

  ('java-serialization', 'PARAGRAPH', 1, NULL, NULL,
   '序列化把对象转成字节流，用于缓存、RPC 与深拷贝。类实现 Serializable 即可，serialVersionUID 决定版本兼容，transient 字段不参与序列化。', NULL),
  ('java-serialization', 'CODE', 2, 'java', '声明可序列化的会话对象',
   'public class Session implements Serializable {
    private static final long serialVersionUID = 1L;

    private String userId;
    private transient String token;   // 不写入字节流
}', NULL),
  ('java-serialization', 'TIP', 3, NULL, '安全问题与替代方案',
   '不要反序列化不可信数据，这是经典的反序列化漏洞入口；跨语言、跨版本场景用 JSON 或 Protobuf 更稳。改了类结构要同步 serialVersionUID，否则旧数据读出来会抛 InvalidClassException。', NULL),
  ('java-serialization', 'LINK', 4, NULL, 'Serializable 接口文档',
   '序列化契约、serialVersionUID 与 transient', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/io/Serializable.html'),

  ('java-network', 'PARAGRAPH', 1, NULL, NULL,
   'TCP 用 Socket 与 ServerSocket 提供可靠字节流，UDP 用 DatagramSocket 提供无连接数据报。做 HTTP 客户端直接用 java.net.http.HttpClient，不要自己拼报文。', NULL),
  ('java-network', 'CODE', 2, 'java', 'JDK 11 起的 HttpClient',
   'HttpClient client = HttpClient.newHttpClient();
HttpRequest req = HttpRequest.newBuilder(URI.create("https://example.com/api"))
        .header("Accept", "application/json")
        .timeout(Duration.ofSeconds(5))
        .GET().build();

HttpResponse<String> res = client.send(req, HttpResponse.BodyHandlers.ofString());
System.out.println(res.statusCode() + " " + res.body());', NULL),
  ('java-network', 'TIP', 3, NULL, '超时是必须项',
   'Socket 的 connect 与 read 都要设超时，否则线程可能永久阻塞。生产环境用连接池加重试，重试前确认接口幂等；同步客户端不要放在事件循环线程里调用。', NULL),
  ('java-network', 'LINK', 4, NULL, 'Custom Networking 教程',
   'Socket、URL 与网络接口的基础用法', 'https://docs.oracle.com/javase/tutorial/networking/index.html'),

  ('java-mail', 'PARAGRAPH', 1, NULL, NULL,
   '发邮件走 SMTP：用 Jakarta Mail（旧的 javax.mail）创建 Session 与 MimeMessage，再由 Transport 投递。主流邮箱要求使用授权码而非登录密码，并强制启用 TLS。', NULL),
  ('java-mail', 'CODE', 2, 'java', '配置 SMTP 会话',
   'Properties props = new Properties();
props.put("mail.smtp.host", "smtp.example.com");
props.put("mail.smtp.port", "587");
props.put("mail.smtp.starttls.enable", "true");
props.put("mail.smtp.auth", "true");

Session session = Session.getInstance(props, new Authenticator() {
    protected PasswordAuthentication getPasswordAuthentication() {
        return new PasswordAuthentication(user, appPassword);
    }
});', NULL),
  ('java-mail', 'TIP', 3, NULL, '凭据与限流',
   '账号授权码放配置中心或环境变量，不要写进代码仓库。发送是阻塞操作，放线程池或消息队列异步执行；批量发送注意服务商频率限制，否则容易被判为垃圾邮件。', NULL),
  ('java-mail', 'LINK', 4, NULL, 'Jakarta Mail 规范',
   'SMTP 会话、MimeMessage 与附件处理', 'https://jakarta.ee/specifications/mail/'),

  ('java-threading', 'PARAGRAPH', 1, NULL, NULL,
   '线程创建成本高，生产环境统一用线程池：ExecutorService 提交任务，Future 取结果，CompletableFuture 编排依赖。共享可变状态要么加锁，要么改成不可变或线程封闭。', NULL),
  ('java-threading', 'CODE', 2, 'java', '线程池提交与回收',
   'ExecutorService pool = Executors.newFixedThreadPool(4);
try {
    Future<Integer> f = pool.submit(() -> 1 + 1);
    System.out.println(f.get(2, TimeUnit.SECONDS));
} finally {
    pool.shutdown();
}', NULL),
  ('java-threading', 'TIP', 3, NULL, '无界队列会 OOM',
   'newFixedThreadPool 用无界队列，任务堆积会撑爆内存，建议直接 new ThreadPoolExecutor 指定队列容量与拒绝策略。JDK 21 的虚拟线程适合 IO 密集，不适合 CPU 密集和长 synchronized 阻塞。', NULL),
  ('java-threading', 'LINK', 4, NULL, 'Concurrency 教程',
   '线程、同步、并发容器与 Fork/Join', 'https://docs.oracle.com/javase/tutorial/essential/concurrency/'),

  ('java-applet', 'PARAGRAPH', 1, NULL, NULL,
   'Applet 是早期在浏览器里运行 Java 的容器，1995 年随 JDK 1.0 推出，JDK 9 标记废弃，JDK 17 已移除。现代浏览器不再支持 NPAPI 插件，这项技术只剩历史价值。', NULL),
  ('java-applet', 'CODE', 2, 'java', '历史写法（JDK 17 起无法编译）',
   'public class HelloApplet extends java.applet.Applet {
    @Override public void paint(Graphics g) {
        g.drawString("Hello", 20, 20);
    }
}', NULL),
  ('java-applet', 'TIP', 3, NULL, '迁移方向',
   '桌面端改用 JavaFX 或 Swing 打包成本地应用，浏览器端改用 Web 前端加后端接口。维护老系统时优先安排迁移，新项目不要引入 Applet。', NULL),
  ('java-applet', 'LINK', 4, NULL, 'Applet 部署教程（归档）',
   '了解 Applet 生命周期与替代方案', 'https://docs.oracle.com/javase/tutorial/deployment/applet/')
) AS v(lesson_slug, block_type, sort_order, language, title, body_md, external_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.lesson_slug
WHERE NOT EXISTS (
  SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = v.sort_order
);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.io', 'IO 与文件操作', 'backend', '字节流、字符流、NIO 与序列化'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.io');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.net', '网络编程', 'backend', 'Socket、HTTP 客户端与 SMTP 投递'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.net');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, k.id
FROM (VALUES
  ('java-stream-io', 'java.io'),
  ('java-nio-files', 'java.io'),
  ('java-serialization', 'java.io'),
  ('java-network', 'java.net'),
  ('java-mail', 'java.net'),
  ('java-threading', 'java.concurrency'),
  ('java-applet', 'java.jdk')
) AS v(slug, code)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.slug
JOIN knowledge_point k ON k.code = v.code
WHERE NOT EXISTS (
  SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = k.id
);
