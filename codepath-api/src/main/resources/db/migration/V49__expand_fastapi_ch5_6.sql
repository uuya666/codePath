-- 「FastAPI 后端开发」第 3 批：第 5~6 章共 8 节（请求上下文与横切关注点、工程化能力）。
-- 幂等：课时按 (course, slug) 判重；内容块插入前按 slug 清空。

-- ============================================================
-- 一、8 节课时记录
-- ============================================================

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-headers-cookies', '请求头与 Cookie：读出请求里的元信息', 1,
       'https://fastapi.tiangolo.com/tutorial/header-params/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求上下文与横切关注点'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-headers-cookies');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-error-handling', '错误处理：HTTPException 与统一错误结构', 2,
       'https://fastapi.tiangolo.com/tutorial/handling-errors/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求上下文与横切关注点'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-error-handling');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-middleware', '中间件：给每个请求加一层公共逻辑', 3,
       'https://fastapi.tiangolo.com/tutorial/middleware/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求上下文与横切关注点'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-middleware');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-cors', 'CORS 跨域：浏览器为什么拦你的请求', 4,
       'https://fastapi.tiangolo.com/tutorial/cors/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求上下文与横切关注点'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-cors');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-static-files', '静态文件：CSS、图片与前端产物', 1,
       'https://fastapi.tiangolo.com/tutorial/static-files/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化能力'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-static-files');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-security', '安全认证：密码哈希、JWT 与权限依赖', 2,
       'https://fastapi.tiangolo.com/tutorial/security/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化能力'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-security');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-testing', '测试：TestClient 与依赖替换', 3,
       'https://fastapi.tiangolo.com/tutorial/testing/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化能力'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-testing');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-database', '数据库集成：SQLAlchemy 会话与连接池', 4,
       'https://fastapi.tiangolo.com/tutorial/sql-databases/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程化能力'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-database');

-- ============================================================
-- 二、第 5 章正文
-- ============================================================

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('fa-headers-cookies', 'fa-error-handling', 'fa-middleware', 'fa-cors',
         'fa-static-files', 'fa-security', 'fa-testing', 'fa-database')
);

-- ---------- 5-1 请求头与 Cookie ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'请求头放的是「关于这次请求的元信息」：谁发起的、能接受什么格式、带什么凭证、链路 ID 是多少。Cookie 放的是「浏览器自动带上的小段状态」，最典型的就是会话标识。两者都不该出现在 URL 里，因为 URL 会被记录到访问日志、浏览器历史和 Referer 头中。'
FROM lesson WHERE slug = 'fa-headers-cookies';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '用 Header 与 Cookie 声明参数',
'from typing import Annotated
from fastapi import Cookie, FastAPI, Header

app = FastAPI()

@app.get("/me")
def me(
    user_agent: Annotated[str | None, Header()] = None,
    x_token: Annotated[str | None, Header()] = None,
    session_id: Annotated[str | None, Cookie()] = None,
):
    return {"user_agent": user_agent, "token_exists": bool(x_token),
            "session_id": session_id}

@app.get("/trace")
def trace(x_request_id: Annotated[list[str], Header()] = []):
    return {"ids": x_request_id}'
FROM lesson WHERE slug = 'fa-headers-cookies';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'参数名里的下划线会自动转成连字符：x_token 对应请求头 X-Token。这个转换只对 Header 生效，而且区分大小写不敏感——X-Token、x-token、X-TOKEN 都能匹配。如果请求头名字本身带下划线（某些老系统会这样），要设置 convert_underscores=False，否则永远读不到。同一个头出现多次时（比如多个 X-Request-Id），用 list[str] 声明才能拿到全部值，声明成 str 只会得到第一个。Cookie 的读取规则类似，但没有下划线转换，名字必须完全一致。'
FROM lesson WHERE slug = 'fa-headers-cookies';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常见请求头与用途',
'| 请求头 | 用途 | 备注 |
| --- | --- | --- |
| Authorization | 携带认证凭证 | 常见 Bearer 加 token |
| Content-Type | 请求体格式 | 决定框架如何解析 |
| Accept | 期望的响应格式 | 内容协商 |
| User-Agent | 客户端标识 | 统计与风控 |
| X-Request-Id | 链路追踪 | 全链路日志串联 |
| X-Forwarded-For | 真实客户端 IP | 只在可信代理后使用 |
| If-None-Match | 缓存校验 | 配合 ETag 返回 304 |
| Cookie | 浏览器自动携带 | 会话标识 |

提醒：自定义头统一加 X- 前缀是惯例；Authorization 与 Content-Type 属于标准头，不要自造同名头。'
FROM lesson WHERE slug = 'fa-headers-cookies';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '写 Cookie 与读 Cookie 的完整来回',
'from fastapi import Cookie, FastAPI, Response

app = FastAPI()

@app.post("/login")
def login(response: Response, user: str = "guest"):
    response.set_cookie(
        key="session_id",
        value="sess-" + user,
        max_age=3600,
        httponly=True,      # 前端脚本读不到，降低 XSS 窃取风险
        samesite="lax",     # 跨站请求不带，缓解 CSRF
        secure=False,       # 上 HTTPS 后必须改成 True
    )
    return {"ok": True}

@app.get("/profile")
def profile(session_id: str | None = Cookie(default=None)):
    if not session_id:
        return {"logged_in": False}
    return {"logged_in": True, "user": session_id.replace("sess-", "")}'
FROM lesson WHERE slug = 'fa-headers-cookies';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '请求头与 Cookie 的五个坑',
'① 以为 Header 里的下划线会保留，结果 convert_underscores 把 x_token 转成了 X-Token，读不到带下划线的头。② 用 request.headers.get("x-token") 却写成 "X_token"，大小写不敏感但下划线不同名。③ Cookie 存了明文用户 ID 且没签名，用户改一个数字就变成了别人。④ 设了 secure=True 却用 HTTP 调试，浏览器直接不保存，表现为「登录后立刻掉线」。⑤ 把 token 放 Cookie 却设 samesite=None 又不加 secure，现代浏览器会拒绝写入。'
FROM lesson WHERE slug = 'fa-headers-cookies';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 curl 加 -H "X-Token: abc" 请求 /me，确认 token_exists 为 true。② 用 curl 连发两个 -H "X-Request-Id: a" 与 -H "X-Request-Id: b"，观察 list[str] 拿到两个值。③ 登录后用 curl -i 查看 Set-Cookie 的各项属性，逐个说明含义。④ 把 session_id 改成带签名的值（自行拼接一个校验位），再手动改坏它，验证能否识别篡改。'
FROM lesson WHERE slug = 'fa-headers-cookies';

-- ---------- 5-2 错误处理 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'接口错误分三类：请求本身不合法（框架自动返回 422）、业务规则不满足（自己抛 4xx）、程序有 bug（未捕获异常变成 500）。三类错误的响应结构应该统一，否则前端要写三套解析逻辑。FastAPI 提供 HTTPException 处理第二类，提供异常处理器改写所有类型的输出形状。'
FROM lesson WHERE slug = 'fa-error-handling';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '三种抛错方式与自定义异常',
'from fastapi import FastAPI, HTTPException, status

app = FastAPI()

class BizError(Exception):
    def __init__(self, code: str, message: str, status_code: int = 400):
        self.code = code
        self.message = message
        self.status_code = status_code

@app.get("/books/{book_id}")
def get_book(book_id: int):
    if book_id > 100:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND,
                            detail="书不存在",
                            headers={"X-Error-Code": "BOOK_NOT_FOUND"})
    if book_id == 0:
        raise BizError(code="INVALID_ID", message="ID 必须大于 0")
    return {"book_id": book_id}'
FROM lesson WHERE slug = 'fa-error-handling';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'HTTPException 的 detail 会原样进入响应体的 detail 字段，可以是字符串，也可以是 dict 或 list——需要返回结构化信息时直接放 dict。headers 参数能附带响应头，比如错误码或重试时间。自定义异常 BizError 本身不被框架识别，必须注册处理器才会变成 HTTP 响应，否则会变成 500；好处是业务代码不必依赖 fastapi 的类型，测试也更容易。异常一旦抛出，函数后续代码不再执行，也就不需要层层 return。'
FROM lesson WHERE slug = 'fa-error-handling';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '异常与处理方式',
'| 异常 | 默认结果 | 建议处理方式 |
| --- | --- | --- |
| RequestValidationError | 422 加 detail 数组 | 改写为业务错误结构 |
| HTTPException | 对应状态码加 detail | 直接使用，或包一层业务错误 |
| 自定义 Exception | 500 | 注册 exception_handler |
| StarletteHTTPException | 4xx 加 detail | 统一错误格式时一起接管 |
| Pydantic ValidationError | 500 | 在接口层转成 400 或 422 |
| 数据库异常 | 500 | 捕获后转成 409 或 500 并回滚 |

顺序：更具体的异常处理器优先；注册给 Exception 的兜底处理器会接住所有未处理的对象。'
FROM lesson WHERE slug = 'fa-error-handling';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '把三类错误统一成一种响应结构',
'from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse

app = FastAPI()

def error_body(code: str, message: str, extra: dict | None = None):
    body = {"code": code, "message": message}
    if extra:
        body.update(extra)
    return body

@app.exception_handler(RequestValidationError)
async def on_validation_error(request: Request, exc: RequestValidationError):
    fields = [{"field": ".".join(str(p) for p in e["loc"][1:]), "msg": e["msg"]}
              for e in exc.errors()]
    return JSONResponse(status_code=422,
                        content=error_body("VALIDATION_FAILED", "参数校验未通过",
                                           {"fields": fields}))

@app.exception_handler(BizError)
async def on_biz_error(request: Request, exc: BizError):
    return JSONResponse(status_code=exc.status_code,
                        content=error_body(exc.code, exc.message))

@app.exception_handler(Exception)
async def on_unexpected(request: Request, exc: Exception):
    return JSONResponse(status_code=500,
                        content=error_body("INTERNAL_ERROR", "服务器开小差了"))'
FROM lesson WHERE slug = 'fa-error-handling';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '错误处理的五个坑',
'① 在 exception_handler 里再抛异常，会变成递归错误，日志里只看到 handler 自己炸了。② 兜底处理器把真实异常信息原样返回给前端，泄露表名、SQL 与堆栈。③ 用了 @app.exception_handler(Exception) 却没记日志，线上排查时什么线索都没有。④ 业务错误统一返回 200，监控看不到失败率，出事只能靠用户投诉。⑤ 在事务提交前抛异常却没回滚，数据被部分写入，出现只写了一半的脏数据。'
FROM lesson WHERE slug = 'fa-error-handling';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 请求 /books/999 与 /books/0，记录两者的状态码与响应体差异。② 给某个接口传错类型，观察默认 422 的结构，再对比注册处理器之后的 fields 结构。③ 在兜底处理器里加一条日志（只记类型与路径，不记敏感参数），并触发一次 500 验证日志。④ 设计一套错误码命名规则（如模块名加下划线加原因），说明为什么比直接用中文消息更适合前端做分支处理。'
FROM lesson WHERE slug = 'fa-error-handling';

-- ---------- 5-3 中间件 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'中间件是包在路由外面的一层：请求进来先经过它，响应出去再经过它。适合做与业务无关的横切逻辑——生成请求 ID、统计耗时、记录访问日志、压缩响应、限流。它和依赖的区别是：依赖能拿到已解析的参数、能返回值给接口用；中间件拿不到解析后的参数，但能作用于所有请求，包括 404 和 422。'
FROM lesson WHERE slug = 'fa-middleware';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '请求 ID 加耗时统计',
'import time
import uuid
from fastapi import FastAPI, Request

app = FastAPI()

@app.middleware("http")
async def add_trace(request: Request, call_next):
    request_id = request.headers.get("X-Request-Id") or str(uuid.uuid4())
    start = time.perf_counter()
    response = await call_next(request)
    cost_ms = (time.perf_counter() - start) * 1000
    response.headers["X-Request-Id"] = request_id
    response.headers["X-Cost-Ms"] = str(round(cost_ms, 1))
    print(request_id, request.method, request.url.path, response.status_code, cost_ms)
    return response'
FROM lesson WHERE slug = 'fa-middleware';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'call_next 必须 await，它负责把请求交给下一层（可能是另一个中间件，也可能是路由）。response 拿到之后还能改状态码与响应头，这是给每个响应加追踪信息的地方。多个中间件按注册顺序形成洋葱结构：先注册的在外面，请求时先进入、响应时最后离开。所以「记录最终耗时」的中间件要注册在最外层，否则统计不到内层的耗时。注意在中间件里读 request.body() 会把流读空，后面的接口就拿不到数据了，需要读 body 就换成纯 ASGI 中间件或先缓存。'
FROM lesson WHERE slug = 'fa-middleware';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常见中间件与注册顺序',
'| 中间件 | 作用 | 建议位置 |
| --- | --- | --- |
| CORS | 处理跨域预检 | 最外层之一 |
| GZip | 压缩响应体 | 靠外，需在业务之后 |
| 请求 ID 与日志 | 追踪链路 | 最外层 |
| 耗时统计 | 性能观测 | 最外层 |
| 限流 | 控制速率 | 靠外，尽早拒绝 |
| 鉴权 | 校验 token | 一般用依赖而不是中间件 |
| 异常兜底 | 统一错误响应 | 最外层 |

说明：加 GZip 时注意它要拿到完整响应体，放在流式响应（如 SSE）外层会导致缓冲，实时性变差。'
FROM lesson WHERE slug = 'fa-middleware';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '类中间件 + 只对特定路径生效 + 异常也要记日志',
'import time
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

app = FastAPI()

@app.middleware("http")
async def guard(request: Request, call_next):
    if request.url.path.startswith("/admin"):
        token = request.headers.get("X-Admin-Token")
        if token != "let-me-in":
            return JSONResponse(status_code=403,
                                content={"code": "FORBIDDEN", "message": "无权限"})
    try:
        return await call_next(request)
    except Exception as exc:
        print("middleware caught:", type(exc).__name__, request.url.path)
        raise
    finally:
        print("done", request.url.path, round(time.perf_counter(), 3))'
FROM lesson WHERE slug = 'fa-middleware';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '中间件的五个坑',
'① 在中间件里 await request.body()，路由收到的请求体变成空，出现莫名其妙的 422。② 用 print 记录敏感参数（密码、token），日志成了泄露源。③ 中间件里同步调用阻塞函数（如 requests.get），整个事件循环被卡住。④ 把鉴权写在中间件里，结果 /docs 也被拦住，同时拿不到用户对象给接口用。⑤ 忘记异常路径：call_next 抛异常时后面的代码不执行，响应头没加上，日志也缺一条。'
FROM lesson WHERE slug = 'fa-middleware';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 curl -i 查看响应里的 X-Request-Id 与 X-Cost-Ms，再手动传一个 X-Request-Id 验证透传。② 把中间件加到两个，打印进入与离开的顺序，画出洋葱结构。③ 请求 /admin/x 不带 token，确认 403 且在中间件就返回，没有进入路由。④ 在中间件里故意 await request.body()，观察后续接口的行为变化。'
FROM lesson WHERE slug = 'fa-middleware';

-- ---------- 5-4 CORS 跨域 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'浏览器有同源策略：页面在 a.com，脚本去请求 b.com 的接口，除非 b.com 明确允许，否则响应会被浏览器拦下来。注意拦的是浏览器端的读取，请求其实已经到达服务器。跨域需要服务端在响应里声明 Access-Control-Allow-Origin 等头，对非简单请求（自定义头、PUT、JSON）浏览器还会先发一个 OPTIONS 预检。'
FROM lesson WHERE slug = 'fa-cors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '最小可用的 CORS 配置',
'from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "https://codepath.example.com"],
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type", "X-Request-Id"],
    expose_headers=["X-Request-Id"],
    max_age=600,
)'
FROM lesson WHERE slug = 'fa-cors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'allow_origins 写的是「协议加域名加端口」，末尾不能带斜杠，也不匹配子路径。allow_credentials=True 表示允许浏览器携带 Cookie，此时 allow_origins 绝不能写星号——规范禁止「任意来源加携带凭证」，浏览器会直接拒绝。allow_headers 要列出前端实际会发的自定义头，漏了 Authorization 就会出现「预检通过但正式请求 401」的怪现象。expose_headers 是给前端 JS 读响应头用的，不声明的话前端只能读到少数几个安全头。max_age 让浏览器缓存预检结果，减少 OPTIONS 次数。'
FROM lesson WHERE slug = 'fa-cors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'CORS 参数对照',
'| 参数 | 作用 | 注意点 |
| --- | --- | --- |
| allow_origins | 允许的来源列表 | 带端口、不带斜杠 |
| allow_origin_regex | 正则匹配来源 | 适合多子域名 |
| allow_methods | 允许的方法 | 星号在带凭证时不可用 |
| allow_headers | 允许的请求头 | 漏写会导致预检失败 |
| allow_credentials | 是否带 Cookie | 与星号来源冲突 |
| expose_headers | 前端可读的响应头 | 默认只暴露少数安全头 |
| max_age | 预检缓存秒数 | 默认 600 |

提示：本地开发常见来源是 http://localhost:5173（Vite）与 http://127.0.0.1:5173，这两者算不同来源，都要写进白名单。'
FROM lesson WHERE slug = 'fa-cors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '按环境配置白名单，并支持本地任意端口',
'import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

ENV = os.getenv("APP_ENV", "dev")

if ENV == "dev":
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["http://localhost:5173", "http://127.0.0.1:5173"],
        allow_origin_regex="http://localhost:[0-9]+",
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )
else:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["https://codepath.example.com"],
        allow_credentials=True,
        allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE"],
        allow_headers=["Authorization", "Content-Type"],
    )'
FROM lesson WHERE slug = 'fa-cors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, 'CORS 的五个坑',
'① 生产环境图省事写 allow_origins=["*"] 又开 credentials，浏览器直接拒绝所有带 Cookie 的请求。② 只配了 allow_origins 没配 allow_headers，带 Authorization 的请求卡在预检。③ 把 127.0.0.1 与 localhost 当成同一个来源，本地调试时好时坏。④ 用 curl 测通了就以为没事——curl 不受同源策略约束，CORS 问题只在浏览器里出现。⑤ 用 Nginx 又加了一套 CORS 头，与后端重复，出现「多个 Allow-Origin 值」导致浏览器报错。'
FROM lesson WHERE slug = 'fa-cors';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 在浏览器控制台用 fetch 请求本地接口，观察不带 CORS 配置时的报错原文。② 配置好白名单后，用开发者工具查看 OPTIONS 预检的请求头与响应头。③ 把 allow_credentials 设为 True 且 allow_origins 设为星号，记录浏览器给出的具体错误。④ 用 curl 带上 Origin 头请求一次，看响应头里是否有 Access-Control-Allow-Origin，理解「服务端只管声明、浏览器负责拦截」。'
FROM lesson WHERE slug = 'fa-cors';
-- ---------- 6-1 静态文件 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'接口返回数据，页面还需要 CSS、JavaScript、图片和字体。这些文件不需要经过业务逻辑，交给 StaticFiles 挂载一个目录即可。挂载点之后的所有路径都按文件系统查找，还自带目录穿越防护与基础缓存头。做服务端渲染的站点时，静态文件与 Jinja2 模板通常一起出现。'
FROM lesson WHERE slug = 'fa-static-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '挂载静态目录，并让根路径返回页面',
'from pathlib import Path
from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles

BASE_DIR = Path(__file__).resolve().parent

app = FastAPI()
app.mount("/static", StaticFiles(directory=BASE_DIR / "static"), name="static")

@app.get("/", response_class=HTMLResponse)
def index():
    return """
    <html>
      <head><link rel="stylesheet" href="/static/site.css"></head>
      <body><h1>FastAPI 静态文件</h1>
      <img src="/static/logo.png" alt="logo"></body>
    </html>
    """'
FROM lesson WHERE slug = 'fa-static-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'目录必须存在，否则启动时直接抛 RuntimeError；用 Path(__file__).parent 拼绝对路径可以避免「在项目根目录启动能用、换目录就 404」。挂载用的是 mount 而不是路由装饰器，它把一个子应用挂在某个前缀下，前缀之后的路由全部交给 StaticFiles 处理。因此挂载点不要写成根路径：app.mount("/", ...) 会把所有未匹配的请求都吃掉，包括你后来加的接口，表现为新接口突然 404。'
FROM lesson WHERE slug = 'fa-static-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '静态文件的三种用法',
'| 场景 | 写法 | 说明 |
| --- | --- | --- |
| 独立静态目录 | mount("/static", StaticFiles(directory="static")) | 最常用 |
| 直接提供单页应用 | mount("/", StaticFiles(directory="dist", html=True)) | 未匹配路径回落到 index.html |
| 提供单个文件 | FileResponse("robots.txt") | 需要单独控制响应头 |
| 下载文件 | FileResponse(path, filename="x.pdf") | 触发浏览器下载 |
| 目录不可写 | 用只读账号或只读挂载 | 容器里常见 |

注意：html=True 只影响「目录索引」与「找不到文件时回落到 index.html」，不会帮你处理前端路由以外的接口路径。'
FROM lesson WHERE slug = 'fa-static-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '带版本号的静态资源与自定义缓存头',
'import time
from pathlib import Path
from fastapi import FastAPI, Request
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles

BASE_DIR = Path(__file__).resolve().parent
app = FastAPI()
app.mount("/static", StaticFiles(directory=BASE_DIR / "static"), name="static")

@app.get("/download/{name}")
def download(name: str):
    path = (BASE_DIR / "static" / name).resolve()
    if BASE_DIR not in path.parents:
        return {"error": "非法路径"}
    return FileResponse(path, filename=name,
                        headers={"Cache-Control": "public, max-age=86400"})

@app.get("/versioned")
def versioned(request: Request):
    return {"css": "/static/site.css?v=" + str(int(time.time()))}'
FROM lesson WHERE slug = 'fa-static-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '静态文件的五个坑',
'① 挂载目录不存在，启动即报错，看起来很吓人其实只是路径写错。② 把 mount("/") 写在接口之前，接口全被静态文件接管。③ 自己拼路径提供下载，没做前缀校验，攻击者用两点加斜杠读走配置文件。④ 静态资源没做版本号，改完 CSS 用户看到的还是旧样式。⑤ 把上传目录直接挂成静态目录，用户上传的 HTML 被当页面执行，形成存储型 XSS。'
FROM lesson WHERE slug = 'fa-static-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 建一个 static 目录放 site.css 与一张图片，确认页面能正确加载样式与图片。② 请求 /static/../main.py，确认 StaticFiles 拒绝目录穿越。③ 故意把 mount 改成根路径并放在接口之前，观察接口是否还能访问。④ 给静态资源加上 ?v= 时间戳，改一次 CSS 验证浏览器是否立即拿到新版本。'
FROM lesson WHERE slug = 'fa-static-files';

-- ---------- 6-2 安全认证 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'认证回答「你是谁」，授权回答「你能做什么」。HTTP 是无状态的，所以每次请求都要自带凭证：常见做法是登录换一个带签名的 token（JWT），之后的请求放在 Authorization 头里。服务端只校验签名与过期时间，不查会话表，这样水平扩展很方便；代价是 token 签发后无法立刻作废，需要额外的黑名单或短有效期加刷新机制。'
FROM lesson WHERE slug = 'fa-security';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '登录换 token，再用依赖保护接口',
'from datetime import datetime, timedelta, timezone

import jwt
from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm

SECRET = "dev-secret-change-me"
ALGO = "HS256"
app = FastAPI()
oauth2 = OAuth2PasswordBearer(tokenUrl="/token")

FAKE_USERS = {"zhangsan": {"password": "123456", "role": "user"}}

@app.post("/token")
def login(form: OAuth2PasswordRequestForm = Depends()):
    user = FAKE_USERS.get(form.username)
    if not user or user["password"] != form.password:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED,
                            detail="用户名或密码错误")
    payload = {"sub": form.username, "role": user["role"],
               "exp": datetime.now(timezone.utc) + timedelta(minutes=30)}
    return {"access_token": jwt.encode(payload, SECRET, algorithm=ALGO),
            "token_type": "bearer"}

def current_user(token: str = Depends(oauth2)) -> dict:
    try:
        payload = jwt.decode(token, SECRET, algorithms=[ALGO])
    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="登录已过期")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="无效的 token")
    return {"username": payload["sub"], "role": payload["role"]}

@app.get("/me")
def me(user: dict = Depends(current_user)):
    return user'
FROM lesson WHERE slug = 'fa-security';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'OAuth2PasswordBearer 只做两件事：从 Authorization 头里取出 Bearer token，以及在文档页生成一个 Authorize 按钮。真正的校验在 current_user 里完成，它是依赖，所以任何接口只要声明 user: dict = Depends(current_user) 就自动受保护。decode 必须显式指定 algorithms，否则旧版本库会报错；exp 用 UTC 时间戳，本地时间会差 8 小时导致刚签发就过期。示例里用了明文密码，仅为突出流程，真实项目必须存哈希（bcrypt 或 argon2），并且把 SECRET 放进环境变量。'
FROM lesson WHERE slug = 'fa-security';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '四种常见认证方式对比',
'| 方式 | 凭证存放 | 优点 | 缺点 |
| --- | --- | --- | --- |
| Session 加 Cookie | 服务端会话表 + Cookie | 可随时踢人 | 需要共享存储，跨域麻烦 |
| JWT | 客户端保存 token | 无状态、易扩展 | 无法即时失效 |
| API Key | 请求头固定值 | 简单，适合服务间 | 泄露后风险大，难轮换 |
| OAuth2 授权码 | 第三方发放 token | 可代第三方授权 | 流程复杂 |

选择建议：面向浏览器的站点用 HttpOnly Cookie 存 token 更安全；面向移动端或第三方开放接口用 Bearer token。'
FROM lesson WHERE slug = 'fa-security';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '密码哈希与角色校验依赖',
'from fastapi import Depends, HTTPException
from passlib.context import CryptContext

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def hash_password(raw: str) -> str:
    return pwd_context.hash(raw)

def verify_password(raw: str, hashed: str) -> bool:
    return pwd_context.verify(raw, hashed)

def require_admin(user: dict = Depends(current_user)) -> dict:
    if user["role"] != "admin":
        raise HTTPException(status_code=403, detail="需要管理员权限")
    return user

@app.delete("/books/{book_id}")
def delete_book(book_id: int, admin: dict = Depends(require_admin)):
    return {"deleted": book_id, "by": admin["username"]}'
FROM lesson WHERE slug = 'fa-security';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '认证相关的五个坑',
'① 明文存密码，库一泄露等于全部账号泄露；即使加盐哈希也不能用 md5 这类快速算法。② SECRET 硬编码并提交到仓库，任何人都能伪造 token。③ token 有效期设成 30 天又不做刷新，泄露后长期有效。④ 只在前端判断角色，后端接口不校验，改个请求就能删数据。⑤ 把 token 放在 localStorage，遇到 XSS 直接被读走；浏览器场景优先 HttpOnly Cookie。'
FROM lesson WHERE slug = 'fa-security';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 /token 拿到 token，再用 curl -H "Authorization: Bearer 你的token" 请求 /me。② 把 exp 改成已过去的时间，确认返回 401 且提示「登录已过期」。③ 把 SECRET 改掉但不重新签发，验证旧 token 立即失效。④ 用 require_admin 保护删除接口，用普通用户 token 请求一次，确认返回 403 而不是 401。'
FROM lesson WHERE slug = 'fa-security';

-- ---------- 6-3 测试 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'TestClient 让我们在进程内直接调用应用，不用起服务器、不用挑端口，速度比真实 HTTP 快一个数量级。它基于 httpx，会自动处理生命周期事件与异常。测试要覆盖的重点不是「框架能跑」，而是「我的规则对不对」：状态码、错误结构、边界条件、权限分支。'
FROM lesson WHERE slug = 'fa-testing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'tests/test_books.py：三个最基本的断言',
'from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_health():
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json() == {"status": "ok"}

def test_get_missing_book():
    resp = client.get("/books/999")
    assert resp.status_code == 404
    assert resp.json()["detail"] == "书不存在"

def test_create_book_validation():
    resp = client.post("/books", json={"title": ""})
    assert resp.status_code == 422
    assert resp.json()["detail"][0]["loc"][-1] == "title"'
FROM lesson WHERE slug = 'fa-testing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'client.post 的 json 参数会自动序列化并带上 Content-Type，比手写 data 更省心。断言状态码之后一定要断言响应体的关键字段，否则接口返回 200 但内容是错的，测试照样通过。每个 test_ 函数独立运行，不要依赖上一个用例产生的数据——测试执行顺序不保证，并行跑更容易暴露这种耦合。需要准备数据时用 fixture，需要清理时用 yield fixture。'
FROM lesson WHERE slug = 'fa-testing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '测试要覆盖的六类场景',
'| 场景 | 断言什么 | 说明 |
| --- | --- | --- |
| 正常路径 | 200 与关键字段 | 最容易写也最容易漏细节 |
| 参数缺失 | 422 与 loc | 确认错误定位到字段 |
| 业务冲突 | 409 与错误码 | 如书名重复 |
| 权限不足 | 401 与 403 | 未登录与无权限分开 |
| 边界值 | 最大最小长度 | 恰好等于上限要能过 |
| 异常兜底 | 500 结构不泄露堆栈 | 用假依赖触发 |

补充：外部依赖（支付、邮件、第三方 API）一律用 dependency_overrides 换成假实现，测试不碰真实网络。'
FROM lesson WHERE slug = 'fa-testing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '用 fixture 隔离数据库与依赖替换',
'import pytest
from fastapi.testclient import TestClient
from main import app, get_db

@pytest.fixture()
def client():
    app.dependency_overrides[get_db] = lambda: FakeSession()
    with TestClient(app) as c:
        yield c
    app.dependency_overrides.clear()

@pytest.mark.parametrize("book_id,expected", [(1, 200), (999, 404), (0, 422)])
def test_get_book(client, book_id, expected):
    assert client.get("/books/" + str(book_id)).status_code == expected

def test_admin_only(client):
    resp = client.delete("/books/1")
    assert resp.status_code == 401'
FROM lesson WHERE slug = 'fa-testing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '测试里的五个坑',
'① 测试连真实数据库且不清理，跑第二遍就因主键冲突失败。② 用例之间共享全局变量，单独跑通过、一起跑失败。③ 只断言状态码不断言响应体，字段拼错也发现不了。④ 用 with TestClient(app) 之外的方式创建客户端，启动事件没执行，初始化数据缺失。⑤ 测完不 clear dependency_overrides，后续用例拿到假实现，排查很久才发现是测试互相污染。'
FROM lesson WHERE slug = 'fa-testing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 建 tests 目录与 test_books.py，运行 pytest -q 看结果。② 加一个参数化用例覆盖 book_id 的 0、1、999 三个值。③ 用 dependency_overrides 把鉴权依赖换成固定管理员，验证删除接口在「已登录」下的行为。④ 故意把断言写错，确认测试会失败——能失败的测试才有价值。'
FROM lesson WHERE slug = 'fa-testing';

-- ---------- 6-4 数据库集成 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'FastAPI 不绑定 ORM，但生态里最常用的是 SQLAlchemy。集成要点只有三条：用 engine 管理连接池、用依赖注入提供会话、在请求结束前提交或回滚。会话不是线程安全的，绝不能做成全局单例；每个请求一个会话，用完关闭，这才是正确的生命周期。'
FROM lesson WHERE slug = 'fa-database';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'engine、会话工厂与依赖',
'from collections.abc import Generator

from fastapi import Depends, FastAPI
from sqlalchemy import create_engine, text
from sqlalchemy.orm import Session, sessionmaker

DATABASE_URL = "sqlite:///./data/app.db"
engine = create_engine(DATABASE_URL, pool_pre_ping=True,
                       connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(bind=engine, autoflush=False, expire_on_commit=False)

def get_db() -> Generator[Session, None, None]:
    db = SessionLocal()
    try:
        yield db
        db.commit()
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()

app = FastAPI()

@app.get("/ping-db")
def ping_db(db: Session = Depends(get_db)):
    return {"one": db.execute(text("SELECT 1")).scalar()}'
FROM lesson WHERE slug = 'fa-database';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'yield 之前是准备，之后是收尾：正常结束时提交，异常时回滚，最后一定关闭。把 commit 放在这里的好处是接口函数只管业务，不用每处都写。check_same_thread=False 是 SQLite 特有的，因为 FastAPI 会把同步函数丢到线程池，连接会跨线程使用；换成 PostgreSQL 或 MySQL 时不需要这个参数。pool_pre_ping=True 让连接在使用前先探活，避免数据库重启后第一个请求必然失败。'
FROM lesson WHERE slug = 'fa-database';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'engine 的关键参数',
'| 参数 | 作用 | 建议值 |
| --- | --- | --- |
| pool_size | 常驻连接数 | 按并发与数据库上限定 |
| max_overflow | 超出后临时连接数 | 5 到 10 |
| pool_timeout | 取连接的等待秒数 | 30 |
| pool_recycle | 连接回收秒数 | 小于数据库的 wait_timeout |
| pool_pre_ping | 用前探活 | 开启 |
| echo | 打印 SQL | 仅开发期开启 |
| future | 使用 2.0 风格 | 默认已开启 |

提醒：pool_size 乘以进程数不能超过数据库的最大连接数，开了 4 个 worker 就要把单进程池子调小。'
FROM lesson WHERE slug = 'fa-database';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '分页查询与事务边界',
'from fastapi import Depends, FastAPI, HTTPException
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from models import Book
from db import get_db

app = FastAPI()

@app.get("/books")
def list_books(page: int = 1, size: int = 20, db: Session = Depends(get_db)):
    total = db.scalar(select(func.count()).select_from(Book))
    rows = db.scalars(
        select(Book).order_by(Book.id.desc()).offset((page - 1) * size).limit(size)
    ).all()
    return {"total": total, "items": [{"id": b.id, "title": b.title} for b in rows]}

@app.post("/books/{book_id}/borrow")
def borrow(book_id: int, db: Session = Depends(get_db)):
    book = db.get(Book, book_id)
    if book is None:
        raise HTTPException(status_code=404, detail="书不存在")
    if book.stock <= 0:
        raise HTTPException(status_code=409, detail="库存不足")
    book.stock -= 1
    return {"book_id": book_id, "stock": book.stock}'
FROM lesson WHERE slug = 'fa-database';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '数据库集成的五个坑',
'① 把 Session 做成模块级单例，多线程下报连接已被关闭或数据错乱。② 在接口里手动 commit 之后又修改对象，触发自动 flush，出现意外更新。③ 循环里逐条查询关联数据（N+1），一百条记录发一百零一次 SQL。④ 把 async def 与同步驱动混用，事件循环被阻塞，并发一高全部超时。⑤ 事务太短或太长：每个小查询各提交一次，业务失败时数据已经写进去了。'
FROM lesson WHERE slug = 'fa-database';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 跑通 /ping-db，确认连接池与依赖都正常。② 给 list_books 加一个按标题模糊搜索的参数，用 ilike 实现。③ 制造一次「库存不足」的请求，确认事务回滚后库存没被改动。④ 打开 echo=True，观察一次分页请求实际发了哪几条 SQL，找出可以合并的查询。'
FROM lesson WHERE slug = 'fa-database';
