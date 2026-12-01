-- 「Python 编程入门」内容扩充：把每节课从 3 个内容块（段落 / 代码 / 提示）扩成
-- 「概念 → 最小可运行示例 → 逐段解释 → 速查表 → 进阶示例 → 常见错误 → 练习」的教程结构，
-- 参考菜鸟教程的组织方式：先给能跑的实例，再解释为什么，最后指出新手常踩的坑。
-- 说明：本脚本整体可重复执行（先按 slug 清空旧块，再重新写入），不会影响其他课程的内容。

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('py-syntax-types', 'py-control-flow', 'py-collections',
         'py-functions', 'py-venv-modules', 'py-errors-pytest')
);

-- ============================================================
-- 第 1 课：变量、类型与动态绑定
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Python 里没有「声明变量」这一步：写下 name = "Ada" 的瞬间，你就创建了一个字符串对象，并给它绑了一个名字。名字本身不带类型，类型长在对象身上，所以同一个名字可以先指整数、再指字符串。理解「名字贴在对象上」这件事，后面遇到的参数传递、列表复制、闭包才讲得通。'
FROM lesson WHERE slug = 'py-syntax-types';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '第一个完整例子',
'# 赋值 = 把名字绑到一个对象上
name = "Ada"          # str
age = 36              # int
height = 1.68         # float
is_adult = age >= 18  # bool，比较运算的结果就是布尔值

print(name, age, height, is_adult)

# type() 看对象是什么类型，id() 看对象在内存里是谁
print(type(age))      # <class "int">
print(type(height))   # <class "float">

# 同一个名字可以改指别的类型：这不是类型转换，是换了对象
age = "thirty-six"
print(type(age))      # <class "str">'
FROM lesson WHERE slug = 'py-syntax-types';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'上面这段有三处值得停下来看。第一，age = "thirty-six" 并没有「把 int 变成 str」，而是让名字 age 松开了原来的整数、转去指向一个新的字符串对象，旧整数如果没人再引用，会被垃圾回收。第二，布尔值本质上是整数的子类，True == 1、False == 0，做算术会得到数字。第三，Python 变量必须先赋值才能用，读一个从没赋过值的名字会直接抛 NameError，而不是给你一个 None。'
FROM lesson WHERE slug = 'py-syntax-types';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常用内置类型速查',
'| 类型 | 写法 | 说明 | 示例 |
| --- | --- | --- | --- |
| int | 整数 | 任意精度，不会溢出 | count = 42 |
| float | 小数 | 双精度，存在误差 | price = 9.9 |
| str | 字符串 | 不可变，单双引号等价 | name = "Ada" |
| bool | 布尔 | 只有 True / False | ok = True |
| NoneType | 空值 | 表示「没有值」，只有一个 None | result = None |
| list | 列表 | 有序、可变、可重复 | tags = ["py", "sql"] |
| dict | 字典 | 键值对，按键取值 | user = {"id": 1} |'
FROM lesson WHERE slug = 'py-syntax-types';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '类型转换与格式化输出',
'# 用户输入永远是字符串，算数前必须转换
raw = "18"
age = int(raw)            # "18" -> 18
price = float("9.90")     # "9.90" -> 9.9
text = str(42)            # 42 -> "42"

# f-string：把变量直接嵌进字符串，最常用的输出方式
print(f"{name} 今年 {age} 岁，身高 {height:.2f} 米")
print(f"{price=}")        # 调试时顺手打印「变量名=值」

# 转换失败会抛 ValueError，这是要处理的正常情况
try:
    int("十八")
except ValueError as e:
    print("转换失败：", e)'
FROM lesson WHERE slug = 'py-syntax-types';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '新手最容易踩的三个坑',
'① 浮点数有误差：0.1 + 0.2 得到 0.30000000000000004，判断相等要用 abs(a - b) < 1e-9，涉及金额一律用 decimal.Decimal。② is 比的是「是不是同一个对象」，== 比的是「值相不相等」；小整数和短字符串因为有缓存，有时 is 恰好为 True，会让人误以为可以这么写。③ 不要用 str / list / dict 当变量名，它们会把内置类型遮住，之后再调 str(42) 就直接报错。'
FROM lesson WHERE slug = 'py-syntax-types';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：定义一个变量保存你的姓名，再定义两个整数保存身高（厘米）和体重（公斤），用 f-string 输出一句「张三，身高 175 厘米，体重 68 公斤，BMI 22.2」，BMI 用 体重 / (身高 / 100) ** 2 算出来，保留一位小数。写完后把其中一个变量改成字符串，看报错信息长什么样——认识报错，比一次写对更重要。'
FROM lesson WHERE slug = 'py-syntax-types';

-- ============================================================
-- 第 2 课：分支、循环与推导式
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'程序默认从上往下顺序执行，分支让它「遇到不同情况走不同路」，循环让它「把同一件事重复做完」。Python 靠缩进划分代码块：同一个缩进层级属于同一块，通常用 4 个空格，混用 Tab 和空格会直接报 IndentationError。'
FROM lesson WHERE slug = 'py-control-flow';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'if / elif / else',
'score = 87

if score >= 90:
    level = "优秀"
elif score >= 75:
    level = "良好"
elif score >= 60:
    level = "及格"
else:
    level = "不及格"

print(f"{score} 分 -> {level}")

# 条件可以组合：and / or / not，括号写清楚优先级
age = 20
has_ticket = True
if age >= 18 and has_ticket:
    print("可以入场")

# 空值判断：None、空字符串、空列表都算「假」
name = ""
if not name:
    print("名字不能为空")'
FROM lesson WHERE slug = 'py-control-flow';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'if 只认「真」和「假」两种结果。Python 里 0、0.0、空字符串、空列表、空字典、None 都判断为假，其余为真——所以 if not name 比 if name == "" 更通用。elif 是 else if 的缩写，自上而下匹配，命中一个就不再往下判断，因此把范围窄的条件写前面、宽的条件写后面，否则后面的分支永远轮不到。'
FROM lesson WHERE slug = 'py-control-flow';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '比较与逻辑运算',
'| 运算符 | 含义 | 示例 | 结果 |
| --- | --- | --- | --- |
| == | 值相等 | 1 == 1.0 | True |
| != | 不相等 | "a" != "b" | True |
| > < >= <= | 大小比较 | 3 > 2 | True |
| in | 是否在容器里 | "py" in "python" | True |
| and | 都为真才真 | True and False | False |
| or | 有一个真就真 | True or False | True |
| not | 取反 | not 0 | True |'
FROM lesson WHERE slug = 'py-control-flow';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'for / while / enumerate / zip',
'nums = [3, 1, 4, 1, 5]

# for：遍历容器，最常见的写法
total = 0
for n in nums:
    total += n
print("总和", total)

# 需要下标就用 enumerate，不要写 range(len(nums))
for i, n in enumerate(nums, start=1):
    print(f"第 {i} 个是 {n}")

# 两个列表并排遍历用 zip
names = ["Ada", "Alan"]
ages = [36, 41]
for name, age in zip(names, ages):
    print(name, age)

# while：条件满足就一直转，务必让条件有变化，否则死循环
count = 3
while count > 0:
    print("倒计时", count)
    count -= 1

# for ... else：循环「正常跑完」才执行 else，中途 break 就跳过
target = 4
for n in nums:
    if n == target:
        print("找到了", target)
        break
else:
    print("没找到", target)'
FROM lesson WHERE slug = 'py-control-flow';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'python', '推导式：一行生成序列',
'nums = [3, 1, 4, 1, 5]

# 列表推导：[表达式 for 变量 in 可迭代对象 if 条件]
evens = [n for n in nums if n % 2 == 0]        # [4]
squares = [n * n for n in nums]                 # [9, 1, 16, 1, 25]

# 字典推导：把两个列表拼成映射
pairs = {name: age for name, age in zip(["Ada", "Alan"], [36, 41])}

# 集合推导：自动去重
unique = {n % 3 for n in nums}                  # {0, 1, 2}

print(evens, squares, pairs, unique)

# 超过两层嵌套就该拆成普通 for，可读性比行数重要
matrix = [[1, 2], [3, 4]]
flat = [x for row in matrix for x in row]       # [1, 2, 3, 4]'
FROM lesson WHERE slug = 'py-control-flow';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '四个高频错误',
'① 把 = 写成 ==，或在 if 后面漏掉冒号。② 缩进不统一：同一段里混用 Tab 和空格，报 IndentationError: unindent does not match any outer indentation level。③ 边遍历边删元素——for n in nums 期间调用 nums.remove(n) 会跳过元素，正确做法是遍历副本 for n in nums[:]，或者用列表推导生成新列表。④ while 忘了改条件，程序卡死，Ctrl + C 可以中断。'
FROM lesson WHERE slug = 'py-control-flow';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 写一段代码，遍历 1 到 100，把能被 3 整除的数收集进列表，再用推导式重写一遍，比较两者行数。② 给一个成绩列表 [88, 59, 92, 73]，用 for 循环输出每人等级（用第 2 个例子的 if 结构）。③ 用 while 写一个「猜数字」小游戏，答案固定为 7，最多猜 3 次，猜中打印「猜对了」并 break，三次都没中打印「机会用完」。'
FROM lesson WHERE slug = 'py-control-flow';

-- ============================================================
-- 第 3 课：列表、字典与集合
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'三种容器解决三种不同的需求：list 管顺序，元素有先后、可重复、能改；dict 管映射，用键快速找到值；set 管去重和成员判断，元素不重复、没有顺序。选错的代价很直接——用 list 判断「某个 id 在不在」是逐个数过去，几十万条数据会明显卡顿，换成 set 就是一次哈希查找。'
FROM lesson WHERE slug = 'py-collections';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '列表：增删改查与切片',
'langs = ["python", "java", "go"]

langs.append("rust")          # 末尾追加
langs.insert(1, "c")          # 指定位置插入
langs.remove("java")          # 按值删除，值不存在会抛 ValueError
last = langs.pop()            # 弹出末尾元素并返回
print(langs, last)

print(langs[0])               # 第一个
print(langs[-1])              # 最后一个
print(langs[1:3])             # 切片：含头不含尾
print(langs[::-1])            # 反转副本

# 排序：sorted 返回新列表，.sort() 原地改
nums = [3, 1, 4, 1, 5]
print(sorted(nums))           # [1, 1, 3, 4, 5]
print(sorted(nums, reverse=True))

# 按规则排序用 key
people = [{"name": "Ada", "age": 36}, {"name": "Alan", "age": 41}]
people.sort(key=lambda p: p["age"], reverse=True)'
FROM lesson WHERE slug = 'py-collections';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 3, NULL, '列表常用方法',
'| 方法 | 作用 | 是否改原列表 |
| --- | --- | --- |
| append(x) | 末尾追加一个元素 | 是 |
| extend(iter) | 末尾逐个追加多个元素 | 是 |
| insert(i, x) | 在下标 i 处插入 | 是 |
| remove(x) | 删除第一个等于 x 的元素 | 是 |
| pop(i) | 删除并返回下标 i 的元素 | 是 |
| index(x) | 查找下标，找不到抛 ValueError | 否 |
| count(x) | 统计出现次数 | 否 |
| sort() | 原地排序 | 是 |
| sorted(lst) | 返回排好序的新列表 | 否 |'
FROM lesson WHERE slug = 'py-collections';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 4, 'python', '字典：按键取值与安全访问',
'user = {"id": 7, "name": "Ada", "roles": ["dev"]}

print(user["name"])               # 键不存在会抛 KeyError
print(user.get("email"))          # 键不存在返回 None，不抛异常
print(user.get("email", ""))      # 给个默认值更省事

user["email"] = "ada@example.com" # 新增或覆盖
del user["roles"]                 # 删除键
print("name" in user)             # 判断键是否存在

# 遍历：keys / values / items
for key, value in user.items():
    print(key, value)

# setdefault：有就返回，没有就先塞一个再返回
user.setdefault("roles", []).append("ops")

# 合并两个字典（3.9+）
defaults = {"theme": "light", "lang": "zh"}
merged = {**defaults, "theme": "dark"}    # 后面的覆盖前面的'
FROM lesson WHERE slug = 'py-collections';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '集合：去重、交并差',
'nums = [1, 2, 2, 3, 3, 4]
unique = set(nums)               # {1, 2, 3, 4}

a = {1, 2, 3}
b = {3, 4, 5}
print(a & b)                     # 交集 {3}
print(a | b)                     # 并集 {1, 2, 3, 4, 5}
print(a - b)                     # 差集 {1, 2}
print(a ^ b)                     # 对称差 {1, 2, 4, 5}

# 成员判断：set 平均 O(1)，list 是 O(n)
blocked = {1001, 1002, 1003}
if 1002 in blocked:
    print("已封禁")

# 注意：set 元素必须可哈希，不能放 list / dict
# 要保留顺序去重，用 dict.fromkeys
ordered = list(dict.fromkeys(nums))   # [1, 2, 3, 4]'
FROM lesson WHERE slug = 'py-collections';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '两个必须记住的行为',
'① 赋值不是复制：b = a 之后，a 和 b 指向同一个列表，改 b 等于改 a；要独立副本用 a.copy() 或 a[:]，但这也只是浅拷贝，列表里套列表时内层仍然共享，需要 copy.deepcopy。② 字典的键必须可哈希（数字、字符串、元组可以，列表和字典不行），键重复时后写的覆盖先写的；3.7 起字典保持插入顺序，所以按添加顺序遍历是可靠的。'
FROM lesson WHERE slug = 'py-collections';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：给一组订单数据 orders = [{"user": "a", "amount": 30}, {"user": "b", "amount": 50}, {"user": "a", "amount": 20}]，① 用字典统计每个用户的总金额；② 用列表推导筛出金额大于 25 的订单；③ 用集合列出出现过的所有用户名。三道题分别对应字典累加、列表筛选、集合去重这三个最常用的套路。'
FROM lesson WHERE slug = 'py-collections';

-- ============================================================
-- 第 4 课：函数、默认参数与可变默认值
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'函数是把「一段有名字的逻辑」打包起来：给定输入（参数），返回输出（return）。它的价值不只是少写代码，更在于把意图命名出来——calc_bmi(175, 68) 比散落在主流程里的一串除法更容易读懂，也更容易单独测试。'
FROM lesson WHERE slug = 'py-functions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '从最简单的函数开始',
'def greet(name):
    """给名字，返回一句问候。"""   # 函数下方的字符串就是文档
    return f"你好，{name}"

print(greet("Ada"))

# 有默认值的参数：调用时可以省略
def greet_all(name, prefix="同学"):
    return f"你好，{prefix}{name}"

print(greet_all("Ada"))                 # 用默认值
print(greet_all("Ada", prefix="老师"))  # 关键字传参，顺序无所谓

# 没有 return 时，函数返回 None
def log(msg):
    print("[log]", msg)

result = log("启动完成")
print(result)                           # None'
FROM lesson WHERE slug = 'py-functions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 3, NULL, '四种参数写法',
'| 写法 | 名称 | 说明 | 示例 |
| --- | --- | --- | --- |
| a, b | 位置参数 | 按顺序对应，个数必须匹配 | f(1, 2) |
| a=1 | 默认参数 | 省略时用默认值，必须放在位置参数后面 | f(1) |
| *args | 可变位置参数 | 收集多余的参数成元组 | f(1, 2, 3) |
| **kwargs | 可变关键字参数 | 收集多余的关键字参数成字典 | f(x=1, y=2) |'
FROM lesson WHERE slug = 'py-functions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 4, 'python', '实际一点的例子：带校验与类型注解',
'def calc_bmi(height_cm: float, weight_kg: float) -> float:
    """根据身高（厘米）和体重（公斤）计算 BMI，保留一位小数。"""
    if height_cm <= 0:
        raise ValueError("身高必须大于 0")
    meters = height_cm / 100
    return round(weight_kg / (meters ** 2), 1)

def summarize(name, *scores, **extra):
    """scores 收集所有位置参数，extra 收集所有关键字参数。"""
    avg = sum(scores) / len(scores) if scores else 0
    tags = ", ".join(f"{k}={v}" for k, v in extra.items())
    return f"{name}: 平均 {avg:.1f} 分（{tags}）"

print(calc_bmi(175, 68))
print(summarize("Ada", 90, 85, 78, class_name="高三 1 班"))

# 函数也是对象，可以当参数传
def apply(func, value):
    return func(value)

print(apply(str.upper, "python"))   # PYTHON'
FROM lesson WHERE slug = 'py-functions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 5, NULL, '可变默认值：最经典的陷阱',
'写 def add(item, bucket=[]) 时，这个空列表只在函数定义时创建一次，之后每次调用都共用同一个——第一次调用放进去的元素，第二次还能看到。正确写法是默认值用 None，进函数再创建：def add(item, bucket=None): bucket = [] if bucket is None else bucket。同理不要用 {} 或 set() 当默认值。'
FROM lesson WHERE slug = 'py-functions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'python', '默认参数的坑与作用域',
'# 错误示范：默认列表在定义时只创建一次
def bad_add(item, bucket=[]):
    bucket.append(item)
    return bucket

print(bad_add(1))    # [1]
print(bad_add(2))    # [1, 2]，第二次带着上一次的结果

# 正确写法
def good_add(item, bucket=None):
    if bucket is None:
        bucket = []
    bucket.append(item)
    return bucket

print(good_add(1))   # [1]
print(good_add(2))   # [2]

# 作用域 LEGB：局部 -> 外层函数 -> 全局 -> 内置
count = 0
def increase():
    global count     # 想改全局变量必须声明，否则会被当成新建局部变量
    count += 1

increase()
print(count)         # 1'
FROM lesson WHERE slug = 'py-functions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 写一个函数 format_price(amount, symbol="¥", decimals=2)，返回格式化后的价格字符串，调用三次分别用默认参数、指定符号、指定小数位。② 写一个函数 average(*nums)，没有参数时返回 0，否则返回平均值，并用 try 处理传入了非数字的情况。③ 故意写一个带可变默认值的函数，连续调用两次观察结果，再改成 None 版本，确认问题消失。'
FROM lesson WHERE slug = 'py-functions';

-- ============================================================
-- 第 5 课：模块、包与虚拟环境
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'一个 .py 文件就是一个模块，一个带 __init__.py（3.3 之后也可以没有）的目录就是一个包。模块解决「代码放哪」的问题，虚拟环境解决「装的库给谁用」的问题：每个项目一套独立的依赖，互不干扰，也不会污染系统 Python。'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '导入模块的几种写法',
'# 1. 导入整个模块，用 模块名.成员 访问
import math
print(math.sqrt(16))          # 4.0

# 2. 只导入需要的成员
from math import sqrt, pi
print(sqrt(9), pi)

# 3. 起别名，避免名字太长或冲突
import datetime as dt
print(dt.date.today())

# 4. 导入自己写的模块（同目录下的 tools.py）
# from tools import slugify

# 5. 模块被直接运行 vs 被导入
def main():
    print("作为脚本运行")

if __name__ == "__main__":     # 只有 python tools.py 时成立
    main()'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 3, NULL, '导入方式对比',
'| 写法 | 调用方式 | 适用场景 |
| --- | --- | --- |
| import math | math.sqrt(4) | 成员多、想保留来源 |
| from math import sqrt | sqrt(4) | 只用一两个成员 |
| import numpy as np | np.array([]) | 社区惯例的缩写 |
| from .utils import x | x | 包内部相对导入 |
| import pkg.sub | pkg.sub.f() | 导入子模块 |'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 4, 'text', '一个包长什么样',
'myproject/
├── app/
│   ├── __init__.py        # 标记这是一个包，可放包级初始化
│   ├── config.py
│   └── services/
│       ├── __init__.py
│       └── user.py        # from ..config import DEBUG
├── tests/
│   └── test_user.py
├── requirements.txt
└── main.py                # from app.services.user import get_user

# __init__.py 里常见的写法：控制对外暴露什么
# from .user import get_user
# __all__ = ["get_user"]'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '虚拟环境：创建、激活、导出依赖',
'# 在项目根目录创建一个叫 .venv 的环境
python -m venv .venv

# 激活（Windows PowerShell）
.venv\Scripts\Activate.ps1
# 激活（macOS / Linux）
source .venv/bin/activate

# 激活后 pip 装的包只进这个环境
python -m pip install requests
python -m pip freeze > requirements.txt

# 别人拿到项目后，一条命令还原依赖
python -m pip install -r requirements.txt

# 退出环境
deactivate'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '常见坑',
'① 自己写的文件不要叫 random.py、json.py、email.py，会遮蔽标准库，导入时直接报奇怪的错误。② 忘了激活环境，pip install 装到全局，项目里却 import 不到——先确认命令行提示符前有 (.venv)。③ PowerShell 激活时报「禁止运行脚本」，用 Set-ExecutionPolicy -Scope CurrentUser RemoteSigned 放开当前用户。④ requirements.txt 建议只写直接依赖并锁版本，pip freeze 会把间接依赖也全列上，升级时容易互相锁死。'
FROM lesson WHERE slug = 'py-venv-modules';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 新建 tools.py，写一个 slugify(text) 函数把「Hello World」变成 hello-world，再在另一个文件里导入调用。② 把 tools.py 放进 utils/ 目录，加上 __init__.py，改成 from utils.tools import slugify，确认还能跑。③ 在项目里创建 .venv，装一个 requests，用 pip freeze 导出 requirements.txt，然后 deactivate 再 pip show requests，确认环境隔离生效。'
FROM lesson WHERE slug = 'py-venv-modules';

-- ============================================================
-- 第 6 课：异常处理与 pytest 起步
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'异常是「程序遇到做不到的事」时抛出的信号：文件不存在、网络超时、用户输入了字母却要转成数字。异常处理不是把所有代码包一层 try 就完事，而是明确「哪一步可能失败、失败了我能做什么」——能兜底就兜底，兜不了就带着上下文往上抛。'
FROM lesson WHERE slug = 'py-errors-pytest';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', 'try / except / else / finally 完整结构',
'def parse_age(raw):
    try:
        age = int(raw)              # 可能抛 ValueError
    except ValueError:
        print(f"「{raw}」不是合法数字")
        return None
    except TypeError:
        print("传入了不支持的类型")
        return None
    else:
        # 没有异常才执行，适合放依赖成功结果的逻辑
        if age < 0:
            raise ValueError("年龄不能为负")
        return age
    finally:
        # 无论如何都执行，用来释放资源
        print("解析结束")

print(parse_age("18"))
print(parse_age("abc"))'
FROM lesson WHERE slug = 'py-errors-pytest';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 3, NULL, '常见异常类型',
'| 异常 | 什么时候出现 | 典型场景 |
| --- | --- | --- |
| ValueError | 类型对但值不对 | int("abc") |
| TypeError | 类型本身不对 | "a" + 1 |
| KeyError | 字典没有这个键 | d["missing"] |
| IndexError | 列表下标越界 | [1,2][5] |
| FileNotFoundError | 文件不存在 | open("no.txt") |
| ZeroDivisionError | 除以 0 | 1 / 0 |
| AttributeError | 对象没有这个属性 | None.strip() |'
FROM lesson WHERE slug = 'py-errors-pytest';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 4, 'python', '自定义异常与向上抛',
'class ConfigError(Exception):
    """项目自己的配置类错误，方便上层统一捕获。"""

def load_config(data):
    if "host" not in data:
        raise ConfigError("缺少 host 配置")
    return data

try:
    load_config({"port": 8080})
except ConfigError as e:
    print("配置有问题：", e)

# 捕获后包装再抛，保留原始异常链
def read_int(path):
    try:
        with open(path, encoding="utf-8") as f:
            return int(f.read().strip())
    except (OSError, ValueError) as e:
        raise RuntimeError(f"读取 {path} 失败") from e'
FROM lesson WHERE slug = 'py-errors-pytest';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'pytest：三步写出第一个测试',
'# 文件命名必须 test_*.py，函数以 test_ 开头
# 被测代码假设放在 calc.py
from calc import calc_bmi
import pytest

def test_calc_bmi_normal():
    assert calc_bmi(175, 68) == 22.2

def test_calc_bmi_rejects_zero_height():
    with pytest.raises(ValueError):
        calc_bmi(0, 68)

@pytest.mark.parametrize("h, w, expected", [
    (170, 65, 22.5),
    (160, 50, 19.5),
])
def test_calc_bmi_multiple_cases(h, w, expected):
    assert calc_bmi(h, w) == expected

# 运行：pytest -q        只跑一遍
# 运行：pytest -q -k bmi 只跑名字含 bmi 的用例'
FROM lesson WHERE slug = 'py-errors-pytest';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '异常处理的四条底线',
'① 不要写裸 except:，它连 Ctrl+C 和内存不足都吞掉，至少写 except Exception，并且优先捕获具体类型。② except 里只打一行「出错了」等于没处理，要么记录可排查的信息，要么重新抛出。③ 能用 if 判断的别用异常兜底（比如先判断文件存在），异常留给真正的意外。④ 测试里断言要具体，assert result 不如 assert result == 22.2，否则失败时看不出差在哪。'
FROM lesson WHERE slug = 'py-errors-pytest';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 写一个 safe_div(a, b) 函数，b 为 0 时返回 None 并打印提示，用 try/except 实现，再用 if 实现一遍，体会两种写法的差别。② 自定义 ValidationError，写一个校验用户名的函数：长度 3 到 12、只能包含字母数字下划线，不合格就抛异常。③ 给这个函数写三个 pytest 用例：合法、太短、含非法字符，运行 pytest -q 确认全绿。'
FROM lesson WHERE slug = 'py-errors-pytest';

-- 内容版本号同步（方便在课程页区分「已扩充」的课时）
UPDATE lesson
SET content_version = '0.2.0'
WHERE slug IN ('py-syntax-types', 'py-control-flow', 'py-collections',
               'py-functions', 'py-venv-modules', 'py-errors-pytest');
