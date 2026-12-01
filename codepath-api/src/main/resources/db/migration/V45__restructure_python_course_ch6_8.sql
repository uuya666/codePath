-- 「Python 编程入门」课程结构重组（第 3 批：第 6~8 章）。
-- 第 6 章 文件、IO 与系统（4 节）：虚拟环境与依赖管理（重写，与「模块、包与 __name__」去重）、
--                                文件读写与 csv/json、os 与 sys 与 subprocess、日期与时间。
-- 第 7 章 异常、日志与测试（3 节）：原有 py-errors-pytest 迁入，新增日志与调试、正则表达式。
-- 第 8 章 并发与生态（3 节）：多线程与 asyncio、标准库速览、数据库与网络。
-- 迁走最后两个课时后，「工程习惯」章节变空并删除，至此 8 章 26 节齐备。
-- 说明：脚本可重复执行（章节/课时按标题与 slug 判重，内容块先按 slug 清空）。

-- ============================================================
-- 一、新建第 6~8 章
-- ============================================================

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '文件、IO 与系统', 6 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '文件、IO 与系统');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '异常、日志与测试', 7 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '异常、日志与测试');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '并发与生态', 8 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '并发与生态');

-- ============================================================
-- 二、原有课时迁入新章节
-- ============================================================

UPDATE lesson SET
  chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id
                WHERE co.slug = 'python-basics' AND ch.title = '文件、IO 与系统'),
  title = '虚拟环境与依赖管理',
  sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND slug = 'py-venv-modules';

UPDATE lesson SET
  chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id
                WHERE co.slug = 'python-basics' AND ch.title = '异常、日志与测试'),
  sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND slug = 'py-errors-pytest';

DELETE FROM chapter
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND title = '工程习惯'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.chapter_id = chapter.id);

-- ============================================================
-- 三、新增 8 节课时记录
-- ============================================================

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-file-io', '文件读写、csv 与 json', 2,
       'https://docs.python.org/3/tutorial/inputoutput.html#reading-and-writing-files',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件、IO 与系统'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-file-io');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-os-sys', 'os、sys、pathlib 与 subprocess', 3,
       'https://docs.python.org/3/library/filesys.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件、IO 与系统'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-os-sys');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-datetime', '日期与时间处理', 4,
       'https://docs.python.org/3/library/datetime.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '文件、IO 与系统'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-datetime');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-logging', '日志与调试', 2,
       'https://docs.python.org/3/howto/logging.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异常、日志与测试'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-logging');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-regex', '正则表达式', 3,
       'https://docs.python.org/3/library/re.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异常、日志与测试'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-regex');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-concurrency', '多线程、queue 与 asyncio', 1,
       'https://docs.python.org/3/library/concurrency.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '并发与生态'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-concurrency');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-stdlib-tour', '标准库与常用模块速览', 2,
       'https://docs.python.org/3/library/index.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '并发与生态'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-stdlib-tour');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-db-network', '数据库连接与网络请求', 3,
       'https://docs.python.org/3/library/sqlite3.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '并发与生态'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-db-network');

-- ============================================================
-- 四、内容（9 节：8 节新增 + 1 节重写）
-- 说明：正则一课统一用字符类写法（[0-9]、[.]、[A-Za-z_]），不写反斜杠转义，
--       因为开发库 H2 不解析字符串转义、生产 MySQL 会解析，同一脚本会出现两种结果。
-- ============================================================

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('py-venv-modules', 'py-file-io', 'py-os-sys', 'py-datetime',
         'py-logging', 'py-regex', 'py-concurrency', 'py-stdlib-tour', 'py-db-network')
);

-- ---------- 6-1 虚拟环境与依赖管理（重写） ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'虚拟环境是「一个独立的 Python 解释器副本 + 一套独立的第三方包目录」。没有它，所有项目共用系统 Python，A 项目要 Django 4、B 项目要 Django 5，装哪个都会毁掉另一个。工程上的铁律是：一个项目一个虚拟环境，环境目录不进版本库，依赖用清单文件声明而不是口头约定。'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '从零建环境到装依赖',
'# 在项目根创建虚拟环境（目录名约定 .venv）
python3 -m venv .venv

# 激活：macOS / Linux
source .venv/bin/activate
# Windows 用 .venv 下的 Scripts 目录，激活脚本同名

# 确认当前用的是虚拟环境里的解释器
which python3
python3 -c "import sys; print(sys.prefix)"

# 装依赖，并写进清单
python3 -m pip install requests pytest
python3 -m pip freeze > requirements.txt

# 退出环境
deactivate'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'sys.prefix 是判断「当前到底在不在虚拟环境里」最可靠的方式：它指向环境目录，而不是系统 Python 的安装目录。激活的本质只是改 PATH，所以 IDE 里不激活也能用 —— 直接指定 .venv 里的解释器路径即可。pip freeze 导出的是「当前已安装的全部包及精确版本」，适合部署复现；开发时更推荐手写 requirements.txt 只写直接依赖，让 pip 去解析传递依赖，否则清单会膨胀成几百行难以维护。'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '环境与依赖速查',
'| 需求 | 命令 | 说明 |
| --- | --- | --- |
| 创建环境 | python3 -m venv .venv | 目录名用 .venv 便于 IDE 识别 |
| 激活 | source .venv/bin/activate | Windows 在 Scripts 目录下 |
| 判断是否激活 | python3 -c "import sys; print(sys.prefix)" | 指向环境目录即成功 |
| 安装 | python3 -m pip install pkg | 永远用 -m 形式 |
| 安装指定版本 | python3 -m pip install "pkg==1.2.3" | 精确锁定 |
| 导出清单 | python3 -m pip freeze > requirements.txt | 含全部传递依赖 |
| 按清单安装 | python3 -m pip install -r requirements.txt | 部署标准做法 |
| 卸载 | python3 -m pip uninstall pkg | 会提示确认 |
| 查看已装 | python3 -m pip list | 比 freeze 易读 |
| 清理缓存 | python3 -m pip cache purge | 磁盘紧张时用 |'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '依赖清单与工具链',
'# requirements.txt：只写直接依赖，范围要收窄
# requests>=2.31,<3
# pytest>=8,<9

# 开发依赖单独放一个文件
# requirements-dev.txt 里写 -r requirements.txt 再加 ruff、mypy

# 现代工具链：pyproject.toml 声明依赖，uv 或 poetry 负责锁定
# uv venv
# uv pip install -r requirements.txt
# uv lock

# 查看某个包装了什么依赖
python3 -m pip show requests
python3 -m pip check

# 造一份可复现的锁文件（pip-tools）
python3 -m pip install pip-tools
pip-compile requirements.in -o requirements.txt'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '环境管理上的五个坑',
'① 把 .venv 提交进 Git：几万个文件、体积巨大且不可移植，加进 .gitignore。② 用全局 pip install：包进了系统环境，换项目就冲突，一律 python3 -m pip 且确认 sys.prefix。③ requirements.txt 只写包名不写版本：今天能跑明天装上不兼容版本就跑不了，至少写主版本范围。④ 混用 conda 与 venv：两套环境的 PATH 互相覆盖，出问题极难定位，一个项目只用一种。⑤ 在 IDE 里没指定解释器：终端激活了但 IDE 用系统 Python，出现「能跑但满屏红线」，显式设置项目解释器。'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 新建一个项目，创建 .venv 并确认 sys.prefix 指向它，然后 deactivate 再确认一次。② 装两个包后导出 requirements.txt，删掉环境重建并按清单安装，验证版本一致。③ 故意不激活环境直接 pip install，用 pip show 查看包被装到了哪里。④ 把项目依赖分成 requirements.txt 与 requirements-dev.txt 两个文件，说明为什么测试工具不该进生产依赖。'
FROM lesson WHERE slug = 'py-venv-modules';

-- ---------- 6-2 文件读写、csv 与 json ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'文件读写只有三个决定要做：用什么模式打开、用什么编码、一次读多少。模式里 r 读 w 覆盖 a 追加 b 二进制，加号表示读写都行。编码必须显式写 utf-8，否则 Windows 会用 GBK，跨机器就是乱码。一次读多少取决于文件大小：小文件 read() 一次拿完，大文件必须逐行迭代，否则内存直接爆。'
FROM lesson WHERE slug = 'py-file-io';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '文本、追加与逐行读',
'from pathlib import Path

Path("data").mkdir(exist_ok=True)
p = Path("data") / "notes.txt"

with p.open("w", encoding="utf-8") as f:
    f.write("第一行" + chr(10))
    f.write("第二行" + chr(10))

with p.open("a", encoding="utf-8") as f:
    f.write("追加的一行" + chr(10))

with p.open(encoding="utf-8") as f:
    for i, line in enumerate(f, 1):
        print(i, line.rstrip())

print("总行数:", len(p.read_text(encoding="utf-8").splitlines()))
print("字节数:", p.stat().st_size)'
FROM lesson WHERE slug = 'py-file-io';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'with 保证文件在块结束时关闭，即使块内抛异常也一样。w 模式会先清空原文件，这是最常见的数据丢失原因；只想补充内容必须用 a。遍历文件对象时每一行自带行尾换行，打印出来会多一个空行，用 rstrip() 去掉。read_text 适合几 MB 以内的文件，几百 MB 的日志必须用 for line in f 的写法 —— 它按块读取，内存占用是常数。p.stat().st_size 统计的是字节数，一个中文字符占 3 字节，所以它和「字符数」不是一回事。'
FROM lesson WHERE slug = 'py-file-io';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '打开模式速查',
'| 模式 | 含义 | 文件不存在 | 是否清空原内容 |
| --- | --- | --- | --- |
| r | 只读 | 报 FileNotFoundError | 否 |
| w | 只写 | 新建 | 是，最危险 |
| a | 追加 | 新建 | 否 |
| x | 独占创建 | 报错 | 否，用于防覆盖 |
| r+ | 读写 | 报错 | 否 |
| rb / wb | 二进制 | 同 r / w | 二进制模式不能指定 encoding |'
FROM lesson WHERE slug = 'py-file-io';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '常见格式与对应模块',
'| 格式 | 模块 | 关键参数 | 备注 |
| --- | --- | --- | --- |
| CSV 写 | csv | newline="" | 不加会在 Windows 多空行 |
| CSV 读 | csv.DictReader | 首行为表头 | 每行是 dict |
| JSON | json | ensure_ascii=False | 否则中文变转义 |
| 大 JSON | 无内置流式 | 用 ijson | 一次性 load 会占满内存 |
| 配置文件 | tomllib | 3.11 起内置 | 只读 |'
FROM lesson WHERE slug = 'py-file-io';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'python', 'CSV 与 JSON 的正确写法',
'import csv
import json
from pathlib import Path

base = Path("data")

rows = [{"id": "A001", "amount": "128.50"}, {"id": "A002", "amount": "76.00"}]

with (base / "orders.csv").open("w", encoding="utf-8", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=["id", "amount"])
    writer.writeheader()
    writer.writerows(rows)

with (base / "orders.csv").open(encoding="utf-8", newline="") as f:
    back = list(csv.DictReader(f))
print(back)

payload = {"total": len(back), "items": back}
(base / "orders.json").write_text(
    json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
print((base / "orders.json").read_text(encoding="utf-8"))

# 原子写入：先写临时文件再替换
tmp = base / "orders.json.tmp"
tmp.write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
tmp.replace(base / "orders.json")'
FROM lesson WHERE slug = 'py-file-io';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '文件处理上的五个坑',
'① 用 w 打开只想追加的文件：原内容立刻清空，且不可恢复，确认时先看模式字母。② 不写 encoding：Windows 上默认 GBK，读 UTF-8 文件直接 UnicodeDecodeError，写出去的 CSV 用 Excel 打开乱码。③ csv 写入不加 newline=""：Windows 下每行之间多一个空行。④ json.dumps 不加 ensure_ascii=False：中文全变成转义序列，接口返回里看不懂。⑤ 直接覆盖正式文件：写到一半异常，原文件就毁了，用临时文件加 replace 做原子替换。'
FROM lesson WHERE slug = 'py-file-io';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 写一个函数，把 CSV 转成 JSON，要求保留中文、输出带缩进，并处理文件不存在的情况。② 生成一个 10 万行的文本文件，分别用 read() 和逐行迭代测内存占用差异。③ 用 x 模式尝试创建已存在的文件，观察报错，说明它为什么适合做「防止覆盖」的保护。④ 把一段「写完就覆盖」的代码改成临时文件加 replace 的原子写法。'
FROM lesson WHERE slug = 'py-file-io';
-- ---------- 6-3 os、sys、pathlib 与 subprocess ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'这四个模块的分工是：pathlib 管路径（首选），os 管环境与目录（看环境变量、遍历、改名），sys 管解释器本身（参数、路径、退出），subprocess 管外部命令。新手最容易混的是「拼路径」—— 这件事 2026 年只该用 pathlib 的 / 运算符，不要再用字符串拼接或 os.path.join。'
FROM lesson WHERE slug = 'py-os-sys';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '路径、环境变量与命令行参数',
'import os
import sys
from pathlib import Path

base = Path("data") / "sub"
base.mkdir(parents=True, exist_ok=True)

print("当前工作目录:", Path.cwd())
print("脚本所在目录:", Path(__file__).resolve().parent)
print("父目录:", base.parent.name, "| 文件名:", base.name)

print("环境变量 PATH 是否设置:", bool(os.environ.get("PATH")))
os.environ["APP_MODE"] = "dev"
print("APP_MODE =", os.environ["APP_MODE"])

print("命令行参数:", sys.argv)
print("解释器:", sys.executable)
print("模块搜索路径前两项:", sys.path[:2])

for p in sorted(base.parent.iterdir()):
    print("目录项:", p.name, "是文件" if p.is_file() else "是目录")'
FROM lesson WHERE slug = 'py-os-sys';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'Path.cwd() 是「运行时所在目录」，会随启动位置变化；Path(__file__).parent 是「脚本文件所在目录」，固定不变 —— 脚本里读配置、找数据文件一律用后者，否则从别的目录启动就找不到文件。os.environ 是进程级环境变量，改了只影响当前进程及其子进程，不会污染系统。sys.argv 的第一个元素永远是脚本名，所以真正的参数从下标 1 开始。sys.path 决定 import 去哪儿找模块，往里面塞路径是应急手段，正规做法是装成包或用 -m 运行。'
FROM lesson WHERE slug = 'py-os-sys';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '四个模块的分工速查',
'| 需求 | 推荐写法 | 不推荐 |
| --- | --- | --- |
| 拼路径 | Path("a") / "b.txt" | 字符串加斜杠 |
| 当前脚本目录 | Path(__file__).resolve().parent | os.getcwd() |
| 建目录 | p.mkdir(parents=True, exist_ok=True) | os.makedirs 加 try |
| 遍历目录 | p.iterdir() / p.glob() | os.listdir 再拼路径 |
| 判断存在 | p.exists() | os.path.exists |
| 文件大小 | p.stat().st_size | os.path.getsize |
| 读环境变量 | os.environ.get("K", 默认值) | os.environ["K"] 直接取 |
| 命令行参数 | argparse（见数据处理一课） | 手工解析 sys.argv |
| 退出程序 | sys.exit(0) / sys.exit(1) | 直接 return 或裸 raise |
| 执行外部命令 | subprocess.run([...], check=True) | os.system |
| 标准错误输出 | print(..., file=sys.stderr) | 混在 stdout 里 |'
FROM lesson WHERE slug = 'py-os-sys';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '调用外部命令与安全写法',
'import shutil
import subprocess
import sys

result = subprocess.run(
    [sys.executable, "--version"],
    capture_output=True,
    text=True,
    timeout=10,
)
print("返回码:", result.returncode)
print("输出:", result.stdout.strip() or result.stderr.strip())

# check=True：非零返回码会抛 CalledProcessError，便于外层统一处理
try:
    subprocess.run([sys.executable, "-c", "raise SystemExit(3)"], check=True)
except subprocess.CalledProcessError as exc:
    print("命令失败，返回码:", exc.returncode)

# 传列表而不是字符串：参数里有空格也不会被 shell 拆错
subprocess.run(["echo", "hello world"], check=False, capture_output=True)

print("磁盘剩余:", shutil.disk_usage(".").free // (1024 ** 3), "GB")
print("终端宽度:", shutil.get_terminal_size().columns)'
FROM lesson WHERE slug = 'py-os-sys';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '系统交互上的五个坑',
'① 用 os.getcwd() 定位脚本资源：换个目录启动就崩，改用 Path(__file__)。② 用 os.system 执行命令：拿不到输出、无法拿到返回码细节、还有注入风险，一律用 subprocess.run 传列表。③ 把用户输入拼进 shell 字符串：命令注入，传列表就天然安全。④ subprocess 不加 timeout：外部命令卡住，你的脚本也永远卡住。⑤ 直接取 os.environ["K"]：变量不存在时 KeyError，用 .get 给默认值。'
FROM lesson WHERE slug = 'py-os-sys';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 写一个脚本，打印自己的绝对路径、所在目录和收到的全部命令行参数。② 用 pathlib 递归找出某个目录下所有 .log 文件，按大小排序打印前 5 个。③ 用 subprocess 调用 python3 --version，分别处理成功、非零返回码、超时三种情况。④ 解释为什么「传列表」比「传字符串给 shell」更安全，并举一个参数含空格导致出错的例子。'
FROM lesson WHERE slug = 'py-os-sys';

-- ---------- 6-4 日期与时间处理 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'时间处理的所有麻烦都来自两件事：时区和「有没有时区信息」。datetime 分两类：naive（不带时区，不知道自己属于哪儿）和 aware（带 tzinfo，能正确换算）。工程上的规矩是：存储和传输统一用 UTC 的 aware 时间，展示时再转成本地时区。混用 naive 与 aware 会直接抛 TypeError，这是好事，它在提醒你搞清楚语义。'
FROM lesson WHERE slug = 'py-datetime';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '取当前时间、格式化与解析',
'from datetime import datetime, date, timedelta, timezone

now_local = datetime.now()
now_utc = datetime.now(timezone.utc)
print("naive:", now_local)
print("aware:", now_utc)
print("时区:", now_utc.tzinfo)

today = date.today()
print("今天:", today, "| 星期:", today.isoweekday())

fmt = "%Y-%m-%d %H:%M:%S"
print("格式化:", now_local.strftime(fmt))

parsed = datetime.strptime("2026-11-30 23:40:00", fmt)
print("解析:", parsed, parsed.year, parsed.month)

# 推荐：ISO 8601 与 Python 互转
print("ISO:", now_local.isoformat(timespec="seconds"))
print("从 ISO 解析:", datetime.fromisoformat("2026-11-30T23:40:00"))

print("三天后:", today + timedelta(days=3))
print("两小时前:", now_local - timedelta(hours=2))
print("相差:", (parsed - now_local.replace(microsecond=0)).days, "天")'
FROM lesson WHERE slug = 'py-datetime';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'strftime 是「时间转字符串」，strptime 是「字符串转时间」，两个名字只差一个字母，记法是把 p 理解成 parse。format 里的百分号指令：%Y 四位年、%m 月、%d 日、%H 时、%M 分、%S 秒。isoformat 与 fromisoformat 是更推荐的一对 —— ISO 8601 无歧义、可排序、跨语言通用，日志和接口里都该用它。timedelta 支持加减，但只做「绝对时长」运算，不处理夏令时，需要处理时区规则时用 zoneinfo。两个 datetime 相减得到 timedelta，注意 naive 和 aware 不能相减。'
FROM lesson WHERE slug = 'py-datetime';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '日期时间速查',
'| 需求 | 写法 | 说明 |
| --- | --- | --- |
| 当前本地时间 | datetime.now() | naive，无时区 |
| 当前 UTC | datetime.now(timezone.utc) | aware，推荐存储 |
| 今天日期 | date.today() | 只有年月日 |
| 转字符串 | dt.strftime("%Y-%m-%d") | 自定义格式 |
| 解析字符串 | datetime.strptime(s, fmt) | 格式必须完全匹配 |
| 转 ISO | dt.isoformat() | 推荐用于接口与日志 |
| 解析 ISO | datetime.fromisoformat(s) | 3.11 起支持更多格式 |
| 加减时长 | dt + timedelta(days=1) | 不算夏令时 |
| 两个时间差 | dt2 - dt1 | 得到 timedelta |
| 时间戳互转 | dt.timestamp() / fromtimestamp() | 单位是秒 |
| 本地与 UTC | dt.astimezone(timezone.utc) | 需 aware |
| 时区规则 | zoneinfo.ZoneInfo("Asia/Shanghai") | 3.9 起内置 |'
FROM lesson WHERE slug = 'py-datetime';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '时区换算与按月统计',
'from datetime import datetime, timedelta, timezone
from zoneinfo import ZoneInfo

shanghai = ZoneInfo("Asia/Shanghai")
utc_dt = datetime(2026, 11, 30, 15, 40, tzinfo=timezone.utc)
local_dt = utc_dt.astimezone(shanghai)
print("UTC:", utc_dt.isoformat())
print("上海:", local_dt.isoformat())

# 取本月第一天与下月第一天，做区间查询最常用
def month_range(d: datetime):
    first = d.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
    if first.month == 12:
        nxt = first.replace(year=first.year + 1, month=1)
    else:
        nxt = first.replace(month=first.month + 1)
    return first, nxt

start, end = month_range(local_dt)
print("区间:", start.isoformat(), "到", end.isoformat())

# 解析用户输入的多种格式
for text in ["2026-11-30", "2026/11/30", "20261130"]:
    for fmt in ("%Y-%m-%d", "%Y/%m/%d", "%Y%m%d"):
        try:
            print(text, "->", datetime.strptime(text, fmt).date())
            break
        except ValueError:
            continue'
FROM lesson WHERE slug = 'py-datetime';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '时间处理上的五个坑',
'① 用 datetime.now() 存库再跨时区展示：naive 时间没有时区语义，换机器就错几小时，存 UTC 的 aware 时间。② 混淆 strftime 与 strptime：一个格式化一个解析，方向反了会报 ValueError。③ 用 timedelta 做「加一个月」：31 号加 30 天不等于下月 1 号，月份运算要用 replace 或 dateutil。④ 直接比较 naive 与 aware：抛 TypeError，先统一到同一时区再比。⑤ 用 time.time() 存业务时间：时间戳没有时区概念但可读性差，数据库优先用 datetime 或 ISO 字符串。'
FROM lesson WHERE slug = 'py-datetime';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 打印当前时间的 naive 与 aware 两种形式，并用 astimezone 把 UTC 转成东八区。② 写一个函数，接收任意日期字符串，尝试三种格式解析，全失败则返回 None。③ 实现 month_range，验证 12 月时能正确跨年。④ 计算两个日期相差多少个工作日（提示：循环加 timedelta 并跳过周末）。'
FROM lesson WHERE slug = 'py-datetime';

-- ---------- 7-2 日志与调试 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'print 能调试，但上不了生产：没有时间戳、没有级别、不能关闭、写不到文件。logging 解决的就是这四个问题。它有三个核心概念：logger（按模块划分的分类）、handler（输出到哪儿）、formatter（长什么样）。配置一次、全项目复用，出问题时按级别过滤，这才是能交付的日志。'
FROM lesson WHERE slug = 'py-logging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '一份能落盘的日志配置',
'import logging
from pathlib import Path

Path("logs").mkdir(exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(name)s %(message)s",
    handlers=[
        logging.FileHandler("logs/app.log", encoding="utf-8"),
        logging.StreamHandler(),
    ],
)

log = logging.getLogger("app.order")

log.debug("这条不会输出，级别不够")
log.info("开始处理，共 %s 条", 120)
log.warning("第 3 条缺少城市字段，已跳过")
try:
    1 / 0
except ZeroDivisionError:
    log.exception("汇总失败")

print("日志文件大小:", Path("logs/app.log").stat().st_size, "字节")'
FROM lesson WHERE slug = 'py-logging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'level=INFO 是全局门槛，低于它的日志直接丢弃，所以 debug 只在排查时用。format 里的占位符由 logging 自己填充，时间和级别不用手写。两个 handler 意味着同一份日志既写文件又打到终端。log.info("共 %s 条", 120) 这种「参数化」写法比 f-string 好：只有该级别真的输出时才会做字符串拼接，海量日志下能省可观开销。log.exception 是唯一自动附带完整堆栈的方法，专门放在 except 块里 —— 很多人写 log.error(exc) 只留下一行消息，堆栈全丢了。'
FROM lesson WHERE slug = 'py-logging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '日志级别速查',
'| 级别 | 数值 | 典型用途 | 生产是否保留 |
| --- | --- | --- | --- |
| DEBUG | 10 | 变量值、分支走向 | 默认关闭 |
| INFO | 20 | 开始、结束、处理条数 | 保留 |
| WARNING | 30 | 可继续但需关注 | 保留 |
| ERROR | 40 | 本次任务失败 | 保留并告警 |
| CRITICAL | 50 | 服务不可用 | 立即告警 |'
FROM lesson WHERE slug = 'py-logging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '常用配置与调试手段',
'| 需求 | 写法 | 说明 |
| --- | --- | --- |
| 全项目配置 | logging.basicConfig 或 dictConfig | 只在入口调用一次 |
| 按模块取 logger | logging.getLogger(__name__) | 名字带层级，便于过滤 |
| 打印堆栈 | log.exception("...") | 只在 except 里用 |
| 轮转文件 | RotatingFileHandler | 按大小切分 |
| 按天轮转 | TimedRotatingFileHandler | 保留天数可配 |
| 调试断点 | breakpoint() | 3.7 起内置，进 pdb |'
FROM lesson WHERE slug = 'py-logging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'python', '按大小轮转与 pdb 调试',
'import logging
from logging.handlers import RotatingFileHandler
from pathlib import Path

Path("logs").mkdir(exist_ok=True)
handler = RotatingFileHandler(
    "logs/rotating.log", maxBytes=1024 * 100, backupCount=3, encoding="utf-8")

logger = logging.getLogger("app.rotating")
logger.setLevel(logging.INFO)
logger.addHandler(handler)

for i in range(500):
    logger.info("第 %s 条模拟日志，用来触发文件轮转", i)

print("生成的文件:", sorted(p.name for p in Path("logs").glob("rotating.log*")))

# 调试三板斧
def divide(a, b):
    breakpoint()          # 进入 pdb：n 下一行、p 变量、c 继续、q 退出
    return a / b

# 不打补丁也能看局部变量
import traceback
try:
    divide(1, 0)
except ZeroDivisionError:
    traceback.print_exc()'
FROM lesson WHERE slug = 'py-logging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '日志实测中的五个坑',
'① 每个模块都调 basicConfig：第二次之后完全无效，只在程序入口配置一次。② 用 print 打日志后忘了删：生产日志里混入无级别无关卡的输出，无法过滤。③ log.error 不带堆栈：出了异常只留一行消息，定位不到出错位置，用 log.exception。④ 日志文件不轮转：跑几个月涨到几十 GB，磁盘写满导致服务挂掉。⑤ 把敏感信息写进日志：手机号、身份证、token 明文落盘，属于合规问题，记之前先脱敏。'
FROM lesson WHERE slug = 'py-logging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 配置一份既写文件又打终端的日志，验证 DEBUG 被过滤、INFO 正常输出。② 用 RotatingFileHandler 设一个很小的上限，连续写几百条，观察生成的文件个数与 backupCount 的关系。③ 在 except 里分别用 log.error 和 log.exception，对比日志内容差异。④ 用 breakpoint() 在一个出错函数里停下来，打印局部变量后继续执行。'
FROM lesson WHERE slug = 'py-logging';

-- ---------- 7-3 正则表达式 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'正则解决的是「在一段文本里按模式找东西」，它的核心只有四件事：字符类、量词、分组、锚点。字符类 [0-9] 表示这个位置可以是其中任一字符；量词 {2,4} 或加号星号控制重复次数；分组括号让你取出其中一段；锚点 ^ 和 $ 限定必须从头或到尾。学会了这四个，八成场景都能应付。'
FROM lesson WHERE slug = 'py-regex';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '查找、分组与替换',
'import re

text = "订单 A001 金额 128.50；订单 A002 金额 76.00；订单 A003 金额 8.00"

print(re.findall(r"A[0-9]{3}", text))
print(re.findall(r"[0-9]+[.][0-9]{2}", text))

m = re.search(r"([A-Z][0-9]{3})[^0-9]+([0-9]+[.][0-9]{2})", text)
if m:
    print("整体:", m.group(0))
    print("订单号:", m.group(1), "| 金额:", m.group(2))
    print("位置:", m.span())

print(re.sub(r"A[0-9]{3}", "ID", text))

print(re.sub(r"[0-9]+[.][0-9]{2}", lambda m: "￥" + m.group(0), text))'
FROM lesson WHERE slug = 'py-regex';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'findall 返回所有匹配的字符串列表，有分组时返回分组内容。search 只找第一个匹配并返回 Match 对象，group(0) 是整体、group(1) 起是各组，span() 给出起止下标。sub 做替换：第二个参数直接写字符串就是固定替换，写成函数则能拿到 Match 对象、用 group() 把原内容拼进新内容。注意模式里的点号默认匹配任意字符，想匹配真正的句点必须写成 [.] 或者加反斜杠转义；本课统一用 [.]，因为字符类写法在任何环境下都一致。另外量词默认贪婪，加上问号才变成「尽可能少」，处理 HTML 这类嵌套文本时非贪婪很关键。'
FROM lesson WHERE slug = 'py-regex';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '正则语法速查',
'| 语法 | 含义 | 示例 | 匹配 |
| --- | --- | --- | --- |
| [abc] | 任一字符 | [aeiou] | 一个元音 |
| [0-9] | 数字 | [0-9]{4} | 四位数字 |
| [^0-9] | 非数字 | [^0-9]+ | 一段非数字 |
| [A-Za-z_] | 字母下划线 | [A-Za-z_][A-Za-z0-9_]* | 合法标识符 |
| [.] | 字面句点 | [0-9]+[.][0-9]+ | 小数 |
| . | 任意字符 | a.c | abc、a1c |
| 加号 / 星号 / 问号 | 1 次以上 / 0 次以上 / 0 或 1 次 | [0-9]+ | 至少一位数字 |
| {m,n} | m 到 n 次 | [0-9]{2,4} | 2 到 4 位 |
| 加问号后缀 | 非贪婪 | a.+?b | 最短匹配 |
| ^ / $ | 行首 / 行尾 | ^[0-9]+$ | 整串都是数字 |
| 竖线 | 左右任选其一（或） | A 竖线 B | A 或 B |
| 圆括号 | 分组并捕获 | (ab)+ | 连续 ab |
| (?:...) | 分组不捕获 | (?:ab)+ | 同上但不占组号 |'
FROM lesson WHERE slug = 'py-regex';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '编译复用、命名分组与校验',
'import re

# 复用同一个模式：先编译，避免每次重新解析
DATE = re.compile(r"^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
for s in ["2026-11-30", "2026-1-3", "20261130"]:
    print(s, bool(DATE.match(s)))

# 命名分组：取值不靠序号，可读性好
LOG = re.compile(r"(?P<level>[A-Z]+) (?P<msg>[^0-9]+) (?P<cost>[0-9]+)ms")
line = "ERROR 订单超时 1520ms"
hit = LOG.search(line)
if hit:
    print(hit.groupdict())

# 分列：按逗号、分号、中文标点切开
print(re.split(r"[,;，；]", "a,b；c,d"))

# 只替换前两处
print(re.sub(r"[0-9]", "#", "a1b2c3", count=2))

# 转义用户输入，避免把它当模式
user_input = "价格(元)"
print(re.escape(user_input))'
FROM lesson WHERE slug = 'py-regex';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '正则使用上的五个坑',
'① 直接把用户输入当模式：里面可能有括号、加号、竖线，导致行为异常，先 re.escape。② 忘了点号是通配：想匹配字面句点要写 [.]，这也是很多「校验通过但匹配到意外的内容」的原因。③ 贪婪匹配吞掉一大段：. 加星号默认吃到最远，需要最短匹配时给量词加问号。④ 用正则解析 HTML 或 JSON：语法有嵌套，正则无法可靠处理，用专门的解析库。⑤ 循环里反复 re.match 同一个字符串模式：先 compile 一次能省掉重复解析的开销。'
FROM lesson WHERE slug = 'py-regex';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 从一段日志里提取所有 IP 形式（四段数字加句点）与时间戳。② 用命名分组解析 "级别 消息 耗时" 格式的日志行，输出为 dict。③ 校验一个字符串是否为合法手机号（11 位、以 1 开头），并说明为什么正则不适合校验身份证。④ 用 re.split 按多种分隔符切分一行 CSV，再与 csv 模块的结果对比差异。'
FROM lesson WHERE slug = 'py-regex';

-- ---------- 8-1 多线程、queue 与 asyncio ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'选并发模型的判断标准是「任务在等什么」。等网络、等磁盘 —— 属于 IO 密集，线程或协程都能显著提速；纯计算 —— 属于 CPU 密集，Python 因为 GIL 无法多核并行，只能靠多进程。三条路线：threading 适合少量线程加阻塞调用；asyncio 适合成百上千个并发连接，但要整条链路都是异步库；multiprocessing 才是真并行。'
FROM lesson WHERE slug = 'py-concurrency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '线程池与结果收集',
'import time
from concurrent.futures import ThreadPoolExecutor

def fetch(i):
    time.sleep(0.2)
    return i * i

start = time.perf_counter()
results = [fetch(i) for i in range(5)]
print("串行:", round(time.perf_counter() - start, 2), "秒", results)

start = time.perf_counter()
with ThreadPoolExecutor(max_workers=5) as pool:
    results = list(pool.map(fetch, range(5)))
print("线程池:", round(time.perf_counter() - start, 2), "秒", results)

# 需要边完成边处理时用 as_completed
from concurrent.futures import as_completed
with ThreadPoolExecutor(max_workers=3) as pool:
    futures = [pool.submit(fetch, i) for i in range(5)]
    for f in as_completed(futures):
        print("完成:", f.result())'
FROM lesson WHERE slug = 'py-concurrency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'sleep 是典型的 IO 等待（它会释放 GIL），所以五个任务并行只花 0.2 秒而不是 1 秒。如果 fetch 换成纯计算，线程池不会更快 —— GIL 保证同一时刻只有一个线程执行字节码，多线程只是在「等待」时切换。pool.map 按提交顺序返回结果，as_completed 按完成顺序返回，后者适合「谁先回来先处理谁」。max_workers 不是越大越好：线程本身有开销，IO 密集一般取 CPU 核数的 4 到 10 倍，再用压测确认。'
FROM lesson WHERE slug = 'py-concurrency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '并发方案选型速查',
'| 方案 | 适合 | 不适合 | 关键限制 |
| --- | --- | --- | --- |
| threading | 少量并发、阻塞 IO | CPU 密集 | GIL，无法多核并行 |
| ThreadPoolExecutor | 批量 IO 任务 | 需要精细控制 | 线程数要压测 |
| asyncio | 大量并发连接 | 有阻塞库混入 | 全链路必须异步 |
| multiprocessing | CPU 密集计算 | 频繁小任务 | 进程启动与通信开销 |
| queue.Queue | 线程间传递任务 | 进程间 | 线程安全 |
| subprocess | 调用外部程序 | 高频小命令 | 进程创建昂贵 |
| 选择口诀 | 等 IO 用线程或协程 | 算数据用多进程 | 先测量再优化 |'
FROM lesson WHERE slug = 'py-concurrency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'asyncio 与队列',
'import asyncio
import time
from queue import Queue
from threading import Thread

async def fetch(i):
    await asyncio.sleep(0.2)
    return i * i

async def main():
    start = time.perf_counter()
    results = await asyncio.gather(*(fetch(i) for i in range(5)))
    print("asyncio:", round(time.perf_counter() - start, 2), "秒", results)

asyncio.run(main())

# 线程 + 队列：生产者消费者
q = Queue()
def producer():
    for i in range(3):
        q.put(i)
    q.put(None)

def consumer():
    while True:
        item = q.get()
        if item is None:
            break
        print("处理:", item)
        q.task_done()

t1, t2 = Thread(threading_target=producer), Thread(target=consumer)
t1.start(); t2.start()
t1.join(); t2.join()'
FROM lesson WHERE slug = 'py-concurrency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '并发编程上的五个坑',
'① 以为多线程能加速计算：GIL 存在，CPU 密集必须用多进程，否则只是变慢。② 在 async 函数里调用阻塞库：整个事件循环被卡住，所有任务一起停摆，要么换异步库，要么丢进线程池执行。③ 多个线程同时改一个变量：不加锁会产生竞态，用 Lock 或改用队列传递数据。④ 线程池没有上限：任务堆积导致内存暴涨，max_workers 要设且要有背压。⑤ 忘了 join 或 await：主流程先结束，子任务被丢弃或异常无人处理。'
FROM lesson WHERE slug = 'py-concurrency';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把串行下载 10 个「模拟耗时 0.2 秒」的任务分别用串行、线程池、asyncio 实现，比较耗时。② 把任务换成 sum(range(10**7)) 这样的纯计算，再用两种方式跑一次，解释结果为什么几乎一样。③ 用 Queue 实现生产者消费者，保证消费者退出时打印「已处理 N 条」。④ 说明什么情况下应该用多进程而不是多线程，举一个你实际遇到的例子。'
FROM lesson WHERE slug = 'py-concurrency';

-- ---------- 8-2 标准库与常用模块速览 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Python 被称为「自带电池」，指的是标准库覆盖了数学、随机、统计、哈希、序列化、内存流、运算函数、枚举等常见需求，不用装第三方包就能解决大半问题。这一课按用途把最常用的十几个模块过一遍，重点是知道「有这个东西、该去哪儿查」，而不是背 API。'
FROM lesson WHERE slug = 'py-stdlib-tour';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '数学、随机与统计',
'import math
import random
import statistics

print(math.sqrt(2), math.floor(3.7), math.ceil(3.1), math.gcd(12, 18))
print(math.pi, round(math.e, 4), math.inf)

random.seed(42)                    # 固定种子，结果可复现
print(random.randint(1, 6), random.choice(["a", "b", "c"]))
print(random.sample(range(100), 5))
random.shuffle(deck := list(range(5)))
print(deck)

data = [12, 7, 9, 15, 7, 20]
print(statistics.mean(data), statistics.median(data))
print(statistics.pstdev(data), round(statistics.pstdev(data), 3))'
FROM lesson WHERE slug = 'py-stdlib-tour';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'math 面向标量运算，返回值是浮点；statistics 面向「一组数据」，mean 是算术平均、median 是中位数（不受极端值影响）、pstdev 是总体标准差（样本标准差用 stdev，分母差 1）。random.seed 在测试和实验里非常重要：不固定种子，每次跑出来的数不同，问题就无法复现。注意 random 生成的是伪随机数，不能用于密码学，需要安全随机时用 secrets 模块。样本量与总体量的区别在统计口径上很关键，报给业务的数据要先说清用的是哪一个。'
FROM lesson WHERE slug = 'py-stdlib-tour';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '标准库分类速查',
'| 用途 | 模块 | 典型函数 / 类 |
| --- | --- | --- |
| 数学 | math | sqrt、floor、gcd、inf |
| 随机 | random | randint、choice、sample、shuffle |
| 安全随机 | secrets | token_hex、choice |
| 统计 | statistics | mean、median、stdev、pstdev |
| 哈希 | hashlib | sha256、md5（不用于密码） |
| 序列化 | pickle | dumps、loads（仅可信数据） |
| 内存流 | io.StringIO / BytesIO | 把字符串当文件用 |
| 运算函数 | operator | itemgetter、attrgetter、add |
| 枚举 | enum | Enum、IntEnum |
| 路径 | pathlib | Path |
| 时间 | datetime、zoneinfo | 见「日期与时间处理」 |
| 迭代工具 | itertools | chain、groupby、islice |
| 数据结构 | collections | Counter、defaultdict、deque |
| 命令行 | argparse | 见「argparse 脚本」 |'
FROM lesson WHERE slug = 'py-stdlib-tour';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '哈希、内存流与枚举',
'import hashlib
import io
import operator
from enum import Enum

print(hashlib.sha256(b"hello").hexdigest())
print(hashlib.md5(b"hello").hexdigest())

buf = io.StringIO()
buf.write("第一行" + chr(10))
buf.write("第二行")
print("内容:", buf.getvalue().splitlines())
print("当前位置:", buf.tell())
buf.seek(0)
print("读回:", buf.readline().strip())

rows = [{"name": "b", "score": 85}, {"name": "a", "score": 92}]
print(sorted(rows, key=operator.itemgetter("score"), reverse=True))
print(max(rows, key=operator.itemgetter("score")))

class Level(Enum):
    DEBUG = 10
    INFO = 20

print(Level.INFO.name, Level.INFO.value, Level(20))'
FROM lesson WHERE slug = 'py-stdlib-tour';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '用标准库时的五个注意点',
'① 用 md5 存密码：早已可被暴力破解，密码哈希要用 bcrypt、argon2 这类带盐慢哈希。② 用 pickle 反序列化外部数据：等价于执行任意代码，只用于自己可控的缓存。③ 用 random 生成 token：伪随机可预测，安全场景用 secrets。④ 用 time 模块拼日期：可读性差且易错，一律 datetime。⑤ 用 os.path 写新代码：新项目统一 pathlib，老代码才用 os.path 维护。'
FROM lesson WHERE slug = 'py-stdlib-tour';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 random 与 statistics 生成 1000 个 1 到 100 的随机数，输出均值、中位数、标准差，并解释均值与中位数的差异。② 用 hashlib 计算一个文件的 sha256，改一个字节后再算一次，比较结果。③ 用 StringIO 把一段多行文本当文件读，统计每行长度。④ 用 Enum 定义一个订单状态，实现「从字符串转状态、非法值报错」。'
FROM lesson WHERE slug = 'py-stdlib-tour';

-- ---------- 8-3 数据库连接与网络请求 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Python 连数据库和调接口遵循同一套模式：建立连接、准备参数、执行、处理结果、关闭资源。区别只在于库的 API。这一课用标准库自带的 sqlite3 把 SQL 这条路走通（换成 MySQL 只是换驱动和连接串），再用 urllib 发一次请求，理解 requests 这类第三方库到底替你做了什么。'
FROM lesson WHERE slug = 'py-db-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'sqlite3：建表、插入、查询',
'import sqlite3

conn = sqlite3.connect("data/orders.db")
conn.row_factory = sqlite3.Row          # 让查询结果能按列名取值
cur = conn.cursor()

cur.execute("""
    CREATE TABLE IF NOT EXISTS orders (
        id     INTEGER PRIMARY KEY AUTOINCREMENT,
        city   TEXT    NOT NULL,
        amount REAL    NOT NULL
    )
""")

cur.executemany(
    "INSERT INTO orders (city, amount) VALUES (?, ?)",
    [("杭州", 128.5), ("上海", 76.0), ("杭州", 320.0)],
)
conn.commit()

cur.execute("SELECT city, COUNT(*) AS n, SUM(amount) AS total "
            "FROM orders GROUP BY city ORDER BY total DESC")
for row in cur:
    print(row["city"], row["n"], row["total"])

conn.close()'
FROM lesson WHERE slug = 'py-db-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'占位符 ? 是这一课最重要的细节：SQL 必须用参数绑定，绝不能把变量拼进字符串，否则就是 SQL 注入。executemany 一次提交多条，比循环执行快得多。row_factory = sqlite3.Row 让结果支持按列名索引，比记下标可读。写操作必须 commit，否则连接关闭时全部丢弃 —— 这是新手最常遇到的「插了但查不到」。查询结果用 for 迭代时是惰性的，一次只取一行，百万级结果也不会撑爆内存。'
FROM lesson WHERE slug = 'py-db-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '数据库与网络速查',
'| 需求 | 写法 | 说明 |
| --- | --- | --- |
| 建连接 | sqlite3.connect(path) | 文件不存在会自动创建 |
| MySQL 驱动 | mysql-connector-python 或 PyMySQL | 连接串换掉即可 |
| 参数绑定 | execute(sql, (a, b)) | 用问号或百分号占位 |
| 批量插入 | executemany(sql, rows) | 比循环快 |
| 提交 | conn.commit() | 写操作必须 |
| 回滚 | conn.rollback() | 异常分支用 |
| 上下文管理 | with conn: | 成功提交、异常回滚 |
| 结果按列名 | conn.row_factory = sqlite3.Row | 推荐 |
| 发请求 | urllib.request.urlopen | 标准库 |
| 带超时 | urlopen(req, timeout=5) | 必须设 |
| 生产首选 | requests 或 httpx | 更友好的 API |
| 异步请求 | httpx.AsyncClient / aiohttp | 配合 asyncio |'
FROM lesson WHERE slug = 'py-db-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '事务、上下文与 urllib 请求',
'import json
import sqlite3
import urllib.request
from pathlib import Path

Path("data").mkdir(exist_ok=True)

with sqlite3.connect("data/orders.db") as conn:
    conn.row_factory = sqlite3.Row
    try:
        conn.execute("INSERT INTO orders (city, amount) VALUES (?, ?)", ("北京", 45.5))
        conn.execute("INSERT INTO orders (city, amount) VALUES (?, ?)", (None, 1.0))
    except sqlite3.IntegrityError as exc:
        print("约束失败，已回滚:", exc)

with sqlite3.connect("data/orders.db") as conn:
    cur = conn.execute("SELECT COUNT(*) AS n FROM orders")
    print("当前行数:", cur.fetchone()["n"])

# 标准库发请求：urllib 需要自己处理编码与异常
req = urllib.request.Request(
    "https://httpbin.org/get?page=2",
    headers={"User-Agent": "codepath-demo/1.0"},
)
try:
    with urllib.request.urlopen(req, timeout=5) as resp:
        body = json.loads(resp.read().decode("utf-8"))
        print("状态码:", resp.status, "| 参数:", body.get("args"))
except Exception as exc:
    print("请求失败:", type(exc).__name__, exc)'
FROM lesson WHERE slug = 'py-db-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '数据库与网络上的五个坑',
'① 用字符串拼接 SQL：SQL 注入，用户输入一个单引号就能删表，一律用参数绑定。② 忘了 commit：数据看着插进去了，连一关全没了，用 with conn 自动提交。③ 长事务里做网络调用：连接和锁被长时间占住，把 IO 挪到事务外。④ 请求不设 timeout：对端不响应时脚本永久挂住。⑤ 每条记录都开一次连接：连接建立很贵，用连接池或复用同一个连接。'
FROM lesson WHERE slug = 'py-db-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 sqlite3 建表并插入 10 条数据，用参数绑定写出「按城市汇总金额」的查询。② 故意把参数拼接进 SQL 字符串，构造一个能删表的输入，再用参数绑定版本对比。③ 用 with conn 包裹一段会违反约束的插入，验证数据被回滚。④ 用 urllib 请求一个公开接口，分别处理成功、超时、返回非 JSON 三种情况。'
FROM lesson WHERE slug = 'py-db-network';

-- ============================================================
-- 五、课程简介同步（8 章 26 节齐备）
-- ============================================================

UPDATE course
SET summary = '8 章 26 节：环境搭建、语法与容器、函数进阶、面向对象与类型、文件与系统、异常与测试、并发与生态，按菜鸟 Python3 目录顺序组织',
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'python-basics';
