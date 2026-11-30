-- Java 教程大纲：按参考大纲给 java-backend-basics 补两章共 17 节课时（幂等写入）
-- 顺序调整：新章置于最前，原「环境与语言基础 / 分层与数据访问 / 进阶要点」依次后移并改名

UPDATE chapter SET sort_order = 5
WHERE title = '进阶要点' AND sort_order = 3
  AND course_id = (SELECT id FROM course WHERE slug = 'java-backend-basics');

UPDATE chapter SET sort_order = 4
WHERE title = '分层与数据访问' AND sort_order = 2
  AND course_id = (SELECT id FROM course WHERE slug = 'java-backend-basics');

UPDATE chapter SET sort_order = 3
WHERE title = '环境与语言基础' AND sort_order = 1
  AND course_id = (SELECT id FROM course WHERE slug = 'java-backend-basics');

-- 该章实际内容是「JDK 构建工具 + 面向对象」，改名避免与新的入门章语义重复
UPDATE chapter SET title = '工程与面向对象'
WHERE title = '环境与语言基础'
  AND course_id = (SELECT id FROM course WHERE slug = 'java-backend-basics');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Java 入门', 1
FROM course co
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Java 入门');

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'Java 语言核心', 2
FROM course co
WHERE co.slug = 'java-backend-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'Java 语言核心');

-- —— 课时 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, v.slug, v.title, v.sort_order, v.source_url,
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM (VALUES
  ('Java 入门', 'java-intro', 'Java 简介', 1, 'https://docs.oracle.com/en/java/javase/17/docs/api/'),
  ('Java 入门', 'java-setup', 'Java 开发环境配置', 2, 'https://www.oracle.com/java/technologies/downloads/'),
  ('Java 入门', 'java-syntax', 'Java 基础语法', 3, 'https://docs.oracle.com/javase/specs/jls/se17/html/index.html'),
  ('Java 入门', 'java-comments', 'Java 注释', 4, 'https://docs.oracle.com/en/java/javase/17/docs/specs/man/javadoc.html'),
  ('Java 语言核心', 'java-data-types', 'Java 基本数据类型', 1, 'https://docs.oracle.com/javase/tutorial/java/nutsandbolts/datatypes.html'),
  ('Java 语言核心', 'java-variables', 'Java 变量类型', 2, 'https://docs.oracle.com/javase/tutorial/java/nutsandbolts/variables.html'),
  ('Java 语言核心', 'java-naming-rules', 'Java 变量命名规则', 3, 'https://docs.oracle.com/javase/tutorial/java/nutsandbolts/variables.html'),
  ('Java 语言核心', 'java-modifiers', 'Java 修饰符', 4, 'https://docs.oracle.com/javase/tutorial/java/javaOO/accesscontrol.html'),
  ('Java 语言核心', 'java-operators', 'Java 运算符', 5, 'https://docs.oracle.com/javase/tutorial/java/nutsandbolts/operators.html'),
  ('Java 语言核心', 'java-loops', 'Java 循环结构', 6, 'https://docs.oracle.com/javase/tutorial/java/nutsandbolts/flow.html'),
  ('Java 语言核心', 'java-conditionals', 'Java 条件语句', 7, 'https://docs.oracle.com/javase/tutorial/java/nutsandbolts/if.html'),
  ('Java 语言核心', 'java-switch', 'Java switch case', 8, 'https://docs.oracle.com/javase/tutorial/java/nutsandbolts/switch.html'),
  ('Java 语言核心', 'java-number-math', 'Java Number 与 Math 类', 9, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/lang/Math.html'),
  ('Java 语言核心', 'java-character', 'Java Character 类', 10, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/lang/Character.html'),
  ('Java 语言核心', 'java-string', 'Java String 类', 11, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/lang/String.html'),
  ('Java 语言核心', 'java-stringbuffer', 'Java StringBuffer 与 StringBuilder', 12, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/lang/StringBuilder.html'),
  ('Java 语言核心', 'java-array', 'Java 数组', 13, 'https://docs.oracle.com/javase/tutorial/java/nutsandbolts/arrays.html')
) AS v(chapter_title, slug, title, sort_order, source_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN chapter ch ON ch.course_id = co.id AND ch.title = v.chapter_title
WHERE NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = v.slug);

-- —— 内容块 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, v.block_type, v.sort_order, v.language, v.title, v.body_md, v.external_url
FROM (VALUES
  ('java-intro', 'PARAGRAPH', 1, NULL, NULL,
   'Java 是面向对象的静态类型语言：源码先由 javac 编译成与平台无关的字节码，再由 JVM 解释执行或即时编译成本地机器码，所以同一份 class 文件可以在任何装了 JVM 的系统上运行。生产环境应选 LTS 版本，非 LTS 只提供半年维护。', NULL),
  ('java-intro', 'TABLE', 2, NULL, '主流 LTS 版本对照',
   '| 版本 | 关键特性 | 选型建议 |
| --- | --- | --- |
| JDK 8 | Lambda、Stream、默认方法 | 存量项目多，公开更新已停止 |
| JDK 11 | var 局部变量推断、标准 HttpClient | 保守升级的第一站 |
| JDK 17 | record、sealed 类、文本块 | 新项目首选，Spring Boot 3 起步要求 |
| JDK 21 | 虚拟线程、switch 模式匹配 | 高并发 IO 场景首选 |', NULL),
  ('java-intro', 'TIP', 3, NULL, '选版本看两点',
   '框架支持矩阵和维护周期。写代码前先确认团队用哪个 LTS，避免本地用 21 编译、线上跑 8 导致的字节码版本错误（UnsupportedClassVersionError）。', NULL),
  ('java-intro', 'LINK', 4, NULL, 'Java SE 17 API 规范',
   '标准库类与方法签名查询入口', 'https://docs.oracle.com/en/java/javase/17/docs/api/'),

  ('java-setup', 'PARAGRAPH', 1, NULL, NULL,
   '开发要装 JDK 而不是 JRE：javac、jshell、jlink、jcmd 都只随 JDK 分发。安装后把 bin 目录加入 PATH，并设置 JAVA_HOME 指向 JDK 根目录，Maven、Gradle 等构建工具会读取这个变量。', NULL),
  ('java-setup', 'CODE', 2, 'bash', '验证安装',
   '# 版本与安装位置
java -version
javac -version
echo $JAVA_HOME        # Windows: echo %JAVA_HOME%
which java             # Windows: where java', NULL),
  ('java-setup', 'TIP', 3, NULL, '两个常见配置错误',
   'JAVA_HOME 只写到 JDK 根目录（如 /opt/jdk-17），不要带上 /bin；多版本共存时用 SDKMAN 或 IDE 的 JDK 配置切换，不要反复改全局 PATH 再重启终端。', NULL),
  ('java-setup', 'LINK', 4, NULL, 'JDK 官方下载',
   '选择对应平台的 LTS 安装包', 'https://www.oracle.com/java/technologies/downloads/'),

  ('java-syntax', 'PARAGRAPH', 1, NULL, NULL,
   '一个 Java 源文件由包声明、导入语句和类定义组成；public 类名必须与文件名完全一致（含大小写）。语句以分号结束，代码块用花括号划分作用域，程序入口是 public static void main(String[] args)。', NULL),
  ('java-syntax', 'CODE', 2, 'java', '最小可运行程序',
   'package demo;

public class Hello {
    public static void main(String[] args) {
        String name = "CodePath";
        System.out.println("Hello, " + name);
    }
}', NULL),
  ('java-syntax', 'TABLE', 3, NULL, '源文件的四个组成部分',
   '| 元素 | 作用 | 约定 |
| --- | --- | --- |
| package | 声明所属包 | 全小写，与目录结构对应 |
| import | 引入其他包的类 | 按需引入，避免通配符 |
| class | 定义类型 | public 类名与文件名一致 |
| main | 程序入口 | 签名固定，缺一不可 |', NULL),
  ('java-syntax', 'TIP', 4, NULL, '编译产物不是可执行文件',
   'javac 生成的是 .class 字节码，必须由 java 命令启动 JVM 加载执行；双击 class 文件打不开是正常现象。编译和运行要在同一大版本 JDK 上进行，否则可能报字节码版本不匹配。', NULL),

  ('java-comments', 'PARAGRAPH', 1, NULL, NULL,
   'Java 有三种注释：单行 //、多行 /* */、文档注释 /** */。前两种在编译时被丢弃，文档注释会被 javadoc 提取成 HTML 格式的 API 文档，通常写在类、方法和字段上方。', NULL),
  ('java-comments', 'CODE', 2, 'java', '三种注释',
   '/**
 * 计算订单应付金额。
 *
 * @param items 订单明细，不能为空
 * @return 含税总价
 * @throws IllegalArgumentException 明细为空时抛出
 */
public BigDecimal total(List<Item> items) {
    // 单行注释：说明这一步为什么这样算
    /* 多行注释：
       适合临时屏蔽一段代码 */
    return items.stream().map(Item::price).reduce(BigDecimal.ZERO, BigDecimal::add);
}', NULL),
  ('java-comments', 'TABLE', 3, NULL, '常用 javadoc 标签',
   '| 标签 | 用途 |
| --- | --- |
| @param | 描述方法参数含义与约束 |
| @return | 描述返回值，void 方法不写 |
| @throws | 描述可能抛出的异常及触发条件 |
| @since | 标注从哪个版本开始提供 |
| @deprecated | 标注已废弃，并说明替代方案 |
| @see | 关联的类、方法或文档 |', NULL),
  ('java-comments', 'TIP', 4, NULL, '注释写为什么，不写做了什么',
   'i++ 旁边写「自增」没有任何信息量；有价值的注释是「这里必须用 compareTo，equals 会把 1.0 和 1.00 判为不等」。废弃 API 用 @Deprecated 注解并写下替代方案，别只留一句「不要用」。', NULL),

  ('java-data-types', 'PARAGRAPH', 1, NULL, NULL,
   'Java 有 8 种基本类型和引用类型（类、接口、数组、枚举）。基本类型直接存值，引用类型存对象地址；方法传参一律是值传递，引用类型传的是地址的副本，所以在方法里改对象字段会影响调用方，重新赋值引用则不会。', NULL),
  ('java-data-types', 'TABLE', 2, NULL, '八种基本类型',
   '| 类型 | 位数 | 范围或说明 | 默认值 |
| --- | --- | --- | --- |
| byte | 8 | -128 ~ 127 | 0 |
| short | 16 | -32768 ~ 32767 | 0 |
| int | 32 | 约 ±21 亿，整数字面量默认类型 | 0 |
| long | 64 | 更大整数，字面量加 L | 0L |
| float | 32 | 单精度，字面量加 f | 0.0f |
| double | 64 | 双精度，小数字面量默认类型 | 0.0d |
| char | 16 | 单个 UTF-16 编码单元 | 空字符 |
| boolean | 1 | 只有 true / false | false |', NULL),
  ('java-data-types', 'CODE', 3, 'java', '自动装箱的缓存陷阱',
   'Integer a = 127, b = 127;
Integer c = 128, d = 128;
System.out.println(a == b);  // true，-128~127 走 Integer 缓存
System.out.println(c == d);  // false，超出缓存范围是新对象
System.out.println(c.equals(d)); // true，比较值', NULL),
  ('java-data-types', 'TIP', 4, NULL, '金额别用浮点',
   '0.1 + 0.2 在 double 下不等于 0.3。金额用 BigDecimal（字符串构造）或 long 存最小货币单位（分）。包装类比较内容用 equals，用 == 只比较对象地址。', NULL),

  ('java-variables', 'PARAGRAPH', 1, NULL, NULL,
   '按声明位置分三类：局部变量（方法或代码块内）、成员变量（实例字段）、静态变量（static 字段）。局部变量没有默认值，使用前必须显式赋值；成员变量和静态变量会按类型自动初始化。', NULL),
  ('java-variables', 'TABLE', 2, NULL, '三类变量的区别',
   '| 变量 | 声明位置 | 归属与生命周期 | 默认值 |
| --- | --- | --- | --- |
| 局部变量 | 方法或代码块内 | 随方法调用存在于栈帧 | 无，必须先赋值 |
| 成员变量 | 类中、方法外 | 属于对象，随对象回收 | 有类型默认值 |
| 静态变量 | 类中，static 修饰 | 属于类，类加载时初始化 | 有类型默认值 |', NULL),
  ('java-variables', 'CODE', 3, 'java', '三种变量共存',
   'public class Counter {
    private int instanceCount;      // 成员变量，默认 0
    private static int total;       // 静态变量，所有实例共享

    public void add() {
        int step = 1;               // 局部变量，必须显式赋值
        instanceCount += step;
        total += step;
    }
}', NULL),
  ('java-variables', 'TIP', 4, NULL, '慎用可变静态状态',
   '静态变量相当于隐式全局变量：多线程下需要同步，单元测试之间还会互相污染。能用参数传递或依赖注入解决的，就不要用 static 存状态；常量可以，且应写成 static final。', NULL),

  ('java-naming-rules', 'PARAGRAPH', 1, NULL, NULL,
   '标识符首字符可以是字母、下划线或美元符，后面可以跟数字；区分大小写，长度不限，不能是关键字（class、int、new 等），也不能是 true、false、null 这三个字面量。', NULL),
  ('java-naming-rules', 'TABLE', 2, NULL, '命名约定',
   '| 元素 | 约定 | 示例 |
| --- | --- | --- |
| 类与接口 | UpperCamelCase | OrderService |
| 方法与变量 | lowerCamelCase | totalAmount |
| 常量（static final） | UPPER_SNAKE_CASE | MAX_RETRY |
| 包名 | 全小写，点分层 | com.example.order |
| 泛型参数 | 单个大写字母 | T、K、V |', NULL),
  ('java-naming-rules', 'CODE', 3, 'java', '合法与非法的标识符',
   'int orderCount = 0;   // 合法
int _temp = 0;        // 合法，但不推荐
int 订单数 = 0;        // 合法，团队内应统一用英文
int 2ndCount = 0;     // 非法：不能以数字开头
int class = 1;        // 非法：class 是关键字
int order-count = 1;  // 非法：不允许连字符', NULL),
  ('java-naming-rules', 'TIP', 4, NULL, '名字要能读出意图',
   'userList 比 list 好，isPaid 比 flag 好。布尔值用 is / has / can 开头，集合用复数，避免拼音缩写和单字母（循环变量 i 除外）。名称长度和它的作用域成正比：作用域越大，名字越要具体。', NULL),

  ('java-modifiers', 'PARAGRAPH', 1, NULL, NULL,
   '修饰符分两类：访问修饰符（private、default、protected、public）控制可见范围，非访问修饰符（static、final、abstract、synchronized、transient、volatile）控制语义与行为。类只能用 public 或 default 修饰。', NULL),
  ('java-modifiers', 'TABLE', 2, NULL, '访问修饰符可见范围',
   '| 修饰符 | 同类 | 同包 | 子类 | 任意位置 |
| --- | --- | --- | --- | --- |
| private | 是 | 否 | 否 | 否 |
| default（不写） | 是 | 是 | 否 | 否 |
| protected | 是 | 是 | 是 | 否 |
| public | 是 | 是 | 是 | 是 |', NULL),
  ('java-modifiers', 'TIP', 3, NULL, '非访问修饰符速查',
   'final 修饰变量表示只能赋值一次、修饰方法表示不可覆写、修饰类表示不可继承；static 表示属于类而非实例；abstract 类不能实例化，abstract 方法必须由子类实现；volatile 保证可见性但不保证原子性。', NULL),
  ('java-modifiers', 'LINK', 4, NULL, 'Java 语言规范 · 类声明',
   '修饰符组合的完整规则', 'https://docs.oracle.com/javase/specs/jls/se17/html/jls-8.html'),

  ('java-operators', 'PARAGRAPH', 1, NULL, NULL,
   '运算符分算术、关系、逻辑、位、赋值和三元六类。优先级大致是：单目 > 算术 > 移位 > 关系 > 逻辑 > 三元 > 赋值。拿不准就加括号，比背优先级表可靠得多。', NULL),
  ('java-operators', 'TABLE', 2, NULL, '分类与常见坑',
   '| 类别 | 运算符 | 容易踩的坑 |
| --- | --- | --- |
| 算术 | + - * / % ++ -- | 整数相除截断小数，5 / 2 得 2 |
| 关系 | == != > < >= <= | 引用类型 == 比地址，比内容用 equals |
| 逻辑 | 逻辑与、逻辑或、取反 | 逻辑与 / 或短路求值 |
| 位运算 | 按位与、按位或、异或、取反、左移、右移、无符号右移 | 右移保留符号位，无符号右移高位补零 |
| 赋值 | = += -= *= /= | 复合赋值隐含强制类型转换 |
| 三元 | 条件 ? a : b | 两分支类型不同会触发自动提升 |', NULL),
  ('java-operators', 'CODE', 3, 'java', '整数除法与复合赋值',
   'int a = 5, b = 2;
System.out.println(a / b);   // 2，整数除法截断
System.out.println(a % b);   // 1，取余

short s = 1;
// s = s + 1;                // 编译错误：int 不能直接赋给 short
s += 1;                      // 复合赋值隐含强制转换，可以编译', NULL),
  ('java-operators', 'TIP', 4, NULL, '三个习惯',
   '同一个表达式里不要对同一变量多次自增；条件判断优先用短路的 && 和 ||；浮点数不要用 == 比较，改用误差范围或 BigDecimal。', NULL),

  ('java-loops', 'PARAGRAPH', 1, NULL, NULL,
   '四种循环：for 适合次数已知的场景，while 先判断后执行，do-while 至少执行一次，增强 for 用于遍历数组和 Iterable。break 跳出整个循环，continue 结束本次进入下一次。', NULL),
  ('java-loops', 'CODE', 2, 'java', '四种写法',
   'for (int i = 0; i < 3; i++) {
    System.out.println(i);
}

int n = 3;
while (n > 0) {
    n--;
}

do {
    System.out.println("至少执行一次");
} while (false);

for (String s : List.of("a", "b")) {
    System.out.println(s);
}', NULL),
  ('java-loops', 'TABLE', 3, NULL, '选哪种循环',
   '| 循环 | 适用场景 | 注意 |
| --- | --- | --- |
| for | 次数明确、需要索引 | 循环变量作用域只在括号与循环体内 |
| while | 条件驱动的读取、重试 | 条件不更新会死循环 |
| do-while | 至少执行一次 | 结尾必须写分号 |
| 增强 for | 遍历数组或集合 | 拿不到索引，不能边遍历边删 |', NULL),
  ('java-loops', 'TIP', 4, NULL, '遍历时删除元素',
   '在增强 for 里直接调用集合的 remove 会抛 ConcurrentModificationException。改用 iterator.remove() 或 collection.removeIf(...)，后者更简洁。', NULL),

  ('java-conditionals', 'PARAGRAPH', 1, NULL, NULL,
   'if 判断布尔表达式，else if 自上而下依次匹配，第一个成立的分支执行后其余全部跳过。Java 的条件必须是 boolean，不能像 C 那样用非零值代表真，也不允许把赋值表达式当条件。', NULL),
  ('java-conditionals', 'CODE', 2, 'java', 'if 与 else if',
   'if (score >= 90) {
    grade = "A";
} else if (score >= 60) {
    grade = "B";
} else {
    grade = "C";
}', NULL),
  ('java-conditionals', 'TIP', 3, NULL, '减少嵌套',
   '多层嵌套改成卫语句：先处理参数非法、集合为空等边界并提前 return，主流程留在最外层。字符串比较一律用 equals，常量写前面（"OK".equals(status)）可以避免空指针。', NULL),
  ('java-conditionals', 'LINK', 4, NULL, 'Java 教程 · 控制流语句',
   'if、switch、循环的官方说明', 'https://docs.oracle.com/javase/tutorial/java/nutsandbolts/flow.html'),

  ('java-switch', 'PARAGRAPH', 1, NULL, NULL,
   'switch 按值匹配分支，支持 byte、short、char、int、枚举和 String（JDK 7 起），不支持 long、float、double。传统写法靠 break 阻止穿透，JDK 14 起可以用箭头语法，JDK 21 支持按类型匹配。', NULL),
  ('java-switch', 'CODE', 2, 'java', '传统写法与箭头写法',
   '// 传统写法：漏写 break 会穿透到下一个 case
switch (day) {
    case 1:
        name = "周一";
        break;
    default:
        name = "其他";
}

// 箭头写法：无穿透，可直接作为表达式返回值
String type = switch (code) {
    case 200 -> "成功";
    case 404, 410 -> "不存在";
    default -> "其他";
};', NULL),
  ('java-switch', 'TABLE', 3, NULL, '四种形式',
   '| 形式 | 起始版本 | 特点 |
| --- | --- | --- |
| 传统 case: | JDK 1.0 | 需要 break，否则穿透 |
| 箭头 case -> | JDK 14 | 无穿透，一个分支可写多个标签 |
| switch 表达式 | JDK 14 | 有返回值，必须覆盖全部情况或写 default |
| 模式匹配 | JDK 21 | 可按类型匹配并绑定变量 |', NULL),
  ('java-switch', 'TIP', 4, NULL, '让编译器帮你查漏',
   '新代码优先箭头语法；用 switch 表达式时，default 里直接抛异常比返回 null 更容易暴露漏判的分支。', NULL),

  ('java-number-math', 'PARAGRAPH', 1, NULL, NULL,
   '每个基本类型都有对应的包装类（Integer、Long、Double 等），Math 提供静态数学方法，BigDecimal 用于需要精确小数的计算。包装类不可变，自动装箱时走 valueOf 的缓存。', NULL),
  ('java-number-math', 'CODE', 2, 'java', 'Math 与 BigDecimal',
   'System.out.println(Math.round(-1.5));   // -1，向正无穷方向取整
System.out.println(Math.floor(-1.5));   // -2.0
System.out.println(Math.abs(-3));       // 3

BigDecimal price = new BigDecimal("19.99");
BigDecimal total = price.multiply(new BigDecimal("3"))
        .setScale(2, RoundingMode.HALF_UP);', NULL),
  ('java-number-math', 'TABLE', 3, NULL, '常用方法与注意点',
   '| 方法或类 | 用途 | 注意 |
| --- | --- | --- |
| Math.round | 四舍五入取整 | 负数向正无穷取整，-1.5 得 -1 |
| Math.floor / ceil | 向下 / 向上取整 | 返回 double，不是 int |
| Math.max / min | 取较大 / 较小值 | 参数类型不同会触发重载选择 |
| Integer.parseInt | 字符串转整数 | 格式错误抛 NumberFormatException |
| BigDecimal | 精确小数运算 | 用字符串构造，除法必须指定精度 |', NULL),
  ('java-number-math', 'TIP', 4, NULL, 'BigDecimal 的两个坑',
   'new BigDecimal(0.1) 会把二进制误差原样带进来，要用字符串构造或 BigDecimal.valueOf。比较数值用 compareTo，equals 连精度一起比，1.0 和 1.00 会被判为不相等；除法不指定 scale 遇到除不尽会抛 ArithmeticException。', NULL),

  ('java-character', 'PARAGRAPH', 1, NULL, NULL,
   'char 是 16 位无符号整数，存放一个 UTF-16 编码单元，取值范围 0 到 65535。Character 是它的包装类，提供大小写转换、字符类别判断等静态方法。', NULL),
  ('java-character', 'TABLE', 2, NULL, 'Character 常用方法',
   '| 方法 | 作用 | 示例结果 |
| --- | --- | --- |
| isLetter | 是否字母 | A 得 true |
| isDigit | 是否数字 | 7 得 true |
| isWhitespace | 是否空白（含制表、换行） | 空格得 true |
| isUpperCase / isLowerCase | 大小写判断 | a 的 isLowerCase 为 true |
| toUpperCase / toLowerCase | 大小写转换 | a 得 A |
| getNumericValue | 字符转数值 | 7 得 7 |', NULL),
  ('java-character', 'CODE', 3, 'java', 'char 与码点',
   'char c = 65;
System.out.println(c);                          // A
System.out.println(Character.isLetter(c));      // true
System.out.println(Character.toLowerCase(c));   // a

String emoji = "\uD83D\uDE00";
System.out.println(emoji.length());                            // 2，代理对占两个 char
System.out.println(emoji.codePointCount(0, emoji.length()));   // 1 个码点', NULL),
  ('java-character', 'TIP', 4, NULL, 'char 装不下所有字符',
   'emoji 和部分生僻字需要两个 char 组成代理对，按「字符」处理字符串要用 codePointAt / codePointCount，不要直接用 char 遍历再拼接。', NULL),

  ('java-string', 'PARAGRAPH', 1, NULL, NULL,
   'String 是不可变对象：任何「修改」都会返回新对象，原对象不变。字面量存放在字符串常量池，相同字面量复用同一个对象。不可变带来线程安全和可缓存的哈希值，代价是循环拼接会产生大量临时对象。', NULL),
  ('java-string', 'CODE', 2, 'java', '三种创建方式与比较',
   'String a = "codepath";
String b = "codepath";
String c = new String("codepath");

System.out.println(a == b);        // true，常量池同一对象
System.out.println(a == c);        // false，new 出来的是新对象
System.out.println(a.equals(c));   // true，比较内容
System.out.println(a == c.intern()); // true，intern 归还常量池', NULL),
  ('java-string', 'TABLE', 3, NULL, '常用方法',
   '| 方法 | 作用 | 注意 |
| --- | --- | --- |
| length | 字符数（UTF-16 单元） | 不等于码点数 |
| charAt | 取指定位置字符 | 越界抛 StringIndexOutOfBoundsException |
| substring | 截取子串 | 左闭右开，不含结束索引 |
| indexOf / contains | 查找 | 未命中时 indexOf 返回 -1 |
| split | 按正则切分 | 参数是正则表达式 |
| trim / strip | 去首尾空白 | strip 支持 Unicode 空白 |
| replace / replaceAll | 替换 | replaceAll 的参数是正则 |', NULL),
  ('java-string', 'TIP', 4, NULL, '三个习惯',
   '比较内容用 equals，常量写前面可避免空指针；循环内拼接改用 StringBuilder；split 的参数是正则，按点号切分要写成 "\\."，否则点号会被当成任意字符。', NULL),

  ('java-stringbuffer', 'PARAGRAPH', 1, NULL, NULL,
   'StringBuilder 与 StringBuffer 都是可变字符序列，append 直接在原缓冲区追加，不产生新对象。StringBuilder 方法不加锁，单线程下更快；StringBuffer 的方法带 synchronized，多线程共享同一实例时安全。', NULL),
  ('java-stringbuffer', 'CODE', 2, 'java', '链式拼接',
   'StringBuilder sb = new StringBuilder(64);
sb.append("user=").append(userId)
  .append(", cost=").append(cost)
  .append(", at=").append(Instant.now());
String line = sb.toString();', NULL),
  ('java-stringbuffer', 'TABLE', 3, NULL, '两者的取舍',
   '| 维度 | StringBuilder | StringBuffer |
| --- | --- | --- |
| 线程安全 | 不安全 | 安全，方法带 synchronized |
| 性能 | 更快，无锁开销 | 同步有开销 |
| 默认容量 | 16 | 16 |
| 适用场景 | 方法内的局部拼接 | 确实跨线程共享缓冲区 |', NULL),
  ('java-stringbuffer', 'TIP', 4, NULL, '给个初始容量',
   '默认容量只有 16，超出后会扩容并复制整个数组。能预估长度就传初始容量（如 new StringBuilder(256)），能少几次扩容拷贝。绝大多数场景用 StringBuilder 就够，StringBuffer 只在真的跨线程共享时才有意义。', NULL),

  ('java-array', 'PARAGRAPH', 1, NULL, NULL,
   '数组是定长、元素类型一致的容器，索引从 0 开始，length 是属性不是方法。声明时中括号可以跟在类型后，也可以跟在变量名后，推荐写在类型后面。数组一旦创建长度不可变，扩容只能新建再复制。', NULL),
  ('java-array', 'CODE', 2, 'java', '声明、遍历与扩容',
   'int[] scores = new int[3];        // 默认全为 0
int[] nums = {90, 85, 77};        // 声明并初始化
int[][] grid = new int[2][3];     // 二维数组

for (int i = 0; i < nums.length; i++) {
    System.out.println(nums[i]);
}

int[] bigger = Arrays.copyOf(nums, 5);  // 扩容，超出部分补 0
Arrays.sort(nums);                      // 原地升序排序
System.out.println(Arrays.toString(nums));', NULL),
  ('java-array', 'TABLE', 3, NULL, '常见操作与异常',
   '| 操作或异常 | 说明 |
| --- | --- |
| length | 元素个数，是属性不是方法 |
| Arrays.toString | 打印数组内容，直接打印只得到地址 |
| Arrays.sort | 原地排序，基本类型用双轴快排 |
| Arrays.copyOf | 复制并指定新长度，常用于扩容 |
| ArrayIndexOutOfBoundsException | 索引越界，合法范围是 0 到 length-1 |
| NullPointerException | 数组变量未初始化就访问 |', NULL),
  ('java-array', 'TIP', 4, NULL, '协变与不规则行',
   '数组是协变的：String[] 可以赋给 Object[]，但往里面放非 String 会在运行期抛 ArrayStoreException。多维数组本质是数组的数组，每行长度可以不同，取值前先判空。', NULL)
) AS v(lesson_slug, block_type, sort_order, language, title, body_md, external_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.lesson_slug
WHERE NOT EXISTS (
  SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = v.sort_order
);

-- —— 知识点 ——
INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.syntax', 'Java 语法基础', 'backend', '程序结构、注释、运算符与控制流'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.syntax');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.types', '数据类型与变量', 'backend', '基本类型、包装类与变量作用域'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.types');

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.string', '字符串处理', 'backend', 'String 不可变性与可变字符序列'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.string');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, k.id
FROM (VALUES
  ('java-intro', 'java.jdk'),
  ('java-setup', 'java.jdk'),
  ('java-syntax', 'java.syntax'),
  ('java-comments', 'java.syntax'),
  ('java-data-types', 'java.types'),
  ('java-variables', 'java.types'),
  ('java-naming-rules', 'java.syntax'),
  ('java-modifiers', 'java.oop'),
  ('java-operators', 'java.syntax'),
  ('java-loops', 'java.syntax'),
  ('java-conditionals', 'java.syntax'),
  ('java-switch', 'java.syntax'),
  ('java-number-math', 'java.types'),
  ('java-character', 'java.types'),
  ('java-string', 'java.string'),
  ('java-stringbuffer', 'java.string'),
  ('java-array', 'java.collection')
) AS v(slug, code)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.slug
JOIN knowledge_point k ON k.code = v.code
WHERE NOT EXISTS (
  SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = k.id
);

-- 课程卡片按 updated_at 展示最近更新时间，补数据后刷新一下
UPDATE course SET updated_at = CURRENT_TIMESTAMP WHERE slug = 'java-backend-basics';
