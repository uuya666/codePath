-- 「JavaScript 语言核心」内容扩充：沿用 V34 / V36 / V37 的教程式结构
-- 概念 → 最小可运行示例 → 逐层解释 → 速查表 → 进阶示例 → 常见错误 → 动手练习。
-- 说明：本脚本整体可重复执行（先按 slug 清空旧块，再重新写入），不影响其他课程。
-- 注意：代码示例刻意不写反斜杠转义，避免 dev 的 H2 与生产的 MySQL 解析结果不一致；
-- 正则统一写成字符类（[0-9] 代替数字元字符），换行用数组 join 或多次打印代替。

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('js-types-equality', 'js-scope-closure', 'js-this-binding',
         'js-array-object', 'js-promise-async', 'js-event-loop')
);

-- ============================================================
-- 第 1 课：类型、转换与相等
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'JavaScript 有 7 种原始类型（string、number、boolean、null、undefined、symbol、bigint）和 1 种引用类型（object），函数和数组都是 object。原始值存在栈上、按值比较，对象存在堆上、按引用比较。真正让人踩坑的不是类型本身，而是自动类型转换：同一个值在不同运算里会变成不同类型，== 又会按一套复杂规则替你做决定。'
FROM lesson WHERE slug = 'js-types-equality';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', 'typeof 与引用比较',
'console.log(typeof "abc");      // "string"
console.log(typeof 42);         // "number"
console.log(typeof true);       // "boolean"
console.log(typeof undefined);  // "undefined"
console.log(typeof null);       // "object"  ← 历史遗留 bug
console.log(typeof Symbol());   // "symbol"
console.log(typeof 10n);        // "bigint"
console.log(typeof []);         // "object"  ← 数组也是对象
console.log(typeof function () {}); // "function"

// 判数组要用 Array.isArray，判 null 要用 === null
console.log(Array.isArray([]));          // true
console.log(null === null);              // true

// 对象按引用比较：长得一样也不算相等
console.log({ a: 1 } === { a: 1 });      // false
const x = { a: 1 };
const y = x;
console.log(x === y);                    // true，指向同一个对象'
FROM lesson WHERE slug = 'js-types-equality';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'两个反直觉的地方要单独记住：typeof null 返回 "object"，这是 1995 年实现时的 bug，因为兼容性一直没修，判空必须写 value === null；数组和普通对象 typeof 都是 "object"，要区分得用 Array.isArray()。另外对象比较的是引用，两个内容相同的字面量永远不相等，这也是 React 里 setState 传新对象才能触发更新的原因。'
FROM lesson WHERE slug = 'js-types-equality';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 4, 'javascript', '隐式转换：加号最危险',
'// 加号：只要有一边是字符串，就变拼接
console.log(1 + "2");        // "12"
console.log(1 + 2 + "3");    // "33"  ← 从左到右算
console.log("1" + 2 + 3);    // "123"

// 其他算术运算符一律转数字
console.log("6" - 1);        // 5
console.log("6" * "2");      // 12
console.log(true + 1);       // 2

// 转布尔：只有 7 个假值
console.log(Boolean(0), Boolean(""), Boolean(null), Boolean(undefined),
            Boolean(NaN), Boolean(false), Boolean(0n));

// 对象转原始值会调用 valueOf / toString
console.log([] + []);        // ""
console.log([] + {});        // "[object Object]"
console.log([1, 2] + 1);     // "1,21"'
FROM lesson WHERE slug = 'js-types-equality';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '三种相等怎么选',
'| 运算符 | 规则 | 建议 |
| --- | --- | --- |
| == | 先做类型转换再比较，规则复杂 | 只在 value == null 判空时用 |
| === | 类型和值都相同才为 true | 默认一律用它 |
| Object.is | 类似 ===，但 NaN 等于自身、+0 不等于 -0 | 判 NaN、判 -0 时用 |

几个经典结果：null == undefined 为 true；0 == "" 为 true；0 == false 为 true；[] == false 为 true；NaN == NaN 为 false。'
FROM lesson WHERE slug = 'js-types-equality';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'javascript', '数字的三个经典坑',
'// 1. 浮点误差：二进制表示不了 0.1
console.log(0.1 + 0.2);                  // 0.30000000000000004
console.log(0.1 + 0.2 === 0.3);          // false
console.log(Math.abs(0.1 + 0.2 - 0.3) < 1e-9);  // 正确写法

// 2. NaN 不等于自己
console.log(NaN === NaN);                // false
console.log(Number.isNaN(NaN));          // true
console.log(isNaN("abc"));               // true  ← 会先转数字，别用

// 3. parseInt 一定要给基数，金额用整数分或 BigInt
console.log(parseInt("08"));             // 8（现代引擎已按十进制，但仍建议写明基数）
console.log(parseInt("08", 10));         // 8
console.log(Number("12px"));             // NaN，比 parseInt 更严格

// 金额建议：用「分」做整数运算，或用 BigInt
const total = 1990 + 5990;
console.log((total / 100).toFixed(2));   // "79.80"'
FROM lesson WHERE slug = 'js-types-equality';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '类型相关的四个高频错误',
'① 用 == 比较：0 == "" 和 0 == false 都为 true，条件判断里会放进不该放的数据。② NaN 判等：用 === 永远为 false，必须用 Number.isNaN。③ 金额用浮点：0.1 + 0.2 不等于 0.3，累加多次就对不上账，要用整数分或 decimal 库。④ 数组排序前忘了转数字：默认按字符串排序，[10, 9, 100] 会排成 [10, 100, 9]。'
FROM lesson WHERE slug = 'js-types-equality';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 用控制台依次执行 [] == false、"" == 0、"0" == false，先猜结果再验证，把每条的实际值和原因写下来。② 写一个 equals(a, b) 函数，要求 NaN 视为相等、0 与 -0 视为不相等，用 Object.is 实现。③ 把 19.99 元累加 1000 次，分别用浮点和整数分实现，对比最终结果差多少。'
FROM lesson WHERE slug = 'js-types-equality';

-- ============================================================
-- 第 2 课：作用域、提升与闭包
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'JavaScript 用的是词法作用域：一个变量能被谁访问，在代码写下来的位置就决定了，跟调用位置无关。var 声明的变量属于最近的函数作用域，let / const 属于最近的块（花括号）。「提升」是引擎在执行前先把声明登记好的结果，var 提升后值是 undefined，let / const 虽然也提升，但进入作用域后到声明语句之间是暂时性死区，访问直接报错。'
FROM lesson WHERE slug = 'js-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '提升与暂时性死区',
'console.log(a);      // undefined  ← var 提升，但没赋值
var a = 1;

// console.log(b);   // ReferenceError: Cannot access before initialization
let b = 2;

sayHi();             // 可以调用，函数声明整体提升
function sayHi() {
  console.log("hi");
}

// sayBye();         // TypeError: sayBye is not a function（表达式只提升变量名）
var sayBye = function () {
  console.log("bye");
};

// 块作用域：let 出了花括号就不存在
{
  let inner = "只在块内";
  console.log(inner);
}
// console.log(inner);  // ReferenceError'
FROM lesson WHERE slug = 'js-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'注意函数声明和函数表达式的区别：前者整体提升，写在调用之后也能用；后者只提升变量名，赋值发生在执行到那一行时，提前调用会得到 undefined is not a function。暂时性死区的意义是把「用了还没初始化的变量」这种错误从「得到 undefined 悄悄跑偏」变成「立即报错」，所以新代码一律用 let / const。'
FROM lesson WHERE slug = 'js-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 4, 'javascript', '闭包：函数记住它出生的地方',
'// 1. 计数器：count 被闭包保护，外部改不到
function createCounter() {
  let count = 0;
  return {
    inc: () => ++count,
    get: () => count,
  };
}
const c = createCounter();
c.inc();
c.inc();
console.log(c.get());     // 2
// console.log(c.count);  // undefined，外部无法直接访问

// 2. 模块私有状态：只暴露接口
const store = (() => {
  const data = new Map();
  return {
    set: (k, v) => data.set(k, v),
    get: (k) => data.get(k),
    size: () => data.size,
  };
})();

// 3. 经典坑：var 在循环里共享同一个变量
for (var i = 0; i < 3; i++) {
  setTimeout(() => console.log("var:", i));   // 3 3 3
}
for (let j = 0; j < 3; j++) {
  setTimeout(() => console.log("let:", j));   // 0 1 2
}'
FROM lesson WHERE slug = 'js-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, 'var / let / const 对照',
'| 维度 | var | let | const |
| --- | --- | --- | --- |
| 作用域 | 函数作用域 | 块作用域 | 块作用域 |
| 重复声明 | 允许，后者覆盖 | 报错 | 报错 |
| 提升后初值 | undefined | 暂时性死区 | 暂时性死区 |
| 挂到全局对象 | 是（浏览器里是 window） | 否 | 否 |
| 能否重新赋值 | 能 | 能 | 不能（对象内部属性仍可改） |
| 建议 | 只在老代码里见到 | 需要重新赋值时用 | 默认用它 |'
FROM lesson WHERE slug = 'js-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'javascript', '闭包的实用形态：节流与缓存',
'// 节流：闭包保存上一次执行时间
function throttle(fn, wait) {
  let last = 0;
  return function (...args) {
    const now = Date.now();
    if (now - last >= wait) {
      last = now;
      fn.apply(this, args);      // 保留调用者的 this
    }
  };
}

const onScroll = throttle(() => console.log("scroll"), 200);
// window.addEventListener("scroll", onScroll);

// 记忆化：闭包保存计算结果
function memoize(fn) {
  const cache = new Map();
  return function (n) {
    if (cache.has(n)) return cache.get(n);
    const value = fn(n);
    cache.set(n, value);
    return value;
  };
}
const fib = memoize((n) => (n <= 1 ? n : fib(n - 1) + fib(n - 2)));
console.log(fib(40));      // 不加缓存会算很久'
FROM lesson WHERE slug = 'js-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '作用域与闭包的四个坑',
'① 在暂时性死区里访问：在 let 声明之前使用同名变量会直接 ReferenceError，不是 undefined。② 循环里用 var 配异步：所有回调共享同一个 i，最后都打印终值；改用 let 或立刻复制一份值。③ 闭包持有大对象导致内存不释放：闭包引用的变量不会被回收，长生命周期的回调里不要顺手捕获大数组。④ 在循环里创建闭包却忘了清理监听：事件监听器、定时器要成对移除，否则页面越用越卡。'
FROM lesson WHERE slug = 'js-scope-closure';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 写一个 once(fn) 高阶函数，要求无论调用多少次，fn 只执行一次并缓存结果，用闭包实现。② 把上面 var 循环的例子改成用 IIFE 也能输出 0 1 2，体会「用函数作用域模拟块作用域」的写法。③ 写一个带过期时间的缓存 createCache(ttl)，验证过期后重新计算。'
FROM lesson WHERE slug = 'js-scope-closure';

-- ============================================================
-- 第 3 课：this 与四种绑定
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'this 的值由「怎么调用」决定，而不是「在哪定义」。判定顺序记一条就够：先看是不是 new 调用，再看是不是 call / apply / bind 显式指定，再看是不是作为对象的方法调用（obj.fn()），最后才是默认绑定（严格模式是 undefined，非严格是全局对象）。箭头函数不参与这套规则，它没有自己的 this，取的是外层作用域的 this。'
FROM lesson WHERE slug = 'js-this-binding';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '四种绑定各来一遍',
'function show() {
  console.log(this && this.name);
}

// 1. 默认绑定：独立调用，非严格模式下 this 是全局对象
var name = "全局";
show();                                  // 全局

// 2. 隐式绑定：作为对象方法调用，this 是那个对象
const user = { name: "张三", show };
user.show();                             // 张三

// 3. 显式绑定：call / apply / bind
const other = { name: "李四" };
show.call(other);                        // 李四
show.apply(other);                       // 李四
const bound = show.bind(other);
bound();                                 // 李四

// 4. new 绑定：this 指向新创建的对象
function Person(name) {
  this.name = name;
}
const p = new Person("王五");
console.log(p.name);                     // 王五'
FROM lesson WHERE slug = 'js-this-binding';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'最常见的失手是「隐式绑定丢失」：把对象方法赋给变量、或者当回调传出去之后，调用形式就变成了独立调用，this 不再是原来的对象。setTimeout(obj.method, 100) 和 const fn = obj.method; fn() 都会丢 this。解决办法是 bind 一下，或者改成箭头函数包一层。另一种情况是箭头函数被误当成方法：const obj = { name: "x", getName: () => this.name } 里的 this 指向外层，拿不到 obj.name。'
FROM lesson WHERE slug = 'js-this-binding';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '判定顺序与结果',
'| 优先级 | 调用形式 | this 指向 |
| --- | --- | --- |
| 1（最高） | new Fn() | 新创建的对象 |
| 2 | fn.call(obj) / apply / bind | 传入的 obj |
| 3 | obj.fn() | obj 本身 |
| 4（最低） | fn() | 严格模式 undefined，否则全局对象 |
| 特例 | 箭头函数 | 外层作用域的 this，且无法更改 |
| 特例 | DOM 事件回调 | 绑定事件的元素（普通函数时） |'
FROM lesson WHERE slug = 'js-this-binding';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'javascript', '三种典型修法',
'const timer = {
  seconds: 0,
  startBroken() {
    setInterval(function () {
      this.seconds++;          // this 是 Timeout 对象，不是 timer
    }, 1000);
  },
  startBind() {
    setInterval(function () {
      this.seconds++;
    }.bind(this), 1000);       // 修法一：bind
  },
  startArrow() {
    setInterval(() => {
      this.seconds++;          // 修法二：箭头函数继承外层 this
    }, 1000);
  },
};

class Button {
  constructor(el) {
    this.text = "提交";
    el.addEventListener("click", this.onClick.bind(this));   // 修法三：绑定时绑死
  }
  onClick() {
    console.log(this.text);
  }
}'
FROM lesson WHERE slug = 'js-this-binding';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, 'this 的四个陷阱',
'① 把方法当回调传出去：obj.method 单独使用就丢了 this，要么 bind，要么箭头包一层。② 用箭头函数定义对象方法或类方法：箭头函数没有自己的 this，拿不到实例属性。③ 在 call 里传 null：非严格模式会回落到全局对象，严格模式下才是 null，行为不一致，显式传对象更安全。④ 用 var self = this 自我安慰：能跑但不是好习惯，箭头函数和 bind 更清楚，也不会踩到嵌套函数的坑。'
FROM lesson WHERE slug = 'js-this-binding';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 写一个对象，方法里用 setTimeout 打印 this.name，先用普通函数复现丢失，再用箭头函数和 bind 各修一次。② 用 call 让一个没有 name 属性的函数打印另一个对象的名字，再改成 bind 生成一个新函数反复调用。③ 写一个类，把方法直接作为事件回调传出去，观察报错并修复。'
FROM lesson WHERE slug = 'js-this-binding';

-- ============================================================
-- 第 4 课：数组与对象的常用方法
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'数组方法可以按「会不会改原数组」分成两组。map / filter / slice / concat 返回新数组，原数组不动；push / pop / splice / sort / reverse 直接改原数组。业务代码里优先用不改原数组的那一组，配合链式调用把「筛选 → 变换 → 汇总」写成一条流水线，比一堆 for 循环加临时变量清楚得多。'
FROM lesson WHERE slug = 'js-array-object';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '一条数据处理流水线',
'const orders = [
  { id: 1, user: "张三", amount: 199, status: "PAID" },
  { id: 2, user: "李四", amount: 89, status: "CANCELLED" },
  { id: 3, user: "张三", amount: 59, status: "PAID" },
  { id: 4, user: "王五", amount: 899, status: "PAID" },
];

const summary = orders
  .filter((o) => o.status === "PAID")                 // 只留已支付
  .map((o) => ({ ...o, amount: o.amount * 100 }))     // 元转分
  .reduce((acc, o) => {
    acc[o.user] = (acc[o.user] || 0) + o.amount;
    return acc;
  }, {});

console.log(summary);
// { 张三: 25800, 王五: 89900 }

// 找一条 vs 找多条
const first = orders.find((o) => o.amount > 100);     // 第一条，找不到是 undefined
const all = orders.filter((o) => o.amount > 100);     // 所有匹配，找不到是 []

// 存在性判断
console.log(orders.some((o) => o.status === "CANCELLED"));   // true
console.log(orders.every((o) => o.amount > 0));              // true'
FROM lesson WHERE slug = 'js-array-object';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'reduce 是最容易被低估的方法：它的第一个参数是「累加器」，第二个是当前元素，第三个是索引，第四个是原数组，最后那个参数是累加器初值。不传初值时，第一次迭代直接用第一个元素当累加器，空数组会直接抛错，所以养成写初值的习惯。sort 默认把元素转成字符串比较，排数字必须传比较函数，而且它会改原数组，不想改就先 slice() 一份。'
FROM lesson WHERE slug = 'js-array-object';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常用数组方法速查',
'| 方法 | 作用 | 是否改原数组 | 返回 |
| --- | --- | --- | --- |
| map | 逐个变换 | 否 | 新数组，长度不变 |
| filter | 按条件筛选 | 否 | 新数组 |
| reduce | 汇总成一个值 | 否 | 任意类型 |
| find / findIndex | 找第一个匹配 | 否 | 元素 / 下标，找不到是 undefined / -1 |
| some / every | 任一 / 全部满足 | 否 | 布尔 |
| sort | 排序 | 是 | 原数组（已排序） |
| slice | 截取片段 | 否 | 新数组 |
| splice | 增删改 | 是 | 被删除的元素 |
| concat / flat | 拼接 / 拍平 | 否 | 新数组 |
| includes / indexOf | 是否包含 | 否 | 布尔 / 下标 |
| forEach | 遍历执行副作用 | 否 | undefined，无法 break |'
FROM lesson WHERE slug = 'js-array-object';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'javascript', '对象方法与深浅拷贝',
'const user = { id: 1, name: "张三", tags: ["vip"] };

console.log(Object.keys(user));      // ["id", "name", "tags"]
console.log(Object.values(user));    // [1, "张三", ["vip"]]
console.log(Object.entries(user));   // [["id",1], ["name","张三"], ["tags",["vip"]]]

// 键值对反转：配置表常用
const config = Object.fromEntries(
  Object.entries({ a: 1, b: 2 }).map(([k, v]) => [k, v * 10])
);
console.log(config);                 // { a: 10, b: 20 }

// 浅拷贝：嵌套对象还是同一个引用
const shallow = { ...user };
shallow.tags.push("svip");
console.log(user.tags);              // ["vip", "svip"]  ← 原对象被改了

// 深拷贝：现代浏览器和 Node 17+ 都有
const deep = structuredClone(user);
deep.tags.push("black");
console.log(user.tags);              // 不受影响

// 冻结：防止被改（只冻结第一层）
Object.freeze(user);
user.name = "李四";
console.log(user.name);              // 仍是 张三（严格模式会抛错）'
FROM lesson WHERE slug = 'js-array-object';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '数组与对象的四个坑',
'① 数字排序不传比较函数：[10, 9, 100].sort() 得到 [10, 100, 9]，因为按字符串比。② 以为 forEach 能 break：它没有中途退出的能力，需要提前结束就用 for...of 或 some。③ map 里漏写 return：得到一堆 undefined，还不报错。④ 展开运算符当深拷贝：{ ...obj } 只复制第一层，嵌套对象仍然共享引用，改一个两处都变。'
FROM lesson WHERE slug = 'js-array-object';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 reduce 把订单数组按用户分组，得到 { 张三: [...], 李四: [...] }。② 把 [3, 10, 2] 分别用默认 sort 和比较函数排一次，解释差异。③ 写一个 groupBy(list, keyFn) 工具函数，再用它统计每个状态的订单数量。'
FROM lesson WHERE slug = 'js-array-object';

-- ============================================================
-- 第 5 课：回调、Promise 与 async/await
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'异步代码的写法经历了三代：回调把后续逻辑塞进参数里，嵌套几层就变成「回调地狱」；Promise 把结果变成对象，可以用 then 串起来；async/await 再把 then 换成同步写法，用 try/catch 处理错误。三者本质是同一个东西，async 函数一定返回 Promise，await 只是「等这个 Promise 落定」的语法糖。'
FROM lesson WHERE slug = 'js-promise-async';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '同一个任务，三代写法',
'// 假设有三个返回 Promise 的函数
// readConfig() → 配置对象
// fetchUser(id) → 用户对象
// saveResult(data) → 保存结果

// 1. 回调
readConfig(function (err, cfg) {
  if (err) return handle(err);
  fetchUser(cfg.userId, function (err2, user) {
    if (err2) return handle(err2);
    saveResult(user, function (err3) {
      if (err3) return handle(err3);
      console.log("done");
    });
  });
});

// 2. Promise 链
readConfig()
  .then((cfg) => fetchUser(cfg.userId))
  .then((user) => saveResult(user))
  .then(() => console.log("done"))
  .catch(handle);

// 3. async/await
async function run() {
  try {
    const cfg = await readConfig();
    const user = await fetchUser(cfg.userId);
    await saveResult(user);
    console.log("done");
  } catch (err) {
    handle(err);
  }
}'
FROM lesson WHERE slug = 'js-promise-async';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'Promise 有三个状态：pending、fulfilled、rejected，一旦落定就不能再变。then 会返回一个新的 Promise，所以能无限串联；回调里返回值会被包成 Promise，抛错则直接跳到后面的 catch。await 只能写在 async 函数（或模块顶层）里，它会把后续代码挂到这个 Promise 的 then 上，因此 await 之后的代码一定是异步执行的 —— 这正是事件循环那一课讲微任务的原因。'
FROM lesson WHERE slug = 'js-promise-async';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'Promise 静态方法速查',
'| 方法 | 结果 | 使用场景 |
| --- | --- | --- |
| Promise.resolve(v) | 立即成功的 Promise | 统一返回值类型 |
| Promise.reject(e) | 立即失败的 Promise | 测试、提前返回错误 |
| Promise.all | 全成功才成功，任一失败立刻失败 | 依赖都成功的并发请求 |
| Promise.allSettled | 等全部结束，逐项给状态 | 批量任务，允许部分失败 |
| Promise.race | 最先落定的那个说了算 | 超时控制 |
| Promise.any | 最先成功的说了算，全失败才失败 | 多源容灾 |

并发写法：const list = await Promise.all(ids.map((id) => fetchUser(id)))。'
FROM lesson WHERE slug = 'js-promise-async';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'javascript', '串行、并发与超时',
'// 串行：一个等一个，总耗时相加
async function serial(ids) {
  const out = [];
  for (const id of ids) {
    out.push(await fetchUser(id));      // for...of 才能正确 await
  }
  return out;
}

// 并发：同时发出去，总耗时取最慢的那个
async function parallel(ids) {
  return Promise.all(ids.map((id) => fetchUser(id)));
}

// 允许部分失败：不因为一个失败丢掉全部结果
async function tolerant(ids) {
  const results = await Promise.allSettled(ids.map((id) => fetchUser(id)));
  return results
    .filter((r) => r.status === "fulfilled")
    .map((r) => r.value);
}

// 超时：race 一个定时器进去
function withTimeout(promise, ms) {
  return Promise.race([
    promise,
    new Promise((_, reject) =>
      setTimeout(() => reject(new Error("timeout")), ms)
    ),
  ]);
}'
FROM lesson WHERE slug = 'js-promise-async';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '异步写法的四个错误',
'① 在 forEach 里 await：forEach 不等待回调，循环瞬间结束，后面的代码先跑。② 忘记 return：在 then 或 async 函数里漏掉 return，外层拿不到值，链就断了。③ 用 new Promise 包已有 Promise：const p = new Promise((res) => res(fetchUser(1))) 属于多此一举，还会吞掉 rejection。④ catch 位置放错：把 catch 写在链中间会截断后续 then，只处理它前面的错误。'
FROM lesson WHERE slug = 'js-promise-async';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 Promise.all 并发请求 3 个地址，再用 for...of 串行请求一次，用 console.time 对比耗时。② 写一个 runWithLimit(tasks, n)，最多 n 个并发执行，返回全部结果。③ 把一个必然失败的请求放进 allSettled，统计成功和失败的数量，确认失败的不会中断整体流程。'
FROM lesson WHERE slug = 'js-promise-async';

-- ============================================================
-- 第 6 课：ESM 与事件循环
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'浏览器的事件循环和 Node 不完全一样：它每执行完一个宏任务就清空微任务队列，然后判断要不要渲染一帧（requestAnimationFrame 就在这一步之前跑），再进入下一个宏任务。ESM 则是模块加载标准：import 是静态声明，浏览器在解析阶段就能把依赖图建好并发起请求，所以比 CommonJS 的运行时同步加载更适合浏览器。'
FROM lesson WHERE slug = 'js-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'javascript', '宏任务与微任务的顺序',
'console.log("1 script 开始");

setTimeout(() => console.log("5 setTimeout"), 0);

Promise.resolve()
  .then(() => console.log("3 微任务 1"))
  .then(() => console.log("4 微任务 2"));

queueMicrotask(() => console.log("3.5 queueMicrotask"));

console.log("2 script 结束");

// 输出顺序：1 → 2 → 3 → 3.5 → 4 → 5
// 要点：同步代码先跑完；微任务按入队顺序清空；每轮宏任务之间清空微任务'
FROM lesson WHERE slug = 'js-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'宏任务包括 setTimeout、setInterval、I/O、用户事件的回调；微任务包括 Promise.then、queueMicrotask、MutationObserver。关键规则是「一个宏任务执行完，就把微任务队列彻底清空」，如果微任务里又产生微任务，会继续在同一轮清完 —— 所以在微任务里写递归会饿死渲染，页面直接卡住。await 之后的代码本质就是挂在 then 上的微任务，这就是为什么它总比同步代码晚、比定时器早。'
FROM lesson WHERE slug = 'js-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 4, 'html', 'ESM 模块的两种用法',
'<!-- index.html：type="module" 自带 defer 语义，等文档解析完再执行 -->
<script type="module" src="./main.js"></script>

<!-- main.js：静态导入，浏览器会先加载依赖再执行 -->
<!-- import { formatPrice } from "./utils.js"; -->

<!-- 动态导入：需要时再加载，返回 Promise -->
<script type="module">
  document.querySelector("#open").addEventListener("click", async () => {
    const { openEditor } = await import("./editor.js");
    openEditor();
  });
</script>

<!-- 模块作用域是独立的，不会污染 window -->
<script type="module">
  const secret = 42;            // 外部访问不到
  export { secret };
</script>'
FROM lesson WHERE slug = 'js-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '四种脚本加载方式',
'| 写法 | 下载 | 执行时机 | 顺序 |
| --- | --- | --- | --- |
| script | 阻塞解析 | 下载完立即执行 | 按标签顺序 |
| script defer | 并行下载 | 文档解析完后执行 | 保序 |
| script async | 并行下载 | 下载完立即执行 | 不保证顺序 |
| script type="module" | 并行下载 | 文档解析完后执行 | 保序，默认严格模式 |

模块还有两条硬规则：必须通过 http(s) 访问（file:// 会被 CORS 拦住），路径必须写完整扩展名。'
FROM lesson WHERE slug = 'js-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '事件循环与模块的四个坑',
'① 在微任务里写死循环：while 里 await 一个已 resolve 的 Promise，渲染永远等不到，页面直接假死。② 用 setTimeout 修正「DOM 还没更新」：数据变更后的 DOM 更新时机和定时器无关，应该在 nextTick 或 requestAnimationFrame 里读。③ 直接双击打开 HTML 用模块：file:// 协议下浏览器会拒绝加载模块，必须起一个本地服务器。④ import 路径省略扩展名：浏览器不会猜，必须写 ./utils.js，这一点和打包工具的行为不同。'
FROM lesson WHERE slug = 'js-event-loop';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把上面的微任务例子跑一遍，试着在最后一个 then 里再塞一个 Promise.resolve().then，观察它排在哪里。② 写一个页面，用 requestAnimationFrame 和 setTimeout 各驱动一次动画，观察哪个更平滑。③ 用动态 import 把一个大组件改成点击后才加载，在 Network 面板确认它是按需请求的。'
FROM lesson WHERE slug = 'js-event-loop';

-- 内容版本号同步
UPDATE lesson
SET content_version = '0.2.0'
WHERE slug IN ('js-types-equality', 'js-scope-closure', 'js-this-binding',
               'js-array-object', 'js-promise-async', 'js-event-loop');
