-- ============================================================
-- V46：修正表格块里的两处结构性错误
--
-- 1) 一个 TABLE 块里塞了「两张表」：前端 simpleTable() 把首行当表头、
--    其余行当数据行，第二张表的表头会变成一个普通单元格，列数还对不上。
-- 2) 单元格里出现半角竖线：解析时被当成列分隔符，整行错列。
--
-- 处理方式：把涉及的四节课按 slug 清空后整节重写，块内容取自修复后的
-- 线上文本，保证幂等（可重复执行）。
-- ============================================================

-- ------------------------------------------------------------
-- http-rest-basics / http-methods-status（8 块）
-- ------------------------------------------------------------
DELETE FROM content_block
WHERE lesson_id = (SELECT id FROM lesson WHERE slug = 'http-methods-status');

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
SELECT id, 'TABLE', 4, NULL, 'HTTP 方法速查',
'| 方法 | 语义 | 幂等 | 安全 | 成功状态码 |
| --- | --- | --- | --- | --- |
| GET | 查询资源 | 是 | 是 | 200 |
| POST | 创建资源 / 触发动作 | 否 | 否 | 201（带 Location） |
| PUT | 整体替换 | 是 | 否 | 200 或 204 |
| PATCH | 局部更新 | 通常否 | 否 | 200 或 204 |
| DELETE | 删除资源 | 是 | 否 | 204 或 200 |
| HEAD | 只取响应头 | 是 | 是 | 200 |'
FROM lesson WHERE slug = 'http-methods-status';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '常见状态码',
'| 状态码 | 含义 | 什么时候用 | 注意 |
| 200 / 201 / 204 | 成功 / 已创建 / 无内容 | 查询、创建、删除 | 204 不能带响应体 |
| 301 / 304 | 永久重定向 / 未修改 | 迁移、协商缓存 | 304 也要带 ETag |
| 400 / 422 | 请求格式错 / 语义校验失败 | 参数解析失败、业务规则不过 | 团队内要固定用哪一个 |
| 401 / 403 | 未认证 / 无权限 | 没登录、登录了但没权限 | 别混用 |
| 404 / 409 | 不存在 / 冲突 | 资源不存在、唯一键重复 | 409 常用于并发冲突 |
| 429 / 500 | 限流 / 服务端错误 | 触发配额、未捕获异常 | 500 不要暴露堆栈 |'
FROM lesson WHERE slug = 'http-methods-status';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'java', '在 Controller 里把状态码用对',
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
SELECT id, 'TIP', 7, NULL, 'REST 语义上的五个常见错误',
'① 所有操作都用 POST：POST /getOrder、POST /deleteOrder 这种写法放弃了 HTTP 的全部语义，缓存、重试、网关策略都用不上。② 用 GET 做写操作：浏览器预取、爬虫、代理重试都会重复执行，后果不可控。③ 创建成功返回 200 而不是 201：客户端无法从状态码判断是否真的新建了资源，也拿不到 Location。④ 出什么错都返回 200 加 body 里的 code：监控和网关看不到错误率，告警全部失效。⑤ 401 和 403 混用：401 表示「你是谁我不知道」，403 表示「我知道你是谁但你不能做」，混用会让前端无法决定是跳登录页还是提示无权限。'
FROM lesson WHERE slug = 'http-methods-status';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 用 curl 对同一个订单连续发两次 PUT 和两次 POST，对比数据库里的记录数，验证幂等性的差异。② 把 POST 创建成功的返回值改成 201 并带 Location，用 curl -i 确认响应头正确。③ 为一个「修改订单备注」的接口选择 PATCH 或 PUT，写出理由和请求体。④ 列出你手上三个接口的状态码设计，检查是否存在「全部返回 200」的问题。'
FROM lesson WHERE slug = 'http-methods-status';

UPDATE lesson SET content_version = '0.2.1'
WHERE slug = 'http-methods-status';

-- ------------------------------------------------------------
-- linux-command-line / linux-process（8 块）
-- ------------------------------------------------------------
DELETE FROM content_block
WHERE lesson_id = (SELECT id FROM lesson WHERE slug = 'linux-process');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'进程是运行中的程序实例，用 PID 标识，有父子关系。服务起不来、机器变慢、内存被打满，最后都会落到「哪个进程在干什么」这个问题上。ps 是拍快照，top 是实时监控，kill 是发信号 —— 注意 kill 的本意是「给进程发一个信号」，-9 只是其中最强硬的一种。'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '看进程的四种视角',
'# 1. 一次性快照，按 CPU 排序取前 10
ps aux --sort=-%cpu | head -11

# 2. 进程树，看清父子关系
ps -ef --forest | head -30

# 3. 实时监控：按 P 排 CPU、M 排内存、q 退出
top -b -n 1 | head -20        # 批处理模式，适合脚本采样

# 4. 按名字找 PID
pgrep -af java                # -a 显示完整命令行
pidof nginx

# 某个端口被谁占着（详见网络那一课）
ss -lntp | grep 8080

# 看某个进程打开了哪些文件
lsof -p 12345 | head -20'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'读 top 要抓三个数：load average 是「过去 1、5、15 分钟处于可运行和不可中断状态的进程数」，超过 CPU 核数就说明在排队，但 I/O 阻塞也会推高它，所以 load 高不等于 CPU 忙。%CPU 是单核百分比，多线程进程可以超过 100。内存看 RSS（真实占用的物理内存）而不是 VSZ（虚拟地址空间，通常大得离谱）。进程状态码里，R 是运行、S 是可中断睡眠、D 是不可中断的 I/O 等待（kill 不掉）、Z 是僵尸。'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '信号速查',
'| 信号 | 编号 | 含义 | 用途 |
| --- | --- | --- | --- |
| SIGHUP | 1 | 挂起 | 传统上让守护进程重载配置 |
| SIGINT | 2 | 中断 | Ctrl+C |
| SIGKILL | 9 | 强制杀死 | 不能捕获，进程无机会清理 |
| SIGTERM | 15 | 请求终止 | 默认信号，应优先用 |
| SIGSTOP | 19 | 暂停 | 不能捕获，用 SIGCONT 恢复 |'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '进程状态速查',
'| 状态 | 含义 | 说明 |
| --- | --- | --- |
| R | 运行中 | 正在用 CPU |
| S | 可中断睡眠 | 等事件，最常见 |
| D | 不可中断 | 等 I/O，kill 无效 |
| Z | 僵尸 | 已退出但父进程没回收 |
| T | 已停止 | 被 SIGSTOP 或调试器暂停 |'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'bash', '定位占用最高的进程并安全终止',
'# 1. 找到吃 CPU 最多的进程
ps aux --sort=-%cpu | head -5

# 2. 看它到底是什么、启动参数是什么
ps -p 12345 -o pid,ppid,user,etime,cmd

# 3. 先发 TERM，给进程清理资源的机会（关连接、刷盘、写日志）
kill -TERM 12345

# 4. 等 5 秒确认是否退出
sleep 5 && ps -p 12345

# 5. 还在才用 KILL 强制结束
kill -9 12345

# 批量处理：按名字杀，先确认再执行
pgrep -af "node server.js"
pkill -TERM -f "node server.js"

# 僵尸进程：kill 不掉，要找父进程
ps -eo pid,ppid,stat,cmd | awk ''$3 ~ /Z/ {print}'''
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '进程管理的四个误区',
'① 上来就 kill -9：进程没机会写完日志、没机会回滚事务、没机会释放锁，等于拔电源，先 TERM 再 KILL。② 想 kill 僵尸进程：僵尸已经死了，信号发不进去，只能让父进程 wait 回收，或者重启父进程。③ 用 load 判断 CPU 忙不忙：load 高也可能是大量进程卡在 D 状态等磁盘，此时 top 里 CPU 空闲但系统极慢。④ 用 pkill -f 匹配过宽的字符串：可能连带杀掉自己的 shell 或其他服务，先 pgrep -af 看清楚再动手。'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 用 ps aux --sort=-%cpu 找出当前最耗 CPU 的进程，说出它的 PID、父进程和启动时长。② 启动一个 sleep 300，分别用 SIGTERM 和 SIGKILL 结束，观察有什么区别。③ 制造一个僵尸进程（父进程不 wait），用 ps 确认状态是 Z，再说明为什么 kill 不掉它。'
FROM lesson WHERE slug = 'linux-process';

UPDATE lesson SET content_version = '0.2.1'
WHERE slug = 'linux-process';

-- ------------------------------------------------------------
-- python-basics / py-comprehension（8 块）
-- ------------------------------------------------------------
DELETE FROM content_block
WHERE lesson_id = (SELECT id FROM lesson WHERE slug = 'py-comprehension');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'推导式不是语法糖，它表达的是「从一个可迭代对象生成另一个」的固定模式；生成器则解决「一次不要全部放进内存」。两者的共同基础是迭代协议：任何实现了 __iter__ 和 __next__ 的对象都能被 for 遍历。理解了协议，你就能看懂为什么文件对象、range、dict.keys() 都能直接 for，也能自己写出惰性求值的数据流。'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '四种推导式与生成器函数',
'squares = [x * x for x in range(5)]
evens = {x for x in range(10) if x % 2 == 0}
mapping = {k: v for k, v in [("a", 1), ("b", 2)]}
pairs = [(x, y) for x in range(2) for y in range(2)]

print(squares)      # [0, 1, 4, 9, 16]
print(evens)        # {0, 2, 4, 6, 8}
print(mapping)      # {"a": 1, "b": 2}
print(pairs)        # [(0,0), (0,1), (1,0), (1,1)]

gen = (x * x for x in range(5))
print(type(gen).__name__)     # generator
print(next(gen), next(gen))   # 0 1
print(list(gen))              # [4, 9, 16]

def countdown(n):
    while n > 0:
        yield n
        n -= 1

for v in countdown(3):
    print(v)'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'列表推导式用方括号，立刻算出全部结果；生成器表达式用圆括号，只创建一个「能产出结果的机器」，每次 next 才算下一个。print(list(gen)) 之所以只得到 [4, 9, 16]，是因为前两个已经被 next 取走了 —— 生成器只能遍历一次，遍历完就空了，这是它和列表最重要的区别。yield 的作用是把函数变成生成器：执行到 yield 就暂停并交出值，下次 next 时从暂停处继续，函数内部的局部变量状态被保留。所以 countdown 不需要一次算出所有值，也不需要在内存里存一个列表。'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '推导式写法速查',
'| 写法 | 返回类型 | 何时求值 | 内存 |
| --- | --- | --- | --- |
| [f(x) for x in it] | list | 立刻全部 | O(n) |
| {f(x) for x in it} | set | 立刻全部 | O(n) |
| {k: v for k, v in it} | dict | 立刻全部 | O(n) |
| (f(x) for x in it) | generator | 逐个惰性 | O(1) |
| 带 if 的推导式 | 同上 | 先过滤再计算 | 同上 |
| 嵌套 for | 笛卡尔积 | 外层先动 | 同上 |'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '迭代工具速查',
'| 工具 | 作用 | 示例 | 备注 |
| zip | 并行取多个序列 | zip(a, b) | 长度取最短 |
| enumerate | 带下标遍历 | enumerate(seq, 1) | 起始值可指定 |
| itertools.islice | 取前 n 项 | islice(gen, 5) | 不复制整个序列 |
| itertools.chain | 串联多个序列 | chain(a, b) | 惰性 |
| itertools.groupby | 相邻分组 | 需先排序 | 不排序会分错 |'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'python', '生成器省内存与迭代工具组合',
'import itertools
import sys

total = (i * i for i in range(1_000_000))
print("生成器对象大小:", sys.getsizeof(total), "字节")

print(list(itertools.islice((i * i for i in range(10)), 3)))    # [0, 1, 4]

print(list(itertools.chain([1, 2], [3, 4])))                    # [1, 2, 3, 4]

data = "aabbbcc"
print([(k, len(list(g))) for k, g in itertools.groupby(data)])

names = ["amy", "bob"]
scores = [90, 85]
for i, (name, score) in enumerate(zip(names, scores), start=1):
    print(i, name, score)

# 生成器函数读取大文件：不会一次读进内存
def read_lines(path):
    with open(path, encoding="utf-8") as f:
        for line in f:
            yield line.rstrip()'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '推导式与生成器的五个坑',
'① 把生成器当列表用两次：第二次遍历得到空结果，需要复用就 list() 物化一次。② 推导式里写复杂逻辑：超过一个 for 加一个 if 就该改成普通循环，可读性比行数重要。③ 用推导式做副作用（比如 append 到别的列表）：逻辑不直观，直接用 for。④ 在生成器函数里用 return 返回值：值会进 StopIteration，for 循环拿不到，想返回结果就用 return 配合 yield from 或改普通函数。⑤ 忘了 itertools.groupby 需要先排序：不排序时相同的 key 不相邻，会被分成多组。'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 用一行推导式生成 1 到 100 中所有能被 3 整除的数的平方，再用生成器表达式写一遍，比较两者占用的内存。② 写一个生成器函数，逐行产出某个大文件的非空行，并用 islice 只取前 5 行。③ 用 zip 和 enumerate 把「姓名列表 + 分数列表」打印成带序号的表格。④ 用 groupby 统计一段字符串中连续相同字符的段数与长度，再故意不排序跑一次，观察结果差异。'
FROM lesson WHERE slug = 'py-comprehension';

UPDATE lesson SET content_version = '0.2.1'
WHERE slug = 'py-comprehension';

-- ------------------------------------------------------------
-- linux-command-line / linux-pipe-script（9 块）
-- ------------------------------------------------------------
DELETE FROM content_block
WHERE lesson_id = (SELECT id FROM lesson WHERE slug = 'linux-pipe-script');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'每个进程都有三个标准流：标准输入 0、标准输出 1、标准错误 2。管道把前一个进程的输出接到后一个的输入，重定向把流指向文件。shell 脚本就是把这些命令按顺序写进文件，加上变量、条件、循环和错误处理，变成可重复执行的东西 —— 运维里 80% 的自动化都是这个形态。'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '一条命令统计访问量最高的接口',
'# 从 nginx 日志里取出 path，排序去重取前 10
awk ''{print $7}'' /var/log/nginx/access.log | sort | uniq -c | sort -rn | head -10

# 只看 5xx 的请求
awk ''$9 >= 500 {print $7}'' /var/log/nginx/access.log | sort | uniq -c | sort -rn | head

# 按小时统计请求量
awk ''{print substr($4, 2, 14)}'' /var/log/nginx/access.log | sort | uniq -c

# 实时看错误日志里包含 timeout 的行，同时写入文件
tail -f /var/log/nginx/error.log | grep --line-buffered "timeout" | tee -a /tmp/timeout.log'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 3, 'bash', '一个能上生产的脚本骨架',
'#!/usr/bin/env bash
set -euo pipefail        # 出错即停、未定义变量报错、管道任一环失败即失败

APP_DIR="/data/app"
LOG="/var/log/deploy.log"

log() {
  echo "[$(date "+%F %T")] $*" | tee -a "$LOG"
}

main() {
  if [ ! -d "$APP_DIR" ]; then
    log "目录不存在：$APP_DIR"
    return 1
  fi

  cd "$APP_DIR"
  log "开始部署，当前版本 $(cat VERSION 2>/dev/null || echo unknown)"

  tar -xzf release.tar.gz || { log "解压失败"; return 1; }
  ./restart.sh
  log "部署完成"
}

main "$@"
echo "退出码：$?"'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 4, NULL, NULL,
'set -euo pipefail 是脚本能不能放心用的分水岭：-e 让任意命令失败就退出，-u 让引用未定义变量直接报错（防止 rm -rf $DIR 变成 rm -rf），-o pipefail 让 a | b 中 a 失败也能被捕获（默认只看最后一个命令的退出码）。另外注意 > 会清空文件、>> 才是追加，2>&1 表示把错误流合并到输出流，顺序不能反：先 2>&1 再 > 文件才是对的。'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '重定向与常用写法',
'| 写法 | 含义 |
| --- | --- |
| cmd > file | 标准输出覆盖写入文件 |
| cmd >> file | 标准输出追加 |
| cmd 2> err.log | 只把错误写进文件 |
| cmd > out.log 2>&1 | 输出和错误都写进同一个文件 |
| cmd < input.txt | 从文件读标准输入 |
| cmd1 && cmd2 | 前者成功才执行后者 |
| $(cmd) | 命令替换，用输出当参数 |
| ${VAR:-default} | 变量为空时用默认值 |'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'bash', '管道、逻辑运算符与特殊变量',
'# 管道：前一条命令的输出，作为后一条命令的输入
cat access.log | awk ''{print $7}'' | sort | uniq -c | sort -rn | head -5

# 常见组合：过滤 + 计数 + 排序
grep "ERROR" app.log | wc -l

# 逻辑与：前一条成功才执行后一条
make && ./run.sh

# 逻辑或：前一条失败才执行后一条
make || echo "构建失败，检查日志"

# 特殊变量
echo $?    # 上一条命令的退出码，0 表示成功
echo $#    # 参数个数
echo $@    # 全部参数
echo $$    # 当前进程 PID'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 7, 'bash', '定时任务与备份脚本',
'# 备份脚本：/usr/local/bin/backup-db.sh
#!/usr/bin/env bash
set -euo pipefail

DAY=$(date +%F)
DEST="/backup/mysql"
KEEP=7

mkdir -p "$DEST"
mysqldump --single-transaction shop | gzip > "$DEST/shop-$DAY.sql.gz"

# 只保留最近 7 天
find "$DEST" -name "shop-*.sql.gz" -mtime +$KEEP -delete

echo "$DAY backup done: $(du -h "$DEST/shop-$DAY.sql.gz" | cut -f1)"

# 加到 crontab：每天 03:10 执行，日志追加
# 10 3 * * * /usr/local/bin/backup-db.sh >> /var/log/backup.log 2>&1
# 编辑：crontab -e    查看：crontab -l
# 五个字段依次是：分 时 日 月 周'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 8, NULL, '脚本的四个常见错误',
'① 变量不加引号："$DIR/file" 在路径含空格时会裂成两个参数，一律写成 "$DIR/file"。② 用 sh 跑 bash 脚本：sh 在多数发行版是 dash，set -o pipefail 直接报错，首行写 #!/usr/bin/env bash 并用 ./script.sh 执行。③ set -e 下管道失败不退出：默认只看最后一个命令，必须同时开 pipefail。④ 脚本里相对路径：cron 的工作目录不是你登录的目录，所有路径用绝对路径，或开头统一 cd 到脚本所在目录。'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 9, NULL, NULL,
'动手练习：① 写一条管道，统计一个日志文件里出现次数最多的 5 个 IP。② 写一个脚本，接收一个目录参数，统计其中 .log 文件数量与总大小，参数缺失时打印用法并返回非零退出码。③ 给脚本加上日志函数，把执行过程追加到 /var/log 下，再用 crontab 每小时跑一次，第二天检查日志确认执行成功。'
FROM lesson WHERE slug = 'linux-pipe-script';

UPDATE lesson SET content_version = '0.2.1'
WHERE slug = 'linux-pipe-script';

-- ------------------------------------------------------------
-- python-basics / py-operators-numbers：位运算一行原本用「竖线」代指半角竖线符，
-- 读起来像文字游戏，改成明确的「按位运算符」表述
-- ------------------------------------------------------------

UPDATE content_block
SET body_md = REPLACE(body_md, '& 竖线 ^ ~', '按位运算符 & ^ ~')
WHERE block_type = 'TABLE'
  AND lesson_id = (SELECT id FROM lesson WHERE slug = 'py-operators-numbers');
