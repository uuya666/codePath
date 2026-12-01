-- 「FastAPI 后端开发」新课程（第 1 批：课程骨架 + 第 1~2 章 10 节）。
-- 依据菜鸟 FastAPI 教程的目录顺序组织，把 37 个条目归并为 8 章：
--   1 快速上手（5）           2 请求与响应基础（5）
--   3 参数与数据校验（6）     4 响应与文件（3）
--   5 请求上下文与横切关注点（4）  6 工程化能力（4）
--   7 实战项目：骨架与数据层（4）  8 实战项目：功能与上线（6）
-- 本脚本负责：课程记录、8 个章节、第 1~2 章共 10 节课时与正文。
-- 幂等：课程按 slug、章节按 (course, title)、课时按 (course, slug) 判重；
--      内容块在插入前按 slug 清空，可重复执行。

-- ============================================================
-- 一、标签与课程
-- ============================================================

INSERT INTO course_tag (name)
SELECT 'FastAPI' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'FastAPI');

INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'fastapi-backend', 'FastAPI 后端开发',
       '8 章 37 节：从路由、参数校验与 Pydantic 模型讲到依赖注入、安全认证、测试与数据库，再用 Jinja2 + SQLAlchemy + Alembic 做出一个带用户与收藏的 Web 应用',
       'INTERMEDIATE', 'PUBLISHED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'backend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'fastapi-backend');

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'fastapi-backend' AND t.name IN ('FastAPI', 'Python', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

-- ============================================================
-- 二、8 个章节
-- ============================================================

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '快速上手', 1 FROM course co
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '快速上手');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '请求与响应基础', 2 FROM course co
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '请求与响应基础');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '参数与数据校验', 3 FROM course co
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '参数与数据校验');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '响应与文件', 4 FROM course co
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '响应与文件');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '请求上下文与横切关注点', 5 FROM course co
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '请求上下文与横切关注点');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '工程化能力', 6 FROM course co
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '工程化能力');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '实战项目：骨架与数据层', 7 FROM course co
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '实战项目：骨架与数据层');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '实战项目：功能与上线', 8 FROM course co
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '实战项目：功能与上线');

-- ============================================================
-- 三、第 1~2 章 10 节课时记录
-- ============================================================

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-intro', 'FastAPI 是什么：一条路由背后的三层能力', 1,
       'https://fastapi.tiangolo.com/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '快速上手'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-intro');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-install', '安装与环境准备：虚拟环境、依赖与启动命令', 2,
       'https://fastapi.tiangolo.com/tutorial/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '快速上手'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-install');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-vscode', 'VS Code 里开发与调试 FastAPI', 3,
       'https://fastapi.tiangolo.com/tutorial/debugging/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '快速上手'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-vscode');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-first-app', '第一个 FastAPI 应用', 4,
       'https://fastapi.tiangolo.com/tutorial/first-steps/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '快速上手'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-first-app');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-docs', '交互式 API 文档：Swagger UI 与 ReDoc', 5,
       'https://fastapi.tiangolo.com/tutorial/metadata/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '快速上手'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-docs');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-routing', '基本路由：路径、方法与模块化', 1,
       'https://fastapi.tiangolo.com/tutorial/bigger-applications/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求与响应基础'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-routing');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-request-response', '请求和响应：Request 对象与 Response 控制', 2,
       'https://fastapi.tiangolo.com/advanced/using-request-directly/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求与响应基础'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-request-response');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-pydantic', 'Pydantic 模型：把校验写进类型里', 3,
       'https://fastapi.tiangolo.com/tutorial/body/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求与响应基础'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-pydantic');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-dependency', '依赖注入：Depends 的四个实用场景', 4,
       'https://fastapi.tiangolo.com/tutorial/dependencies/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求与响应基础'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-dependency');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-form', '表单数据：Form 与 HTML 表单提交', 5,
       'https://fastapi.tiangolo.com/tutorial/request-forms/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '请求与响应基础'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-form');

-- ============================================================
-- 四、第 1~2 章正文（每节 7~9 块：概念 → 示例 → 解释 → 速查 → 进阶 → 常见错误 → 练习）
-- ============================================================

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('fa-intro', 'fa-install', 'fa-vscode', 'fa-first-app', 'fa-docs',
         'fa-routing', 'fa-request-response', 'fa-pydantic', 'fa-dependency', 'fa-form')
);

-- ---------- 1-1 FastAPI 是什么 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'FastAPI 是一个用 Python 类型注解描述接口的 Web 框架。你写下函数的参数和返回值类型，框架据此自动完成三件事：把 HTTP 请求里的数据解析成 Python 对象、校验不合法数据并返回结构化错误、生成可交互的接口文档。它诞生于 2018 年，网络层基于 Starlette，数据层基于 Pydantic，运行在 Uvicorn 这样的 ASGI 服务器上。它的价值不在「代码短」，而在于「同一份声明同时充当了校验规则、序列化规则和文档」。'
FROM lesson WHERE slug = 'fa-intro';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '一个能校验、能序列化、能出文档的接口',
'from fastapi import FastAPI
from pydantic import BaseModel

class Item(BaseModel):
    name: str
    price: float
    in_stock: bool = True

app = FastAPI()

@app.get("/")
def read_root():
    return {"message": "Hello FastAPI"}

@app.post("/items")
def create_item(item: Item):
    return {"name": item.name, "total": item.price * 2}'
FROM lesson WHERE slug = 'fa-intro';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'注意 create_item 这个函数：它没有写一行解析 JSON 的代码，也没有写 try/except，却已经具备了完整的输入校验。请求体里的 name 缺失、price 传成 abc，框架都会在进入函数之前拦截，返回 422 并指明是哪个字段、错在哪。返回值只是一个 dict，框架按 JSON 序列化后写回；返回 500 是因为函数内部抛了异常，返回 422 是因为请求本身不合法，两者由不同层负责，这个区分后面每一节课都会用到。'
FROM lesson WHERE slug = 'fa-intro';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'FastAPI 的三层组成',
'| 层 | 具体组件 | 你直接感知到的表现 |
| --- | --- | --- |
| 网络与路由 | Starlette | 路由匹配、中间件、WebSocket、静态文件 |
| 数据与校验 | Pydantic | 请求体解析、字段校验、响应序列化、422 错误 |
| 服务器 | Uvicorn（ASGI） | 启动命令、热重载、多进程、优雅退出 |
| 文档 | OpenAPI 规范 | /docs 与 /redoc 两个页面、openapi.json |
| 依赖管理 | 框架自带 Depends | 数据库会话、当前用户、公共参数 |

提示：以上五条不是并列关系，前三层是运行必需的，文档是自动产物，依赖注入是框架提供的组织手段。'
FROM lesson WHERE slug = 'fa-intro';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '把它跑起来，并用 curl 验证校验行为',
'# 安装（标准依赖，含命令行工具与热重载）
pip install "fastapi[standard]"

# 保存上面的代码为 main.py 后启动
fastapi dev main.py

# 另开一个终端：正常请求（JSON 用单引号包住）
curl -s -X POST http://127.0.0.1:8000/items -H "Content-Type: application/json" -d ''{"name": "book", "price": 9.9}''

# 故意传错类型，观察 422 的结构
curl -s -X POST http://127.0.0.1:8000/items -H "Content-Type: application/json" -d ''{"name": "book", "price": "abc"}'''
FROM lesson WHERE slug = 'fa-intro';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '新手对 FastAPI 的四个误解',
'① 「异步框架所以函数都必须 async」：普通 def 会被放到线程池执行，同步的数据库驱动、文件读写用它反而更稳；只有调用 await 的库才需要 async def。② 「代码短是因为省略了校验」：校验一条都没少，只是从手写 if 挪到了类型声明里。③ 「性能高就可以不写索引和缓存」：框架开销只是链路里很小一段，慢查询和 N+1 依旧会拖垮接口。④ 「/docs 只是玩具」：它由 openapi.json 生成，前端、测试、网关都靠这份规范对接，字段说明写不写清楚直接影响协作成本。'
FROM lesson WHERE slug = 'fa-intro';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把上面的应用保存为 main.py 运行起来，用浏览器打开 http://127.0.0.1:8000/docs，直接在页面上发一次 POST 请求。② 把 price 的类型从 float 改成 int 并传 9.9，观察 422 返回体里 loc 和 msg 两个字段的内容。③ 给 read_root 加上返回类型注解 dict，再刷新文档页面，看看接口的响应示例有没有变化。④ 故意删掉 item: Item 的类型注解，只留 item，再发请求，理解「没有类型注解就没有校验」这句话。'
FROM lesson WHERE slug = 'fa-intro';

-- ---------- 1-2 安装与环境准备 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'FastAPI 本身很轻，真正需要挑选的是三样东西：Python 版本、装依赖的方式、启动命令。官方从 0.100 版本起要求 Python 3.8 以上，较新的版本已经要求 3.9 以上，实践中直接用 3.11 或 3.12 最省事。依赖一律装进项目自己的虚拟环境，否则不同项目的 Pydantic 版本会互相打架，报错信息还极其难懂。'
FROM lesson WHERE slug = 'fa-install';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '从零建一个可运行的项目环境',
'# 1. 建项目目录并进入
mkdir fastapi-demo && cd fastapi-demo

# 2. 创建虚拟环境（目录名用 .venv，各编辑器默认识别）
python -m venv .venv

# 3. 激活：macOS / Linux
source .venv/bin/activate
# Windows PowerShell 用：.venv/Scripts/Activate.ps1

# 4. 安装依赖，并写入 requirements.txt
pip install "fastapi[standard]"
pip freeze > requirements.txt

# 5. 确认装好了
python -c "import fastapi, pydantic, uvicorn; print(fastapi.__version__, pydantic.VERSION)"'
FROM lesson WHERE slug = 'fa-install';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'第 2 步的 venv 会在项目里建一个 .venv 目录，里面是一份独立的解释器和 site-packages。激活之后，终端提示符前会出现 (.venv)，此时 pip install 只会装进这个目录，不会污染系统 Python。第 4 步的 fastapi[standard] 是带方括号的「附加依赖」写法，除了框架本身，还装上了命令行工具 fastapi、Uvicorn 和 python-multipart（处理表单与文件上传必需），少装它后面做文件上传会直接报错。pip freeze 会把当前环境里所有包的精确版本写进文件，别人拿到项目执行 pip install -r requirements.txt 就能装出一模一样的环境。'
FROM lesson WHERE slug = 'fa-install';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '依赖与命令对照',
'| 目的 | 安装 / 命令 | 说明 |
| --- | --- | --- |
| 最小可用 | pip install fastapi uvicorn | 不含命令行工具与表单支持 |
| 推荐 | pip install "fastapi[standard]" | 含 fastapi 命令、表单、热重载 |
| 启动（开发） | fastapi dev main.py | 自动重载，默认 8000 端口 |
| 启动（等价写法） | uvicorn main:app --reload | main 是文件名，app 是变量名 |
| 指定端口 | uvicorn main:app --port 9000 | 端口被占用时最常用 |
| 生产启动 | fastapi run main.py | 默认关闭重载 |
| 导出依赖 | pip freeze > requirements.txt | 带精确版本号 |
| 还原依赖 | pip install -r requirements.txt | 新机器第一步 |

注意：main:app 里的冒号左边是模块名（不带 .py），右边是 FastAPI 实例变量名，写错会报 Could not import module。'
FROM lesson WHERE slug = 'fa-install';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '把启动参数写进代码，避免每次敲一长串命令',
'import uvicorn
from fastapi import FastAPI

app = FastAPI()

@app.get("/health")
def health():
    return {"status": "ok"}

if __name__ == "__main__":
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)'
FROM lesson WHERE slug = 'fa-install';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '环境上最容易卡住的五件事',
'① 忘了激活虚拟环境，包装到系统 Python 里，运行时却用另一个解释器，表现为 ModuleNotFoundError: fastapi。② reload=True 时把 app 对象直接传给 uvicorn.run，热重载失效或报错，正确做法是传字符串 main:app。③ 端口 8000 被占用，启动日志里出现 Address already in use，换 --port 或杀掉旧进程。④ Windows 上 pip 装到了 Microsoft Store 版本的 Python，路径诡异，用 python -m pip install 可以确保装进当前解释器。⑤ 把 .venv 提交进了 Git，仓库瞬间变大几十兆，记得写进 .gitignore。'
FROM lesson WHERE slug = 'fa-install';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 按上面的步骤从零建一个环境，把 pip freeze 的输出贴出来，确认里面同时有 fastapi、uvicorn、pydantic 三个包。② 分别用 fastapi dev main.py 和 uvicorn main:app --reload 启动同一个文件，观察两条启动日志的差异。③ 故意把端口改成 8000 启动两次，记录第二次的报错原文并想办法解决。④ 用 python -c 打印 pydantic 的版本号，再查阅 FastAPI 的版本要求，确认你的组合是兼容的。'
FROM lesson WHERE slug = 'fa-install';

-- ---------- 1-3 VS Code 里开发与调试 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'VS Code 不是 FastAPI 的必需品，但它把三件事做得很顺：把项目解释器指向 .venv、用调试器打断点而不是靠 print、用 launch.json 一键复现启动命令。初学者最常见的问题是「终端里能跑，VS Code 里报找不到模块」，这百分之百是解释器选错了，而不是代码有问题。'
FROM lesson WHERE slug = 'fa-vscode';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'json', '.vscode/settings.json：把解释器和格式化固定下来',
'{
  "python.defaultInterpreterPath": ".venv/Scripts/python.exe",
  "python.analysis.typeCheckingMode": "basic",
  "editor.formatOnSave": true,
  "editor.rulers": [100],
  "[python]": {
    "editor.defaultFormatter": "charliermarsh.ruff"
  }
}'
FROM lesson WHERE slug = 'fa-vscode';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'第一行的路径在 macOS / Linux 上是 .venv/bin/python，Windows 上是 .venv/Scripts/python.exe，写错不会报错，只是静默地退回系统解释器，所以设置完一定要看状态栏右下角显示的解释器路径。typeCheckingMode 设为 basic 后，Pylance 会提示明显的类型错误——这在 FastAPI 项目里价值很大，因为参数类型就是校验规则，类型写错等于接口契约写错。用 Ctrl+Shift+P 执行 Python: Select Interpreter 是更稳妥的做法，它直接列出可选的解释器。'
FROM lesson WHERE slug = 'fa-vscode';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '调试配置与常用技巧',
'| 需求 | 做法 |
| --- | --- |
| 打断点调试 | 行号左侧点红点，按 F5 启动 |
| 调试时自动重载 | launch.json 里 args 加 --reload |
| 单步跳过 / 进入 | F10 / F11，Shift+F11 跳出 |
| 查看变量 | 左侧「变量」面板，或调试控制台输入变量名 |
| 查看请求体 | 断点停在函数首行，看 item 参数已解析成对象 |
| 临时打印 | 优先用 logging，避免 print 留在提交里 |
| 格式化 | 保存时自动执行，需先装 Ruff 扩展 |

说明：调试和 --reload 同时开时，改代码会重启子进程，断点可能失效，定位问题的那一轮建议先关掉重载。'
FROM lesson WHERE slug = 'fa-vscode';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'json', '.vscode/launch.json：一键以调试模式启动 uvicorn',
'{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "FastAPI: uvicorn",
      "type": "debugpy",
      "request": "launch",
      "module": "uvicorn",
      "args": ["main:app", "--port", "8000"],
      "cwd": ".",
      "jinja": true,
      "justMyCode": true
    }
  ]
}'
FROM lesson WHERE slug = 'fa-vscode';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '调试 FastAPI 时的五个坑',
'① 断点打在 @app.get 装饰器那一行永远不会停，它只在导入模块时执行一次；要打在函数体里。② 改了代码但行为没变，多半是旧进程还在跑，检查终端里是否有多个 uvicorn。③ 用 --reload 时子进程的调试信息会丢失，正式排查时去掉它。④ 在调试控制台里改 item 的字段不会影响已经返回的响应，改完要继续执行才会生效。⑤ 断点停在中间件里会挡住所有请求，禁用一个断点比关掉整个调试会话更快。'
FROM lesson WHERE slug = 'fa-vscode';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 建好 .vscode/settings.json，用命令面板选一次解释器，然后故意在代码里 import 一个不存在的包，确认报错来自 .venv 而不是系统 Python。② 按上面的 launch.json 启动调试，在 create_item 函数首行打断点，用调试控制台打印 item 的类型。③ 把 --reload 加到 args 里，改一行代码观察调试会话是否重启，理解为什么排查问题时应该关掉它。④ 用 Ruff 格式化一次文件，看看它把你的 import 顺序改成了什么样。'
FROM lesson WHERE slug = 'fa-vscode';

-- ---------- 1-4 第一个 FastAPI 应用 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'这一节把「最小可运行」与「最小可用」之间的差距补上：一个真实的应用至少要有健康检查、一组按资源划分的路由、统一的错误返回，以及一个能看清请求的启动方式。代码仍然只有一个文件，但结构上已经能直接长成正式项目。'
FROM lesson WHERE slug = 'fa-first-app';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'main.py：健康检查 + 资源路由 + 错误返回',
'from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI(title="Book API", version="0.1.0")

class Book(BaseModel):
    title: str
    author: str

BOOKS: list[Book] = [Book(title="流畅的 Python", author="Luciano Ramalho")]

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/books")
def list_books():
    return BOOKS

@app.get("/books/{index}")
def get_book(index: int):
    if index < 0 or index >= len(BOOKS):
        raise HTTPException(status_code=404, detail="书不存在")
    return BOOKS[index]

@app.post("/books", status_code=201)
def add_book(book: Book):
    BOOKS.append(book)
    return {"count": len(BOOKS)}'
FROM lesson WHERE slug = 'fa-first-app';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'四件事值得注意。第一，BOOKS 是进程内的全局变量，重启就丢，这是刻意的：先跑通接口再谈存储。第二，index: int 让路径里的字符串自动转成整数，传 abc 会得到 422 而不是 500。第三，raise HTTPException 是主动返回错误的标准方式，detail 会原样进入响应体的 detail 字段。第四，status_code=201 写在装饰器上，声明这个接口成功时返回 201，文档里也会同步标注。顺序也有讲究：/books 和 /books/{index} 不冲突，但 /books/latest 这类固定路径必须写在 /books/{index} 之前，否则会被当成 index 去解析。'
FROM lesson WHERE slug = 'fa-first-app';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '最小应用的骨架清单',
'| 部分 | 写法 | 作用 |
| --- | --- | --- |
| 应用实例 | app = FastAPI(title=..., version=...) | 标题版本会进文档 |
| 数据模型 | class Book(BaseModel) | 定义输入输出的形状 |
| 健康检查 | GET /health | 给网关和容器探活用 |
| 列表接口 | GET /books | 返回数组，自动序列化 |
| 详情接口 | GET /books/{index} | 路径参数 + 404 分支 |
| 创建接口 | POST /books，status_code=201 | 声明成功状态码 |
| 错误 | raise HTTPException | 统一错误结构 |
| 启动 | uvicorn main:app --reload | 开发期热重载 |

提示：健康检查不要做重活，它被调用得非常频繁，查库或调外部服务会让探活把服务拖死。'
FROM lesson WHERE slug = 'fa-first-app';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '用 curl 走一遍完整链路',
'# 启动
uvicorn main:app --reload

# 健康检查
curl -s http://127.0.0.1:8000/health

# 列表
curl -s http://127.0.0.1:8000/books

# 按索引取一本书，响应里的中文是 UTF-8 原文
curl -s http://127.0.0.1:8000/books/0

# 越界：应为 404
curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:8000/books/99

# 传错类型：应为 422
curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:8000/books/abc

# 新增：JSON 用单引号包住，避免 shell 提前处理里面的双引号
curl -s -X POST http://127.0.0.1:8000/books -H "Content-Type: application/json" -d ''{"title": "Python 编程", "author": "张三"}'''
FROM lesson WHERE slug = 'fa-first-app';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '第一次写 FastAPI 最常遇到的错误',
'① 把路由函数写成 async def 却在里面调用同步阻塞库（如 requests、time.sleep），整个事件循环被卡住，表现为并发时全部变慢；不需要 await 就用普通 def。② 返回 ORM 对象或自定义类，框架不知道怎么序列化，报 is not JSON serializable，应先转成 Pydantic 模型或 dict。③ 路径里定义了 {index} 却把参数名写成 idx，启动时报错提示缺少参数。④ 用 0 作为「未找到」的返回值，正确做法是 404，否则前端无法区分空数据和错误。⑤ 全局字典做存储还开了多进程，两个进程各自持有一份数据，表现为「刚加的书时有时无」。'
FROM lesson WHERE slug = 'fa-first-app';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把 BOOKS 换成 dict，用 slug 作为键，新增 GET /books/{slug} 接口，并保证「先查固定路径再查通配路径」。② 给 POST /books 加上「标题不能重复」的校验，重复时返回 409。③ 用 curl 连续发 3 次创建请求，再用 GET /books 确认 count 与列表一致。④ 故意把 /books/{index} 写到 /books 之前，观察 /books 请求是否被它截获，理解路由匹配顺序。'
FROM lesson WHERE slug = 'fa-first-app';

-- ---------- 1-5 交互式 API 文档 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'FastAPI 启动时会扫描所有路由，生成一份 OpenAPI 3 规范的 JSON，再用两个前端页面把它渲染出来：/docs 是 Swagger UI，能直接发请求；/redoc 是 ReDoc，更适合阅读。这份 JSON 就是接口契约，前端联调、自动化测试、网关导入都靠它。所以「文档写得好不好」在 FastAPI 里等价于「类型注解和参数声明写得清不清楚」。'
FROM lesson WHERE slug = 'fa-docs';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '让文档说人话：标题、描述、标签与示例',
'from fastapi import FastAPI, Path
from pydantic import BaseModel, Field

app = FastAPI(
    title="Book API",
    description="读书笔记站点的后端接口，所有写操作需要登录。",
    version="0.2.0",
)

class BookIn(BaseModel):
    title: str = Field(description="书名，不超过 100 字", max_length=100)
    author: str = Field(default="佚名", description="作者")

@app.post("/books", tags=["books"], summary="新增一本书",
          description="成功返回 201 与新建的书；书名重复返回 409。")
def add_book(book: BookIn):
    """新增书籍。

    - **title**: 必填，最长 100 字
    - **author**: 选填，默认「佚名」
    """
    return {"title": book.title, "author": book.author}

@app.get("/books/{book_id}", tags=["books"], summary="按 ID 查书")
def get_book(book_id: int = Path(ge=1, description="书籍编号，从 1 开始")):
    return {"book_id": book_id}'
FROM lesson WHERE slug = 'fa-docs';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'文档页面上的信息有三个来源，优先级从高到低是：装饰器的 summary / description、函数 docstring、框架从类型推导出的结构。tags 决定接口在页面上归到哪一组，分组多了以后没有它几乎没法找接口。Field 的 description 会显示在请求体示例的每个字段旁，这是最省事的文档位置——写一次，Swagger 和 ReDoc 都能看到。docstring 支持 Markdown，适合写多行说明和注意事项。'
FROM lesson WHERE slug = 'fa-docs';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '文档相关地址与开关',
'| 地址 / 参数 | 内容 | 适用场景 |
| --- | --- | --- |
| /docs | Swagger UI，可发请求 | 自测、联调 |
| /redoc | ReDoc，排版更适合阅读 | 交付给前端看 |
| /openapi.json | 原始 OpenAPI 规范 | 生成客户端、导入网关 |
| docs_url=None | 关闭 Swagger UI | 生产环境不想暴露 |
| redoc_url=None | 关闭 ReDoc | 同上 |
| openapi_url=None | 连 JSON 也关掉 | 内部服务 |
| openapi_tags=[...] | 定义分组的名称与描述 | 接口多时整理顺序 |
| root_path | 部署在子路径时使用 | 反向代理场景 |

提醒：只关页面不关 openapi.json 等于没关，扫描器照样能读到全部接口结构。'
FROM lesson WHERE slug = 'fa-docs';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'json', 'openapi.json 里到底存了什么（节选）',
'{
  "openapi": "3.1.0",
  "info": { "title": "Book API", "version": "0.2.0" },
  "paths": {
    "/books": {
      "post": {
        "tags": ["books"],
        "summary": "新增一本书",
        "requestBody": {
          "required": true,
          "content": {
            "application/json": {
              "schema": { "$ref": "#/components/schemas/BookIn" }
            }
          }
        },
        "responses": {
          "200": { "description": "Successful Response" },
          "422": { "description": "Validation Error" }
        }
      }
    }
  }
}'
FROM lesson WHERE slug = 'fa-docs';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '文档相关的五个常见问题',
'① 改了代码文档没变：浏览器缓存了 openapi.json，强刷或换无痕窗口。② 接口在文档里出现两次：同一个路由被两个装饰器重复注册，或者路由文件被 import 了两次。③ 文档里字段没有说明：只写了类型没写 Field(description=...)，Swagger 上就只剩字段名。④ 生产环境暴露 /docs：至少设置 docs_url=None，或加一层鉴权。⑤ 前端根据文档生成的类型对不上：多半是响应没有声明 response_model，框架只能按「任意 JSON」生成。'
FROM lesson WHERE slug = 'fa-docs';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 打开 /docs，找到 POST /books，点 Try it out 发一次请求，再打开浏览器开发者工具的 Network 面板看实际发出的报文。② 打开 /openapi.json，找到 components.schemas.BookIn，对照代码确认 required 数组里有哪些字段。③ 给应用加上 openapi_tags 把 books 分组描述成「书籍管理」，观察 /docs 顶部的变化。④ 把 docs_url 设为 None 重启，确认 /docs 返回 404，而 /openapi.json 仍然可访问。'
FROM lesson WHERE slug = 'fa-docs';

-- ---------- 2-1 基本路由 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'路由是「HTTP 方法 + 路径」到「Python 函数」的映射。同一个路径挂不同方法就是不同的接口，GET /books 取列表、POST /books 建一本，框架按方法分发，不会互相覆盖。真实项目里路由不会全写在 main.py，而是按资源拆成 APIRouter，再在主应用里挂载——这一步做得早，后面加鉴权、加统一前缀都不用手忙脚乱。'
FROM lesson WHERE slug = 'fa-routing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '一个文件里看清方法与路径的组合',
'from fastapi import FastAPI

app = FastAPI()

@app.get("/books")
def list_books():
    return [{"id": 1, "title": "流畅的 Python"}]

@app.post("/books")
def create_book():
    return {"created": True}

@app.put("/books/1")
def replace_book():
    return {"replaced": True}

@app.patch("/books/1")
def update_book():
    return {"updated": True}

@app.delete("/books/1", status_code=204)
def delete_book():
    return None'
FROM lesson WHERE slug = 'fa-routing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'五个函数共用两个路径，靠方法区分。PUT 与 PATCH 的差别不在框架而在语义：PUT 表示整体替换，客户端要提交完整对象；PATCH 表示局部更新，只提交要改的字段。DELETE 返回 204 表示「成功但没有响应体」，此时函数必须返回 None，返回任何内容都会让框架报错或写出非法响应。另外注意路径末尾的斜杠：定义成 /books 时访问 /books/ 会得到 307 重定向，这是 Starlette 的默认行为，联调时看到 307 不要以为接口坏了。'
FROM lesson WHERE slug = 'fa-routing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'HTTP 方法的语义与幂等性',
'| 方法 | 语义 | 幂等 | 典型状态码 |
| --- | --- | --- | --- |
| GET | 读取资源，不应有副作用 | 是 | 200 |
| POST | 新建资源或触发动作 | 否 | 201 |
| PUT | 整体替换 | 是 | 200 或 204 |
| PATCH | 局部更新 | 否 | 200 |
| DELETE | 删除资源 | 是 | 204 或 200 |
| HEAD | 只要响应头 | 是 | 200 |
| OPTIONS | 询问支持的方法（CORS 预检） | 是 | 204 |

说明：幂等指重复执行结果一致。GET 做写操作会让浏览器预取、爬虫抓取都变成事故，这是新手最常见的越界。'
FROM lesson WHERE slug = 'fa-routing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '用 APIRouter 按资源拆分（routers/books.py + main.py）',
'# ---------- routers/books.py ----------
from fastapi import APIRouter, HTTPException

router = APIRouter(prefix="/books", tags=["books"])

BOOKS = {1: {"id": 1, "title": "流畅的 Python"}}

@router.get("")
def list_books():
    return list(BOOKS.values())

@router.get("/{book_id}")
def get_book(book_id: int):
    if book_id not in BOOKS:
        raise HTTPException(status_code=404, detail="书不存在")
    return BOOKS[book_id]

# ---------- main.py ----------
from fastapi import FastAPI
from routers import books

app = FastAPI()
app.include_router(books.router)
app.include_router(books.router, prefix="/v1")  # 同一组路由可挂两次'
FROM lesson WHERE slug = 'fa-routing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '路由上最容易踩的五个坑',
'① 固定路径写在通配路径后面，/books/latest 被 /books/{book_id} 截获并因类型转换失败返回 422。② 装饰器写成 @app.get 而函数名与已有函数重名，后一个覆盖前一个，表现为接口行为诡异。③ include_router 时 prefix 末尾带斜杠，最终路径出现双斜杠。④ 同一路径同一方法注册两次，只有第一个生效，第二个静默失效。⑤ 把业务逻辑直接写在 main.py，测试时无法只导入单个路由，越写越难拆。'
FROM lesson WHERE slug = 'fa-routing';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把上面的 books 路由拆成文件，用 include_router 挂载，访问 /docs 确认分组正常。② 再挂一次并加 prefix=/v1，用 curl 验证 /v1/books 与 /books 返回一致。③ 故意定义 @app.get("/books/latest") 在 /books/{book_id} 之后，记录实际返回的状态码与原因。④ 给 DELETE 接口加上真实删除逻辑，确认返回 204 时响应体为空。'
FROM lesson WHERE slug = 'fa-routing';

-- ---------- 2-2 请求和响应 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'FastAPI 把常见的请求处理都包装成了函数参数，多数时候你不需要碰原始的 Request 和 Response 对象。但有三类需求必须下探一层：读未被解析的原始请求体（比如校验签名）、拿客户端 IP 与请求头做日志、精细控制响应（自定义响应头、Cookie、非 JSON 内容）。这一节把这几个出口认清楚。'
FROM lesson WHERE slug = 'fa-request-response';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '直接使用 Request：读原始体、取客户端信息',
'import hashlib
from fastapi import FastAPI, Request

app = FastAPI()

@app.post("/webhook")
async def webhook(request: Request):
    raw = await request.body()          # 原始字节，未经任何解析
    signature = request.headers.get("X-Signature", "")
    digest = hashlib.sha256(raw).hexdigest()
    return {
        "client": request.client.host,  # 客户端 IP，可能为 None
        "method": request.method,
        "path": request.url.path,
        "body_size": len(raw),
        "signature_ok": signature == digest,
    }'
FROM lesson WHERE slug = 'fa-request-response';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'request.body() 是协程，必须 await，而且只能读一次——再次调用会得到空字节。如果函数签名里同时声明了 Request 和 Pydantic 模型，框架会先读走请求体给模型用，你再读 request.body() 就空了；需要原始内容时只能用其中一个。request.client 在反向代理后面拿到的是代理的 IP，要取真实客户端 IP 得看 X-Forwarded-For，并且只信任自己那一层代理。签名校验必须用原始字节做摘要，用解析后的 JSON 重新序列化会因为键顺序不同导致摘要不一致。'
FROM lesson WHERE slug = 'fa-request-response';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Request 对象上最常用的成员',
'| 成员 | 类型 | 用途 |
| --- | --- | --- |
| request.method | str | GET、POST 等 |
| request.url.path | str | 不含协议与域名的路径 |
| request.headers | 大小写不敏感的映射 | 读请求头 |
| request.query_params | 映射 | 原始查询串 |
| request.path_params | dict | 已解析的路径参数 |
| request.client.host | str 或 None | 客户端 IP |
| request.cookies | dict | Cookie |
| await request.body() | bytes | 原始请求体，只能读一次 |
| await request.json() | dict | 自行解析 JSON |

提醒：代理场景下 client.host 是代理地址，真实 IP 通常在 X-Forwarded-For 的第一段。'
FROM lesson WHERE slug = 'fa-request-response';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '控制响应：状态码、响应头、Cookie 与纯文本',
'from fastapi import FastAPI, Response
from fastapi.responses import HTMLResponse, JSONResponse, PlainTextResponse

app = FastAPI()

@app.get("/custom")
def custom(response: Response):
    response.status_code = 202
    response.headers["X-Trace-Id"] = "abc123"
    response.set_cookie("theme", "dark", httponly=True, samesite="lax")
    return {"accepted": True}

@app.get("/plain", response_class=PlainTextResponse)
def plain():
    return "纯文本，不是 JSON"

@app.get("/json")
def json_resp():
    return JSONResponse(content={"ok": True}, status_code=200,
                        headers={"Cache-Control": "no-store"})

@app.get("/page", response_class=HTMLResponse)
def page():
    return "<h1>Hello</h1>"'
FROM lesson WHERE slug = 'fa-request-response';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '请求与响应对象上的五个易错点',
'① 既声明 Pydantic 模型又读 request.body()，读到的永远是空字节。② 注入 Response 参数后修改 status_code，函数里又 return 了另一个 Response，两者混用导致设置失效。③ 用 JSONResponse 手工构造导致 response_model 失效，文档与实际不符。④ 忘了 response_class 直接返回字符串，浏览器收到的是 JSON 字符串而不是 HTML。⑤ 设置 Cookie 时没写 httponly 与 samesite，被前端脚本读取或遭遇跨站请求伪造。'
FROM lesson WHERE slug = 'fa-request-response';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 给 /webhook 发一次请求，把返回的 body_size 与实际字节数对照（中文字符占 3 字节）。② 在同一个接口里同时加 Request 参数和 Pydantic 模型，打印 len(await request.body())，验证「只能读一次」。③ 用 curl -i 查看 /custom 的响应头，确认自定义头与 Set-Cookie 都存在。④ 把 /plain 的 response_class 去掉，观察浏览器如何把它当成 JSON 字符串。'
FROM lesson WHERE slug = 'fa-request-response';

-- ---------- 2-3 Pydantic 模型 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Pydantic 模型是一个带类型的类，实例化时自动校验并转换数据。它是 FastAPI 的契约层：请求体按模型解析，响应按模型序列化，文档按模型生成。写模型时要建立两个习惯——输入和输出用不同的模型（注册时客户端不该能传 is_admin），以及所有约束都写在模型里而不是散落在函数中。'
FROM lesson WHERE slug = 'fa-pydantic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '建模、校验与三种导出方式',
'from pydantic import BaseModel, Field, ValidationError

class Book(BaseModel):
    title: str = Field(min_length=1, max_length=100, description="书名")
    price: float = Field(gt=0, description="价格，必须大于 0")
    tags: list[str] = Field(default_factory=list)
    in_stock: bool = True

book = Book(title="流畅的 Python", price=99, tags=["python"])
print(book.title, book.price, type(book.price))
print(book.model_dump())
print(book.model_dump_json())

try:
    Book(title="", price=-1)
except ValidationError as e:
    for err in e.errors():
        print(err["loc"], err["msg"])'
FROM lesson WHERE slug = 'fa-pydantic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'传进去的 price 是整数 99，读出来是浮点 99.0，这是 Pydantic 的宽松转换：字符串 "99.5" 也能转成浮点，"abc" 则抛错。这种「能转就转」的策略对表单和查询串非常友好，但也会让 true 与 "true" 都被接受，需要严格时用 StrictStr、StrictBool。Field 的约束在实例化那一刻生效，错误信息里 loc 指出字段路径、msg 指出原因，FastAPI 会把它们整理成 422 响应体的 detail 数组。注意 tags 用 default_factory=list 而不是默认值 []，否则所有实例共享同一个列表。'
FROM lesson WHERE slug = 'fa-pydantic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常用字段类型与约束',
'| 需求 | 写法 | 说明 |
| --- | --- | --- |
| 必填字符串 | title: str | 缺失即报错 |
| 可选字符串 | author: str 等于 None | 必须给默认值才能省略 |
| 长度限制 | Field(min_length=1, max_length=100) | 对 str 有效 |
| 数值范围 | Field(gt=0, le=9999) | gt/ge/lt/le 四种 |
| 正则约束 | Field(pattern="[0-9]{4}") | 匹配整个字符串 |
| 枚举 | status: Literal["draft", "done"] | 只接受列出的值 |
| 列表 | tags: list[str] 默认空列表 | 用 default_factory |
| 字典 | meta: dict[str, int] | 键值都带类型 |
| 日期时间 | created_at: datetime | 自动解析 ISO 字符串 |
| 严格模式 | StrictInt 或 model_config 设 strict | 禁止隐式转换 |

提示：Optional[X] 与 X 等于 None 在 Pydantic v2 里等价，但字段有默认值才能被省略，只写 Optional 不给默认值仍然是必填。'
FROM lesson WHERE slug = 'fa-pydantic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '嵌套模型、跨字段校验与禁止多余字段',
'from pydantic import BaseModel, ConfigDict, field_validator, model_validator

class Author(BaseModel):
    name: str
    homepage: str = ""

class Book(BaseModel):
    model_config = ConfigDict(extra="forbid")   # 多传字段直接报错

    title: str
    price: float
    author: Author
    discount: float = 0.0

    @field_validator("title")
    @classmethod
    def title_not_blank(cls, v: str) -> str:
        v = v.strip()
        if not v:
            raise ValueError("书名不能为空白")
        return v

    @model_validator(mode="after")
    def check_discount(self):
        if self.discount >= self.price:
            raise ValueError("折扣不能大于等于原价")
        return self

book = Book(title=" 流畅的 Python ", price=99,
            author={"name": "Ramalho"}, discount=10)'
FROM lesson WHERE slug = 'fa-pydantic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '写模型时的五个典型错误',
'① 用可变对象当默认值（tags: list = []），所有实例共享，一个请求改了另一个也变。② 输入输出共用一个模型，导致客户端能提交 is_admin、password_hash 这类字段。③ 用 dict 代替模型，校验全部丢失，字段拼错要到运行时才炸。④ 在 validator 里抛 Exception 而不是 ValueError，错误信息不会进 422 的 detail。⑤ 忘了 extra 默认忽略多余字段，前端多传的字段被静默丢弃，排查半天以为后端没收到。'
FROM lesson WHERE slug = 'fa-pydantic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 定义 Book 模型，故意少传 title、传 price="abc"，打印 ValidationError 的 errors() 列表，看清 loc 与 msg 的结构。② 加一个 model_validator 校验「上架时间不能早于创建时间」，用两个 datetime 字段试验。③ 把 model_config 改成 extra="forbid"，多传一个字段看报错。④ 把 tags 的默认值写成 []，创建两个实例并往其中一个 append 元素，观察另一个是否被污染。'
FROM lesson WHERE slug = 'fa-pydantic';

-- ---------- 2-4 依赖注入 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'依赖注入解决的是「多个接口共用同一段准备工作」的问题。在 FastAPI 里它就是一个带 Depends 的函数参数：框架在调用接口前先执行被依赖的函数，把返回值塞进参数。它最值钱的四个场景是公共查询参数、数据库会话、当前登录用户、可替换的外部客户端——最后一个让测试可以一行代码换掉真实依赖。'
FROM lesson WHERE slug = 'fa-dependency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '从最简单的一层依赖开始',
'from fastapi import Depends, FastAPI, Header, HTTPException

app = FastAPI()

def pagination(skip: int = 0, limit: int = 10):
    return {"skip": skip, "limit": limit}

def current_user(x_token: str = Header(default="")):
    if x_token != "secret":
        raise HTTPException(status_code=401, detail="未登录")
    return {"id": 1, "name": "张三"}

@app.get("/books")
def list_books(page: dict = Depends(pagination),
               user: dict = Depends(current_user)):
    return {"user": user["name"], **page, "items": []}'
FROM lesson WHERE slug = 'fa-dependency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'pagination 里的 skip 和 limit 会自动变成查询参数，文档里也会出现，改默认值只需要改一处。current_user 抛出的 401 会在进入接口函数之前就返回，接口体内不必再判断登录。依赖也可以依赖别的依赖，框架会自动按层次解析；同一个请求内相同的依赖默认只计算一次（use_cache=True），所以数据库会话不会重复创建。依赖的返回值可以是一个 dict，也可以是一个类实例，后者更适合带方法的场景，比如缓存客户端。'
FROM lesson WHERE slug = 'fa-dependency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '依赖的四种写法',
'| 写法 | 代码形态 | 适用场景 |
| --- | --- | --- |
| 函数依赖 | def dep(): return value | 公共参数、当前用户 |
| 类依赖 | class Dep: def __init__(self, q: str = "") | 需要方法或状态的组件 |
| 生成器依赖 | yield 之前准备，之后清理 | 数据库会话、文件句柄 |
| 全局依赖 | FastAPI(dependencies=[Depends(dep)]) | 整站鉴权、限流 |
| 路由级依赖 | include_router(dependencies=[...]) | 某组接口统一鉴权 |
| 关闭缓存 | Depends(dep, use_cache=False) | 每次都要重新计算 |
| 覆盖依赖 | app.dependency_overrides[dep] = fake | 测试替身 |

提醒：生成器依赖的清理代码在响应发送之后执行，异常也会走到 finally，适合做事务回滚。'
FROM lesson WHERE slug = 'fa-dependency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '真实项目里的数据库会话依赖与测试替身',
'from fastapi import Depends, FastAPI
from sqlalchemy.orm import Session, sessionmaker

engine = None  # 真实项目里由 create_engine 创建
SessionLocal = sessionmaker(bind=engine, autoflush=False)

def get_db():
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

@app.get("/books")
def list_books(db: Session = Depends(get_db)):
    return []

# ---------- 测试里替换依赖（tests/test_books.py） ----------
def override_get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app.dependency_overrides[get_db] = override_get_db'
FROM lesson WHERE slug = 'fa-dependency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '依赖注入的五个坑',
'① 在依赖里做重活（每次请求查一次全量配置），叠加 use_cache 失效后接口明显变慢。② 生成器依赖忘了 finally 关闭会话，连接池耗尽，表现为请求越来越慢最后超时。③ 用依赖做「有副作用的检查」却期望它不影响响应，比如依赖里已经写了响应体。④ 在依赖里抛 HTTPException 却返回 500，通常是异常被更外层的处理器吞掉了。⑤ 测试时不覆盖依赖，直接连真实数据库，测试互相污染且跑得慢。'
FROM lesson WHERE slug = 'fa-dependency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 给上面的 list_books 加一个 limit 上限校验，超过 100 时返回 422。② 写一个类依赖 RateLimiter，用 dict 记录每个 IP 的调用次数，超过 5 次返回 429。③ 把 current_user 挂到 app 的全局 dependencies 上，确认 /docs 仍然可访问（提示：文档路由默认不受全局依赖影响，但你自己新加的接口会）。④ 用 dependency_overrides 把 pagination 换成一个固定返回 limit=1 的版本，观察接口行为。'
FROM lesson WHERE slug = 'fa-dependency';

-- ---------- 2-5 表单数据 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'JSON 接口用请求体，浏览器里的 HTML 表单提交的却是 application/x-www-form-urlencoded，两者格式完全不同。用 Form 声明参数时，FastAPI 会去解析表单字段而不是 JSON，并且要求先装上 python-multipart（fastapi[standard] 已经带了）。做服务端渲染的页面时，表单是绕不开的一环。'
FROM lesson WHERE slug = 'fa-form';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '接收表单并回写一个 HTML 页面',
'from fastapi import FastAPI, Form
from fastapi.responses import HTMLResponse

app = FastAPI()

@app.get("/login", response_class=HTMLResponse)
def login_page():
    return """
    <form method="post" action="/login">
      <input name="username" placeholder="用户名">
      <input name="password" type="password" placeholder="密码">
      <button type="submit">登录</button>
    </form>
    """

@app.post("/login")
def login(username: str = Form(min_length=2),
          password: str = Form(min_length=6),
          remember: bool = Form(default=False)):
    return {"username": username, "remember": remember}'
FROM lesson WHERE slug = 'fa-form';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'Form 的参数和 Query 一样支持默认值与校验，区别只在于数据从哪来。复选框提交时值为 on，bool 类型能正确转换；没勾选时该字段根本不出现，所以必须给默认值，否则会得到 422。密码这类字段不要出现在 URL 里，所以表单必须用 POST；但表单提交的响应是整页跳转，接口返回 JSON 会让浏览器直接显示一段 JSON 文本，做页面时通常要配合 RedirectResponse 跳到结果页。'
FROM lesson WHERE slug = 'fa-form';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '三种请求体格式对照',
'| 内容类型 | 典型来源 | FastAPI 里怎么接 |
| --- | --- | --- |
| application/json | 前后端分离、curl、SDK | Pydantic 模型或 Body |
| application/x-www-form-urlencoded | HTML 表单默认 | Form |
| multipart/form-data | 带文件的表单 | Form 加 File 或 UploadFile |
| text/plain | 简单回调、日志上报 | await request.body() 自行解析 |
| 混合（字段加文件） | 上传头像并带备注 | Form 与 File 同时声明 |

注意：同一个接口里 Form 和 JSON 模型不能混用，请求只会是其中一种格式；需要兼容就拆成两个接口。'
FROM lesson WHERE slug = 'fa-form';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '表单校验失败后回到原页面并提示（PRG 模式）',
'from fastapi import FastAPI, Form, Request
from fastapi.responses import HTMLResponse, RedirectResponse

app = FastAPI()

@app.post("/signup")
def signup(request: Request, email: str = Form(), age: int = Form(ge=18)):
    if "@" not in email:
        return HTMLResponse(
            "<p>邮箱格式不对，请返回重填</p>",
            status_code=400,
        )
    return RedirectResponse(url="/welcome?email=" + email, status_code=303)

@app.get("/welcome", response_class=HTMLResponse)
def welcome(email: str = ""):
    return "<h1>欢迎，" + email + "</h1>"'
FROM lesson WHERE slug = 'fa-form';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '表单相关的五个坑',
'① 启动报 Form data requires python-multipart，装包即可，注意要装进当前虚拟环境。② 没给复选框默认值，未勾选时字段缺失导致 422。③ 表单 POST 后直接 return 字典，浏览器显示一屏 JSON，用户体验极差。④ 用 GET 提交密码，明文出现在 URL、访问日志和浏览器历史里。⑤ 重定向用 307 会让浏览器重新 POST，应该用 303 强制改成 GET。'
FROM lesson WHERE slug = 'fa-form';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把 /login 页面跑起来，用浏览器提交空用户名，观察 422 返回的 JSON 长什么样。② 给 remember 复选框去掉默认值，不勾选提交，记录报错。③ 把成功分支改成 RedirectResponse 并加 status_code=303，用开发者工具确认跳转后浏览器发的是 GET。④ 用 curl 提交表单：加上 -d "username=abc&password=123456"，注意这里的内容类型不是 JSON。'
FROM lesson WHERE slug = 'fa-form';
