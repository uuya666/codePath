# -*- coding: utf-8 -*-
"""高频面试题精选（加深版）：对齐《Java 大厂面试专题》考点清单。

8 章 × 3 节；复用 hashmap-basics-qa / tcp-http-qa / os-process-thread-qa。
正文为训练用原创提纲，不复制第三方课件原文。
"""

CHAPTERS = []

# —— 1. Java 集合 ——
CHAPTERS.append({
    'title': 'Java 集合',
    'lessons': [
        {
            'slug': 'hashmap-basics-qa',
            'title': 'HashMap 常考问答',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '说清实现原理：数组 + 链表/树、hash 扰动、下标计算、冲突处理。'
                 '扩容：阈值、2 的次幂长度原因、迁移。'
                 '对比 JDK7/8 差异只谈你核实过的版本，引用官方源码注释。'),
                ('TABLE', None, 'put 流程口述',
                 '| 步 | 内容 |\n'
                 '| --- | --- |\n'
                 '| 1 | 算 hash、定位桶 |\n'
                 '| 2 | 空桶直接放；冲突则链/树 |\n'
                 '| 3 | key 相等则覆盖 |\n'
                 '| 4 | 超阈值扩容 |\n'),
                ('CODE', 'java', '容量取模直觉（示意）',
                 '// 长度为 2^n 时，(n - 1) & hash 等价于取模且更快\n'
                 'int index = (table.length - 1) & hash;'),
                ('TIP', None, '追问',
                 '树化/退化阈值？负载 0.75？多线程死循环历史问题？ConcurrentHashMap 差异？'),
            ],
        },
        {
            'slug': 'arraylist-linkedlist-qa',
            'title': 'ArrayList 与 LinkedList',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '随机访问、尾部追加、迭代删除场景不同。'
                 '数组下标从 0：偏移计算简单；勿背「索引从 1 不行」的玄学说法。'),
                ('TABLE', None, '选型',
                 '| 场景 | 更常见 |\n'
                 '| --- | --- |\n'
                 '| get(i) 多 | ArrayList |\n'
                 '| 只在两端插删且已持节点 | LinkedList |\n'
                 '| 作为栈/队列 | 优先 ArrayDeque |\n'),
                ('TIP', None, '追问',
                 'fail-fast？subList 陷阱？ensureCapacity？'),
            ],
        },
        {
            'slug': 'concurrent-hashmap-qa',
            'title': 'ConcurrentHashMap 常考',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '为何不用 Hashtable / 全局锁 HashMap。'
                 'JDK8：CAS + synchronized 桶级；扩容协助。'
                 'size/count 近似；不允许 null key/value。'),
                ('TIP', None, '追问',
                 '计算 size 怎么做？与 Collections.synchronizedMap 比？'),
            ],
        },
    ],
})

# —— 2. 并发编程 ——
CHAPTERS.append({
    'title': '并发编程',
    'lessons': [
        {
            'slug': 'os-process-thread-qa',
            'title': '进程、线程与锁常考问答',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '进程 vs 线程；并行 vs 并发。'
                 '创建方式：Thread / Runnable / Callable+Future / 线程池。'
                 'run 与 start；wait/notify vs sleep；如何优雅停止（中断，勿 stop）。'),
                ('TABLE', None, '锁相关',
                 '| 点 | 要点 |\n'
                 '| --- | --- |\n'
                 '| synchronized | 监视器、可重入、锁升级直觉 |\n'
                 '| Lock | 显式、可中断、条件队列 |\n'
                 '| 死锁 | 四条件、jstack 诊断 |\n'
                 '| CAS | 乐观、ABA |\n'),
                ('TIP', None, '追问',
                 '保证 T1→T2→T3 顺序？notify vs notifyAll？'),
            ],
        },
        {
            'slug': 'volatile-aqs-qa',
            'title': 'volatile 与 AQS',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'volatile：可见性与有序性，不保证复合操作原子性。'
                 'AQS：state + CLH 变体队列；独占/共享；公平与非公平。'
                 'ReentrantLock / CountDownLatch / Semaphore 都建在 AQS 上。'),
                ('TIP', None, '追问',
                 '指令重排与 happens-before？获取锁失败如何入队？'),
            ],
        },
        {
            'slug': 'threadpool-juc-qa',
            'title': '线程池参数与拒绝策略',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'core/max/keepAlive/queue/handler/factory。'
                 '执行顺序：core → 队列 → max → 拒绝。'
                 '禁止无脑 Executors 无界队列；监控活跃数与队列长度。'),
                ('TABLE', None, '拒绝策略',
                 '| 策略 | 行为 |\n'
                 '| --- | --- |\n'
                 '| AbortPolicy | 抛异常 |\n'
                 '| CallerRuns | 调用者跑 |\n'
                 '| Discard | 丢弃 |\n'
                 '| DiscardOldest | 丢队头 |\n'),
                ('TIP', None, '追问',
                 '如何平滑关闭？IO 密集与 CPU 密集池怎么定大小？'),
            ],
        },
    ],
})

# —— 3. JVM ——
CHAPTERS.append({
    'title': 'JVM 虚拟机',
    'lessons': [
        {
            'slug': 'jvm-memory-qa',
            'title': '运行时数据区',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '程序计数器、虚拟机栈、本地方法栈、堆、方法区/元空间、直接内存。'
                 '堆是对象主战场；栈帧含局部变量与操作数栈；元空间在本地内存。'),
                ('TABLE', None, '对照',
                 '| 区域 | 常问 |\n'
                 '| --- | --- |\n'
                 '| 堆 | 新生代/老年代、OOM |\n'
                 '| 栈 | StackOverflow、线程私有 |\n'
                 '| 元空间 | 类元数据、泄漏 |\n'
                 '| 直接内存 | NIO、谁回收 |\n'),
                ('TIP', None, '追问',
                 '堆栈区别一句话？哪些是线程共享？'),
            ],
        },
        {
            'slug': 'jvm-classload-qa',
            'title': '类加载与双亲委派',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '加载→链接（验证/准备/解析）→初始化。'
                 '双亲委派：先委派父加载器，避免核心类被篡改、保证唯一性。'
                 '打破场景（SPI 等）点到即可，结合你用过的例子。'),
                ('TIP', None, '追问',
                 '有哪些类加载器？自定义加载器何时用？'),
            ],
        },
        {
            'slug': 'jvm-gc-qa',
            'title': 'GC、引用与排查',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'GC Roots；标记清除/复制/整理直觉；Minor / Mixed / Full 差异。'
                 '强软弱虚引用。'
                 '调优：先用工具看再改参数；CPU 飙高看热点栈，内存看 dump。'),
                ('TABLE', None, '工具',
                 '| 目的 | 工具例 |\n'
                 '| --- | --- |\n'
                 '| 实时 | jstat / jcmd |\n'
                 '| 栈 | jstack |\n'
                 '| 堆 | jmap + MAT/VisualVM |\n'),
                ('TIP', None, '追问',
                 '常见调优参数你改过哪些？如何判断内存泄漏？'),
            ],
        },
    ],
})

# —— 4. Redis ——
CHAPTERS.append({
    'title': 'Redis',
    'lessons': [
        {
            'slug': 'redis-interview-qa',
            'title': '项目场景与缓存三兄弟',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '开场常问：项目里 Redis 用在哪——缓存、锁、计数、Token、延迟队列。'
                 '据此展开穿透/击穿/雪崩、双写、持久化、过期与淘汰。'),
                ('TABLE', None, '三兄弟',
                 '| 问题 | 含义 | 对策方向 |\n'
                 '| --- | --- | --- |\n'
                 '| 穿透 | 查不存在的数据打到 DB | 空值缓存、布隆、校验 |\n'
                 '| 击穿 | 热点 key 过期 | 互斥重建、逻辑过期 |\n'
                 '| 雪崩 | 大量同时失效 | 过期打散、多级、限流 |\n'),
                ('PARAGRAPH', None, None,
                 '布隆：位图 + 多哈希，有误判；适合拦截确定不存在的 id。'
                 '双写：常见「先库后删缓存」，讲清并发窗口与是否可接受。'),
                ('TIP', None, '追问',
                 '为何单线程快？淘汰策略怎么选？'),
            ],
        },
        {
            'slug': 'redis-persist-expire-qa',
            'title': '持久化与过期淘汰',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'RDB 快照 vs AOF 日志；混合持久化取舍。'
                 '过期：惰性删除 + 定期删除。'
                 '内存满了走淘汰策略（volatile-*/allkeys-*），按业务选。'),
                ('TIP', None, '追问',
                 'AOF 重写干什么？缓存当主存时持久化意义？'),
            ],
        },
        {
            'slug': 'redis-lock-cluster-qa',
            'title': '分布式锁与集群',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '锁：SET NX EX + 唯一 value 防误删；续期；主从切换可能丢锁。'
                 'Redisson 可重入与看门狗要能说清「在做什么」。'
                 '主从复制、哨兵故障转移、分片集群槽位；脑裂风险。'),
                ('CODE', 'text', '锁口述要点',
                 '1. 加锁：SET key token NX EX ttl\n'
                 '2. 解锁：校验 token 再 DEL（Lua）\n'
                 '3. 业务超时 vs 锁 ttl：续期或冗余设计\n'
                 '4. 集群：红锁争议大，优先讲清业务可接受的一致性'),
                ('TIP', None, '追问',
                 '抢券流程怎么防超卖？哨兵脑裂你怎么处理？'),
            ],
        },
    ],
})

# —— 5. MySQL ——
CHAPTERS.append({
    'title': 'MySQL 数据库',
    'lessons': [
        {
            'slug': 'mysql-index-qa',
            'title': '慢查询、索引与优化',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '定位：慢日志 → EXPLAIN → 是否回表/临时表/filesort。'
                 '索引：B+ 树、聚簇 vs 二级、覆盖索引、最左前缀、失效场景、深分页。'),
                ('TABLE', None, '失效与原则',
                 '| 主题 | 要点 |\n'
                 '| --- | --- |\n'
                 '| 失效 | 对列套函数、隐式转换、前导模糊、错误顺序 |\n'
                 '| 创建 | 区分度、覆盖、控制数量 |\n'
                 '| 引擎 | InnoDB 事务/行锁 vs MyISAM 历史对比 |\n'),
                ('TIP', None, '追问',
                 '超大分页？联合索引列顺序怎么定？'),
            ],
        },
        {
            'slug': 'mysql-transaction-qa',
            'title': '事务、隔离与锁',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'ACID；脏读/不可重复读/幻读；隔离级别；InnoDB 默认可重复读直觉。'
                 '并发事务问题靠隔离级别 + 锁 + MVCC 组合解决。'),
                ('TIP', None, '追问',
                 '当前读 vs 快照读？间隙锁何时出现？'),
            ],
        },
        {
            'slug': 'mysql-mvcc-repl-qa',
            'title': 'MVCC、日志与主从',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'MVCC：多版本读，读写少冲突；undo 链直觉。'
                 'redo 持久化、undo 回滚/版本。'
                 '主从：binlog 角色；分库分表只谈真实经验。'),
                ('TIP', None, '追问',
                 '长事务危害？主从延迟怎么观测？'),
            ],
        },
    ],
})

# —— 6. Spring / MyBatis ——
CHAPTERS.append({
    'title': '框架（Spring / MyBatis）',
    'lessons': [
        {
            'slug': 'spring-bean-qa',
            'title': 'Bean、循环依赖与 AOP 事务',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '单例 Bean 不是线程安全银弹——状态才是问题。'
                 '生命周期：定义 → 实例化 → 属性 → 初始化回调 → 销毁。'
                 '循环依赖：三级缓存；构造器注入无法简单破解。'
                 '事务经 AOP 代理；失效：自调用、非 public、异常类型等。'),
                ('TABLE', None, '事务失效',
                 '| 场景 | 原因 |\n'
                 '| --- | --- |\n'
                 '| this.xxx() | 不走代理 |\n'
                 '| 非 public | 代理限制 |\n'
                 '| 检查异常 | 默认不回滚 |\n'
                 '| 传播误用 | 未按预期开事务 |\n'),
                ('TIP', None, '追问',
                 '项目里 AOP 用在哪？Boot 自动配置怎么落到 starter？'),
            ],
        },
        {
            'slug': 'spring-web-qa',
            'title': 'Spring MVC 与常用注解',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'DispatcherServlet 流程；Filter vs Interceptor。'
                 '注解分层：Spring 核心、MVC、Boot（`@SpringBootApplication` 等）分清职责。'),
                ('TIP', None, '追问',
                 '前后端分离后视图解析还走吗？统一异常怎么做？'),
            ],
        },
        {
            'slug': 'mybatis-cache-qa',
            'title': 'MyBatis 执行与缓存',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '执行流程：解析配置/映射 → Executor → 语句处理 → 结果映射。'
                 '延迟加载；一级缓存会话级、二级缓存 mapper 级——脏数据风险要会讲。'),
                ('TIP', None, '追问',
                 '为何生产常关二级缓存？#{} 与 ${} 差异？'),
            ],
        },
    ],
})

# —— 7. 消息中间件 ——
CHAPTERS.append({
    'title': '消息中间件',
    'lessons': [
        {
            'slug': 'mq-interview-qa',
            'title': '可靠投递三要素',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '不丢：生产者确认、消息持久化、消费者手动 ACK。'
                 '任一环关掉都会在对应故障下丢消息。'),
                ('TABLE', None, '对照',
                 '| 环节 | 机制 |\n'
                 '| --- | --- |\n'
                 '| 生产 | confirm / 事务消息 |\n'
                 '| 存储 | durable + 持久化消息 |\n'
                 '| 消费 | 业务成功后再 ACK |\n'),
                ('TIP', None, '追问',
                 '自动 ACK 的风险？'),
            ],
        },
        {
            'slug': 'mq-duplicate-dlx-qa',
            'title': '重复消费与死信延迟',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '至少一次投递 ⇒ 业务幂等（唯一键、状态机、Token）。'
                 '死信交换机：拒绝/过期/超长 → DLX；常用于延迟任务与失败隔离。'),
                ('TIP', None, '追问',
                 '延迟队列插件 vs TTL+DLX？'),
            ],
        },
        {
            'slug': 'mq-backlog-order-qa',
            'title': '堆积、顺序与高可用',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '百万堆积：扩容消费者、惰性队列、降级非关键、临时丢弃策略要业务批准。'
                 '顺序：单分区/单队列代价。'
                 '集群镜像/仲裁队列等按你用过的讲。'),
                ('TIP', None, '追问',
                 '和 Kafka 选型差异？事务消息怎么做最终一致？'),
            ],
        },
    ],
})

# —— 8. 微服务与场景 ——
CHAPTERS.append({
    'title': '微服务与场景',
    'lessons': [
        {
            'slug': 'tcp-http-qa',
            'title': 'TCP 与 HTTP 常考问答',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '微服务排障常回到网络：三次握手、TIME_WAIT、HTTP/1.1 vs HTTP/2。'
                 '引用 RFC；HTTPS 握手与证书直觉。'),
                ('TABLE', None, '提纲',
                 '| 点 | 要点 |\n'
                 '| --- | --- |\n'
                 '| 握手 | 序列号同步 |\n'
                 '| TIME_WAIT | 防旧包 |\n'
                 '| HTTP/2 | 多路复用 |\n'
                 '| 鉴权 | Cookie vs Authorization |\n'),
                ('TIP', None, '追问',
                 '网关限流与连接打满？'),
            ],
        },
        {
            'slug': 'microservice-gov-qa',
            'title': '注册发现、熔断限流',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '注册发现、负载均衡、配置、网关——按 Nacos/Eureka 等真实组件对比。'
                 '雪崩：超时、舱壁、限流、降级、熔断。'
                 '监控：Tracing（如 SkyWalking）+ 指标。'),
                ('TABLE', None, 'CAP/BASE',
                 '| 概念 | 口述 |\n'
                 '| --- | --- |\n'
                 '| C | 强一致 |\n'
                 '| A | 可用性 |\n'
                 '| P | 分区容忍 |\n'
                 '| BASE | 基本可用 + 最终一致 |\n'),
                ('TIP', None, '追问',
                 '自定义负载策略？网关限流算法？'),
            ],
        },
        {
            'slug': 'microservice-scene-qa',
            'title': '分布式事务、幂等与调度',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '分布式事务：Seata AT/TCC/XA、MQ 最终一致——只深挖一种你做过的。'
                 '接口幂等：Token+Redis、唯一约束、状态机。'
                 '任务调度：失败重试、路由策略、避免重复执行。'),
                ('TABLE', None, '场景题',
                 '| 题 | 答法 |\n'
                 '| --- | --- |\n'
                 '| 棘手问题 | STAR + 数据 |\n'
                 '| 上传安全 | 类型/大小/病毒/鉴权/OSS 策略 |\n'
                 '| 设计模式 | 结合项目（责任链等） |\n'),
                ('TIP', None, '自测',
                 '对照知识库章节：每天口述 3 题；项目深挖见流程课。'),
            ],
        },
    ],
})

COURSE = {
    'slug': 'common-interview-questions',
    'name': '高频面试题精选',
    'source_url': 'https://docs.oracle.com/en/java/javase/17/docs/api/index.html',
    'license': '演示内容·按公开文档与常见大厂考点整理的题解提纲·非第三方课件原文·仅供训练',
    'renames': [],
    'chapters': CHAPTERS,
}
