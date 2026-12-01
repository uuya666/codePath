-- 「Python 编程入门」课程结构重组（第 2 批：第 4~5 章）。
-- 第 4 章 函数与进阶语法（4 节）：原有 py-functions 迁入，新增作用域与闭包、装饰器、with。
-- 第 5 章 面向对象与类型（3 节）：类与数据类、类型注解、模块与包。
-- 迁走 py-functions 后，「数据结构与函数」章节变空，一并删除。
-- 说明：脚本可重复执行（章节/课时按标题与 slug 判重，内容块先按 slug 清空）。

-- ============================================================
-- 一、新建第 4~5 章
-- ============================================================

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '函数与进阶语法', 4 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '函数与进阶语法');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '面向对象与类型', 5 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '面向对象与类型');

-- ============================================================
-- 二、把 py-functions 迁入第 4 章
-- ============================================================

UPDATE lesson SET
  chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id
                WHERE co.slug = 'python-basics' AND ch.title = '函数与进阶语法'),
  sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND slug = 'py-functions';

-- 「数据结构与函数」已经空了，删掉
DELETE FROM chapter
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND title = '数据结构与函数'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.chapter_id = chapter.id);

-- ============================================================
-- 三、新增 6 节课时记录
-- ============================================================

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-scope-closure', '命名空间、作用域与闭包', 2,
       'https://docs.python.org/3/tutorial/classes.html#python-scopes-and-namespaces',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与进阶语法'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-scope-closure');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-decorators', '装饰器：把函数包一层', 3,
       'https://docs.python.org/3/glossary.html#term-decorator',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与进阶语法'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-decorators');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-with-context', 'with 与上下文管理器', 4,
       'https://docs.python.org/3/reference/compound_stmts.html#the-with-statement',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '函数与进阶语法'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-with-context');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-oop', '类、继承与数据类', 1,
       'https://docs.python.org/3/tutorial/classes.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '面向对象与类型'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-oop');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-type-hints', '类型注解与静态检查', 2,
       'https://docs.python.org/3/library/typing.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '面向对象与类型'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-type-hints');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-modules-packages', '模块、包与 __name__', 3,
       'https://docs.python.org/3/tutorial/modules.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '面向对象与类型'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-modules-packages');

-- ============================================================
-- 四、6 节新内容
-- ============================================================

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('py-scope-closure', 'py-decorators', 'py-with-context',
         'py-oop', 'py-type-hints', 'py-modules-packages')
);

-- ---------- 4-2 命名空间、作用域与闭包 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Python 查找一个变量名时，按 LEGB 四级顺序找：Local（当前函数）→ Enclosing（外层函数）→ Global（模块）→ Builtins（内置）。找不到就抛 NameError。理解这个顺序，才能解释为什么函数里给变量赋值不影响外面、为什么要在嵌套函数里改外层变量必须写 nonlocal、为什么闭包"记住"的其实是变量而不是值。'
FROM lesson WHERE slug = 'py-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '四级作用域各打印一次',
'x = "global"

def outer():
    x = "enclosing"

    def inner():
        x = "local"
        print("inner:", x)

    inner()
    print("outer:", x)

outer()
print("模块级:", x)

# 想在函数里改全局变量，必须声明 global
count = 0

def bump():
    global count
    count += 1

bump()
bump()
print("count =", count)'
FROM lesson WHERE slug = 'py-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'inner 里赋值 x 时，Python 会在编译期判定 x 是本地变量，所以它读不到 outer 的 x，更读不到模块级的 x —— 三处同名的 x 是三个互不相干的变量。如果 inner 里不赋值只读取，它会按 LEGB 找到 outer 的 x。global count 的作用是告诉解释器「这个名字指的是模块级那个」，没有它 count += 1 会在本地找 count，找不到就 UnboundLocalError。嵌套函数里改外层函数的变量则用 nonlocal，它只往上找最近的封闭作用域，不会跳到全局。'
FROM lesson WHERE slug = 'py-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '作用域关键字速查',
'| 关键字 | 作用 | 典型场景 | 不加会怎样 |
| --- | --- | --- | --- |
| global | 声明使用模块级变量 | 计数器、单例、配置 | UnboundLocalError |
| nonlocal | 声明使用外层函数变量 | 闭包里的累加器 | UnboundLocalError |
| 无声明读取 | 按 LEGB 查找 | 读常量、读配置 | 正常 |
| 无声明赋值 | 创建本地变量 | 函数内部临时值 | 外层同名变量不受影响 |
| locals() | 当前局部命名空间 | 调试 | 只读快照，改它无效 |
| globals() | 模块级命名空间 | 调试、动态注册 | 同上 |
| dir() | 对象的属性列表 | 探索未知对象 | 无 |'
FROM lesson WHERE slug = 'py-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '闭包与延迟绑定',
'def counter():
    n = 0

    def inc():
        nonlocal n
        n += 1
        return n

    return inc

c = counter()
print(c(), c(), c())            # 1 2 3
c2 = counter()
print(c2())                     # 1：每次调用 counter 都是新的 n

# 延迟绑定：lambda 捕获的是变量本身，不是当时的值
funcs = [lambda: i for i in range(3)]
print([f() for f in funcs])     # [2, 2, 2]

# 用默认参数在定义时就绑定当前值
funcs = [lambda i=i: i for i in range(3)]
print([f() for f in funcs])     # [0, 1, 2]

# 用 functools.partial 达到同样效果
from functools import partial
funcs = [partial(lambda i: i, i) for i in range(3)]
print([f() for f in funcs])'
FROM lesson WHERE slug = 'py-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '作用域上的五个坑',
'① 在函数里给全局变量赋值却忘了 global：报 UnboundLocalError，错误信息看起来像"变量没定义"，其实是作用域判定问题。② 以为闭包捕获的是值：循环里创建的 lambda 全部共享同一个变量，退出循环时都是最后一个值。③ 用可变对象做闭包状态：多个闭包共享同一个列表，互相污染，需要独立状态就每次新建。④ 在类里直接改类属性：instance.attr += 1 会创建实例属性而不是改类属性，想改类属性要用 type(self) 或类名。⑤ 用 globals() 动态塞变量：可读性差、静态检查失效，正确做法是用字典存配置。'
FROM lesson WHERE slug = 'py-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 写一个只读的外层变量在 inner 里打印，再改成赋值，观察报错差异并解释。② 用闭包实现一个计数器，要求两个计数器互不影响，并说明 nonlocal 在其中起的作用。③ 用列表推导式造三个 lambda，分别用「直接捕获」和「默认参数绑定」两种写法，打印结果验证延迟绑定。④ 把一段依赖全局变量的函数改写成显式传参，说明为什么后者更容易测试。'
FROM lesson WHERE slug = 'py-scope-closure';

-- ---------- 4-3 装饰器 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'装饰器就是「接收一个函数、返回一个新函数」的函数。@decorator 只是把 f = decorator(f) 换个写法。它存在的意义是把「计时、重试、鉴权、缓存、日志」这类与业务无关的横切逻辑从函数体里抽出来，让业务函数只留业务。理解装饰器的关键是把两层结构看清楚：外层接收被装饰的函数，内层是真正被调用的那个 wrapper。'
FROM lesson WHERE slug = 'py-decorators';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '一个计时装饰器',
'import functools
import time

def timed(func):
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        start = time.perf_counter()
        try:
            return func(*args, **kwargs)
        finally:
            cost = (time.perf_counter() - start) * 1000
            print(f"{func.__name__} 耗时 {cost:.2f} ms")

    return wrapper

@timed
def slow_add(a, b):
    time.sleep(0.05)
    return a + b

print(slow_add(1, 2))
print(slow_add.__name__)
print(timed(slow_add.__wrapped__)(3, 4))'
FROM lesson WHERE slug = 'py-decorators';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'*args, **kwargs 让 wrapper 能转发任意参数，不加就只能装饰无参函数。try/finally 保证即使被装饰的函数抛异常，耗时也会被记录。functools.wraps 是最容易被省略却最不该省的一行：它把原函数的 __name__、__doc__、__module__ 复制到 wrapper 上，否则所有被装饰的函数名字都叫 wrapper，日志、文档、调试器全部失真。__wrapped__ 是 wraps 顺带留下的属性，指向原始函数，需要绕过装饰器直接调用时用它。'
FROM lesson WHERE slug = 'py-decorators';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '装饰器写法速查',
'| 需求 | 写法 | 结构层数 |
| --- | --- | --- |
| 简单包装 | def deco(f): ... return wrapper | 2 层 |
| 带参数 | def deco(n): def _d(f): ... return _d | 3 层 |
| 类装饰器 | class Deco: def __call__(self, f) | 1 个类 |
| 保留元信息 | @functools.wraps(func) | 必加 |
| 缓存结果 | @functools.lru_cache(maxsize=None) | 内置 |
| 注册表 | 装饰器把函数塞进 dict | 常用插件机制 |
| 常用内置 | @staticmethod / @classmethod / @property | 类内 |
| 叠加顺序 | 就近的先包装（下面的先执行） | 由内向外 |'
FROM lesson WHERE slug = 'py-decorators';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '带参数的装饰器：重试',
'import functools
import time

def retry(times=3, delay=0.1):
    def deco(func):
        @functools.wraps(func)
        def wrapper(*args, **kwargs):
            last = None
            for i in range(1, times + 1):
                try:
                    return func(*args, **kwargs)
                except (ValueError, TimeoutError) as exc:
                    last = exc
                    print(f"第 {i} 次失败：{exc}")
                    if i < times:
                        time.sleep(delay * i)
            raise last

        return wrapper

    return deco

@retry(times=3, delay=0.01)
def fetch(flag):
    if flag:
        raise ValueError("模拟接口失败")
    return "ok"

print(fetch(False))
try:
    fetch(True)
except ValueError as exc:
    print("最终失败：", exc)'
FROM lesson WHERE slug = 'py-decorators';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '装饰器上的五个坑',
'① 忘了 functools.wraps：函数名、文档字符串全丢，pytest 和日志里看不出是哪个函数。② 忘了返回 wrapper：被装饰的函数直接变成 None，调用时报 NoneType is not callable。③ 不带参数的装饰器加了括号：@deco() 会先执行 deco() 拿到返回值再当装饰器用，除非 deco 本身返回装饰器。④ 在装饰器里吞掉异常：except 之后不抛也不记录，业务失败被伪装成成功。⑤ 叠加多个装饰器时搞错顺序：@a 在上 @b 在下，等价于 a(b(f))，b 先包装，执行时 a 的 wrapper 在外层先跑。'
FROM lesson WHERE slug = 'py-decorators';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 写一个 @count_calls 装饰器，统计每个函数被调用的次数并存在一个模块级字典里。② 把计时装饰器改成带参数（unit="ms" 或 "s"）的写法，体会三层结构。③ 故意去掉 functools.wraps，用 print(func.__name__) 观察变化。④ 给一个会随机失败的函数套上重试装饰器，要求只重试指定异常且最多三次。'
FROM lesson WHERE slug = 'py-decorators';

-- ---------- 4-4 with 与上下文管理器 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'with 解决的是「进入时获取资源、离开时无论如何都要释放」这个模式。文件要关闭、数据库连接要归还、锁要释放、事务要提交或回滚 —— 手写 try/finally 能做到，但一旦嵌套多层就很容易漏。with 把「释放」交给对象的 __exit__，哪怕块内抛异常也一定执行。'
FROM lesson WHERE slug = 'py-with-context';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '文件与自定义上下文管理器',
'from pathlib import Path

Path("data").mkdir(exist_ok=True)
with open("data/demo.txt", "w", encoding="utf-8") as f:
    f.write("hello")

with open("data/demo.txt", encoding="utf-8") as f:
    print(f.read())

import time

class Timer:
    def __enter__(self):
        self.start = time.perf_counter()
        return self

    def __exit__(self, exc_type, exc, tb):
        self.cost = (time.perf_counter() - self.start) * 1000
        print(f"耗时 {self.cost:.1f} ms，异常类型={exc_type.__name__ if exc_type else None}")
        return False

with Timer():
    sum(range(1_000_000))

with Timer():
    raise ValueError("故意抛错")'
FROM lesson WHERE slug = 'py-with-context';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'__enter__ 的返回值会绑定到 as 后面的变量，所以 print(f.read()) 能直接用。__exit__ 接收三个参数：异常类型、异常对象、traceback，没有异常时三者都是 None。它的返回值决定要不要吞掉异常：返回 False 或 None，异常继续向外抛；返回 True，异常被静默忽略 —— 这是很多「用 with 包住却看不到报错」的根源。上面第二段故意抛 ValueError，会因为返回 False 而正常抛出，同时耗时照常打印。文件对象、锁、数据库连接、临时目录、线程池，全都是这个协议。'
FROM lesson WHERE slug = 'py-with-context';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '上下文管理器速查',
'| 用法 | 写法 | 说明 |
| --- | --- | --- |
| 文件 | with open(p) as f | 自动关闭 |
| 多个资源 | with open(a) as f, open(b) as g | 从左到右进入，反向退出 |
| 加锁 | with lock: | threading.Lock 支持 with |
| 自定义类 | 实现 __enter__ / __exit__ | __exit__ 返回 False 保留异常 |
| 生成器写法 | @contextlib.contextmanager + yield | 代码更短 |
| 忽略指定异常 | contextlib.suppress(E) | 比 try/except/pass 清晰 |
| 动态嵌套 | contextlib.ExitStack | 数量不定时用 |
| 重定向输出 | contextlib.redirect_stdout | 测试时捕获打印 |'
FROM lesson WHERE slug = 'py-with-context';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'contextlib 三种常用写法',
'from contextlib import contextmanager, suppress, ExitStack

@contextmanager
def tag(name):
    print(f"<{name}>")
    try:
        yield
    finally:
        print(f"</{name}>")

with tag("p"):
    print("内容")

with suppress(FileNotFoundError):
    open("不存在.txt")

# 数量不定时用 ExitStack 动态叠加
with ExitStack() as stack:
    files = [stack.enter_context(open(f"data/f{i}.txt", "w", encoding="utf-8"))
             for i in range(3)]
    files[0].write("a")
print("三个文件都已关闭")'
FROM lesson WHERE slug = 'py-with-context';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, 'with 用法上的五个坑',
'① 以为 with 会吞异常：默认不会，只有 __exit__ 返回 True 才吞，多数 bug 都出在误以为报错被吃掉了。② 在 __exit__ 里再抛异常：会替换掉原本的异常，排查时看到的是第二个错误，掩盖了真正原因。③ @contextmanager 忘了 try/finally：yield 之后的清理代码在块内抛异常时不执行。④ 一个 with 里写太多逻辑：块越大，资源占用时间越长，锁和连接都应该尽快释放。⑤ 用 with 包住异步上下文：async with 才是异步管理器，用错会直接 TypeError。'
FROM lesson WHERE slug = 'py-with-context';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 写一个上下文管理器，进入时创建临时目录、退出时删除，并在块内故意抛异常验证目录仍被清理。② 用 @contextmanager 实现上面的功能，比较两种写法的行数。③ 把一段用 try/finally 关闭连接的代码改成 with 写法。④ 实现一个 __exit__ 返回 True 的类，观察块内异常被吞掉的效果，并说明为什么生产代码很少这么写。'
FROM lesson WHERE slug = 'py-with-context';

-- ---------- 5-1 类、继承与数据类 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Python 的类不强制封装，一切靠约定：单下划线表示内部使用，双下划线触发名称改写。真正需要掌握的是三件事：__init__ 建立状态、property 控制读写、dataclass 消除样板代码。继承用得比想象中少 —— 大多数场景用组合（把一个对象作为属性）比继承更清晰，只有确实存在「是一种」关系时才继承。'
FROM lesson WHERE slug = 'py-oop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '一个带校验的类与一个数据类',
'class Account:
    def __init__(self, owner: str, balance: float = 0.0):
        self.owner = owner
        self._balance = balance

    @property
    def balance(self) -> float:
        return self._balance

    def deposit(self, amount: float) -> None:
        if amount <= 0:
            raise ValueError("金额必须为正")
        self._balance += amount

    def __repr__(self) -> str:
        return f"Account({self.owner!r}, {self._balance})"

a = Account("林一", 100)
a.deposit(50)
print(a, a.balance)
try:
    a.balance = 0
except AttributeError as exc:
    print("只读属性：", exc)

from dataclasses import dataclass, field

@dataclass
class Order:
    id: int
    city: str = "未知"
    items: list = field(default_factory=list)

    def total(self) -> float:
        return sum(i["price"] * i["qty"] for i in self.items)

o = Order(1, "杭州", [{"price": 10.0, "qty": 2}])
print(o, o.total())'
FROM lesson WHERE slug = 'py-oop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'property 把方法伪装成属性：读 a.balance 走 getter，写 a.balance 因为没有定义 setter 而抛 AttributeError，这就是「只读属性」的实现方式，比写 get_balance() 更自然。dataclass 自动生成 __init__、__repr__、__eq__，把六七行样板压成几个字段声明。field(default_factory=list) 是关键细节：直接写 items: list = [] 会让所有实例共享同一个列表 —— 这是 Python 最经典的坑之一，default_factory 保证每个实例拿到新列表。'
FROM lesson WHERE slug = 'py-oop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '面向对象要点速查',
'| 语法 | 作用 | 备注 |
| --- | --- | --- |
| __init__ | 初始化实例 | 不是构造函数，实例已创建 |
| self | 实例本身 | 只是约定名，但别改 |
| _name | 内部使用 | 仅约定，不阻止访问 |
| __name | 触发名称改写 | 变成 _ClassName__name |
| @property | 方法变属性 | 可配 setter / deleter |
| @staticmethod | 无 self 的方法 | 本质是命名空间里的函数 |
| @classmethod | 收 cls 的方法 | 常用作替代构造器 |
| __repr__ | 开发者看的表示 | 调试必备 |
| __eq__ | 自定义相等 | 记得同时处理 __hash__ |
| @dataclass | 自动生成样板 | 可加 frozen=True |
| field(default_factory=...) | 可变默认值 | 避免实例共享 |
| super() | 调用父类实现 | 多继承按 MRO 找 |'
FROM lesson WHERE slug = 'py-oop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '继承、类方法与排序',
'from dataclasses import dataclass, field

class Account:
    def __init__(self, owner: str, balance: float = 0.0):
        self.owner = owner
        self._balance = balance

    @property
    def balance(self) -> float:
        return self._balance

    def deposit(self, amount: float) -> None:
        self._balance += amount

    def __repr__(self) -> str:
        return f"Account({self.owner!r}, {self._balance})"

class SavingsAccount(Account):
    def __init__(self, owner: str, balance: float = 0.0, rate: float = 0.02):
        super().__init__(owner, balance)
        self.rate = rate

    def add_interest(self) -> None:
        self.deposit(round(self.balance * self.rate, 2))

    @classmethod
    def from_text(cls, text: str) -> "SavingsAccount":
        owner, balance = text.split(",")
        return cls(owner, float(balance))

s = SavingsAccount.from_text("周舟,1000")
s.add_interest()
print(s, s.rate)

@dataclass(order=True)
class Score:
    point: int
    name: str = field(compare=False)

print(sorted([Score(90, "a"), Score(85, "b"), Score(95, "c")]))'
FROM lesson WHERE slug = 'py-oop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '面向对象上的五个坑',
'① 用可变对象做类属性或默认参数：所有实例共享同一份，数据互相污染，用 field(default_factory=...)。② 把 self 写成别的名字：能跑但极不友好，团队约定就是 self。③ 用继承表达「有一个」：打印机 is-a 设备还好，订单 has-a 用户就该用组合。④ 只重写 __eq__ 不重写 __hash__：对象变得不可哈希，放进 set 直接 TypeError。⑤ 在 __init__ 里做重活（连数据库、读大文件）：构造对象应该是廉价的，重活交给显式的 setup 方法。'
FROM lesson WHERE slug = 'py-oop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 给 Account 加一个只读属性 is_overdrawn，余额小于 0 时为 True。② 用 dataclass 定义一条学生记录（学号、姓名、成绩列表），实现平均分方法，并验证两个实例的列表互不影响。③ 用 classmethod 实现一个从字符串解析出实例的替代构造器。④ 把一段「用继承扩展功能」的代码改成组合，比较两者的改动成本。'
FROM lesson WHERE slug = 'py-oop';

-- ---------- 5-2 类型注解与静态检查 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'类型注解不改变运行行为 —— Python 不会因为你写了 int 就拒绝传入 str。它的价值在于让静态检查工具（mypy、pyright）和编辑器在运行前发现「参数传错、属性不存在、None 没判断」这类问题，同时把函数契约写在签名上。代价是少量书写成本，收益是重构时敢改代码。'
FROM lesson WHERE slug = 'py-type-hints';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '给函数加上注解',
'from typing import Optional
from collections.abc import Iterable, Sequence

def total(prices: Iterable[float], discount: float = 0.0) -> float:
    return sum(prices) * (1 - discount)

def find_by_name(name: str, items: Sequence[dict]) -> Optional[dict]:
    return next((i for i in items if i.get("name") == name), None)

def group_by_city(rows: list[dict]) -> dict[str, list[dict]]:
    result: dict[str, list[dict]] = {}
    for row in rows:
        result.setdefault(row["city"], []).append(row)
    return result

print(total([10.0, 20.0], 0.1))
print(find_by_name("a", [{"name": "a"}]))
print(group_by_city([{"city": "杭州"}, {"city": "上海"}, {"city": "杭州"}]))'
FROM lesson WHERE slug = 'py-type-hints';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'Iterable 表示「只要能 for 就行」，Sequence 额外要求可索引、可 len，选哪个取决于函数体用到了什么 —— 只 for 就写 Iterable，能接受更加宽松的输入。Optional[dict] 等价于 dict 或 None，调用方必须先判断 None 才能取键，这正是 mypy 会替你检查的地方。dict[str, list[dict]] 这种内置泛型写法从 3.9 起才支持，之前的版本要写 typing.Dict。注意注解只写不校验：total("abc") 依然会跑，只是会在 sum 里报错，真正拦截要靠 mypy 或运行时校验库。'
FROM lesson WHERE slug = 'py-type-hints';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常用注解速查',
'| 需求 | 写法 | 说明 |
| --- | --- | --- |
| 基本类型 | int / str / float / bool | 直接写 |
| 任意类型 | Any | 放弃检查，尽量少用 |
| 可以为空 | Optional[int] 或 int 竖线 None | 调用方需判空 |
| 多种类型 | Union[int, str] | 3.10 起可写 int 竖线 str |
| 列表 / 字典 | list[int] / dict[str, int] | 3.9 起内置泛型 |
| 固定长度元组 | tuple[int, str] | 长度与类型都固定 |
| 任意长度元组 | tuple[int, ...] | 省略号表示重复 |
| 可调用 | Callable[[int, int], int] | 参数与返回值 |
| 字面量集合 | Literal["csv", "json"] | 限定取值 |
| 字典结构 | TypedDict | 明确每个键的类型 |
| 结构化协议 | Protocol | 鸭子类型的静态版本 |
| 只读序列 | Sequence[int] | Iterable 更宽松 |'
FROM lesson WHERE slug = 'py-type-hints';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'TypedDict、Protocol 与运行检查',
'from typing import TypedDict, Protocol

class OrderRow(TypedDict):
    id: int
    amount: float
    city: str

class Repo(Protocol):
    def get(self, oid: int) -> OrderRow:
        ...

def summarize(repo: Repo, oid: int) -> str:
    row = repo.get(oid)
    return f"订单 {row[''id'']} 金额 {row[''amount'']:.2f}"

class MemoryRepo:
    def __init__(self) -> None:
        self.data = {1: OrderRow(id=1, amount=99.5, city="杭州")}

    def get(self, oid: int) -> OrderRow:
        return self.data[oid]

print(summarize(MemoryRepo(), 1))

# 需要运行时校验时用 pydantic 之类的库，注解本身不校验
def add(a: int, b: int) -> int:
    return a + b

print(add("1", "2"))'
FROM lesson WHERE slug = 'py-type-hints';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '类型注解上的五个坑',
'① 以为注解会做运行时校验：add("1", "2") 返回 "12"，注解完全不拦，要拦得用 pydantic 或显式 assert。② Optional 忘了判空就取属性：mypy 会报错，运行时是 AttributeError。③ 用 list 当默认参数同时写注解：注解解决不了共享可变默认值的问题。④ 到处写 Any 图省事：等于关掉检查，最终收益归零。⑤ 注解和实现不同步：改了实现忘了改注解，比不写注解更危险，把 mypy 放进 CI 才能保证一致。'
FROM lesson WHERE slug = 'py-type-hints';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 给一个已有函数补全参数和返回值注解，然后故意传错类型，用 mypy 验证能被发现。② 用 TypedDict 描述一个接口返回的 JSON 结构，再用类型检查验证字段名写错时会报错。③ 用 Protocol 定义一个「有 get 方法」的协议，写两个不同实现分别传进去，确认都能通过检查。④ 解释为什么 add("1", "2") 不报错，以及工程上该怎么兜住这类问题。'
FROM lesson WHERE slug = 'py-type-hints';

-- ---------- 5-3 模块、包与 __name__ ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'模块就是一个 .py 文件，包就是带 __init__.py 的目录（3.3 起命名空间包可以没有，但工程上仍建议保留）。import 做的事是「找到文件 → 执行一遍 → 把结果放进 sys.modules 缓存」，所以同一个模块只会被执行一次。理解这一点，才能解释为什么循环导入会炸、为什么模块级代码不该做重活、为什么 if __name__ == "__main__" 是必须的。'
FROM lesson WHERE slug = 'py-modules-packages';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '一个典型的包结构',
'project/
  app/
    __init__.py          包的标记，可放公共导出
    service.py
    utils/
      __init__.py
      text.py
  main.py
  tests/
    test_text.py

# 运行入口
python3 main.py
# 以模块方式运行包内模块（推荐，相对导入才有效）
python3 -m app.service'
FROM lesson WHERE slug = 'py-modules-packages';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'__init__.py 在包被导入时执行一次，常用来做「对外只暴露几个名字」的门面：在里面写 from .service import build_slug，外部就能 from app import build_slug。用 python3 -m app.service 而不是 python3 app/service.py 的原因很关键：前者把项目根放进 sys.path，包内可以用相对导入；后者把 app/ 目录放进 sys.path，相对导入会报 attempt of relative import with no known parent package。这就是「本地能跑、模块化之后全崩」的常见原因。'
FROM lesson WHERE slug = 'py-modules-packages';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '导入形式速查',
'| 写法 | 含义 | 使用场景 |
| --- | --- | --- |
| import json | 导入模块，用 json.dumps | 最清晰，推荐 |
| from json import dumps | 只导入一个名字 | 名字短、用得频繁 |
| from .text import slugify | 包内相对导入 | 同一包内部引用 |
| from ..utils import text | 上一级相对导入 | 子包引用兄弟包 |
| import numpy as np | 起别名 | 长名字的通用约定 |
| from x import * | 导入全部 | 不推荐，污染命名空间 |
| __all__ = ["a"] | 控制 import * 的内容 | 定义公共 API |
| python3 -m pkg.mod | 以模块方式运行 | 包内脚本的标准跑法 |
| sys.path.append(p) | 临时加搜索路径 | 应急，不要写进产品代码 |'
FROM lesson WHERE slug = 'py-modules-packages';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '__name__ 与模块自测',
'# app/utils/text.py
def slugify(s: str) -> str:
    return "-".join(s.lower().split())

# 只有在直接运行本文件时才执行的代码
def _demo() -> None:
    print(slugify("Hello World"))

if __name__ == "__main__":
    _demo()

# 模块被导入时 __name__ 是模块名，直接运行时是 "__main__"
print("当前模块名：", __name__)

import sys
print("已加载模块数：", len(sys.modules))

# 同一个模块重复 import 不会重复执行
import json
import json
print("json 只执行了一次")'
FROM lesson WHERE slug = 'py-modules-packages';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '模块化上的五个坑',
'① 循环导入：a 导入 b、b 又导入 a，报 partially initialized module，把公共部分抽到第三个模块即可。② 模块级写重活：导入时就连数据库、读大文件，测试和 CLI 都会莫名变慢，应放进函数或 main 里。③ 缺少 if __name__ == "__main__"：模块被导入时自测代码也执行，产生重复输出或副作用。④ 文件名和标准库同名：json.py、random.py 会遮蔽标准库，产生极难排查的 AttributeError。⑤ 用相对导入却用脚本方式运行：报 no known parent package，改用 python3 -m。'
FROM lesson WHERE slug = 'py-modules-packages';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 建一个含两个子包的目录，用相对导入在子包之间互相引用，用 python3 -m 跑通。② 在 __init__.py 里做门面导出，让外部可以 from pkg import 具体函数。③ 故意制造一次循环导入，观察报错信息，再拆分出一个公共模块解决。④ 写一个模块，导入时不打印任何东西，直接运行时打印一段自测输出，用两种方式各运行一次验证。'
FROM lesson WHERE slug = 'py-modules-packages';

-- ============================================================
-- 五、课程简介同步
-- ============================================================

UPDATE course
SET summary = '按菜鸟 Python3 目录顺序组织：环境搭建、语法与容器、函数进阶、面向对象与类型、文件与系统、异常与测试、并发与生态',
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'python-basics';
