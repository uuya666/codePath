-- Java 后端进阶：给已有课程 java-backend-basics 的「进阶要点」章节补 4 节课时（幂等写入）

-- 章节排序修正：原 V11 把「进阶要点」写成与「分层与数据访问」相同的 2，导致侧栏顺序不稳定
UPDATE chapter
SET sort_order = 3
WHERE title = '进阶要点'
  AND sort_order = 2
  AND course_id = (SELECT id FROM course WHERE slug = 'java-backend-basics');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.jvm', 'JVM 内存与 GC', 'backend', '运行时数据区与垃圾收集'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.jvm');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.concurrency', '并发与线程池', 'backend', '线程池参数与拒绝策略'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.concurrency');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.transaction', 'Spring 事务', 'backend', '传播行为与失效场景'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.transaction');

-- —— 课时 2：JVM 内存结构与对象分配 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jvm-memory-structure', 'JVM 内存结构与对象分配', 2,
       'https://docs.oracle.com/javase/specs/jvms/se17/html/index.html',
       '演示内容·基于 Oracle JVM 规范摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进阶要点'
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jvm-memory-structure');

-- —— 课时 3：垃圾回收与收集器选型 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'gc-and-collectors', '垃圾回收与收集器选型', 3,
       'https://docs.oracle.com/en/java/javase/17/gctuning/',
       '演示内容·基于 Oracle GC 调优指南摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进阶要点'
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'gc-and-collectors');

-- —— 课时 4：线程池与并发工具 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'thread-pool-and-concurrency', '线程池与并发工具', 4,
       'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/concurrent/ThreadPoolExecutor.html',
       '演示内容·基于 JDK API 文档摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进阶要点'
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'thread-pool-and-concurrency');

-- —— 课时 5：Spring 事务传播与失效场景 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'spring-transaction-pitfalls', 'Spring 事务传播与失效场景', 5,
       'https://docs.spring.io/spring-framework/reference/data-access/transaction.html',
       '演示内容·基于 Spring 官方文档摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co
JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进阶要点'
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'spring-transaction-pitfalls');

-- —— 内容块 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JVM 运行时数据区分两类：线程私有（程序计数器、虚拟机栈、本地方法栈）随线程创建与销毁；线程共享（堆、方法区）随进程存活。对象实例在堆上分配，绝大多数在新生代 Eden 区创建，经历多次 GC 仍存活的对象晋升到老年代。', NULL
FROM lesson l WHERE l.slug = 'jvm-memory-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '区域与常见异常',
       '| 区域 | 线程 | 主要存放 | 典型异常 |
| --- | --- | --- | --- |
| 堆 | 共享 | 对象实例、数组 | OutOfMemoryError: Java heap space |
| 虚拟机栈 | 私有 | 栈帧（局部变量、操作数栈） | StackOverflowError |
| 方法区 / 元空间 | 共享 | 类元数据、常量池 | OutOfMemoryError: Metaspace |
| 程序计数器 | 私有 | 当前字节码行号 | 无 |', NULL
FROM lesson l WHERE l.slug = 'jvm-memory-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TABLE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '排查顺序',
       '先取证再调参：看 GC 日志判断是否频繁 Full GC，用 jcmd <pid> GC.heap_info 看各代占用，必要时 jmap -dump 出堆快照做支配树分析。分不清「内存泄漏」还是「容量不足」就加大 -Xmx，只会把问题推迟。', NULL
FROM lesson l WHERE l.slug = 'jvm-memory-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'LINK', 4, NULL, 'Java 虚拟机规范（SE 17）',
       '运行时数据区与字节码执行的权威定义', 'https://docs.oracle.com/javase/specs/jvms/se17/html/index.html'
FROM lesson l WHERE l.slug = 'jvm-memory-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'LINK');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '分代回收建立在「多数对象朝生夕灭」的假设上：Minor GC 只扫新生代，速度快；Full GC 回收整堆，停顿长。选收集器本质是在吞吐量（单位时间处理量）与停顿时间（单次 GC 卡多久）之间取舍。', NULL
FROM lesson l WHERE l.slug = 'gc-and-collectors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常见收集器',
       '| 收集器 | 特点 | 适用场景 |
| --- | --- | --- |
| Serial | 单线程，实现简单，停顿明显 | 小堆、客户端程序 |
| Parallel | 多线程，追求吞吐量 | 批处理、离线任务 |
| G1 | 分区回收，可设置停顿目标 | 通用服务端，JDK 9 起默认 |
| ZGC | 并发标记整理，停顿与堆大小基本无关 | 大堆、低延迟要求 |', NULL
FROM lesson l WHERE l.slug = 'gc-and-collectors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TABLE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'bash', 'G1 常用启动参数',
       'java -Xms2g -Xmx2g -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -Xlog:gc*:file=gc.log:time,uptime -jar app.jar', NULL
FROM lesson l WHERE l.slug = 'gc-and-collectors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '容器里的坑',
       '容器内存受限时，-Xmx 必须小于容器 limit 并给元空间、线程栈、堆外内存留余量；JDK 10+ 已默认识别容器配额，老版本需显式设 -XX:MaxRAMPercentage，否则可能被 OOM Kill 而不是抛 OutOfMemoryError。', NULL
FROM lesson l WHERE l.slug = 'gc-and-collectors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ThreadPoolExecutor 的调度顺序不是「先扩容再排队」，而是：核心线程未满就新建线程；核心线程满了进队列；队列满了才扩容到最大线程数；仍满则执行拒绝策略。理解了这一点，才能解释「无界队列永远不会触发 maximumPoolSize」这个经典现象。', NULL
FROM lesson l WHERE l.slug = 'thread-pool-and-concurrency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '四种拒绝策略',
       '| 策略 | 行为 | 使用建议 |
| --- | --- | --- |
| AbortPolicy | 抛 RejectedExecutionException | 默认，调用方必须处理 |
| CallerRunsPolicy | 由提交任务的线程自己执行 | 天然反压，适合可降速的场景 |
| DiscardPolicy | 静默丢弃新任务 | 仅用于可丢的监控上报 |
| DiscardOldestPolicy | 丢队列最旧任务再重试 | 只关心最新数据的场景 |', NULL
FROM lesson l WHERE l.slug = 'thread-pool-and-concurrency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TABLE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '显式构造线程池',
       'ThreadPoolExecutor pool = new ThreadPoolExecutor(\n    8, 16, 60, TimeUnit.SECONDS,\n    new ArrayBlockingQueue<>(200),\n    r -> new Thread(r, "order-worker"),\n    new ThreadPoolExecutor.CallerRunsPolicy());', NULL
FROM lesson l WHERE l.slug = 'thread-pool-and-concurrency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '为什么不用 Executors 工厂方法',
       'newFixedThreadPool / newSingleThreadExecutor 用的是无界 LinkedBlockingQueue，任务堆积时不会拒绝，直到堆被打满；newCachedThreadPool 的最大线程数是 Integer.MAX_VALUE，高并发下可能创建海量线程。生产环境建议显式构造并给线程命名，方便排查。', NULL
FROM lesson l WHERE l.slug = 'thread-pool-and-concurrency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '@Transactional 依赖 Spring AOP 代理生效：调用必须经过代理对象。同类内部 this 自调用、private/final 方法、未被容器管理的对象，都不会触发事务拦截。默认只对 RuntimeException 和 Error 回滚，受检异常需显式写 rollbackFor。', NULL
FROM lesson l WHERE l.slug = 'spring-transaction-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常用传播行为',
       '| 传播行为 | 语义 | 典型用途 |
| --- | --- | --- |
| REQUIRED（默认） | 有事务则加入，无则新建 | 绝大多数业务方法 |
| REQUIRES_NEW | 挂起当前事务，独立新建 | 记录日志、发通知，不受主事务回滚影响 |
| NESTED | 嵌套子事务，靠保存点回滚 | 部分失败不影响外层 |
| SUPPORTS | 有则加入，无则以非事务执行 | 查询方法 |', NULL
FROM lesson l WHERE l.slug = 'spring-transaction-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TABLE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '自调用导致事务失效',
       '@Service\npublic class OrderService {\n\n    public void create() {\n        this.saveItems(); // 走的是 this，不是代理对象，@Transactional 不生效\n    }\n\n    @Transactional(rollbackFor = Exception.class)\n    public void saveItems() {\n        // 写库操作\n    }\n}', NULL
FROM lesson l WHERE l.slug = 'spring-transaction-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'CODE');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 4, NULL, '排查清单',
       '按顺序核对：方法是否 public、是否被同类自调用、异常是否被 try-catch 吞掉、是否被 async/新线程隔离、表引擎与数据源是否支持事务。都正常再去看连接池与隔离级别。', NULL
FROM lesson l WHERE l.slug = 'spring-transaction-pitfalls'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.block_type = 'TIP');

-- —— 知识点关联 ——
INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id
FROM lesson l
JOIN knowledge_point kp ON kp.code = 'java.jvm'
WHERE l.slug IN ('jvm-memory-structure', 'gc-and-collectors')
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id
FROM lesson l
JOIN knowledge_point kp ON kp.code = 'java.concurrency'
WHERE l.slug = 'thread-pool-and-concurrency'
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id
FROM lesson l
JOIN knowledge_point kp ON kp.code = 'java.transaction'
WHERE l.slug = 'spring-transaction-pitfalls'
  AND NOT EXISTS (
    SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id
  );

-- 课程有实质更新，刷新更新时间（课程中心按 updated_at 倒序）
UPDATE course
SET updated_at = CURRENT_TIMESTAMP
WHERE slug = 'java-backend-basics';
