-- 「MySQL 数据库入门」内容扩充：把每节课从 3 个内容块（段落 / 代码 / 提示）扩成
-- 「概念 → 最小可运行示例 → 逐段解释 → 速查表 → 进阶示例 → 常见错误 → 练习」的教程结构，
-- 与 V34 的 Python 入门保持同一套组织方式：先给能跑的 SQL，再解释为什么，最后指出新手常踩的坑。
-- 说明：本脚本整体可重复执行（先按 slug 清空旧块，再重新写入），不会影响其他课程的内容。

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('mysql-table-design', 'mysql-select-basics', 'mysql-join-aggregate',
         'mysql-transaction', 'mysql-user-grant', 'mysql-backup-export')
);

-- ============================================================
-- 第 1 课：建表：主键、约束与类型选择
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'建表是数据库设计里最不该返工的一步。列类型一旦定错，后面要么长期忍受精度丢失，要么在数据长起来之后做一次锁表迁移。这一课从一个能直接执行的建表语句出发，把主键、约束、类型选择逐个拆开，最后给出新手最常踩的几个坑。'
FROM lesson WHERE slug = 'mysql-table-design';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '一张能直接跑的表',
'CREATE TABLE book (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT ''主键'',
  isbn       CHAR(13)        NOT NULL COMMENT ''ISBN-13，定长 13 位'',
  title      VARCHAR(120)    NOT NULL COMMENT ''书名'',
  author     VARCHAR(60)     NOT NULL DEFAULT ''佚名'',
  price      DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT ''定价，定点数'',
  stock      INT UNSIGNED    NOT NULL DEFAULT 0,
  status     TINYINT         NOT NULL DEFAULT 1 COMMENT ''1 在售，0 下架'',
  created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP
                             ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_isbn (isbn),
  KEY idx_title_author (title, author)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO book (isbn, title, author, price, stock)
VALUES (''9787115428028'', ''MySQL 必知必会'', ''Ben Forta'', 49.00, 30);

SELECT id, title, price, created_at FROM book;

SHOW CREATE TABLE book;
DESC book;'
FROM lesson WHERE slug = 'mysql-table-design';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'这段 DDL 里有五个决定值得停下来看。第一，主键用 BIGINT UNSIGNED AUTO_INCREMENT：8 字节、单调递增，插入永远追加在 B+ 树尾部，不会像 UUID 那样把页写散。第二，isbn 用 CHAR(13) 而不是 VARCHAR，定长字段不存长度前缀，比较也更快。第三，price 用 DECIMAL(10,2)：MySQL 的 DECIMAL 是定点存储，49.00 就是 49.00，而 FLOAT 存 0.1 只能存一个近似值。第四，created_at 和 updated_at 交给数据库默认值，应用层就少一处漏写的机会。第五，CHARSET 必须是 utf8mb4 —— MySQL 里的 utf8 是最多 3 字节的老字符集，用户昵称里带个 emoji 直接写不进去。'
FROM lesson WHERE slug = 'mysql-table-design';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '类型选择速查',
'| 需求 | 推荐类型 | 理由 |
| --- | --- | --- |
| 主键 | BIGINT UNSIGNED AUTO_INCREMENT | 定长 8 字节，递增插入不分裂页 |
| 短业务编码 | CHAR(n) | 定长，如 ISBN、国家码、MD5 |
| 变长文本 | VARCHAR(n) | n 按真实最大长度给，别一律 255 |
| 金额 | DECIMAL(12,2) | 定点数，无二进制浮点误差 |
| 时间点 | DATETIME | 8 字节，存字面值，不受时区影响 |
| 创建 / 更新时间 | DATETIME DEFAULT CURRENT_TIMESTAMP | 由数据库兜底，应用不用管 |
| 布尔 | TINYINT | MySQL 没有真正的 BOOL，BOOL 是 TINYINT(1) 的别名 |
| 枚举 | TINYINT + 字典表 | 改枚举值不用 ALTER TABLE |
| 长正文 | TEXT / LONGTEXT | 单独存放，避免拖慢主表扫描 |
| 半结构化数据 | JSON | 适合属性不定，但不要拿它当主要查询条件 |'
FROM lesson WHERE slug = 'mysql-table-design';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'sql', '约束与索引的写法',
'-- 检查约束（MySQL 8.0.16 起真正生效，之前只是语法上被忽略）
ALTER TABLE book
  ADD CONSTRAINT ck_price CHECK (price >= 0),
  ADD CONSTRAINT ck_stock CHECK (stock >= 0);

-- 外键：订单明细必须指向存在的订单和存在的书
-- （orders 表在「JOIN 与聚合」一课里创建，这里假设它已存在）
CREATE TABLE order_item (
  id       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  book_id  BIGINT UNSIGNED NOT NULL,
  qty      INT NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  KEY idx_order (order_id),
  CONSTRAINT fk_item_order FOREIGN KEY (order_id)
    REFERENCES orders (id) ON DELETE CASCADE,
  CONSTRAINT fk_item_book FOREIGN KEY (book_id)
    REFERENCES book (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 反例：用 FLOAT 存金额，累加之后对不上账
CREATE TABLE bad_money (amount FLOAT);
INSERT INTO bad_money VALUES (0.1);
SELECT SUM(amount) FROM bad_money;   -- 0.10000000149011612'
FROM lesson WHERE slug = 'mysql-table-design';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '新手最容易踩的五个坑',
'① utf8 在 MySQL 里是「最多 3 字节」的老字符集，存 emoji 会报 Incorrect string value，建库建表统一 utf8mb4。② TIMESTAMP 只能表示 1970–2038，并且会随时区转换，业务时间一律用 DATETIME。③ 索引不是越多越好，每个二级索引都要跟着写入维护，只为真实查询建索引。④ 能 NOT NULL DEFAULT 0 就别允许 NULL：NULL 参与算术和比较都会变成「未知」，COUNT(col) 也会把它漏掉。⑤ VARCHAR(255) 不是万能值，utf8mb4 下单列索引最长 3072 字节，复合索引很容易超限。'
FROM lesson WHERE slug = 'mysql-table-design';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 给 order_item 设计联合索引，让「按订单查明细」和「按商品统计销量」两类查询都能命中。② 用 SHOW INDEX FROM book 看索引顺序，再把查询改成只给 author，用 EXPLAIN 观察 type 从 ref 变成什么。③ 建一张用 FLOAT 存金额的表，把 0.1 插入 1000 次后求和，和 DECIMAL 版本对比，把差异记录到笔记里。'
FROM lesson WHERE slug = 'mysql-table-design';

-- ============================================================
-- 第 2 课：SELECT、WHERE 与排序分页
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'写 SELECT 之前先记住它的逻辑执行顺序：FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT。这个顺序解释了很多「为什么」：为什么 WHERE 里不能引用 SELECT 起的别名，为什么 HAVING 能过滤聚合结果，为什么 LIMIT 不写 ORDER BY 时结果会飘。'
FROM lesson WHERE slug = 'mysql-select-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '先造一点数据',
'DROP TABLE IF EXISTS product;
CREATE TABLE product (
  id       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name     VARCHAR(60)   NOT NULL,
  category VARCHAR(20)   NOT NULL,
  price    DECIMAL(10,2) NOT NULL,
  stock    INT           NOT NULL DEFAULT 0,
  on_sale  TINYINT       NOT NULL DEFAULT 1,
  discount DECIMAL(5,2)  NULL COMMENT ''折扣，NULL 表示不参与活动'',
  PRIMARY KEY (id),
  KEY idx_cat_sale_price (category, on_sale, price)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO product (name, category, price, stock, on_sale) VALUES
  (''机械键盘'',     ''外设'',  399.00,  12, 1),
  (''无线鼠标'',     ''外设'',  129.00,   0, 1),
  (''27 寸显示器'',  ''显示'', 1899.00,   5, 1),
  (''HDMI 线'',      ''配件'',   39.90, 100, 0),
  (''笔记本支架'',   ''配件'',   89.00,  30, 1);'
FROM lesson WHERE slug = 'mysql-select-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 3, 'sql', '五种最常见的写法',
'-- 1. 等值 + 范围 + 排序
SELECT id, name, price
FROM product
WHERE category = ''外设'' AND on_sale = 1 AND stock > 0
ORDER BY price DESC;

-- 2. 模糊匹配
SELECT name FROM product WHERE name LIKE ''%键盘%'';

-- 3. 区间与集合
SELECT name, price FROM product
WHERE price BETWEEN 50 AND 500
  AND category IN (''外设'', ''配件'');

-- 4. NULL 只能用 IS NULL 判断：discount 为 NULL 表示不参与活动
SELECT name FROM product WHERE discount IS NULL;

-- 5. 排序分页：排序键要能唯一确定顺序
SELECT id, name, price FROM product
ORDER BY price DESC, id DESC
LIMIT 10 OFFSET 0;'
FROM lesson WHERE slug = 'mysql-select-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 4, NULL, NULL,
'第 1 条的两个等值条件正好是联合索引 idx_cat_sale_price 的前两列，price 又是第三列，所以既不用回表找排序键，也不用额外排序。第 4 条是新手最容易翻车的地方：任何值和 NULL 比较的结果都是 NULL（既不真也不假），所以 WHERE stock = NULL 和 WHERE stock != 0 都拿不到你想要的行。第 5 条的关键是 ORDER BY 后面补上 id —— 价格相同的两行在两次查询里顺序可能不同，缺了唯一列，翻页就会重复或漏行。'
FROM lesson WHERE slug = 'mysql-select-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, 'WHERE 条件速查',
'| 写法 | 含义 | 注意 |
| --- | --- | --- |
| col = v | 等值匹配 | 两侧类型要一致，否则隐式转换会让索引失效 |
| col <> v | 不等于 | 选择性差，通常走全表扫描 |
| col BETWEEN a AND b | 闭区间 | 两端都包含 |
| col IN (a, b, c) | 集合 | 列表太长会退化成逐行比较 |
| col LIKE ''abc%'' | 前缀匹配 | 能走索引 |
| col LIKE ''%abc%'' | 包含匹配 | 走不了索引，大表改用全文索引 |
| col IS NULL | 空值判断 | = NULL 恒不成立 |
| col <=> NULL | 空值安全等于 | 等价于 = 但能匹配 NULL |
| EXISTS (子查询) | 存在性判断 | 比 IN 更稳，NULL 不影响语义 |'
FROM lesson WHERE slug = 'mysql-select-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'sql', '深分页的两种解法',
'-- 慢：先扫出 100020 行，再丢掉前 100000 行
SELECT * FROM product ORDER BY id LIMIT 100000, 20;

-- 快 1：游标法，记住上一页最后一个 id（要求排序键单调）
SELECT id, name FROM product
WHERE id > 100000
ORDER BY id
LIMIT 20;

-- 快 2：延迟关联，先在索引上翻页拿到主键，再回表取字段
SELECT p.id, p.name, p.price
FROM product p
JOIN (SELECT id FROM product ORDER BY id LIMIT 100000, 20) t
  ON t.id = p.id
ORDER BY p.id;'
FROM lesson WHERE slug = 'mysql-select-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '把慢查询挡在写法上',
'① SELECT * 会把大字段一起读出来，还会让覆盖索引失效，只取需要的列。② 隐式类型转换是索引杀手：user_id 是 BIGINT 时写 WHERE user_id = ''123''，MySQL 会把列转成字符串逐行比较。③ LIMIT 不配 ORDER BY，返回顺序由存储引擎决定，加了索引、删了数据都可能变。④ 别在索引列上做运算：WHERE DATE(created_at) = ''2026-11-30'' 用不上索引，改成 >= 当天零点 AND < 次日零点。⑤ COUNT(*) 和 COUNT(1) 一样快，COUNT(col) 会跳过 NULL，语义不同别混用。'
FROM lesson WHERE slug = 'mysql-select-basics';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 用 EXPLAIN 分别执行上面两条深分页语句，看 rows 和 type 的差别，把结论写下来。② 写一条查询：取每个分类里价格最高的那本书，先用 ORDER BY + 子查询实现，再用窗口函数 ROW_NUMBER() 实现，比较可读性。③ 造 10 万行数据（可以用存储过程循环插入），实测 LIMIT 100000, 20 与游标法的耗时差距。'
FROM lesson WHERE slug = 'mysql-select-basics';

-- ============================================================
-- 第 3 课：JOIN 与聚合
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'两张表按条件拼在一起，逻辑上就是先做笛卡尔积再筛掉不匹配的行。JOIN 的性能几乎全部取决于两件事：谁当驱动表、被驱动表的关联列上有没有索引。而 INNER JOIN 与 LEFT JOIN 的语义差别，直接决定了统计报表里的数字对不对。'
FROM lesson WHERE slug = 'mysql-join-aggregate';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '两张表与示例数据',
'DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(40) NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE orders (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id    BIGINT UNSIGNED NOT NULL,
  amount     DECIMAL(12,2) NOT NULL,
  status     VARCHAR(16) NOT NULL DEFAULT ''CREATED'',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_user_created (user_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO users (name) VALUES (''张三''), (''李四''), (''王五'');

INSERT INTO orders (user_id, amount, status) VALUES
  (1, 199.00, ''PAID''),
  (1,  59.90, ''PAID''),
  (2, 899.00, ''CREATED''),
  (2,  39.00, ''CANCELLED'');'
FROM lesson WHERE slug = 'mysql-join-aggregate';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 3, 'sql', 'INNER JOIN 与 LEFT JOIN 的差别',
'-- INNER JOIN：只留两边都匹配的行，王五没有订单，直接消失
SELECT u.name, o.id AS order_id, o.amount
FROM users u
INNER JOIN orders o ON o.user_id = u.id;

-- LEFT JOIN：保留左表所有用户，王五的订单列是 NULL
SELECT u.name, o.id AS order_id, o.amount
FROM users u
LEFT JOIN orders o ON o.user_id = u.id;

-- 只统计已支付：过滤条件写在 ON 里
SELECT u.name, o.id, o.amount
FROM users u
LEFT JOIN orders o
  ON o.user_id = u.id AND o.status = ''PAID'';

-- 同样的条件写在 WHERE 里，语义退化成 INNER JOIN（王五又被丢了）
SELECT u.name, o.id, o.amount
FROM users u
LEFT JOIN orders o ON o.user_id = u.id
WHERE o.status = ''PAID'';'
FROM lesson WHERE slug = 'mysql-join-aggregate';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 4, NULL, NULL,
'ON 和 WHERE 的执行时机不同：ON 是「生成关联结果时」的过滤，WHERE 是「关联完成之后」的过滤。所以在 LEFT JOIN 里，右表的条件写在 ON 上，不匹配的左表行会保留、右表补 NULL；写在 WHERE 上，这行因为 o.status 是 NULL 而通不过判断，整个 LEFT JOIN 就退化成了 INNER JOIN。这是统计报表数字变少最常见的原因。另外要注意聚合的粒度：如果一对多关联之后再 SUM(o.amount)，一张订单对应多条明细时会被重复累加，先确认 GROUP BY 的粒度再写聚合。'
FROM lesson WHERE slug = 'mysql-join-aggregate';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, 'JOIN 类型速查',
'| 写法 | 结果 | 典型用途 |
| --- | --- | --- |
| INNER JOIN | 只保留两边都匹配的行 | 订单详情、必有关联的数据 |
| LEFT JOIN | 左表全保留，右表缺的补 NULL | 用户列表带「最近一单」 |
| RIGHT JOIN | 右表全保留 | 极少用，调换表顺序写成 LEFT JOIN 更清楚 |
| CROSS JOIN | 笛卡尔积 | 生成日期维度、组合矩阵 |
| SELF JOIN | 表和自己关联 | 员工与上级、树形结构 |
| UNION ALL | 上下拼接结果集 | 多张结构相同的表合并 |
| UNION | 拼接并去重 | 需要去重时，代价是额外排序 |'
FROM lesson WHERE slug = 'mysql-join-aggregate';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'sql', '一份能直接用的报表',
'-- 每个用户的已支付订单数、GMV、最近一次下单时间
SELECT
  u.id,
  u.name,
  COUNT(o.id)              AS paid_cnt,
  COALESCE(SUM(o.amount), 0) AS gmv,
  MAX(o.created_at)        AS last_paid_at
FROM users u
LEFT JOIN orders o
  ON o.user_id = u.id AND o.status = ''PAID''
GROUP BY u.id, u.name
ORDER BY gmv DESC;

-- MySQL 8 窗口函数：每个用户金额最高的那一单
SELECT user_id, id, amount, rn FROM (
  SELECT id, user_id, amount,
         ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY amount DESC) AS rn
  FROM orders
  WHERE status = ''PAID''
) t
WHERE rn = 1;'
FROM lesson WHERE slug = 'mysql-join-aggregate';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '聚合的四个陷阱',
'① COUNT(*) 数行数，COUNT(o.id) 数非 NULL 的关联行；LEFT JOIN 后用 COUNT(*) 会把没订单的用户算成 1。② SUM 遇到一对多关联会被重复放大，必要时先按主键去重再聚合。③ SELECT 里的非聚合列必须在 GROUP BY 里出现（ONLY_FULL_GROUP_BY 默认开启），别指望 MySQL 随便挑一个值。④ HAVING 是聚合后的过滤，能写在 WHERE 的条件就别拖到 HAVING，越早过滤行数越少。'
FROM lesson WHERE slug = 'mysql-join-aggregate';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 查出「从未下过单」的用户，分别用 LEFT JOIN + IS NULL 和 NOT EXISTS 写一遍，比较执行计划。② 统计每个分类的订单总额，要求金额为 0 的分类也要出现。③ 用 EXPLAIN 看两表 JOIN 时谁是驱动表，尝试把 users 和 orders 的顺序调换，观察 rows 是否变化。'
FROM lesson WHERE slug = 'mysql-join-aggregate';

-- ============================================================
-- 第 4 课：事务与隔离级别
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'事务要保证四件事：原子性（要么全成要么全败）、一致性（约束始终成立）、隔离性（并发事务互不看到中间状态）、持久性（提交后断电也不丢）。InnoDB 靠 undo log 做回滚、靠 redo log 做持久化、靠 MVCC 和锁做隔离。业务里最容易写错的是「先查余额再扣减」这类逻辑 —— 查和改必须在一个事务里，而且查的时候要锁住那一行。'
FROM lesson WHERE slug = 'mysql-transaction';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '一次正确的转账',
'CREATE TABLE account (
  id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name    VARCHAR(40) NOT NULL,
  balance DECIMAL(12,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  CONSTRAINT ck_balance CHECK (balance >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO account (name, balance) VALUES (''A'', 1000.00), (''B'', 0.00);

START TRANSACTION;

-- FOR UPDATE 是当前读，锁住这两行，别的事务改不了
SELECT balance FROM account WHERE id = 1 FOR UPDATE;
-- 应用层判断余额够不够，不够就 ROLLBACK

UPDATE account SET balance = balance - 100 WHERE id = 1;
UPDATE account SET balance = balance + 100 WHERE id = 2;

COMMIT;

-- 任一步出错就回到起点
-- ROLLBACK;'
FROM lesson WHERE slug = 'mysql-transaction';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'这段代码有三个关键点。第一，两条 UPDATE 必须在同一个事务里，否则中间断电就会出现「钱扣了但没到账」。第二，SELECT ... FOR UPDATE 加的是排他行锁，同一时刻别的事务只能等；如果不加，两个事务可能同时读到 1000，各自扣 100，最后余额只少了 100，这就是丢失更新。第三，余额判断放在锁之后，而不是在锁之前查一次 —— 锁之前的读是快照读，读到的不一定是最新值。InnoDB 默认的 REPEATABLE READ 让快照读在事务内保持一致，但更新语句永远读最新版本（当前读）。'
FROM lesson WHERE slug = 'mysql-transaction';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '隔离级别与三种读现象',
'| 级别 | 脏读 | 不可重复读 | 幻读 | 说明 |
| --- | --- | --- | --- | --- |
| READ UNCOMMITTED | 可能 | 可能 | 可能 | 能看到别人未提交的数据，几乎不用 |
| READ COMMITTED | 否 | 可能 | 可能 | Oracle / PG 默认，每次查询新快照 |
| REPEATABLE READ | 否 | 否 | 基本避免 | InnoDB 默认，事务内快照一致 |
| SERIALIZABLE | 否 | 否 | 否 | 读也加锁，并发最差 |

脏读：读到别人还没提交的修改。不可重复读：同一事务两次读到不同的行值。幻读：同一事务两次查询，第二次多出别人新插入的行（InnoDB 用间隙锁在多数场景下挡住了）。'
FROM lesson WHERE slug = 'mysql-transaction';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'sql', '死锁是怎么发生的',
'-- 事务 1
START TRANSACTION;
UPDATE account SET balance = balance - 10 WHERE id = 1;   -- 锁住 1

-- 事务 2（另一个连接）
START TRANSACTION;
UPDATE account SET balance = balance - 10 WHERE id = 2;   -- 锁住 2

-- 事务 1 再等 2，事务 2 再等 1，形成环，InnoDB 检测到后回滚其中一个
-- 报错：Deadlock found when trying to get lock; try restarting transaction

-- 查看最近一次死锁
SHOW ENGINE INNODB STATUS;

-- 主动看锁等待
SELECT * FROM performance_schema.data_locks;'
FROM lesson WHERE slug = 'mysql-transaction';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '事务的五条纪律',
'① 事务要短：里面不要放 HTTP 调用、发消息、读大文件，锁持有时间越长，别人等得越久。② 多行更新固定顺序（比如永远按 id 从小到大），能消掉大部分死锁。③ 应用要能处理死锁：捕获 1213 错误码后重试整个事务，而不是重试单条 SQL。④ 注意隐式提交：DDL、TRUNCATE、以及 SET autocommit=1 都会悄悄提交当前事务。⑤ 别用长事务跑报表，会撑大 undo 表空间，也会让 purge 线程追不上。'
FROM lesson WHERE slug = 'mysql-transaction';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 开两个客户端，按上面的脚本复现一次死锁，再从 SHOW ENGINE INNODB STATUS 里找出被回滚的是哪个事务。② 把转账改成「先 SELECT 不加锁、判断后再 UPDATE」，用两个并发会话跑，观察超卖是怎么出现的。③ 给 account 表加一条 0 元转账的边界用例，验证 CHECK 约束和事务回滚是否按预期工作。'
FROM lesson WHERE slug = 'mysql-transaction';

-- ============================================================
-- 第 5 课：账号、权限与最小授权
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'MySQL 的账号是「用户名 + 来源主机」的组合，app@10.0.% 和 app@localhost 是两个不同的账号，权限也各算各的。业务连接绝不能用 root，正确做法是按用途拆账号：读写账号、只读报表账号、迁移账号，每个账号只拿它真正需要的那几条权限。'
FROM lesson WHERE slug = 'mysql-user-grant';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '创建一个只够用的业务账号',
'-- 1. 建账号，限定来源网段（MySQL 8 默认 caching_sha2_password）
CREATE USER ''app_rw''@''10.0.%'' IDENTIFIED BY ''换成一串强密码'';

-- 2. 只给业务库的增删改查，不给 DROP / ALTER
GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO ''app_rw''@''10.0.%'';

-- 3. 审计表只允许追加，收回删除权限
REVOKE DELETE ON shop.audit_log FROM ''app_rw''@''10.0.%'';

-- 4. 让权限表立即生效（GRANT 本身已生效，改 mysql 库表时才需要）
FLUSH PRIVILEGES;

-- 5. 验证：看这个账号到底有什么权限
SHOW GRANTS FOR ''app_rw''@''10.0.%'';

-- 6. 用新账号登录试一下
-- mysql -u app_rw -p -h 10.0.0.12 shop'
FROM lesson WHERE slug = 'mysql-user-grant';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'权限有层级之分：全局（ON *.*）、库级（ON shop.*）、表级（ON shop.orders）、列级（SELECT (name, phone)）。授权时从最小粒度往上给，不要图省事直接 GRANT ALL ON *.*。WITH GRANT OPTION 意味着这个账号能把权限再转授给别人，业务账号永远不要加。另外 host 写 % 表示任意来源，等于把爆破面扩大到整个网络；能限定网段就限定网段，云上环境更要配合安全组。'
FROM lesson WHERE slug = 'mysql-user-grant';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常用权限速查',
'| 权限 | 允许做什么 | 给谁 |
| --- | --- | --- |
| SELECT | 查询 | 业务读写账号、报表账号 |
| INSERT / UPDATE / DELETE | 增改删 | 业务读写账号 |
| CREATE / ALTER / DROP / INDEX | 改表结构 | 迁移账号，不给业务 |
| EXECUTE | 调用存储过程 | 需要时才给 |
| FILE | 服务端读写文件、导入导出 | 只给运维，风险高 |
| PROCESS | 看全部连接与慢查询 | 监控账号 |
| REPLICATION CLIENT | 看主从状态 | 监控账号 |
| GRANT OPTION | 把权限转授他人 | 只给 DBA |
| ALL PRIVILEGES | 上述全给（不含 GRANT OPTION） | 仅在库级、且确有必要时 |'
FROM lesson WHERE slug = 'mysql-user-grant';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'sql', '只读账号与日常维护',
'-- 报表 / BI 用的只读账号
CREATE USER ''report_ro''@''10.0.%'' IDENTIFIED BY ''另一串强密码'';
GRANT SELECT ON shop.* TO ''report_ro''@''10.0.%'';

-- 改密码（MySQL 8 推荐 ALTER USER，SET PASSWORD 已不推荐）
ALTER USER ''app_rw''@''10.0.%'' IDENTIFIED BY ''新的强密码'';

-- 锁定 / 解锁账号，临时停用比删除更安全
ALTER USER ''app_rw''@''10.0.%'' ACCOUNT LOCK;
ALTER USER ''app_rw''@''10.0.%'' ACCOUNT UNLOCK;

-- 看当前登录的是谁、从哪来
SELECT CURRENT_USER(), USER();

-- 清理不再使用的账号
DROP USER ''old_app''@''%'';'
FROM lesson WHERE slug = 'mysql-user-grant';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '权限管理的四个错误',
'① 用 root 跑业务：一旦应用被注入，攻击者直接拿到全库。② host 写成 %：等于允许任意 IP 尝试登录，配合弱密码就是事故。③ 把密码写进代码或脚本再提交到仓库：改用环境变量或密钥管理服务，密码泄露后立刻 ALTER USER 轮换。④ 以为 GRANT 之后必须 FLUSH PRIVILEGES：只有直接用 INSERT/UPDATE 改 mysql 库的权限表时才需要，正常 GRANT 语句会自动生效。'
FROM lesson WHERE slug = 'mysql-user-grant';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 创建一个只能查 shop.orders 的账号，用它登录后执行 DELETE，确认报 1142 错误。② 给应用账号加上「只能看到 orders 的 id、status 两列」的列级权限，观察 SELECT * 会怎样。③ 把某个账号 ACCOUNT LOCK 后用应用连接，记录报错信息，写进运维手册。'
FROM lesson WHERE slug = 'mysql-user-grant';

-- ============================================================
-- 第 6 课：导入导出与备份
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'备份分两类：逻辑备份（mysqldump 导出 SQL 文本，可读、可跨版本，但大库慢）和物理备份（直接复制数据文件，快，但依赖版本和平台）。日常最常用的是 mysqldump 加 --single-transaction：它在 InnoDB 上开一个一致性快照，导出过程中不锁表，业务可以继续写。'
FROM lesson WHERE slug = 'mysql-backup-export';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', 'mysqldump 的六种常用姿势',
'# 1. 单库全量（最常用）：一致性快照 + 记录 binlog 位点
mysqldump -u backup -p \
  --single-transaction --quick --routines --triggers \
  --source-data=2 --set-gtid-purged=OFF \
  shop > shop_$(date +%F).sql

# 2. 多库
mysqldump -u backup -p --databases shop blog > both.sql

# 3. 全实例（含账号权限，慎用）
mysqldump -u root -p --all-databases --single-transaction > all.sql

# 4. 只要表结构，不要数据
mysqldump -u backup -p --no-data shop > shop_schema.sql

# 5. 只要某张表的一部分数据
mysqldump -u backup -p shop orders \
  --where="created_at >= ''2026-11-01''" > orders_nov.sql

# 6. 压缩后落盘，省 80% 空间
mysqldump -u backup -p --single-transaction shop | gzip > shop.sql.gz'
FROM lesson WHERE slug = 'mysql-backup-export';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 3, 'bash', '恢复与 CSV 导入导出',
'# 恢复：把 SQL 文件灌回去（库要先建好，或用 --databases 的备份）
mysql -u root -p shop < shop_2026-11-30.sql

# 压缩包先解压再灌，或直接管道
gunzip -c shop.sql.gz | mysql -u root -p shop

# 交互式客户端里也可以用 source
# mysql> source /backup/shop_2026-11-30.sql

# 导出 CSV（服务端写文件，需要 FILE 权限且目录受 secure_file_priv 限制）
SELECT id, name, price FROM product
INTO OUTFILE ''/var/lib/mysql-files/product.csv''
FIELDS TERMINATED BY '','' ENCLOSED BY ''"'';   -- 行结束符默认就是换行

# 导入 CSV
LOAD DATA INFILE ''/var/lib/mysql-files/product.csv''
INTO TABLE product
FIELDS TERMINATED BY '','' ENCLOSED BY ''"''
IGNORE 1 LINES
(id, name, price);'
FROM lesson WHERE slug = 'mysql-backup-export';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 4, NULL, NULL,
'全量备份只能恢复到备份那一刻，要恢复到「今天 10:05 误删之前」，还得靠 binlog。做法是：先恢复最近一次全量，再用 mysqlbinlog 把从那个位点到误删前的日志重放一遍，这叫时间点恢复（PITR）。所以备份脚本里的 --source-data=2 很关键 —— 它会在 SQL 文件头部注释里记下当时的 binlog 文件名和位置，恢复时才有起点。生产上通常是「每天全量 + binlog 实时归档」，并用另一台机器定期做恢复演练。'
FROM lesson WHERE slug = 'mysql-backup-export';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '备份策略速查',
'| 方式 | 命令 / 工具 | 优点 | 局限 |
| --- | --- | --- | --- |
| 逻辑全量 | mysqldump --single-transaction | 可读、可跨版本、可单表恢复 | 大库慢，恢复要重放 SQL |
| 物理热备 | Percona XtraBackup | 快，支持增量 | 依赖版本，操作复杂 |
| binlog 归档 | mysqlbinlog / 复制 | 可做时间点恢复 | 需配合全量，不能单独用 |
| 快照 | 云盘 / LVM 快照 | 秒级，适合大库 | 依赖存储层，需一致性处理 |
| 单表导出 | SELECT ... INTO OUTFILE | 适合交付数据 | 受 secure_file_priv 限制 |'
FROM lesson WHERE slug = 'mysql-backup-export';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '备份最容易失效的四个地方',
'① 备份了但从不验证：定期在另一台机器上做一次完整恢复，能恢复才算备份成功。② --single-transaction 只对 InnoDB 有效，库里混着 MyISAM 表时仍会锁表。③ 字符集不一致导致恢复后乱码：导出和导入都用 --default-character-set=utf8mb4。④ 备份文件放在同一块盘上，磁盘坏了数据盘和备份一起没；异地或对象存储至少留一份，并定期核对文件大小与校验和。'
FROM lesson WHERE slug = 'mysql-backup-export';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 mysqldump 导出一张表，删掉几行后再从备份恢复，确认数据回到导出时的状态。② 打开 --source-data=2 的备份文件头部，找到 CHANGE MASTER 注释行，说清楚它记录的位点有什么用。③ 写一个每天凌晨 3 点执行的备份脚本，要求带日期文件名、自动压缩、保留最近 7 天，并在结束后往日志里写一行结果。'
FROM lesson WHERE slug = 'mysql-backup-export';

-- 内容版本号同步（方便在课程页区分「已扩充」的课时）
UPDATE lesson
SET content_version = '0.2.0'
WHERE slug IN ('mysql-table-design', 'mysql-select-basics', 'mysql-join-aggregate',
               'mysql-transaction', 'mysql-user-grant', 'mysql-backup-export');
