-- 「Python 数据处理与自动化」内容扩充：把每节课从 3 个内容块扩成
-- 「概念 → 最小可运行示例 → 逐段解释 → 速查表 → 进阶示例 → 常见错误 → 练习」的教程结构，
-- 与 V34 / V36 / V40 保持同一套组织方式。
-- 说明：本脚本整体可重复执行（先按 slug 清空旧块，再重新写入），不会影响其他课程的内容。
-- 注意：示例代码统一不写反斜杠（不写换行转义、不写 Windows 路径），
-- 因为开发库 H2 不解析字符串转义、生产 MySQL 会解析，同一脚本会出现两种结果。

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('pd-paths-files', 'pd-requests-api', 'pd-dataframe-basics',
         'pd-clean-groupby', 'pd-cli-argparse', 'pd-logging-rerun')
);

-- ============================================================
-- 第 1 课：pathlib 与文件读写
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'用字符串拼路径的时代已经过去了。os.path.join 能拼，但你得自己处理分隔符、自己判断父目录存在不存在、自己记得编码。pathlib 把一个路径变成一个对象：用 / 就能拼接，用 .exists() 就能判断，用 .parent 就能拿到上级目录，用 .write_text() 一句话写完文件。脚本一旦要跨平台跑，或者在 Windows 上被别人接手，pathlib 省下的不只是代码量。'
FROM lesson WHERE slug = 'pd-paths-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '建目录、写文件、读回来',
'from pathlib import Path
import csv

base = Path("data") / "reports"
base.mkdir(parents=True, exist_ok=True)

target = base / "orders.csv"
with target.open("w", encoding="utf-8", newline="") as f:
    writer = csv.writer(f)
    writer.writerow(["订单号", "金额"])
    writer.writerow(["A001", "128.50"])
    writer.writerow(["A002", "76.00"])

print("绝对路径:", target.resolve())
print("文件大小:", target.stat().st_size, "字节")
print("是否存在:", target.exists())

lines = target.read_text(encoding="utf-8").splitlines()
print("行数:", len(lines))
print("表头:", lines[0])'
FROM lesson WHERE slug = 'pd-paths-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'三个细节值得停下来看。第一，Path("data") / "reports" 里的 / 是 Path 重载过的运算符，它会在两个平台各自生成正确的分隔符，不需要你判断操作系统。第二，mkdir(parents=True, exist_ok=True) 一次解决两个问题：中间目录不存在就递归建，已经存在也不报错，脚本因此可以重复运行。第三，encoding="utf-8" 必须显式写：不写就用系统默认编码，Windows 中文环境是 GBK，导出的 CSV 在别人机器上打开就是乱码；newline="" 是给 csv 模块用的，不加会在 Windows 上多出空行。read_text 适合小文件一次性读，大文件要改用 with open() 逐行处理，否则整个文件会进内存。'
FROM lesson WHERE slug = 'pd-paths-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'pathlib 常用操作速查',
'| 需求 | 写法 | 说明 |
| --- | --- | --- |
| 拼接路径 | Path("data") / "a" / "b.csv" | 自动使用平台分隔符 |
| 当前脚本所在目录 | Path(__file__).resolve().parent | 比 os.getcwd() 可靠 |
| 建目录 | p.mkdir(parents=True, exist_ok=True) | 递归创建且可重复执行 |
| 判断存在 | p.exists() / p.is_file() / p.is_dir() | 三种粒度 |
| 读整个文件 | p.read_text(encoding="utf-8") | 小文件专用 |
| 写整个文件 | p.write_text(s, encoding="utf-8") | 会覆盖原内容 |
| 追加内容 | with p.open("a", encoding="utf-8") as f | 文本模式追加 |
| 列出文件 | p.iterdir() / p.glob("*.csv") / p.rglob("*.csv") | 单层 / 单层过滤 / 递归过滤 |
| 文件名与后缀 | p.name / p.stem / p.suffix | report.csv 对应 report.csv / report / .csv |
| 改后缀 | p.with_suffix(".json") | 返回新路径，不改原对象 |
| 创建临时文件 | p.with_suffix(".tmp") 再 replace | 同盘 replace 是原子操作 |'
FROM lesson WHERE slug = 'pd-paths-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '批量处理与原子写入',
'from pathlib import Path
import csv

base = Path("data") / "reports"

# 1. 批量收集：递归找出所有 CSV
files = sorted(base.rglob("*.csv"))
print("找到", len(files), "个文件")

# 2. 逐个读取并统计
total = 0.0
for path in files:
    with path.open(encoding="utf-8", newline="") as f:
        for row in csv.DictReader(f):
            total += float(row["金额"])
print("总额:", round(total, 2))

# 3. 原子写入：先写临时文件再替换，避免中途失败留下半个文件
summary = base / "summary.csv"
tmp = summary.with_suffix(".tmp")
tmp.write_text("指标,值" + chr(10) + "总额," + str(round(total, 2)), encoding="utf-8")
tmp.replace(summary)
print("已写入:", summary.name)'
FROM lesson WHERE slug = 'pd-paths-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '文件操作最容易踩的五个坑',
'① 忘记写 encoding：Windows 上默认 GBK，读别人给的 UTF-8 文件直接 UnicodeDecodeError，写出去的 CSV 用 Excel 打开是乱码。② 用相对路径依赖当前工作目录：从别的目录启动脚本，Path("data") 就指向了别处；脚本内一律以 Path(__file__).resolve().parent 为基准。③ csv 写入不加 newline=""：Windows 下每行之间会多一个空行。④ 大文件用 read_text()：一个 2GB 的日志会直接把内存吃满，改用 with open() 迭代。⑤ 直接覆盖写正式文件：写到一半断电或抛异常，原文件就毁了；先写 .tmp 再 replace，同盘替换是原子的。'
FROM lesson WHERE slug = 'pd-paths-files';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 写一个函数，接收目录路径，返回该目录下最大的 5 个文件及其大小（按字节），要求用 pathlib 完成、不 import os。② 造一个多层目录结构，用 rglob 找出所有 .csv，统计每个文件的行数并打印成表格。③ 把课上那段原子写入改成通用函数 safe_write(path, text)，要求：自动建父目录、写临时文件、替换原文件，并在异常时清理临时文件。④ 故意把一个 UTF-8 文件按 GBK 读，捕获 UnicodeDecodeError 并给出友好提示。'
FROM lesson WHERE slug = 'pd-paths-files';

-- ============================================================
-- 第 2 课：requests：超时、重试与分页
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'requests.get(url) 这一行有两个致命默认值：没有超时，也不会因为 404 或 500 抛异常。没有超时意味着对端不响应时你的脚本会永久挂住；不抛异常意味着你必须自己检查状态码，否则 500 的响应体会被当成正常数据往下走。再叠加一个现实问题：接口几乎都是分页的，一页一页取完还要处理「最后一页」的判定。这一课把这三件事一次讲清。'
FROM lesson WHERE slug = 'pd-requests-api';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '一次带超时和异常处理的请求',
'import requests

url = "https://api.example.com/orders"

try:
    resp = requests.get(url, params={"page": 1, "size": 20}, timeout=(3.05, 10))
    resp.raise_for_status()
    data = resp.json()
    print("状态码:", resp.status_code)
    print("总数:", data.get("total"))
except requests.Timeout:
    print("请求超时，稍后重试")
except requests.HTTPError as exc:
    print("服务端返回错误:", exc.response.status_code)
except requests.RequestException as exc:
    print("网络异常:", type(exc).__name__)
except ValueError:
    print("响应不是合法 JSON")'
FROM lesson WHERE slug = 'pd-requests-api';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'timeout=(3.05, 10) 是一个二元组，前者是连接超时（TCP 握手多久算失败），后者是读取超时（连上之后多久没收到数据算失败）。官方文档建议连接超时略大于 3 的整数倍，因为 TCP 重传的默认间隔是 3 秒，写 3.05 能踩在重传窗口上，避免「刚好差一点点」的假超时。raise_for_status() 是必须显式调用的：requests 认为 4xx/5xx 也是「成功收到了响应」，不调用它，后面的 resp.json() 会把错误页当数据解析。异常顺序也有讲究：HTTPError 和 Timeout 都是 RequestException 的子类，所以具体的要写在前面，宽泛的兜底写在最后。'
FROM lesson WHERE slug = 'pd-requests-api';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'requests 常用参数与异常速查',
'| 参数 / 异常 | 作用 | 建议 |
| --- | --- | --- |
| timeout=(连接, 读取) | 超时控制 | 必填，永远不要省略 |
| params | 拼查询串 | 比自己拼 ? 和 & 安全，会自动转义 |
| headers | 请求头 | 带 UA、Authorization 时用 |
| json= | 发 JSON body | 自动设 Content-Type |
| data= | 发表单 / 原始 body | 表单场景用 |
| session | 复用连接与 Cookie | 批量请求必用 |
| raise_for_status() | 4xx/5xx 抛 HTTPError | 每次请求后都调用 |
| .json() | 解析响应 | 非 JSON 时抛 ValueError |
| requests.Timeout | 连接或读取超时 | 可重试 |
| requests.ConnectionError | DNS 失败、拒绝连接 | 可重试，注意退避 |
| requests.HTTPError | 4xx / 5xx | 4xx 重试无意义，5xx 可重试 |'
FROM lesson WHERE slug = 'pd-requests-api';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'Session、重试与分页',
'import requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

def build_session() -> requests.Session:
    session = requests.Session()
    retry = Retry(
        total=3,
        backoff_factor=0.5,
        status_forcelist=[429, 500, 502, 503, 504],
        allowed_methods=["GET"],
    )
    session.mount("https://", HTTPAdapter(max_retries=retry))
    session.headers.update({"User-Agent": "codepath-etl/1.0"})
    return session

def fetch_all(session, url, size=100, max_pages=200):
    items, page = [], 1
    while page <= max_pages:
        resp = session.get(url, params={"page": page, "size": size},
                           timeout=(3.05, 10))
        resp.raise_for_status()
        batch = resp.json().get("items", [])
        if not batch:
            break
        items.extend(batch)
        if len(batch) < size:
            break
        page += 1
    return items

session = build_session()
rows = fetch_all(session, "https://api.example.com/orders")
print("共取到", len(rows), "条")'
FROM lesson WHERE slug = 'pd-requests-api';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '网络请求的五个必修项',
'① 不写 timeout：线上最常见的「脚本卡死」就是它，一定要写。② 用 GET 做写操作：GET 会被浏览器、代理、重试机制重复执行，写操作必须用 POST 并加幂等键。③ 无限重试：重试要有上限和退避（backoff_factor），对 429 还要遵守 Retry-After，否则会把对端打挂、把自己封 IP。④ 只靠「本页返回条数小于 size 就结束」判分页：有的接口不足页也会补空对象，或者总数在 total 字段里，两种判定要结合 max_pages 兜底。⑤ 明文放 token：密钥走环境变量或配置文件，代码提交前用 .gitignore 挡住 .env。'
FROM lesson WHERE slug = 'pd-requests-api';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把课上第一段代码改成「重试 3 次」，要求识别 Timeout 和 5xx 才重试，4xx 直接放弃并打印响应体。② 用 httpbin.org 或本地起的接口验证：故意把 timeout 设成 0.001，观察抛出的异常类型。③ 给 fetch_all 加一个进度日志，每取完一页打印「第 N 页，累计 M 条」。④ 思考并回答：如果接口返回的是游标（next_cursor）而不是页码，fetch_all 该怎么改？把改法写成代码。'
FROM lesson WHERE slug = 'pd-requests-api';

-- ============================================================
-- 第 3 课：DataFrame：读取与筛选
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'pandas 的核心只有两个结构：Series（带标签的一维数组）和 DataFrame（共享同一套行索引的二维表）。日常 80% 的工作可以概括成四步：读进来、看清形状和类型、按条件筛出需要的行、取出需要的列。这一课把这四步的常用写法串起来，重点讲清楚 loc 和 iloc 的区别 —— 这是新手最容易混的一处。'
FROM lesson WHERE slug = 'pd-dataframe-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '先造一份数据再读',
'import pandas as pd
from pathlib import Path

Path("data").mkdir(exist_ok=True)
df = pd.DataFrame({
    "订单号": ["A001", "A002", "A003", "A004", "A005"],
    "城市": ["杭州", "上海", "杭州", "北京", "上海"],
    "金额": [128.5, 76.0, 320.0, 45.5, 210.0],
    "下单时间": pd.to_datetime(
        ["2026-01-03", "2026-01-04", "2026-02-11", "2026-02-12", "2026-03-01"]
    ),
})
df.to_csv("data/orders.csv", index=False, encoding="utf-8")

loaded = pd.read_csv("data/orders.csv", parse_dates=["下单时间"])
print("形状:", loaded.shape)
print(loaded.dtypes)
print(loaded.head(3))

print("金额统计:")
print(loaded["金额"].describe())'
FROM lesson WHERE slug = 'pd-dataframe-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'shape 返回 (行数, 列数)，永远先看它，避免在空表上做一堆操作还以为出了 bug。dtypes 决定后面能做什么运算：金额必须是数值型，如果是 object 说明列里混了字符串或空值。parse_dates 让下单时间在读取时就变成 datetime64，而不是读进来之后再 to_datetime 一次。head() 用来确认列名有没有多余空格、编码有没有问题。describe() 只对数值列生效，一次给出计数、均值、标准差、四分位数和最大最小值，能快速发现异常值（比如金额出现负数或几百万）。'
FROM lesson WHERE slug = 'pd-dataframe-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '读取与筛选速查',
'| 需求 | 写法 | 备注 |
| --- | --- | --- |
| 读 CSV | pd.read_csv(path, encoding="utf-8") | 中文文件务必指定编码 |
| 只读部分列 | pd.read_csv(path, usecols=["订单号", "金额"]) | 大文件省内存 |
| 指定类型 | pd.read_csv(path, dtype={"订单号": "string"}) | 防止订单号被当数字 |
| 解析日期 | pd.read_csv(path, parse_dates=["下单时间"]) | 一次到位 |
| 分块读大文件 | pd.read_csv(path, chunksize=100000) | 返回迭代器 |
| 按条件筛行 | df[df["金额"] > 100] | 布尔索引 |
| 筛行加选列 | df.loc[df["城市"] == "杭州", ["订单号", "金额"]] | 推荐写法 |
| 按位置取 | df.iloc[0:5, 0:2] | 只能填整数 |
| 字符串条件 | df.query("金额 > 100 and 城市 == ''杭州''") | 可读性最好 |
| 多值匹配 | df[df["城市"].isin(["杭州", "上海"])] | 等价于 SQL IN |
| 区间筛选 | df[df["金额"].between(50, 200)] | 闭区间 |'
FROM lesson WHERE slug = 'pd-dataframe-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'loc、iloc 与派生列',
'import pandas as pd

df = pd.read_csv("data/orders.csv", parse_dates=["下单时间"])

# loc：按标签（列名、行索引值）
print(df.loc[df["城市"] == "杭州", ["订单号", "金额"]])

# iloc：按位置（第几行、第几列）
print(df.iloc[0:2, 0:3])

# 排除某些列，比 iloc 稳（列顺序变了也不怕）
print(df.loc[:, df.columns != "下单时间"].head())

# 派生列：不要用循环，直接整列运算
df = df.assign(含税金额=(df["金额"] * 1.06).round(2),
               月份=df["下单时间"].dt.to_period("M").astype(str))

# 排序取前 N
top = df.sort_values("金额", ascending=False).head(3)
print(top[["订单号", "城市", "金额"]])

# 按城市分组看笔数
print(df["城市"].value_counts())'
FROM lesson WHERE slug = 'pd-dataframe-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, 'DataFrame 入门的五个坑',
'① 用 df["金额"][df["金额"] > 100] 这种链式索引：在 pandas 里可能触发 SettingWithCopyWarning，赋值也不会生效，统一改成 df.loc[条件, 列]。② 对 DataFrame 写 for 循环逐行改：慢几十倍，能整列运算就整列运算，实在要逐行用 itertuples() 而不是 iterrows()。③ 订单号被读成整数：前导零丢失（"000123" 变成 123），读的时候用 dtype={"订单号": "string"}。④ 用 df.append() 拼数据：已废弃且每次都要复制整表，改成收集到列表后 pd.concat(..., ignore_index=True)。⑤ 忘记 ignore_index：concat 之后索引重复，后面 loc 取出来的行数对不上。'
FROM lesson WHERE slug = 'pd-dataframe-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用一份真实的 CSV（或自己造 100 行），完成：只读需要的 4 列、把日期解析成 datetime、筛出金额大于 100 且城市属于杭州或上海的记录。② 用 loc 和 iloc 各取一次「前 3 行的订单号和金额」，说明两种写法的差异。③ 新增一列「是否大额」，金额大于 200 为 True，用 assign 实现。④ 用 value_counts 和 groupby 各算一次各城市的订单数，比较两个结果的索引形态有什么不同。'
FROM lesson WHERE slug = 'pd-dataframe-basics';

-- ============================================================
-- 第 4 课：缺失值、类型与分组聚合
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'真实数据几乎不会干净：金额列里混着空字符串、城市列里有缺失、数量列因为缺值被 pandas 自动转成浮点。这些问题不会让代码报错，只会让结果悄悄偏差 —— 求和时整行被跳过、分组时冒出一个 NaN 组、平均值分母少了几条。所以清洗的顺序应该是固定的：先看有多少缺失、再把类型修正、然后决定每条缺失怎么处理，最后才做聚合。'
FROM lesson WHERE slug = 'pd-clean-groupby';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '先看清脏在哪',
'import pandas as pd

raw = pd.DataFrame({
    "订单号": ["A001", "A002", "A003", "A004", "A005"],
    "城市": ["杭州", "上海", None, "杭州", "北京"],
    "金额": ["128.5", "76.0", "320.0", None, "45.5"],
    "数量": [2, 1, 4, 1, None],
})

print("各列缺失数:")
print(raw.isna().sum())
print("缺失比例:")
print((raw.isna().mean() * 100).round(1))
print("当前类型:")
print(raw.dtypes)
print("金额列去重后的样本:")
print(raw["金额"].dropna().unique())'
FROM lesson WHERE slug = 'pd-clean-groupby';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'这一步的目的是先量化再决策。isna().sum() 给出每列缺几个，isna().mean() 给出比例 —— 比例超过一半的列，基本可以考虑整列丢弃，而不是硬填。dtypes 里金额是 object，说明它现在既不是数字也不是日期，任何算术都会失败或悄悄按字符串拼接。最后看一眼唯一值，往往能发现「空字符串」「-」「N/A」这类伪装成正常值的脏数据，它们不会被 isna() 识别，需要在读入时用 na_values 声明。'
FROM lesson WHERE slug = 'pd-clean-groupby';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '缺失值与类型处理速查',
'| 需求 | 写法 | 注意 |
| --- | --- | --- |
| 统计缺失 | df.isna().sum() | 逐列计数 |
| 缺失比例 | df.isna().mean() | 乘 100 得百分比 |
| 字符串转数字 | pd.to_numeric(s, errors="coerce") | 转不了的变 NaN，不抛异常 |
| 填固定值 | s.fillna(0) | 数值列常用 |
| 用前值填充 | s.ffill() | 时间序列常用，注意首行仍为空 |
| 用均值填充 | s.fillna(s.mean()) | 会压低方差，慎用 |
| 删掉含缺失的行 | df.dropna(subset=["金额"]) | 只按关键列判断 |
| 删掉缺失过多的列 | df.drop(columns=cols) | 阈值一般取 50% |
| 改类型 | s.astype("int64") | 要求没有 NaN |
| 转成可空整数 | s.astype("Int64") | 大写 I，允许 NA |
| 读入时声明缺失标记 | pd.read_csv(path, na_values=["", "-", "N/A"]) | 从源头拦住脏值 |'
FROM lesson WHERE slug = 'pd-clean-groupby';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '清洗之后做分组聚合',
'import pandas as pd

raw = pd.DataFrame({
    "订单号": ["A001", "A002", "A003", "A004", "A005"],
    "城市": ["杭州", "上海", None, "杭州", "北京"],
    "金额": ["128.5", "76.0", "320.0", None, "45.5"],
    "数量": [2, 1, 4, 1, None],
})

clean = (raw
    .assign(金额=pd.to_numeric(raw["金额"], errors="coerce"),
            城市=raw["城市"].fillna("未知"),
            数量=raw["数量"].fillna(0).astype("int64"))
    .dropna(subset=["金额"]))

print("清洗后行数:", len(clean))

summary = (clean
    .groupby("城市", as_index=False)
    .agg(订单数=("订单号", "count"),
         总额=("金额", "sum"),
         均价=("金额", "mean"),
         数量合计=("数量", "sum"))
    .sort_values("总额", ascending=False))

print(summary)
print("总额校验:", round(summary["总额"].sum(), 2), "= 明细合计", clean["金额"].sum())'
FROM lesson WHERE slug = 'pd-clean-groupby';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '聚合结果对不上账的五个原因',
'① 用 mean 而不是 sum 做占比：均值的分母是「该组非空值个数」，不是该组行数，缺值会让均值虚高。② groupby 默认丢弃分组键为 NaN 的行：城市缺失的记录会整条消失，要么先 fillna，要么显式设置 dropna=False。③ 聚合后忘记 reset_index 或 as_index=False：结果索引变成城市名，后面按位置取列容易错。④ sum 会把布尔列当成 1/0 求和：想要「有多少条满足」，用 count 或 size 更清楚。⑤ 用 astype(int) 处理带缺失的列：直接报错，改用可空整数 "Int64" 或先 fillna。'
FROM lesson WHERE slug = 'pd-clean-groupby';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 造一份含 20% 缺失的数据，分别用「填 0」「填均值」「删行」三种方式处理，对比分组总额的差异，说明哪种在这个场景更合理。② 用 na_values 参数从读取阶段就把「空字符串」和「-」识别成 NaN。③ 写一段代码，自动丢弃缺失比例超过 60% 的列，并打印被丢弃的列名。④ 用 groupby 加 agg 一次算出各城市的订单数、总额、均价、最大单笔，要求结果按总额降序且索引是普通数字。'
FROM lesson WHERE slug = 'pd-clean-groupby';

-- ============================================================
-- 第 5 课：用 argparse 写可复用脚本
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'脚本一旦要被别人用、被定时任务跑，就不能再靠「改代码里的变量」来传参了。argparse 是标准库自带的命令行解析器：它能定义参数、自动生成 --help、自动做类型转换、参数错了直接给出清晰提示。写好的脚本应该是 python report.py data/orders.csv --city 杭州 -o out/a.csv 就能跑，而不是打开文件改第 12 行。'
FROM lesson WHERE slug = 'pd-cli-argparse';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '一个能直接用的命令行脚本',
'import argparse
from pathlib import Path

def parse_args(argv=None):
    parser = argparse.ArgumentParser(description="按城市汇总订单金额")
    parser.add_argument("input", type=Path, help="输入 CSV 路径")
    parser.add_argument("-o", "--output", type=Path,
                        default=Path("out/summary.csv"), help="输出路径")
    parser.add_argument("--city", action="append",
                        help="只统计指定城市，可重复传多次")
    parser.add_argument("--min-amount", type=float, default=0.0,
                        help="忽略小于该金额的记录")
    parser.add_argument("--dry-run", action="store_true",
                        help="只打印结果，不写文件")
    return parser.parse_args(argv)

if __name__ == "__main__":
    args = parse_args()
    print("输入:", args.input)
    print("输出:", args.output)
    print("城市:", args.city)
    print("最小金额:", args.min_amount)
    print("试运行:", args.dry_run)'
FROM lesson WHERE slug = 'pd-cli-argparse';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'几个设计上的取舍。第一，位置参数 input 是必填的（没有 default），可选参数用 -- 前缀，符合命令行惯例。第二，type=Path 让 argparse 直接帮你转成 Path 对象，脚本里就不用再 Path(args.input) 一次；同理 type=float 会在参数不是数字时立刻报错，而不是等到运算时才崩。第三，action="append" 让 --city 可以重复传，最终得到一个列表；如果只想传一次就用普通参数。第四，--dry-run 是布尔开关，action="store_true" 表示出现即为 True，这种「先看结果再落盘」的开关在实际运维里非常有用。最后那个 argv=None 参数是为了方便单元测试：测试时传一个列表进去，就不用真的去改 sys.argv。'
FROM lesson WHERE slug = 'pd-cli-argparse';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'argparse 常用配置速查',
'| 需求 | 写法 | 说明 |
| --- | --- | --- |
| 位置参数 | add_argument("input") | 必填，按顺序解析 |
| 可选参数 | add_argument("--city") | 可省略 |
| 短选项 | add_argument("-o", "--output") | 两种写法都认 |
| 默认值 | default=Path("out") | 不传时使用 |
| 类型转换 | type=int / float / Path | 转换失败自动报错 |
| 必须传 | required=True | 仅对可选参数有效 |
| 多值（重复传） | action="append" | 得到列表 |
| 多值（空格分隔） | nargs="+" | --city 杭州 上海 |
| 布尔开关 | action="store_true" | 出现即 True |
| 限定取值 | choices=["csv", "json"] | 非法值自动拒绝 |
| 互斥参数 | add_mutually_exclusive_group() | 两个参数只能给一个 |
| 子命令 | add_subparsers(dest="cmd", required=True) | git commit 那种结构 |'
FROM lesson WHERE slug = 'pd-cli-argparse';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '子命令与参数校验',
'import argparse

def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="report", description="订单报表工具")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_sum = sub.add_parser("summary", help="按维度汇总")
    p_sum.add_argument("--by", default="城市",
                       choices=["城市", "月份", "城市月份"])
    p_sum.add_argument("--top", type=int, default=10)

    p_exp = sub.add_parser("export", help="导出明细")
    p_exp.add_argument("--format", choices=["csv", "json"], default="csv")
    group = p_exp.add_mutually_exclusive_group()
    group.add_argument("--all", action="store_true", help="导出全部")
    group.add_argument("--since", help="只导出该日期之后")

    return parser

if __name__ == "__main__":
    args = build_parser().parse_args()
    if args.cmd == "summary":
        print("按", args.by, "汇总前", args.top, "名")
    else:
        print("导出", args.format, "全量?", args.all, "起始:", args.since)'
FROM lesson WHERE slug = 'pd-cli-argparse';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '命令行脚本的五个约定',
'① 参数名用短横线（--min-amount）而不是下划线：命令行惯例如此，argparse 会自动把短横线映射成 args.min_amount。② 不要把路径写死在代码里：全部走参数或环境变量，否则定时任务和本地调试必冲突。③ 出错时用 parser.error("原因") 退出（返回码 2），而不是 raise，这样调用方能明确区分「参数错」和「运行错」。④ 输出路径的父目录要自己建：Path(args.output).parent.mkdir(parents=True, exist_ok=True)，别指望目录已存在。⑤ 脚本退出码要有意义：成功 0、参数错 2、业务失败 1，定时任务靠它判断是否需要告警。'
FROM lesson WHERE slug = 'pd-cli-argparse';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把上一课的分组聚合逻辑接到这个 CLI 上，要求支持 --city 重复传、--min-amount 过滤、--dry-run 只打印不写文件。② 给脚本加上 --output 的父目录自动创建，并用一个不存在的深层路径验证。③ 用子命令实现 summary 和 export 两个动作，要求 --format 只接受 csv 和 json。④ 写一个小测试：用 parse_args(["data/a.csv", "--city", "杭州"]) 断言解析结果，体会 argv 参数为什么有用。'
FROM lesson WHERE slug = 'pd-cli-argparse';

-- ============================================================
-- 第 6 课：日志与失败可重跑
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'自动化脚本真正跑起来之后，你不在旁边看着。出问题时唯一能依靠的就是日志：它要能回答「跑到哪一步了」「哪条数据出的错」「重跑会不会重复处理」。所以一个能上生产的脚本必须有两样东西 —— 结构化、带时间戳的日志，以及一份能让自己中断后接着跑的进度记录。这一课用 logging 加一个 JSON 状态文件把这两件事补齐。'
FROM lesson WHERE slug = 'pd-logging-rerun';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '配置一份能落盘的日志',
'import logging
from pathlib import Path

Path("logs").mkdir(exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(name)s %(message)s",
    handlers=[
        logging.FileHandler("logs/etl.log", encoding="utf-8"),
        logging.StreamHandler(),
    ],
)

log = logging.getLogger("etl")

log.info("开始处理，共 %s 个文件", 3)
log.warning("第 2 个文件只有表头，跳过")
try:
    total = 10 / 0
except ZeroDivisionError:
    log.exception("汇总失败")'
FROM lesson WHERE slug = 'pd-logging-rerun';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'format 里的 %(asctime)s、%(levelname)s、%(name)s 是格式化占位符，分别输出时间、级别、logger 名称，后面接自己的消息。两个 handler 意味着同一份日志既写文件又打到终端：本地调试看屏幕，线上排查看文件。log.info("共 %s 个文件", 3) 这种写法比 f-string 更好，因为只有该级别真的输出时才会做字符串拼接，海量日志下能省下可观的开销。log.exception 是唯一会自动附上完整堆栈的方法，专门用在 except 块里；它输出的级别是 ERROR，不需要再手动写 exc_info=True。注意日志文件必须显式 encoding="utf-8"，否则中文在 Windows 上会变成乱码。'
FROM lesson WHERE slug = 'pd-logging-rerun';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '日志级别与常用写法',
'| 级别 | 用在什么场景 | 线上是否保留 |
| --- | --- | --- |
| DEBUG | 变量值、循环细节 | 默认关闭 |
| INFO | 开始、结束、处理了多少条 | 保留 |
| WARNING | 可继续但需关注（数据为空、字段缺失） | 保留 |
| ERROR | 本次任务失败，但程序还能继续 | 保留并告警 |
| CRITICAL | 整个服务不可用 | 立即告警 |
| log.exception | except 块里打印堆栈 | 只用在异常分支 |
| logger.exception vs logger.error | 前者自动带堆栈 | 排查必用前者 |
| 日志轮转 | RotatingFileHandler / TimedRotatingFileHandler | 防止日志无限增长 |'
FROM lesson WHERE slug = 'pd-logging-rerun';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '断点续跑：进度落盘',
'import json
import logging
from pathlib import Path

log = logging.getLogger("etl")
Path("data").mkdir(exist_ok=True)
state_file = Path("data") / "state.json"

def load_state() -> dict:
    if state_file.exists():
        return json.loads(state_file.read_text(encoding="utf-8"))
    return {"done": []}

def save_state(state: dict) -> None:
    tmp = state_file.with_suffix(".tmp")
    tmp.write_text(json.dumps(state, ensure_ascii=False, indent=2),
                   encoding="utf-8")
    tmp.replace(state_file)

state = load_state()
log.info("历史已完成 %s 个", len(state["done"]))

for name in ["2026-01.csv", "2026-02.csv", "2026-03.csv"]:
    if name in state["done"]:
        log.info("跳过已完成：%s", name)
        continue
    try:
        log.info("开始处理 %s", name)
        state["done"].append(name)
        save_state(state)
        log.info("完成 %s", name)
    except Exception:
        log.exception("处理 %s 失败，已保留进度", name)
        break

log.info("本轮结束，累计完成 %s 个", len(state["done"]))'
FROM lesson WHERE slug = 'pd-logging-rerun';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '可重跑脚本的五个要点',
'① 进度必须落盘且原子写：先写 .tmp 再 replace，否则中途断电会留下半个 JSON，下次启动直接解析失败。② 只记录「成功完成」的单元：失败的不写进 done，重跑时自然会再试一次，这是幂等的关键。③ 处理单元要有稳定标识：用文件名、订单号这类业务主键，不要用数组下标，否则顺序一变就对不上。④ 日志里要能定位到具体数据：至少打出「文件名 + 行号 + 关键字段」，只写「处理失败」等于没写。⑤ 异常不要全部吞掉：捕获后要么记录并继续（可跳过的单条错误），要么记录并中断（结构性问题），两种语义要分开写，不能一律 except: pass。'
FROM lesson WHERE slug = 'pd-logging-rerun';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把课上两段代码合并成一个完整脚本：配置日志 → 读进度 → 逐文件处理 → 失败中断 → 结束打印汇总。② 人为让第二个文件抛异常，验证重跑时第一个文件被跳过、第二个文件被重试。③ 把 FileHandler 换成 TimedRotatingFileHandler，设置为每天轮转、保留 7 天，说明为什么生产环境必须做轮转。④ 给日志加一个「任务 ID」（每次启动生成一个短随机串），说明它在多实例并发跑同一任务时能解决什么问题。'
FROM lesson WHERE slug = 'pd-logging-rerun';

-- 内容版本号同步（方便在课程页区分「已扩充」的课时）
UPDATE lesson
SET content_version = '0.2.0'
WHERE slug IN ('pd-paths-files', 'pd-requests-api', 'pd-dataframe-basics',
               'pd-clean-groupby', 'pd-cli-argparse', 'pd-logging-rerun');
