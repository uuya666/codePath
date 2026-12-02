-- 「Node.js 服务端入门」内容扩充：沿用 V34 / V36 的教程式结构
-- 概念 → 最小可运行示例 → 逐层解释 → 速查表 → 进阶示例 → 常见错误 → 动手练习。
-- 说明：本脚本整体可重复执行（先按 slug 清空旧块，再重新写入），不影响其他课程。
-- 注意：正文里的代码示例刻意不写反斜杠转义（如换行符），因为 dev 用的 H2 不处理
-- 字符串转义、生产的 MySQL 会处理，同一个脚本会得到两种结果。

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('node-event-loop', 'node-modules', 'node-http-server',
         'node-express', 'node-async-errors', 'node-db-pool')
);

-- ============================================================
-- 第 1 课：事件循环与异步模型
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Node 说「单线程」，指的是执行 JavaScript 的只有一条线程；文件读写、DNS 查询、网络收发这些都交给了 libuv 的线程池和操作系统内核。事件循环就是那个调度员：它一轮一轮地检查有没有到期的定时器、有没有完成的 I/O、有没有排队的回调，然后依次执行。理解了它的执行顺序，你才能解释「为什么这行日志比我以为的晚打印」以及「为什么一个 for 循环把整个服务拖死」。'
FROM lesson WHERE slug = 'node-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '先猜顺序，再运行',
'// 运行前先自己排一遍，再对照输出
console.log("1 同步代码");

setTimeout(() => console.log("2 setTimeout 0"), 0);

Promise.resolve().then(() => console.log("3 Promise.then"));

process.nextTick(() => console.log("4 nextTick"));

setImmediate(() => console.log("5 setImmediate"));

console.log("6 同步代码结束");
'FROM lesson WHERE slug = 'node-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'实际输出是 1 → 6 → 4 → 3 → 5（或 2，见下）→ 2（或 5）。规律有三条：第一，同步代码永远先跑完，所以 1、6 在最前；第二，process.nextTick 的队列比 Promise 微任务队列优先级更高，所以 4 在 3 之前；第三，setTimeout(fn, 0) 会被夹到 1 毫秒，而 setImmediate 在 check 阶段执行，从主模块进入循环时两者的先后取决于当前时间戳的精度，所以 5 和 2 不保证稳定 —— 只有写在 I/O 回调里时 setImmediate 才稳定早于 setTimeout。'
FROM lesson WHERE slug = 'node-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '事件循环的六个阶段',
'| 阶段 | 处理什么 | 典型来源 |
| --- | --- | --- |
| timers | 到期的时间回调 | setTimeout、setInterval |
| pending callbacks | 上一轮推迟的系统回调 | 部分 TCP 错误 |
| idle / prepare | 内部使用 | 业务代码不接触 |
| poll | 等待并执行 I/O 回调 | fs、net、dns |
| check | setImmediate 回调 | setImmediate |
| close callbacks | 关闭类回调 | socket 的 close |

每个阶段结束后都会清空微任务队列：先 process.nextTick 队列，再 Promise 队列。'
FROM lesson WHERE slug = 'node-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'javascript', '什么会卡住整个服务',
'const fs = require("fs");
const { createReadStream } = require("fs");

// 反例：同步读一个 200MB 的日志，这几百毫秒里进程什么都干不了
const text = fs.readFileSync("./data/big.log", "utf8");
console.log("读到", text.length, "字节");

// 正解一：流式读取，边读边处理，内存也不爆
const stream = createReadStream("./data/big.log", { encoding: "utf8" });
let lines = 0;
stream.on("data", (chunk) => {
  lines += chunk.split(String.fromCharCode(10)).length - 1;
});
stream.on("end", () => console.log("共", lines, "行"));

// 正解二：计算密集型任务丢给 worker_threads，别占主线程
const { Worker } = require("worker_threads");
const w = new Worker("./heavy-task.js");
w.on("message", (result) => console.log("算完了", result));'
FROM lesson WHERE slug = 'node-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '四个常见的异步误判',
'① 以为 setTimeout(fn, 0) 是立刻执行：它至少排在当前同步代码之后，最小延迟约 1 毫秒，紧急的「让出执行权」应该用 nextTick 或 queueMicrotask。② 在请求处理里写同步 I/O 或大循环：单线程下这不是「慢一点」，而是所有并发请求一起被阻塞。③ 在 for 循环里逐个 await：看起来是并发，实际是串行，10 个 100 毫秒的请求要 1 秒；要并发就用 Promise.all。④ 不监听 unhandledRejection 和 uncaughtException：默认行为是打印警告或直接退出进程，必须显式兜底并记录。'
FROM lesson WHERE slug = 'node-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把上面第一段代码跑一遍，把真实输出抄下来，和你的预测对比，重点看 2 和 5 的先后。② 写一个 HTTP 服务，一个路由里放 while (Date.now() - start < 2000) {} 空转，另一个路由立刻返回；用两个终端同时请求，观察第二个请求被拖了多久。③ 把空转改成 worker_threads 版本，再测一次，体会主线程被解放后的差别。'
FROM lesson WHERE slug = 'node-event-loop';

-- ============================================================
-- 第 2 课：CommonJS 与 ESM
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Node 里有两套模块系统。CommonJS 是元老：require 同步加载、运行时求值、module.exports 导出，一个文件就是一个函数作用域。ESM 是标准：import 在解析阶段就确定依赖关系，导出是「活的绑定」而不是值拷贝，支持顶层 await。新项目一律用 ESM，但读老代码必须懂 CommonJS，因为大量库仍然只提供 CommonJS 入口。'
FROM lesson WHERE slug = 'node-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', 'CommonJS：导出与缓存',
'// math.js
const cache = new Map();

function add(a, b) {
  return a + b;
}

module.exports = { add, cache };
// 也可以整体替换：module.exports = add;

// app.js
const { add, cache } = require("./math");
console.log(add(1, 2));

// require 有缓存：同一个路径只会执行一次，拿到的是同一个对象
const again = require("./math");
console.log(again.cache === cache);   // true'
FROM lesson WHERE slug = 'node-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 3, 'javascript', 'ESM：命名导出、默认导出与顶层 await',
'// math.mjs
export function add(a, b) {
  return a + b;
}
export const VERSION = "1.0.0";
export default function multiply(a, b) {
  return a * b;
}

// app.mjs
import multiply, { add, VERSION } from "./math.mjs";
console.log(add(1, 2), multiply(3, 4), VERSION);

// 顶层 await：模块加载完成时配置已经就绪
const res = await fetch("https://example.com/config.json");
export const config = await res.json();'
FROM lesson WHERE slug = 'node-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 4, NULL, NULL,
'三条差异最关键。第一，ESM 的导入是静态的：import 语句必须写在顶层，路径在解析阶段就要确定，所以不能用变量拼路径 —— 需要动态加载就用 import()。第二，导出是活绑定：CommonJS 导出的是值当时的一份拷贝，之后模块内部改变量，导入方看不到变化；ESM 导入的是「指向那个变量的引用」，会跟着变。第三，ESM 默认是严格模式，没有 __dirname / __filename / require，要用 import.meta.url 换算，或者用 module.createRequire 造一个 require。'
FROM lesson WHERE slug = 'node-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, 'CommonJS 与 ESM 对照',
'| 维度 | CommonJS | ESM |
| --- | --- | --- |
| 加载方式 | require，同步、运行时 | import，异步、解析期 |
| 导出语法 | module.exports / exports | export / export default |
| 导入语法 | const x = require() | import x from |
| 绑定语义 | 值拷贝 | 活绑定 |
| 顶层 await | 不支持 | 支持 |
| 目录变量 | 有 __dirname、__filename | 用 import.meta.url 换算 |
| 扩展名 | 可省略 | 必须写全（含 .js） |
| 严格模式 | 默认关闭 | 默认开启 |
| 适用场景 | 老库、脚本 | 新项目、浏览器共享代码 |'
FROM lesson WHERE slug = 'node-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'javascript', '怎么切换与混用',
'// package.json：决定 .js 文件按哪套规则解析
// { "type": "module" }   → .js 按 ESM
// 不写或 "commonjs"      → .js 按 CommonJS
// 单个文件也可以强制：.mjs 一律 ESM，.cjs 一律 CommonJS

// ESM 里拿到目录路径（替代 __dirname）
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
const here = dirname(fileURLToPath(import.meta.url));
const configPath = join(here, "config.json");

// ESM 里调用只提供 CommonJS 的库
import { createRequire } from "node:module";
const require = createRequire(import.meta.url);
const legacy = require("some-old-package");

// 动态加载：按条件或按变量决定加载哪个模块
const mod = await import("./plugins/" + name + ".js");'
FROM lesson WHERE slug = 'node-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '模块系统的四个坑',
'① 只改了语法没改 type：写 import 却不加 "type": "module"，Node 会按 CommonJS 解析并报 Cannot use import statement outside a module。② ESM 里找 __dirname：直接引用会报未定义，必须用 fileURLToPath(import.meta.url) 换算。③ 以为 require 能热更新配置：模块有缓存，改了文件要重启进程，想热加载得清 require.cache 或改用动态 import 加时间戳。④ 循环依赖：CommonJS 里先 require 的一方会拿到未完成的 exports（部分属性是 undefined），ESM 靠活绑定能缓解，但依然容易出现「初始化时读到 undefined」，根本解法是把共享逻辑抽到第三个模块。'
FROM lesson WHERE slug = 'node-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 用 CommonJS 写一个计数器模块，导出 increment 和 get；在另一个文件里 require 两次，验证两次拿到的是同一个计数。② 把同一个模块改成 ESM，用 import 再验证一遍「活绑定」：模块内部改变量后，导入方读到的值会跟着变。③ 建一个 "type": "module" 的目录，在里面写一个读取同级 JSON 的脚本，用 import.meta.url 拼路径，确认不依赖 __dirname 也能跑。'
FROM lesson WHERE slug = 'node-modules';

-- ============================================================
-- 第 3 课：用原生 http 起一个服务
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Express 之类的框架只是把原生 http 包了一层。先用原生模块把服务跑起来，你会真正看清一件请求到底发生了什么：TCP 连接进来、解析出方法和路径、读请求体、写状态码和响应头、再把响应体流出去、最后关连接。这些概念换成任何框架都通用，出问题时也只有懂它们才能定位。'
FROM lesson WHERE slug = 'node-http-server';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '一个能跑的最小服务',
'const http = require("node:http");

const server = http.createServer((req, res) => {
  const url = new URL(req.url, "http://" + req.headers.host);

  if (req.method === "GET" && url.pathname === "/health") {
    res.writeHead(200, { "Content-Type": "application/json; charset=utf-8" });
    res.end(JSON.stringify({ status: "ok", uptime: process.uptime() }));
    return;
  }

  if (req.method === "GET" && url.pathname === "/hello") {
    const name = url.searchParams.get("name") || "world";
    res.writeHead(200, { "Content-Type": "text/plain; charset=utf-8" });
    res.end("你好，" + name);
    return;
  }

  res.writeHead(404, { "Content-Type": "application/json; charset=utf-8" });
  res.end(JSON.stringify({ error: "not found" }));
});

server.listen(3000, () => {
  console.log("listening on http://localhost:3000");
});'
FROM lesson WHERE slug = 'node-http-server';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'几个必须记住的点。第一，req.url 只是路径加查询串，不含域名，所以要拿完整信息得配合 Host 头构造 URL 对象。第二，res.writeHead 之后才能写 body，一个响应只能写一次头；忘记 res.end 浏览器会一直转圈，因为连接没结束。第三，Content-Type 里要带 charset=utf-8，否则中文在浏览器里会变成乱码。第四，createServer 的回调每来一个请求就执行一次，任何写在里面的同步耗时都会串行阻塞所有请求。'
FROM lesson WHERE slug = 'node-http-server';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常用状态码与请求头',
'| 状态码 | 含义 | 什么时候用 |
| --- | --- | --- |
| 200 | 成功 | 正常返回数据 |
| 201 | 已创建 | POST 新建资源成功 |
| 204 | 成功无内容 | DELETE 成功 |
| 400 | 参数错误 | 校验失败、JSON 解析失败 |
| 401 | 未认证 | 没带或带错凭证 |
| 403 | 无权限 | 认证通过但没权限 |
| 404 | 找不到 | 路径或资源不存在 |
| 409 | 冲突 | 唯一键重复 |
| 429 | 请求过多 | 触发限流 |
| 500 | 服务端错误 | 未捕获异常 |

请求头：Content-Type 声明 body 格式，Content-Length 声明长度，Authorization 带凭证，Accept 声明想要的响应格式。'
FROM lesson WHERE slug = 'node-http-server';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'javascript', '读 POST body 与优雅关闭',
'const http = require("node:http");

const LIMIT = 1024 * 1024;   // 1MB，防止超大 body 打爆内存

async function readBody(req) {
  const chunks = [];
  let size = 0;
  for await (const chunk of req) {
    size += chunk.length;
    if (size > LIMIT) {
      throw new Error("body too large");
    }
    chunks.push(chunk);
  }
  return Buffer.concat(chunks).toString("utf8");
}

const server = http.createServer(async (req, res) => {
  try {
    if (req.method === "POST" && req.url === "/echo") {
      const raw = await readBody(req);
      const data = JSON.parse(raw);          // 解析失败会抛错，走 catch
      res.writeHead(200, { "Content-Type": "application/json; charset=utf-8" });
      res.end(JSON.stringify({ received: data }));
      return;
    }
    res.writeHead(404).end();
  } catch (err) {
    res.writeHead(400, { "Content-Type": "application/json; charset=utf-8" });
    res.end(JSON.stringify({ error: err.message }));
  }
});

server.listen(3000);

// 收到终止信号：不再接新连接，等在途请求处理完再退出
process.on("SIGTERM", () => {
  console.log("shutting down");
  server.close(() => process.exit(0));
  setTimeout(() => process.exit(1), 10000).unref();
});'
FROM lesson WHERE slug = 'node-http-server';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '原生 http 的四个经典错误',
'① 忘记 res.end：客户端一直等，超时后才断开，日志里看起来「没有报错」。② 中文乱码：只写了 text/plain 没写 charset=utf-8，浏览器按默认编码猜。③ 直接把整个 body 读进内存且不设上限：一个 2GB 的上传就能把进程打挂，必须限制长度或改流式处理。④ 没有兜底异常：createServer 回调里抛出的错误会变成未捕获异常并让进程退出，必须 try/catch，并监听 clientError 处理畸形请求。'
FROM lesson WHERE slug = 'node-http-server';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 给上面的服务加一个 GET /time 路由，返回服务器当前时间，要求响应头声明 JSON。② 用 curl -X POST -d 发一个非法 JSON，确认返回 400 而不是进程崩溃。③ 故意把 res.end() 删掉，用 curl 观察现象，再在浏览器里看 Network 面板的 pending 状态，把这个现象记住。'
FROM lesson WHERE slug = 'node-http-server';

-- ============================================================
-- 第 4 课：Express 路由与中间件
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Express 的全部设计可以压缩成一句话：一个按顺序执行的函数队列。每个中间件都是 (req, res, next)，它可以选择处理完响应、也可以调用 next 把控制权交给下一个，或者 next(err) 跳到错误处理。路由本质上就是「只对特定方法和路径生效的中间件」。理解了这个队列，你就不会再困惑「为什么我的鉴权没生效」—— 九成是顺序或 next 写错了。'
FROM lesson WHERE slug = 'node-express';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '一个完整的小服务',
'const express = require("express");
const app = express();

app.use(express.json({ limit: "1mb" }));          // 解析 JSON body

// 简单日志中间件：记录方法、路径、耗时
app.use((req, res, next) => {
  const start = Date.now();
  res.on("finish", () => {
    console.log(req.method, req.path, res.statusCode, Date.now() - start + "ms");
  });
  next();
});

app.get("/health", (req, res) => {
  res.json({ status: "ok" });
});

app.get("/users/:id", (req, res) => {
  const id = Number(req.params.id);
  if (!Number.isInteger(id)) {
    return res.status(400).json({ error: "id 必须是整数" });
  }
  res.json({ id, name: "张三", page: req.query.page || "1" });
});

app.post("/users", (req, res) => {
  if (!req.body || !req.body.name) {
    return res.status(400).json({ error: "name 必填" });
  }
  res.status(201).json({ id: 1, name: req.body.name });
});

// 404：放在所有路由之后
app.use((req, res) => {
  res.status(404).json({ error: "not found" });
});

// 错误处理：必须四个参数，放在最后
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: "internal error" });
});

app.listen(3000, () => console.log("http://localhost:3000"));'
FROM lesson WHERE slug = 'node-express';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'注意三处顺序：express.json 必须在读 req.body 之前；404 兜底必须在所有路由之后，否则会把正常路由也截住；错误处理必须放在最后，而且参数必须是四个 —— 少一个 Express 就把它当普通中间件，永远不会被当作错误处理器调用。另外 req.params 是路径里的变量（/users/:id），req.query 是问号后面的参数（?page=2），两者来源不同，不要混用。'
FROM lesson WHERE slug = 'node-express';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Express 常用 API 速查',
'| 用法 | 作用 | 说明 |
| --- | --- | --- |
| app.use(fn) | 挂全局中间件 | 所有请求都经过，按注册顺序执行 |
| app.use("/api", r) | 挂载子路由 | 路径前缀在子路由里可以省略 |
| app.get / post / put / delete | 定义路由 | 只匹配对应方法 |
| express.json() | 解析 JSON 请求体 | 必须在使用 body 之前注册 |
| express.static(dir) | 托管静态文件 | 生产环境一般交给 Nginx |
| req.params / query / body | 取参数 | 路径变量 / 查询串 / 请求体 |
| res.status().json() | 设状态码并返回 JSON | 可链式调用 |
| res.sendFile(path) | 返回文件 | 注意路径必须绝对 |
| next() / next(err) | 交给下一个 / 跳到错误处理 | 忘了调用会挂起请求 |
| Router() | 拆分路由模块 | 大型项目必用 |'
FROM lesson WHERE slug = 'node-express';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'javascript', '生产必备：超时、统一错误、async 包装',
'const express = require("express");
const app = express();

// Express 4 不会捕获 async 函数里的 rejection，必须自己包一层
const wrap = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

app.get("/orders/:id", wrap(async (req, res) => {
  const order = await repo.findById(req.params.id);   // 抛错会自动进 error handler
  if (!order) {
    const err = new Error("订单不存在");
    err.status = 404;
    throw err;
  }
  res.json(order);
}));

// 统一错误响应：区分可预期错误与未知错误
app.use((err, req, res, next) => {
  const status = err.status || 500;
  if (status >= 500) {
    console.error("unexpected", err);
  }
  res.status(status).json({
    error: status >= 500 ? "internal error" : err.message,
  });
});

// 请求超时兜底，避免连接被长期占住
app.use((req, res, next) => {
  res.setTimeout(15000, () => {
    res.status(503).json({ error: "timeout" });
  });
  next();
});

app.listen(3000);'
FROM lesson WHERE slug = 'node-express';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '中间件的五个坑',
'① async 路由抛错不进错误处理器：Express 4 不认识返回的 Promise，必须用 wrap 包一层（Express 5 已修复）。② 忘记 next()：请求会一直挂着，客户端等到超时，日志里没有任何错误。③ 中间件顺序错：鉴权写在路由后面等于没鉴权，body 解析写在业务后面则 req.body 是 undefined。④ 错误处理器只写三个参数：Express 靠参数个数识别，写成 (err, req, res) 会被当成普通中间件。⑤ 在中间件里改了 req 却忘了 res.locals 的隔离：同一个请求内共享没问题，但不要往模块级变量上挂请求数据，并发下会串号。'
FROM lesson WHERE slug = 'node-express';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把 /users 相关路由拆到 routes/users.js，用 express.Router() 挂到 /api/users 下。② 写一个鉴权中间件，检查 Authorization 头是否为 Bearer test-token，不是就返回 401，并验证它在路由之前注册。③ 造一个会抛错的路由，分别用普通 async 函数和 wrap 包一层，观察错误处理器是否被调用，把差别记下来。'
FROM lesson WHERE slug = 'node-express';

-- ============================================================
-- 第 5 课：Promise、async/await 与错误处理
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Node 里的错误有三种传递方式：同步代码用 throw、老式回调用第一个参数 err、Promise 用 reject。async 函数把 throw 自动转成 rejection，所以 try/catch 才能接住 await 的错误 —— 这是它比 then 链好用的核心原因。这一课把三种写法对齐，然后讲清楚并发、超时和重试该怎么写。'
FROM lesson WHERE slug = 'node-async-errors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '同一个任务，三种写法',
'const fs = require("node:fs");

// 1. 回调：错误是第一个参数，必须手动判断
fs.readFile("./config.json", "utf8", (err, text) => {
  if (err) {
    console.error("读失败", err.message);
    return;
  }
  console.log("回调拿到", text.length);
});

// 2. Promise：then 的第二个参数或 catch 处理失败
fs.promises.readFile("./config.json", "utf8")
  .then((text) => console.log("then 拿到", text.length))
  .catch((err) => console.error("读失败", err.message));

// 3. async/await：同步写法，错误用 try/catch 接
async function load() {
  try {
    const text = await fs.promises.readFile("./config.json", "utf8");
    console.log("await 拿到", text.length);
    return JSON.parse(text);
  } catch (err) {
    console.error("读失败", err.message);
    throw err;              // 不想吞掉就继续往上抛
  } finally {
    console.log("无论成败都会执行");
  }
}

load().catch(() => process.exit(1));'
FROM lesson WHERE slug = 'node-async-errors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'几个容易忽略的细节。async 函数永远返回 Promise，所以调用方要么 await、要么挂 catch，否则失败会变成 unhandledRejection。await 一个非 Promise 的值只是让出一轮微任务，不会报错。try/catch 只能包住 await 表达式本身，包不住「忘了 await 的那个调用」。finally 适合放关闭连接、清理临时文件这类无论成败都要执行的动作。'
FROM lesson WHERE slug = 'node-async-errors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Promise 组合器速查',
'| 方法 | 行为 | 适合场景 |
| --- | --- | --- |
| Promise.all | 全部成功才成功，任一失败立刻失败 | 并发拉多个必须都成功的依赖 |
| Promise.allSettled | 等全部结束，返回每个的成功/失败 | 批量任务，允许部分失败 |
| Promise.race | 第一个结束的说了算（成功或失败） | 超时控制 |
| Promise.any | 第一个成功的说了算，全失败才失败 | 多个镜像源取最快 |

并发 vs 串行：for 循环里 await 是串行；先 map 出 Promise 数组再 Promise.all 才是并发。'
FROM lesson WHERE slug = 'node-async-errors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'javascript', '并发控制、超时与重试',
'// 超时：给任意 Promise 套一个上限
function withTimeout(promise, ms) {
  const timer = new Promise((_, reject) =>
    setTimeout(() => reject(new Error("timeout after " + ms + "ms")), ms)
  );
  return Promise.race([promise, timer]);
}

// 重试：只对可重试的错误重试，且要有退避
async function retry(fn, times = 3, baseDelay = 200) {
  let lastErr;
  for (let i = 0; i < times; i++) {
    try {
      return await fn();
    } catch (err) {
      lastErr = err;
      if (err.status && err.status < 500) throw err;   // 4xx 不重试
      await new Promise((r) => setTimeout(r, baseDelay * 2 ** i));
    }
  }
  throw lastErr;
}

// 并发上限：一次只跑 3 个，避免打爆下游
async function mapLimit(items, limit, task) {
  const results = [];
  let cursor = 0;
  const workers = Array.from({ length: limit }, async () => {
    while (cursor < items.length) {
      const index = cursor++;
      results[index] = await task(items[index]);
    }
  });
  await Promise.all(workers);
  return results;
}

// 用法：100 个请求，最多 3 个并发，每个最多等 2 秒
await mapLimit(urls, 3, (u) => withTimeout(fetch(u), 2000));'
FROM lesson WHERE slug = 'node-async-errors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '异步错误的四个来源',
'① forEach 里写 await 不会等待：forEach 不认 async 回调，循环结束就往下走了，要顺序执行改用 for...of。② 忘了 return：map(async fn) 里少一个 return，外层拿到的是一堆 undefined，错误也不会被 Promise.all 捕获。③ catch 里什么都不做：错误被静默吞掉，线上只能看到「数据没写进去」却没有任何日志。④ 并发没有上限：1000 个请求同时发出去，下游被打挂或者自己被限流，必须加并发控制。'
FROM lesson WHERE slug = 'node-async-errors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 Promise.allSettled 并发请求 5 个地址（其中 1 个必然失败），统计成功和失败的条数。② 给 fetch 套一个 500 毫秒的超时，用一个故意慢的地址验证它会抛 timeout。③ 把 mapLimit 的并发数改成 1 和 10 各跑一次，用 console.time 对比总耗时，理解并发上限的代价与收益。'
FROM lesson WHERE slug = 'node-async-errors';

-- ============================================================
-- 第 6 课：连接池与优雅退出
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'数据库连接是有限资源，建立一次要几十毫秒，所以进程启动时建好一批、用完还回去，这就是连接池。池子带来两个必须处理的问题：拿不到连接时该排队还是直接失败，以及进程退出时怎么把在途请求和连接一起收干净。发布时出现「502 一闪而过」或者「连接数打满」，多半是这两件事没做对。'
FROM lesson WHERE slug = 'node-db-pool';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '一个配置合理的连接池',
'const mysql = require("mysql2/promise");

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,   // 没空闲连接时排队，而不是直接报错
  connectionLimit: 10,        // 单进程最多 10 条
  maxIdle: 10,                // 空闲连接上限
  idleTimeout: 60000,         // 空闲 60 秒回收
  queueLimit: 0,              // 0 表示排队不设上限（生产建议给个值）
  enableKeepAlive: true,
  charset: "utf8mb4",
});

// 单条查询：自动取连接、执行、归还
async function findUser(id) {
  const [rows] = await pool.query("SELECT id, name FROM users WHERE id = ?", [id]);
  return rows[0] || null;
}

module.exports = { pool, findUser };'
FROM lesson WHERE slug = 'node-db-pool';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'connectionLimit 不是越大越好：单进程 10 条、8 个实例就是 80 条，要确保小于数据库的 max_connections。每次请求都自己 mysql.createConnection 是最典型的错误 —— 连接无法复用，高峰期直接把数据库的连接数打满。还有一个更隐蔽的问题：事务必须全程用同一条连接，如果用 pool.query 分别发 BEGIN、UPDATE、COMMIT，三条语句可能落在三条不同连接上，事务等于没写。'
FROM lesson WHERE slug = 'node-db-pool';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '池参数怎么定',
'| 参数 | 作用 | 建议 |
| --- | --- | --- |
| connectionLimit | 单进程最大连接数 | 10~20 起步，按压测调 |
| waitForConnections | 无空闲连接时排队 | 生产保持 true |
| queueLimit | 排队上限 | 给个值（如 100），防止无限堆积 |
| idleTimeout | 空闲连接回收时间 | 小于数据库的 wait_timeout |
| acquireTimeout | 取连接超时 | 5 秒，避免请求无限等 |
| maxIdle | 保留的空闲连接 | 与 connectionLimit 接近即可 |

容量估算：实例数 × connectionLimit + 其他客户端 < max_connections × 0.8。'
FROM lesson WHERE slug = 'node-db-pool';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'javascript', '事务要用同一条连接',
'const { pool } = require("./db");

async function transfer(fromId, toId, amount) {
  const conn = await pool.getConnection();   // 手动取一条，全程复用
  try {
    await conn.beginTransaction();
    const [rows] = await conn.query(
      "SELECT balance FROM account WHERE id = ? FOR UPDATE", [fromId]
    );
    if (!rows[0] || Number(rows[0].balance) < amount) {
      throw new Error("余额不足");
    }
    await conn.query("UPDATE account SET balance = balance - ? WHERE id = ?", [amount, fromId]);
    await conn.query("UPDATE account SET balance = balance + ? WHERE id = ?", [amount, toId]);
    await conn.commit();
  } catch (err) {
    await conn.rollback();
    throw err;
  } finally {
    conn.release();                          // 一定要归还，否则池会被耗尽
  }
}'
FROM lesson WHERE slug = 'node-db-pool';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'javascript', '优雅退出：先停入口，再关池',
'const http = require("node:http");
const { pool } = require("./db");

const server = http.createServer((req, res) => res.end("ok"));   // 换成你的 app
server.listen(3000);

let shuttingDown = false;

async function shutdown(signal) {
  if (shuttingDown) return;
  shuttingDown = true;
  console.log("收到", signal, "开始退出");

  // 1. 停止接收新连接，等在途请求结束
  await new Promise((resolve) => server.close(resolve));

  // 2. 关闭连接池，等手上正在跑的 SQL 结束
  await pool.end();

  console.log("已安全退出");
  process.exit(0);
}

process.on("SIGTERM", () => shutdown("SIGTERM"));
process.on("SIGINT", () => shutdown("SIGINT"));

// 3. 兜底：10 秒还没退干净就强制退出，避免容器一直卡着
setTimeout(() => {
  if (shuttingDown) {
    console.error("退出超时，强制结束");
    process.exit(1);
  }
}, 10000).unref();'
FROM lesson WHERE slug = 'node-db-pool';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '连接池的四个事故现场',
'① 每个请求 new 一个连接：连接不复用，并发一高就是 Too many connections。② 事务跨连接：用 pool.query 分别发 BEGIN 和 COMMIT，语句落在不同连接上，回滚不生效。③ 忘记 release：手动 getConnection 之后没在 finally 里归还，池子被慢慢耗光，表现为「服务越跑越慢，最后全部超时」。④ 退出不关池：容器被杀时数据库侧连接还在，累积到 max_connections 就再也连不上，所以 SIGTERM 里必须 server.close 加 pool.end。'
FROM lesson WHERE slug = 'node-db-pool';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 写一个脚本并发发起 50 次查询，把 connectionLimit 设成 5，打印每次拿到连接等待的时间，观察排队效果。② 故意在事务里 throw，确认 rollback 生效、余额没有变化。③ 用 kill -TERM 给进程发信号，看日志里 shutdown 的顺序，再用 kill -9 对比一次，说明为什么生产要用 TERM。'
FROM lesson WHERE slug = 'node-db-pool';

-- 内容版本号同步
UPDATE lesson
SET content_version = '0.2.0'
WHERE slug IN ('node-event-loop', 'node-modules', 'node-http-server',
               'node-express', 'node-async-errors', 'node-db-pool');
