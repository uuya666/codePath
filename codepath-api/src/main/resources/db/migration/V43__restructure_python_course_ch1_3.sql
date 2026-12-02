-- 「Python 编程入门」课程结构重组（第 1 批：第 1~3 章）。
-- 依据菜鸟 Python3 教程的目录顺序重排章节，把 80 个条目归并为 8 章 26 节：
--   1 起步与开发环境（2）  2 语法与数据类型（4）  3 容器与推导式（3）
--   4 函数与进阶语法（4）  5 面向对象与类型（3）  6 文件、IO 与系统（4）
--   7 异常、日志与测试（3）  8 并发与生态（3）
-- 本脚本只处理第 1~3 章：新建这 3 个章节、把原有课时重新归位、补齐 6 节新课时。
-- 原有章节「数据结构与函数」「工程习惯」暂时保留（仍承载尚未重排的课时），
-- 待后续批次把课时迁走后由对应迁移删除，避免出现空章节。
-- 说明：脚本整体可重复执行（章节/课时按标题与 slug 判重，内容块先按 slug 清空）。

-- ============================================================
-- 一、新建第 1~3 章的章节记录
-- ============================================================

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '起步与开发环境', 1 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '起步与开发环境');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '语法与数据类型', 2 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '语法与数据类型');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '容器与推导式', 3 FROM course co
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '容器与推导式');

-- ============================================================
-- 二、把原有课时迁到新章节并重排顺序
-- ============================================================

UPDATE lesson SET
  chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id
                WHERE co.slug = 'python-basics' AND ch.title = '语法与数据类型'),
  sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND slug = 'py-syntax-types';

UPDATE lesson SET
  chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id
                WHERE co.slug = 'python-basics' AND ch.title = '语法与数据类型'),
  sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND slug = 'py-control-flow';

UPDATE lesson SET
  chapter_id = (SELECT ch.id FROM chapter ch JOIN course co ON ch.course_id = co.id
                WHERE co.slug = 'python-basics' AND ch.title = '容器与推导式'),
  sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND slug = 'py-collections';

-- ============================================================
-- 三、清理与暂存：空的旧章节删除，仍有课时的旧章节排到末尾
-- ============================================================

-- 「语言基础」的两个课时已经迁走，可以删掉
DELETE FROM chapter
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND title = '语言基础'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.chapter_id = chapter.id);

-- 「数据结构与函数」「工程习惯」仍承载尚未重排的课时，先把排序压到末尾，
-- 等后续批次把课时迁走后由对应迁移删除
UPDATE chapter SET sort_order = 90
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND title = '数据结构与函数';

UPDATE chapter SET sort_order = 91
WHERE course_id = (SELECT id FROM course WHERE slug = 'python-basics')
  AND title = '工程习惯';

-- ============================================================
-- 四、新增 6 节课时记录
-- ============================================================

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-intro-setup', 'Python3 简介、环境搭建与第一个程序', 1,
       'https://docs.python.org/3/using/index.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '起步与开发环境'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-intro-setup');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-ide-tools', 'PyCharm 与 VS Code 配置', 2,
       'https://code.visualstudio.com/docs/python/python-tutorial',
       '演示内容·原创整理·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '起步与开发环境'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-ide-tools');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-operators-numbers', '运算符、数字与类型转换', 2,
       'https://docs.python.org/3/tutorial/introduction.html#numbers',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '语法与数据类型'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-operators-numbers');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-strings', '字符串、格式化与输入输出', 3,
       'https://docs.python.org/3/tutorial/introduction.html#strings',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '语法与数据类型'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-strings');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-data-structures', '数据结构选型、切片与解包', 2,
       'https://docs.python.org/3/tutorial/datastructures.html',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '容器与推导式'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-data-structures');

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'py-comprehension', '迭代器、生成器与推导式进阶', 3,
       'https://docs.python.org/3/tutorial/classes.html#iterators',
       '演示内容·基于官方文档概念摘要·仅供训练', '0.2.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '容器与推导式'
WHERE co.slug = 'python-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'py-comprehension');

-- ============================================================
-- 五、6 节新内容（每节 7 块：概念 → 示例 → 解释 → 速查表 → 进阶 → 常见错误 → 练习）
-- ============================================================

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('py-intro-setup', 'py-ide-tools', 'py-operators-numbers',
         'py-strings', 'py-data-structures', 'py-comprehension')
);

-- ---------- 1-1 Python3 简介、环境搭建与第一个程序 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Python 是一门解释执行、动态类型、自带庞大标准库的语言。它不需要编译成二进制，代码由解释器逐行读入执行，所以改一行就能立刻看到结果。Python 3 与 2 在字符串、整除、print 语义上都不兼容，2 已于 2020 年停止维护，新项目一律用 3.x。这一课从装好解释器开始，跑到第一个能接收输入的脚本。'
FROM lesson WHERE slug = 'py-intro-setup';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '装好并验证解释器',
'# 确认版本（Windows 上安装时勾选 Add Python to PATH，否则命令不存在）
python3 --version

# 看解释器位置和详细版本信息
which python3
python3 -c "import sys; print(sys.version)"

# -c 直接执行一段代码，适合验证环境
python3 -c "print(''Hello, Python'')"

# 进入交互式解释器（REPL），输入 exit() 或按 Ctrl-D 退出
python3'
FROM lesson WHERE slug = 'py-intro-setup';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'三条命令回答了三个不同的问题：--version 确认版本对不对；which 确认你敲的 python3 到底是哪一个（机器上常常装了多个版本，包括 conda、pyenv 里的）；-c 确认解释器能正常执行代码。Windows 上通常只有 python 命令而没有 python3，这是命名差异不是版本问题。REPL 适合试一句语法，不适合写逻辑 —— 一旦你要写超过五行，就应该建文件。判断装没装好的标准只有一个：python3 -c "print(1)" 能输出 1。'
FROM lesson WHERE slug = 'py-intro-setup';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '环境与运行方式速查',
'| 需求 | 命令 / 做法 | 说明 |
| --- | --- | --- |
| 查看版本 | python3 --version | Windows 用 python --version |
| 查看解释器路径 | which python3 / where python | 排查多版本冲突 |
| 执行一段代码 | python3 -c "print(1)" | 适合验证环境 |
| 执行文件 | python3 hello.py | 最常见的用法 |
| 交互式 | python3 然后敲代码 | 退出用 exit() |
| 以模块方式运行 | python3 -m pytest | 用当前解释器找模块 |
| 查看已装包 | python3 -m pip list | 不要直接敲 pip |
| 查看帮助 | python3 -h | 其余参数同理 |'
FROM lesson WHERE slug = 'py-intro-setup';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '第一个能接收输入的脚本',
'import sys

def main() -> None:
    name = input("你的名字：").strip() or "同学"
    print(f"你好，{name}！")
    print("当前解释器版本：", sys.version.split()[0])

if __name__ == "__main__":
    main()'
FROM lesson WHERE slug = 'py-intro-setup';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '新手在环境上最容易卡住的五件事',
'① 命令不存在：Windows 安装时没勾选 Add Python to PATH，重装或手动加环境变量；macOS 自带的是 python3，别敲 python。② 装了两个版本，pip 装到了另一个解释器里：一律用 python3 -m pip install 而不是 pip install，可避免装错位置。③ 文件名取成 random.py 或 sys.py：会和标准库同名，import 时把自己导入进来，报莫名其妙的 AttributeError，永远不要用标准库模块名当文件名。④ 双击运行脚本窗口一闪而过：脚本跑完窗口就关了，用命令行运行或在结尾加 input() 暂停。⑤ 用中文路径和中文文件名：多数场景能用，但某些第三方库读取路径时会出编码问题，工程目录尽量用英文。'
FROM lesson WHERE slug = 'py-intro-setup';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 python3 --version 和 which python3 确认本机解释器，把版本记下来。② 把上面的脚本保存为 hello.py，分别用 python3 hello.py 和 python3 -m 的方式运行，比较两种方式的差异。③ 故意把文件命名为 random.py 并在里面 import random，观察报错信息，理解「不要与标准库同名」这条规矩。④ 用 python3 -c 一行算出 2 的 100 次方，体会 -c 参数的用途。'
FROM lesson WHERE slug = 'py-intro-setup';

-- ---------- 1-2 PyCharm 与 VS Code 配置 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'两个 IDE 的分工很清楚：PyCharm 开箱即用，调试器、重构、数据库工具、测试面板都是内置的，代价是启动慢、占内存；VS Code 启动快、插件生态广，但要自己挑插件、自己配解释器。选哪个不影响写出的代码，影响的是每天的工作手感。关键是两边都要做同一件事：把项目解释器指到项目自己的虚拟环境，而不是系统 Python。'
FROM lesson WHERE slug = 'py-ide-tools';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'json', 'VS Code 的项目级设置',
'{
  "python.defaultInterpreterPath": ".venv/bin/python",
  "python.analysis.typeCheckingMode": "basic",
  "python.analysis.autoImportCompletions": true,
  "editor.formatOnSave": true,
  "editor.rulers": [88],
  "files.trimTrailingWhitespace": true,
  "[python]": {
    "editor.defaultFormatter": "charliermarsh.ruff",
    "editor.codeActionsOnSave": {
      "source.organizeImports": "explicit"
    }
  }
}'
FROM lesson WHERE slug = 'py-ide-tools';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'这份设置放在项目根的 .vscode/settings.json 里，会随仓库一起提交，团队里其他人打开就有了同样的行为。python.defaultInterpreterPath 指向 .venv 内的解释器，这是最重要的一条：不设它，VS Code 会用系统 Python，装好的依赖全部报 ModuleNotFoundError。typeCheckingMode 设为 basic 能在不写类型注解时也做基础推断，比 off 有用得多。formatter 选 ruff 是因为它同时做格式化和 lint，比 black 加 flake8 少一套配置。organizeImports 设 explicit 表示保存时整理 import，避免出现一堆没用到的导入。Windows 上解释器路径是 .venv/Scripts/python.exe。'
FROM lesson WHERE slug = 'py-ide-tools';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '两个 IDE 的能力对照',
'| 能力 | PyCharm | VS Code | 说明 |
| --- | --- | --- | --- |
| 开箱可用度 | 高，装完即用 | 低，需装 Python 扩展 | 新手更容易在 VS Code 卡住 |
| 启动速度 | 慢，占用内存高 | 快，轻量 | 大项目 PyCharm 更吃资源 |
| 调试器 | 内置，功能完整 | 内置，够用 | 断点、条件断点都支持 |
| 重构 | 强，重命名/提取方法可靠 | 一般 | 大范围重构 PyCharm 更省心 |
| 测试面板 | 内置 pytest 支持 | 需配置，或命令行跑 | 都推荐命令行 pytest |
| 远程开发 | Professional 版支持 | Remote-SSH 免费 | 服务器上开发选 VS Code |
| 数据库工具 | 内置 | 需装插件 | 只看数据的话两者都够 |
| 价格 | 社区版免费 | 免费 | 社区版不支持远程与数据库 |'
FROM lesson WHERE slug = 'py-ide-tools';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '不被 IDE 绑定的命令行工作流',
'# 建虚拟环境（详见「虚拟环境与依赖管理」一课）
python3 -m venv .venv
source .venv/bin/activate

# 装工具链：格式化 + lint + 类型检查 + 测试
python3 -m pip install ruff mypy pytest

# 格式化与检查（IDE 里做的其实就是这几条）
ruff format .
ruff check --fix .
mypy src

# 跑测试
pytest -q

# 装了哪些包、什么版本
python3 -m pip freeze > requirements.txt'
FROM lesson WHERE slug = 'py-ide-tools';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, 'IDE 配置上的五个常见坑',
'① 没设项目解释器：终端里能跑、IDE 里一片红线，原因是 IDE 用的是另一个 Python，先指到 .venv。② 把 .vscode/ 和 .idea/ 全部提交：团队共享 settings.json 有价值，但个人断点、窗口布局不该提交，只提交最小的一份设置。③ 依赖 IDE 的自动补全去发现拼写错误：补全不报错不代表运行时正确，静态检查（mypy）和测试才是真的校验。④ 保存时同时开了多个格式化器：一次保存被格式化两遍，格式反复跳，只在 settings 里指定一个。⑤ 在 IDE 里跑脚本而不是命令行：IDE 的工作目录可能不是项目根，相对路径读文件会失败，遇到这种问题先用命令行验证。'
FROM lesson WHERE slug = 'py-ide-tools';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 在项目根新建 .vscode/settings.json，写入课上的配置，确认保存时自动格式化生效。② 故意把解释器切换到系统 Python，观察 import 已安装的包时如何报错，再切回来。③ 用命令行依次执行 ruff format、ruff check、mypy、pytest，把这四条整理成一个脚本或 Makefile 目标。④ 比较一次在 IDE 里打断点调试和一次在终端 python3 -m pdb 调试，说出各自的适用场景。'
FROM lesson WHERE slug = 'py-ide-tools';

-- ---------- 2-2 运算符、数字与类型转换 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Python 的运算符看起来和别的语言差不多，但有三处语义差别必须先记住：/ 永远返回浮点数（哪怕整除），// 是向下取整而不是向零截断，% 的结果符号跟随除数。数字类型有两种容易出错的地方：浮点数不能表示精确小数（0.1 加 0.2 不等于 0.3），bool 其实是 int 的子类。这一课把这些差别用可运行的代码摆出来。'
FROM lesson WHERE slug = 'py-operators-numbers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '算术、整除与浮点误差',
'a, b = 7, 2
print(a + b, a - b, a * b, a / b)      # 9 5 14 3.5，/ 永远返回浮点
print(a // b, a % b, a ** b)            # 3 1 49

print(-7 // 2, -7 % 2)                  # -4 1：向下取整，余数符号跟除数
print(int(-7 / 2))                      # -3：向零截断，和 // 不同

print(0.1 + 0.2)                        # 0.30000000000000004
print((0.1 + 0.2) == 0.3)               # False

from decimal import Decimal
print(Decimal("0.1") + Decimal("0.2"))  # 0.3，定点运算

print(round(2.5), round(3.5))           # 2 4：四舍六入五成双
print(round(2.675, 2))                  # 2.67，二进制表示导致'
FROM lesson WHERE slug = 'py-operators-numbers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'四行代码对应四个高频误解。① / 永远返回浮点：10 / 2 是 5.0 不是 5，需要整数就用 //。② // 是向下取整，-7 // 2 得到 -4 而不是 -3；如果业务要的是「向零截断」，得用 int() 包一层。③ 浮点数误差不是 Python 的 bug，而是 IEEE 754 双精度的固有特性，凡是金额一律用 Decimal 或整数以「分」为单位存储。④ round 不是「四舍五入」而是「四舍六入五成双」：2.5 和 3.5 都往偶数舍，这在统计上更公平，但在需要严格四舍五入的业务里必须用 Decimal 的 ROUND_HALF_UP。'
FROM lesson WHERE slug = 'py-operators-numbers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '运算符与类型转换速查',
'| 运算符 | 含义 | 示例 | 结果 |
| --- | --- | --- | --- |
| / | 真除法，返回浮点 | 7 / 2 | 3.5 |
| // | 向下取整 | 7 // 2 | 3 |
| % | 取模，符号跟除数 | -7 % 2 | 1 |
| ** | 幂 | 2 ** 10 | 1024 |
| & 竖线 ^ ~ | 按位与、或、异或、取反 | 6 & 3 | 2 |
| << >> | 左移、右移 | 6 << 1 | 12 |
| in / not in | 成员判断 | 2 in [1, 2] | True |
| is / is not | 身份判断 | [] is [] | False |
| 转换 | 作用 | 示例 | 注意 |
| int() | 转整数 | int("42") | 小数部分直接丢弃 |
| float() | 转浮点 | float("3.5") | 空串会 ValueError |
| str() | 转字符串 | str(3.5) | 不要用它拼数字运算 |
| bool() | 转布尔 | bool("") | 空容器、0、None 都为 False |'
FROM lesson WHERE slug = 'py-operators-numbers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '位运算、真值判断与链式比较',
'print(6 & 3, 6 | 3, 6 ^ 3, ~6)          # 2 7 5 -7
print(6 << 1, 6 >> 1)                    # 12 3

# 哪些值会被判定为 False
for v in [0, 0.0, "", [], {}, set(), None, False]:
    print(repr(v), bool(v))

# 链式比较等价于 a < b and b < c
print(1 < 2 < 3, 1 < 3 < 2)

# 条件表达式
level = "高" if 90 > 80 else "低"
print(level)

# 整数没有溢出，任意精度
print(2 ** 100)'
FROM lesson WHERE slug = 'py-operators-numbers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '数字与运算上的五个坑',
'① 用 == 比较浮点：0.1 + 0.2 == 0.3 是 False，改成 abs(a - b) < 1e-9 或直接用 Decimal。② 用 float 存金额：累加几千笔之后对不上账，用 Decimal 或整数分。③ 以为 // 和 int() 一样：负数时差 1，-7 // 2 是 -4，int(-3.5) 是 -3。④ 用 is 比较值：is 比较的是内存地址，两个相同的小整数可能为 True（因为缓存），大整数和字符串则不一定，值比较一律用 ==。⑤ 隐式转换猜错：int("3.5") 直接报 ValueError，要先 float 再 int，或者用 Decimal。'
FROM lesson WHERE slug = 'py-operators-numbers';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 打印 -7 // 2、-7 % 2、int(-7 / 2) 三个结果，解释为什么前两个和后一个不同。② 用 Decimal 计算 0.1 + 0.2，与浮点结果对比，并写出「金额为什么要用 Decimal」的一句话理由。③ 把一段「用 float 累加 1000 次 0.1」的代码跑一遍，打印结果和 100 的差值。④ 用链式比较改写一个 a < b and b < c 的判断，确认结果一致。'
FROM lesson WHERE slug = 'py-operators-numbers';

-- ---------- 2-3 字符串、格式化与输入输出 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'字符串是 Python 里最常用的类型，也是最容易写出低效代码的地方。三个基本事实决定了所有用法：字符串是不可变的（每次「修改」都产生新对象）、下标从 0 开始且支持负数、切片是左闭右开。格式化方面，f-string 是 3.6 之后唯一需要学的写法，另外两种（% 和 format）只在新老代码混用时才需要认得。'
FROM lesson WHERE slug = 'py-strings';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '最常用的一批方法',
's = "  Python 3.13  "
print(s.strip())                        # 去首尾空白
print(s.lower(), s.upper())             # 大小写
print(s.replace("3.13", "3.14"))        # 替换，返回新串
print(s.split())                        # 按空白切分
print("-".join(["a", "b", "c"]))        # 拼接

t = "abcdef"
print(t[0], t[-1])                      # a f
print(t[1:4], t[:3], t[3:], t[::2])     # bcd abc def ace
print(t[::-1])                          # fedcba

print("abc".startswith("ab"), "abc".endswith("c"))
print("a,b,,c".split(","), len("a,b,,c".split(",")))
print("Hello".find("l"), "Hello".count("l"))'
FROM lesson WHERE slug = 'py-strings';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'strip 只去首尾，不去中间；split() 不传参数时按任意空白切分并自动忽略连续空白，传了分隔符则保留空串 —— "a,b,,c".split(",") 会得到四个元素，中间那个是空字符串。切片 t[1:4] 取下标 1、2、3，不含 4；步长为负时方向反转，t[::-1] 是最常用的字符串反转写法。所有这些方法都返回新字符串而不是原地修改，因为字符串不可变：s.upper() 不改变 s，必须写 s = s.upper()。find 找不到返回 -1，index 找不到直接抛异常，两者选哪个取决于你希望「没找到」是正常分支还是错误。'
FROM lesson WHERE slug = 'py-strings';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '字符串方法与格式化速查',
'| 需求 | 写法 | 说明 |
| --- | --- | --- |
| 去空白 | s.strip() / lstrip / rstrip | 只处理两端 |
| 大小写 | s.lower() / s.upper() / s.title() | 返回新串 |
| 查找 | s.find(x) / s.index(x) | 找不到：-1 / 抛异常 |
| 替换 | s.replace(old, new, count) | 可限制次数 |
| 切分 | s.split(sep) / s.splitlines() | 不传 sep 按空白 |
| 拼接 | sep.join(iterable) | 元素必须都是 str |
| 判断 | s.isdigit() / isalpha() / isspace() | 空串恒为 False |
| 对齐 | s.center(10) / ljust / rjust / zfill | 补空格或 0 |
| f-string | f"{name} 有 {n} 个" | 3.6 起推荐 |
| 小数位 | f"{x:.2f}" | 四舍六入五成双 |
| 千分位 | f"{n:,}" | 1234567 变 1,234,567 |
| 百分比 | f"{p:.1%}" | 0.256 变 25.6% |
| 补零 | f"{n:05d}" | 42 变 00042 |'
FROM lesson WHERE slug = 'py-strings';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', 'f-string 格式化与编码',
'name, n, price, p = "abc", 3, 1234567.891, 0.256

print(f"{name} 有 {n} 个字符，大写 {name.upper()}")
print(f"{price:.2f} 元，千分位 {price:,.2f} 元")
print(f"占比 {p:.1%}，补零 {42:05d}，居中 {name:^9}")

# 编码：str 是字符，bytes 是字节，两者必须显式转换
text = "中文"
raw = text.encode("utf-8")
print(raw)                              # 打印时才显示为转义形式
print(len(text), len(raw))              # 2 个字符，6 个字节
print(bytes.fromhex("e4b8ad").decode("utf-8"))

# 输入一律是 str，数字要自己转
age = input("年龄：")
print(type(age).__name__, int(age) + 1)'
FROM lesson WHERE slug = 'py-strings';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '字符串处理上的五个坑',
'① 用 += 在循环里拼字符串：每次都新建对象，O(n²)，改用列表 append 再 join。② 用中文标点的引号或逗号：全角符号不是 Python 语法的一部分，报 SyntaxError 时先检查输入法。③ 忘记 input() 返回的是字符串："10" + 1 直接 TypeError，要 int() 转换并处理空串。④ 用 len() 数「字数」：中文一个字符算 1，但 bytes 长度是 3，做宽度限制时两者含义不同。⑤ 编码不一致导致乱码：读写文件一律显式 encoding="utf-8"，Windows 默认是 GBK。'
FROM lesson WHERE slug = 'py-strings';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把 " a,b,,c " 按逗号切分，统计有几个元素、其中几个是空串，再写出过滤空串的写法。② 用 f-string 输出一张三行的「商品名、单价、金额」对齐表，要求单价两位小数、金额带千分位。③ 把一个中文字符串分别用 utf-8 和 gbk 编码，比较字节长度，解释差异。④ 写一个函数，把用户输入的一行文本转成「首字母大写、其余小写」并去掉首尾空白。'
FROM lesson WHERE slug = 'py-strings';

-- ---------- 3-2 数据结构选型、切片与解包 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'选错容器是新手最常见的性能与正确性问题来源。判断标准只有三条：需不需要按位置访问、需不需要按 key 查、需不需要去重。list 保序可变适合序列；tuple 不可变、可哈希，适合当「一条记录」或字典的 key；dict 按 key 查是 O(1)；set 去重且判断成员是 O(1)，但不保序。这一课把选型的判断和配套的切片、解包手法放在一起。'
FROM lesson WHERE slug = 'py-data-structures';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '四种容器的取舍',
'from collections import namedtuple, Counter, defaultdict, deque

# tuple：不可变的定长记录，可作 dict 的 key
point = (3, 4)
print(point[0], point[-1])
d = {(0, 0): "原点", (3, 4): "点A"}
print(d[(3, 4)])

# namedtuple：带字段名的记录，比下标可读
Point = namedtuple("Point", "x y")
p = Point(3, 4)
print(p.x, p.y, p)

# set：去重与成员判断 O(1)
tags = {"python", "web", "python"}
print(tags, len(tags), "web" in tags)
print({1, 2, 3} & {2, 3, 4}, {1, 2} | {3})

# Counter / defaultdict / deque
print(Counter("abracadabra").most_common(2))
dd = defaultdict(list)
dd["a"].append(1)
print(dict(dd))'
FROM lesson WHERE slug = 'py-data-structures';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'关键差别在于「可变」和「可哈希」。tuple 一旦创建就不能改，所以它的哈希值固定，可以当字典的键；list 不可哈希，放进字典会直接报 TypeError。namedtuple 是 tuple 的子类，既有字段名又保持不可变和可哈希，用它替代「用下标访问的元组」能显著提高可读性。set 判断成员是否存在用的是哈希，元素多时比 list 的线性扫描快几个数量级，所以「先转 set 再判断」是去重和查重的标准做法。defaultdict 省掉了 d.setdefault(k, []).append(v) 这种绕写法，但要注意：访问不存在的 key 会自动创建它，遍历时可能多出空值。'
FROM lesson WHERE slug = 'py-data-structures';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '容器选型速查',
'| 容器 | 有序 | 可变 | 可哈希 | 查一个元素 | 典型用途 |
| --- | --- | --- | --- | --- | --- |
| list | 是 | 是 | 否 | O(n) | 有序序列、栈、队列（小规模） |
| tuple | 是 | 否 | 是 | O(n) | 定长记录、字典键、函数返回多值 |
| dict | 是（3.7 起保插入序） | 是 | 否 | O(1) | 映射、计数、缓存 |
| set | 否 | 是 | 否 | O(1) | 去重、成员判断、集合运算 |
| frozenset | 否 | 否 | 是 | O(1) | 需要哈希的集合 |
| deque | 是 | 是 | 否 | O(n) | 两端快速增删的队列 |
| namedtuple | 是 | 否 | 是 | O(n) | 字段化的轻量记录 |'
FROM lesson WHERE slug = 'py-data-structures';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '切片、解包与排序',
'nums = [5, 2, 9, 1, 7]

print(nums[1:4], nums[:2], nums[3:], nums[::2])   # 左闭右开，步长
print(nums[::-1])                                  # 反转

# 切片赋值可以原地替换一段
nums[1:3] = [20, 90]
print(nums)

# 解包
a, b = 1, 2
a, b = b, a
print(a, b)

first, *middle, last = [1, 2, 3, 4, 5]
print(first, middle, last)

head, *tail = "abc"
print(head, tail)

# 排序：sorted 返回新列表，sort 原地改
people = [("alice", 30), ("bob", 25), ("carol", 35)]
print(sorted(people, key=lambda t: t[1]))
print(sorted(people, key=lambda t: t[1], reverse=True))

d = {"b": 2, "a": 3}
print(sorted(d.items(), key=lambda kv: kv[1], reverse=True))'
FROM lesson WHERE slug = 'py-data-structures';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '容器使用上的五个坑',
'① 在遍历 list 的同时删除元素：下标会错位导致漏删，改为遍历副本 for x in list(seq) 或倒序遍历。② 用 list 做成员判断：in 是 O(n)，一万条以上就该换 set。③ 把可变对象当默认值或字典键：list 不能做 key（TypeError），可变默认参数会跨调用共享。④ 以为 set 有序：遍历顺序不保证，需要稳定顺序就排序后再处理。⑤ 切片越界不报错但下标越界报错：lst[100] 抛 IndexError，lst[100:200] 返回空列表，用切片时别指望它提醒你写错了。'
FROM lesson WHERE slug = 'py-data-structures';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 有 1 万条字符串，分别用 list 和 set 各做一次成员判断循环，用 timeit 比较耗时。② 用 namedtuple 定义一条「订单」记录（订单号、金额、城市），放进列表后按金额排序。③ 用解包实现「取第一项和剩余项」，再实现「交换两个变量」的一行写法。④ 用切片把一个列表的中间一段替换成新元素，验证原列表被原地修改。'
FROM lesson WHERE slug = 'py-data-structures';

-- ---------- 3-3 迭代器、生成器与推导式进阶 ----------

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'推导式不是语法糖，它表达的是「从一个可迭代对象生成另一个」的固定模式；生成器则解决「一次不要全部放进内存」。两者的共同基础是迭代协议：任何实现了 __iter__ 和 __next__ 的对象都能被 for 遍历。理解了协议，你就能看懂为什么文件对象、range、dict.keys() 都能直接 for，也能自己写出惰性求值的数据流。'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'python', '四种推导式与生成器函数',
'squares = [x * x for x in range(5)]
evens = {x for x in range(10) if x % 2 == 0}
mapping = {k: v for k, v in [("a", 1), ("b", 2)]}
pairs = [(x, y) for x in range(2) for y in range(2)]

print(squares)      # [0, 1, 4, 9, 16]
print(evens)        # {0, 2, 4, 6, 8}
print(mapping)      # {"a": 1, "b": 2}
print(pairs)        # [(0,0), (0,1), (1,0), (1,1)]

gen = (x * x for x in range(5))
print(type(gen).__name__)     # generator
print(next(gen), next(gen))   # 0 1
print(list(gen))              # [4, 9, 16]

def countdown(n):
    while n > 0:
        yield n
        n -= 1

for v in countdown(3):
    print(v)'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'列表推导式用方括号，立刻算出全部结果；生成器表达式用圆括号，只创建一个「能产出结果的机器」，每次 next 才算下一个。print(list(gen)) 之所以只得到 [4, 9, 16]，是因为前两个已经被 next 取走了 —— 生成器只能遍历一次，遍历完就空了，这是它和列表最重要的区别。yield 的作用是把函数变成生成器：执行到 yield 就暂停并交出值，下次 next 时从暂停处继续，函数内部的局部变量状态被保留。所以 countdown 不需要一次算出所有值，也不需要在内存里存一个列表。'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '推导式与迭代工具速查',
'| 写法 | 返回类型 | 何时求值 | 内存 |
| --- | --- | --- | --- |
| [f(x) for x in it] | list | 立刻全部 | O(n) |
| {f(x) for x in it} | set | 立刻全部 | O(n) |
| {k: v for k, v in it} | dict | 立刻全部 | O(n) |
| (f(x) for x in it) | generator | 逐个惰性 | O(1) |
| 带 if 的推导式 | 同上 | 先过滤再计算 | 同上 |
| 嵌套 for | 笛卡尔积 | 外层先动 | 同上 |
| 工具 | 作用 | 示例 | 备注 |
| zip | 并行取多个序列 | zip(a, b) | 长度取最短 |
| enumerate | 带下标遍历 | enumerate(seq, 1) | 起始值可指定 |
| itertools.islice | 取前 n 项 | islice(gen, 5) | 不复制整个序列 |
| itertools.chain | 串联多个序列 | chain(a, b) | 惰性 |
| itertools.groupby | 相邻分组 | 需先排序 | 不排序会分错 |'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'python', '生成器省内存与迭代工具组合',
'import itertools
import sys

total = (i * i for i in range(1_000_000))
print("生成器对象大小:", sys.getsizeof(total), "字节")

print(list(itertools.islice((i * i for i in range(10)), 3)))    # [0, 1, 4]

print(list(itertools.chain([1, 2], [3, 4])))                    # [1, 2, 3, 4]

data = "aabbbcc"
print([(k, len(list(g))) for k, g in itertools.groupby(data)])

names = ["amy", "bob"]
scores = [90, 85]
for i, (name, score) in enumerate(zip(names, scores), start=1):
    print(i, name, score)

# 生成器函数读取大文件：不会一次读进内存
def read_lines(path):
    with open(path, encoding="utf-8") as f:
        for line in f:
            yield line.rstrip()'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '推导式与生成器的五个坑',
'① 把生成器当列表用两次：第二次遍历得到空结果，需要复用就 list() 物化一次。② 推导式里写复杂逻辑：超过一个 for 加一个 if 就该改成普通循环，可读性比行数重要。③ 用推导式做副作用（比如 append 到别的列表）：逻辑不直观，直接用 for。④ 在生成器函数里用 return 返回值：值会进 StopIteration，for 循环拿不到，想返回结果就用 return 配合 yield from 或改普通函数。⑤ 忘了 itertools.groupby 需要先排序：不排序时相同的 key 不相邻，会被分成多组。'
FROM lesson WHERE slug = 'py-comprehension';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用一行推导式生成 1 到 100 中所有能被 3 整除的数的平方，再用生成器表达式写一遍，比较两者占用的内存。② 写一个生成器函数，逐行产出某个大文件的非空行，并用 islice 只取前 5 行。③ 用 zip 和 enumerate 把「姓名列表 + 分数列表」打印成带序号的表格。④ 用 groupby 统计一段字符串中连续相同字符的段数与长度，再故意不排序跑一次，观察结果差异。'
FROM lesson WHERE slug = 'py-comprehension';

-- ============================================================
-- 六、课程简介同步（章节数与节数变化）
-- ============================================================

UPDATE course
SET summary = '按菜鸟 Python3 目录顺序组织：环境搭建、语法与容器、函数进阶、面向对象、文件与系统、异常与测试、并发与生态',
    updated_at = CURRENT_TIMESTAMP
WHERE slug = 'python-basics';
