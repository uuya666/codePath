-- 「FastAPI 后端开发」第 2 批：第 3~4 章共 9 节（参数与数据校验、响应与文件）。
-- 幂等：课时按 (course, slug) 判重；内容块插入前按 slug 清空。

-- ============================================================
-- 一、9 节课时记录
-- ============================================================

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-path-params', '路径参数：把资源标识写进 URL', 1,
       'https://fastapi.tiangolo.com/tutorial/path-params/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数与数据校验'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-path-params');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-query-params', '查询参数：筛选、排序与分页的入口', 2,
       'https://fastapi.tiangolo.com/tutorial/query-params/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数与数据校验'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-query-params');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-body', '请求体：用 Pydantic 模型接收数据', 3,
       'https://fastapi.tiangolo.com/tutorial/body/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数与数据校验'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-body');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-query-validation', '查询参数校验：Query 的约束与别名', 4,
       'https://fastapi.tiangolo.com/tutorial/query-params-str-validations/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数与数据校验'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-query-validation');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-path-numeric-validation', '路径参数数值校验：Path 的边界约束', 5,
       'https://fastapi.tiangolo.com/tutorial/path-params-numeric-validations/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数与数据校验'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-path-numeric-validation');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-body-nested', '请求体字段与嵌套模型', 6,
       'https://fastapi.tiangolo.com/tutorial/body-nested-models/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '参数与数据校验'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-body-nested');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-response-model', '响应模型：控制返回什么、藏起什么', 1,
       'https://fastapi.tiangolo.com/tutorial/response-model/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '响应与文件'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-response-model');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-status-code', '响应状态码：让客户端一眼看懂结果', 2,
       'https://fastapi.tiangolo.com/tutorial/response-status-code/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '响应与文件'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-status-code');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-file-upload', '文件上传：UploadFile 与多文件表单', 3,
       'https://fastapi.tiangolo.com/tutorial/request-files/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '响应与文件'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-file-upload');

-- ============================================================
-- 二、第 3 章正文
-- ============================================================

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('fa-path-params', 'fa-query-params', 'fa-body',
         'fa-query-validation', 'fa-path-numeric-validation', 'fa-body-nested',
         'fa-response-model', 'fa-status-code', 'fa-file-upload')
);

-- ---------- 3-1 路径参数 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'路径参数是 URL 里那一段会变的标识，比如 /users/42 里的 42。它描述「哪个资源」，所以必须能唯一定位，不能省略。FastAPI 靠函数参数名与路径里的占位符同名来绑定，靠类型注解做转换：写成 int 就把 42 转成整数，写错成 abc 直接返回 422，函数根本不会被调用。'
FROM lesson WHERE slug = 'fa-path-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '字符串、整数与枚举三种路径参数',
'from enum import Enum
from fastapi import FastAPI

app = FastAPI()

class BookKind(str, Enum):
    paper = "paper"
    ebook = "ebook"
    audio = "audio"

@app.get("/books/{book_id}")
def get_book(book_id: int):
    return {"book_id": book_id, "type": type(book_id).__name__}

@app.get("/authors/{name}")
def get_author(name: str):
    return {"author": name}

@app.get("/books/kind/{kind}")
def books_by_kind(kind: BookKind):
    return {"kind": kind, "allowed": [k.value for k in BookKind]}'
FROM lesson WHERE slug = 'fa-path-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'get_book 收到的 book_id 已经是 int，不需要 int(book_id)，也不需要处理 ValueError——转换失败由框架返回 422。枚举参数会让文档出现一个下拉框，值只能从三个里选，传别的值也是 422，这比手写 if 判断干净得多。注意 /books/kind/{kind} 这类更具体的路径必须写在 /books/{book_id} 之前；否则 kind 会被当成 book_id 去转 int，返回的是 422 而不是预期的结果。路径参数没有默认值，也不能写成可选，因为 URL 里没有这一段就匹配不到这条路由。'
FROM lesson WHERE slug = 'fa-path-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '参数从哪来，由声明位置决定',
'| 声明方式 | 数据来源 | 示例 |
| --- | --- | --- |
| 参数名出现在路径占位符里 | 路径段 | /books/{book_id} |
| 普通函数参数（未出现在路径） | 查询串 | ?skip=0 |
| 参数类型是 Pydantic 模型 | JSON 请求体 | POST 的 body |
| Header(...) | 请求头 | X-Token |
| Cookie(...) | Cookie | session |
| Form(...) | 表单字段 | HTML 表单 |
| File(...) 或 UploadFile | 上传文件 | multipart |

规律：FastAPI 只看「声明」，不看名字习惯。想让 book_id 从请求头来，就必须显式写 Header()，否则它会被当成查询参数。'
FROM lesson WHERE slug = 'fa-path-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '路径里带斜杠：文件下载与多段路径',
'from fastapi import FastAPI, Path

app = FastAPI()

@app.get("/files/{file_path:path}")
def read_file(file_path: str = Path(description="相对路径，可包含斜杠")):
    return {"path": file_path}

@app.get("/users/{user_id}/books/{book_id}")
def user_book(user_id: int, book_id: int):
    return {"user_id": user_id, "book_id": book_id}'
FROM lesson WHERE slug = 'fa-path-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '路径参数的五个坑',
'① 用 {id} 占位却把参数写成 item_id，启动直接报错，报错信息里会说缺少参数。② 把固定路径写在通配路径后面，固定路径永远访问不到。③ 用字符串接收数字再自己 int()，多写一层 try/except 且错误码不统一。④ 路径参数里塞查询语义（如 /books?sort=asc 写成 /books/sort/asc），分页筛选就没法组合。⑤ 直接把用户传来的路径拼到磁盘路径上做文件读取，攻击者用两点加斜杠就能读到系统文件，必须做白名单校验。'
FROM lesson WHERE slug = 'fa-path-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 实现 GET /books/{book_id}，分别请求 /books/42 和 /books/abc，把两次响应的状态码与 detail 结构对比。② 加一个枚举参数 kind，故意传 pdf，观察 422 里 ctx 字段给出的可选值。③ 实现 /files/{file_path:path} 并请求 /files/a/b/c.txt，确认 file_path 收到完整的三段。④ 把固定路径 /books/latest 放到通配路径之后，请求它并记录实际状态码，解释原因。'
FROM lesson WHERE slug = 'fa-path-params';

-- ---------- 3-2 查询参数 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'查询参数写在问号后面，用 & 分隔，负责「怎么取」而不是「取哪个」：分页、排序、筛选、关键字搜索都属于它。FastAPI 的规则很简单——函数参数只要没出现在路径占位符里，就自动当成查询参数；给了默认值就是可选，不给默认值就是必填，缺了就返回 422。'
FROM lesson WHERE slug = 'fa-query-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '分页、可选筛选与多值参数',
'from fastapi import FastAPI, Query

app = FastAPI()

BOOKS = [
    {"id": 1, "title": "流畅的 Python", "tag": "python"},
    {"id": 2, "title": "深入理解计算机系统", "tag": "cs"},
    {"id": 3, "title": "Python 编程", "tag": "python"},
]

@app.get("/books")
def list_books(skip: int = 0, limit: int = 2,
               tag: str | None = None,
               tags: list[str] = Query(default=[])):
    items = BOOKS
    if tag:
        items = [b for b in items if b["tag"] == tag]
    if tags:
        items = [b for b in items if b["tag"] in tags]
    return {"total": len(items), "items": items[skip: skip + limit]}'
FROM lesson WHERE slug = 'fa-query-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'skip 和 limit 有默认值，所以不传也能访问；tag 写成 str 或 None 并给默认值 None，表示「可以不传」。tags 用 list[str] 声明，就能接收 ?tags=python&tags=cs 这种重复出现的参数，这是实现多选筛选的标准做法。布尔参数同样靠类型注解：传 ?only_free=true、?only_free=1、?only_free=on 都会被识别成 True，传 no 就是 False，而传 abc 会得到 422。要注意 None 与空字符串的区别：?tag= 传的是空串而不是未传，如果业务上空串应该等同于未传，就得自己 strip 后再判断。'
FROM lesson WHERE slug = 'fa-query-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '查询串到 Python 类型的转换规则',
'| 声明类型 | 传什么算合法 | 说明 |
| --- | --- | --- |
| int | 42、-7 | 小数与字母都报 422 |
| float | 3.14、42 | 自动从整数提升 |
| bool | true、false、1、0、on、off、yes、no | 大小写不敏感 |
| str | 任意文本 | 空串也算有值 |
| datetime | 2026-12-01T10:00:00 | ISO 8601 格式 |
| list[str] | 同名参数重复出现 | 也支持逗号分隔需自行 split |
| Enum | 枚举值之一 | 文档给下拉框 |
| UUID | 标准 UUID 字符串 | 校验格式 |

提示：不要把布尔查询参数声明成 str 再自己判断字符串，框架的布尔转换比手写 if 更严格，出错也更容易定位。'
FROM lesson WHERE slug = 'fa-query-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '排序白名单与多字段筛选（避免 SQL 注入式拼接）',
'from fastapi import FastAPI, HTTPException, Query

app = FastAPI()

SORTABLE = {"id", "title", "created_at"}

@app.get("/books/search")
def search(q: str = "", sort: str = "id", order: str = "asc",
           page: int = 1, size: int = 20):
    if sort not in SORTABLE:
        raise HTTPException(status_code=400, detail="不支持的排序字段：" + sort)
    if order not in {"asc", "desc"}:
        raise HTTPException(status_code=400, detail="order 只能是 asc 或 desc")
    if size > 100:
        raise HTTPException(status_code=400, detail="size 最大 100")
    return {"q": q, "sort": sort, "order": order,
            "offset": (page - 1) * size, "size": size}'
FROM lesson WHERE slug = 'fa-query-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '查询参数的五个坑',
'① 把排序字段直接拼进 SQL，等于把注入入口交给前端，必须走白名单映射。② limit 不设上限，一个 ?limit=1000000 就能把数据库拖垮。③ 用 page 从 0 开始又按 1 开始算 offset，前端翻页总差一页。④ 必填查询参数忘了给默认值，前端不传就是 422，误以为是后端崩了。⑤ 把敏感信息（token、密码）放查询串，会留在访问日志、浏览器历史与 Referer 里。'
FROM lesson WHERE slug = 'fa-query-params';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 请求 /books?tags=python&tags=cs，确认多值参数被正确解析成列表。② 去掉 tag 的默认值，只留 str 注解，再请求不带参数，观察 422 的报错内容。③ 给 search 加上 q 的长度校验（自己写 if 判断即可），超过 50 个字符返回 400。④ 用 curl 请求 ?limit=500，记录当前行为，再把它改成「超过 100 自动截断为 100」，比较两种设计对调用方的友好程度。'
FROM lesson WHERE slug = 'fa-query-params';

-- ---------- 3-3 请求体 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'请求体用来传「要写入的数据」，只在使用 POST、PUT、PATCH 时才有。它不在 URL 里，可以承载嵌套结构和较长内容。FastAPI 里声明请求体的方式是：把参数类型写成一个 Pydantic 模型。一旦这样写，框架就从 JSON 里解析，而不是从查询串或路径里取。'
FROM lesson WHERE slug = 'fa-body';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '单个模型、模型加路径参数、多个 body 参数',
'from fastapi import Body, FastAPI
from pydantic import BaseModel

app = FastAPI()

class Book(BaseModel):
    title: str
    price: float

class Review(BaseModel):
    score: int
    comment: str = ""

@app.put("/books/{book_id}")
def update_book(book_id: int, book: Book):
    return {"book_id": book_id, "book": book}

@app.post("/books/{book_id}/review")
def add_review(book_id: int, review: Review, notify: bool = False):
    return {"book_id": book_id, "review": review, "notify": notify}

@app.post("/books/{book_id}/extra")
def extra(book: Book, review: Review,
          note: str = Body(default="", embed=True)):
    return {"book": book, "review": review, "note": note}'
FROM lesson WHERE slug = 'fa-body';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'规则是「一个模型时，整个请求体就是这个模型；多个模型时，请求体变成顶层对象，键名就是参数名」。所以 extra 接口期望的 JSON 是 {"book": {...}, "review": {...}, "note": "..."}。带默认值的普通类型参数（如 notify: bool = False）默认仍被当成查询参数，如果希望它也在请求体里，要用 Body() 显式声明，并用 embed=True 让它成为顶层的一个键而不是整个 body。这种混合声明很容易让人困惑，实际项目里更推荐「一个接口只收一个模型」，把附加字段放进模型里。'
FROM lesson WHERE slug = 'fa-body';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '请求体的四种声明方式',
'| 声明 | 期望的 JSON 形状 | 适用场景 |
| --- | --- | --- |
| book: Book | 模型本身 | 最常见的创建、更新 |
| book: Book, review: Review | 两个键各对一个模型 | 一次提交多块数据 |
| item: Book = Body(embed=True) | {"item": {...}} | 想给 body 包一层键名 |
| items: list[Book] | 顶层是数组 | 批量导入 |
| payload: dict | 任意 JSON | 结构不固定的透传 |
| raw: bytes = Body() | 原始字节 | 校验签名、转发 |

注意：body 参数不能有默认值 None 再指望它可选，要么必填，要么用 Optional 模型并处理 None 分支。'
FROM lesson WHERE slug = 'fa-body';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '路径、查询、请求体三种参数混在一个接口里',
'from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI()

class BookUpdate(BaseModel):
    title: str | None = None
    price: float | None = Field(default=None, gt=0)

@app.patch("/books/{book_id}")
def patch_book(book_id: int, book: BookUpdate, dry_run: bool = False):
    # book_id 来自路径，dry_run 来自查询串，book 来自 JSON 请求体
    changed = book.model_dump(exclude_unset=True)
    return {"book_id": book_id, "dry_run": dry_run, "changed": changed}'
FROM lesson WHERE slug = 'fa-body';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '请求体的五个坑',
'① 用 GET 发请求体，很多代理和缓存会直接丢掉 body，规范也不鼓励这么做。② Content-Type 没写 application/json，框架收不到 body，返回 422 且提示缺少字段。③ 模型字段全写成必填，做局部更新时前端必须回传全部字段，容易覆盖掉未展示的字段。④ 传了模型里没有的字段，默认被静默忽略，前端以为保存成功。⑤ 请求体嵌套过深且没有大小限制，一个几十兆的 JSON 就能把内存打满，网关层要限制 body 大小。'
FROM lesson WHERE slug = 'fa-body';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 给 update_book 发一个缺少 price 的 JSON，把 422 的 detail 数组打印出来，指出 loc 的第一个元素是什么。② 给 extra 接口按 {"book": ..., "review": ..., "note": "ok"} 的形状发请求，确认三个参数都拿到值。③ 把 patch_book 的 dry_run 改成 Body 参数，观察请求体形状的变化。④ 用 curl 故意不写 Content-Type 头，记录响应，理解「没有内容类型就没有请求体」这句话。'
FROM lesson WHERE slug = 'fa-body';

-- ---------- 3-4 查询参数校验 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'类型注解只能保证「是字符串」或「是整数」，管不了「长度」「格式」「取值范围」。这些约束用 Query 声明：它和默认值一起出现在参数位置，既参与校验，也参与文档生成。现代写法推荐用 Annotated，把注解与校验分开写，可读性更好，也方便复用。'
FROM lesson WHERE slug = 'fa-query-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '两种等价写法与各自的校验效果',
'from typing import Annotated
from fastapi import FastAPI, Query

app = FastAPI()

# 老写法：默认值放在 Query 里
@app.get("/old")
def old(q: str = Query(default="", min_length=2, max_length=20)):
    return {"q": q}

# 新写法：默认值放在参数上，约束放在 Annotated 里
@app.get("/new")
def new(q: Annotated[str, Query(min_length=2, max_length=20)] = ""):
    return {"q": q}

@app.get("/code")
def code(q: Annotated[str, Query(pattern="^[A-Z]{2}[0-9]{3}$")] = "AB123"):
    return {"q": q}'
FROM lesson WHERE slug = 'fa-query-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'两种写法效果完全一样，区别只在可读性与复用：Annotated 可以把「带校验的字符串」抽成一个类型别名，在多个接口里复用。pattern 用的是正则，而且默认是「整串匹配」，不需要自己加首尾锚点。校验失败时的响应是 422，detail 里能定位到具体是哪个查询参数、违反了哪条约束（type 字段会给出 string_too_short、string_pattern_mismatch 这类机器可读的原因）。如果希望不合法时返回 400 而不是 422，需要在全局异常处理器里改写，这一点后面错误处理那一节会讲。'
FROM lesson WHERE slug = 'fa-query-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Query 上最常用的参数',
'| 参数 | 作用 | 备注 |
| --- | --- | --- |
| min_length | 字符串最短长度 | 对 list 表示最少元素数 |
| max_length | 字符串最长长度 | 同上 |
| pattern | 正则约束 | 整串匹配，不用写锚点 |
| ge / gt | 大于等于 / 大于 | 数值 |
| le / lt | 小于等于 / 小于 | 数值 |
| alias | 对外暴露的参数名 | 常用于驼峰或短名 |
| description | 文档说明 | 显示在 Swagger |
| deprecated | 标记废弃 | 文档上划横线 |
| include_in_schema | 是否出现在文档 | 内部参数用 |

提示：alias 对内是下划线、对外是驼峰时很有用，但要注意校验失败时 detail 里显示的是 alias 而不是 Python 变量名。'
FROM lesson WHERE slug = 'fa-query-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '别名、列表长度与组合校验',
'from typing import Annotated
from fastapi import FastAPI, Query

app = FastAPI()

PageSize = Annotated[int, Query(ge=1, le=100, description="每页条数，1~100")]

@app.get("/search")
def search(
    keyword: Annotated[str, Query(alias="q", min_length=1, max_length=50)] = "",
    size: PageSize = 20,
    tags: Annotated[list[str], Query(min_length=0, max_length=5)] = [],
):
    return {"keyword": keyword, "size": size, "tags": tags}'
FROM lesson WHERE slug = 'fa-query-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '校验相关的五个坑',
'① 把默认值同时写在 Query() 和参数上，两处冲突时行为难以预料，只写一处。② 用 pattern 却写成了「包含」语义，实际是整串匹配，导致带前缀的合法值被拒。③ 对 int 用 min_length，启动时报错：该约束不适用于数值类型，应该用 ge。④ 想用 Query 校验请求体字段，结果它成了查询参数，请求体字段要用 Field。⑤ 校验失败返回 422，前端却按 400 处理，联调时一直以为请求没发出去。'
FROM lesson WHERE slug = 'fa-query-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 请求 /old?q=a 与 /old?q=abcdefghijklmnopqrstuvwxyz，分别记录 422 的 type 字段。② 把 pattern 改成只允许小写字母加数字，验证 AB123 被拒、ab123 通过。③ 给 search 的 tags 传 6 个值，观察 422 提示的是长度超限。④ 把 PageSize 这个类型别名用到第二个接口上，确认约束同时生效，体会一次定义多处复用的好处。'
FROM lesson WHERE slug = 'fa-query-validation';

-- ---------- 3-5 路径参数数值校验 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'路径参数也能加数值约束，但只能用 Path 而不是 Query，因为路径参数天生必填、没有默认值。常见需求是「ID 必须是正整数」「页码不能超过上限」，把它们写成约束比在函数里写 if 更早失败，也更早暴露给调用方。'
FROM lesson WHERE slug = 'fa-path-numeric-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '给路径参数加边界',
'from typing import Annotated
from fastapi import FastAPI, Path

app = FastAPI()

@app.get("/books/{book_id}")
def get_book(book_id: Annotated[int, Path(ge=1, le=100000, description="书籍 ID")]):
    return {"book_id": book_id}

@app.get("/books/{book_id}/score/{score}")
def rate(book_id: Annotated[int, Path(ge=1)],
         score: Annotated[float, Path(gt=0, le=5)]):
    return {"book_id": book_id, "score": score}'
FROM lesson WHERE slug = 'fa-path-numeric-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'写 ge=1 之后，/books/0 和 /books/-3 都会在进入函数前被拦下，返回 422，函数体里不需要再判断。评分用 float 并限定 gt=0、le=5，/books/1/score/4.5 通过，6 和 0 都被拒。这里有个容易混淆的点：422 表示「参数格式或范围不合法」，404 表示「格式合法但这个资源不存在」。所以 /books/999999 不该靠 le 限制来返回 422，而应该在函数里查不到时 raise HTTPException(404)，否则前端分不清「你传错了」和「东西没了」。'
FROM lesson WHERE slug = 'fa-path-numeric-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Path 与 Query 的差别',
'| 维度 | Path | Query |
| --- | --- | --- |
| 数据来源 | URL 路径段 | 问号后的键值 |
| 能否有默认值 | 不能，天生必填 | 可以有 |
| 常用约束 | ge、le、gt、lt、description | 长度、正则、范围、alias |
| 是否参与路由匹配 | 是，格式不符匹配不到 | 否 |
| 典型用途 | 资源 ID、页码段 | 分页、排序、筛选 |

补充：路径参数类型写错（如 int 位置传 abc）时，路由仍然匹配成功，但参数解析失败，返回的是 422 而不是 404。'
FROM lesson WHERE slug = 'fa-path-numeric-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '路径与查询同时校验，并统一错误提示',
'from typing import Annotated
from fastapi import FastAPI, Path, Query

app = FastAPI()

@app.get("/users/{user_id}/orders")
def user_orders(
    user_id: Annotated[int, Path(ge=1, description="用户 ID")],
    page: Annotated[int, Query(ge=1, le=500)] = 1,
    size: Annotated[int, Query(ge=1, le=100)] = 20,
):
    offset = (page - 1) * size
    return {"user_id": user_id, "offset": offset, "size": size}'
FROM lesson WHERE slug = 'fa-path-numeric-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '数值校验的五个坑',
'① 路径参数用 Query 加约束，启动时不报错但约束不生效，因为它是路径参数。② 用 le 限制 ID 上限，把「不存在」写成了「参数非法」，前端无法区分 404 与 422。③ 对 int 用 min_length，直接启动失败。④ 分页用 page 与 size 但没限制 size，深翻页时数据库扫描量爆炸。⑤ 把 0 当作「全部」的约定值，与 ge=1 冲突，两套语义打架。'
FROM lesson WHERE slug = 'fa-path-numeric-validation';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 请求 /books/0、/books/-1、/books/100001，记录三次 422 的 msg 差异。② 请求 /books/1/score/4.5 与 /books/1/score/0，确认边界开闭区间符合预期。③ 把 score 改成 int，再传 4.5，观察是 422 还是被截断。④ 给 user_orders 加一个「page 超过 500 时返回 400 并提示最大页数」的分支，比较 422 与 400 在语义上的差别。'
FROM lesson WHERE slug = 'fa-path-numeric-validation';

-- ---------- 3-6 请求体字段与嵌套模型 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'真实请求体很少是扁平的：一个订单包含收货地址和若干明细，一篇文章包含作者信息和标签数组。Pydantic 用嵌套模型表达这种结构，校验会逐层深入，错误信息也能精确到「第几条明细的单价不合法」。这一节把字段级约束、嵌套结构、以及「部分更新」的建模方式一起理顺。'
FROM lesson WHERE slug = 'fa-body-nested';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '订单：嵌套对象 + 明细数组 + 字段约束',
'from pydantic import BaseModel, Field

class Address(BaseModel):
    city: str = Field(min_length=1, max_length=30)
    detail: str = Field(min_length=1, max_length=200)
    zipcode: str = Field(pattern="[0-9]{6}")

class OrderItem(BaseModel):
    sku: str
    price: float = Field(gt=0)
    qty: int = Field(ge=1, le=99)

class Order(BaseModel):
    user_id: int = Field(ge=1)
    address: Address
    items: list[OrderItem] = Field(min_length=1, max_length=50)
    remark: str = Field(default="", max_length=200)'
FROM lesson WHERE slug = 'fa-body-nested';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'items 上的 min_length 是「列表至少一个元素」，不是字符串长度——同一个约束名在不同类型上含义不同，这是 Pydantic 的设计。嵌套模型可以直接传 dict，Pydantic 会自动实例化，不必手动 Address(...)。校验失败时 loc 会是一条路径，例如 body、items、0、price 依次排列，正好对应「请求体里第 0 条明细的价格」，前端可以据此高亮到具体输入框。注意「校验通过」不等于「业务正确」：价格合计、库存、优惠券这些跨字段、跨表的判断仍然要写在接口层。'
FROM lesson WHERE slug = 'fa-body-nested';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Field 的常用参数',
'| 参数 | 作用 | 示例 |
| --- | --- | --- |
| default | 默认值 | Field(default=0) |
| default_factory | 可变默认值 | Field(default_factory=list) |
| gt / ge | 大于 / 大于等于 | Field(gt=0) |
| lt / le | 小于 / 小于等于 | Field(le=99) |
| min_length / max_length | 长度或元素个数 | Field(min_length=1) |
| pattern | 正则 | Field(pattern="[0-9]{6}") |
| description | 文档说明 | Field(description="单价") |
| alias | 对外字段名 | Field(alias="userName") |
| examples | 文档示例值 | Field(examples=[9.9]) |

提示：alias 生效后，模型内部仍用 Python 变量名访问，只有在出入 JSON 时按 alias 转换。'
FROM lesson WHERE slug = 'fa-body-nested';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '部分更新模型：所有字段可选，只提交要改的',
'from pydantic import BaseModel, Field

class OrderPatch(BaseModel):
    remark: str | None = Field(default=None, max_length=200)
    address: str | None = None
    priority: int | None = Field(default=None, ge=1, le=3)

patch = OrderPatch(priority=2)
print(patch.model_dump(exclude_unset=True))   # 只有 priority
print(patch.model_dump(exclude_none=True))    # 只有 priority
print(patch.model_dump())                     # 三个键都在，另两个是 None'
FROM lesson WHERE slug = 'fa-body-nested';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '嵌套模型的五个坑',
'① 把列表默认值写成 []，多个请求共享同一个列表，越用越脏。② 用 dict 嵌套代替子模型，深层字段没有校验，脏数据直接落库。③ 局部更新时用完整模型，前端没传的字段全变成 None，把已有数据清空。④ 只依赖模型校验，忘了业务规则（如总价必须等于明细之和），上线后出现脏账。⑤ 嵌套层级过深又没限制元素个数，一个超长数组让校验和序列化都变慢。'
FROM lesson WHERE slug = 'fa-body-nested';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 构造一个 items 为空数组的订单请求，把 422 的 loc 打印出来，确认指向 items 本身。② 把第 2 条明细的 price 传成 0，确认 loc 里带有下标 1。③ 给 Order 加一个 model_validator，校验「items 的 price 乘以 qty 之和不超过 10000」。④ 用 OrderPatch 模拟一次局部更新，分别打印 exclude_unset 与 exclude_none 的结果，说明两者在「显式传 null」时的差异。'
FROM lesson WHERE slug = 'fa-body-nested';

-- ---------- 4-1 响应模型 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'响应模型回答两个问题：这个接口返回哪些字段、每个字段是什么类型。它写在装饰器的 response_model 参数上，框架会把函数返回值按这个模型过滤和序列化——模型里没有的字段不会出现在响应里，类型不对会在开发期就报错。它是「别把密码哈希返回给前端」这类事故最省事的防线。'
FROM lesson WHERE slug = 'fa-response-model';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '输入模型与输出模型分开，藏起敏感字段',
'from fastapi import FastAPI
from pydantic import BaseModel, EmailStr

app = FastAPI()

class UserIn(BaseModel):
    username: str
    password: str
    email: EmailStr

class UserOut(BaseModel):
    username: str
    email: EmailStr

class UserInDB(UserIn):
    hashed_password: str

@app.post("/users", response_model=UserOut)
def create_user(user: UserIn):
    fake_db = UserInDB(**user.model_dump(),
                       hashed_password="hashed:" + user.password)
    return fake_db'
FROM lesson WHERE slug = 'fa-response-model';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'函数返回的是 UserInDB，里面带着 hashed_password 和明文 password，但响应里只有 username 和 email——因为 response_model 声明为 UserOut，框架按它裁剪。这不是「前端看不见」，而是「根本没有发出去」，抓包也抓不到。同时 /docs 里的响应示例也按 UserOut 生成，前端据此生成类型不会拿到不存在的字段。如果希望字段类型也被严格检查（比如返回了字符串但模型要求整数），Pydantic 会尝试转换，转不了就抛 500，这类错误在开发期就能发现。'
FROM lesson WHERE slug = 'fa-response-model';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'response_model 相关开关',
'| 参数 | 作用 | 使用场景 |
| --- | --- | --- |
| response_model | 声明输出模型 | 几乎每个接口都该写 |
| response_model_exclude_unset | 只返回显式赋值的字段 | 局部更新后的回显 |
| response_model_exclude_none | 去掉值为 null 的字段 | 前端不想处理 null |
| response_model_exclude | 排除指定字段 | 临时藏字段 |
| response_model_include | 只保留指定字段 | 精简响应 |
| response_model_by_alias | 是否用 alias 输出 | 默认 true |
| status_code | 成功状态码 | 见下一节 |

建议：优先用「定义一个新模型」而不是 exclude 参数，白名单比黑名单安全，改字段时不会漏。'
FROM lesson WHERE slug = 'fa-response-model';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '从 ORM 对象转模型：from_attributes 与分页响应',
'from fastapi import FastAPI
from pydantic import BaseModel, ConfigDict

app = FastAPI()

class BookOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    price: float

class Page(BaseModel):
    total: int
    items: list[BookOut]

class FakeBook:
    def __init__(self, id: int, title: str, price: float):
        self.id = id
        self.title = title
        self.price = price

@app.get("/books", response_model=Page)
def list_books():
    rows = [FakeBook(1, "流畅的 Python", 99.0), FakeBook(2, "Python 编程", 88.5)]
    return {"total": len(rows), "items": rows}'
FROM lesson WHERE slug = 'fa-response-model';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '响应模型的五个坑',
'① 直接 return ORM 对象又不声明 response_model，遇到懒加载字段或循环引用就序列化失败。② 用同一个模型做输入输出，把 is_admin 这类字段暴露出去。③ 用 exclude 黑名单藏字段，后来加了新敏感字段忘了同步，直接泄露。④ response_model 与函数返回类型注解不一致，文档和实际不一致，排查时非常费劲。⑤ 分页响应只返回数组，前端拿不到总数，只能靠「返回条数是否等于 size」猜有没有下一页。'
FROM lesson WHERE slug = 'fa-response-model';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把 create_user 的 response_model 去掉，观察响应里多了哪些字段，体会风险。② 加一个 BookOut 的列表接口，直接返回 ORM 风格对象，验证 from_attributes 的作用。③ 给 Page 模型加一个 page 字段并在接口里返回，确认嵌套模型的序列化正常。④ 用 response_model_exclude_none 对比不加时的差异，挑一个字段显式传 None 观察结果。'
FROM lesson WHERE slug = 'fa-response-model';

-- ---------- 4-2 响应状态码 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'状态码是接口契约的一部分：2xx 成功、3xx 重定向、4xx 调用方的问题、5xx 服务端的问题。FastAPI 默认成功返回 200，创建类接口应该显式声明 201，删除类接口声明 204。把状态码写对，前端和网关才能按语义处理，而不是靠解析 body 里的 success 字段猜。'
FROM lesson WHERE slug = 'fa-status-code';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '201、202、204 三种典型成功',
'from fastapi import FastAPI, Response, status

app = FastAPI()

@app.post("/books", status_code=status.HTTP_201_CREATED)
def create_book():
    return {"id": 1}

@app.post("/books/1/sync", status_code=status.HTTP_202_ACCEPTED)
def sync_book():
    return {"task_id": "job-1", "state": "queued"}

@app.delete("/books/1", status_code=status.HTTP_204_NO_CONTENT)
def delete_book():
    return None

@app.get("/custom")
def custom(response: Response):
    response.status_code = status.HTTP_206_PARTIAL_CONTENT
    return {"range": "0-99"}'
FROM lesson WHERE slug = 'fa-status-code';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'201 表示「已创建」，最好同时给出新资源的地址，用 Location 响应头或在 body 里返回 id 与 url。202 表示「已接受但还没处理完」，适合异步任务，要一并返回任务标识便于轮询。204 表示「成功但无内容」，此时绝对不能返回 body，返回 None 是最省事的写法；如果非要返回内容又声明 204，框架会报错或产生非法响应。注入 Response 参数可以动态改状态码，适合「根据条件返回 200 或 206」这类场景。'
FROM lesson WHERE slug = 'fa-status-code';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'REST 接口常用状态码',
'| 状态码 | 含义 | 什么时候用 |
| --- | --- | --- |
| 200 | 成功 | 查询、更新成功 |
| 201 | 已创建 | POST 新建资源 |
| 202 | 已接受 | 投递到队列、异步任务 |
| 204 | 无内容 | DELETE 成功、PUT 无返回 |
| 301 / 308 | 永久重定向 | 域名或路径迁移 |
| 304 | 未修改 | 配合 ETag 做缓存 |
| 400 | 请求本身有问题 | 业务参数不合法 |
| 401 | 未认证 | 没登录、token 过期 |
| 403 | 已认证但无权限 | 普通用户访问后台 |
| 404 | 资源不存在 | 查不到 |
| 409 | 冲突 | 书名重复、版本冲突 |
| 422 | 校验失败 | 框架自动返回 |
| 429 | 请求过多 | 限流 |
| 500 | 服务端异常 | 未捕获的 bug |

记忆要点：401 是「你是谁不清楚」，403 是「知道你是谁但不让做」。'
FROM lesson WHERE slug = 'fa-status-code';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '创建成功带 Location 头，冲突返回 409',
'from fastapi import FastAPI, HTTPException, Response, status
from pydantic import BaseModel

app = FastAPI()
EXISTING = {"流畅的 Python"}

class BookIn(BaseModel):
    title: str

@app.post("/books", status_code=status.HTTP_201_CREATED)
def create_book(book: BookIn, response: Response):
    if book.title in EXISTING:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT,
                            detail="书名已存在")
    EXISTING.add(book.title)
    response.headers["Location"] = "/books/" + book.title
    return {"title": book.title}'
FROM lesson WHERE slug = 'fa-status-code';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '状态码的五个坑',
'① 所有接口都返回 200，错误信息塞在 body 的 code 字段里，网关和监控完全看不出失败。② 声明 204 却又 return 一个 dict，浏览器收到非法响应或框架直接报错。③ 查不到数据返回 200 加空数组，前端无法区分「没有数据」与「参数错了」。④ 权限不足返回 401，前端一直弹登录框，实际应该 403。⑤ 用 500 承载业务错误（如库存不足），监控告警一片红，真正的 bug 被淹没。'
FROM lesson WHERE slug = 'fa-status-code';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 给 create_book 发一次重复书名，用 curl -i 查看状态行是不是 409。② 把 delete_book 改成返回 {"ok": true} 但仍声明 204，记录实际结果。③ 给创建成功加 Location 头，用 -i 确认头部存在。④ 设计一个「库存不足」的接口，决定用 409 还是 400，并说明理由。'
FROM lesson WHERE slug = 'fa-status-code';

-- ---------- 4-3 文件上传 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'文件上传用的是 multipart/form-data，请求体里既有普通字段也有二进制块。FastAPI 用 UploadFile 接收文件，它包装了临时文件，可以按块异步读取，不会把整个文件读进内存；用 bytes 接收则是一次性读入内存，只适合很小的文件。两者的前提都一样：必须装 python-multipart。'
FROM lesson WHERE slug = 'fa-file-upload';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '单文件、多文件与「字段加文件」的混合表单',
'from fastapi import FastAPI, File, Form, UploadFile

app = FastAPI()

@app.post("/upload")
async def upload(file: UploadFile = File(description="单个文件")):
    content = await file.read()
    return {"filename": file.filename, "size": len(content),
            "content_type": file.content_type}

@app.post("/upload-many")
async def upload_many(files: list[UploadFile] = File()):
    return [{"filename": f.filename, "type": f.content_type} for f in files]

@app.post("/avatar")
async def avatar(user_id: int = Form(), image: UploadFile = File()):
    return {"user_id": user_id, "filename": image.filename}'
FROM lesson WHERE slug = 'fa-file-upload';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'UploadFile 有三个常用属性：filename 是客户端传来的原始文件名（不可信，可能带路径或特殊字符）、content_type 是浏览器声明的类型（同样不可信）、file 是底层的类文件对象。读取方式有两种：await file.read() 一次性读全部，适合小图；await file.read(1024) 在循环里按块读，适合大文件。函数必须写成 async def，因为这些读取操作是异步的。多文件用 list[UploadFile]，字段名与前端 form 里的 name 必须一致。'
FROM lesson WHERE slug = 'fa-file-upload';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'UploadFile 的成员与用途',
'| 成员 | 类型 | 用途 |
| --- | --- | --- |
| filename | str | 原始文件名，需自行清洗 |
| content_type | str 或 None | 如 image/png，不可全信 |
| file | 类文件对象 | 可配合 shutil 复制 |
| await read(size) | bytes | 按块或整体读取 |
| await seek(0) | 无返回 | 读完后回到开头 |
| await close() | 无返回 | 释放临时文件 |
| headers | 映射 | 该分块的请求头 |

提醒：同一请求里多次 read 之后游标在末尾，再次读取前要先 await file.seek(0)。'
FROM lesson WHERE slug = 'fa-file-upload';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '落盘前做类型与大小校验（分块写入，不占内存）',
'import shutil
from pathlib import Path
from fastapi import FastAPI, HTTPException, UploadFile
from fastapi import File

app = FastAPI()
UPLOAD_DIR = Path("uploads")
UPLOAD_DIR.mkdir(exist_ok=True)

ALLOWED = {"image/png", "image/jpeg"}
MAX_SIZE = 2 * 1024 * 1024

@app.post("/avatar")
async def avatar(image: UploadFile = File()):
    if image.content_type not in ALLOWED:
        raise HTTPException(status_code=400, detail="只支持 PNG 与 JPEG")
    data = await image.read()
    if len(data) > MAX_SIZE:
        raise HTTPException(status_code=413, detail="文件不能超过 2MB")
    safe_name = Path(image.filename or "upload.bin").name
    target = UPLOAD_DIR / safe_name
    with target.open("wb") as out:
        await image.seek(0)
        shutil.copyfileobj(image.file, out)
    return {"saved": str(target), "size": len(data)}'
FROM lesson WHERE slug = 'fa-file-upload';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '文件上传的五个坑',
'① 没装 python-multipart，启动时报 Form data requires python-multipart。② 直接用 file.filename 拼接保存路径，攻击者传两点加斜杠就能写到任意目录。③ 只信 content_type 判断类型，攻击者改个请求头就能上传可执行脚本，应再校验文件头（魔数）。④ 用 read() 一次读大文件，几十兆的并发上传直接吃光内存。⑤ 上传目录放在静态目录下且允许任意扩展名，等于开放了一个可执行文件托管服务。'
FROM lesson WHERE slug = 'fa-file-upload';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 curl 上传一个文件：加 -F "file=@本地文件路径" 参数，确认返回的文件名与大小正确。② 上传一个超过 2MB 的文件，确认返回 413。③ 故意传 .txt 文件，观察 400 的提示。④ 把保存逻辑改成「用 uuid 重命名，保留原扩展名」，并说明为什么这样做比保留原始文件名安全。'
FROM lesson WHERE slug = 'fa-file-upload';
