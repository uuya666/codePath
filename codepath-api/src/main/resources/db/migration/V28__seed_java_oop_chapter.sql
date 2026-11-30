-- 「Java 面向对象」章节：11 节课时（方法 / 构造方法 / 继承 / 重写重载 / 多态 / 抽象类 / 封装 / 接口 / 枚举 / 包 / 反射）

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, v.slug, v.title, v.sort_order, v.source_url,
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM (VALUES
  ('java-methods', 'Java 方法', 1, 'https://docs.oracle.com/javase/tutorial/java/javaOO/methods.html'),
  ('java-constructors', 'Java 构造方法', 2, 'https://docs.oracle.com/javase/tutorial/java/javaOO/constructors.html'),
  ('java-inheritance', 'Java 继承', 3, 'https://docs.oracle.com/javase/tutorial/java/javaOO/inheritance.html'),
  ('java-override-overload', 'Java Override/Overload', 4, 'https://docs.oracle.com/javase/tutorial/java/IandI/override.html'),
  ('java-polymorphism', 'Java 多态', 5, 'https://docs.oracle.com/javase/tutorial/java/IandI/polymorphism.html'),
  ('java-abstract-class', 'Java 抽象类', 6, 'https://docs.oracle.com/javase/tutorial/java/IandI/abstract.html'),
  ('java-encapsulation', 'Java 封装', 7, 'https://docs.oracle.com/javase/tutorial/java/javaOO/accesscontrol.html'),
  ('java-interface', 'Java 接口', 8, 'https://docs.oracle.com/javase/tutorial/java/IandI/createinterface.html'),
  ('java-enum', 'Java 枚举', 9, 'https://docs.oracle.com/javase/tutorial/java/javaOO/enum.html'),
  ('java-package', 'Java 包(package)', 10, 'https://docs.oracle.com/javase/tutorial/java/package/index.html'),
  ('java-reflection', 'Java 反射', 11, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/lang/reflect/package-summary.html')
) AS v(slug, title, sort_order, source_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java 面向对象'
WHERE NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = v.slug);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, v.block_type, v.sort_order, v.language, v.title, v.body_md, v.external_url
FROM (VALUES
  ('java-methods', 'PARAGRAPH', 1, NULL, NULL,
   '方法把一段逻辑封装成可复用的单元，由修饰符、返回值类型、方法名、参数列表、异常声明和花括号方法体组成。Java 只有值传递：基本类型传副本，对象传引用的副本，所以方法里改对象字段会影响调用方，给参数重新赋值则不会。', NULL),
  ('java-methods', 'CODE', 2, 'java', '值传递的实际含义',
   'static int sum(int... nums) {          // 可变参数，编译后是数组
    int total = 0;
    for (int n : nums) total += n;
    return total;
}

static void rename(User user) {
    user.setName("新名字");   // 影响调用方持有的对象
    user = new User();        // 只改本地引用，调用方不受影响
}', NULL),
  ('java-methods', 'TIP', 3, NULL, '重载看参数，不看返回值',
   '重载只由参数列表（类型、个数、顺序）决定，返回值不同不构成重载；可变参数必须放最后一位，一个方法只能有一个。方法名用动词开头，布尔返回值用 is/has/can 起头。', NULL),
  ('java-methods', 'LINK', 4, NULL, 'Defining Methods',
   '方法签名、可变参数与递归的官方说明', 'https://docs.oracle.com/javase/tutorial/java/javaOO/methods.html'),

  ('java-constructors', 'PARAGRAPH', 1, NULL, NULL,
   '构造方法与类同名、没有返回值类型，由 new 触发；不写构造器时编译器补一个无参构造，一旦自己写了带参构造，这个默认构造就消失。构造里只做字段初始化与参数校验，不要发起远程调用或复杂业务。', NULL),
  ('java-constructors', 'CODE', 2, 'java', '校验与构造器委托',
   'public class Order {
    private final long id;
    private String status;

    public Order(long id) {
        if (id <= 0) throw new IllegalArgumentException("id 必须为正");
        this.id = id;
        this.status = "CREATED";
    }

    public Order() { this(0L); }   // 用 this(...) 转发到另一个构造器
}', NULL),
  ('java-constructors', 'TIP', 3, NULL, '三条硬约束',
   'this(...) 与 super(...) 必须写在构造器第一行；final 字段只能在声明处或构造器里赋值；参数超过四个时改用静态工厂或 Builder，别堆一个长构造器。', NULL),
  ('java-constructors', 'LINK', 4, NULL, 'Providing Constructors',
   '构造器重载与字段初始化的官方说明', 'https://docs.oracle.com/javase/tutorial/java/javaOO/constructors.html'),

  ('java-inheritance', 'PARAGRAPH', 1, NULL, NULL,
   'extends 表达 is-a 关系：子类获得父类的非私有成员，Java 只支持单继承，所有类最终都继承 Object。子类构造前一定先执行父类构造，所以父类没有无参构造时必须显式写 super(...)。', NULL),
  ('java-inheritance', 'CODE', 2, 'java', '继承与方法覆盖',
   'class Animal {
    protected final String name;
    Animal(String name) { this.name = name; }
    String sound() { return "..."; }
}

class Dog extends Animal {
    Dog(String name) { super(name); }
    @Override String sound() { return "汪汪"; }
}', NULL),
  ('java-inheritance', 'TIP', 3, NULL, '优先组合而非继承',
   '继承会把父类的实现细节变成子类的硬约束，判断标准是「子类能否替换父类而不破坏调用方」。protected 字段等于把内部结构开放给所有子类，能 private 就别 protected。', NULL),
  ('java-inheritance', 'LINK', 4, NULL, 'Inheritance',
   '父类与子类、super 关键字与构造顺序', 'https://docs.oracle.com/javase/tutorial/java/javaOO/inheritance.html'),

  ('java-override-overload', 'PARAGRAPH', 1, NULL, NULL,
   '重写改的是行为，重载改的是入参形态。重写发生在父子类之间、运行时动态分派；重载发生在同一个类内、编译期按引用类型静态选择。', NULL),
  ('java-override-overload', 'TABLE', 2, NULL, '两者的四个差异',
   '| 维度 | 重写 Override | 重载 Overload |
| --- | --- | --- |
| 位置 | 子类与父类之间 | 同一个类内 |
| 方法签名 | 名称、参数、返回值一致，返回值可协变 | 名称相同，参数列表不同 |
| 访问权限 | 不能比父类更严格 | 无限制 |
| 绑定时机 | 运行时动态分派 | 编译期静态选择 |', NULL),
  ('java-override-overload', 'CODE', 3, 'java', '写在同一处的两种形态',
   'class Base { void run(String s) { } }
class Child extends Base {
    @Override void run(String s) { }    // 重写
    void run(int times) { }             // 重载
    void run(String s, int times) { }   // 重载
}', NULL),
  ('java-override-overload', 'TIP', 4, NULL, '别靠重载做业务分派',
   '重写时加 @Override 让编译器校验签名；重写不能缩小可见性、不能抛更宽的受检异常。自动装箱与可变参数会让重载产生歧义，遇到难判断的调用就显式转换参数类型。', NULL),
  ('java-override-overload', 'LINK', 5, NULL, 'Overriding and Hiding Methods',
   '重写规则与静态方法隐藏的区别', 'https://docs.oracle.com/javase/tutorial/java/IandI/override.html'),

  ('java-polymorphism', 'PARAGRAPH', 1, NULL, NULL,
   '父类引用指向子类对象，调用被重写的方法时执行子类实现，这就是运行时多态。它让调用方依赖抽象而不是具体类型，新增实现时不用改调用代码。', NULL),
  ('java-polymorphism', 'CODE', 2, 'java', '面向抽象编程',
   'List<Shape> shapes = List.of(new Circle(2), new Square(3));
double total = 0;
for (Shape s : shapes) {
    total += s.area();   // 运行时才决定调用哪个 area()
}', NULL),
  ('java-polymorphism', 'TIP', 3, NULL, '多态只作用于实例方法',
   '字段、静态方法、私有方法都按声明类型静态绑定，通过父类引用访问字段拿到的是父类那份。向下转型前先判断类型，JDK 16 起可直接写 s instanceof Circle c。', NULL),
  ('java-polymorphism', 'LINK', 4, NULL, 'Polymorphism',
   '多态、类型转换与虚方法调用', 'https://docs.oracle.com/javase/tutorial/java/IandI/polymorphism.html'),

  ('java-abstract-class', 'PARAGRAPH', 1, NULL, NULL,
   '抽象类用 abstract 声明，可以有字段、构造器和已实现的方法，但不能实例化；抽象方法只有签名没有方法体，强制子类实现。它适合表达「部分实现」：把不变的流程写在父类，把差异留给子类。', NULL),
  ('java-abstract-class', 'CODE', 2, 'java', '模板方法',
   'abstract class Report {
    public final String render() {        // final 锁住流程，子类不能改顺序
        return header() + body() + footer();
    }
    protected abstract String body();     // 唯一差异点
    protected String header() { return "# 报表\n"; }
    protected String footer() { return ""; }
}', NULL),
  ('java-abstract-class', 'TIP', 3, NULL, '和接口怎么选',
   '需要保存状态或复用实现时用抽象类，只想约定能力时用接口。一个类只能继承一个抽象类，但可以实现多个接口；抽象类里不要放 public 构造器给外部调用。', NULL),
  ('java-abstract-class', 'LINK', 4, NULL, 'Abstract Methods and Classes',
   '抽象类与抽象方法的声明规则', 'https://docs.oracle.com/javase/tutorial/java/IandI/abstract.html'),

  ('java-encapsulation', 'PARAGRAPH', 1, NULL, NULL,
   '封装是把字段设为 private、只通过方法暴露必要操作，保证对象始终处于合法状态。它不是机械地加 getter/setter，而是决定「哪些状态可以被外部改变、按什么规则改变」。', NULL),
  ('java-encapsulation', 'CODE', 2, 'java', '把规则写在方法里',
   'public class Account {
    private long balance;                  // 单位：分

    public void withdraw(long amount) {
        if (amount <= 0) throw new IllegalArgumentException("金额必须为正");
        if (amount > balance) throw new IllegalStateException("余额不足");
        balance -= amount;
    }

    public long balance() { return balance; }   // 只读，不提供 setter
}', NULL),
  ('java-encapsulation', 'TIP', 3, NULL, '返回可变对象要走防御性拷贝',
   '返回集合、数组、Date 这类可变对象时，用 List.copyOf 或 unmodifiableList 包装后再返回，否则调用方一改，封装就失效了。', NULL),
  ('java-encapsulation', 'LINK', 4, NULL, 'Controlling Access to Members',
   '四种访问修饰符的可见范围', 'https://docs.oracle.com/javase/tutorial/java/javaOO/accesscontrol.html'),

  ('java-interface', 'PARAGRAPH', 1, NULL, NULL,
   '接口声明一组能力，类用 implements 实现，可以同时实现多个。接口方法默认 public abstract，字段默认 public static final；Java 8 起支持 default 与 static 方法，Java 9 起支持 private 方法。', NULL),
  ('java-interface', 'CODE', 2, 'java', '默认方法用于演进',
   'public interface Repository<T, ID> {
    T findById(ID id);
    void save(T entity);

    default boolean exists(ID id) {        // 实现类可覆写，也可直接用
        return findById(id) != null;
    }
}', NULL),
  ('java-interface', 'TIP', 3, NULL, 'default 不是放业务逻辑的地方',
   'default 方法是为接口演进加的兼容手段，塞进业务逻辑会让多个接口的实现冲突，冲突时必须在实现类里显式指定用哪一个（Interface.super.method()）。接口里不要定义可变集合常量。', NULL),
  ('java-interface', 'LINK', 4, NULL, 'Interfaces',
   '接口声明、默认方法与继承规则', 'https://docs.oracle.com/javase/tutorial/java/IandI/createinterface.html'),

  ('java-enum', 'PARAGRAPH', 1, NULL, NULL,
   '枚举是类型安全的常量集合，编译后是继承 java.lang.Enum 的 final 类，天然单例。除了列举值，还能带字段、构造器和抽象方法，用来承载每个值自己的行为。', NULL),
  ('java-enum', 'CODE', 2, 'java', '带字段与方法的枚举',
   'public enum OrderStatus {
    CREATED("待支付"), PAID("已支付"), SHIPPED("已发货");

    private final String label;
    OrderStatus(String label) { this.label = label; }
    public String label() { return label; }
}', NULL),
  ('java-enum', 'TIP', 3, NULL, '解析外部字符串要兜底',
   '枚举构造器隐式 private；values() 遍历、valueOf() 解析，解析外部输入时先 try-catch，别让非法值直接抛 IllegalArgumentException。判断分支用枚举而不是字符串，编译期就能查错。', NULL),
  ('java-enum', 'LINK', 4, NULL, 'Enum Types',
   '枚举的声明、字段与常量特定方法体', 'https://docs.oracle.com/javase/tutorial/java/javaOO/enum.html'),

  ('java-package', 'PARAGRAPH', 1, NULL, NULL,
   '包是类的命名空间，也是访问控制与拆分的边界：package 声明必须是文件第一行（注释除外），目录结构与包名一一对应。命名用全小写、公司域名倒序，如 com.example.order。', NULL),
  ('java-package', 'CODE', 2, 'java', '包声明与静态导入',
   'package com.example.order;

import java.util.List;
import static java.util.Objects.requireNonNull;

public class OrderService {
    private final List<String> items;
    OrderService(List<String> items) { this.items = requireNonNull(items); }
}', NULL),
  ('java-package', 'TIP', 3, NULL, '三个常见错误',
   '不要用默认包（不写 package），它无法被其他包导入；包名不要以 java. 开头，会被类加载器拒绝；包之间出现循环依赖说明分层被破坏，应抽出公共模块。', NULL),
  ('java-package', 'LINK', 4, NULL, 'Creating and Using Packages',
   '包的创建、命名约定与目录结构', 'https://docs.oracle.com/javase/tutorial/java/package/index.html'),

  ('java-reflection', 'PARAGRAPH', 1, NULL, NULL,
   '反射在运行期获取类的构造器、字段、方法并调用，是 Spring、MyBatis、Jackson 实现依赖注入与序列化的基础。它绕过编译期检查，代价是性能开销和封装被打破。', NULL),
  ('java-reflection', 'CODE', 2, 'java', '反射创建对象并调用方法',
   'Class<?> type = Class.forName("com.example.User");
Object instance = type.getDeclaredConstructor().newInstance();
Method setter = type.getMethod("setName", String.class);
setter.invoke(instance, "Alice");

// 缓存 Method 对象，避免循环里反复查找
Method cached = type.getMethod("getName");', NULL),
  ('java-reflection', 'TIP', 3, NULL, '把反射关在框架层',
   '反射结果要缓存，别在循环里 getMethod；访问私有成员需 setAccessible(true)，JDK 17 起受模块系统限制，非导出包要 opens 才能反射。业务代码优先依赖接口，反射留给框架。', NULL),
  ('java-reflection', 'LINK', 4, NULL, 'java.lang.reflect 包说明',
   'Field、Method、Constructor 与动态代理', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/lang/reflect/package-summary.html')
) AS v(lesson_slug, block_type, sort_order, language, title, body_md, external_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.lesson_slug
WHERE NOT EXISTS (
  SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = v.sort_order
);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.reflection', '反射与动态代理', 'backend', '运行期获取类型信息与动态调用'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.reflection');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, k.id
FROM (VALUES
  ('java-methods', 'java.oop'),
  ('java-constructors', 'java.oop'),
  ('java-inheritance', 'java.oop'),
  ('java-override-overload', 'java.oop'),
  ('java-polymorphism', 'java.oop'),
  ('java-abstract-class', 'java.oop'),
  ('java-encapsulation', 'java.oop'),
  ('java-interface', 'java.oop'),
  ('java-enum', 'java.oop'),
  ('java-package', 'java.jdk'),
  ('java-reflection', 'java.reflection')
) AS v(slug, code)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.slug
JOIN knowledge_point k ON k.code = v.code
WHERE NOT EXISTS (
  SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = k.id
);
