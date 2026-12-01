-- 「FastAPI 后端开发」第 4 批：第 7~8 章共 10 节（实战项目：读书笔记站点）。
-- 项目贯穿全章：user / book / favorite 三张表，Jinja2 渲染页面，Alembic 管理结构变更，最后打包上线。
-- 幂等：课时按 (course, slug) 判重；内容块插入前按 slug 清空。

-- ============================================================
-- 一、10 节课时记录
-- ============================================================

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-project-overview', '实战项目：读书笔记站点的骨架', 1,
       'https://fastapi.tiangolo.com/tutorial/bigger-applications/', '演示内容·原创整理·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：骨架与数据层'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-project-overview');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-jinja2', 'Jinja2 模板：把数据渲染成页面', 2,
       'https://fastapi.tiangolo.com/advanced/templates/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：骨架与数据层'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-jinja2');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-sqlalchemy-models', 'SQLAlchemy 模型：三张表与关系', 3,
       'https://fastapi.tiangolo.com/tutorial/sql-databases/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：骨架与数据层'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-sqlalchemy-models');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-schemas', 'Pydantic Schema：接口形状与校验', 4,
       'https://fastapi.tiangolo.com/tutorial/body/', '演示内容·原创整理·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：骨架与数据层'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-schemas');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-project-routers', '路由分层：把接口拆成三个模块', 1,
       'https://fastapi.tiangolo.com/tutorial/bigger-applications/', '演示内容·原创整理·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：功能与上线'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-project-routers');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-alembic', 'Alembic 数据库迁移：让表结构可演进', 2,
       'https://alembic.sqlalchemy.org/en/latest/tutorial.html', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：功能与上线'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-alembic');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-search-pagination', '关键词搜索与分页', 3,
       'https://fastapi.tiangolo.com/tutorial/sql-databases/', '演示内容·原创整理·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：功能与上线'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-search-pagination');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-user-system', '用户系统：注册、登录与会话', 4,
       'https://fastapi.tiangolo.com/tutorial/security/', '演示内容·原创整理·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：功能与上线'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-user-system');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-favorite-admin', '收藏功能与后台管理', 5,
       'https://fastapi.tiangolo.com/tutorial/bigger-applications/', '演示内容·原创整理·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：功能与上线'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-favorite-admin');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'fa-deploy', '打包上线：从本机到服务器', 6,
       'https://fastapi.tiangolo.com/deployment/', '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '实战项目：功能与上线'
WHERE co.slug = 'fastapi-backend'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'fa-deploy');

-- ============================================================
-- 二、第 7 章正文
-- ============================================================

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('fa-project-overview', 'fa-jinja2', 'fa-sqlalchemy-models', 'fa-schemas',
         'fa-project-routers', 'fa-alembic', 'fa-search-pagination',
         'fa-user-system', 'fa-favorite-admin', 'fa-deploy')
);

-- ---------- 7-1 项目骨架 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'接下来四章做一个完整的读书笔记站点：用户可以注册登录、登记自己读过的书、写一句短评、收藏别人的书单，后台可以下架违规内容。技术上用 FastAPI 加 Jinja2 做服务端渲染，SQLAlchemy 存数据，Alembic 管表结构变更，最后打成镜像上线。选服务端渲染而不是前后端分离，是因为它能让你在一个项目里同时练到模板、表单、Cookie 会话与数据库，链路完整且依赖最少。'
FROM lesson WHERE slug = 'fa-project-overview';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '目录结构：按职责分层，而不是按文件类型堆在一起',
'booknotes/
  app/
    main.py            # 创建 app、挂载静态目录、注册路由与异常处理
    db.py              # engine、SessionLocal、get_db 依赖
    models.py          # SQLAlchemy 模型
    schemas.py         # Pydantic 模型
    security.py        # 密码哈希、会话签名、当前用户依赖
    deps.py            # 公共依赖（分页参数、可选登录用户）
    routers/
      auth.py          # 注册、登录、登出
      books.py         # 书籍列表、详情、搜索、收藏
      admin.py         # 后台管理
    templates/
      base.html
      index.html
      book_detail.html
      login.html
    static/
      site.css
  alembic/             # 迁移脚本目录
  alembic.ini
  requirements.txt
  data/app.db'
FROM lesson WHERE slug = 'fa-project-overview';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'分层的原则是「一层只做一类事」：routers 只负责收参数、调依赖、组织响应；models 只描述数据库；schemas 只描述接口形状；security 只处理凭证。初学者常把 SQL 直接写在路由里，十几个接口之后就会发现有五处重复的查询逻辑，改一个字段要动五个文件。db.py 单独存在的意义是「只有它知道数据库地址」，测试时替换它就能换库。templates 与 static 放在 app 下，是为了部署时整个目录一起复制，不依赖工作目录。'
FROM lesson WHERE slug = 'fa-project-overview';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '每个目录的职责边界',
'| 目录或文件 | 只做这件事 | 不该出现的内容 |
| --- | --- | --- |
| main.py | 装配应用 | 业务查询、SQL |
| db.py | 连接与会话 | 业务规则 |
| models.py | 表结构与关系 | 请求参数校验 |
| schemas.py | 输入输出形状 | 数据库字段映射 |
| security.py | 哈希、签名、当前用户 | 具体业务判断 |
| deps.py | 公共依赖 | 路由装饰器 |
| routers | 编排一次请求 | 复杂 SQL 与模板细节 |
| templates | 展示数据 | 数据查询 |
| alembic | 结构变更 | 数据初始化脚本 |

判断标准：如果一段代码在三个路由里都要用，它就不该待在路由里。'
FROM lesson WHERE slug = 'fa-project-overview';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'app/main.py：把所有零件装配起来',
'from pathlib import Path

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles

from app.routers import admin, auth, books

BASE_DIR = Path(__file__).resolve().parent

def create_app() -> FastAPI:
    app = FastAPI(title="读书笔记", version="0.1.0")
    app.mount("/static", StaticFiles(directory=BASE_DIR / "static"), name="static")
    app.include_router(books.router)
    app.include_router(auth.router)
    app.include_router(admin.router, prefix="/admin")
    return app

app = create_app()'
FROM lesson WHERE slug = 'fa-project-overview';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '搭骨架阶段最该避免的五件事',
'① 先写页面再想数据结构，做到一半发现字段不够，全站改一遍。② 把数据库连接串写死在代码里，从开发切到生产要改代码而不是改配置。③ 路由文件互相 import，形成循环依赖，启动报 partially initialized module。④ 一开始就上异步驱动加异步 ORM，调试成本高，业务还没跑通就先卡在环境上。⑤ 不写 requirements.txt，换台机器复现环境要一晚上。'
FROM lesson WHERE slug = 'fa-project-overview';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 按上面的结构建好目录与空文件，用 uvicorn app.main:app --reload 启动，确认能打开 /docs。② 把 create_app 拆成两个函数：一个装配路由，一个装配中间件，说明这样做的理由。③ 在 db.py 里用环境变量读取数据库地址，并给一个默认值 sqlite 文件。④ 画出一次「访问书籍详情页」的调用路径，标出经过了哪些文件。'
FROM lesson WHERE slug = 'fa-project-overview';

-- ---------- 7-2 Jinja2 模板 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Jinja2 把 Python 数据渲染成 HTML。做服务端渲染的站点时，页面结构放在模板里，数据由路由传进来，模板只负责展示，不做查询。它支持模板继承：base.html 定义骨架与占位块，子模板只填内容，这样全站的导航和页脚只写一次。'
FROM lesson WHERE slug = 'fa-jinja2';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'html', 'templates/base.html 与 templates/index.html',
'<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <title>{% block title %}读书笔记{% endblock %}</title>
  <link rel="stylesheet" href="/static/site.css">
</head>
<body>
  <header><a href="/">读书笔记</a>
    <nav>
      {% if current_user %}
        <span>{{ current_user.username }}</span>
        <a href="/logout">退出</a>
      {% else %}
        <a href="/login">登录</a>
      {% endif %}
    </nav>
  </header>
  <main>{% block content %}{% endblock %}</main>
  <footer>练习项目，数据仅供演示</footer>
</body>
</html>'
FROM lesson WHERE slug = 'fa-jinja2';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'{% block %} 是占位符，子模板用同名 block 覆盖；{{ 变量 }} 输出值，默认自动做 HTML 转义，所以用户填的标题里带尖括号也不会破坏页面。模板里可以用 if、for、过滤器（如 {{ book.created_at.strftime("%Y-%m-%d") }}），但不该写复杂逻辑——一旦你在模板里写三层嵌套判断，说明该把计算结果放到路由或服务层。current_user 为 None 时不报错，因为 Jinja2 对 None 的属性访问返回空值，但更稳妥的写法是显式判断。'
FROM lesson WHERE slug = 'fa-jinja2';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '模板里最常用的语法',
'| 语法 | 作用 | 示例 |
| --- | --- | --- |
| {{ x }} | 输出变量，自动转义 | {{ book.title }} |
| {% if %} | 条件 | {% if current_user %} |
| {% for %} | 循环 | {% for b in books %} |
| {% extends %} | 继承父模板 | {% extends "base.html" %} |
| {% block %} | 定义或覆盖块 | {% block content %} |
| {% include %} | 引入片段 | {% include "pager.html" %} |
| 过滤器 | 转换值 | truncate(20) 截断、default 兜底 |
| safe | 关闭转义 | 仅用于可信内容 |

提醒：用 safe 关闭转义等于允许注入 HTML，只在你完全控制内容时使用，用户输入一律不用。'
FROM lesson WHERE slug = 'fa-jinja2';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '路由渲染模板：列表页带空态与分页',
'from fastapi import Depends, FastAPI, Request
from fastapi.templating import Jinja2Templates
from sqlalchemy.orm import Session

from app.db import get_db
from app.models import Book

app = FastAPI()
templates = Jinja2Templates(directory="app/templates")

@app.get("/")
def index(request: Request, page: int = 1, db: Session = Depends(get_db)):
    size = 12
    rows = db.query(Book).order_by(Book.id.desc()).offset((page - 1) * size).limit(size).all()
    return templates.TemplateResponse(
        request=request,
        name="index.html",
        context={"books": rows, "page": page, "current_user": None},
    )'
FROM lesson WHERE slug = 'fa-jinja2';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '模板相关的五个坑',
'① 用旧写法 TemplateResponse("index.html", {...})，新版本要求把 request 作为关键字参数传入，否则报错。② 模板文件路径相对于启动目录，换个目录启动就 TemplateNotFound，应使用相对项目根目录的固定路径。③ 在模板里查数据库，页面一变慢就找不到原因。④ 忘记传 current_user，导航栏永远显示「登录」。⑤ 用户输入直接加 safe 输出，形成存储型 XSS。'
FROM lesson WHERE slug = 'fa-jinja2';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 写出 base.html 与 index.html，让首页展示书籍列表与「暂无数据」空态。② 加一个 book_detail.html，页面标题用 block title 覆盖成书名。③ 在模板里输出一个带尖括号的书名，确认被转义；再加 safe 对比效果。④ 把分页条抽成 pager.html 用 include 引入，说明这样做的维护好处。'
FROM lesson WHERE slug = 'fa-jinja2';

-- ---------- 7-3 SQLAlchemy 模型 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'这个项目只需要三张表：用户、书籍、收藏关系。收藏是多对多，用一张中间表把用户和书连起来，并加上唯一约束保证同一个人不会重复收藏同一本书。建模时把「谁是作者」「谁能看」这类规则想清楚，比事后补字段省事得多。'
FROM lesson WHERE slug = 'fa-sqlalchemy-models';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'app/models.py：三张表与两条关系',
'from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, String, Text, UniqueConstraint, func
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(32), unique=True, index=True)
    password_hash: Mapped[str] = mapped_column(String(128))
    is_admin: Mapped[bool] = mapped_column(default=False)
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())

    books: Mapped[list["Book"]] = relationship(back_populates="owner")
    favorites: Mapped[list["Favorite"]] = relationship(back_populates="user")

class Book(Base):
    __tablename__ = "books"

    id: Mapped[int] = mapped_column(primary_key=True)
    title: Mapped[str] = mapped_column(String(100), index=True)
    note: Mapped[str] = mapped_column(Text, default="")
    owner_id: Mapped[int] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())

    owner: Mapped[User] = relationship(back_populates="books")
    favorites: Mapped[list["Favorite"]] = relationship(back_populates="book",
                                                      cascade="all, delete-orphan")

class Favorite(Base):
    __tablename__ = "favorites"
    __table_args__ = (UniqueConstraint("user_id", "book_id", name="uk_fav_user_book"),)

    id: Mapped[int] = mapped_column(primary_key=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    book_id: Mapped[int] = mapped_column(ForeignKey("books.id", ondelete="CASCADE"))
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())

    user: Mapped[User] = relationship(back_populates="favorites")
    book: Mapped[Book] = relationship(back_populates="favorites")'
FROM lesson WHERE slug = 'fa-sqlalchemy-models';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'Mapped[int] 与 mapped_column 是 SQLAlchemy 2.0 的写法，类型注解同时充当列类型与 Python 类型，编辑器能给出提示。unique=True 与 index=True 直接落到数据库约束上，不要指望在 Python 里判重——并发下两个请求会同时通过检查。ondelete="CASCADE" 决定删用户时他的书与收藏怎么处理；cascade="all, delete-orphan" 是 ORM 层的级联，两处都要考虑，否则会出现「数据库删了，ORM 缓存里还有」的怪现象。书名加索引是为了搜索，但 like 前置通配符的查询用不上这个索引，这一点在搜索那节细讲。'
FROM lesson WHERE slug = 'fa-sqlalchemy-models';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '三张表的字段与约束',
'| 表 | 关键字段 | 约束与索引 |
| --- | --- | --- |
| users | id、username、password_hash、is_admin | username 唯一且建索引 |
| books | id、title、note、owner_id | owner_id 外键，删用户级联 |
| books | title | 普通索引，供前缀搜索 |
| favorites | id、user_id、book_id | (user_id, book_id) 唯一 |
| 全部 | created_at | 服务端默认当前时间 |

设计要点：收藏表不要用「用户表里存一个书的 ID 列表」这种写法，无法加约束、无法分页、改一个收藏要重写整行。'
FROM lesson WHERE slug = 'fa-sqlalchemy-models';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '用关系做查询：某人的收藏、某书的收藏数',
'from sqlalchemy import func, select
from sqlalchemy.orm import Session, selectinload

def user_favorites(db: Session, user_id: int):
    stmt = (select(Book)
            .join("favorites")
            .where("favorites.user_id = :uid")
            .params(uid=user_id))
    return db.scalars(stmt).all()

def books_with_owner(db: Session, limit: int = 20):
    stmt = (select(Book)
            .options(selectinload(Book.owner))
            .order_by(Book.id.desc())
            .limit(limit))
    return db.scalars(stmt).all()

def favorite_count(db: Session, book_id: int) -> int:
    return db.scalar(select(func.count()).select_from(Book)
                     .join("favorites").where(Book.id == book_id)) or 0'
FROM lesson WHERE slug = 'fa-sqlalchemy-models';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '模型设计上的五个坑',
'① 只靠 Python 判重，高并发下写入两条重复收藏，页面出现重复条目。② 忘记给外键加索引，删用户时数据库全表扫描，越用越慢。③ 用 lazy 加载关系又在序列化时访问，循环里发出 N 条 SQL。④ 时间字段用字符串存，排序变成字典序，跨年就乱。⑤ 把 is_admin 放在注册接口的输入模型里，任何人都能把自己注册成管理员。'
FROM lesson WHERE slug = 'fa-sqlalchemy-models';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 建好三张表，插入两个用户与三本书，用 SQL 客户端确认约束生效（重复收藏报错）。② 用 selectinload 改写列表查询，打开 echo 观察 SQL 条数变化。③ 删掉一个用户，确认他的书与收藏一起消失，并解释两处级联各自的作用。④ 给 books 加一个 status 字段（上架、下架），思考它应该是什么类型、默认值是什么。'
FROM lesson WHERE slug = 'fa-sqlalchemy-models';

-- ---------- 7-4 Pydantic Schema ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'模型（models）描述数据库怎么存，Schema 描述接口怎么收怎么发。两者刻意分开：数据库要存密码哈希，接口绝不能返回它；接口允许改书名，数据库还有创建时间这种客户端不该传的字段。同一个资源通常需要三个 Schema：创建、更新、输出。'
FROM lesson WHERE slug = 'fa-schemas';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'app/schemas.py：三套模型与分页包装',
'from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field

class UserCreate(BaseModel):
    username: str = Field(min_length=3, max_length=32, pattern="[a-zA-Z0-9_]+")
    password: str = Field(min_length=6, max_length=64)

class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    username: str
    is_admin: bool = False

class BookCreate(BaseModel):
    title: str = Field(min_length=1, max_length=100)
    note: str = Field(default="", max_length=500)

class BookOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    note: str
    owner: UserOut
    created_at: datetime

class Page(BaseModel):
    total: int
    page: int
    size: int
    items: list[BookOut]'
FROM lesson WHERE slug = 'fa-schemas';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'UserOut 里没有 password_hash，这就是「用类型系统做安全边界」。from_attributes=True 让模型可以直接从 ORM 对象读取属性，省去手工转换。pattern 限制用户名只能是字母数字下划线，避免出现空格、表情符号导致 URL 与日志混乱。Page 把列表与分页信息包在一起，前端不用靠「返回条数是否等于 size」猜有没有下一页。注意 BookOut 嵌套了 owner，查询时要预加载，否则序列化阶段会触发 N+1。'
FROM lesson WHERE slug = 'fa-schemas';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Schema 的命名与职责约定',
'| 名称 | 用途 | 是否含敏感字段 |
| --- | --- | --- |
| XxxCreate | 创建请求体 | 否，含明文密码除外 |
| XxxUpdate | 局部更新，字段全可选 | 否 |
| XxxOut | 响应输出 | 否 |
| XxxInDB | 内部使用，来自数据库 | 是，含哈希 |
| Page | 分页包装 | 否 |
| XxxFilter | 查询条件 | 否 |

约定：对外只暴露 Create、Update、Out 三类；InDB 只在服务层流转，永远不要出现在 response_model 里。'
FROM lesson WHERE slug = 'fa-schemas';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '同一套 Schema 同时服务 JSON 接口与表单页面',
'from fastapi import FastAPI, Form, HTTPException
from pydantic import ValidationError

from app.schemas import BookCreate

app = FastAPI()

@app.post("/api/books")
def create_book_api(book: BookCreate):
    return {"title": book.title}

@app.post("/books")
def create_book_form(title: str = Form(), note: str = Form(default="")):
    try:
        book = BookCreate(title=title, note=note)
    except ValidationError as exc:
        raise HTTPException(status_code=400,
                            detail=exc.errors()[0]["msg"])
    return {"title": book.title}'
FROM lesson WHERE slug = 'fa-schemas';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, 'Schema 使用中的五个坑',
'① 输入输出共用一个模型，password_hash 与 is_admin 被暴露。② 更新模型字段全部必填，局部更新时把没传的字段清空。③ 嵌套输出模型没有预加载关系，列表页发出上百条 SQL。④ 在 Schema 里写业务校验（如「书名不能重复」），它需要查库，应该放在服务层。⑤ 忘记 from_attributes，传 ORM 对象直接报类型错误。'
FROM lesson WHERE slug = 'fa-schemas';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 BookOut 序列化一个 ORM 对象，确认 owner 是嵌套对象而不是 ID。② 给 UserCreate 加一个「密码必须包含数字」的校验器。③ 把 BookCreate 改成所有字段可选，作为 Update 模型使用，并说明它与 Create 的区别。④ 在表单接口里捕获 ValidationError 后回显错误，比较它与 JSON 接口自动 422 的差异。'
FROM lesson WHERE slug = 'fa-schemas';

-- ============================================================
-- 三、第 8 章正文
-- ============================================================

-- ---------- 8-1 路由分层 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'项目长到十几个接口时，路由必须拆。拆的依据是「谁能改」与「谁常看」：认证相关放 auth，用户内容放 books，管理端放 admin。拆开之后每个文件几十行，改动影响面清楚，测试也能只导入一个 router。'
FROM lesson WHERE slug = 'fa-project-routers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'app/routers/books.py：列表、详情与收藏',
'from fastapi import APIRouter, Depends, HTTPException
from fastapi.templating import Jinja2Templates
from sqlalchemy.orm import Session

from app.db import get_db
from app.models import Book, Favorite
from app.security import get_current_user

router = APIRouter(prefix="/books", tags=["books"])
templates = Jinja2Templates(directory="app/templates")

@router.get("/{book_id}")
def book_detail(book_id: int, db: Session = Depends(get_db),
                user=Depends(get_current_user)):
    book = db.get(Book, book_id)
    if book is None:
        raise HTTPException(status_code=404, detail="书不存在")
    return {"title": book.title, "note": book.note, "owner": book.owner.username}

@router.post("/{book_id}/favorite")
def favorite(book_id: int, db: Session = Depends(get_db),
             user=Depends(get_current_user)):
    book = db.get(Book, book_id)
    if book is None:
        raise HTTPException(status_code=404, detail="书不存在")
    exists = db.query(Favorite).filter_by(user_id=user.id, book_id=book_id).first()
    if exists is None:
        db.add(Favorite(user_id=user.id, book_id=book_id))
    return {"favorited": True, "count": len(book.favorites)}'
FROM lesson WHERE slug = 'fa-project-routers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'APIRouter 上的 prefix 让每个路由不必重复写 /books，tags 决定文档分组。router 内部也可以用 dependencies=[Depends(get_current_user)] 给整组加上登录要求，但那样连「浏览列表」都需要登录；更常见的是像上面这样在每个接口的参数里声明，需要登录的加、公开的不加。收藏接口做成幂等：已收藏再点一次不报错，只返回当前状态，前端就不用处理「重复收藏」这种无意义错误。'
FROM lesson WHERE slug = 'fa-project-routers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '三个路由文件的职责',
'| 文件 | 前缀 | 包含的接口 | 鉴权要求 |
| --- | --- | --- | --- |
| auth.py | 无 | 注册、登录、登出 | 否 |
| books.py | /books | 列表、详情、新建、收藏 | 读公开，写需登录 |
| admin.py | /admin | 用户列表、内容下架 | 需管理员 |
| main.py | 无 | 健康检查、首页 | 否 |

约定：前缀只在 APIRouter 上写一次；不要在路由函数里再拼前缀，否则改前缀要全局搜索。'
FROM lesson WHERE slug = 'fa-project-routers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '可选登录依赖：登录了显示名字，没登录也能看',
'from typing import Annotated

from fastapi import Cookie, Depends

from app.models import User
from app.security import decode_session

def optional_user(session: Annotated[str | None, Cookie()] = None) -> User | None:
    if not session:
        return None
    data = decode_session(session)
    if data is None:
        return None
    return User(id=data["uid"], username=data["name"])

def require_user(user: User | None = Depends(optional_user)) -> User:
    from fastapi import HTTPException
    if user is None:
        raise HTTPException(status_code=401, detail="请先登录")
    return user

def require_admin(user: User = Depends(require_user)) -> User:
    from fastapi import HTTPException
    if not user.is_admin:
        raise HTTPException(status_code=403, detail="需要管理员权限")
    return user'
FROM lesson WHERE slug = 'fa-project-routers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '路由拆分时的五个坑',
'① 两个 router 用了相同前缀又都定义了同一路径，后注册的覆盖先注册的。② 把公共依赖放在 include_router 上，结果公开页面也被要求登录。③ 路由文件里 import main 里的 app，形成循环引用，启动直接失败。④ 收藏接口不幂等，用户双击产生两条记录或一条 500。⑤ 每个接口各自写一遍「查用户、判权限」，改规则时漏掉某处，形成越权漏洞。'
FROM lesson WHERE slug = 'fa-project-routers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把 books 路由拆成独立文件并挂载，确认 /docs 里分组正确。② 给 admin 路由加 require_admin 依赖，用普通用户访问一次确认 403。③ 把收藏接口改成 DELETE 取消收藏，保持幂等。④ 用 optional_user 改造首页，登录后导航栏显示用户名，未登录显示「登录」。'
FROM lesson WHERE slug = 'fa-project-routers';

-- ---------- 8-2 Alembic 迁移 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'create_all 只适合本地试验：它只会「建缺失的表」，不会改已有表结构，也不会留下变更历史。一旦线上有数据，加字段、改类型、加索引都必须走迁移脚本——可审阅、可回滚、可重复执行。Alembic 是 SQLAlchemy 官方配套工具，做的事就是把「模型差异」变成版本化的 SQL。'
FROM lesson WHERE slug = 'fa-alembic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '初始化与两次迁移的完整流程',
'# 1. 初始化（生成 alembic.ini 与 alembic/ 目录）
alembic init alembic

# 2. 改 alembic/env.py：把 target_metadata 指向项目模型
#    from app.models import Base
#    target_metadata = Base.metadata

# 3. 生成迁移脚本（对比模型与数据库，自动写 upgrade/downgrade）
alembic revision --autogenerate -m "create users books favorites"

# 4. 检查生成的脚本，确认没有误删表
alembic upgrade head

# 5. 后续每次改模型都重复 3 到 4，最后查看历史
alembic history --verbose

# 6. 回滚一步
alembic downgrade -1'
FROM lesson WHERE slug = 'fa-alembic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'autogenerate 只是「建议」，不是「事实」：它读不到字段重命名（会生成「删一列加一列」，数据就丢了）、读不到部分索引与检查约束的细节、也判断不了枚举值变化。所以第 4 步之前的「人工检查」不能省。版本表 alembic_version 只有一行，记录当前数据库处于哪个版本，所有环境都靠它对齐。团队协作时迁移脚本要提交进 Git，且一旦被别人应用过就不要再改内容，否则会出现「本机能跑、别人校验失败」。'
FROM lesson WHERE slug = 'fa-alembic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Alembic 常用命令',
'| 命令 | 作用 | 使用时机 |
| --- | --- | --- |
| alembic init alembic | 初始化目录 | 项目开始 |
| alembic revision -m 说明 | 生成空脚本 | 手写结构变更 |
| alembic revision --autogenerate | 对比生成脚本 | 改完模型 |
| alembic upgrade head | 升到最新 | 部署、本地同步 |
| alembic upgrade 加一步数 | 升指定步数 | 分批升级 |
| alembic downgrade -1 | 回退一步 | 出问题回滚 |
| alembic current | 当前版本 | 排查环境差异 |
| alembic history | 版本历史 | 审阅变更 |

提醒：生产环境执行迁移前先备份，downgrade 不一定能恢复被删列里的数据。'
FROM lesson WHERE slug = 'fa-alembic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '手写迁移：加字段、加索引、回填默认值',
'"""add book status

Revision ID: 0002_add_status
Revises: 0001_init
"""
from alembic import op
import sqlalchemy as sa

def upgrade() -> None:
    op.add_column("books", sa.Column("status", sa.String(16),
                                     nullable=False, server_default="published"))
    op.create_index("ix_books_status_created", "books", ["status", "created_at"])
    op.execute("UPDATE books SET status = ''draft'' WHERE note = ''''")

def downgrade() -> None:
    op.drop_index("ix_books_status_created", table_name="books")
    op.drop_column("books", "status")'
FROM lesson WHERE slug = 'fa-alembic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '迁移相关的五个坑',
'① 直接改已应用的迁移脚本，别人机器上的校验和不一致，升级时报错。② 加非空字段不给默认值，已有数据行无法满足约束，迁移失败。③ 在大表上直接加索引且不加并发选项，锁表导致线上请求超时。④ 用 autogenerate 处理重命名，结果变成删列加列，数据全丢。⑤ 忘了在 env.py 里导入模型，autogenerate 生成空脚本，以为「没有变化」。'
FROM lesson WHERE slug = 'fa-alembic';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 在空库上跑一遍 upgrade head，用 SQL 客户端确认三张表与索引都在。② 给 books 加一个 rating 字段（可空），生成并应用迁移，再 downgrade 一次确认能回退。③ 故意改一下已应用的脚本内容，观察下一次 upgrade 的报错。④ 手写一个只加索引的迁移，说明为什么这类变更适合手写而不是自动生成。'
FROM lesson WHERE slug = 'fa-alembic';

-- ---------- 8-3 关键词搜索与分页 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'搜索与分页是列表页的两条腿：搜索决定「取哪些」，分页决定「一次取多少」。实现上要注意三件事——总数与列表要用同一套条件、排序必须有唯一键兜底、深分页不能靠大 offset。做对了，数据涨到百万级也不会突然变慢。'
FROM lesson WHERE slug = 'fa-search-pagination';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '关键字加状态筛选，返回总数与当前页',
'from fastapi import Depends, FastAPI
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session

from app.db import get_db
from app.models import Book

app = FastAPI()

@app.get("/books")
def search_books(q: str = "", status: str = "published",
                 page: int = 1, size: int = 12,
                 db: Session = Depends(get_db)):
    size = min(size, 50)
    conds = [Book.status == status]
    if q.strip():
        kw = "%" + q.strip() + "%"
        conds.append(or_(Book.title.ilike(kw), Book.note.ilike(kw)))

    total = db.scalar(select(func.count()).select_from(Book).where(*conds)) or 0
    rows = db.scalars(
        select(Book).where(*conds)
        .order_by(Book.created_at.desc(), Book.id.desc())
        .offset((page - 1) * size).limit(size)
    ).all()
    return {"total": total, "page": page, "size": size, "items": rows}'
FROM lesson WHERE slug = 'fa-search-pagination';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'total 与 rows 必须用同一组 conds，否则会出现「总数 30 但翻到第 3 页是空的」。排序里加上 Book.id 作为第二排序键，是因为 created_at 可能重复，重复键会导致分页时同一条记录出现在两页、另一条永远不出现。size 用 min(size, 50) 兜住上限，避免一次拉全表。ilike 在 PostgreSQL 与 SQLite 上都不区分大小写（SQLite 对非 ASCII 有限制），MySQL 默认排序规则通常已不区分大小写。'
FROM lesson WHERE slug = 'fa-search-pagination';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '分页参数约定',
'| 参数 | 含义 | 约定 |
| --- | --- | --- |
| page | 第几页 | 从 1 开始 |
| size | 每页条数 | 默认 12，最大 50 |
| total | 总条数 | 与列表同条件 |
| offset | 跳过的行数 | (page - 1) 乘 size |
| sort | 排序字段 | 白名单校验 |
| order | 升降序 | asc 或 desc |

返回里建议同时给 total 与 size，前端就能算出总页数，不必再请求一次。'
FROM lesson WHERE slug = 'fa-search-pagination';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '游标分页：翻到第 1000 页也不变慢',
'from fastapi import Depends, FastAPI
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db import get_db
from app.models import Book

app = FastAPI()

@app.get("/books/cursor")
def list_by_cursor(cursor: int | None = None, size: int = 12,
                   db: Session = Depends(get_db)):
    stmt = select(Book).order_by(Book.id.desc()).limit(size)
    if cursor is not None:
        stmt = select(Book).where(Book.id < cursor).order_by(Book.id.desc()).limit(size)
    rows = db.scalars(stmt).all()
    next_cursor = rows[-1].id if len(rows) == size else None
    return {"items": rows, "next_cursor": next_cursor}'
FROM lesson WHERE slug = 'fa-search-pagination';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '搜索与分页的五个坑',
'① 总数用一套条件、列表用另一套，翻页时对不上。② 只按时间排序，时间相同的记录在分页时重复出现或永久丢失。③ offset 越来越大，数据库要先扫过再丢弃，第 1000 页慢到超时。④ 关键字前后都加通配符，索引失效，表大一点就全表扫描。⑤ 不限制 size，前端传 size=100000 直接把内存打满。'
FROM lesson WHERE slug = 'fa-search-pagination';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 造 50 条数据，用 page 与 size 翻页，验证总数与最后一页的条数吻合。② 故意造两条 created_at 相同的记录，不加 id 兜底排序，观察分页是否重复。③ 用游标分页接口连续取三页，比较它与 offset 分页在深页时的响应时间。④ 给 title 加前缀搜索（去掉前面的通配符），对比执行计划是否用到索引。'
FROM lesson WHERE slug = 'fa-search-pagination';

-- ---------- 8-4 用户系统 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'服务端渲染的站点用 Cookie 保存会话最自然：登录成功后写一个签名过的 Cookie，之后的请求浏览器自动带上，后端解码即得到用户身份。签名保证内容不可篡改，HttpOnly 让前端脚本读不到，SameSite 降低跨站伪造请求的风险。密码永远只存哈希，任何情况下都不回显。'
FROM lesson WHERE slug = 'fa-user-system';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'app/routers/auth.py：注册、登录、登出',
'from fastapi import APIRouter, Depends, Form, HTTPException, Response
from passlib.context import CryptContext
from sqlalchemy.orm import Session

from app.db import get_db
from app.models import User
from app.security import sign_session

router = APIRouter(tags=["auth"])
pwd = CryptContext(schemes=["bcrypt"], deprecated="auto")

@router.post("/register")
def register(username: str = Form(min_length=3, max_length=32),
             password: str = Form(min_length=6, max_length=64),
             db: Session = Depends(get_db)):
    if db.query(User).filter_by(username=username).first():
        raise HTTPException(status_code=409, detail="用户名已被占用")
    user = User(username=username, password_hash=pwd.hash(password))
    db.add(user)
    db.flush()
    return {"id": user.id, "username": user.username}

@router.post("/login")
def login(response: Response,
          username: str = Form(), password: str = Form(),
          remember: bool = Form(default=False),
          db: Session = Depends(get_db)):
    user = db.query(User).filter_by(username=username).first()
    if user is None or not pwd.verify(password, user.password_hash):
        raise HTTPException(status_code=401, detail="用户名或密码错误")
    token = sign_session({"uid": user.id, "name": user.username})
    max_age = 7 * 24 * 3600 if remember else 3600
    response.set_cookie("session", token, max_age=max_age,
                        httponly=True, samesite="lax")
    return {"username": user.username}

@router.get("/logout")
def logout(response: Response):
    response.delete_cookie("session")
    return {"ok": True}'
FROM lesson WHERE slug = 'fa-user-system';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'注册接口先用查询判重再写入，是为了给用户友好提示；真正的唯一性仍靠数据库唯一索引兜底，因为两个并发注册可能同时通过检查，此时后一个请求会在提交时报唯一约束冲突，接口应捕获并返回 409 而不是 500。登录失败一律返回同一句「用户名或密码错误」，不区分「用户不存在」与「密码错」，避免被用来枚举账号。remember 控制 Cookie 有效期，不长不短取 7 天比较常见。登出只要删 Cookie，服务端无状态。'
FROM lesson WHERE slug = 'fa-user-system';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '用户相关的四类接口',
'| 接口 | 方法 | 必填参数 | 失败场景 |
| --- | --- | --- | --- |
| /register | POST | 用户名、密码 | 重名 409、长度不足 422 |
| /login | POST | 用户名、密码 | 凭证错误 401 |
| /logout | POST 或 GET | 无 | 未登录也可调用 |
| /me | GET | Cookie | 未登录 401 |
| /admin/users | GET | 管理员身份 | 非管理员 403 |

建议：登出用 POST 更符合语义（有副作用），但实际项目中为了 `<a>` 链接方便常用 GET，二选一并在全站保持一致。'
FROM lesson WHERE slug = 'fa-user-system';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'app/security.py：签名会话与当前用户依赖',
'import hmac
import json
import os
from base64 import urlsafe_b64decode, urlsafe_b64encode
from hashlib import sha256

SECRET = os.getenv("APP_SECRET", "dev-only-secret").encode()

def sign_session(data: dict) -> str:
    raw = json.dumps(data, separators=(",", ":")).encode()
    body = urlsafe_b64encode(raw).decode()
    sig = hmac.new(SECRET, body.encode(), sha256).hexdigest()[:32]
    return body + "." + sig

def decode_session(token: str) -> dict | None:
    try:
        body, sig = token.split(".")
    except ValueError:
        return None
    expect = hmac.new(SECRET, body.encode(), sha256).hexdigest()[:32]
    if not hmac.compare_digest(sig, expect):
        return None
    try:
        return json.loads(urlsafe_b64decode(body.encode()))
    except Exception:
        return None'
FROM lesson WHERE slug = 'fa-user-system';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '用户系统的五个坑',
'① Cookie 里直接存用户 ID 不签名，改个数字就成了别人。② 用 == 比较签名，存在时序攻击风险，应使用 compare_digest。③ 登录失败时分别提示「用户不存在」「密码错误」，等于送枚举接口。④ 密码哈希用 md5 或 sha1，彩虹表一查就出。⑤ 注册接口没有长度限制，超长用户名撑破页面布局甚至触发数据库字段截断。'
FROM lesson WHERE slug = 'fa-user-system';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 注册两个用户，第二个用重名，确认返回 409 而不是 500。② 登录后查看 Set-Cookie，确认有 HttpOnly 与 SameSite。③ 手动改坏 Cookie 的签名部分再请求 /me，确认被识别为未登录。④ 把 SECRET 换成环境变量注入，重启后旧 Cookie 失效，说明这正是「改密钥强制全员下线」的原理。'
FROM lesson WHERE slug = 'fa-user-system';

-- ---------- 8-5 收藏与后台 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'收藏功能看着简单，实际有三个容易出错的点：必须有唯一约束防重复、取消收藏要能处理「本来就没收藏」、列表页要能按收藏时间排序。后台管理则是权限的集中体现：列表分页、内容下架、用户禁用，每个动作都要校验管理员身份，而不是只在页面上隐藏入口。'
FROM lesson WHERE slug = 'fa-favorite-admin';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '收藏与取消收藏（幂等），以及我的收藏列表',
'from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import delete, select
from sqlalchemy.orm import Session

from app.db import get_db
from app.models import Book, Favorite
from app.security import require_user

router = APIRouter(prefix="/favorites", tags=["favorites"])

@router.post("/{book_id}")
def add(book_id: int, db: Session = Depends(get_db),
        user=Depends(require_user)):
    if db.get(Book, book_id) is None:
        raise HTTPException(status_code=404, detail="书不存在")
    exists = db.scalar(select(Favorite).where(Favorite.user_id == user.id,
                                             Favorite.book_id == book_id))
    if exists is None:
        db.add(Favorite(user_id=user.id, book_id=book_id))
    return {"book_id": book_id, "favorited": True}

@router.delete("/{book_id}")
def remove(book_id: int, db: Session = Depends(get_db),
           user=Depends(require_user)):
    db.execute(delete(Favorite).where(Favorite.user_id == user.id,
                                      Favorite.book_id == book_id))
    return {"book_id": book_id, "favorited": False}

@router.get("")
def my_favorites(db: Session = Depends(get_db), user=Depends(require_user)):
    rows = db.scalars(
        select(Book).join(Favorite, Favorite.book_id == Book.id)
        .where(Favorite.user_id == user.id)
        .order_by(Favorite.created_at.desc())
    ).all()
    return [{"id": b.id, "title": b.title} for b in rows]'
FROM lesson WHERE slug = 'fa-favorite-admin';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'新增收藏先查再插，是为了避免重复点击时报唯一约束错误；即使并发穿透，数据库的唯一索引仍然拦得住，接口捕获完整性错误返回「已收藏」即可。删除用 delete 语句，不先查再删，一条 SQL 完成且天然幂等。列表用 join 收藏表并按收藏时间倒序，这才是「我最近收藏的」，而不是按书的创建时间。注意 Favorite 上要有 (user_id, book_id) 的复合唯一约束，缺了它这两个接口都会写出重复数据。'
FROM lesson WHERE slug = 'fa-favorite-admin';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '后台管理的最小功能集',
'| 功能 | 路由 | 权限 | 关键查询 |
| --- | --- | --- | --- |
| 用户列表 | /admin/users | 管理员 | 分页加关键字 |
| 禁用用户 | /admin/users/{id}/disable | 管理员 | 更新状态字段 |
| 内容列表 | /admin/books | 管理员 | 含已下架 |
| 下架内容 | /admin/books/{id}/hide | 管理员 | 改 status |
| 恢复内容 | /admin/books/{id}/show | 管理员 | 改 status |
| 操作日志 | /admin/logs | 管理员 | 按时间倒序 |

原则：所有写操作都要记一条日志（谁、什么时候、对什么做了什么），出事时才查得清。'
FROM lesson WHERE slug = 'fa-favorite-admin';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '后台路由：管理员依赖加模板表格',
'from fastapi import APIRouter, Depends, Request
from fastapi.templating import Jinja2Templates
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.db import get_db
from app.models import Book
from app.security import require_admin

router = APIRouter()
templates = Jinja2Templates(directory="app/templates")

@router.get("/books")
def admin_books(request: Request, page: int = 1, size: int = 20,
                db: Session = Depends(get_db),
                admin=Depends(require_admin)):
    total = db.scalar(select(func.count()).select_from(Book)) or 0
    rows = db.scalars(select(Book).order_by(Book.id.desc())
                      .offset((page - 1) * size).limit(size)).all()
    return templates.TemplateResponse(
        request=request, name="admin/books.html",
        context={"books": rows, "page": page, "size": size,
                 "total": total, "admin": admin})

@router.post("/books/{book_id}/hide")
def hide(book_id: int, db: Session = Depends(get_db),
         admin=Depends(require_admin)):
    book = db.get(Book, book_id)
    if book is None:
        return {"ok": False, "reason": "not found"}
    book.status = "hidden"
    return {"ok": True}'
FROM lesson WHERE slug = 'fa-favorite-admin';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '收藏与后台的五个坑',
'① 只在页面上隐藏后台入口，接口仍可访问，等于没有权限控制。② 收藏表没有唯一约束，连点两次出现两条一样的数据。③ 取消收藏时先查再删，并发下报「对象已被删除」。④ 后台列表不区分「已下架」与「已删除」，恢复操作找不到数据。⑤ 下架用物理删除，用户的收藏记录跟着消失，历史数据无法追溯。'
FROM lesson WHERE slug = 'fa-favorite-admin';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 对同一本书连续收藏两次，确认数据库里只有一条记录。② 取消一个本来没收藏的书，确认返回成功而不是 404。③ 用普通用户访问 /admin/books，确认 403。④ 给下架操作加一条日志表记录（操作人、书籍 ID、时间），再查一次确认写入成功。'
FROM lesson WHERE slug = 'fa-favorite-admin';

-- ---------- 8-6 打包上线 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'上线要做的事可以归为四件：把依赖固定下来、用多进程跑起来、把配置从代码里挪到环境变量、在前面放一个反向代理处理 HTTPS 与静态文件。uvicorn 单进程只用一个 CPU 核，生产环境至少开两到四个 worker；worker 之间不共享内存，所以会话要放在 Cookie 或共享存储里，不能放进程内字典。'
FROM lesson WHERE slug = 'fa-deploy';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'dockerfile', 'Dockerfile：分层缓存 + 非 root 运行',
'FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /srv

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app ./app
COPY alembic ./alembic
COPY alembic.ini .
COPY healthcheck.py .

RUN useradd -m appuser && mkdir -p /srv/data && chown -R appuser /srv
USER appuser

EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "2", "--proxy-headers"]'
FROM lesson WHERE slug = 'fa-deploy';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'先 COPY requirements.txt 再安装依赖，是为了让「只改代码」的时候复用依赖层缓存，构建从几分钟降到几秒。PYTHONUNBUFFERED 让日志立刻输出，否则容器里看不到实时日志。用非 root 用户跑进程是容器安全的基本要求。--proxy-headers 让应用信任反向代理传来的 X-Forwarded-For 与 X-Forwarded-Proto，生成的链接才会是 https。workers 的数量不是越多越好：每个 worker 都有自己的连接池，4 个 worker 乘池大小不能超过数据库允许的连接数。'
FROM lesson WHERE slug = 'fa-deploy';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '上线检查清单',
'| 检查项 | 期望 | 说明 |
| --- | --- | --- |
| 依赖版本 | requirements 锁定 | 避免构建结果漂移 |
| 进程数 | 2 到 4 个 worker | 按 CPU 核数定 |
| 配置 | 全部来自环境变量 | 密钥不进仓库 |
| 迁移 | 启动前执行 upgrade head | 顺序不能反 |
| 健康检查 | GET /health 返回 200 | 容器探活用 |
| 日志 | 输出到 stdout | 由平台收集 |
| HTTPS | 反向代理终止 | 应用只跑内网 HTTP |
| 静态文件 | 由代理或 CDN 服务 | 减轻应用压力 |
| 时区 | 统一 UTC 存储 | 展示时再转本地 |

顺序建议：先备份数据库，再跑迁移，再启动新版本，最后观察错误率与延迟。'
FROM lesson WHERE slug = 'fa-deploy';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'yaml', 'docker-compose.yml：应用加数据库，一条命令起',
'services:
  web:
    build: .
    ports:
      - "8000:8000"
    environment:
      APP_ENV: prod
      APP_SECRET: change-me-in-real-deploy
      DATABASE_URL: postgresql+psycopg://app:secret@db:5432/booknotes
    depends_on:
      db:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "python", "healthcheck.py"]
      interval: 30s
      timeout: 5s
      retries: 3
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: app
      POSTGRES_PASSWORD: secret
      POSTGRES_DB: booknotes
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U app"]
      interval: 10s
      retries: 5
volumes:
  pgdata:'
FROM lesson WHERE slug = 'fa-deploy';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '上线阶段最常见的五个问题',
'① 用 uvicorn --reload 跑生产，代码一改就重启，性能也差。② 密钥写进镜像或仓库，被人拉走镜像等于拿到全部凭证。③ 忘记先跑迁移就启动新代码，接口报「列不存在」。④ 进程数与连接池相乘超过数据库上限，高峰期大量连接被拒。⑤ 只看容器是否在运行，不接错误率与延迟监控，出问题只能等用户反馈。'
FROM lesson WHERE slug = 'fa-deploy';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 本地 build 一次镜像并运行，访问 /health 与 /docs 确认可访问。② 把 workers 改成 4，观察启动日志里的进程数与内存占用。③ 用环境变量注入 APP_SECRET，重启后确认旧会话失效。④ 模拟一次忘跑迁移的启动，记录报错信息，并把「迁移后再启动」写进部署脚本。⑤ 用 ab 或 wrk 压一次 /books，对比 1 个 worker 与 2 个 worker 的吞吐差异。'
FROM lesson WHERE slug = 'fa-deploy';
