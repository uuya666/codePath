# -*- coding: utf-8 -*-
"""可观测性入门：1 章 1 节 -> 8 章 20 节。"""

CHAPTERS = []

# ── 第 1 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '可观测性的基本盘',
    'lessons': [
        {
            'slug': 'logs-metrics-traces',
            'title': '日志、指标、链路',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '日志回答「发生了什么」，指标回答「现在怎样」，链路回答「请求走过哪里」。'
                 '三者不是三套系统，而是同一件事的三个视角，靠同一个 trace id 串起来。'
                 '缺了任何一个，排障时就会陷入「知道出事了但不知道在哪」或「知道在哪但不知道多严重」。'),
                ('PARAGRAPH', None, None,
                 '三者的成本结构完全不同，这决定了采样策略。'
                 '指标是聚合后的数字，一条时间序列无论多少请求都只占固定空间；'
                 '链路是每个请求一条记录，量大到必须采样；'
                 '日志介于两者之间，通过级别和采样控制。'
                 '所以指标全量采集、链路按比例采样、日志只记必要字段，是最常见的组合。'),
                ('CODE', 'java', '三类数据同时产出',
                 '// 指标：计数器 + 直方图，只记数字，成本固定\n'
                 'Counter orders = Counter.build()\n'
                 '    .name("order_created_total").help("下单总数").register();\n'
                 'Histogram latency = Histogram.build()\n'
                 '    .name("order_create_seconds").help("下单耗时").register();\n'
                 '\n'
                 '// 链路：给当前请求开一个 span，记录关键属性\n'
                 'Span span = tracer.nextSpan().name("createOrder").start();\n'
                 'try (Tracer.SpanInScope ws = tracer.withSpanInScope(span)) {\n'
                 '    span.tag("order.channel", channel);\n'
                 '    orders.increment();\n'
                 '    // ...\n'
                 '} finally {\n'
                 '    span.finish();\n'
                 '}\n'
                 '\n'
                 '// 日志：结构化输出，带上 traceId 才能和上面两个对上\n'
                 'log.info("order created orderId={} amount={} traceId={}",\n'
                 '         orderId, amount, currentTraceId());'),
                ('TABLE', None, '三类信号的取舍',
                 '| 维度 | 日志 | 指标 | 链路 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| 回答的问题 | 发生了什么 | 现在什么水平 | 请求经过了哪些环节 |\n'
                 '| 数据形态 | 离散事件 | 时间序列数字 | 调用树 |\n'
                 '| 存储成本 | 高（与量成正比） | 低（与维度成正比） | 中（取决于采样率） |\n'
                 '| 查询方式 | 全文检索 | 聚合与对比 | 按 traceId 还原 |\n'
                 '| 典型工具 | Loki、ELK | Prometheus、Micrometer | Jaeger、Tempo |'),
                ('TIP', None, '不要三套系统各自为政',
                 '最常见的问题是：日志里用 requestId、链路里用 traceId、网关又生成一个 spanId，'
                 '三套 id 互不相关。出事时想在日志里搜某个慢请求，根本搜不到。'
                 '统一用 W3C Trace Context 的 traceId，让框架自动注入到日志 MDC，'
                 '这是可观测性建设里投入产出比最高的一步。'),
            ],
        },
        {
            'slug': 'observability-why',
            'title': '为什么监控不够用',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '传统监控是「已知问题的已知答案」：你预想到 CPU 会高、队列会堆积，于是配了阈值告警。'
                 '但线上故障里很大一部分是「没预想到的组合」——某个用户的特殊数据触发了慢查询，'
                 '某个下游的超时引发了重试风暴。'
                 '可观测性要解决的是「未知问题的未知答案」：不预设问题，而是保留足够的信息去现场还原。'),
                ('CODE', 'bash', '从「是什么坏了」到「为什么坏」',
                 '# 监控视角：哪个指标越界了\n'
                 '# 告警：http_server_requests_seconds 的 p99 > 2s\n'
                 '\n'
                 '# 可观测视角：哪些请求慢、慢在哪一段、有什么共同点\n'
                 '# 1. 从指标下钻到具体请求（按 endpoint、status 拆分）\n'
                 'curl -s "http://prom:9090/api/v1/query?query=\\\n'
                 'histogram_quantile(0.99, sum by (uri) (rate(http_server_requests_seconds_bucket[5m])))"\n'
                 '\n'
                 '# 2. 拿 traceId 还原这条请求的调用树\n'
                 '# 3. 用 traceId 搜同一时间窗口内同类请求的日志\n'
                 '# 4. 对比「正常请求」与「慢请求」的属性差异\n'
                 'trace_span_duration_seconds{service="order"}\n'
                 '  > 2 unless ignoring(trace_id) trace_span_duration_seconds{service="order"} < 0.5'),
                ('PARAGRAPH', None, None,
                 '上面这套「下钻」路径是可观测性的核心价值：从聚合指标发现异常，'
                 '到单条链路定位环节，再到日志看清上下文，最后用属性对比找出差异。'
                 '缺少任何一环，都会退化成「重启试试」或「加日志再发一版」——'
                 '后者尤其致命，因为故障现场已经被下一次发布覆盖了。'),
                ('TABLE', None, '监控与可观测性的区别',
                 '| 维度 | 监控 | 可观测性 |\n'
                 '| --- | --- | --- |\n'
                 '| 面向 | 已知的失败模式 | 未知的失败模式 |\n'
                 '| 手段 | 阈值告警 | 下钻与关联分析 |\n'
                 '| 数据 | 聚合指标为主 | 指标 + 日志 + 链路 |\n'
                 '| 提问方式 | 是不是超过了阈值 | 为什么这批请求慢 |\n'
                 '| 建设重点 | 告警规则 | 上下文完整性 |'),
                ('TIP', None, '先有好问题，再有数据',
                 '不要一上来就上全套工具。先列三个真实发生过的故障，'
                 '问「如果现在重演，我需要哪些数据才能在十分钟内定位」，'
                 '按这个清单去补埋点。'
                 '工具买得再多，没埋对地方一样查不出来；反过来，埋点对了，'
                 '哪怕只有日志和 grep 也能排掉大部分问题。'),
            ],
        },
    ],
})

# ── 第 2 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '日志',
    'lessons': [
        {
            'slug': 'structured-logging',
            'title': '结构化日志',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '「2026-12-01 10:23:41 INFO 用户 12345 下单成功 金额 399」这种日志，人看着舒服，机器没法查。'
                 '结构化日志把每个信息放进字段里，输出一行 JSON：'
                 '字段可索引、可聚合、可过滤，也不怕中英文混排导致的切词问题。'),
                ('CODE', 'java', '一行 JSON 包含什么',
                 '// 推荐：固定字段 + 业务字段，全部结构化\n'
                 'log.info("order created",\n'
                 '    kv("orderId", orderId),\n'
                 '    kv("userId", userId),\n'
                 '    kv("amount", amount),\n'
                 '    kv("channel", channel),\n'
                 '    kv("itemCount", items.size()));\n'
                 '\n'
                 '// 输出（logstash-logback-encoder）\n'
                 '// {"@timestamp":"2026-12-01T10:23:41.512Z","level":"INFO",\n'
                 '//  "message":"order created","logger":"OrderService",\n'
                 '//  "traceId":"9f3c1ab2d4e5","spanId":"a1b2c3",\n'
                 '//  "orderId":"O20261201001","userId":"12345",\n'
                 '//  "amount":399.00,"channel":"app","itemCount":2}\n'
                 '\n'
                 '// 反例：拼字符串，查的时候只能全文模糊匹配\n'
                 'log.info("order created orderId=" + orderId + " amount=" + amount);'),
                ('PARAGRAPH', None, None,
                 '固定字段比业务字段更重要：@timestamp、level、logger、traceId、spanId、service 这六个，'
                 '任何一条日志都该有，它们是所有查询的入口。'
                 '业务字段则按需添加，但要注意命名统一——订单号一会儿叫 orderId、一会儿叫 order_id、'
                 '一会儿叫 orderNo，聚合时就得写三段不同的查询。'),
                ('TABLE', None, '日志字段设计',
                 '| 字段 | 类型 | 用途 | 注意 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| timestamp | ISO8601 | 排序、时间范围过滤 | 统一 UTC 或带时区 |\n'
                 '| level | 枚举 | 过滤噪音 | 别用自定义级别 |\n'
                 '| service | 字符串 | 多服务区分 | 与部署名一致 |\n'
                 '| traceId | 十六进制 | 跨服务串联 | 全链路唯一 |\n'
                 '| message | 字符串 | 人读的摘要 | 不做业务数据载体 |\n'
                 '| 业务字段 | 各自类型 | 检索与聚合 | 命名全局统一 |'),
                ('TIP', None, '别把对象整个序列化进去',
                 'log.info("order={}", order) 看着省事，实际有两个坑：'
                 '一是对象可能很大（带几十个字段和嵌套集合），日志体积暴涨；'
                 '二是对象里有敏感字段（手机号、身份证、地址），一不留神就违反了数据合规。'
                 '显式列出需要的字段，顺便强制自己想清楚「这条日志是给谁看的、要解决什么问题」。'),
            ],
        },
        {
            'slug': 'log-level',
            'title': '级别与采样',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '日志级别的意义是「控制输出量」，不是「表达重要性」。'
                 '生产环境开 DEBUG，一天几个 T，磁盘和费用都顶不住；'
                 '只开 ERROR，出问题时又找不到上下文。'
                 '正确做法是默认 INFO，把详细内容放进 DEBUG，并且让级别可以动态调整而不重启。'),
                ('CODE', 'yaml', '按环境与包控制级别',
                 'logging:\n'
                 '  level:\n'
                 '    root: INFO\n'
                 '    # 业务包 INFO，框架包压到 WARN\n'
                 '    com.example.order: INFO\n'
                 '    org.springframework.web: WARN\n'
                 '    org.hibernate.SQL: WARN\n'
                 '    # 排查期临时开某个类的 DEBUG（配合 actuator 热更新）\n'
                 '    com.example.order.PricingService: DEBUG\n'
                 '  pattern:\n'
                 '    # 本地开发用可读格式，生产用 JSON\n'
                 '    console: "%d{HH:mm:ss.SSS} %-5level [%X{traceId}] %logger{20} - %msg%n"\n'
                 '\n'
                 '# 运行时调整（Actuator loggers 端点）\n'
                 '# curl -X POST localhost:8080/actuator/loggers/com.example.order \\\n'
                 '#   -H "Content-Type: application/json" \\\n'
                 '#   -d \'{"configuredLevel":"DEBUG"}\''),
                ('PARAGRAPH', None, None,
                 '热调整级别是排障的救命功能：线上某个逻辑看起来不对，不用改配置重启，'
                 '直接把那个类开到 DEBUG，复现一次，看完再调回去。'
                 '前提是代码里该有 DEBUG 日志——如果那一段只有一行「进入方法」，开了也没用。'
                 '所以写 DEBUG 日志时要想着「出问题时我想看到什么」，把关键入参、分支走向、外部调用结果都打出来。'),
                ('TABLE', None, '级别使用约定',
                 '| 级别 | 什么时候用 | 生产是否开 | 示例 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| ERROR | 需要人介入的失败 | 开 | 支付回调验签失败 |\n'
                 '| WARN | 可自愈但需关注 | 开 | 重试第二次成功 |\n'
                 '| INFO | 关键业务动作 | 开 | 订单创建成功 |\n'
                 '| DEBUG | 排查细节 | 按需 | 价格计算中间值 |\n'
                 '| TRACE | 极细粒度 | 基本不开 | 循环内每次迭代 |'),
                ('TIP', None, 'ERROR 里不要写「可能」',
                 'ERROR 应该只留给「有人必须来处理」的情况。'
                 '把可重试的失败、预期内的校验不通过也打成 ERROR，'
                 '会导致告警天天响，最后没人看——这比没有告警更危险。'
                 '判断标准：这条 ERROR 出现时，值班的人需要做什么？答不出来就降级成 WARN 或 INFO。'),
            ],
        },
        {
            'slug': 'log-collect',
            'title': '日志的收集与检索',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '单机看日志用 docker logs 或 tail -f 就够，多实例部署就必须集中收集。'
                 '收集链路一般是：应用输出到 stdout → 采集器（Fluent Bit、Filebeat）→ 传输 → 存储与索引（Loki、ES）。'
                 '架构选择的关键是「要不要全文索引」，这直接决定成本。'),
                ('CODE', 'yaml', 'Loki 的采集配置（成本友好）',
                 '# promtail 配置：只索引标签，不索引正文\n'
                 'scrape_configs:\n'
                 '  - job_name: app\n'
                 '    static_configs:\n'
                 '      - targets: [localhost]\n'
                 '        labels:\n'
                 '          job: demo-api\n'
                 '          env: prod\n'
                 '    pipeline_stages:\n'
                 '      # 从 JSON 日志里提取字段作为标签（低基数才做标签）\n'
                 '      - json:\n'
                 '          expressions:\n'
                 '            level: level\n'
                 '            service: service\n'
                 '      - labels:\n'
                 '          level:\n'
                 '\n'
                 '# 查询：按标签选流，再全文过滤\n'
                 '# {job="demo-api"} |= "orderId=O20261201001"\n'
                 '# {job="demo-api", level="ERROR"} | json | duration > 2s'),
                ('PARAGRAPH', None, None,
                 'Loki 的设计是「索引标签、不索引正文」，所以存储成本比 ES 低一个数量级，'
                 '代价是全文查询要扫描匹配的流，慢一些。'
                 '实践中的平衡点：把 service、env、level 这类低基数字段做成标签，'
                 '把 orderId、userId 这类高基数字段留在正文里用过滤查。'
                 '把 orderId 做成标签是常见错误——标签组合爆炸，索引比日志本身还大。'),
                ('TABLE', None, '常见日志方案对比',
                 '| 方案 | 索引方式 | 成本 | 适用 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| Loki | 只索引标签 | 低 | 大多数场景，配合 Grafana |\n'
                 '| Elasticsearch | 全文索引 | 高 | 需要复杂检索与聚合 |\n'
                 '| ClickHouse | 列式存储 | 中 | 大体量、自定义查询 |\n'
                 '| 云厂商日志服务 | 托管 | 中高 | 不想运维 |\n'
                 '| 文件 + grep | 无 | 极低 | 单机、临时排查 |'),
                ('TIP', None, '保留期按用途分开设',
                 '所有日志都保留 90 天，成本会失控。合理做法是分层：'
                 'ERROR 与关键业务日志保留 90 天（排查与审计要用），'
                 'INFO 保留 14 天（够定位近期问题），DEBUG 只在开的时候留几小时。'
                 '归档到对象存储的成本是热存储的十分之一，冷数据放那里，需要时再拉回来查。'),
            ],
        },
    ],
})

# ── 第 3 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '指标',
    'lessons': [
        {
            'slug': 'metric-types',
            'title': '四种指标类型',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '指标只有四种基本类型，选错了会导致「想算的东西算不出来」。'
                 'Counter 只增不减（请求数、错误数），Gauge 可增可减（队列长度、连接数），'
                 'Histogram 记录分布（耗时、响应体大小），Summary 是客户端算好的分位数。'
                 '判断依据是「这个值会不会下降」和「要不要看分布」。'),
                ('CODE', 'java', '四种类型的正确用法',
                 '// Counter：只增，用于算速率（每秒请求数）\n'
                 'Counter requests = Counter.build()\n'
                 '    .name("http_requests_total").labelNames("uri", "status").register();\n'
                 'requests.labels("/orders", "200").inc();\n'
                 '\n'
                 '// Gauge：可增可减，用于看当前状态\n'
                 'Gauge queueSize = Gauge.build()\n'
                 '    .name("queue_size").register();\n'
                 'queueSize.set(queue.size());\n'
                 '\n'
                 '// Histogram：看分布，能算出 p50/p95/p99\n'
                 'Histogram latency = Histogram.build()\n'
                 '    .name("http_request_duration_seconds")\n'
                 '    .buckets(0.05, 0.1, 0.25, 0.5, 1, 2.5, 5)\n'
                 '    .register();\n'
                 'try (Histogram.Timer t = latency.startTimer()) {\n'
                 '    handle();\n'
                 '}\n'
                 '\n'
                 '// 不要用 Gauge 记请求数（会被覆盖、也无法算速率）'),
                ('PARAGRAPH', None, None,
                 'Histogram 的桶边界必须按业务定：一个接口正常 50ms、超时 2s，'
                 '桶却设成 1/5/10 秒，那 p99 永远落在第一个桶里，看不出任何差异。'
                 '经验值是覆盖「正常值的 1/2 到超时值的 2 倍」，桶数量控制在 10 个以内——'
                 '每个桶都是一条时间序列，桶太多会放大存储和查询开销。'),
                ('TABLE', None, '四种类型的适用场景',
                 '| 类型 | 方向 | 能否算分位 | 典型用途 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| Counter | 只增 | 否 | 请求数、错误数、消费条数 |\n'
                 '| Gauge | 增减 | 否 | 队列长度、线程数、内存占用 |\n'
                 '| Histogram | 只增 | 是（服务端算） | 耗时、响应大小 |\n'
                 '| Summary | 只增 | 是（客户端算） | 单实例分位，不可跨实例聚合 |'),
                ('TIP', None, 'Summary 不能跨实例聚合',
                 'Summary 在客户端算好 p99 再上报，多个实例的 p99 求平均是没有意义的'
                 '（不是整体的 p99）。所以只要是多副本部署，耗时一律用 Histogram，'
                 '在查询时用 histogram_quantile 聚合。这是很多人踩过的坑：'
                 '单机看数据挺好，一扩容指标就变得莫名其妙。'),
            ],
        },
        {
            'slug': 'metric-cardinality',
            'title': '标签基数与成本',
            'blocks': [
                 ('PARAGRAPH', None, None,
                 '指标的成本不取决于「采集频率」，而取决于「时间序列条数」= 指标名 × 各标签取值的组合数。'
                 '给请求耗时加一个 userId 标签，十万用户就是十万条时间序列，'
                 '每条都要存、都要索引，内存会在几小时内爆掉。这是可观测性里最常见也最昂贵的错误。'),
                ('CODE', 'java', '什么能当标签，什么不能',
                 '// 好：低基数（取值有限）\n'
                 'requests.labels("/orders", "200", "GET").inc();\n'
                 '// uri 有几十个、status 十几个、method 五个 -> 几千条序列，可控\n'
                 '\n'
                 '// 坏：高基数（取值近乎无限）\n'
                 '// requests.labels(orderId, userId, traceId).inc();\n'
                 '// 每条请求都是一条新序列 -> 内存与存储爆炸\n'
                 '\n'
                 '// 需要按用户维度分析时的正确做法：\n'
                 '// 1. 指标只到粗粒度（按渠道、按地区）\n'
                 '// 2. 具体用户的问题去查日志或链路（它们本来就是按条存的）\n'
                 '// 3. 确实要按某个维度看，先做归一化\n'
                 '//    /orders/O20261201001 -> /orders/:id\n'
                 'String normalized = path.replaceAll("/orders/[^/]+", "/orders/:id");\n'
                 'requests.labels(normalized, status).inc();'),
                ('PARAGRAPH', None, None,
                 '路径归一化是最容易漏的一步：把 /orders/1001、/orders/1002 当成两个 uri，'
                 '序列数随订单量线性增长。所有 Web 框架的指标埋点都应该做这层归一化，'
                 '或者直接用框架提供的 route 模板而不是真实路径。'
                 '如果某天发现 Prometheus 内存暴涨，第一件事就是查 /api/v1/status/tsdb 里序列数最多的标签。'),
                ('TABLE', None, '标签基数速查',
                 '| 标签 | 取值数量 | 能否做标签 |\n'
                 '| --- | --- | --- |\n'
                 '| service / env | 个位数 | 可以 |\n'
                 '| method / status | 十位数 | 可以 |\n'
                 '| uri（归一化后） | 百位数 | 可以，注意观察 |\n'
                 '| user_id / order_id | 万到百万 | 不可以 |\n'
                 '| trace_id | 无上限 | 绝对不可以 |\n'
                 '| error_message | 无上限 | 不可以，先分类 |'),
                ('TIP', None, '错误信息要做分类再打标签',
                 '把原始异常信息当标签，等于给每条错误建一条序列——异常带堆栈、带变量，几乎不重复。'
                 '正确做法是映射成有限的错误码或错误类型（timeout、auth_failed、db_conflict），'
                 '原始信息留在日志里。这样既能看到「哪类错误在涨」，又不会炸掉指标库。'),
            ],
        },
        {
            'slug': 'prometheus-basics',
            'title': 'Prometheus 与查询',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'Prometheus 是拉取模型：它定时去应用的 /actuator/prometheus 抓数据，而不是应用主动推。'
                 '这种设计让「谁知道有哪些实例」变成服务发现的职责，应用只管暴露。'
                 '查询语言 PromQL 的核心是两个函数：rate（算速率）和 histogram_quantile（算分位）。'),
                ('CODE', 'bash', '五个最常用的查询',
                 '# 1. QPS：每秒请求数（用 5 分钟窗口平滑）\n'
                 'sum(rate(http_requests_total[5m])) by (uri)\n'
                 '\n'
                 '# 2. 错误率：5xx 占比\n'
                 'sum(rate(http_requests_total{status=~"5.."}[5m]))\n'
                 '  / sum(rate(http_requests_total[5m]))\n'
                 '\n'
                 '# 3. p99 耗时（Histogram 必须用这个函数）\n'
                 'histogram_quantile(0.99,\n'
                 '  sum by (le, uri) (rate(http_request_duration_seconds_bucket[5m])))\n'
                 '\n'
                 '# 4. 队列积压（Gauge 直接看）\n'
                 'avg(queue_size) by (instance)\n'
                 '\n'
                 '# 5. 实例是否存活\n'
                 'up{job="demo-api"} == 0'),
                ('PARAGRAPH', None, None,
                 'rate 的窗口要至少是抓取间隔的 4 倍：15 秒抓一次就用 [1m] 以上，'
                 '否则样本太少，曲线会剧烈抖动。'
                 '另外 rate 只能用于 Counter，对 Gauge 用 rate 会算出负数——'
                 '这是新手最常见的错误，看到「队列长度增长率为负」就是这个问题。'
                 '分位数查询必须带 by (le)，漏了 le 会把所有桶混在一起算，结果完全错误。'),
                ('TABLE', None, '常用 PromQL 函数',
                 '| 函数 | 用于 | 说明 |\n'
                 '| --- | --- | --- |\n'
                 '| rate | Counter | 每秒增量，窗口取 1m 到 5m |\n'
                 '| increase | Counter | 窗口内总增量 |\n'
                 '| histogram_quantile | Histogram | 算分位，必须 by (le) |\n'
                 '| sum by / avg by | 聚合 | 按标签维度合并 |\n'
                 '| topk | 排序 | 找最慢的 N 个接口 |\n'
                 '| absent | 缺失检测 | 指标消失时告警 |'),
                ('TIP', None, '先看 up，再看业务指标',
                 '排查时如果业务指标曲线突然断了，先查 up{job=...}：'
                 '是应用挂了、还是抓取失败、还是服务发现没更新。'
                 '很多「指标异常」其实是采集侧的问题，盯着业务曲线分析半天是白费功夫。'
                 '在 Grafana 面板顶部固定放一行 up，一眼就能排除这类干扰。'),
            ],
        },
    ],
})

# ── 第 4 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '链路追踪',
    'lessons': [
        {
            'slug': 'trace-span',
            'title': 'Trace 与 Span',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '一次请求经过网关、服务 A、服务 B、数据库，每一段都是一个 span，串起来是一棵 trace 树。'
                 'span 记录「我是谁（name）、我属于哪次请求（traceId）、我的父是谁（parentSpanId）、'
                 '我花了多久、有没有出错」。有了这棵树，就能一眼看出那 2 秒耗在哪一段。'),
                ('CODE', 'java', '给关键环节加 span',
                 '@RestController\n'
                 'public class OrderController {\n'
                 '\n'
                 '    // 框架会自动为 HTTP 入口建 span，业务里只需给外部调用和慢操作补\n'
                 '    @PostMapping("/orders")\n'
                 '    public Order create(@RequestBody CreateReq req) {\n'
                 '        // 手动 span：包住一段可能慢的逻辑\n'
                 '        Span pricing = tracer.nextSpan().name("calcPricing").start();\n'
                 '        try (Tracer.SpanInScope ws = tracer.withSpanInScope(pricing)) {\n'
                 '            pricing.tag("item.count", req.getItems().size());\n'
                 '            Money total = pricingService.calculate(req);\n'
                 '            pricing.tag("amount", total.getAmount().doubleValue());\n'
                 '        } finally {\n'
                 '            pricing.finish();\n'
                 '        }\n'
                 '        return orderService.create(req);\n'
                 '    }\n'
                 '}'),
                ('PARAGRAPH', None, None,
                 'span 的粒度是个判断题：太细（每个方法一个）会产生海量数据、看图时看不清主干；'
                 '太粗（只有一个入口 span）则定位不到具体环节。'
                 '经验法则是「跨越进程边界的一定要建 span，进程内只给可能慢或可能失败的逻辑建」——'
                 '数据库查询、HTTP 调用、消息发送、复杂计算，这四类值得。'),
                ('TABLE', None, 'span 该记什么',
                 '| 属性 | 用途 | 示例 |\n'
                 '| --- | --- | --- |\n'
                 '| name | 区分环节 | db.query、http.client、calcPricing |\n'
                 '| duration | 定位慢段 | 自动记录 |\n'
                 '| status | 是否失败 | OK / ERROR + 错误码 |\n'
                 '| 对端信息 | 知道在调谁 | peer.service、db.statement |\n'
                 '| 业务属性 | 筛选同类请求 | order.channel、item.count |\n'
                 '| 事件 | 记录时序内的点 | 重试、超时、降级 |'),
                ('TIP', None, 'span 名称不要带变量',
                 'span 名写成 "query order O20261201001"，每个订单一个名字，'
                 '追踪系统里就成了几十万个不同的操作，没法聚合、没法看趋势。'
                 '名字应该稳定（"queryOrder"），变量放进 tag。'
                 '这和指标标签基数是同一类错误：把「实例」信息塞进了「类型」字段。'),
            ],
        },
        {
            'slug': 'trace-context',
            'title': '上下文传播',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '链路能串起来，靠的是在跨进程调用时把上下文传下去。HTTP 用请求头（traceparent），'
                 '消息队列用消息属性，线程池要手动传递。'
                 '这一步断了，得到的不是一棵树，而是一堆互不相干的孤立 span——'
                 '「用了链路追踪但查不出东西」基本都是传播断了。'),
                ('CODE', 'java', '三种传播场景',
                 '// 1. HTTP：框架自动注入 traceparent 头，无需手写\n'
                 '//    traceparent: 00-9f3c1ab2d4e5a6b7-00f067aa0ba902b7-01\n'
                 '\n'
                 '// 2. 线程池：上下文不会自动跨线程，必须包装\n'
                 '@Bean\n'
                 'public Executor tracedExecutor() {\n'
                 '    ThreadPoolTaskExecutor pool = new ThreadPoolTaskExecutor();\n'
                 '    pool.setTaskDecorator(runnable -> {\n'
                 '        Span current = tracer.currentSpan();\n'
                 '        return () -> {\n'
                 '            try (Tracer.SpanInScope ws = tracer.withSpanInScope(current)) {\n'
                 '                runnable.run();\n'
                 '            }\n'
                 '        };\n'
                 '    });\n'
                 '    return pool;\n'
                 '}\n'
                 '\n'
                 '// 3. 消息队列：发送时把 traceId 写进消息头，消费时取出恢复\n'
                 'producer.send(new ProducerRecord<>(topic, key, value,\n'
                 '    Map.of("traceparent", currentTraceparent())));'),
                ('PARAGRAPH', None, None,
                 '线程池是最隐蔽的断点：主线程收到请求，丢给线程池异步处理，'
                 '异步那段的所有 span 都没有 parent，追踪图里表现为「多了一棵孤立的树」。'
                 '异步、定时任务、消息消费、CompletableFuture 都属于这类，'
                 '每一个都要确认上下文有没有传过去。判断方法很简单：看追踪图里有没有孤立的根 span。'),
                ('TABLE', None, '上下文传播的坑',
                 '| 场景 | 是否自动传播 | 处理方式 |\n'
                 '| --- | --- | --- |\n'
                 '| HTTP 调用（RestTemplate/WebClient） | 是 | 确认拦截器已注册 |\n'
                 '| 线程池 / @Async | 否 | TaskDecorator 包装 |\n'
                 '| 消息队列 | 否 | 消息头携带 |\n'
                 '| 定时任务 | 否 | 新建 trace，接受它是根 |\n'
                 '| 数据库连接池 | 是 | 一般无需处理 |\n'
                 '| 跨语言调用 | 否 | 统一用 W3C 标准头 |'),
                ('TIP', None, '统一用 W3C traceparent',
                 'Zipkin 的 B3 头（X-B3-TraceId 等）和 W3C 的 traceparent 不兼容。'
                 '多语言、多框架混用时，如果各用各的格式，跨语言那段就断了。'
                 '新项目一律用 W3C 标准（traceparent 一个头搞定），老系统过渡期让采集端同时接受两种格式。'),
            ],
        },
        {
            'slug': 'trace-sampling',
            'title': '采样策略',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '全量采集链路，成本随流量线性增长。一个日请求千万的系统，全存下来光存储就是笔不小的开销，'
                 '而其中 99% 是「正常且快速」的请求，看一眼没价值。'
                 '采样就是「只留一部分」，关键是怎么留才不丢重要信息。'),
                ('CODE', 'yaml', '分层采样配置',
                 '# 基础采样率：正常请求只留 1%\n'
                 'management:\n'
                 '  tracing:\n'
                 '    sampling:\n'
                 '      probability: 0.01\n'
                 '\n'
                 '# 但慢请求和错误必须全留（用尾部采样或规则采样）\n'
                 '# 思路：先按比例采，再对「异常」无条件保留\n'
                 '\n'
                 '# OTel Collector 的尾部采样配置示例\n'
                 '# processors:\n'
                 '#   tail_sampling:\n'
                 '#     policies:\n'
                 '#       - name: errors\n'
                 '#         type: status_code\n'
                 '#         status_code: {status_codes: [ERROR]}\n'
                 '#       - name: slow\n'
                 '#         type: latency\n'
                 '#         latency: {threshold_ms: 1000}\n'
                 '#       - name: baseline\n'
                 '#         type: probabilistic\n'
                 '#         probabilistic: {sampling_percentage: 1}'),
                ('PARAGRAPH', None, None,
                 '两种采样思路的差别在「什么时候决定」：头部采样在请求开始时按比例决定，实现简单、'
                 '但决定时还不知道这次请求会不会出错；尾部采样等请求结束、看到结果再决定，'
                 '能把所有错误和慢请求都留下，代价是需要缓冲整条链路的数据，资源消耗更大、'
                 '而且要求整条链路走同一个 collector 做决策。'),
                ('TABLE', None, '采样策略对比',
                 '| 策略 | 决策时机 | 能否保留异常 | 成本 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| 头部按比例 | 请求开始 | 不能，异常也会被丢 | 低 |\n'
                 '| 头部按规则 | 请求开始 | 能按路径/用户白名单 | 低 |\n'
                 '| 尾部采样 | 请求结束 | 能，按状态与耗时 | 中高 |\n'
                 '| 全量 | 不采样 | 能 | 高 |\n'
                 '| 动态调整 | 运行时 | 视实现 | 中 |'),
                ('TIP', None, '采样率要和指标对齐',
                 '链路上看到 1% 采样、错误率 2%，那这段时间的采样里应该有 2% 是错误——'
                 '如果一条错误都没有，说明采样把异常也按比例丢了，这时的链路数据是误导性的。'
                 '上线采样策略前，先验证「错误请求是否 100% 保留」，否则排障时你会怀疑「根本没出错」。'),
            ],
        },
    ],
})

# ── 第 5 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '关联',
    'lessons': [
        {
            'slug': 'correlation-id',
            'title': '请求 id 的设计',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '一个请求从进网关到出结果，中间可能经过七八个组件。'
                 '要让这些组件的记录能对上，必须有贯穿全程的标识。'
                 '标准答案是 W3C traceId（16 字节十六进制），它同时解决了「链路串联」和「日志关联」两件事，'
                 '不要再自创一套 requestId。'),
                ('CODE', 'java', '生成、透传、写入日志',
                 '// 入口处：没有就生成，有就沿用（网关或上游传下来的）\n'
                 'String traceId = Optional.ofNullable(request.getHeader("traceparent"))\n'
                 '    .map(W3CTraceContext::extractTraceId)\n'
                 '    .orElseGet(() -> TraceId.generate().toString());\n'
                 '\n'
                 '// 放进 MDC，日志模板里直接引用\n'
                 'MDC.put("traceId", traceId);\n'
                 'try {\n'
                 '    chain.doFilter(request, response);\n'
                 '} finally {\n'
                 '    MDC.remove("traceId");   // 一定要清，线程池会复用\n'
                 '}\n'
                 '\n'
                 '// 响应头也带上，方便前端反馈问题时贴出来\n'
                 'response.setHeader("X-Trace-Id", traceId);\n'
                 '\n'
                 '// 异步线程里 MDC 不会自动传，要显式复制\n'
                 'Map<String, String> ctx = MDC.getCopyOfContextMap();'),
                ('PARAGRAPH', None, None,
                 'MDC.remove 这行最容易被忘：线程池复用线程，不清掉的话下一个请求会带着上一个的 traceId，'
                 '日志就串了。表现是「两个不相干的请求出现在同一条链路下」，排查时非常迷惑。'
                 '正确做法是用 filter 的 finally 块保证清理，而不是在业务代码里手动管。'),
                ('TABLE', None, '标识符的分工',
                 '| 标识 | 作用域 | 谁生成 | 用途 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| traceId | 整条链路 | 入口服务 | 串联所有 span 与日志 |\n'
                 '| spanId | 单个操作 | 各环节 | 定位具体那一段 |\n'
                 '| requestId | 单次 HTTP 请求 | 网关 | 兼容旧系统 |\n'
                 '| userId | 业务会话 | 认证服务 | 定位影响范围 |\n'
                 '| messageId | 单条消息 | 生产者 | 幂等与重放 |'),
                ('TIP', None, '让用户能提供 traceId',
                 '线上出问题时，让用户描述「我点了导出，然后转圈很久」几乎无法定位。'
                 '但在错误页面上显示一行「问题编号 9f3c1ab2」，用户截图一发，'
                 '你直接搜这个 id 就能还原整条链路。'
                 '这是可观测性建设中用户体验最好的一环，成本只是加一个响应头和一个错误页字段。'),
            ],
        },
        {
            'slug': 'trace-log-correlation',
            'title': '从指标跳到日志',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '真正高效的排障不是「打开三个系统分别查」，而是在一个界面上点着走：'
                 '看板发现 p99 飙升 → 点进这个时间段的慢请求 → 打开某条链路 → 从某个 span 跳到它的日志。'
                 '这条路径能打通，靠的是三套数据共享 traceId 与时间戳。'),
                ('CODE', 'yaml', 'Grafana 里的跳转配置',
                 '# 面板上的 exemplar：把 traceId 附在指标点上\n'
                 '# Micrometer + Prometheus 支持 exemplar，采样到的请求会把\n'
                 '# traceId 写进指标样本，点一下曲线上的点就能跳到那条链路\n'
                 '\n'
                 '# Loki 数据源里配 derivedFields，把日志中的 traceId 变成可点链接\n'
                 'datasources:\n'
                 '  - name: Loki\n'
                 '    type: loki\n'
                 '    jsonData:\n'
                 '      derivedFields:\n'
                 '        - name: TraceID\n'
                 '          matcherRegex: "traceId\":\"(\\w+)"\n'
                 '          url: "$${__value.raw}"\n'
                 '          datasourceUid: tempo\n'
                 '\n'
                 '# Tempo 里配 tracesToLogs：从 span 跳回日志\n'
                 '# 用 traceId 作为查询条件，自动带上时间范围'),
                ('PARAGRAPH', None, None,
                 '把这三步串起来之后，平均定位时间能从「半小时翻日志」降到「几分钟」。'
                 '配置的关键是字段名统一：日志里的字段必须叫 traceId（不能有的叫 trace_id、有的叫 tid），'
                 '否则 derivedFields 的正则匹配不到。'
                 '另一个前提是时间同步——所有机器都跑 NTP，否则跨服务的时间范围查询会漏数据。'),
                ('TABLE', None, '关联链路的三个跳转',
                 '| 跳转 | 依赖 | 配置要点 |\n'
                 '| --- | --- | --- |\n'
                 '| 指标 → 链路 | exemplar | 采集端开启 exemplar |\n'
                 '| 链路 → 日志 | traceId 字段 | 字段名统一、时间对齐 |\n'
                 '| 日志 → 链路 | derivedFields | 正则提取 traceId |\n'
                 '| 链路 → 指标 | span 属性 | 属性名与标签名一致 |'),
                ('TIP', None, '时间范围会自动收窄',
                 '从链路跳日志时，如果只带 traceId 不带时间范围，会扫描全部历史，慢且可能超时。'
                 '配置跳转时把 span 的起止时间一起传过去，前后各留 1 分钟余量（考虑时钟偏差）。'
                 '这个小细节决定了跳转是「秒开」还是「转圈十秒」。'),
            ],
        },
    ],
})

# ── 第 6 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '告警',
    'lessons': [
        {
            'slug': 'alert-design',
            'title': '告警该报什么',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '告警的唯一目的是「让人采取行动」。如果一个告警响起来，人看了之后决定「先不管」，'
                 '那它就不该存在——它只会训练大家忽略告警。'
                 '设计告警时先写下「收到这条告警的人第一步做什么」，写不出来就别加。'),
                ('CODE', 'yaml', '按症状告警，不按原因告警',
                 '# 好：告症状——用户能感知到的坏事\n'
                 '- alert: ApiErrorRateHigh\n'
                 '  expr: |\n'
                 '    sum(rate(http_requests_total{status=~"5.."}[5m]))\n'
                 '      / sum(rate(http_requests_total[5m])) > 0.05\n'
                 '  for: 5m\n'
                 '  labels: {severity: critical}\n'
                 '  annotations:\n'
                 '    summary: "下单接口错误率超过 5%（当前 8.2%）"\n'
                 '    runbook: "https://wiki/runbook/api-error"\n'
                 '\n'
                 '# 坏：告原因——CPU 高不一定是问题\n'
                 '# - alert: CpuHigh\n'
                 '#   expr: cpu_usage > 80\n'
                 '# CPU 高但错误率正常，说明系统在正常负载下工作，叫醒人是浪费'),
                ('PARAGRAPH', None, None,
                 '「按症状告警」是 SRE 的核心原则：CPU 高、内存涨、磁盘用得快都是原因，'
                 '它们是否构成故障取决于有没有影响用户。'
                 '所以一级告警应该基于「错误率、延迟、可用性」这类用户可感知的信号，'
                 '原因类指标降级为「看板上的参考信息」，只在异常时提供排查线索。'),
                ('TABLE', None, '告警的四个要素',
                 '| 要素 | 作用 | 缺失的后果 |\n'
                 '| --- | --- | --- |\n'
                 '| 症状描述 | 看到就知道出了什么事 | 收到告警不知道从哪查 |\n'
                 '| 当前值 | 判断严重程度 | 只能猜 |\n'
                 '| 影响范围 | 决定优先级 | 全员被叫醒 |\n'
                 '| runbook 链接 | 提供第一步动作 | 慌乱中乱试 |'),
                ('TIP', None, '每条告警都要有 runbook',
                 'runbook 不用写得像文档，三五行就够：先看什么、常见原因有哪些、'
                 '如果是 A 就怎么处理、搞不定找谁。'
                 '写 runbook 的过程本身就会暴露「这条告警其实没法处理」——'
                 '如果你写不出第一步，说明这个告警设计得有问题，应该删掉或改造。'),
            ],
        },
        {
            'slug': 'slo-error-budget',
            'title': 'SLO 与错误预算',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '「系统要稳定」不是可执行的目标。SLO 把它变成数字：99.9% 的请求在 300ms 内成功，'
                 '按 30 天算就是允许 43 分钟不可用——这个「允许的坏」就是错误预算。'
                 '有了预算，「要不要发版」就不再是拍脑袋，而是看「预算还剩多少」。'),
                ('CODE', 'bash', '算 SLI 与剩余预算',
                 '# SLI：成功率（好请求 / 总请求）\n'
                 'sum(rate(http_requests_total{status!~"5.."}[30d]))\n'
                 '  / sum(rate(http_requests_total[30d]))\n'
                 '\n'
                 '# 错误预算消耗速率：按当前速度，多久烧完 30 天预算\n'
                 '# 目标 99.9%，允许 0.1% 失败\n'
                 '(sum(rate(http_requests_total{status=~"5.."}[1h]))\n'
                 '  / sum(rate(http_requests_total[1h]))) / 0.001\n'
                 '# 结果 1 表示刚好按预算速度烧，14.4 表示 2 天就烧完\n'
                 '\n'
                 '# 多窗口告警：1 小时烧太快 + 5 分钟仍在烧，才叫醒人\n'
                 '# 避免单点抖动误报'),
                ('PARAGRAPH', None, None,
                 '多窗口告警是减少误报的关键：只看 1 小时窗口，一次短暂抖动会持续报警一小时；'
                 '只看 5 分钟，会频繁误报。组合起来——「1 小时窗口燃烧速率 > 14.4 且 5 分钟窗口也 > 14.4」——'
                 '既能快速发现真故障，又不被瞬时抖动打扰。这是 Google SRE 书里推荐的模式。'),
                ('TABLE', None, 'SLO 的常见档位',
                 '| SLO | 每月允许不可用 | 适用 |\n'
                 '| --- | --- | --- |\n'
                 '| 99% | 约 7.2 小时 | 内部工具 |\n'
                 '| 99.9% | 约 43 分钟 | 大多数对外服务 |\n'
                 '| 99.95% | 约 22 分钟 | 核心交易链路 |\n'
                 '| 99.99% | 约 4.3 分钟 | 支付、认证 |\n'
                 '| 99.999% | 约 26 秒 | 基础设施，成本极高 |'),
                ('TIP', None, '预算烧完不是惩罚，是信号',
                 '错误预算用完时，正确反应是「暂停新功能发布，优先修稳定性」，而不是「换个算法让指标好看」。'
                 '这个机制的价值在于让稳定性有成本、可讨论：'
                 '产品想加快发版，就得接受更高的失败风险；想更稳，就得给稳定性投入排期。'
                 '没有预算这个概念，两边永远在互相说服。'),
            ],
        },
        {
            'slug': 'alert-fatigue',
            'title': '告警疲劳',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '告警疲劳的表现是：群里每天几十条告警，大家看一眼就划过去；'
                 '真故障来了，也被淹没在噪音里。'
                 '它的成因几乎总是「加告警容易、删告警没人做」——'
                 '每加一条都有理由，攒两年就成灾。'),
                ('CODE', 'bash', '定期清理告警',
                 '# 统计最近 30 天各告警的触发次数与处理结果\n'
                 '# 目标是找出「从没人处理」的告警\n'
                 '\n'
                 '# Alertmanager 的静默记录能看出哪些告警被长期静默\n'
                 'amtool silence query --alertmanager.url=http://localhost:9093\n'
                 '\n'
                 '# 处理规则\n'
                 '# 1. 30 天内从未触发 -> 可能是阈值太松，或指标没用，删掉或调紧\n'
                 '# 2. 触发过但每次都无人处理 -> 删掉，或改成看板\n'
                 '# 3. 同一次故障触发超过 5 条告警 -> 合并成一条（分组合并）\n'
                 '# 4. 被静默超过 7 天 -> 要么修根因，要么删告警\n'
                 '\n'
                 '# 分组与抑制：一个故障只发一条\n'
                 '# group_by: [alertname, service]\n'
                 '# inhibit_rules:\n'
                 '#   - source_matchers: [severity="critical"]\n'
                 '#     target_matchers: [severity="warning"]'),
                ('PARAGRAPH', None, None,
                 '抑制规则（inhibition）比想象中重要：数据库挂了会同时触发「连接池耗尽」「接口超时」'
                 '「错误率上升」「队列积压」等十几条告警，值班的人被淹没，反而找不到根因。'
                 '配好抑制关系（严重级别抑制衍生告警、上游抑制下游），'
                 '一次故障只发一条「数据库不可达」，其余作为附带信息。'),
                ('TABLE', None, '告警治理的指标',
                 '| 指标 | 健康值 | 说明 |\n'
                 '| --- | --- | --- |\n'
                 '| 每周告警条数 | 小于 10 | 超过说明噪音多 |\n'
                 '| 需人工处理的占比 | 大于 80% | 低了说明大多是噪音 |\n'
                 '| 平均响应时间 | 小于 5 分钟 | 反映告警是否可执行 |\n'
                 '| 重复告警比例 | 小于 20% | 高了要合并或抑制 |\n'
                 '| 被静默的告警数 | 越少越好 | 静默等于放弃 |'),
                ('TIP', None, '先删再加',
                 '新建告警前，先看看能不能删掉两条。'
                 '告警总量应该有上限意识：一个团队同时维护的告警超过 30 条，基本就没人认真看了。'
                 '每条告警都该有 owner 和「上次触发时间」，半年没触发过的，要么指标失效了，要么场景不存在了。'),
            ],
        },
    ],
})

# ── 第 7 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '看板与排障',
    'lessons': [
        {
            'slug': 'dashboard-design',
            'title': '看板的设计',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '看板是给人做决策用的，不是数据展示柜。'
                 '一个能用的看板应该让人在十秒内回答「现在是否正常、如果不正常哪里不对」，'
                 '所以顶部永远是「黄金信号」——流量、错误、延迟、饱和度，而不是几十个技术指标。'),
                ('CODE', None, '一个服务看板的布局',
                 '第一行 · 结论（四个数字，一眼判断）\n'
                 '  [QPS]  [错误率 0.12%]  [p99 240ms]  [副本 3/3]\n'
                 '\n'
                 '第二行 · 趋势（最近 6 小时，带同比）\n'
                 '  请求量与错误率叠图 / 延迟分位数曲线（p50 p95 p99）\n'
                 '\n'
                 '第三行 · 依赖（下游是否健康）\n'
                 '  数据库连接池 / Redis 命中率 / 下游接口耗时\n'
                 '\n'
                 '第四行 · 资源（是否逼近上限）\n'
                 '  CPU / 内存 / GC 次数 / 线程数\n'
                 '\n'
                 '规则：任何面板都要标注单位与时间范围；\n'
                 '同一行用同一时间范围，跨行对比才有意义。'),
                ('PARAGRAPH', None, None,
                 '延迟一定要画分位数而不是平均值：平均 100ms 可能藏着 5% 的请求卡 3 秒，'
                 '而平均值完全看不出来。p99 变差通常比平均变差早出现，是更灵敏的信号。'
                 '另外每个面板都要有「对比」——与昨天同时段、与上周同期——'
                 '没有对比的单条曲线，判断不了「这个值算高还是正常」。'),
                ('TABLE', None, '黄金信号',
                 '| 信号 | 含义 | 看什么 |\n'
                 '| --- | --- | --- |\n'
                 '| 流量 | 系统承受多少 | QPS、并发数 |\n'
                 '| 错误 | 失败的比例 | 5xx 率、业务失败率 |\n'
                 '| 延迟 | 用户等多久 | p50 / p95 / p99 |\n'
                 '| 饱和度 | 还有多少余量 | CPU、连接池、队列长度 |'),
                ('TIP', None, '看板要按「角色」分，不是按「服务」堆',
                 '值班的人需要「全局概览 + 异常下钻」，开发需要「自己服务的细节」，'
                 '产品需要「业务量趋势」。一张大而全的看板谁都看不清。'
                 '分层做：总览看板（所有服务一张，只放错误率与延迟）→ 服务看板 → 单接口下钻。'
                 '每层只回答一个问题。'),
            ],
        },
        {
            'slug': 'incident-triage',
            'title': '故障时的排查顺序',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '故障发生时最忌讳「凭直觉猜一个原因然后去改」。'
                 '应该有一套固定顺序：先止血、再定位、后修复。'
                 '止血包括回滚、降级、扩容、限流；定位靠数据分层排除；修复往往在事后。'
                 '顺序错了，会在排查中把影响面越搞越大。'),
                ('CODE', None, '一份可以照着走的排查流程',
                 '0. 确认影响面（2 分钟）\n'
                 '   错误率？影响哪些接口？影响多少用户？是否还在扩大？\n'
                 '\n'
                 '1. 判断是否与近期变更相关（3 分钟）\n'
                 '   最近 1 小时有发布吗？有配置变更吗？有依赖升级吗？\n'
                 '   是 -> 直接回滚，先止血再分析\n'
                 '\n'
                 '2. 分层排除（5 分钟）\n'
                 '   入口：网关错误率、限流是否触发\n'
                 '   应用：实例是否存活、线程池是否满、GC 是否频繁\n'
                 '   依赖：数据库慢查询、Redis 超时、下游接口耗时\n'
                 '   资源：CPU、内存、磁盘、连接数\n'
                 '\n'
                 '3. 定位到具体环节后，用 trace 与日志确认\n'
                 '\n'
                 '4. 止血后写时间线，事后复盘'),
                ('PARAGRAPH', None, None,
                 '第 1 步最重要：绝大多数线上故障与近期变更相关。'
                 '如果最近有发布，先回滚——回滚只需要几分钟，而分析可能要一小时，'
                 '这一小时里用户一直在受影响。'
                 '回滚后再从容分析，这才是对用户负责的做法。「先搞清楚原因再动手」在故障场景下往往是错的。'),
                ('TABLE', None, '常见故障与首要怀疑对象',
                 '| 症状 | 首要怀疑 | 次要怀疑 |\n'
                 '| --- | --- | --- |\n'
                 '| 全部接口 5xx | 发布、配置错误 | 数据库不可达 |\n'
                 '| 部分接口慢 | 慢查询、外部调用 | 缓存击穿 |\n'
                 '| 间歇性超时 | 连接池耗尽、GC | 网络抖动 |\n'
                 '| 内存持续上涨 | 泄漏、缓存无上限 | 大对象 |\n'
                 '| 突然流量翻倍 | 爬虫、重试风暴 | 上游故障转移 |\n'
                 '| 只有个别用户报错 | 数据问题 | 灰度实例 |'),
                ('TIP', None, '记录时间线，别靠记忆',
                 '故障期间用共享文档记下「几点做了什么、结果如何」，一个人专门记。'
                 '事后复盘时，记忆会美化、会混乱，而时间线是唯一可靠的东西。'
                 '这份记录还能算出真实的 MTTR（平均恢复时间），'
                 '以及「发现用了多久、定位用了多久、止血用了多久」——'
                 '三者对应的改进方向完全不同。'),
            ],
        },
    ],
})

# ── 第 8 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '落地',
    'lessons': [
        {
            'slug': 'observability-stack',
            'title': '一套能起步的技术栈',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '可观测性技术栈不需要一步到位。起步阶段用一套开源组合就能覆盖 90% 的需求：'
                 'OpenTelemetry 采集、Prometheus 存指标、Loki 存日志、Tempo 存链路、Grafana 统一展示。'
                 '这套组合的好处是都遵循同一套标签体系，配置和查询方式一致。'),
                ('CODE', 'yaml', '最小可用的采集配置',
                 '# OpenTelemetry Collector：一个 agent 收全部信号\n'
                 'receivers:\n'
                 '  otlp:\n'
                 '    protocols:\n'
                 '      grpc: {endpoint: 0.0.0.0:4317}\n'
                 '      http: {endpoint: 0.0.0.0:4318}\n'
                 '  prometheus:\n'
                 '    config:\n'
                 '      scrape_configs:\n'
                 '        - job_name: demo-api\n'
                 '          static_configs: [{targets: ["api:8080"]}]\n'
                 '\n'
                 'processors:\n'
                 '  batch: {timeout: 5s}\n'
                 '  # 统一补上资源属性，后面按这个维度切分\n'
                 '  resource:\n'
                 '    attributes:\n'
                 '      - {key: env, value: prod, action: upsert}\n'
                 '\n'
                 'exporters:\n'
                 '  otlphttp/tempo: {endpoint: http://tempo:4318}\n'
                 '  loki: {endpoint: http://loki:3100/loki/api/v1/push}\n'
                 '\n'
                 'service:\n'
                 '  pipelines:\n'
                 '    traces: {receivers: [otlp], processors: [batch, resource], exporters: [otlphttp/tempo]}\n'
                 '    logs:   {receivers: [otlp], processors: [batch, resource], exporters: [loki]}'),
                ('PARAGRAPH', None, None,
                 '统一用 Collector 中转，而不是让应用直接往各个后端发，好处有三：'
                 '应用侧只认 OTLP 一个协议，换后端不用改代码；'
                 '可以在 Collector 里统一做批处理、采样、脱敏、补标签；'
                 '后端故障时 Collector 还能缓冲，不至于把应用拖垮。'
                 '这个「agent 层」是可观测性架构里最值得提前留出的位置。'),
                ('TABLE', None, '起步技术栈',
                 '| 能力 | 选型 | 说明 |\n'
                 '| --- | --- | --- |\n'
                 '| 埋点 | OpenTelemetry SDK | 语言无关的标准 |\n'
                 '| 采集 | OTel Collector | 统一接收、处理、导出 |\n'
                 '| 指标 | Prometheus | 拉取模型，PromQL |\n'
                 '| 日志 | Loki | 低成本，与 Grafana 集成好 |\n'
                 '| 链路 | Tempo / Jaeger | 按 traceId 查询 |\n'
                 '| 展示 | Grafana | 三套数据源统一面板 |\n'
                 '| 告警 | Alertmanager | 分组、抑制、静默 |'),
                ('TIP', None, '先用托管服务，别自建',
                 '自建 Prometheus + Loki + Tempo 需要人维护存储、扩容、备份，'
                 '小团队往往撑不住，最后变成「监控系统自己没人监控」。'
                 '起步阶段用云厂商的托管可观测服务，把精力放在「埋点埋对、告警设准」上，'
                 '等数据量和成本真的需要优化时再考虑自建或混合。'),
            ],
        },
        {
            'slug': 'observability-cost',
            'title': '成本与取舍',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '可观测性的成本增长往往比业务还快，因为它是「按数据量线性收费」的。'
                 '一个不经意的 DEBUG 日志、一个高基数标签、一条全量采集的链路，'
                 '都可能在几个月后变成一张惊人的账单。控制成本要在埋点设计阶段就做，而不是等账单来了再删。'),
                ('CODE', None, '成本优化的优先级',
                 '按收益从高到低：\n'
                 '\n'
                 '1. 降采样（最大收益，几乎无损）\n'
                 '   链路 100% -> 1%（异常全留）\n'
                 '   正常日志不采，错误日志全采\n'
                 '\n'
                 '2. 删无用指标（收益大，风险低）\n'
                 '   半年没人看过的面板 -> 对应的指标可以停\n'
                 '   高基数标签（userId、path 未归一化）-> 立刻改\n'
                 '\n'
                 '3. 缩短保留期（收益大，有取舍）\n'
                 '   INFO 日志 30 天 -> 14 天\n'
                 '   指标原始精度 15s 保留 15 天，之后降采样\n'
                 '\n'
                 '4. 冷热分层（收益中，实施成本高）\n'
                 '   7 天内热存，之后转对象存储'),
                ('PARAGRAPH', None, None,
                 '第 1 项收益最大：链路从 100% 降到 1%，成本降两个数量级，'
                 '只要保证异常和慢请求全留，排障能力几乎不受影响。'
                 '第 2 项最容易被忽视——指标一旦建了很少有人删，'
                 '而高基数标签的成本是指数级的。建议每季度做一次「指标审计」：'
                 '列出所有指标，标注 owner 和用途，没有的删掉。'),
                ('TABLE', None, '成本控制的杠杆',
                 '| 杠杆 | 成本影响 | 可观测性影响 | 实施难度 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| 链路采样 | 极大 | 小（异常全留） | 低 |\n'
                 '| 移除高基数标签 | 大 | 无 | 低 |\n'
                 '| 日志级别收敛 | 大 | 小 | 低 |\n'
                 '| 缩短保留期 | 中 | 中（影响回溯） | 低 |\n'
                 '| 冷热分层 | 中 | 小 | 中 |\n'
                 '| 换存储引擎 | 中 | 小 | 高 |'),
                ('TIP', None, '给可观测性设预算上限',
                 '把它当成一项有预算的基础设施，而不是「用多少算多少」。'
                 '常见做法是设为云支出的 10%~15%，超过就触发优化。'
                 '有上限的压力会逼出正确的取舍（采样、删指标），'
                 '而没有上限时，团队会不自觉地「多记一点总没坏处」，最后数据存了一堆、没人看。'),
            ],
        },
    ],
})

COURSE = {
    'slug': 'observability-basics',
    'name': '可观测性入门',
    'source_url': 'https://opentelemetry.io/docs/',
    'license': '演示内容·基于公开文档重写的示例·仅供训练',
    'renames': [('观测三件套', '可观测性的基本盘')],
    'chapters': CHAPTERS,
}
