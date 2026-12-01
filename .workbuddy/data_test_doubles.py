# -*- coding: utf-8 -*-
"""测试替身与 Mock：1 章 2 节 -> 8 章 20 节。"""

CHAPTERS = []

# ── 第 1 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '替身的谱系',
    'lessons': [
        {
            'slug': 'stub-vs-mock',
            'title': 'Stub 与 Mock 的差别',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '这两个词日常被混着用，但它们的断言对象完全不同。'
                 'Stub 只负责「给一个预设的返回值」，你断言的是被测代码拿着这个返回值算出了什么；'
                 'Mock 还会「记录调用」，你断言的是被测代码**怎样**调用了它——调了几次、参数是什么、顺序如何。'
                 '选 Stub 是测结果，选 Mock 是测协作方式。'),
                ('CODE', 'java', '同一个场景，两种断言',
                 '// Stub：只关心返回值，断言最终结果\n'
                 '@Test\n'
                 'void 汇率服务返回 7 时人民币换算正确() {\n'
                 '    when(rateApi.usdToCny()).thenReturn(new BigDecimal("7"));\n'
                 '\n'
                 '    BigDecimal cny = converter.toCny(new BigDecimal("10"));\n'
                 '\n'
                 '    assertEquals(new BigDecimal("70"), cny);\n'
                 '    // 没有任何 verify —— 怎么调的不管\n'
                 '}\n'
                 '\n'
                 '// Mock：关心协作，断言调用次数与参数\n'
                 '@Test\n'
                 'void 每次换算只查一次汇率() {\n'
                 '    when(rateApi.usdToCny()).thenReturn(new BigDecimal("7"));\n'
                 '\n'
                 '    converter.toCny(new BigDecimal("10"));\n'
                 '\n'
                 '    verify(rateApi, times(1)).usdToCny();\n'
                 '    // 断言的不是 70 这个结果，而是「只查了一次」这个行为\n'
                 '}\n'
                 '\n'
                 '// 第二种测试更脆：把汇率缓存起来之后它就红了，\n'
                 '// 尽管对外行为完全没变。'),
                ('PARAGRAPH', None, None,
                 '什么时候该用 Mock 断言调用？只有当「调用本身」就是业务要求时。'
                 '比如「支付成功后必须发一条通知」——发通知这个副作用你没法从返回值观察，'
                 '只能验证它被调用了。'
                 '而「换算结果对不对」这种有返回值的场景，用 Stub 就够了，'
                 '额外加 verify 只会让测试绑定实现。'),
                ('TABLE', None, '四类替身的分工',
                 '| 类型 | 作用 | 你断言什么 | 典型工具 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| Dummy | 只为填参数，从不使用 | 无 | 直接 new 一个空对象 |\n'
                 '| Stub | 提供预设返回值 | 被测代码的计算结果 | Mockito when().thenReturn() |\n'
                 '| Spy | 真实对象 + 可打桩 + 记录调用 | 结果 或 调用情况 | Mockito spy() |\n'
                 '| Mock | 预设期望并验证交互 | 调用次数、参数、顺序 | Mockito verify() |\n'
                 '| Fake | 可工作的轻量实现 | 结果（和真实现一样） | 手写内存实现 |\n'
                 '\n'
                 'Fake 常被忽略但价值很高：一个用 HashMap 实现的内存仓储，'
                 '既能跑真实逻辑，又不需要数据库，抗重构能力远强于 Mock。'),
                ('TIP', None, '默认选 Stub，需要时才升级到 Mock',
                 '拿到一个协作对象，先想「它的返回值会影响我的结果吗」，'
                 '会就用 Stub；只有「它被调用这件事本身构成业务语义」时才用 Mock。'
                 '按这个顺序思考，测试会自然偏向「验行为」而不是「验实现」，'
                 '重构时红的次数会少一大半。'),
            ],
        },
        {
            'slug': 'test-double-types',
            'title': 'Dummy / Spy / Fake',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '除了 Stub 和 Mock，还有三种常被忽略的替身。'
                 'Dummy 只是为了满足参数列表，测试里根本不会用到它——'
                 '传 `null` 通常也行，但传一个空实现更安全，能避免意外的空指针。'
                 'Spy 是对真实对象的包装，默认走真实逻辑，只在你指定的方法上打桩。'
                 'Fake 则是一个「能用的简化实现」，比如内存队列、内存文件系统。'),
                ('CODE', 'java', 'Dummy、Spy、Fake 各一例',
                 '// Dummy：只为凑参数\n'
                 'var unusedLogger = mock(Logger.class);\n'
                 'var service = new OrderService(repo, unusedLogger);\n'
                 '\n'
                 '// Spy：真实对象，只改一个方法\n'
                 'var realClock = Clock.systemUTC();\n'
                 'var spyClock = spy(realClock);\n'
                 'doReturn(Instant.parse("2026-01-01T00:00:00Z"))\n'
                 '    .when(spyClock).instant();\n'
                 '// 其余方法仍走真实逻辑\n'
                 '\n'
                 '// Fake：可工作的内存实现\n'
                 'class InMemoryUserRepo implements UserRepository {\n'
                 '    private final Map<String, User> store = new ConcurrentHashMap<>();\n'
                 '\n'
                 '    public void save(User u) { store.put(u.id(), u); }\n'
                 '    public Optional<User> findById(String id) {\n'
                 '        return Optional.ofNullable(store.get(id));\n'
                 '    }\n'
                 '    public List<User> findByActive(boolean active) {\n'
                 '        return store.values().stream()\n'
                 '                    .filter(u -> u.active() == active).toList();\n'
                 '    }\n'
                 '}\n'
                 '// 这个 Fake 里真的实现了过滤逻辑，\n'
                 '// 所以它能测出「filter 写反了」这类 bug，Mock 测不出来。'),
                ('PARAGRAPH', None, None,
                 'Fake 的最大优势是「被测逻辑真的跑起来了」。'
                 '用 Mock 测 `findByActive(true)`，你只能预设它返回一个列表，'
                 '等于把被测方法的内部实现抄进了测试；'
                 '用 Fake，过滤逻辑会真的执行，写反了立刻红。'
                 '代价是你得维护这个 Fake——但它通常只有几十行，且很少变。'),
                ('TABLE', None, '什么时候用哪种',
                 '| 场景 | 推荐 | 原因 |\n'
                 '| --- | --- | --- |\n'
                 '| 参数只为满足签名 | Dummy | 不关心行为 |\n'
                 '| 需要固定返回值 | Stub | 最简单直接 |\n'
                 '| 只改真实对象的一个方法 | Spy | 其余逻辑保持真实 |\n'
                 '| 仓储、队列、文件系统 | Fake | 能跑真实逻辑，抗重构 |\n'
                 '| 验证副作用是否发生 | Mock | 副作用没有返回值可看 |\n'
                 '\n'
                 '仓储类几乎总是建议用 Fake 而不是 Mock：'
                 '一个内存实现能陪你把整个业务逻辑测完，而 Mock 要为每个方法各写一套桩。'),
                ('TIP', None, 'Spy 的默认行为容易造成意外',
                 '`spy(realObject)` 默认调用真实方法——包括构造函数里的副作用和外部 IO。'
                 '如果真实对象会连数据库，spy 一创建就连上了。'
                 '另外 `when(spy.method())` 会先真的执行一次 `method()`，'
                 '正确写法是 `doReturn(x).when(spy).method()`。'
                 '这两点让 Spy 成为最容易踩坑的替身，能不用就不用。'),
            ],
        },
        {
            'slug': 'when-to-use-double',
            'title': '什么时候需要替身',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '替身存在的唯一理由是「这个依赖不可控或太慢」。'
                 '不可控：真实 HTTP、第三方 API、短信网关、支付渠道。'
                 '太慢：真实数据库、启动容器、读写大文件。'
                 '不满足这两条的依赖，直接用真实现——'
                 '纯函数、内存计算、值对象、同进程内的简单服务，替身只会增加噪音。'),
                ('CODE', 'java', '判断顺序：真实现 → Fake → Stub → Mock',
                 '// 1. 能用真实现就用真实现（最快、最真实）\n'
                 '@Test\n'
                 'void 折扣计算() {\n'
                 '    var calc = new DiscountCalculator();   // 无依赖，直接 new\n'
                 '    assertEquals(90, calc.apply(100, MEMBER));\n'
                 '}\n'
                 '\n'
                 '// 2. 依赖有状态但可控 → 用 Fake\n'
                 '@Test\n'
                 'void 重复下单被拒() {\n'
                 '    var repo = new InMemoryOrderRepo();    // 有状态，但是内存的\n'
                 '    var service = new OrderService(repo);\n'
                 '    service.place(order("o-1"));\n'
                 '    assertThrows(DuplicateOrderException.class,\n'
                 '                 () -> service.place(order("o-1")));\n'
                 '}\n'
                 '\n'
                 '// 3. 外部系统不可控 → Stub\n'
                 'when(smsGateway.send(any())).thenReturn(SendResult.ok());\n'
                 '\n'
                 '// 4. 只有副作用需要验证 → Mock + verify\n'
                 'verify(smsGateway).send(argThat(m -> m.to().equals("138xxxx")));'),
                ('PARAGRAPH', None, None,
                 '这个顺序背后的逻辑是「真实性递减、控制力递增」。'
                 '真实现最真实但不可控，Mock 最可控但最不真实。'
                 '在能满足测试目标的前提下，永远选更靠前的那个——'
                 '因为越不真实的测试，越容易在重构时误报，也越容易漏掉真实的集成问题。'),
                ('TABLE', None, '需要替身的信号',
                 '| 信号 | 是否该用替身 |\n'
                 '| --- | --- |\n'
                 '| 依赖是 HTTP / 第三方 API | 是，必须 |\n'
                 '| 依赖需要 5 秒才能启动 | 是，用 Fake 或共享容器 |\n'
                 '| 依赖是纯计算类 | 否，直接 new |\n'
                 '| 依赖是同一个类里的私有方法 | 否，说明该拆方法了 |\n'
                 '| 依赖只是为了「将来可能换实现」 | 否，别为想象的需求加抽象 |\n'
                 '\n'
                 '最后一条是常见过度设计：为了「可替换」而抽出接口再 mock 掉，'
                 '结果代码里多了一层无意义的抽象，测试也没变简单。'),
                ('TIP', None, '先问「为什么不能直接用真的」',
                 '想 mock 一个东西之前，先花十秒问这个问题。'
                 '答案若是「它要连外网」，那就 mock；'
                 '答案若是「它需要我先准备一堆数据」，那可能该用 Fake 或 Builder，而不是 mock。'
                 '这个问题能挡掉一半不必要的替身。'),
            ],
        },
    ],
})

# ── 第 2 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': 'Mockito 基本用法',
    'lessons': [
        {
            'slug': 'mockito-stub',
            'title': '打桩：when 与返回',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'Mockito 的核心只有两个动作：打桩（stub）和验证（verify）。'
                 '打桩的写法是 `when(mock.method(args)).thenReturn(value)`。'
                 '它的语义是「当有人这样调用时，返回这个值」，'
                 '没被打桩的方法返回默认值——对象是 `null`、数字是 `0`、`Optional` 是 `empty`、'
                 '集合是空集合。这个默认行为经常被忽略，然后出现莫名其妙的空指针。'),
                ('CODE', 'java', '常用的四种打桩',
                 '// 1. 固定返回值\n'
                 'when(userRepo.findById("u-1"))\n'
                 '    .thenReturn(Optional.of(new User("u-1", "张三")));\n'
                 '\n'
                 '// 2. 连续调用返回不同值（第一次、第二次……）\n'
                 'when(retryPolicy.nextDelay())\n'
                 '    .thenReturn(100L, 200L, 400L);\n'
                 '\n'
                 '// 3. 抛异常\n'
                 'when(paymentApi.charge(any()))\n'
                 '    .thenThrow(new GatewayTimeoutException("超时"));\n'
                 '\n'
                 '// 4. 动态计算返回值（依赖入参）\n'
                 'when(rateApi.rate(anyString()))\n'
                 '    .thenAnswer(inv -> BigDecimal.ONE);\n'
                 '\n'
                 '// 5. void 方法：不能用 when(...)，要这样写\n'
                 'doThrow(new MailException("SMTP 拒绝"))\n'
                 '    .when(mailer).send(any());\n'
                 '\n'
                 '// 注意：MockitoExtension 会检查「打桩了但没用到」的桩，\n'
                 '// 默认严格模式会直接报 UnnecessaryStubbingException。'),
                ('PARAGRAPH', None, None,
                 '严格模式（`MockitoExtension` 默认开启）是个好东西：'
                 '它会在测试结束后检查「有没有打了桩却没被调用的方法」，有就报错。'
                 '这能抓住两类问题——一是测试写了冗余的桩，说明对被测逻辑的理解有偏差；'
                 '二是参数写错了导致桩没命中，实际返回了 null，'
                 '如果不报错，你会看到一个「断言失败」而不是「桩没命中」这种更准的信息。'),
                ('TABLE', None, '默认返回值一览',
                 '| 返回类型 | 未打桩时的值 | 常见后果 |\n'
                 '| --- | --- | --- |\n'
                 '| 对象引用 | null | 空指针 |\n'
                 '| int / long | 0 | 除零、判断为 false |\n'
                 '| boolean | false | 分支走错方向 |\n'
                 '| Optional | Optional.empty() | 逻辑走「找不到」分支 |\n'
                 '| List / Map | 空集合 | 循环体不执行 |\n'
                 '| Stream | 空流 | 下游收集到空列表 |\n'
                 '\n'
                 '`Optional` 与集合返回空而不是 null，这一点经常救场；'
                 '但也意味着「桩没命中」不会报错，只会静默走错分支。'),
                ('TIP', None, '不要在 when 里调用 mock 的其他方法',
                 '`when(repo.findById(idOf(saved)))` 里的 `idOf` 如果也是 mock 的方法，'
                 '在 `when` 执行时就会先被调用一次，行为完全不可预期。'
                 '参数尽量用字面量或已构造好的对象；'
                 '需要动态参数就用 `thenAnswer`，把逻辑放在回调里。'),
            ],
        },
        {
            'slug': 'mockito-verify',
            'title': '验证：到底调没调',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`verify(mock).method()` 断言「这个方法被调用了一次」，'
                 '不写次数时默认 `times(1)`。'
                 '它适合验证看不见的副作用：发消息、写日志、调用外部通知。'
                 '但它同时也是最容易滥用的工具——'
                 '每多一条 `verify`，测试就多绑定一处实现细节。'),
                ('CODE', 'java', 'verify 的正确用法与次数',
                 '// 恰好在某次调用（1 是默认值）\n'
                 'verify(mailer).send(any(Email.class));\n'
                 '\n'
                 '// 明确次数\n'
                 'verify(repo, times(2)).save(any());\n'
                 'verify(repo, never()).delete(anyString());\n'
                 'verify(repo, atLeastOnce()).save(any());\n'
                 'verify(repo, atMost(3)).save(any());\n'
                 '\n'
                 '// 不被调用的更简洁写法\n'
                 'verifyNoInteractions(smsGateway);\n'
                 '\n'
                 '// 没有任何未验证的调用（严格）\n'
                 'verifyNoMoreInteractions(repo);\n'
                 '\n'
                 '// 顺序敏感的场景（很少真的需要）\n'
                 'var inOrder = inOrder(repo, mailer);\n'
                 'inOrder.verify(repo).save(any());\n'
                 'inOrder.verify(mailer).send(any());'),
                ('PARAGRAPH', None, None,
                 '`times(2)` 这类断言几乎总是坏味道。'
                 '业务需求很少会写「必须调用两次」（偶尔有，比如「重试一次」）；'
                 '更多时候次数是实现的副产品——加了缓存就变一次，循环改成批量就变零次。'
                 '如果你发现自己在写 `times(2)`，先问一句：这个数字是需求，还是当前实现的巧合？'),
                ('TABLE', None, 'verify 用法的风险等级',
                 '| 写法 | 含义 | 风险 |\n'
                 '| --- | --- | --- |\n'
                 '| verify(mock).send(any()) | 至少发生了一次副作用 | 低，语义明确 |\n'
                 '| verify(mock, never()).delete(any()) | 不该发生的事 | 低，保护性强 |\n'
                 '| verify(mock, times(2)).save(any()) | 精确次数 | 高，绑定实现 |\n'
                 '| verifyNoMoreInteractions(mock) | 除已验证外不许有其他调用 | 很高，几乎必然误报 |\n'
                 '| inOrder.verify... | 顺序 | 高，除非顺序是业务契约 |\n'
                 '\n'
                 '`verifyNoMoreInteractions` 是典型的「看起来很严谨，实际很脆」——'
                 '被测代码多打一行日志、多查一个配置，它就红。'),
                ('TIP', None, '一个参数用了匹配器，其余全要用',
                 '一旦某个参数用了匹配器（`any()`、`eq()`、`argThat()`），'
                 '其余所有参数都必须用匹配器，否则 Mockito 直接抛 `InvalidUseOfMatchersException`。'
                 '`verify(repo).save(any(), "id-1")` 是错的，要写成 `save(any(), eq("id-1"))`。'
                 '这个错误信息很晦涩，但它百分之百是参数混用造成的。'),
            ],
        },
        {
            'slug': 'mockito-argument',
            'title': '参数匹配器与陷阱',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '参数匹配器（Argument Matcher）让打桩不必写死具体值。'
                 '`any()` 匹配任意非 null 值，`anyString()` 只匹配非 null 字符串，'
                 '`eq(x)` 匹配相等，`argThat(predicate)` 匹配任意自定义条件。'
                 '它们解决的核心问题是：当参数里含有时间戳、UUID 这类无法预知的值时，'
                 '你没法用字面量去精确匹配。'),
                ('CODE', 'java', '匹配器的常见组合',
                 '// 任意值\n'
                 'when(repo.save(any())).thenReturn(saved());\n'
                 '\n'
                 '// 类型限定\n'
                 'when(repo.save(any(Order.class))).thenReturn(saved());\n'
                 '\n'
                 '// 断言参数内容\n'
                 'verify(mailer).send(argThat(m ->\n'
                 '    m.subject().contains("订单") && m.to().endsWith("@example.com")));\n'
                 '\n'
                 '// 用断言风格的匹配器，失败信息更清楚\n'
                 'verify(mailer).send(\n'
                 '    argThat(m -> {\n'
                 '        assertThat(m.subject()).contains("订单");\n'
                 '        return true;\n'
                 '    }));\n'
                 '\n'
                 '// 捕获参数，事后检查（适合复杂对象）\n'
                 'var captor = ArgumentCaptor.forClass(Email.class);\n'
                 'verify(mailer).send(captor.capture());\n'
                 'Email sent = captor.getValue();\n'
                 'assertEquals("下单成功", sent.subject());\n'
                 '\n'
                 '// ⚠️ 一旦用了匹配器，所有参数都得是匹配器\n'
                 '// verify(repo).save(any(), "id-1");        ❌\n'
                 '// verify(repo).save(any(), eq("id-1"));     ✅'),
                ('PARAGRAPH', None, None,
                 '`ArgumentCaptor` 是比 `argThat` 更实用的工具：'
                 '`argThat` 里的断言失败时，报错信息是「参数不匹配」，你还得自己猜实际值；'
                 'captor 把参数捕获出来，失败信息就是普通的断言失败，'
                 '能直接看到期望与实际。'
                 '复杂对象、多次调用、需要跨调用比对时，优先用 captor。'),
                ('TABLE', None, '匹配器速查',
                 '| 匹配器 | 匹配 | 注意 |\n'
                 '| --- | --- | --- |\n'
                 '| any() | 任意值，含 null | 不检查类型 |\n'
                 '| any(Class) | 该类型的任意非 null 值 | 推荐，类型更安全 |\n'
                 '| anyString() / anyInt() | 非 null 字符串 / 任意 int | `anyInt()` 匹配 0 |\n'
                 '| eq(x) | 等于 x（走 equals） | 混用时必加 |\n'
                 '| isNull() / notNull() | 空 / 非空 | 比 any() 更精确 |\n'
                 '| argThat(p) | 自定义条件 | 失败信息弱，复杂场景用 captor |\n'
                 '\n'
                 '`any()` 与 `any(Class)` 的差别在 null：前者接受 null，后者不接受。'
                 '用 `any()` 时如果被测代码传了 null，你也会匹配成功，可能掩盖 bug。'),
                ('TIP', None, '匹配器的「一次性」规则',
                 '匹配器的状态是存在线程本地的栈里的，用完即清。'
                 '所以不能在 `@BeforeEach` 里预先算好匹配器再重复使用——'
                 '第二次用会因为栈已清空而报错。'
                 '也别把匹配器放在循环外复用一个变量，每次调用都要重新写一遍。'),
            ],
        },
    ],
})

# ── 第 3 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '外部依赖的替身',
    'lessons': [
        {
            'slug': 'double-http',
            'title': 'HTTP 客户端的替身',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'HTTP 依赖有两种替身层级：'
                 'mock 掉客户端（`HttpClient`、`RestTemplate`）本身，'
                 '或者起一个本地假的 HTTP 服务。'
                 '前者简单但绕过了序列化、状态码处理、重试逻辑；'
                 '后者能真实走一遍客户端栈，抓得住「反序列化字段名写错」这类问题。'
                 'Spring 项目里前者常用 `MockRestServiceServer`，后者常用 WireMock 或 MockWebServer。'),
                ('CODE', 'java', '两种层级各一例',
                 '// 层级一：mock 客户端（快，但绕过序列化）\n'
                 '@Test\n'
                 'void 汇率接口失败时降级为默认值() {\n'
                 '    when(rateClient.getRate("USD"))\n'
                 '        .thenThrow(new RestClientException("503"));\n'
                 '\n'
                 '    BigDecimal rate = service.rate("USD");\n'
                 '\n'
                 '    assertEquals(DEFAULT_RATE, rate);\n'
                 '}\n'
                 '\n'
                 '// 层级二：本地假服务（慢几十毫秒，但走真实 HTTP 栈）\n'
                 '@Test\n'
                 'void 能正确反序列化汇率响应() throws Exception {\n'
                 '    try (var server = new MockWebServer()) {\n'
                 '        server.enqueue(new MockResponse()\n'
                 '            .setHeader("Content-Type", "application/json")\n'
                 '            .setBody("{\\"base\\":\\"USD\\",\\"rates\\":{\\"CNY\\":7.12}}"));\n'
                 '        server.start();\n'
                 '\n'
                 '        var client = new RateClient(server.url("/").toString());\n'
                 '\n'
                 '        assertEquals(new BigDecimal("7.12"), client.rate("USD"));\n'
                 '        // 这条测试能抓住「字段名从 rates 改成 data」这种破坏\n'
                 '    }\n'
                 '}'),
                ('PARAGRAPH', None, None,
                 '判断该用哪一层，看你想验证什么。'
                 '验「业务逻辑对失败怎么处理」，mock 客户端就够，快且稳定。'
                 '验「协议契约」——字段名、状态码、Content-Type、超时——'
                 '就必须让请求真的走一遍 HTTP 栈，否则等于拿实现去验证实现。'
                 '常见的错误是全程只 mock 客户端，'
                 '上线时才发现对方返回的是 `{"data": {...}}` 而代码按 `{"rates": {...}}` 解析，全程拿到 null。'),
                ('TABLE', None, '两种层级对照',
                 '| 维度 | mock 客户端 | 本地假服务 |\n'
                 '| --- | --- | --- |\n'
                 '| 速度 | 极快 | 快（毫秒到几十毫秒） |\n'
                 '| 覆盖范围 | 只测调用之后的逻辑 | 含序列化、状态码、重试 |\n'
                 '| 能抓的 bug | 分支逻辑 | 协议不匹配、超时、编码 |\n'
                 '| 维护成本 | 低 | 中（要维护响应样本） |\n'
                 '| 典型工具 | Mockito + MockRestServiceServer | WireMock / MockWebServer |\n'
                 '\n'
                 '务实做法是「多数场景 mock 客户端，关键接口补一个假服务测试」。'
                 '关键接口指那些字段多、变更频繁、或者由外部团队维护的。'),
                ('TIP', None, '假服务的响应样本要能自动更新',
                 'WireMock 的映射文件手写容易和真实响应脱节。'
                 '更好的做法是从一次真实调用里抓下响应存成文件，'
                 '或者干脆让提供方定期跑一次「真实响应 vs 样本」的比对。'
                 '样本一旦过期，假服务测试就从「保护」变成「误导」。'),
            ],
        },
        {
            'slug': 'double-time-random',
            'title': '时钟、随机与 UUID 的替身',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '这三样严格说不是「外部依赖」，但它们同样不可控，'
                 '处理方法也一致：把它们抽象成一个可注入的接口，测试里给可控实现。'
                 'JDK 8 之后时间有了标准答案——`Clock`；'
                 '随机和 UUID 没有标准抽象，但可以自己包一个极小的接口。'),
                ('CODE', 'java', '三种不可控源的可控实现',
                 '// 1. 时钟：JDK 自带\n'
                 'Clock fixed = Clock.fixed(\n'
                 '    Instant.parse("2026-03-01T08:00:00Z"), ZoneId.of("UTC"));\n'
                 'LocalDate today = LocalDate.now(fixed);   // 永远 2026-03-01\n'
                 '\n'
                 '// 2. 随机：注入 Random 并固定种子\n'
                 'class CouponCodeGenerator {\n'
                 '    private final Random random;\n'
                 '    CouponCodeGenerator(Random random) { this.random = random; }\n'
                 '\n'
                 '    String next() {\n'
                 '        return String.format("%06d", random.nextInt(1_000_000));\n'
                 '    }\n'
                 '}\n'
                 '// 测试里 new Random(42) → 每次生成同一个序列\n'
                 '\n'
                 '// 3. UUID：包一个 Supplier\n'
                 'class OrderService {\n'
                 '    private final Supplier<UUID> ids;\n'
                 '    OrderService(Supplier<UUID> ids) { this.ids = ids; }\n'
                 '\n'
                 '    Order place(Cart c) { return new Order(ids.get(), c); }\n'
                 '}\n'
                 '// 测试里传一个自增序列，就能断言「生成的 id 会写进返回值」\n'
                 'Supplier<UUID> seq = new Supplier<>() {\n'
                 '    int n = 0;\n'
                 '    public UUID get() { return new UUID(0, ++n); }\n'
                 '};'),
                ('PARAGRAPH', None, None,
                 '这三样的共同点是：它们的值不重要，重要的是「代码怎么用这个值」。'
                 '测试过期逻辑，需要的不是一个特定的时间，而是「一个确定的时间点」；'
                 '测试 id 唯一性，需要的是「可控的 id 序列」。'
                 '一旦把不可控变成可控，那些「只在半夜失败」「只在特定机器失败」的测试就消失了。'),
                ('TABLE', None, '可控实现的写法',
                 '| 源 | 抽象 | 测试实现 |\n'
                 '| --- | --- | --- |\n'
                 '| 当前时间 | Clock（JDK 标准） | Clock.fixed / Clock.offset |\n'
                 '| 随机数 | Random 或自定义接口 | new Random(固定种子) |\n'
                 '| UUID | Supplier&lt;UUID&gt; | 自增序列 |\n'
                 '| 自增主键 | 由数据库生成，测试不依赖具体值 | 断言「不为空且互不相同」 |\n'
                 '| 系统属性 | 配置对象 | 直接构造对象 |\n'
                 '\n'
                 '自增主键那行很重要：不要断言 `id == 1`。'
                 '测试库里的 id 取决于执行顺序和历史数据，'
                 '断言具体值必然在某个时刻失败。'),
                ('TIP', None, '不要在测试里改系统时间',
                 '有些老代码靠 `TimeZone.setDefault()` 或第三方库改全局时间，'
                 '这类做法会污染整个 JVM，影响同一进程里的其他测试，'
                 '并行执行时更是灾难。'
                 '如果实在没法改代码，就把这条测试单独隔离（`@Tag` + 串行执行），'
                 '并在注释里写明「这是临时方案，等代码支持 Clock 后删除」。'),
            ],
        },
        {
            'slug': 'double-db',
            'title': '数据库替身的选择',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '数据库有三档替身：内存库（H2 / HSQLDB）、容器化真库（Testcontainers）、'
                 'mock 掉 Repository。'
                 '三者的真实性依次下降、速度依次上升，但坑的分布完全不同。'
                 'H2 的 MySQL 兼容模式能跑大部分简单 SQL，'
                 '但一旦用到窗口函数、JSON 函数、特定索引提示，行为就会分叉。'),
                ('CODE', 'java', 'Testcontainers：真库，一次性成本',
                 '@Testcontainers\n'
                 'class OrderRepoIT {\n'
                 '\n'
                 '    @Container\n'
                 '    static MySQLContainer<?> mysql =\n'
                 '        new MySQLContainer<>("mysql:8.0")\n'
                 '            .withDatabaseName("codepath")\n'
                 '            .withReuse(true);   // 本地复用，CI 上不用\n'
                 '\n'
                 '    @DynamicPropertySource\n'
                 '    static void props(DynamicPropertyRegistry r) {\n'
                 '        r.add("spring.datasource.url", mysql::getJdbcUrl);\n'
                 '        r.add("spring.datasource.username", mysql::getUsername);\n'
                 '        r.add("spring.datasource.password", mysql::getPassword);\n'
                 '    }\n'
                 '\n'
                 '    @Test\n'
                 '    void 唯一约束冲突时抛指定异常() {\n'
                 '        repo.save(new Sku("A-1"));\n'
                 '        assertThatThrownBy(() -> repo.save(new Sku("A-1")))\n'
                 '            .isInstanceOf(DataIntegrityViolationException.class);\n'
                 '    }\n'
                 '}\n'
                 '\n'
                 '// 首次启动约 10~30 秒（拉镜像），之后复用只要 3~5 秒。\n'
                 '// withReuse(true) 需要本地开启 ~/.testcontainers.properties。'),
                ('PARAGRAPH', None, None,
                 '选择标准是「这个测试在验什么」。'
                 '验业务规则（比如「余额不足不能下单」），内存库足够；'
                 '验 SQL 本身（复杂 join、索引命中、事务隔离级别、锁行为），'
                 '必须用和线上同版本的真库，因为优化器和方言差异会导致「本地过、线上慢」。'
                 '验 Repository 的 mock 几乎从没意义——'
                 'mock 掉 Repository 之后，你测的是「Service 有没有调用它」，'
                 '而 Repository 自身的 SQL 完全没被验证。'),
                ('TABLE', None, '三档替身对照',
                 '| 方案 | 启动成本 | SQL 真实度 | 适用 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| H2 内存 | 毫秒 | 中低，方言有差异 | 简单 CRUD、业务规则 |\n'
                 '| Testcontainers | 3~30 秒 | 高，同版本同方言 | 复杂查询、索引、事务、锁 |\n'
                 '| mock Repository | 零 | 无 | 几乎只在测「调用关系」时 |\n'
                 '\n'
                 '务实组合：单元测试用内存仓储 Fake，集成测试用 Testcontainers 跑关键 SQL，'
                 '两者都不覆盖「mock Repository」这种半吊子方案。'),
                ('TIP', None, 'H2 的兼容模式不是 MySQL',
                 '`MODE=MySQL` 能让大部分 DDL 跑通，但开发者要清楚它只是「尽力模拟」：'
                 '`ON DUPLICATE KEY UPDATE`、`JSON_EXTRACT`、`GROUP_CONCAT` 的语法与行为都可能不同，'
                 '索引选择逻辑更是完全不同。'
                 '依赖这些特性的 SQL，一定要在真库上验一遍，否则测试给的是虚假安全感。'),
            ],
        },
    ],
})

# ── 第 4 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '过度 mock 的代价',
    'lessons': [
        {
            'slug': 'dont-over-mock',
            'title': '不要过度 Mock',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '把所有协作者都 mock 掉，测试就变成了「实现细节的说明书」：'
                 '它精确描述了当前代码调用了谁、按什么顺序、传了什么参数。'
                 '这份说明书唯一的用途是「证明代码现在是这样写的」——'
                 '一旦重构，它会成片地红，而你对外的行为一点没变。'
                 '红得越多，团队越不信任测试，最后干脆关掉。'),
                ('CODE', 'java', '同一个行为的两种测法',
                 '// ❌ 过度 mock：把内部实现全钉死\n'
                 '@Test\n'
                 'void 下单() {\n'
                 '    when(cartService.validate(any())).thenReturn(true);\n'
                 '    when(stockService.check(any())).thenReturn(true);\n'
                 '    when(priceService.calc(any())).thenReturn(TEN);\n'
                 '    when(discountService.apply(any(), any())).thenReturn(NINE);\n'
                 '    when(repo.save(any())).thenReturn(order());\n'
                 '\n'
                 '    service.place(cart());\n'
                 '\n'
                 '    // 这四条 verify 断言的是「内部怎么拆分职责」\n'
                 '    verify(cartService).validate(any());\n'
                 '    verify(stockService).check(any());\n'
                 '    verify(priceService).calc(any());\n'
                 '    verify(discountService).apply(any(), any());\n'
                 '}\n'
                 '// 把折扣逻辑内联进 place()，这条测试立刻红——\n'
                 '// 尽管「下单成功、金额正确」这个行为完全没变。\n'
                 '\n'
                 '// ✅ 测行为：只 mock 外部世界，断言可观察结果\n'
                 '@Test\n'
                 'void 下单成功后金额为折后价() {\n'
                 '    var service = new OrderService(new InMemoryRepo(), fakeStock(), clock);\n'
                 '\n'
                 '    Order order = service.place(cartOf(item("A", 100), member()));\n'
                 '\n'
                 '    assertEquals(new BigDecimal("90.00"), order.total());\n'
                 '    assertEquals(PAID_PENDING, order.status());\n'
                 '}'),
                ('PARAGRAPH', None, None,
                 '区分「内部协作」与「外部边界」是避免过度 mock 的关键。'
                 '内部协作（同进程、自己维护的服务类）不该 mock——它们的组合方式本来就该允许变化；'
                 '外部边界（HTTP、数据库、消息队列、第三方 SDK）才需要替身，'
                 '因为跨出进程之后你就失去了控制权和速度。'
                 '一个实用的判断：这个依赖的代码是不是在同一个仓库里？是就别 mock。'),
                ('TABLE', None, '过度 mock 的症状',
                 '| 症状 | 说明 | 改法 |\n'
                 '| --- | --- | --- |\n'
                 '| 一条测试 5 个以上 mock | 被测类依赖太多 | 先看是不是该拆类 |\n'
                 '| 改内部实现就红一片 | 测的是结构不是行为 | 改用真实/Fake 协作对象 |\n'
                 '| mock 返回值的构造代码比测试还长 | 桩太重 | 用 Builder 或捕获真实对象 |\n'
                 '| 每个 mock 都要 verify | 在记录过程 | 只验有业务意义的副作用 |\n'
                 '| 测试名字叫「调用 X 时执行 Y」 | 描述实现步骤 | 改成描述业务结果 |\n'
                 '\n'
                 '「测试名描述实现步骤」是最强的信号：'
                 '业务方不会说「调用库存服务检查库存」，他们说的是「库存不足时不能下单」。'),
                ('TIP', None, 'mock 数量是设计压力的读数',
                 '一个类需要 mock 五个协作者才能测，通常不是测试写错了，是这个类管得太宽。'
                 '把「校验、计价、库存、持久化、通知」都塞进一个 `place()` 里，'
                 '测试自然要 mock 五次。'
                 '与其忍着写，不如把其中两块拆出去——测试会跟着变简单。'),
            ],
        },
        {
            'slug': 'mock-refactor-pain',
            'title': 'Mock 与重构的冲突',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'Mock 的本质是「在编译期就绑定了方法的签名与调用方式」。'
                 '所以只要方法名、参数、调用次数变了，测试就红——'
                 '哪怕行为完全一致。'
                 '这不是 mock 的缺陷，而是它的固有属性：'
                 '它把「结构」也纳入了测试的断言范围。'
                 '理解这一点，才能在重构时判断「这条红是真问题还是噪音」。'),
                ('CODE', 'java', '重构前后的 mock 维护成本',
                 '// 重构前：OrderService 直接调 PriceService\n'
                 'when(priceService.calc(items)).thenReturn(TEN);\n'
                 '\n'
                 '// 重构：把计价挪到 PricingFacade，OrderService 改调 facade\n'
                 '// 行为完全不变，但所有相关测试都要改：\n'
                 '// when(pricingFacade.total(items)).thenReturn(TEN);\n'
                 '//\n'
                 '// 一个类被 30 条测试 mock 过，这次重构就要改 30 处。\n'
                 '// 而如果用真实对象或 Fake：\n'
                 '\n'
                 '@Test\n'
                 'void 下单金额为折后价() {\n'
                 '    var service = new OrderService(\n'
                 '        new InMemoryRepo(),\n'
                 '        new PricingFacade(new RuleEngine()),   // 真实协作\n'
                 '        fixedClock);\n'
                 '\n'
                 '    assertEquals(new BigDecimal("90.00"),\n'
                 '                 service.place(cartOf(item("A", 100), member())).total());\n'
                 '}\n'
                 '// 重构成什么样都不影响这条测试——它只认结果。'),
                ('PARAGRAPH', None, None,
                 '一个心智模型：mock 把测试从「黑盒」变成了「白盒」。'
                 '黑盒测试只关心输入输出，重构安全；'
                 '白盒测试关心内部结构，重构必红。'
                 '两者都有价值，但比例应该严重偏向黑盒——'
                 '白盒测试只留给那些「结构本身就是契约」的地方，'
                 '比如「必须先扣库存再扣款」这种有顺序要求的业务规则。'),
                ('TABLE', None, '重构时怎么判断红是不是噪音',
                 '| 情况 | 判断 | 处理 |\n'
                 '| --- | --- | --- |\n'
                 '| 只有 verify 失败，断言都过 | 是实现变了，行为没变 | 改 verify 或删掉 |\n'
                 '| 桩没命中导致空指针 | 签名变了 | 更新桩；考虑少 mock |\n'
                 '| 断言值变了 | 行为真变了 | 认真核对，可能是 bug |\n'
                 '| 编译失败 | 签名变了 | 批量更新，这是重构的固定成本 |\n'
                 '\n'
                 '第一行是最常见的：行为全对，但 `verify(x, times(1))` 变成了两次。'
                 '这种情况下测试确实「保护」了某个东西，但那东西不是业务价值。'),
                ('TIP', None, '重构前先跑一遍测试',
                 '重构时最怕「本来就红」和「被我改红」混在一起。'
                 '动手前先全绿跑一遍，把已知的失败记下来（或者先修掉），'
                 '再开始改。'
                 '否则你会花一半时间在排查「这个红是不是我刚才弄的」。'),
            ],
        },
        {
            'slug': 'behavior-vs-implementation',
            'title': '测行为不测实现',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '「行为」是外部能观察到的东西：返回值、抛出的异常、对外发送的请求、'
                 '持久化后的状态。'
                 '「实现」是达成行为的方式：调用了哪个方法、分几步、用什么数据结构。'
                 '好的测试只断言行为，因为行为是需求的一部分，实现不是。'
                 '需求不变，行为就不该变；实现随便改。'),
                ('CODE', 'java', '把「实现断言」翻译成「行为断言」',
                 '// 实现断言：内部用了缓存\n'
                 'verify(cache).get("key-1");\n'
                 'verify(repo, times(1)).findById("key-1");\n'
                 '// 问题：换成 Caffeine、或者改成预加载，测试就红\n'
                 '\n'
                 '// 行为断言：第二次查询更快 / 不再打数据库\n'
                 '@Test\n'
                 'void 第二次查询不再访问数据库() {\n'
                 '    var countingRepo = new CountingRepo(new InMemoryRepo());\n'
                 '    var service = new UserService(countingRepo, cache);\n'
                 '\n'
                 '    service.find("u-1");\n'
                 '    service.find("u-1");\n'
                 '\n'
                 '    assertEquals(1, countingRepo.queryCount());\n'
                 '    // 这个断言不关心缓存怎么实现，只关心「少查了一次」\n'
                 '}\n'
                 '\n'
                 '// 行为断言：超时后降级\n'
                 '@Test\n'
                 'void 汇率服务超时时使用上次成功的值() { }\n'
                 '// 而不是「verify(retryTemplate).execute(...) 被调用 3 次」'),
                ('PARAGRAPH', None, None,
                 '实践上有个简单检验：把这个测试念给产品经理听，他能不能判断对错。'
                 '「第二次查询不再访问数据库」他能懂；'
                 '「验证 cache.get 被调用一次」他只会问「所以呢」。'
                 '能被业务语言复述的测试，通常就是行为测试。'),
                ('TABLE', None, '实现 vs 行为的对照',
                 '| 实现断言 | 行为断言 |\n'
                 '| --- | --- |\n'
                 '| verify(repo).save(x) | 查询能查到 x |\n'
                 '| verify(mailer, times(1)).send(x) | 收件箱里有一封给该用户的信 |\n'
                 '| verify(cache).put(k, v) | 第二次读不再走数据库 |\n'
                 '| assertEquals(3, list.size()) 后逐个取 | assertThat(list).containsExactly(...) |\n'
                 '| 断言内部状态字段 | 通过公开方法观察状态 |\n'
                 '\n'
                 '表格左边那一列不是「错误」，而是「更脆」。'
                 '在确实没有可观察行为的场景（纯副作用），它们才有必要。'),
                ('TIP', None, '用「重命名测试」自检',
                 '如果一条测试的名字必须提到某个类名或方法名，'
                 '比如「调用 PriceService 计算总价」，那它大概率在测实现。'
                 '把名字改成业务语言，你会发现有些测试根本改不出来——'
                 '因为它们保护的确实不是业务行为。这类测试可以考虑删掉。'),
            ],
        },
    ],
})

# ── 第 5 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '假对象与内存实现',
    'lessons': [
        {
            'slug': 'fake-repository',
            'title': '内存仓储：比 Mock 更耐重构',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '内存仓储（In-Memory Repository）是一个用 `Map` 或 `List` 实现的接口实现类。'
                 '它的好处是：被测逻辑真的跑起来了，查询条件、过滤、排序都会真实执行，'
                 '而你又不需要数据库。'
                 '一个几十行的类，能替代几十个 mock 桩，而且被测代码怎么重构它都不用改。'),
                ('CODE', 'java', '一个能撑起业务测试的内存仓储',
                 'public class InMemoryOrderRepo implements OrderRepository {\n'
                 '    private final Map<String, Order> byId = new LinkedHashMap<>();\n'
                 '\n'
                 '    @Override\n'
                 '    public Order save(Order o) {\n'
                 '        byId.put(o.id(), o);\n'
                 '        return o;\n'
                 '    }\n'
                 '\n'
                 '    @Override\n'
                 '    public Optional<Order> findById(String id) {\n'
                 '        return Optional.ofNullable(byId.get(id));\n'
                 '    }\n'
                 '\n'
                 '    @Override\n'
                 '    public List<Order> findByStatus(Status s) {\n'
                 '        return byId.values().stream()\n'
                 '                   .filter(o -> o.status() == s)\n'
                 '                   .sorted(Comparator.comparing(Order::createdAt).reversed())\n'
                 '                   .toList();\n'
                 '    }\n'
                 '\n'
                 '    // 测试辅助：直接注入数据，跳过完整下单流程\n'
                 '    void seed(Order... orders) {\n'
                 '        for (Order o : orders) byId.put(o.id(), o);\n'
                 '    }\n'
                 '}\n'
                 '\n'
                 '// 用它写测试：\n'
                 'var repo = new InMemoryOrderRepo();\n'
                 'repo.seed(paid("o-1"), paid("o-2"), created("o-3"));\n'
                 'assertEquals(2, new OrderQuery(repo).paidCount());'),
                ('PARAGRAPH', None, None,
                 '内存实现要刻意保持「和真实现语义一致」，尤其是排序与空值处理。'
                 '如果真库的 `findByStatus` 按时间倒序，内存实现也必须倒序，'
                 '否则测试过了、线上顺序不对。'
                 '这类差异不会自动暴露，只能靠人记住——所以内存实现要写得足够简单，'
                 '简单到「一眼能确认它和 SQL 的语义一致」。'),
                ('TABLE', None, '内存仓储 vs Mock',
                 '| 维度 | 内存仓储 | Mock Repository |\n'
                 '| --- | --- | --- |\n'
                 '| 过滤/排序逻辑 | 真实执行 | 不执行（你直接给结果） |\n'
                 '| 重构影响 | 几乎为零 | 方法签名变了就要改 |\n'
                 '| 初始化成本 | 写一次，长期复用 | 每条测试重写桩 |\n'
                 '| 能测出的 bug | 过滤条件写反、排序错 | 只能测「有没有调用」 |\n'
                 '| 适用 | Service 层业务逻辑 | 极少，验证调用关系 |\n'
                 '\n'
                 '一个信号：如果你发现某个 Repository 的 mock 桩在十条测试里重复出现，'
                 '那就该把它换成内存实现了。'),
                ('TIP', None, '内存仓储不能替代 SQL 测试',
                 '内存实现跑的是 Java 的流式过滤，不是 SQL。'
                 '它测不出「SQL 里漏了 WHERE 条件」「索引没命中」「事务隔离级别不对」这些真问题。'
                 '所以它是 Service 层测试的伙伴，不是 Repository 层测试的替代品——'
                 '后者仍然需要真库（Testcontainers）。'),
            ],
        },
        {
            'slug': 'fake-vs-mock',
            'title': 'Fake 与 Mock 怎么选',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '选择标准可以压缩成一句话：'
                 '被测代码要「读取」依赖的状态，用 Fake；'
                 '只关心「写入」或「通知」这个动作，用 Mock。'
                 '读取（查询、判断、过滤）需要真实的数据结构来承载，Fake 天然合适；'
                 '写入（保存、发送、记录）往往没有返回值可断言，只能靠 Mock 验证。'),
                ('CODE', 'java', '两种场景的对照写法',
                 '// 场景一：读取 —— 用 Fake（需要真实数据）\n'
                 '@Test\n'
                 'void 只统计已支付的订单() {\n'
                 '    var repo = new InMemoryOrderRepo();\n'
                 '    repo.seed(paid("o-1"), paid("o-2"), created("o-3"));\n'
                 '    var report = new DailyReport(repo);\n'
                 '\n'
                 '    assertEquals(2, report.paidCount());\n'
                 '    // 过滤逻辑真实执行，写错立刻红\n'
                 '}\n'
                 '\n'
                 '// 场景二：通知 —— 用 Mock（没有返回值可看）\n'
                 '@Test\n'
                 'void 下单成功后通知仓库() {\n'
                 '    var notifier = mock(WarehouseNotifier.class);\n'
                 '    var service = new OrderService(new InMemoryRepo(), notifier);\n'
                 '\n'
                 '    service.place(cart());\n'
                 '\n'
                 '    verify(notifier).shipRequested(argThat(r -> r.items().size() == 1));\n'
                 '    // 「通知发生了」这件事只能这样验\n'
                 '}\n'
                 '\n'
                 '// 场景三：通知 + 需要检查内容 —— 用 Captor 或自定义 Fake\n'
                 'var sent = new ArrayList<ShipRequest>();\n'
                 'WarehouseNotifier recording = sent::add;   // 函数式接口可以用 lambda 当 Fake\n'
                 'verify... 不再需要，直接断言 sent'),
                ('PARAGRAPH', None, None,
                 '第三种写法值得记：如果接口是单方法（函数式接口），'
                 '可以直接用一个 `List::add` 当「记录型 Fake」，比 Mock 更简洁、更类型安全。'
                 '`List<ShipRequest> sent` 里装的就是真实参数，'
                 '断言时按普通集合操作即可，不需要 `ArgumentCaptor` 那一套。'),
                ('TABLE', None, '选择决策表',
                 '| 被测代码对这个依赖做什么 | 选 | 理由 |\n'
                 '| --- | --- | --- |\n'
                 '| 查询并基于结果分支 | Fake | 需要真实数据与过滤逻辑 |\n'
                 '| 只写入，不读返回 | Mock 或记录型 Fake | 只能验「发生了」 |\n'
                 '| 读 + 写（仓储的典型形态） | Fake | 写进去要能读出来 |\n'
                 '| 需要验参数内容 | Captor 或记录型 Fake | 直接拿到真实参数 |\n'
                 '| 需要验调用次数/顺序 | Mock | Fake 不记录次数 |\n'
                 '\n'
                 '「读 + 写」这一行说明仓储永远优先 Fake：'
                 '用 Mock 的仓储，你写完还得自己骗自己「读的时候返回刚才写的」，等于在测试里重写了一遍仓储。'),
                ('TIP', None, 'Fake 也要有测试',
                 '内存实现本身可能有 bug——排序写反、过滤漏了 null 判断。'
                 '如果 Fake 出错，所有依赖它的测试都会给出错误结论。'
                 '给 Fake 写一组与真实现共用的契约测试（同一批断言跑两遍：一遍对 Fake，一遍对真库），'
                 '是保证它可信的低成本做法。'),
            ],
        },
    ],
})

# ── 第 6 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '替身放在哪一层',
    'lessons': [
        {
            'slug': 'mock-layer-choice',
            'title': '该 mock 哪一层',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '分层测试里最常见的困惑是「测 Service 要不要 mock Repository」。'
                 '答案是：取决于你想验的是「编排逻辑」还是「数据访问」。'
                 '如果验编排——比如「库存不足时不扣款」——Repository 用 Fake 就够了，'
                 '真实的数据结构能让分支逻辑跑起来；'
                 '如果验 SQL，那就起真库，mock 一点用都没有。'
                 '而 Controller 层几乎不该 mock Service：那一层的价值就在于「请求能真的进来」。'),
                ('CODE', 'java', '三层各自的替身策略',
                 '// Controller 层：不 mock Service，用 MockMvc 打真实请求\n'
                 '@WebMvcTest(OrderController.class)\n'
                 'class OrderControllerTest {\n'
                 '    @Autowired MockMvc mvc;\n'
                 '    @MockitoBean OrderService service;   // 只替外层依赖\n'
                 '\n'
                 '    @Test\n'
                 '    void 参数校验失败返回400() throws Exception {\n'
                 '        mvc.perform(post("/api/orders").contentType(JSON)\n'
                 '                .content("{\\"qty\\":0}"))\n'
                 '           .andExpect(status().isBadRequest())\n'
                 '           .andExpect(jsonPath("$.errors[0].field").value("qty"));\n'
                 '        // 这一段验的是「过滤器、参数绑定、序列化、异常处理」，\n'
                 '        // 全都需要真实的 Spring 栈，mock 掉就测不到了\n'
                 '    }\n'
                 '}\n'
                 '\n'
                 '// Service 层：Repository 用 Fake，外部依赖用 Stub\n'
                 'var service = new OrderService(new InMemoryRepo(), stubPayment(), fixedClock);\n'
                 '\n'
                 '// Repository 层：什么都不 mock，直接连真库\n'
                 '@DataJpaTest\n'
                 'class OrderRepoTest { /* 真库（内存或容器） */ }'),
                ('PARAGRAPH', None, None,
                 '`@WebMvcTest` 只加载 Web 层，`@DataJpaTest` 只加载 JPA 层，'
                 '这两个切片注解的价值就是「自动帮你决定 mock 哪一层」——'
                 '它只装配必要的组件，其余全部不加载。'
                 '用切片而不是 `@SpringBootTest` 起全量上下文，'
                 '单条测试能从十几秒降到一两秒。'),
                ('TABLE', None, '分层与替身策略',
                 '| 层 | 测什么 | 用什么替身 | 不该 mock |\n'
                 '| --- | --- | --- | --- |\n'
                 '| Controller | 路由、绑定、序列化、状态码 | Service（唯一的外层依赖） | 过滤器、转换器、异常处理器 |\n'
                 '| Service | 业务规则、编排、事务 | Repository（Fake）、外部 API（Stub） | 同进程内的领域对象 |\n'
                 '| Repository | SQL、映射、约束 | 无（连真库） | 不要 mock EntityManager |\n'
                 '| 领域对象 | 不变量、计算 | 无 | 不要 mock 值对象 |\n'
                 '\n'
                 '最后一行值得强调：mock 一个值对象（`Money`、`OrderId`）几乎总是错的方向，'
                 '它们的价值就在真实行为里，mock 掉等于把被测逻辑的核心挖空了。'),
                ('TIP', None, '别在 Controller 测试里 mock 掉异常处理器',
                 '`@WebMvcTest` 会自动装配 `@ControllerAdvice`，这正是它的价值——'
                 '你可以断言「参数校验失败返回 400 且带字段错误列表」。'
                 '如果为了「简化」把异常处理器也 mock 掉，'
                 '统一错误响应的结构就完全没被验证，而这恰恰是最容易前后端对不上的地方。'),
            ],
        },
        {
            'slug': 'mock-transaction',
            'title': '事务与替身的边界',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '事务是一个「在代理层生效」的机制：'
                 '`@Transactional` 靠 Spring 生成代理对象，在方法前后开启与提交事务。'
                 '这意味着两件事——同类内部自调用不走代理，事务失效；'
                 '以及用 mock 替换掉的对象根本没有代理，事务自然也不存在。'
                 '很多「测试里回滚了、线上没回滚」的问题都源于此。'),
                ('CODE', 'java', '自调用失效与替身的关系',
                 '@Service\n'
                 'class OrderService {\n'
                 '\n'
                 '    @Transactional\n'
                 '    public void place(Cart c) {\n'
                 '        saveOrder(c);\n'
                 '        notifyWarehouse(c);   // 若这里抛异常，saveOrder 应回滚\n'
                 '    }\n'
                 '\n'
                 '    @Transactional(propagation = REQUIRES_NEW)\n'
                 '    public void saveOrder(Cart c) { /* ... */ }\n'
                 '}\n'
                 '\n'
                 '// 上面 saveOrder 的 REQUIRES_NEW 不会生效：\n'
                 '// this.saveOrder(...) 是自调用，绕过了代理。\n'
                 '// 测试里如果 mock 掉 notifier 让它抛异常，\n'
                 '// 你会发现订单没回滚 —— 不是替身的问题，是事务边界的问题。\n'
                 '\n'
                 '// 正确做法：拆到另一个 Bean\n'
                 '@Service class OrderWriter {\n'
                 '    @Transactional(propagation = REQUIRES_NEW)\n'
                 '    public void save(Cart c) { /* ... */ }\n'
                 '}\n'
                 '// OrderService 注入 OrderWriter 再调用，代理才生效。'),
                ('PARAGRAPH', None, None,
                 '测试里用 `@Transactional` 让数据自动回滚很方便，但它有一致性问题：'
                 '外层测试事务会「吸收」内层的 `REQUIRES_NEW`，'
                 '导致你在测试里看不到真正的独立事务行为。'
                 '如果要验证「独立事务提交后即使外层失败也应保留」，'
                 '就必须去掉测试方法上的 `@Transactional`，改用 truncate 清理。'),
                ('TABLE', None, '事务相关的测试陷阱',
                 '| 现象 | 原因 | 处理 |\n'
                 '| --- | --- | --- |\n'
                 '| 断言「应该回滚」但数据还在 | 测试外层有 @Transactional 托着 | 去掉测试事务，用 truncate |\n'
                 '| REQUIRES_NEW 在测试里没独立 | 同上，外层事务吸收了它 | 同上 |\n'
                 '| 自调用的事务注解不生效 | 代理未介入 | 拆 Bean，或注入自身代理 |\n'
                 '| mock 掉的对象上 @Transactional 无效 | mock 没有代理 | 不要 mock 事务边界所在的对象 |\n'
                 '| 唯一约束不报错 | 事务没提交，约束未检查 | 用 @Commit 或非事务测试 |\n'
                 '\n'
                 '最后一行很典型：唯一索引的冲突检查发生在插入瞬间还是提交瞬间，'
                 '不同数据库行为不同。H2 上不报错、MySQL 上报错的情况真实存在。'),
                ('TIP', None, '别 mock 掉「事务边界所在的那个对象」',
                 '如果 `OrderService.place()` 是 `@Transactional` 的，'
                 '那么测试它的时候绝不能用 `mock(OrderService.class)` ——'
                 'mock 出来的对象没有代理，事务、事件发布、AOP 全都消失。'
                 '要测这个方法的业务逻辑，就真实构造它，只替换它的下游依赖。'),
            ],
        },
    ],
})

# ── 第 7 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '契约测试',
    'lessons': [
        {
            'slug': 'contract-testing',
            'title': '契约测试：替身之外的第三条路',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '用 Stub 模拟外部服务有一个根本缺陷：'
                 '你模拟的是「你以为对方会返回什么」，一旦对方真的改了，你的桩不会变。'
                 '集成测试能发现这个问题，但两个服务都得起来，成本高、还容易互相阻塞。'
                 '契约测试填的正是这个空档：把「双方约定的请求/响应」抽成一份可执行的契约文件，'
                 '生产方验证自己满足契约，消费方用契约生成桩。'),
                ('CODE', 'java', '契约的三方角色',
                 '// 1. 消费方定义期望（测试里声明）\n'
                 '@ExtendWith(PactConsumerTestExt.class)\n'
                 'class RateClientPactTest {\n'
                 '    @Pact(consumer = "order-service", provider = "rate-service")\n'
                 '    public RequestResponsePact 汇率接口(PactDslWithProvider b) {\n'
                 '        return b.given("USD 汇率为 7.12")\n'
                 '                .uponReceiving("查询美元汇率")\n'
                 '                .path("/rates/USD").method("GET")\n'
                 '                .willRespondWith().status(200)\n'
                 '                .body("{\\"base\\":\\"USD\\",\\"rate\\":7.12}")\n'
                 '                .toPact();\n'
                 '    }\n'
                 '\n'
                 '    @Test\n'
                 '    @PactTestFor(pactMethod = "汇率接口")\n'
                 '    void 能解析汇率响应(MockServer server) {\n'
                 '        var client = new RateClient(server.getUrl());\n'
                 '        assertEquals(new BigDecimal("7.12"), client.rate("USD"));\n'
                 '    }\n'
                 '}\n'
                 '\n'
                 '// 2. 契约文件生成到 target/pacts/order-service-rate-service.json\n'
                 '// 3. 生产方拉到这份文件，用自己真实的实现回放，验证是否满足\n'
                 '//    （Spring Cloud Contract 的 provider 侧会自动生成这个测试）'),
                ('PARAGRAPH', None, None,
                 '契约测试和集成测试的分工很清晰：'
                 '契约测试验「接口的形状」——字段名、类型、状态码、必填项；'
                 '集成测试验「业务的连通性」——认证、超时、重试、数据一致性。'
                 '前者快、可并行、不依赖对端在线；后者慢但完整。'
                 '两者都要有，但不能互相替代：'
                 '契约全绿也可能因为对方某个业务分支没实现而线上出错，'
                 '而集成测试全绿也可能因为字段悄悄改名而在别的调用方那里炸掉。'),
                ('TABLE', None, '三种验证方式的分工',
                 '| 方式 | 验什么 | 成本 | 依赖对端在线 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| Stub / Mock | 我的逻辑对给定输入的反应 | 极低 | 否 |\n'
                 '| 契约测试 | 双方对接口形状的约定 | 低 | 否（用契约文件） |\n'
                 '| 集成测试 | 端到端真的能通 | 高 | 是 |\n'
                 '\n'
                 '契约测试最容易被忽略的价值是「变更的可见性」：'
                 '生产方改字段会让契约验证失败，在合并前就暴露，'
                 '而不是等某个消费方上线后才发现。'),
                ('TIP', None, '契约要纳入版本管理',
                 '契约文件是双方共同的资产，不该只躺在某次构建的产物里。'
                 '把它提交进仓库（或发布到契约仓库），'
                 '消费方和生产方都能看到「当前约定长什么样」，'
                 '评审接口变更时也有个对照物。'
                 '只存在 CI 产物里的契约，一周后就没人知道它是什么状态了。'),
            ],
        },
        {
            'slug': 'consumer-driven',
            'title': '消费者驱动的契约',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '传统做法是生产方定义接口文档，消费方照着实现。'
                 '消费者驱动契约（CDC）反过来：由消费方声明「我实际用到哪些字段、什么格式」，'
                 '生产方验证自己是否满足所有消费方的期望。'
                 '好处是精确——生产方可以放心删掉「没人用的字段」，'
                 '因为所有被用到的字段都被契约显式记录了。'),
                ('CODE', 'yaml', '一份契约文件长什么样',
                 'consumer: order-service\n'
                 'provider: rate-service\n'
                 'interactions:\n'
                 '  - description: 查询美元汇率\n'
                 '    request:\n'
                 '      method: GET\n'
                 '      path: /rates/USD\n'
                 '    response:\n'
                 '      status: 200\n'
                 '      headers:\n'
                 '        Content-Type: application/json\n'
                 '      body:\n'
                 '        base: USD\n'
                 '        rate: 7.12\n'
                 '\n'
                 '# 这份文件只有「order-service 真正依赖的部分」：\n'
                 '# 它没声明 updatedAt、也没声明 provider 版本号，\n'
                 '# 所以生产方改这些字段不会破坏契约。'),
                ('PARAGRAPH', None, None,
                 'CDC 的落地难点不在技术，在组织：'
                 '谁负责跑生产方验证、什么时候跑、失败了谁修。'
                 '常见做法是把生产方验证挂在生产方的流水线上——'
                 '它每次构建都会拉取所有消费方的契约并回放，'
                 '一旦不满足就在自己的 CI 上红，而不是等消费方报障。'
                 '这样「破坏契约」的责任自然落在改动方身上。'),
                ('TABLE', None, 'CDC 与传统接口文档的差别',
                 '| 维度 | 接口文档 | 消费者驱动契约 |\n'
                 '| --- | --- | --- |\n'
                 '| 谁定义 | 生产方 | 消费方声明，生产方验证 |\n'
                 '| 是否可执行 | 否，靠人对照 | 是，CI 会自动跑 |\n'
                 '| 字段可删性 | 不清楚有没有人用 | 契约里没有就是没人用 |\n'
                 '| 维护成本 | 容易过期 | 过期就红，被迫同步 |\n'
                 '| 适用规模 | 单方对外提供 API | 内部多服务互相调用 |\n'
                 '\n'
                 '对外的公开 API 仍然需要文档（因为消费方不可枚举），'
                 '内部服务之间更适合 CDC——消费方是知道的那几家。'),
                ('TIP', None, '契约不要写成「全字段快照」',
                 '把响应的每个字段都写进契约，看似严谨，实际把生产方锁死了：'
                 '加字段、改字段顺序都可能触发失败，而消费方根本没用到那些字段。'
                 '契约只该包含「消费方真正读取的部分」，'
                 '这才是 CDC 相对文档的核心优势——它精确表达了依赖面。'),
            ],
        },
    ],
})

# ── 第 8 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '替身的纪律',
    'lessons': [
        {
            'slug': 'spy-partial',
            'title': 'Spy 与部分替身的风险',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'Spy 是「包在真实对象外面的一层壳」，默认所有方法走真实逻辑，'
                 '只有你显式打桩的方法才被替换。'
                 '它看起来很适合「只想改一个方法」的场景，'
                 '但恰恰因为这个「部分真实」的特性，它成了最难排查的替身。'
                 '你很难说清一条失败的 Spy 测试里，哪些行为是真的、哪些是假的。'),
                ('CODE', 'java', 'Spy 的两个经典坑',
                 '// 坑一：when(spy.method()) 会先真的执行一次\n'
                 'var spy = spy(new ReportService());\n'
                 'when(spy.generate()).thenReturn(fake);   // ❌ generate() 真的跑了一次\n'
                 'doReturn(fake).when(spy).generate();     // ✅ 不执行原方法\n'
                 '\n'
                 '// 坑二：spy 的构造函数副作用\n'
                 'var spy2 = spy(new DbService());\n'
                 '// 如果 DbService 的构造函数里就建了连接池，\n'
                 '// 这一行已经连上数据库了 —— 你还没开始测。\n'
                 '\n'
                 '// 坑三：final 方法、private 方法、static 方法都拦不住\n'
                 '// Mockito 对它们无能为力（除非用 inline mock maker 且有性能代价），\n'
                 '// 打桩会静默失败，测试继续走真实逻辑。\n'
                 '\n'
                 '// 更稳的替代：把要替换的那部分拆成独立依赖\n'
                 'class ReportService {\n'
                 '    private final Fetcher fetcher;      // 注入\n'
                 '    private final Formatter formatter;  // 注入\n'
                 '    // 想替换哪部分就替换哪个依赖，不需要 spy\n'
                 '}'),
                ('PARAGRAPH', None, None,
                 'Spy 最常见的正当用途是「遗留代码改造的过渡期」：'
                 '一个巨大的类暂时拆不开，只能 spy 掉其中一个方法先测起来。'
                 '这是合理的权宜之计，但要给它一个期限——'
                 '写进技术债清单，等拆完就删掉。'
                 '如果 Spy 变成了常态，说明代码结构已经阻碍了测试，该动手重构了。'),
                ('TABLE', None, 'Spy 的适用与不适用',
                 '| 场景 | 用 Spy |\n'
                 '| --- | --- |\n'
                 '| 遗留大类的过渡测试 | 可以，但要记录技术债 |\n'
                 '| 只想替换一个耗时方法 | 优先考虑拆依赖 |\n'
                 '| 需要验证真实对象的部分调用 | 可以，但 Fake 通常更清楚 |\n'
                 '| 静态方法 / final 方法 | 不行，静默失败 |\n'
                 '| 构造函数有副作用的对象 | 危险，创建即副作用 |\n'
                 '\n'
                 '「静默失败」是 Spy 最危险的地方：打桩没生效不会报错，'
                 '测试会走真实逻辑，如果真实逻辑恰好也能过，你就得到一个假绿。'),
                ('TIP', None, '能用 doReturn 就别用 when',
                 '对 Spy 打桩一律用 `doReturn(x).when(spy).method()`，'
                 '因为 `when(spy.method())` 会先真实执行一次该方法。'
                 '如果那个方法有副作用（写库、发请求），你已经造成了污染；'
                 '如果它抛异常，连打桩这行都过不去。'
                 '这个差别只在 Spy 上体现，对普通 mock 两者等价。'),
            ],
        },
        {
            'slug': 'mock-discipline',
            'title': '团队级的替身规则',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '替身的使用需要团队级约定，否则同一个人写的两个测试可能采用完全不同的策略，'
                 '评审时无从判断对错。'
                 '一套可执行的规则不需要很长，四条就够：'
                 '优先真实对象 → 有状态用 Fake → 跨进程用 Stub → 只有验副作用才用 Mock。'
                 '把这四条写进 README，评审时直接引用。'),
                ('CODE', 'java', '一条可检查的规则：mock 数量上限',
                 '// 约定：单个测试类的 mock 字段不超过 3 个\n'
                 '@ExtendWith(MockitoExtension.class)\n'
                 'class OrderServiceTest {\n'
                 '    @Mock OrderRepository repo;        // 1\n'
                 '    @Mock PaymentGateway payment;      // 2\n'
                 '    @Mock WarehouseNotifier notifier;  // 3\n'
                 '    // 如果还需要第 4 个，先问：这个类是不是管得太多了？\n'
                 '}\n'
                 '\n'
                 '// 用 ArchUnit 把规则变成自动检查：\n'
                 '@ArchTest\n'
                 'static final ArchRule 服务类依赖不宜过多 =\n'
                 '    classes().that().haveSimpleNameEndingWith("Service")\n'
                 '             .should().haveAtMostDependencies(6);\n'
                 '\n'
                 '// 或者更直接：统计测试里的 mock 数量，超过阈值在 CI 上警告\n'
                 '// grep -c "@Mock" src/test/java/**/*Test.java\n'
                 '// 单个文件超过 5 就人工看一眼'),
                ('PARAGRAPH', None, None,
                 '规则要有可检查的形式，否则半年后就会退化成「大家都知道但没人遵守」。'
                 '最简单的检查是数字：一个测试类的 mock 数量、一条测试的 verify 数量、'
                 '测试代码与被测代码的行数比。'
                 '这几个数字异常时，往往对应着某个具体的设计问题，'
                 '而不是「这个人测试写得不好」。'),
                ('TABLE', None, '四条可落地的规则',
                 '| 规则 | 检查方式 | 违反时的信号 |\n'
                 '| --- | --- | --- |\n'
                 '| 优先真实对象 | 评审时问「为什么不能用真的」 | 大量不必要的接口抽象 |\n'
                 '| 单测试类 mock ≤ 3 | 人工/脚本统计 @Mock | 类职责过重 |\n'
                 '| 不用 verify 验次数（除非业务要求） | 搜 times( | 测试绑实现 |\n'
                 '| 跨进程依赖才用 Stub | 看被 mock 的类是否在同仓库 | 内部耦合被固化 |\n'
                 '\n'
                 '第二条不是硬指标，是「触发一次思考」的阈值。'
                 '超过三个就该解释为什么，解释得通就继续，解释不通就拆。'),
                ('TIP', None, '把「为什么 mock 它」写进注释',
                 '`@Mock PaymentGateway payment;` 上面加一行注释：'
                 '「外部支付网关，测试环境不可用」。'
                 '半年后有人想清理测试，看到这行就知道不能删；'
                 '而没有注释的 mock，很容易被当成冗余代码顺手去掉，'
                 '然后测试开始真的发请求。'
                 '这个习惯的成本是一行字，收益是可维护性。'),
            ],
        },
    ],
})

COURSE = {
    'slug': 'test-doubles-basics',
    'name': '测试替身与 Mock',
    'source_url': 'https://site.mockito.org/',
    'license': '演示内容·基于公开文档重写的示例·仅供训练',
    'renames': [('替身', '替身的谱系')],
    'chapters': CHAPTERS,
}
