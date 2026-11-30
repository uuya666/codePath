-- 主流技术栈补课：Python / MySQL / Node.js / JavaScript / Linux 共 7 门
-- 全部幂等写入（按 slug / 标题 / sort_order 判重），可在已有库上重复执行

-- —— 标签 ——
INSERT INTO course_tag (name)
SELECT 'Python' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'Python');
INSERT INTO course_tag (name)
SELECT 'MySQL' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'MySQL');
INSERT INTO course_tag (name)
SELECT 'Node.js' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'Node.js');
INSERT INTO course_tag (name)
SELECT 'JavaScript' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'JavaScript');
INSERT INTO course_tag (name)
SELECT 'Linux' WHERE NOT EXISTS (SELECT 1 FROM course_tag WHERE name = 'Linux');

-- ============================================================
-- 课程 1：Python 编程入门
-- ============================================================
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'python-basics', 'Python 编程入门',
       '从动态类型、容器与函数到虚拟环境与 pytest，写出可维护的 Python 代码', 'BEGINNER', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'backend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'python-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '语言基础', 1 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '语言基础');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数据结构与函数', 2 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数据结构与函数');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '工程习惯', 3 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '工程习惯');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-syntax-types', '变量、类型与动态绑定', 1,
       'https://docs.python.org/3/tutorial/introduction.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '语言基础'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-syntax-types');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-control-flow', '分支、循环与推导式', 2,
       'https://docs.python.org/3/tutorial/controlflow.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '语言基础'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-control-flow');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-collections', '列表、字典与集合', 1,
       'https://docs.python.org/3/tutorial/datastructures.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据结构与函数'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-collections');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-functions', '函数、默认参数与可变默认值', 2,
       'https://docs.python.org/3/tutorial/controlflow.html#defining-functions',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据结构与函数'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-functions');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-venv-modules', '模块、包与虚拟环境', 1,
       'https://docs.python.org/3/tutorial/venv.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程习惯'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-venv-modules');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-errors-pytest', '异常处理与 pytest 起步', 2,
       'https://docs.pytest.org/en/stable/getting-started.html',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '工程习惯'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-errors-pytest');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Python 是动态类型语言：变量是「名字到对象的绑定」，不是带类型的盒子。名字本身没有类型，重新赋值可以指向另一种类型的对象；类型信息挂在对象上，用 type() 查看。', NULL
FROM lesson l WHERE l.slug = 'py-syntax-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '名字重新绑定',
       'name = "Ada"
age = 36
adult = age >= 18        # bool
age = "thirty-six"       # 合法：同一个名字改指向 str
print(type(age))         # <class ''str''>',
       NULL
FROM lesson l WHERE l.slug = 'py-syntax-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '两个真坑',
       '整数是任意精度不会溢出，浮点却有误差：0.1 + 0.2 不等于 0.3，金额一律用 decimal.Decimal。另外 is 比较的是对象身份，判断值相等要用 ==。', NULL
FROM lesson l WHERE l.slug = 'py-syntax-types'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'for 迭代任何可迭代对象，range 只是最常见的一种。需要下标时用 enumerate，需要并行遍历时用 zip，比手写 range(len(x)) 更清楚。推导式能一行生成列表或字典，但嵌套超过两层就该拆成函数。', NULL
FROM lesson l WHERE l.slug = 'py-control-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '枚举与推导式',
       'nums = [3, 1, 4, 1, 5]
evens = [n for n in nums if n % 2 == 0]
squares = {n: n * n for n in nums}

for i, n in enumerate(nums, start=1):
    print(i, n)',
       NULL
FROM lesson l WHERE l.slug = 'py-control-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '循环也有 else',
       'for 或 while 正常结束（没有 break）时会执行配套的 else，适合表达「遍历完都没找到」；一旦 break 就跳过。', NULL
FROM lesson l WHERE l.slug = 'py-control-flow'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'list 有序可重复，dict 按键索引（3.7 起保持插入顺序），set 去重且查找是平均 O(1)。判断「某个值在不在」时，set 或 dict 比 list 快一个量级，这也是把热点数据先转成集合的原因。', NULL
FROM lesson l WHERE l.slug = 'py-collections'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '常用操作',
       'user = {"id": 7, "name": "Ada", "roles": ["dev"]}
email = user.get("email", "")      # 不抛 KeyError
seen = {1, 2, 2, 3}                # {1, 2, 3}
ids = [u["id"] for u in users]     # 列表推导
user.setdefault("roles", []).append("ops")',
       NULL
FROM lesson l WHERE l.slug = 'py-collections'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '怎么选',
       '| 结构 | 特点 | 查找 |
| --- | --- | --- |
| list | 有序、可重复 | O(n) |
| tuple | 不可变、可作 dict 键 | O(n) |
| dict | 键值对、保序 | 平均 O(1) |
| set | 去重、可做交并差 | 平均 O(1) |',
       NULL
FROM lesson l WHERE l.slug = 'py-collections'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '函数是一等对象，可以当参数传、当返回值。默认参数在函数定义时求值一次，所以不要用列表、字典这类可变对象做默认值，否则多次调用会共享同一份状态。', NULL
FROM lesson l WHERE l.slug = 'py-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '默认值陷阱',
       'def add_tag(tag, tags=None):   # 正确：运行时新建
    tags = [] if tags is None else tags
    tags.append(tag)
    return tags

def bad(tag, tags=[]):        # 错误：所有调用共享同一个 list
    tags.append(tag)
    return tags',
       NULL
FROM lesson l WHERE l.slug = 'py-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '类型标注',
       'def total(prices: list[float]) -> float 这类标注运行时不做检查，但配合 mypy 能在提交前发现大部分参数错误，调用点也更好读。', NULL
FROM lesson l WHERE l.slug = 'py-functions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '模块是一个 .py 文件，包是带 __init__.py 的目录。项目用 venv 隔离依赖，把版本固定在 requirements.txt 或 pyproject.toml 里，别指望机器上全局装了什么。', NULL
FROM lesson l WHERE l.slug = 'py-venv-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '建环境并跑测试',
       'python -m venv .venv
source .venv/bin/activate       # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python -m pytest -q',
       NULL
FROM lesson l WHERE l.slug = 'py-venv-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '用 python -m',
       '启动工具优先写 python -m pytest / python -m pip，这样一定用当前解释器；直接敲 pytest 可能命中 PATH 里另一个 Python 装的可执行文件。', NULL
FROM lesson l WHERE l.slug = 'py-venv-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '只捕获你真正能处理的异常，不要用 except Exception: pass 把错误吞掉。业务失败用自定义异常表达，让上层决定重试还是提示用户。', NULL
FROM lesson l WHERE l.slug = 'py-errors-pytest'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '自定义异常与测试',
       'class QuotaExceeded(Exception):
    pass

def charge(user, amount):
    if amount > user.limit:
        raise QuotaExceeded(f"over limit: {amount}")
    return amount

# test_charge.py
import pytest

def test_charge_raises():
    with pytest.raises(QuotaExceeded):
        charge(user_with_limit(10), 100)',
       NULL
FROM lesson l WHERE l.slug = 'py-errors-pytest'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '测试先写边界',
       'pytest 用普通 assert，失败时自动展开变量值；@pytest.mark.parametrize 一行覆盖多组入参，异常路径也要有用例。', NULL
FROM lesson l WHERE l.slug = 'py-errors-pytest'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- ============================================================
-- 课程 2：Python 数据处理与自动化
-- ============================================================
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'python-data-automation', 'Python 数据处理与自动化',
       '用 pathlib、requests 与 pandas 把表格、接口和重复劳动脚本化', 'INTERMEDIATE', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'backend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'python-data-automation');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '文件与网络', 1 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '文件与网络');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '表格数据', 2 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '表格数据');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '脚本化交付', 3 FROM course co
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '脚本化交付');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-paths-files', 'pathlib 与文件读写', 1,
       'https://docs.python.org/3/library/pathlib.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与网络'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-paths-files');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-requests-api', 'requests：超时、重试与分页', 2,
       'https://requests.readthedocs.io/en/latest/user/quickstart/',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与网络'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-requests-api');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-dataframe-basics', 'DataFrame：读取与筛选', 1,
       'https://pandas.pydata.org/docs/user_guide/10min.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表格数据'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-dataframe-basics');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-clean-groupby', '缺失值、类型与分组聚合', 2,
       'https://pandas.pydata.org/docs/user_guide/missing_data.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表格数据'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-clean-groupby');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-cli-argparse', '用 argparse 写可复用脚本', 1,
       'https://docs.python.org/3/library/argparse.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '脚本化交付'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-cli-argparse');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'pd-logging-rerun', '日志与失败可重跑', 2,
       'https://docs.python.org/3/howto/logging.html',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '脚本化交付'
WHERE co.slug = 'python-data-automation'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'pd-logging-rerun');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'pathlib 把路径当成对象，用 / 拼接、用 glob 查找，跨平台不用操心分隔符。读写文件时显式指定 encoding="utf-8"，否则 Windows 上中文容易乱码。', NULL
FROM lesson l WHERE l.slug = 'pd-paths-files'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '遍历当月账单文件',
       'from pathlib import Path

data_dir = Path("data") / "2026-11"
for csv in sorted(data_dir.glob("*.csv")):
    with csv.open(encoding="utf-8") as f:
        header = f.readline().strip()
    print(csv.name, header)',
       NULL
FROM lesson l WHERE l.slug = 'pd-paths-files'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '大文件别一次读进来',
       '用 with 保证异常时也关闭句柄；几百 MB 的日志逐行迭代处理，不要 readlines() 全量进内存。', NULL
FROM lesson l WHERE l.slug = 'pd-paths-files'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'requests 一定要设 timeout，默认无限等待会让脚本挂死。分页接口按 page 递增，直到返回空页或达到总量上限；4xx/5xx 用 raise_for_status 直接抛错，别让错误数据流进下一步。', NULL
FROM lesson l WHERE l.slug = 'pd-requests-api'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '带超时的分页抓取',
       'import requests

def fetch_page(url, page):
    resp = requests.get(url, params={"page": page, "size": 100}, timeout=5)
    resp.raise_for_status()
    return resp.json()["data"]

rows = []
page = 1
while True:
    data = fetch_page(API, page)
    rows.extend(data["items"])
    if not data.get("hasNext"):
        break
    page += 1',
       NULL
FROM lesson l WHERE l.slug = 'pd-requests-api'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '只重试幂等的请求',
       'GET 加指数退避重试（tenacity 或 urllib3 Retry）；POST 默认不重试，除非有幂等键，否则会重复下单。', NULL
FROM lesson l WHERE l.slug = 'pd-requests-api'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'pandas 的核心是 DataFrame：带列名的二维表。读入后先看 dtypes 和 head，确认日期、金额没被当成字符串，否则后面的比较和排序会悄悄出错。', NULL
FROM lesson l WHERE l.slug = 'pd-dataframe-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '读取与布尔筛选',
       'import pandas as pd

df = pd.read_csv("orders.csv", parse_dates=["created_at"])
print(df.dtypes, df.head())

hot = df[(df["amount"] > 100) & (df["status"] == "PAID")]
ids = df.loc[hot.index, ["id", "amount"]]',
       NULL
FROM lesson l WHERE l.slug = 'pd-dataframe-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '常用操作',
       '| 需求 | 写法 | 注意 |
| --- | --- | --- |
| 条件筛选 | df[df.a > 1] | 多条件用 & / \|，各自加括号 |
| 选列 | df[["a", "b"]] | 需要独立副本时 .copy() |
| 排序 | df.sort_values("a", ascending=False) | 默认不改原表 |
| 去重 | df.drop_duplicates(["id"]) | 保留 first/last |',
       NULL
FROM lesson l WHERE l.slug = 'pd-dataframe-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '缺失值先统计再处理：dropna 会丢行，fillna 必须符合业务含义（金额填 0 和填均值是两件事）。类型不对先用 astype 转，再参与计算。分组聚合通常比重循环快一到两个量级。', NULL
FROM lesson l WHERE l.slug = 'pd-clean-groupby'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '清洗后按城市汇总',
       'df = df.copy()
df["city"] = df["city"].fillna("未知")
df["amount"] = df["amount"].astype(float)

summary = (df.groupby("city", as_index=False)
             .agg(orders=("id", "count"), gmv=("amount", "sum"))
             .sort_values("gmv", ascending=False))',
       NULL
FROM lesson l WHERE l.slug = 'pd-clean-groupby'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'SettingWithCopyWarning',
       '链式索引后赋值容易只改到副本：先 df = df.copy() 或用 .loc[mask, col] = value，警告别忽略。', NULL
FROM lesson l WHERE l.slug = 'pd-clean-groupby'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '把脚本参数化：日期区间、输入文件、是否 dry-run。argparse 自带 --help、类型校验和错误提示，比手工解析 sys.argv 稳得多。', NULL
FROM lesson l WHERE l.slug = 'pd-cli-argparse'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '入口与参数',
       'import argparse

def main() -> int:
    p = argparse.ArgumentParser(description="导出日订单汇总")
    p.add_argument("--date", required=True, help="YYYY-MM-DD")
    p.add_argument("--dry-run", action="store_true")
    args = p.parse_args()
    return 0 if export(args.date, args.dry_run) else 1

if __name__ == "__main__":
    raise SystemExit(main())',
       NULL
FROM lesson l WHERE l.slug = 'pd-cli-argparse'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '退出码要有意义',
       '成功返回 0、失败返回非 0，定时任务和 CI 才知道这次跑挂了；异常信息打到 stderr，别只 print。', NULL
FROM lesson l WHERE l.slug = 'pd-cli-argparse'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'print 只适合临时调试。生产脚本用 logging 输出带时间、级别和模块的记录，出错时能从断点重跑，而不是从头再来一遍。', NULL
FROM lesson l WHERE l.slug = 'pd-logging-rerun'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'python', '记录失败并继续',
       'import logging

logging.basicConfig(level=logging.INFO,
                    format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("etl")

for row in rows:
    try:
        load(row)
    except Exception:
        log.exception("load failed: %s", row["id"])',
       NULL
FROM lesson l WHERE l.slug = 'pd-logging-rerun'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '检查点',
       '把已处理的主键落盘，重跑时跳过；脚本敢在半夜自动执行的前提，是失败后能安全地再跑一次。', NULL
FROM lesson l WHERE l.slug = 'pd-logging-rerun'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- ============================================================
-- 课程 3：MySQL 数据库入门
-- ============================================================
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'mysql-database-basics', 'MySQL 数据库入门',
       '建表、查询、关联与事务，掌握业务开发每天都会用到的那些 SQL', 'BEGINNER', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'backend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'mysql-database-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '表与查询', 1 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '表与查询');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '关联与事务', 2 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '关联与事务');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '账号与运维', 3 FROM course co
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '账号与运维');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-table-design', '建表：主键、约束与类型选择', 1,
       'https://dev.mysql.com/doc/refman/8.4/en/create-table.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表与查询'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-table-design');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-select-basics', 'SELECT、WHERE 与排序分页', 2,
       'https://dev.mysql.com/doc/refman/8.4/en/select.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '表与查询'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-select-basics');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-join-aggregate', 'JOIN 与聚合', 1,
       'https://dev.mysql.com/doc/refman/8.4/en/join.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '关联与事务'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-join-aggregate');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-transaction', '事务与隔离级别', 2,
       'https://dev.mysql.com/doc/refman/8.4/en/innodb-transaction-isolation-levels.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '关联与事务'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-transaction');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-user-grant', '账号、权限与最小授权', 1,
       'https://dev.mysql.com/doc/refman/8.4/en/privileges-provided.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '账号与运维'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-user-grant');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-backup-export', '导入导出与备份', 2,
       'https://dev.mysql.com/doc/refman/8.4/en/mysqldump.html',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '账号与运维'
WHERE co.slug = 'mysql-database-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-backup-export');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '主键用自增 BIGINT 或业务唯一键；金额用 DECIMAL(12,2)，不要用 FLOAT；时间统一 DATETIME，并约定存的是哪个时区。字符集固定 utf8mb4，避免 emoji 写不进去。', NULL
FROM lesson l WHERE l.slug = 'mysql-table-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '订单表',
       'CREATE TABLE orders (
  id          BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id     BIGINT NOT NULL,
  amount      DECIMAL(12,2) NOT NULL,
  status      VARCHAR(16) NOT NULL DEFAULT ''CREATED'',
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_user_created (user_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;',
       NULL
FROM lesson l WHERE l.slug = 'mysql-table-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '类型选择',
       '| 场景 | 建议类型 | 说明 |
| --- | --- | --- |
| 主键 | BIGINT UNSIGNED AUTO_INCREMENT | 短、单调递增，页分裂少 |
| 金额 | DECIMAL(12,2) | 定点数，无浮点误差 |
| 短状态 | VARCHAR(16) 或 TINYINT | 用编码比中文省空间 |
| 长正文 | TEXT | 不参与索引，单独表更好 |',
       NULL
FROM lesson l WHERE l.slug = 'mysql-table-design'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'SELECT 只取需要的列，别写 SELECT *。WHERE 的条件要能命中索引；排序字段没有索引会触发 filesort，数据量大时就是慢查询。分页永远和确定的 ORDER BY 一起写，否则翻页结果会漂移。', NULL
FROM lesson l WHERE l.slug = 'mysql-select-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '按用户查最近订单',
       'SELECT id, amount, status
FROM orders
WHERE user_id = 42
  AND created_at >= ''2026-11-01''
ORDER BY created_at DESC
LIMIT 20 OFFSET 0;',
       NULL
FROM lesson l WHERE l.slug = 'mysql-select-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '分页的 offset 是成本',
       'LIMIT 100000, 20 会先扫掉前十万行再丢弃；深分页改用游标（remember last id）或延迟关联，见进阶课。', NULL
FROM lesson l WHERE l.slug = 'mysql-select-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JOIN 要清楚谁驱动谁：小结果集驱动大表。一对多关联后再聚合，SUM 会被重复行放大，先确认粒度再写 GROUP BY。', NULL
FROM lesson l WHERE l.slug = 'mysql-join-aggregate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '用户订单数与 GMV',
       'SELECT u.id, u.name, COUNT(o.id) AS order_cnt, SUM(o.amount) AS gmv
FROM users u
LEFT JOIN orders o ON o.user_id = u.id AND o.status = ''PAID''
GROUP BY u.id, u.name
HAVING order_cnt > 0;',
       NULL
FROM lesson l WHERE l.slug = 'mysql-join-aggregate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'ON 和 WHERE 不一样',
       'LEFT JOIN 的右表过滤条件写在 ON 里是「先过滤再关联」，写在 WHERE 里会把空行过滤掉，语义退化成 INNER JOIN。', NULL
FROM lesson l WHERE l.slug = 'mysql-join-aggregate'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '事务保证一组写操作要么全成要么全败。InnoDB 默认 REPEATABLE READ，同一事务里反复读到的快照一致；跨行转账这类操作必须在同一个事务内完成。', NULL
FROM lesson l WHERE l.slug = 'mysql-transaction'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '转账',
       'START TRANSACTION;
UPDATE account SET balance = balance - 100 WHERE id = 1;
UPDATE account SET balance = balance + 100 WHERE id = 2;
COMMIT;

-- 任一步失败就 ROLLBACK;',
       NULL
FROM lesson l WHERE l.slug = 'mysql-transaction'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '隔离级别',
       '| 级别 | 脏读 | 不可重复读 | 幻读 |
| --- | --- | --- | --- |
| READ UNCOMMITTED | 可能 | 可能 | 可能 |
| READ COMMITTED | 否 | 可能 | 可能 |
| REPEATABLE READ | 否 | 否 | InnoDB 靠间隙锁基本避免 |
| SERIALIZABLE | 否 | 否 | 否（串行执行） |',
       NULL
FROM lesson l WHERE l.slug = 'mysql-transaction'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '应用账号只给必要的库表权限，不要拿 root 跑业务。MySQL 的权限按「账号 + 来源主机」生效，改完执行 FLUSH PRIVILEGES 让权限表重新加载。', NULL
FROM lesson l WHERE l.slug = 'mysql-user-grant'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '最小授权',
       'CREATE USER ''app''@''10.0.%'' IDENTIFIED BY ''强密码'';
GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO ''app''@''10.0.%'';
REVOKE DELETE ON shop.audit_log FROM ''app''@''10.0.%'';
FLUSH PRIVILEGES;',
       NULL
FROM lesson l WHERE l.slug = 'mysql-user-grant'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'DDL 权限单独给',
       'ALTER、DROP 只留给迁移账号；业务账号能改表结构，意味着一次误操作就能删掉线上字段。', NULL
FROM lesson l WHERE l.slug = 'mysql-user-grant'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '逻辑备份用 mysqldump，恢复前确认字符集与 SQL 模式一致；大库用物理备份（xtrabackup）更快。备份必须定期演练恢复，没验证过的备份等于没有。', NULL
FROM lesson l WHERE l.slug = 'mysql-backup-export'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '备份与恢复',
       'mysqldump -u root -p --single-transaction --routines shop > shop-20261130.sql
mysql -u root -p shop < shop-20261130.sql',
       NULL
FROM lesson l WHERE l.slug = 'mysql-backup-export'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '--single-transaction',
       'InnoDB 表加这个参数能得到一致性快照且不锁表；但它不包含非事务表的写入，混合引擎的库要额外注意。', NULL
FROM lesson l WHERE l.slug = 'mysql-backup-export'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- ============================================================
-- 课程 4：MySQL 索引与慢查询优化
-- ============================================================
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'mysql-index-tuning', 'MySQL 索引与慢查询优化',
       '从 B+ 树到 EXPLAIN，把真实慢查询定位并改掉', 'ADVANCED', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'backend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'mysql-index-tuning');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '索引原理', 1 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '索引原理');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '慢查询定位', 2 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '慢查询定位');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '常见陷阱', 3 FROM course co
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '常见陷阱');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-btree-cluster', 'B+ 树与聚簇索引', 1,
       'https://dev.mysql.com/doc/refman/8.4/en/innodb-index-types.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引原理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-btree-cluster');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-composite-index', '联合索引与最左前缀', 2,
       'https://dev.mysql.com/doc/refman/8.4/en/multiple-column-indexes.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '索引原理'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-composite-index');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-explain', '读懂 EXPLAIN', 1,
       'https://dev.mysql.com/doc/refman/8.4/en/explain-output.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '慢查询定位'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-explain');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-slowlog', '慢日志与 TopN 归因', 2,
       'https://dev.mysql.com/doc/refman/8.4/en/slow-query-log.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '慢查询定位'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-slowlog');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-locks', '行锁、间隙锁与死锁', 1,
       'https://dev.mysql.com/doc/refman/8.4/en/innodb-locking.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '常见陷阱'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-locks');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mysql-deep-paging', '深分页与覆盖索引', 2,
       'https://dev.mysql.com/doc/refman/8.4/en/limit-optimization.html',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '常见陷阱'
WHERE co.slug = 'mysql-index-tuning'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mysql-deep-paging');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'InnoDB 的主键是聚簇索引：整行数据就存在主键 B+ 树的叶子节点上。二级索引的叶子只存「索引列 + 主键值」，所以按二级索引查整行要再回表一次。', NULL
FROM lesson l WHERE l.slug = 'mysql-btree-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三种访问路径',
       '| 索引 | 叶子存什么 | 代价 |
| --- | --- | --- |
| 聚簇（主键） | 整行数据 | 一次定位 |
| 二级索引 | 主键值 | 命中后回表一次 |
| 覆盖索引 | 查询需要的列 | 无需回表 |',
       NULL
FROM lesson l WHERE l.slug = 'mysql-btree-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '主键要短且递增',
       '随机 UUID 做主键会让插入落在 B+ 树各处、频繁页分裂；BIGINT 自增的顺序写更友好。字符串主键尽量短，因为每个二级索引都要存一份。', NULL
FROM lesson l WHERE l.slug = 'mysql-btree-cluster'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '联合索引按定义顺序排序，遵循最左前缀：(a,b,c) 能支持 a、a+b、a+b+c 的等值查询，单独查 b 或 c 用不上。范围条件会截断后面的列，所以等值条件写在前面、范围条件放在最后。', NULL
FROM lesson l WHERE l.slug = 'mysql-composite-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '哪些写法用得上 (user_id, status, created_at)',
       '-- 用满三列，且排序直接借索引顺序
SELECT id FROM orders
WHERE user_id = 42 AND status = ''PAID''
ORDER BY created_at DESC LIMIT 20;

-- 只用得到 user_id
SELECT id FROM orders WHERE status = ''PAID'';',
       NULL
FROM lesson l WHERE l.slug = 'mysql-composite-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '索引不是越多越好',
       '每个索引都要占空间、拖慢写入，并且要跟着主键一起维护。给高频查询建最小够用的索引，定期用 sys.schema_unused_indexes 清理从未命中的索引。', NULL
FROM lesson l WHERE l.slug = 'mysql-composite-index'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'EXPLAIN 只看四件事：type 有没有退化、key 是不是预期索引、rows 估算大不大、Extra 里有没有 Using filesort 或 Using temporary。', NULL
FROM lesson l WHERE l.slug = 'mysql-explain'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '看执行计划',
       'EXPLAIN SELECT id, amount FROM orders
WHERE user_id = 42 AND created_at >= ''2026-11-01''
ORDER BY created_at DESC LIMIT 20;',
       NULL
FROM lesson l WHERE l.slug = 'mysql-explain'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, 'type 从好到坏',
       '| type | 含义 | 判断 |
| --- | --- | --- |
| const | 主键或唯一键等值命中一行 | 最好 |
| ref | 普通索引等值匹配 | 常见且可接受 |
| range | 索引范围扫描 | 可接受 |
| index | 扫整棵索引树 | 需要警惕 |
| ALL | 全表扫描 | 优先优化 |',
       NULL
FROM lesson l WHERE l.slug = 'mysql-explain'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '先开慢日志拿到真实慢 SQL，再用 pt-query-digest 汇总 TopN，别凭感觉加索引。重点关注「总耗时 = 平均耗时 × 次数」，高频小慢往往比偶发大查询更值得修。', NULL
FROM lesson l WHERE l.slug = 'mysql-slowlog'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '开启并查看慢日志',
       'SET GLOBAL slow_query_log = ON;
SET GLOBAL long_query_time = 1;
SHOW VARIABLES LIKE ''slow_query_log_file'';

-- 按总耗时排序的 TopN 需要 pt-query-digest 解析日志文件',
       NULL
FROM lesson l WHERE l.slug = 'mysql-slowlog'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '优先查扫描行数',
       'Rows_examined 远大于返回行数，说明索引没吃上或者在回表；先修扫描量，再谈缓存和硬件。', NULL
FROM lesson l WHERE l.slug = 'mysql-slowlog'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'InnoDB 的行锁加在索引上：更新条件没有索引时会退化成锁全表。REPEATABLE READ 下范围条件还会加间隙锁，两个事务以不同顺序加锁就可能死锁，InnoDB 会回滚代价小的一方。', NULL
FROM lesson l WHERE l.slug = 'mysql-locks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '交叉加锁导致死锁',
       '-- 事务 A
BEGIN;
UPDATE account SET balance = balance - 10 WHERE id = 1;

-- 事务 B 同时
BEGIN;
UPDATE account SET balance = balance - 10 WHERE id = 2;

-- A 再改 id = 2、B 再改 id = 1 → 互相等待已持有的行锁',
       NULL
FROM lesson l WHERE l.slug = 'mysql-locks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '统一加锁顺序',
       '按主键升序批量更新能消掉大部分死锁；业务层仍要捕获死锁异常并重试，因为锁等待超时与死锁是并发系统常态。', NULL
FROM lesson l WHERE l.slug = 'mysql-locks'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'LIMIT 1000000, 20 要先扫一百万行再丢弃，越翻越慢。要么记住上一页最后一条的 id 做游标分页，要么用延迟关联先取主键再回表。', NULL
FROM lesson l WHERE l.slug = 'mysql-deep-paging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '两种替代写法',
       '-- 游标：上一页最后一条 id = 1000000
SELECT id, amount FROM orders
WHERE id > 1000000
ORDER BY id LIMIT 20;

-- 延迟关联：先只查主键，再回表取整行
SELECT o.* FROM orders o
JOIN (SELECT id FROM orders ORDER BY id LIMIT 1000000, 20) t ON t.id = o.id;',
       NULL
FROM lesson l WHERE l.slug = 'mysql-deep-paging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '覆盖索引省掉回表',
       '如果查询只需要索引里已有的列（例如 SELECT id FROM orders WHERE user_id = ?），EXPLAIN 会显示 Using index，不再回表，深分页的代价会小很多。', NULL
FROM lesson l WHERE l.slug = 'mysql-deep-paging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- ============================================================
-- 课程 5：Node.js 服务端入门
-- ============================================================
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'nodejs-server-basics', 'Node.js 服务端入门',
       '事件循环、模块系统到 Express 接口与连接池，搭一个能上线的 Node 服务', 'BEGINNER', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'backend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'nodejs-server-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '运行时基础', 1 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '运行时基础');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'HTTP 服务', 2 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'HTTP 服务');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '数据与稳定性', 3 FROM course co
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '数据与稳定性');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-event-loop', '事件循环与异步模型', 1,
       'https://nodejs.org/docs/latest/api/event-loop.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运行时基础'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-event-loop');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-modules', 'CommonJS 与 ESM', 2,
       'https://nodejs.org/docs/latest/api/esm.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运行时基础'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-modules');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-http-server', '用原生 http 起一个服务', 1,
       'https://nodejs.org/docs/latest/api/http.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'HTTP 服务'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-http-server');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-express', 'Express 路由与中间件', 2,
       'https://expressjs.com/en/guide/using-middleware.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'HTTP 服务'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-express');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-async-errors', 'Promise、async/await 与错误处理', 1,
       'https://nodejs.org/docs/latest/api/process.html#event-unhandledrejection',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据与稳定性'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-async-errors');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'node-db-pool', '连接池与优雅退出', 2,
       'https://sidorares.github.io/node-mysql2/docs',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '数据与稳定性'
WHERE co.slug = 'nodejs-server-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'node-db-pool');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Node 用单线程执行 JS，I/O 交给 libuv 的线程池和内核。事件循环按阶段推进：timers、pending、poll、check、close，每个阶段之间会清空微任务队列（Promise 回调）。', NULL
FROM lesson l WHERE l.slug = 'node-event-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '阶段与典型回调',
       '| 阶段 | 处理内容 |
| --- | --- |
| timers | setTimeout / setInterval |
| poll | I/O 回调（文件、网络） |
| check | setImmediate |
| close | socket 关闭回调 |',
       NULL
FROM lesson l WHERE l.slug = 'node-event-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'CPU 密集会堵住所有人',
       '一段几百毫秒的同步计算会卡住整个进程的请求处理。把它放进 worker_threads 或独立服务，而不是以为 await 一下就不占线程。', NULL
FROM lesson l WHERE l.slug = 'node-event-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'CommonJS 用 require / module.exports，运行时同步加载；ESM 用 import / export，静态解析、可以做 tree-shaking。Node 12 起支持 ESM，需要 .mjs 后缀或 package.json 里写 type: module。', NULL
FROM lesson l WHERE l.slug = 'node-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '两种写法',
       '// ESM
import { readFile } from "node:fs/promises";
export async function load(p) {
  return JSON.parse(await readFile(p, "utf8"));
}

// CommonJS
const { readFile } = require("node:fs/promises");
module.exports = { load };',
       NULL
FROM lesson l WHERE l.slug = 'node-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '别在一个包里混用',
       'ESM 里没有 __dirname，用 import.meta.url 推导；CommonJS 里不能直接 import。同一个项目统一一种模块系统，能省下大量奇怪问题。', NULL
FROM lesson l WHERE l.slug = 'node-modules'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '原生 http 模块足够看清请求生命周期：解析 URL、读 body、写状态码与 Content-Type、结束响应。理解这一层，再用框架就不会只会在黑盒里调 API。', NULL
FROM lesson l WHERE l.slug = 'node-http-server'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '最小 HTTP 服务',
       'import http from "node:http";

const server = http.createServer((req, res) => {
  if (req.method === "GET" && req.url === "/health") {
    res.writeHead(200, { "content-type": "application/json" });
    return res.end(JSON.stringify({ ok: true }));
  }
  res.writeHead(404).end();
});

server.listen(3000, () => console.log("listening on 3000"));',
       NULL
FROM lesson l WHERE l.slug = 'node-http-server'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '请求体必须处理掉',
       '没读完的 body 会让连接无法复用甚至挂住：要么读取消费，要么显式 req.destroy()，错误分支也别忘。', NULL
FROM lesson l WHERE l.slug = 'node-http-server'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Express 用中间件把请求串成管道：日志、鉴权、参数校验、路由、错误处理。注册顺序就是执行顺序；错误中间件必须写四个参数才会被识别。', NULL
FROM lesson l WHERE l.slug = 'node-express'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '路由与错误处理',
       'import express from "express";

const app = express();
app.use(express.json());

app.get("/api/v1/courses/:slug", async (req, res, next) => {
  try {
    const course = await findCourse(req.params.slug);
    if (!course) return res.status(404).json({ message: "not found" });
    res.json(course);
  } catch (err) {
    next(err);
  }
});

app.use((err, req, res, next) => {
  res.status(500).json({ message: "internal error" });
});',
       NULL
FROM lesson l WHERE l.slug = 'node-express'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'async 错误要手动 next',
       'Express 4 不会自动捕获 async 路由里抛出的异常，必须 catch 后 next(err)。Express 5 才支持自动传递，升级前别赌。', NULL
FROM lesson l WHERE l.slug = 'node-express'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Promise 的 rejection 没人处理会变成 unhandledRejection，默认可能直接让进程退出。并发用 Promise.all（有一个失败就整体失败），允许部分失败用 allSettled。', NULL
FROM lesson l WHERE l.slug = 'node-async-errors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '并发与兜底',
       'const results = await Promise.allSettled(urls.map((u) => fetch(u)));
const ok = results.filter((r) => r.status === "fulfilled").length;
console.log(`ok ${ok}/${urls.length}`);

process.on("unhandledRejection", (err) => {
  console.error("unhandled", err);
  process.exit(1);
});',
       NULL
FROM lesson l WHERE l.slug = 'node-async-errors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '并发要限流',
       '几百个请求同时打出去会把下游打挂。大列表用 for await 串行，或用 p-limit 控制并发数。', NULL
FROM lesson l WHERE l.slug = 'node-async-errors'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '数据库连接是稀缺资源：用连接池复用，查询完自动归还；进程退出前先关闭池，避免连接泄漏把库的连接数吃满。', NULL
FROM lesson l WHERE l.slug = 'node-db-pool'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '连接池与优雅退出',
       'import mysql from "mysql2/promise";

const pool = mysql.createPool({
  host, user, database,
  connectionLimit: 10,
});

export async function query(sql, params) {
  const [rows] = await pool.execute(sql, params);
  return rows;
}

process.on("SIGTERM", async () => {
  await pool.end();
  process.exit(0);
});',
       NULL
FROM lesson l WHERE l.slug = 'node-db-pool'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '参数用占位符',
       'execute 的 ? 占位符既防注入，又能复用预编译计划；字符串拼接 SQL 是安全与性能的双重损失。', NULL
FROM lesson l WHERE l.slug = 'node-db-pool'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- ============================================================
-- 课程 6：JavaScript 语言核心
-- ============================================================
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'javascript-core', 'JavaScript 语言核心',
       '类型、作用域、this 与异步：把 JS 最容易踩的坑一次讲清楚', 'BEGINNER', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'frontend'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'javascript-core');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '类型与作用域', 1 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '类型与作用域');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '函数与对象', 2 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '函数与对象');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '异步与模块', 3 FROM course co
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '异步与模块');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-types-equality', '类型、转换与相等', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web/JavaScript/Equality_comparisons_and_sameness',
       '演示内容·基于 MDN 概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '类型与作用域'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-types-equality');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-scope-closure', '作用域、提升与闭包', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web/JavaScript/Closures',
       '演示内容·基于 MDN 概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '类型与作用域'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-scope-closure');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-this-binding', 'this 与四种绑定', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web/JavaScript/Reference/Operators/this',
       '演示内容·基于 MDN 概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与对象'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-this-binding');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-array-object', '数组与对象的常用方法', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web/JavaScript/Reference/Global_Objects/Array',
       '演示内容·基于 MDN 概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与对象'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-array-object');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-promise-async', '回调、Promise 与 async/await', 1,
       'https://developer.mozilla.org/zh-CN/docs/Web/JavaScript/Guide/Using_promises',
       '演示内容·基于 MDN 概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步与模块'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-promise-async');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'js-event-loop', 'ESM 与事件循环', 2,
       'https://developer.mozilla.org/zh-CN/docs/Web/JavaScript/Event_loop',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步与模块'
WHERE co.slug = 'javascript-core'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'js-event-loop');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JS 有七种原始类型（string、number、boolean、null、undefined、symbol、bigint）和对象。== 会做隐式类型转换，=== 不会；日常一律用 ===，唯一例外是判断空值可以写 x == null。', NULL
FROM lesson l WHERE l.slug = 'js-types-equality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '转换与相等',
       '"1" == 1            // true
"1" === 1           // false
NaN === NaN         // false
Number.isNaN(NaN)   // true
null == undefined   // true
null === undefined  // false',
       NULL
FROM lesson l WHERE l.slug = 'js-types-equality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '容易记错的三条',
       '| 表达式 | 结果 | 原因 |
| --- | --- | --- |
| [] == false | true | 空数组转成空字符串再转 0 |
| "0" == false | true | 两边都转成 0 |
| Object.is(NaN, NaN) | true | 唯一可靠的 NaN 判断 |',
       NULL
FROM lesson l WHERE l.slug = 'js-types-equality'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'var 是函数作用域并会提升（声明前访问得到 undefined）；let / const 是块级作用域，存在暂时性死区，声明前访问直接报错。闭包是函数记住了定义时的词法环境，即使外层已经返回。', NULL
FROM lesson l WHERE l.slug = 'js-scope-closure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '闭包与循环变量',
       'for (var i = 0; i < 3; i++) setTimeout(() => console.log(i)); // 3 3 3
for (let j = 0; j < 3; j++) setTimeout(() => console.log(j)); // 0 1 2

function counter() {
  let n = 0;
  return () => ++n;   // 闭包持有 n
}
const next = counter();
next(); next();       // 2',
       NULL
FROM lesson l WHERE l.slug = 'js-scope-closure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '闭包也会占内存',
       '闭包引用的变量不会被回收。事件监听、定时器里持有大对象时要记得清理，否则就是内存泄漏。', NULL
FROM lesson l WHERE l.slug = 'js-scope-closure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'this 由调用方式决定，而不是定义位置：普通调用在严格模式下是 undefined、方法调用指向调用者、call/apply 显式指定、new 指向新对象。箭头函数没有自己的 this，取外层作用域的值。', NULL
FROM lesson l WHERE l.slug = 'js-this-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '方法被拆开后丢了 this',
       'const obj = {
  name: "cp",
  regular() { return this.name; },
  arrow: () => this?.name,
};

obj.regular();        // "cp"
const f = obj.regular;
f();                  // undefined（严格模式）
obj.regular.call(obj); // "cp"',
       NULL
FROM lesson l WHERE l.slug = 'js-this-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '回调里的 this',
       '把方法当回调传出去最容易丢 this：用箭头函数包一层、bind 绑定，或者干脆写成箭头属性。React 类组件时代的 bind 就是为这个。', NULL
FROM lesson l WHERE l.slug = 'js-this-binding'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'map / filter / reduce 是数据转换的基本盘，都不改原数组；sort、splice、reverse 会原地修改，在状态管理里先复制再操作。', NULL
FROM lesson l WHERE l.slug = 'js-array-object'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '常用组合',
       'const orders = [{ amount: 30 }, { amount: 120 }];

const total = orders.reduce((sum, o) => sum + o.amount, 0);
const paid = orders.filter((o) => o.amount > 50);
const sorted = [...orders].sort((a, b) => a.amount - b.amount);

const { amount, ...rest } = orders[0];   // 解构 + 剩余
const merged = { ...orders[0], id: 1 };  // 浅拷贝合并',
       NULL
FROM lesson l WHERE l.slug = 'js-array-object'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '改不改原数组',
       '| 方法 | 是否原地修改 | 用途 |
| --- | --- | --- |
| map | 否 | 一对一映射 |
| filter | 否 | 筛选 |
| reduce | 否 | 汇总 |
| sort | 是 | 排序（需传比较函数） |',
       NULL
FROM lesson l WHERE l.slug = 'js-array-object'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Promise 有 pending / fulfilled / rejected 三态，状态一旦改变就固定。async 函数返回 Promise，await 只是等待它 settle；错误用 try/catch 捕获。', NULL
FROM lesson l WHERE l.slug = 'js-promise-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '带错误处理的请求',
       'async function load(id) {
  try {
    const res = await fetch(`/api/v1/items/${id}`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return await res.json();
  } catch (err) {
    console.error("load failed", err);
    throw err;
  }
}',
       NULL
FROM lesson l WHERE l.slug = 'js-promise-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'await 在循环里是串行',
       'for 循环里 await 会一个接一个执行；需要并发用 Promise.all，但要控制数量，别把下游打满。', NULL
FROM lesson l WHERE l.slug = 'js-promise-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '浏览器事件循环分宏任务（setTimeout、I/O）与微任务（Promise.then、queueMicrotask）。每执行完一个宏任务就清空微任务队列，所以 Promise 总是排在 setTimeout 前面。', NULL
FROM lesson l WHERE l.slug = 'js-event-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'javascript', '输出顺序',
       'console.log("1");
setTimeout(() => console.log("2"));
Promise.resolve().then(() => console.log("3"));
console.log("4");
// 1 4 3 2',
       NULL
FROM lesson l WHERE l.slug = 'js-event-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, 'ESM 是静态的',
       'import 会被提升且必须在顶层；模块顶层 await 只有 ESM 支持。循环依赖在 ESM 里表现为暂时性死区报错，拆分模块比硬扛更省事。', NULL
FROM lesson l WHERE l.slug = 'js-event-loop'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- ============================================================
-- 课程 7：Linux 与命令行实战
-- ============================================================
INSERT INTO course (category_id, slug, title, summary, difficulty, status, updated_at, created_at)
SELECT c.id, 'linux-command-line', 'Linux 与命令行实战',
       '文件、权限、进程、网络与排障，日常开发最常用的命令组合', 'BEGINNER', 'PUBLISHED',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM course_category c
WHERE c.code = 'ops'
  AND NOT EXISTS (SELECT 1 FROM course WHERE slug = 'linux-command-line');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '文件与权限', 1 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '文件与权限');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '进程与网络', 2 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '进程与网络');
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '脚本与排障', 3 FROM course co
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '脚本与排障');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-fs-commands', '目录结构与文件命令', 1,
       'https://man7.org/linux/man-pages/man7/hier.7.html',
       '演示内容·基于 man 手册概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与权限'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-fs-commands');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-permissions', '权限、属主与 chmod', 2,
       'https://man7.org/linux/man-pages/man1/chmod.1.html',
       '演示内容·基于 man 手册概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件与权限'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-permissions');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-process', '进程与资源：ps、top、kill', 1,
       'https://man7.org/linux/man-pages/man1/ps.1.html',
       '演示内容·基于 man 手册概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进程与网络'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-process');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-network', '端口与连通性：ss、curl', 2,
       'https://man7.org/linux/man-pages/man8/ss.8.html',
       '演示内容·基于 man 手册概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '进程与网络'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-network');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-pipe-script', '管道、重定向与 shell 脚本', 1,
       'https://www.gnu.org/software/bash/manual/bash.html',
       '演示内容·基于官方手册概念摘要·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '脚本与排障'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-pipe-script');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'linux-troubleshoot', '日志、磁盘与内存排查', 2,
       'https://man7.org/linux/man-pages/man1/journalctl.1.html',
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '脚本与排障'
WHERE co.slug = 'linux-command-line'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'linux-troubleshoot');

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '常见目录：/etc 放配置、/var 放可变数据与日志、/usr 放程序、/home 放用户文件、/tmp 放临时文件。用绝对路径操作，避免在错误目录执行删除。', NULL
FROM lesson l WHERE l.slug = 'linux-fs-commands'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '找文件、算占用',
       'ls -lah /var/log
find /var/log -name "*.log" -mtime +7
du -sh /var/log/* | sort -h | tail -5
df -h',
       NULL
FROM lesson l WHERE l.slug = 'linux-fs-commands'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '四个高频命令',
       '| 命令 | 用途 |
| --- | --- |
| ls -lah | 列目录，含隐藏文件与可读大小 |
| find | 按名字、时间、大小查找 |
| du -sh | 统计目录占用 |
| df -h | 看分区剩余空间 |',
       NULL
FROM lesson l WHERE l.slug = 'linux-fs-commands'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '权限三位一组：属主、属组、其他，r=4 / w=2 / x=1。目录上的 x 表示能进入，w 表示能在其中增删文件；读文件内容要 r，执行程序要 x。', NULL
FROM lesson l WHERE l.slug = 'linux-permissions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '改权限与属主',
       'chmod 644 config.yml      # rw-r--r--
chmod 755 deploy.sh       # rwxr-xr-x
chown app:app /srv/app    # 改属主与属组
chmod g+s /srv/shared     # 目录下新文件继承属组',
       NULL
FROM lesson l WHERE l.slug = 'linux-permissions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '不要 777',
       '多人协作就建组给 775 并加 setgid，让新文件自动继承属组。777 等于把写权限开放给机器上所有账号。', NULL
FROM lesson l WHERE l.slug = 'linux-permissions'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ps 看进程快照，top / htop 看实时资源。kill -15 发 SIGTERM 让进程优雅退出，kill -9 强杀且不给清理机会。僵尸进程无法被杀，只能由父进程回收。', NULL
FROM lesson l WHERE l.slug = 'linux-process'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '找进程与结束进程',
       'ps -ef | grep java
top -b -n 1 | head -15
kill -15 12345     # 先优雅退出
kill -9 12345      # 卡死时才强杀',
       NULL
FROM lesson l WHERE l.slug = 'linux-process'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '负载看几个核',
       'load average 要和 CPU 核数一起看：4 核机器上 4.0 已经满载。持续高于核数说明有排队任务。', NULL
FROM lesson l WHERE l.slug = 'linux-process'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '排查网络先确认端口有没有在监听，再看防火墙和上游。ss 替代了 netstat，curl 用来验证 HTTP 链路与耗时。', NULL
FROM lesson l WHERE l.slug = 'linux-network'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '端口与 HTTP 检查',
       'ss -lntp | grep 8080
curl -i http://127.0.0.1:8080/health
curl -o /dev/null -s -w "%{http_code} %{time_total}\n" https://example.com',
       NULL
FROM lesson l WHERE l.slug = 'linux-network'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '先本机再远端',
       '连不上先 curl 127.0.0.1 排除应用问题，再试域名排除 DNS 与安全组；curl -v 能看到请求头与 TLS 握手细节。', NULL
FROM lesson l WHERE l.slug = 'linux-network'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '管道把上一条命令的标准输出交给下一条；> 覆盖写、>> 追加写、2>&1 把错误输出并到标准输出。脚本开头加 set -euo pipefail，让错误尽早暴露。', NULL
FROM lesson l WHERE l.slug = 'linux-pipe-script'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '安全的清理脚本',
       '#!/usr/bin/env bash
set -euo pipefail

target=/var/log/app
find "$target" -name "*.log" -mtime +7 -print
grep -c "ERROR" "$target/app.log" || true',
       NULL
FROM lesson l WHERE l.slug = 'linux-pipe-script'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 3, NULL, '-u 提前拦住空变量',
       '没加 set -u 时，变量拼错会得到空字符串，rm -rf "$dir/" 就变成清空根目录；加 -u 让脚本直接报错退出。', NULL
FROM lesson l WHERE l.slug = 'linux-pipe-script'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '排查顺序：先看服务状态与日志，再看资源（CPU、内存、磁盘），最后看依赖（数据库、网络）。别一上来就重启，先留下现场。', NULL
FROM lesson l WHERE l.slug = 'linux-troubleshoot'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '三板斧',
       'systemctl status app --no-pager
journalctl -u app -n 200 --no-pager
df -h; free -m; uptime',
       NULL
FROM lesson l WHERE l.slug = 'linux-troubleshoot'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 3, NULL, '症状对应表',
       '| 现象 | 先看什么 |
| --- | --- |
| 服务起不来 | systemctl status / journalctl |
| 响应变慢 | top、iostat、慢查询日志 |
| 磁盘写满 | df -h、du -sh |
| 端口不通 | ss -lntp、curl |',
       NULL
FROM lesson l WHERE l.slug = 'linux-troubleshoot'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);

-- ============================================================
-- 标签 / 知识点
-- ============================================================
INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug IN ('python-basics', 'python-data-automation') AND t.name IN ('Python', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug IN ('mysql-database-basics', 'mysql-index-tuning') AND t.name IN ('MySQL', 'SQL', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'nodejs-server-basics' AND t.name IN ('Node.js', 'JavaScript', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'javascript-core' AND t.name IN ('JavaScript', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO course_tag_rel (course_id, tag_id)
SELECT co.id, t.id FROM course co, course_tag t
WHERE co.slug = 'linux-command-line' AND t.name IN ('Linux', '校招')
  AND NOT EXISTS (SELECT 1 FROM course_tag_rel r WHERE r.course_id = co.id AND r.tag_id = t.id);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'python.basics', 'Python 基础', 'backend', '动态类型、容器与工程习惯'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'python.basics');
INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'python.data', 'Python 数据处理', 'backend', 'pathlib、requests 与 pandas'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'python.data');
INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'mysql.sql', 'MySQL 基础', 'backend', '建表、查询、关联与事务'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'mysql.sql');
INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'mysql.index', 'MySQL 索引与优化', 'backend', 'B+ 树、EXPLAIN 与慢查询'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'mysql.index');
INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'node.server', 'Node.js 服务端', 'backend', '事件循环、HTTP 与连接池'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'node.server');
INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'js.core', 'JavaScript 核心', 'frontend', '类型、作用域、this 与异步'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'js.core');
INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'linux.cli', 'Linux 命令行', 'ops', '文件、权限、进程与排障'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'linux.cli');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'python.basics'
WHERE l.slug IN ('py-syntax-types', 'py-control-flow', 'py-collections', 'py-functions', 'py-venv-modules', 'py-errors-pytest')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'python.data'
WHERE l.slug IN ('pd-paths-files', 'pd-requests-api', 'pd-dataframe-basics', 'pd-clean-groupby', 'pd-cli-argparse', 'pd-logging-rerun')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'mysql.sql'
WHERE l.slug IN ('mysql-table-design', 'mysql-select-basics', 'mysql-join-aggregate', 'mysql-transaction', 'mysql-user-grant', 'mysql-backup-export')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'mysql.index'
WHERE l.slug IN ('mysql-btree-cluster', 'mysql-composite-index', 'mysql-explain', 'mysql-slowlog', 'mysql-locks', 'mysql-deep-paging')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'node.server'
WHERE l.slug IN ('node-event-loop', 'node-modules', 'node-http-server', 'node-express', 'node-async-errors', 'node-db-pool')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'js.core'
WHERE l.slug IN ('js-types-equality', 'js-scope-closure', 'js-this-binding', 'js-array-object', 'js-promise-async', 'js-event-loop')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, kp.id FROM lesson l
JOIN knowledge_point kp ON kp.code = 'linux.cli'
WHERE l.slug IN ('linux-fs-commands', 'linux-permissions', 'linux-process', 'linux-network', 'linux-pipe-script', 'linux-troubleshoot')
  AND NOT EXISTS (SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = kp.id);

UPDATE course
SET updated_at = CURRENT_TIMESTAMP
WHERE slug IN ('python-basics', 'python-data-automation', 'mysql-database-basics',
               'mysql-index-tuning', 'nodejs-server-basics', 'javascript-core', 'linux-command-line');
