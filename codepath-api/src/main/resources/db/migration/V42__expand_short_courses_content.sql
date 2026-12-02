-- 「缓存 / 容器 / 协作 / HTTP」四门 2 节课的短课内容扩充。
-- 沿用 V34 / V36 / V40 / V41 的教程结构：概念 → 最小可运行示例 → 逐段解释 →
-- 速查表 → 进阶示例 → 常见错误 → 练习（每课 7 块）。
-- 说明：本脚本整体可重复执行（先按 slug 清空旧块，再重新写入）。
-- 注意：示例一律不写反斜杠（不写换行转义、不写 Windows 路径、不用 shell 续行符）。

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('redis-what-and-when', 'cache-aside-pattern',
         'image-and-container', 'compose-healthcheck',
         'git-commit-branch', 'ci-min-pipeline',
         'http-methods-status', 'rest-error-contract')
);

-- ============================================================
-- Redis 第 1 课：何时使用缓存
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'缓存的本质是「用一份可能过期的副本，换掉一次昂贵的计算或查询」。它解决的问题只有两类：读多写少导致的重复查询，以及需要极低延迟的计数和排行。它的代价也只有一个：一致性 —— 你从此要负责回答「这份副本什么时候该扔」。所以判断一个场景该不该加缓存，只需要问两个问题：读的次数是不是远多于写、数据短暂不一致是否能被业务接受。两个答案都是「是」，才值得加。'
FROM lesson WHERE slug = 'redis-what-and-when';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '先把一组缓存操作跑通',
'# 写入并带上过期时间：EX 后面是秒
redis-cli SET product:1001 ''{"name":"机械键盘","price":399}'' EX 300

# 剩余存活时间，-1 表示永不过期，-2 表示 key 不存在
redis-cli TTL product:1001

# 读回来
redis-cli GET product:1001

# 空值也要缓存，防止同一个不存在的 id 反复打到数据库
redis-cli SET product:9999 ''__NULL__'' EX 60

# 命中率统计：hits 高、misses 低才说明缓存真的在起作用
redis-cli INFO stats | grep -E ''keyspace_hits|keyspace_misses'''

FROM lesson WHERE slug = 'redis-what-and-when';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'TTL 是缓存最重要的一个参数，比缓存本身还重要：没有过期时间的缓存迟早会变成一份谁也说不清来历的脏数据。EX 用秒、PX 用毫秒，生产上更常用毫秒级来做精细控制。把「不存在」也缓存成 __NULL__ 是防穿透的标准手法，但它的过期时间必须短（几十秒），否则数据刚建出来也会被这个空值挡住。最后那个 INFO stats 里的两个计数器，是判断「这个缓存值不值得留」的唯一客观依据：命中率长期低于 50%，基本说明 key 的设计或过期时间有问题。'
FROM lesson WHERE slug = 'redis-what-and-when';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '哪些场景适合缓存',
'| 场景 | 适合缓存 | 理由 |
| --- | --- | --- |
| 商品详情、配置项、字典表 | 适合 | 读远多于写，短暂不一致可接受 |
| 登录态、短信验证码 | 适合 | 天然需要 TTL 自动过期 |
| 计数器、排行榜 | 适合 | Redis 原子自增，比数据库快几个数量级 |
| 会话级去重（幂等键） | 适合 | SETNX 一次判断，天然带过期 |
| 库存扣减的最终账 | 不适合 | 强一致要求，缓存只能当前置挡板 |
| 资金流水、对账明细 | 不适合 | 必须以数据库为准，缓存只能做展示层 |
| 复杂多表统计报表 | 谨慎 | 命中率低，失效判定困难 |
| 首页个性化推荐 | 看情况 | 旧结果可接受就用短 TTL，否则别缓存 |'
FROM lesson WHERE slug = 'redis-what-and-when';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '雪崩与击穿的两种防法',
'# 雪崩：大量 key 同一时刻过期，请求同时涌向数据库
# 办法是给 TTL 加随机抖动，让过期时间散开
redis-cli SET product:1001 ''{"name":"机械键盘"}'' EX 297

# 击穿：热点 key 刚过期，成千上万请求同时去重建
# 办法是用 SETNX 做互斥锁，只放一个请求去查库
redis-cli SET lock:product:1001 1 NX EX 10
# 返回 OK 说明拿到锁，可以去查库并重建缓存
redis-cli SET lock:product:1001 1 NX EX 10
# 返回 nil 说明别人正在重建，当前请求稍后重试或直接返回降级数据

# 释放锁时必须「判断是不是自己的锁再删」，用 Lua 保证原子
redis-cli EVAL "if redis.call(''get'', KEYS[1]) == ARGV[1] then return redis.call(''del'', KEYS[1]) else return 0 end" 1 lock:product:1001 token-abc'
FROM lesson WHERE slug = 'redis-what-and-when';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '缓存引入的四个新问题',
'① 缓存穿透：查一个根本不存在的 id，每次都绕过缓存打到库，办法是缓存空值或加布隆过滤器。② 缓存击穿：热点 key 过期瞬间的并发重建，办法是互斥锁或逻辑过期（value 里存过期时间，由业务判断是否异步刷新）。③ 缓存雪崩：大批 key 同时失效或 Redis 整体挂掉，办法是 TTL 加抖动、多级缓存、限流降级。④ 缓存与数据库不一致：只要不是「先写库再删缓存」并容忍极短窗口，就一定会有脏读；把 TTL 当作最后一道兜底，不要指望删除操作 100% 成功。'
FROM lesson WHERE slug = 'redis-what-and-when';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 redis-cli 建三个 key，分别设 10 秒、100 秒、不设过期，用 TTL 观察它们的返回值差异。② 写一段伪代码，把「查缓存 → 未命中查库 → 为空则缓存空值 → 非空则缓存并加随机 TTL」四步串起来。③ 用两个终端模拟击穿：一个持有 SETNX 锁，另一个不断尝试获取，观察返回 OK 与 nil 的时机。④ 说出你手上某个接口的读 QPS 和写 QPS，判断它是否值得加缓存，并给出 TTL 的取值理由。'
FROM lesson WHERE slug = 'redis-what-and-when';

-- ============================================================
-- Redis 第 2 课：Cache-Aside 模式
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Cache-Aside（旁路缓存）是最常用的缓存模式：业务代码自己管缓存，读的时候先看缓存、没有再查库并回填，写的时候先改库、再让缓存失效。它的好处是不依赖任何框架魔法，逻辑一目了然；代价是所有读写路径都得自己写对。这一课给一份可以直接抄的读路径和写路径，并把顺序问题讲透。'
FROM lesson WHERE slug = 'cache-aside-pattern';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'java', '读路径：查缓存、回填、防穿透',
'private static final String NULL_MARK = "__NULL__";

public Product get(long id) throws JsonProcessingException {
    String key = "product:" + id;

    String cached = redis.opsForValue().get(key);
    if (cached != null) {
        if (NULL_MARK.equals(cached)) {
            return null;
        }
        return objectMapper.readValue(cached, Product.class);
    }

    Product product = productRepository.findById(id).orElse(null);
    if (product == null) {
        redis.opsForValue().set(key, NULL_MARK, Duration.ofSeconds(60));
        return null;
    }

    int jitter = ThreadLocalRandom.current().nextInt(60);
    String json = objectMapper.writeValueAsString(product);
    redis.opsForValue().set(key, json, Duration.ofSeconds(300 + jitter));
    return product;
}'
FROM lesson WHERE slug = 'cache-aside-pattern';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'这段代码有四个关键点。第一，先读缓存再查库，未命中才回源，这是「旁路」的含义。第二，空值也写进缓存（60 秒），否则一个不存在的 id 每次都要打到库，这就是穿透防护。第三，正常值的 TTL 加了 0 到 60 秒的随机抖动，避免同一批商品在整点时集体过期造成雪崩。第四，序列化用 JSON 而不是 Java 原生序列化：JSON 跨语言、可读、加字段向后兼容，而原生序列化的类名和版本一变就会反序列化失败。注意这里没有加互斥锁 —— 普通商品详情能容忍短暂重复回源，只有真正的热点 key 才值得引入锁的复杂度。'
FROM lesson WHERE slug = 'cache-aside-pattern';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '三种缓存更新策略对比',
'| 策略 | 写操作怎么做 | 一致性 | 适用 |
| --- | --- | --- | --- |
| Cache-Aside 先写库再删缓存 | 写库成功后删除 key | 好，窗口极短 | 绝大多数业务，默认选它 |
| Cache-Aside 先删缓存再写库 | 先删 key 再写库 | 差，并发读会把旧值填回去 | 不推荐 |
| Write-Through 写穿 | 写库同时写缓存 | 好，但写变慢 | 写少读多、要求强一致 |
| Write-Behind 写回 | 只写缓存，异步刷库 | 差，宕机丢数据 | 计数器、埋点等可丢场景 |
| 延迟双删 | 写库后删一次，再延时删一次 | 较好，兜住主从延迟 | 读写分离、主从有延迟时 |'
FROM lesson WHERE slug = 'cache-aside-pattern';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'java', '写路径与延迟双删',
'@Transactional
public void update(Product product) {
    productRepository.save(product);

    String key = "product:" + product.getId();
    redis.delete(key);

    // 从库延迟场景：主库已更新，但从库还没同步，
    // 此时若有读请求回源到从库，会把旧值重新写进缓存。
    // 延时再删一次，把这个窗口也兜住。
    delayExecutor.schedule(() -> redis.delete(key), 500, TimeUnit.MILLISECONDS);
}

@Transactional
public void delete(long id) {
    productRepository.deleteById(id);
    redis.delete("product:" + id);
}'
FROM lesson WHERE slug = 'cache-aside-pattern';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '缓存一致性的五个实务结论',
'① 顺序必须是「先写库、再删缓存」，反过来一定会有并发读把旧值填回去。② 是「删除」而不是「更新缓存」：更新缓存要处理并发写的覆盖顺序，删除只需要一次操作，出错概率更低。③ 删除失败要有兜底：失败就记日志并投递到重试队列，同时靠 TTL 最终过期，不要静默吞掉异常。④ 不要在事务提交前删缓存：事务还没提交，别的读请求回源读到的仍是旧值，删了也没用；用 TransactionSynchronization 挂到提交之后。⑤ 缓存不是数据库：所有金额、库存、状态的判断都必须以库为准，缓存只负责加速读。'
FROM lesson WHERE slug = 'cache-aside-pattern';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把上面的读路径改成返回 Optional，避免调用方拿到 null。② 给写路径加上「事务提交后再删缓存」，用 TransactionSynchronizationManager 注册 afterCommit 回调。③ 人为让 redis.delete 抛异常，验证业务更新仍然成功、日志里能看到失败记录。④ 用两个线程并发跑「读未命中 + 写更新」，观察不加延迟双删时缓存里可能残留旧值的时间窗口，并说明为什么这个窗口很难完全消除。'
FROM lesson WHERE slug = 'cache-aside-pattern';

-- ============================================================
-- Docker 第 1 课：镜像与容器
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'镜像是一份只读的、分层的文件系统快照；容器是镜像加上一层可写层后的运行实例。理解「分层」这两个字，很多行为就顺了：为什么构建第二次很快（复用了缓存层）、为什么改一行代码就要重装依赖（那一层之后的全废了）、为什么容器删了数据就没了（可写层随容器一起销毁）。'
FROM lesson WHERE slug = 'image-and-container';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '跑起来、看进去、连上去',
'# 拉取基础镜像并查看本地镜像
docker pull eclipse-temurin:17-jre
docker images

# 后台运行，把容器 8080 映射到宿主机 8080
docker run -d --name demo -p 8080:8080 demo-api:0.1.0
docker ps
docker ps -a

# 看日志（-f 持续跟随，--tail 只看最后 N 行）
docker logs -f --tail 100 demo

# 进容器里看一眼（-it 交互式终端）
docker exec -it demo sh
docker exec demo java -version

# 分层信息：每一层对应 Dockerfile 里的一条指令
docker history demo-api:0.1.0
docker image inspect demo-api:0.1.0 --format ''{{.Size}}''

# 停止与清理
docker stop demo
docker rm demo'
FROM lesson WHERE slug = 'image-and-container';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'run 后面的参数顺序就是它的语义：-d 后台、--name 起名、-p 宿主机端口:容器端口、最后才是镜像名。注意 docker ps 只列运行中的，-a 才看得到已退出的容器 —— 排查「启动就退出」时第一步永远是 docker ps -a 加 docker logs，而不是猜配置。exec 进去的 sh 是容器内的 shell，很多精简镜像（比如 alpine 基础）没有 bash，只有 sh。docker history 会按层列出每条指令占了多少空间，能直接看出「哪一行把镜像撑大了」，这是优化体积的入口。'
FROM lesson WHERE slug = 'image-and-container';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常用命令速查',
'| 需求 | 命令 | 备注 |
| --- | --- | --- |
| 构建镜像 | docker build -t app:1.0 . | 末尾的点是构建上下文 |
| 运行容器 | docker run -d -p 8080:8080 app:1.0 | -d 后台 |
| 查看运行中 | docker ps | -a 含已退出 |
| 查看日志 | docker logs -f --tail 100 容器名 | 排查第一步 |
| 进入容器 | docker exec -it 容器名 sh | 精简镜像没有 bash |
| 拷贝文件 | docker cp 容器名:/app/log.txt . | 双向都可 |
| 查看分层 | docker history 镜像名 | 找体积大的层 |
| 查看资源 | docker stats | 实时 CPU / 内存 |
| 清理悬空镜像 | docker image prune | 加 -a 会删所有未使用镜像 |
| 清理全部停止容器 | docker container prune | 慎用，先确认没有要留的 |'
FROM lesson WHERE slug = 'image-and-container';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'dockerfile', '多阶段构建：把编译环境留在构建阶段',
'# 第一阶段：编译，产物留在这一层，不进最终镜像
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /src

# 先只拷 pom，依赖变才重新下载，改代码不会让这层缓存失效
COPY pom.xml .
RUN mvn -q -B dependency:go-offline

COPY src ./src
RUN mvn -q -B -DskipTests package

# 第二阶段：只带 JRE 和 jar，镜像从 600MB 降到 180MB 左右
FROM eclipse-temurin:17-jre
WORKDIR /app

# 用非 root 用户运行，缩小被攻破后的影响面
RUN useradd -r -u 1001 appuser
COPY --from=build /src/target/app.jar app.jar
USER appuser

EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]'
FROM lesson WHERE slug = 'image-and-container';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, 'Dockerfile 的五个常见错误',
'① 把 COPY . . 放在装依赖之前：改一行代码就让依赖层缓存失效，每次构建都重下几十个包，正确顺序是先拷依赖描述文件、装依赖、再拷源码。② 用 latest 标签：今天能跑明天可能就跑不起来，基础镜像和生产镜像都必须锁具体版本。③ 用 root 运行：容器内 root 一旦逃逸影响很大，加 USER 指令切到普通用户。④ 把密钥写进 ENV 或 COPY 进镜像：镜像层是不可变的，删掉也还在历史里，密钥一律用运行时环境变量或 secret 挂载。⑤ ENTRYPOINT 用 shell 形式（不带方括号）：那样 PID 1 是 sh 而不是 java，SIGTERM 传不到 JVM，docker stop 会等到超时才被强杀。'
FROM lesson WHERE slug = 'image-and-container';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用上面的 Dockerfile 构建两次，第二次改一行 Java 代码再构建，观察哪几层命中缓存、总耗时差多少。② 用 docker history 找出镜像里最大的三层，说明分别是什么。③ 用 docker run 时故意映射一个已占用的端口，看报错信息，并说出怎么定位是哪个进程占的。④ 把 ENTRYPOINT 改成 shell 形式，用 docker stop 观察停止耗时变化，解释原因。'
FROM lesson WHERE slug = 'image-and-container';

-- ============================================================
-- Docker 第 2 课：Compose 与健康检查
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'一条 docker run 能跑一个容器，但一个服务通常要 API、数据库、缓存三个容器。Compose 用一份 YAML 把「有哪些服务、怎么连、谁先起」写清楚，一条 docker compose up -d 就能拉起整套环境。而健康检查解决的是另一个更隐蔽的问题：容器「启动了」不等于「能用了」，depends_on 默认只看容器状态，不看应用是否就绪。'
FROM lesson WHERE slug = 'compose-healthcheck';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'yaml', '一份能直接用的 compose 文件',
'services:
  api:
    build: .
    image: demo-api:0.1.0
    ports:
      - "8080:8080"
    environment:
      SPRING_PROFILES_ACTIVE: prod
      DB_URL: jdbc:mysql://db:3306/demo
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080/actuator/health"]
      interval: 10s
      timeout: 3s
      retries: 5
      start_period: 40s
    depends_on:
      db:
        condition: service_healthy
      cache:
        condition: service_started
    restart: unless-stopped

  db:
    image: mysql:8.0
    environment:
      MYSQL_ROOT_PASSWORD: change-me
      MYSQL_DATABASE: demo
    volumes:
      - dbdata:/var/lib/mysql
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 5s
      timeout: 3s
      retries: 10

  cache:
    image: redis:7-alpine
    command: ["redis-server", "--appendonly", "yes"]
    volumes:
      - cachedata:/data

volumes:
  dbdata:
  cachedata:'
FROM lesson WHERE slug = 'compose-healthcheck';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'healthcheck 的五个参数各有分工：test 是探测命令，interval 是间隔，timeout 是单次超时，retries 是连续失败几次判为不健康，start_period 是启动宽限期 —— 这段时间内的失败不计数，专门给 JVM 这种启动慢的应用留出时间，不设它会导致「应用还在启动就被判定不健康」。depends_on 加 condition: service_healthy 才是真正等依赖可用；只写 depends_on 列表的旧写法仅保证启动顺序，不等就绪，API 照样会因为连不上数据库而崩。注意 DB_URL 里用的是服务名 db 而不是 localhost：同一条自定义网络下，服务名就是 DNS 名称。'
FROM lesson WHERE slug = 'compose-healthcheck';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Compose 常用字段速查',
'| 字段 | 作用 | 备注 |
| --- | --- | --- |
| build | 从 Dockerfile 构建 | 与 image 同写则构建后打上该 tag |
| image | 使用的镜像 | 生产环境锁具体版本 |
| ports | 端口映射 | 宿主机:容器 |
| environment | 环境变量 | 密钥别写在这里，用 env_file |
| env_file | 从文件读环境变量 | 配合 .gitignore |
| volumes | 数据卷或目录挂载 | 数据库必须挂，否则删容器丢数据 |
| healthcheck | 健康探测 | 生产必配 |
| depends_on | 启动依赖 | 要配合 condition 才等就绪 |
| restart | 重启策略 | unless-stopped 最常用 |
| networks | 自定义网络 | 同网络内用服务名互访 |
| deploy.resources | 资源限制 | 限制内存防止拖垮宿主机 |'
FROM lesson WHERE slug = 'compose-healthcheck';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '启停、排障与资源限制',
'# 拉起全部服务（-d 后台）
docker compose up -d
docker compose ps

# 看某个服务的日志
docker compose logs -f --tail 100 api

# 健康状态：STATUS 列会显示 (healthy) 或 (unhealthy)
docker inspect --format ''{{.State.Health.Status}}'' demo-api-1

# 改了代码后只重建 api 这一个服务
docker compose up -d --build api

# 停掉但保留数据卷；加 -v 才会删卷（谨慎）
docker compose down
docker compose down -v

# 在服务里执行命令
docker compose exec api sh

# 给容器加内存上限，防止 OOM 拖垮宿主机
# 写在 compose 里：deploy.resources.limits.memory: 512M'
FROM lesson WHERE slug = 'compose-healthcheck';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, 'Compose 排障的五个习惯',
'① 服务起不来先看 docker compose logs 服务名，不要先改配置：90% 的问题是端口占用、环境变量缺失或依赖连不上。② 用 service_healthy 而不是裸 depends_on，否则 API 会在数据库还没接受连接时就启动失败。③ 数据库一定挂 volume，compose down 不删卷但容器重建会丢未挂载的数据。④ 健康检查命令要在容器内真实存在：精简镜像里常常没有 curl，探测命令直接返回 127，永远 unhealthy。⑤ 生产不要用 compose 做编排：它没有调度、没有滚动升级、没有多机容错，跨主机就该上 Kubernetes 或云托管容器服务。'
FROM lesson WHERE slug = 'compose-healthcheck';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用上面的 compose 文件拉起 api、db、cache 三个服务，用 docker compose ps 确认 STATUS 列出现 healthy。② 故意把 healthcheck 的 test 改成一个不存在的命令，观察状态变化和 retries 生效过程。③ 把 depends_on 的 condition 去掉，重启全部服务，从日志里找出 API 启动失败的证据。④ 执行 docker compose down（不带 -v）后再 up，验证数据库里的数据还在，解释为什么。'
FROM lesson WHERE slug = 'compose-healthcheck';

-- ============================================================
-- Git 第 1 课：提交信息与分支
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'提交信息不是写给自己看的。半年后排查「这行为什么改成这样」的人是别人，也可能是不记得当时想法的你。一条好的提交信息应该让人不看代码就知道「改了什么范围、为什么改」。配合短生命周期分支，历史才会保持可读 —— 而这直接决定了 code review 和回滚的成本。'
FROM lesson WHERE slug = 'git-commit-branch';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '一次规范的提交过程',
'# 从最新主干拉一个短分支，名字带类型和意图
git switch main
git pull --ff-only
git switch -c fix/cache-null-value

# 分开暂存，避免把无关改动混进同一个提交
git status
git add src/main/java/com/example/cache/ProductCache.java
git add -p src/main/java/com/example/cache/CacheConfig.java

# 提交：类型(范围): 做了什么，正文写为什么
git commit -m "fix(cache): 空值未缓存导致同一 id 反复穿透" -m "复现：连续请求不存在的商品 id，每次都打到数据库。根因是未命中回源后只在结果非空时才写缓存。现在空结果也写入 60 秒的哨兵值。"

# 推到远端并发起 PR
git push -u origin fix/cache-null-value

# 看历史是否线性、分支是否已合并
git log --oneline --graph --decorate -10'
FROM lesson WHERE slug = 'git-commit-branch';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'第一条 -m 是标题（50 字符内、祈使句、不带句号），第二条 -m 是正文，两者之间 git 会自动空一行。标题里 fix(cache) 的括号是「范围」，指这次改动影响的模块，方便按模块过滤提交历史。git add -p 是分段暂存：同一文件里既有重构又有修 bug 时，用它可以只把修 bug 那几块放进这个提交，剩下的留给下一个提交。分支名 fix/cache-null-value 用斜杠分层，类型前缀和提交类型对齐，这样 git branch 列表按名字排序就自然按类型分组。'
FROM lesson WHERE slug = 'git-commit-branch';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '提交类型与分支命名',
'| 类型 | 用途 | 示例 |
| --- | --- | --- |
| feat | 新增功能 | feat(order): 支持按时间区间导出 |
| fix | 修复缺陷 | fix(cache): 空值未缓存导致穿透 |
| refactor | 重构，不改外部行为 | refactor(auth): 抽出 Token 解析器 |
| perf | 性能优化 | perf(query): 深分页改游标 |
| test | 只改测试 | test(order): 补充边界用例 |
| docs | 只改文档 | docs(readme): 补充启动步骤 |
| chore | 构建、依赖、配置 | chore(deps): 升级 Spring Boot 3.3.5 |
| 分支前缀 | 与类型一致 | feat/、fix/、refactor/、chore/ |'
FROM lesson WHERE slug = 'git-commit-branch';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '保持线性历史与安全回退',
'# 合并前先把主干的最新提交接上来，避免 merge 提交污染历史
git fetch origin
git rebase origin/main

# rebase 冲突解决后继续
git add 冲突文件
git rebase --continue
# 想放弃就回到 rebase 之前
git rebase --abort

# 已推送的分支被 rebase 过，需要强推（用 --force-with-lease 更安全）
git push --force-with-lease

# 想看某个提交到底改了什么
git show 提交哈希 --stat
git show 提交哈希 -- src/main/java

# 撤销最近一次提交但保留改动
git reset --soft HEAD~1'
FROM lesson WHERE slug = 'git-commit-branch';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '提交习惯上的五个坑',
'① 一次提交混多个主题：review 时无法判断哪部分该看、回滚时只能整块回退，一个提交只做一件事。② 提交「wip」「fix」「update」这类无信息标题：等于没写，用「动词 + 范围 + 结果」代替。③ 在 main 上直接开发：主干随时要能发布，所有改动走分支加 PR。④ 对已推送的公共分支 rebase：会改写别人的历史，只能对自己独占的分支做。⑤ 用 git push -f 而不是 --force-with-lease：前者会覆盖别人刚推上去的提交，后者在远端有新提交时会拒绝。'
FROM lesson WHERE slug = 'git-commit-branch';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 在一个文件里同时做「重命名变量」和「修一个判断条件」两件事，用 git add -p 拆成两个提交，检查 git log -p 是否清晰。② 写一条带标题和正文的提交信息，正文回答「为什么改」而不是「改了什么」。③ 造一次 rebase 冲突并解决，再用 git rebase --abort 回退一次，体会两者的差别。④ 用 git reset --soft 撤销一个提交后重新整理提交信息，说明 --soft 与 --mixed、--hard 的区别。'
FROM lesson WHERE slug = 'git-commit-branch';

-- ============================================================
-- Git 第 2 课：最小 CI：构建与测试
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'持续集成的最小形态只有三步：拉代码、装依赖、跑构建和测试。它的价值不在「自动化」本身，而在于把「能不能合」的判定从人变成机器，并且让这个判定在每次推送后几分钟内给出。一个合格的流水线应该满足：本地一条命令能复现、失败能直接看到是哪个测试挂了、耗时控制在十分钟以内。'
FROM lesson WHERE slug = 'ci-min-pipeline';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'yaml', '一份最小可用的流水线',
'name: ci

on:
  push:
    branches: [main]
  pull_request:

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: 安装 JDK
        uses: actions/setup-java@v4
        with:
          java-version: "17"
          distribution: temurin
          cache: maven

      - name: 构建并跑测试
        run: mvn -B -ntp verify

      - name: 上传测试报告
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: test-report
          path: target/surefire-reports'
FROM lesson WHERE slug = 'ci-min-pipeline';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'几个关键决定。on 同时监听 push 到 main 和所有 pull_request，前者保证主干始终可发布，后者让 PR 在合并前就被拦住。concurrency 加 cancel-in-progress 会在同一分支有新推送时取消旧任务，避免排队浪费。cache: maven 让依赖走缓存，这一步通常能把耗时从五六分钟压到一两分钟。mvn -B 是批处理模式（输出不带颜色和进度条，日志更干净），-ntp 关掉下载进度。verify 比 test 更完整：它包含 test 阶段，还会跑集成测试和打包校验。if: always() 保证即使测试失败也上传报告，否则最需要看报告的时候反而拿不到。'
FROM lesson WHERE slug = 'ci-min-pipeline';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '流水线阶段与耗时预算',
'| 阶段 | 做什么 | 典型耗时 | 失败后怎么办 |
| --- | --- | --- | --- |
| 检出 | checkout 代码 | 5 到 20 秒 | 检查权限与分支保护 |
| 准备环境 | 装 JDK / Node，恢复缓存 | 10 到 60 秒 | 固定版本，别用 latest |
| 编译 | compile | 30 到 90 秒 | 先本地跑一遍同样命令 |
| 测试 | test / verify | 1 到 5 分钟 | 看 surefire 报告定位具体用例 |
| 静态检查 | 格式、lint、依赖漏洞扫描 | 20 到 60 秒 | 与编译并行以省时间 |
| 打包 | package 出产物 | 30 到 60 秒 | 检查资源文件是否漏提交 |
| 归档 | 上传 artifact / 镜像 | 20 到 60 秒 | 检查路径与权限 |'
FROM lesson WHERE slug = 'ci-min-pipeline';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '本地复现流水线：一条命令对齐',
'# 流水线里跑什么，本地就跑什么（顺序和参数保持一致）
mvn -B -ntp verify

# 只跑某一个测试类，加快定位
mvn -B -ntp -Dtest=ProductCacheTest test

# 只跑失败的用例（配合 surefire 的 rerun 配置）
mvn -B -ntp -Dsurefire.rerunFailingTestsCount=2 test

# 看看测试报告在哪
ls target/surefire-reports

# 打包但跳过测试：只允许本地临时用，绝不要写进流水线
mvn -B -ntp -DskipTests package

# 检查依赖是否有已知漏洞（需先装好插件）
mvn -B -ntp org.owasp:dependency-check-maven:check'
FROM lesson WHERE slug = 'ci-min-pipeline';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '让流水线真正有用的五个要点',
'① 本地一条命令必须能复现流水线：命令、参数、JDK 版本全部对齐，否则「本地能过线上挂」会反复发生。② 测试必须是确定性的：依赖当前时间、随机数、网络、执行顺序的用例会让流水线随机变红，最终所有人都不再相信它。③ 不要在流水线里跳过测试：一旦允许 -DskipTests，第一次跳过就会变成永远跳过。④ 把慢测试分层：单元测试每次跑，集成测试和端到端测试放到合并后或夜间跑，保证 PR 反馈在三到五分钟内。⑤ 失败信息要能定位：保留测试报告和日志作为 artifact，别只留一句「process completed with exit code 1」。'
FROM lesson WHERE slug = 'ci-min-pipeline';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 在本地新建一个仓库，提交这份 workflow 文件，观察 PR 上是否出现检查项。② 故意让一个测试失败，确认 PR 被拦住，并从 artifact 里找到失败用例的名字和堆栈。③ 给流水线加一个在编译前并行跑的静态检查任务，比较加之前和加之后的耗时。④ 把 concurrency 那两行删掉，连续推两次提交，观察两次任务是否都在跑，说明它解决了什么问题。'
FROM lesson WHERE slug = 'ci-min-pipeline';

-- ============================================================
-- HTTP 第 1 课：方法与状态码
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'HTTP 方法的核心不是「用哪个动词」，而是「这个操作重复执行会不会改变结果」，也就是幂等性。GET、PUT、DELETE 是幂等的：调一次和调十次，服务端状态一样。POST 不是：每调一次就多一条资源。理解了这一点，才能解释为什么网关可以重试 GET 却不能重试 POST，为什么前端刷新页面不会重复下单。'
FROM lesson WHERE slug = 'http-methods-status';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '四种方法各来一次',
'# GET：查询，幂等，可被缓存和重试
curl -i http://localhost:8080/api/v1/courses/mysql-index-tuning

# POST：创建，非幂等，重试会产生多条资源
curl -i -X POST http://localhost:8080/api/v1/orders -H ''Content-Type: application/json'' -d ''{"sku":"A001","qty":1}''

# PUT：整体替换，幂等，重复调用结果一致
curl -i -X PUT http://localhost:8080/api/v1/orders/1001 -H ''Content-Type: application/json'' -d ''{"sku":"A001","qty":2}''

# DELETE：删除，幂等，重复调用后资源仍是不存在
curl -i -X DELETE http://localhost:8080/api/v1/orders/1001'
FROM lesson WHERE slug = 'http-methods-status';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'curl -i 会同时打印响应头和响应体，看状态码和 Location 只能靠它。注意 POST 和 PUT 的区别不在「有没有 id」，而在语义：PUT 是「把 /orders/1001 这个位置上的资源替换成我给的这份」，所以它要求客户端指定 id 并且幂等；POST 是「在 /orders 这个集合里新建一个」，id 由服务端生成。如果业务上的更新是「只改数量、其它字段不动」，语义上更接近 PATCH 而不是 PUT，用 PUT 就得把完整对象传上来，否则未传字段会被置空。'
FROM lesson WHERE slug = 'http-methods-status';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '方法与状态码速查',
'| 方法 | 语义 | 幂等 | 安全 | 成功状态码 |
| --- | --- | --- | --- | --- |
| GET | 查询资源 | 是 | 是 | 200 |
| POST | 创建资源 / 触发动作 | 否 | 否 | 201（带 Location） |
| PUT | 整体替换 | 是 | 否 | 200 或 204 |
| PATCH | 局部更新 | 通常否 | 否 | 200 或 204 |
| DELETE | 删除资源 | 是 | 否 | 204 或 200 |
| HEAD | 只取响应头 | 是 | 是 | 200 |
| 状态码 | 含义 | 什么时候用 | 注意 |
| 200 / 201 / 204 | 成功 / 已创建 / 无内容 | 查询、创建、删除 | 204 不能带响应体 |
| 301 / 304 | 永久重定向 / 未修改 | 迁移、协商缓存 | 304 也要带 ETag |
| 400 / 422 | 请求格式错 / 语义校验失败 | 参数解析失败、业务规则不过 | 团队内要固定用哪一个 |
| 401 / 403 | 未认证 / 无权限 | 没登录、登录了但没权限 | 别混用 |
| 404 / 409 | 不存在 / 冲突 | 资源不存在、唯一键重复 | 409 常用于并发冲突 |
| 429 / 500 | 限流 / 服务端错误 | 触发配额、未捕获异常 | 500 不要暴露堆栈 |'
FROM lesson WHERE slug = 'http-methods-status';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'java', '在 Controller 里把状态码用对',
'@PostMapping
public ResponseEntity<OrderDto> create(@RequestBody @Valid CreateOrderReq req) {
    OrderDto dto = orderService.create(req);
    URI location = URI.create("/api/v1/orders/" + dto.id());
    return ResponseEntity.created(location).body(dto);
}

@PutMapping("/{id}")
public ResponseEntity<OrderDto> replace(@PathVariable long id,
                                        @RequestBody @Valid ReplaceOrderReq req) {
    return ResponseEntity.ok(orderService.replace(id, req));
}

@DeleteMapping("/{id}")
public ResponseEntity<Void> delete(@PathVariable long id) {
    orderService.delete(id);
    return ResponseEntity.noContent().build();
}

@PatchMapping("/{id}/status")
public ResponseEntity<Void> changeStatus(@PathVariable long id,
                                         @RequestBody ChangeStatusReq req) {
    orderService.changeStatus(id, req.status());
    return ResponseEntity.noContent().build();
}'
FROM lesson WHERE slug = 'http-methods-status';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, 'REST 语义上的五个常见错误',
'① 所有操作都用 POST：POST /getOrder、POST /deleteOrder 这种写法放弃了 HTTP 的全部语义，缓存、重试、网关策略都用不上。② 用 GET 做写操作：浏览器预取、爬虫、代理重试都会重复执行，后果不可控。③ 创建成功返回 200 而不是 201：客户端无法从状态码判断是否真的新建了资源，也拿不到 Location。④ 出什么错都返回 200 加 body 里的 code：监控和网关看不到错误率，告警全部失效。⑤ 401 和 403 混用：401 表示「你是谁我不知道」，403 表示「我知道你是谁但你不能做」，混用会让前端无法决定是跳登录页还是提示无权限。'
FROM lesson WHERE slug = 'http-methods-status';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 curl 对同一个订单连续发两次 PUT 和两次 POST，对比数据库里的记录数，验证幂等性的差异。② 把 POST 创建成功的返回值改成 201 并带 Location，用 curl -i 确认响应头正确。③ 为一个「修改订单备注」的接口选择 PATCH 或 PUT，写出理由和请求体。④ 列出你手上三个接口的状态码设计，检查是否存在「全部返回 200」的问题。'
FROM lesson WHERE slug = 'http-methods-status';

-- ============================================================
-- HTTP 第 2 课：错误契约与幂等
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'错误契约指的是：所有接口出错时，响应体的结构完全一致。这听起来是小事，但它是前端能否写出统一错误处理、监控能否自动归类、排障能否凭 traceId 定位的前提。一个没有错误契约的接口，前端要为每个接口写一套 if 判断，运维只能靠人肉读日志。'
FROM lesson WHERE slug = 'rest-error-contract';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'json', '一份统一错误体',
'{
  "code": "ORDER_NOT_FOUND",
  "message": "订单不存在",
  "traceId": "a1b2c3d4e5f6",
  "details": [
    { "field": "id", "reason": "no order with id 1001" }
  ],
  "timestamp": "2026-11-30T23:40:00+08:00"
}'
FROM lesson WHERE slug = 'rest-error-contract';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'五个字段各有职责。code 是机器读的稳定枚举，前端靠它分支处理，一旦发布就不能随便改。message 是给人看的，可以直接展示，也可以只写进日志。traceId 把这次响应和日志串起来：用户报错时报出这个串，你就能在日志系统里定位到那一次请求的完整链路。details 只在参数校验失败时出现，逐字段给出原因，前端可以精确标红。timestamp 用于排查「是不是刚才那次」。注意 code 不要用数字和中文：数字含义不自明，中文在多语言场景下没法复用。'
FROM lesson WHERE slug = 'rest-error-contract';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '错误码设计约定',
'| 字段 | 类型 | 是否必填 | 约定 |
| --- | --- | --- | --- |
| code | 字符串枚举 | 必填 | 大写下划线，如 ORDER_NOT_FOUND |
| message | 字符串 | 必填 | 面向用户，不含堆栈和 SQL |
| traceId | 字符串 | 必填 | 与日志中的 traceId 一致 |
| details | 数组 | 校验失败时必填 | 每项含 field 与 reason |
| timestamp | ISO 8601 | 必填 | 带时区偏移 |
| HTTP 状态码 | 数字 | 必填 | 与 code 语义一致，不要一律 200 |
| 错误码前缀 | 命名空间 | 建议 | 按模块分，如 ORDER_、AUTH_、CACHE_ |'
FROM lesson WHERE slug = 'rest-error-contract';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '用幂等键让 POST 可以安全重试',
'# 客户端为一次业务动作生成唯一键，重试时复用同一个键
curl -i -X POST http://localhost:8080/api/v1/payments -H "Content-Type: application/json" -H "Idempotency-Key: 7f3c1d2e-9a4b" -d ''{"orderId":1001,"amount":399.00}''

# 第一次：201 Created，真正创建了支付单
# 同一个 key 再发一次：返回 200 或 409，内容是首次的结果，不会重复扣款
# 服务端实现：SETNX idem:7f3c1d2e-9a4b 占用，成功才执行业务，完成后把结果存进这个 key

# 响应头里最好回显这个键，便于对账
# Idempotency-Key: 7f3c1d2e-9a4b'
FROM lesson WHERE slug = 'rest-error-contract';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '错误处理上的五个坑',
'① 把异常堆栈直接返回给前端：泄露表名、SQL、内部路径，是常见的安全问题。② code 用递增数字：含义靠猜、无法自解释，改一次要对齐所有调用方。③ 参数校验失败返回 500：校验失败是客户端问题，应该是 400 或 422，返回 500 会把监控告警打爆。④ 幂等键只在客户端生成却不在服务端校验：等于没有，重试照样重复扣款。⑤ 错误日志只记 message 不记上下文：至少要有 traceId、用户标识、请求路径和关键参数，否则线上问题无法复现。'
FROM lesson WHERE slug = 'rest-error-contract';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 为你的项目写一个全局异常处理器，把参数校验失败、资源不存在、未知异常三类都映射成统一的错误体。② 给错误体加上 traceId，并在日志里输出同一个值，验证能靠它串起一次请求。③ 给一个创建类接口加上 Idempotency-Key 支持，用同 key 连发两次验证只产生一条数据。④ 检查现有接口是否存在「一律返回 200」的问题，列出需要改成 4xx 的清单。'
FROM lesson WHERE slug = 'rest-error-contract';

-- 内容版本号同步（方便在课程页区分「已扩充」的课时）
UPDATE lesson
SET content_version = '0.2.0'
WHERE slug IN ('redis-what-and-when', 'cache-aside-pattern',
               'image-and-container', 'compose-healthcheck',
               'git-commit-branch', 'ci-min-pipeline',
               'http-methods-status', 'rest-error-contract');
