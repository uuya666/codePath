-- 「MySQL 索引与慢查询优化」内容扩充：把每节课从 3 个内容块扩成
-- 「概念 → 最小可运行示例 → 逐段解释 → 速查表 → 进阶示例 → 常见错误 → 练习」的教程结构，
-- 与 V34 / V36 保持同一套组织方式。
-- 说明：本脚本整体可重复执行（先按 slug 清空旧块，再重新写入），不会影响其他课程的内容。
-- 示例表统一用 member / trade 这两个名字，避免和入门课里的 users / orders / product 冲突。

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('mysql-btree-cluster', 'mysql-composite-index', 'mysql-explain',
         'mysql-slowlog', 'mysql-locks', 'mysql-deep-paging')
);

-- ============================================================
-- 第 1 课：B+ 树与聚簇索引
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'InnoDB 是「索引组织表」：数据本身不在一个独立的堆里，而是按主键顺序排在 B+ 树的叶子节点上，这棵树就叫聚簇索引。理解这一点，后面所有的现象都能推出来 —— 为什么主键要短、为什么自增比 UUID 快、为什么按二级索引查一次要「回表」、为什么一张表实际只有一棵树存数据。这一课先把这棵树看清楚，再谈怎么让它跑得快。'
FROM lesson WHERE slug = 'mysql-btree-cluster';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '一张带二级索引的表',
'DROP TABLE IF EXISTS member;

CREATE TABLE member (
  id         BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
  name       VARCHAR(40)      NOT NULL,
  city       VARCHAR(20)      NOT NULL,
  age        TINYINT UNSIGNED NOT NULL DEFAULT 18,
  email      VARCHAR(80)      NOT NULL,
  created_at DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_email (email),
  KEY idx_city (city)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO member (name, city, age, email) VALUES
  (''林一'', ''杭州'', 24, ''linyi@example.com''),
  (''周舟'', ''杭州'', 31, ''zhouzhou@example.com''),
  (''陆鸣'', ''上海'', 27, ''luming@example.com''),
  (''秦岚'', ''北京'', 35, ''qinlan@example.com''),
  (''顾北'', ''上海'', 22, ''gubei@example.com''),
  (''许安'', ''成都'', 29, ''xuan@example.com'');

-- 三条查询，走的是三棵不同的树
SELECT * FROM member WHERE id = 3;
SELECT * FROM member WHERE email = ''luming@example.com'';
SELECT * FROM member WHERE city = ''上海'';

SHOW INDEX FROM member;'
FROM lesson WHERE slug = 'mysql-btree-cluster';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'这张表在磁盘上有三棵树。第一棵是主键聚簇索引，叶子节点直接存整行数据（id、name、city、age、email、created_at 全在里面），所以按 id 查只需要走一次树，走到叶子就是完整的一行。第二棵是 uk_email，第三棵是 idx_city，它们的叶子只存「索引列 + 主键值」，比如 idx_city 的叶子是 (city, id)。因此按 email 或 city 查，要先走二级索引定位到主键 id，再拿 id 回主键树取整行 —— 这个动作叫回表，查一行要两次树查找。为什么 B+ 树适合做索引：非叶子节点只存键和指针，一个 16KB 的页能放下上千个键，三层树就能装下两千万行左右，因此绝大多数查询只需要 3 次磁盘 IO。另外注意叶子节点之间是用双向链表串起来的，这就是范围查询和 ORDER BY 能顺着链表扫的原因。'
FROM lesson WHERE slug = 'mysql-btree-cluster';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '三种访问路径对比',
'| 查询方式 | 示例 | 走几棵树 | 叶子节点存什么 |
| --- | --- | --- | --- |
| 主键等值 | WHERE id = 3 | 1 棵（聚簇索引） | 整行数据 |
| 二级索引等值 | WHERE email = xxx | 2 棵（二级 + 聚簇） | 索引列 + 主键值 |
| 二级索引覆盖 | WHERE city = xxx 且只取 id | 1 棵（二级索引） | 索引列 + 主键值，够用就不回表 |
| 全表扫描 | 无索引条件 | 扫聚簇索引叶子链表 | 整行数据 |
| 范围查询 | WHERE id BETWEEN 10 AND 20 | 1 棵 + 链表顺序扫 | 整行数据 |'
FROM lesson WHERE slug = 'mysql-btree-cluster';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'sql', '回表与索引体量',
'-- 取 id：二级索引叶子里就有主键，不需要回表（Extra 显示 Using index）
EXPLAIN SELECT id FROM member WHERE city = ''上海'';

-- 取 name：name 不在 idx_city 里，必须回表（Extra 为 NULL）
EXPLAIN SELECT name FROM member WHERE city = ''上海'';

-- 看数据与索引各占多少空间
SELECT table_name, table_rows,
       ROUND(data_length  / 1024 / 1024, 3) AS data_mb,
       ROUND(index_length / 1024 / 1024, 3) AS index_mb
FROM information_schema.tables
WHERE table_schema = DATABASE() AND table_name = ''member'';

-- 页分裂计数：自增主键几乎不增长，随机主键会持续上涨
SHOW GLOBAL STATUS LIKE ''Innodb_page_splits'';'
FROM lesson WHERE slug = 'mysql-btree-cluster';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '主键设计上最容易犯的五个错',
'① 用 UUID 做主键：36 字节、无序，每次插入都可能落在树中间触发页分裂，还把每个二级索引的叶子撑大一倍（因为二级索引要存主键值）。要用就把 UUID 转成有序的 BINARY(16)。② 用业务字段做主键（手机号、身份证）：业务会变，改了主键等于重建所有索引。③ 主键用 INT 然后表涨到几十亿：INT UNSIGNED 上限约 42 亿，业务真到这个量级时改类型要锁表，一开始就用 BIGINT。④ 以为建了索引就不会全表扫描：条件里对索引列做函数运算或隐式类型转换，索引直接失效。⑤ 索引建得越多越好：每个二级索引都要在主键树之外单独维护一棵树，写入放大、占用空间，只给真实存在的查询建索引。'
FROM lesson WHERE slug = 'mysql-btree-cluster';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 EXPLAIN 分别执行「取 id」和「取 name」两条按 city 查询的语句，把 Extra 列的差异记下来，并解释原因。② 建一张 order_uuid 表，主键用 CHAR(36) 存 UUID，插 1000 行；再建一张 order_auto 表用自增主键插 1000 行，比较两张表的 index_length 和 Innodb_page_splits 增量。③ 用 SHOW INDEX FROM member 数清这张表共有几棵 B+ 树，并说出每棵树的叶子节点里存了什么。'
FROM lesson WHERE slug = 'mysql-btree-cluster';

-- ============================================================
-- 第 2 课：联合索引与最左前缀
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'联合索引 (city, age, name) 在磁盘上是按 city 排序、city 相同再按 age 排序、age 相同再按 name 排序的。因为这一层排序结构，查询条件必须从最左边的列开始连续匹配，才能用上索引 —— 这就是最左前缀原则。它不是 MySQL 的规则限制，而是 B+ 树有序性带来的必然结果：你没法在只按 city 排好序的目录里，直接翻到 age = 24 的所有行。'
FROM lesson WHERE slug = 'mysql-composite-index';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '五条查询，三种结局',
'-- 在 city 单列索引之外，再加一个联合索引
ALTER TABLE member ADD KEY idx_city_age_name (city, age, name);

-- ① 用上第 1 列
EXPLAIN SELECT * FROM member WHERE city = ''杭州'';

-- ② 用上前 2 列
EXPLAIN SELECT * FROM member WHERE city = ''杭州'' AND age = 24;

-- ③ 用上全部 3 列
EXPLAIN SELECT * FROM member
WHERE city = ''杭州'' AND age = 24 AND name = ''林一'';

-- ④ 跳过 city，从 age 开始：索引完全用不上（type = ALL）
EXPLAIN SELECT * FROM member WHERE age = 24;

-- ⑤ 同样跳过了 city：索引完全用不上
EXPLAIN SELECT * FROM member WHERE age = 24 AND name = ''林一'';'
FROM lesson WHERE slug = 'mysql-composite-index';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'①②③ 都能命中，区别只在用到几列，而用到几列直接决定扫描范围有多小。④⑤ 之所以彻底失效，是因为这两个条件在 (city, age, name) 这棵树上没有有序的起点：树是按 city 先分的，你要找「所有 age = 24 的人」得把每棵 city 子树都翻一遍，优化器算下来不如直接扫全表。还有一个容易忽略的差别：WHERE 里条件的书写顺序完全不影响结果，MySQL 会自动按索引列顺序重排，所以写 age = 24 AND city = ''杭州'' 和写 city 在前是一样的。真正决定成败的只有「列在不在索引里、是不是从最左边连续取到」。'
FROM lesson WHERE slug = 'mysql-composite-index';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '最左前缀命中速查',
'| 查询条件 | 能否用 idx_city_age_name | 实际用到几列 |
| --- | --- | --- |
| city = 杭州 | 能 | city |
| city = 杭州 AND age = 24 | 能 | city, age |
| city = 杭州 AND age = 24 AND name = 林一 | 能，且可覆盖 | city, age, name |
| city = 杭州 AND name = 林一 | 能，中间断了 | 只用到 city，name 靠回表后过滤 |
| age = 24 | 不能 | 无 |
| city > 杭州 AND age = 24 | 能，范围截断 | 只用到 city 定位，age 不再用于定位 |
| city = 杭州 AND age > 24 AND name = 林一 | 能，范围截断 | city 定位，age 用于范围，name 失效 |'
FROM lesson WHERE slug = 'mysql-composite-index';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'sql', '覆盖索引与列顺序的取舍',
'-- 三个列都在索引里：不需要回表，Extra 显示 Using index
EXPLAIN SELECT city, age, name FROM member WHERE city = ''杭州'';

-- 一旦多取一列（比如 id 之外的 email），就要回表
EXPLAIN SELECT city, age, name, email FROM member WHERE city = ''杭州'';

-- 范围条件会截断后面的列，但被截断的列仍可用于覆盖
EXPLAIN SELECT city, age, name FROM member
WHERE city = ''杭州'' AND age > 20 AND name LIKE ''林%'';

-- 列顺序的两种常见选择
-- A. 等值过滤多的业务：(city, age, name)，city 选择性最高
-- B. 如果 age 的查询远比 city 多，就单独建 (age, city, name)
ALTER TABLE member ADD KEY idx_age_city_name (age, city, name);'
FROM lesson WHERE slug = 'mysql-composite-index';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '最左前缀的五个误解',
'① 「把选择性最高的列放最左边」只在全是等值条件时成立。一旦有范围查询，范围列必须放在最后，否则它后面的列全都失去定位能力。② WHERE 里条件的先后顺序不影响索引使用，优化器会自己重排，不用刻意调整书写顺序。③ LIKE ''林%'' 是前缀匹配可以用索引，LIKE ''%林'' 和 LIKE ''%林%'' 用不上 —— 因为不知道开头是什么，无法在有序目录里定位。④ (a, b) 和 (b, a) 是两个不同的索引，不能互相替代，但它们的前缀 (a) 和 (b) 各自都能用。⑤ OR 连接的两个条件如果分别落在不同索引上，优化器可能直接放弃索引改扫全表；能改写成 UNION ALL 就改写。'
FROM lesson WHERE slug = 'mysql-composite-index';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 对 idx_city_age_name 依次执行上面五条 EXPLAIN，把 type、key、key_len 三列抄成一张表，用 key_len 反推每条查询用到了几个列（utf8mb4 下 VARCHAR(20) 占 82 字节、TINYINT 占 1 字节，加上可空标记各 1 字节）。② 把第 ⑤ 条查询改写成能命中索引的写法，验证 type 从 ALL 变成 ref。③ 为「按 city 查、按 age 排序、只看 name」这个真实需求设计一个联合索引，说明每一列的位置为什么这么放。'
FROM lesson WHERE slug = 'mysql-composite-index';

-- ============================================================
-- 第 3 课：读懂 EXPLAIN
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'EXPLAIN 不会真的执行语句，它只是把优化器选定的执行计划打印出来。所以读 EXPLAIN 的本质是：判断优化器有没有走到你期望的那条路上。真正需要盯的只有四列 —— type 看访问方式、key 看用了哪个索引、rows 看预估扫多少行、Extra 看有没有额外的排序或临时表。其余列都是补充信息。'
FROM lesson WHERE slug = 'mysql-explain';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '一条查询的三种看法',
'-- 经典表格形式
EXPLAIN SELECT id, name, age
FROM member
WHERE city = ''杭州'' AND age > 20
ORDER BY age DESC
LIMIT 10;

-- 8.0.18 起可以真正执行并给出实测耗时（注意会真的跑）
EXPLAIN ANALYZE
SELECT id, name, age
FROM member
WHERE city = ''杭州'' AND age > 20
ORDER BY age DESC
LIMIT 10;

-- JSON 格式能看到成本估算和候选索引
EXPLAIN FORMAT=JSON
SELECT * FROM member WHERE city = ''杭州'';'
FROM lesson WHERE slug = 'mysql-explain';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'上面这条查询会命中 idx_city_age_name：city 等值定位，age 用于范围过滤，但 ORDER BY age DESC 没法直接借索引顺序（索引里 age 在 city 相同的前提下才是升序，而且范围条件已经让后面的列无序），所以 Extra 里会出现 Using filesort。filesort 不一定慢，它分两种：数据量小的时候在内存里排（Using filesort 只是提示），数据量大到超过 sort_buffer_size 就落磁盘做归并，那才是真的慢。EXPLAIN ANALYZE 的价值在于它把「预估 rows」和「实际 rows」并排给出，两者差一个数量级就说明统计信息过期，该跑 ANALYZE TABLE 了。'
FROM lesson WHERE slug = 'mysql-explain';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, 'EXPLAIN 各列速查',
'| 列 | 看什么 | 好的表现 | 坏的表现 |
| --- | --- | --- | --- |
| id | 查询序号 | 从 1 递增 | 出现相同 id 说明是 UNION 的多个分支 |
| select_type | 查询类型 | SIMPLE | DEPENDENT SUBQUERY（外层每行都跑一次子查询） |
| table | 涉及的表 | 小表在前 | 大表被驱动且没索引 |
| type | 访问方式 | const、eq_ref、ref、range | ALL（全表）、index（扫整棵索引） |
| possible_keys | 候选索引 | 有值 | NULL 说明压根没有可用索引 |
| key | 实际用的索引 | 命中预期的那一个 | NULL，或命中了一个不相干的索引 |
| key_len | 用了索引多少字节 | 越接近索引全宽越好 | 明显偏小，说明只用了前一两列 |
| ref | 与索引比较的对象 | const 或列名 | 出现 func 说明做了函数运算 |
| rows | 预估扫描行数 | 尽量小 | 接近表总行数 |
| filtered | 剩余条件过滤比例 | 接近 100 | 很低说明大量行扫完被丢弃 |
| Extra | 补充信息 | Using index（覆盖索引） | Using filesort、Using temporary |'
FROM lesson WHERE slug = 'mysql-explain';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'sql', '两个让索引失效的典型写法',
'-- 反例 1：函数包裹索引列，索引直接失效（type = ALL）
EXPLAIN SELECT * FROM member WHERE YEAR(created_at) = 2026;

-- 改写成范围条件，恢复 range 访问
EXPLAIN SELECT * FROM member
WHERE created_at >= ''2026-01-01'' AND created_at < ''2027-01-01'';

-- 反例 2：隐式类型转换，字符串列拿数字比
EXPLAIN SELECT * FROM member WHERE email = 123;      -- type = ALL
EXPLAIN SELECT * FROM member WHERE email = ''123'';    -- type = ref

-- 反例 3：OR 连接两个不同索引的列
EXPLAIN SELECT * FROM member WHERE city = ''杭州'' OR age = 24;'
FROM lesson WHERE slug = 'mysql-explain';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '读 EXPLAIN 的四个经验',
'① 先看 type 再看别的：出现 ALL 就基本可以判定要优化，出现 index 也要警惕（那是把整棵索引扫一遍，通常比全表扫还慢）。② key_len 是判断「联合索引用到几列」最可靠的依据，比猜更准。③ 优化器选错索引时不要急着 USE INDEX 硬指定，先跑 ANALYZE TABLE 更新统计信息，很多时候是统计信息过期。④ EXPLAIN 的 rows 是估算值，不代表真实扫描行数；怀疑估算偏差大时用 EXPLAIN ANALYZE 看 actual rows，或者直接开慢日志看 Rows_examined。'
FROM lesson WHERE slug = 'mysql-explain';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把课上那条带 ORDER BY 的查询跑 EXPLAIN，指出 Extra 里哪些提示可以接受、哪些必须消除。② 造一条对索引列用函数的查询，用 EXPLAIN 证明它走了全表，再改写成范围条件让它回到 range。③ 用 EXPLAIN FORMAT=JSON 打开同一查询，找到 query_cost 和 used_columns 两个字段，对比加索引前后的成本变化。'
FROM lesson WHERE slug = 'mysql-explain';

-- ============================================================
-- 第 4 课：慢日志与 TopN 归因
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'优化不能靠猜。慢查询日志是唯一能告诉你「线上到底哪条 SQL 在拖后腿」的东西：它按执行时间阈值把语句记下来，再配合聚合工具按总耗时排序，你就能拿到一份按代价排好的待办清单。注意排序要看「总耗时」而不是「单次耗时」—— 一条 10ms 但每秒跑 1000 次的 SQL，危害远大于一条 2 秒但每小时跑一次的报表。'
FROM lesson WHERE slug = 'mysql-slowlog';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '把慢日志打开',
'-- 会话级：只影响当前连接，适合临时排查，断开就失效
SET SESSION long_query_time = 1;
SET SESSION slow_query_log = ON;

-- 全局级：需要相应权限，且重启后失效（要持久化请改配置文件）
SET GLOBAL slow_query_log = ON;
SET GLOBAL slow_query_log_file = ''/var/lib/mysql/slow.log'';
SET GLOBAL long_query_time = 1;
SET GLOBAL log_queries_not_using_indexes = ON;

-- 确认当前生效的值
SHOW VARIABLES LIKE ''slow_query_log%'';
SHOW VARIABLES LIKE ''long_query_time'';
SHOW VARIABLES LIKE ''log_queries_not_using_indexes'';'
FROM lesson WHERE slug = 'mysql-slowlog';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'long_query_time 的单位是秒，可以带小数（0.1 就是 100ms），并且是「大于」而不是「大于等于」，设成 1 时恰好 1.000 秒的语句不会被记录。排查期把它降到 0.1 甚至 0.05，能抓出大量中等耗时的语句，但日志量会明显上涨，记得同时设 min_examined_row_limit 过滤掉小表的噪音。log_queries_not_using_indexes 建议只在排查期开：它会把所有没走索引的语句都写进去，包括那些只扫了 3 行的小表查询，长期开着日志会被迅速撑爆。真正上线时更稳的做法是把 slow_query_log 常开、long_query_time 设 1 秒，然后把日志接到监控采集里。'
FROM lesson WHERE slug = 'mysql-slowlog';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '慢日志参数速查',
'| 参数 | 作用 | 建议值 |
| --- | --- | --- |
| slow_query_log | 是否开启慢日志 | ON（常开） |
| long_query_time | 超过多少秒记录 | 1，排查期降到 0.1 |
| log_queries_not_using_indexes | 未走索引的也记录 | 仅排查期 ON |
| log_slow_admin_statements | 记录 ALTER、ANALYZE 等管理语句 | 排查 DDL 时 ON |
| min_examined_row_limit | 扫描行数低于此值不记录 | 100，过滤小表噪音 |
| slow_query_log_file | 日志文件路径 | 独立磁盘，配合 logrotate |
| log_output | 输出到 FILE 还是 TABLE | FILE，写表会拖慢数据库 |'
FROM lesson WHERE slug = 'mysql-slowlog';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', 'TopN 归因',
'# 按执行次数排序
mysqldumpslow -s c -t 10 /var/lib/mysql/slow.log

# 按总耗时排序（最有价值的一列）
mysqldumpslow -s t -t 10 /var/lib/mysql/slow.log

# 按平均耗时排序，抓单条特别慢的
mysqldumpslow -s at -t 10 /var/lib/mysql/slow.log

# 生产更常用 pt-query-digest，输出含样本 SQL 和执行计划
pt-query-digest /var/lib/mysql/slow.log --limit 10

# 没有日志读取权限时，直接从 performance_schema 拿
mysql -e "SELECT digest_text, count_star,
       ROUND(sum_timer_wait / 1000000000000, 2) AS total_sec,
       ROUND(avg_timer_wait / 1000000000, 2)  AS avg_ms,
       sum_rows_examined
FROM performance_schema.events_statements_summary_by_digest
ORDER BY sum_timer_wait DESC LIMIT 10;"'
FROM lesson WHERE slug = 'mysql-slowlog';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '慢日志用起来最容易白费的四个地方',
'① 只看单次最慢的那条：报表类语句天然慢但频率低，真正拖垮数据库的是高频中耗时语句，按 sum_timer_wait 排序才看得见。② 不做归因就加索引：先用 EXPLAIN 确认是缺索引、索引选错、还是回表太多，三种问题的解法完全不同，盲目加索引只会让写入更慢。③ 忽略 Rows_examined 和 Rows_sent 的比值：扫了 100 万行只返回 10 行，说明过滤条件没吃到索引，这是最值得优化的形态。④ 没人清日志：慢日志本身会持续增长，必须配 logrotate 或定期归档，否则迟早把磁盘写满导致数据库宕机。'
FROM lesson WHERE slug = 'mysql-slowlog';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 把 long_query_time 设成 0.05，然后用 SELECT SLEEP(0.2) 制造一条慢查询，去日志文件里找到它，说出日志里 Time、Query_time、Lock_time、Rows_examined、Rows_sent 五个字段各自的含义。② 用 mysqldumpslow 的 -s t 和 -s c 各跑一次，比较两份 TopN 列表的差异，解释为什么同一批 SQL 排出来的顺序不同。③ 从 performance_schema 查出当前实例总耗时最高的 5 条语句，任选一条用 EXPLAIN 给出优化方案。'
FROM lesson WHERE slug = 'mysql-slowlog';

-- ============================================================
-- 第 5 课：行锁、间隙锁与死锁
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'InnoDB 的锁是加在索引项上的，不是加在「行」这个概念上 —— 这是理解所有锁现象的起点。如果 WHERE 条件没走索引，InnoDB 只能扫全表并给扫到的每一行都加锁，最后表现为「锁了整张表」。所以在排查锁等待之前，先 EXPLAIN 一下那条语句走没走索引，往往问题就出在这里。'
FROM lesson WHERE slug = 'mysql-locks';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '一次锁等待的完整过程',
'-- 会话 A
START TRANSACTION;
UPDATE member SET age = 25 WHERE id = 3;
-- 先不要提交

-- 会话 B（另开一个连接执行，会卡住）
START TRANSACTION;
UPDATE member SET age = 26 WHERE id = 3;
-- 默认等 50 秒，然后报 Lock wait timeout exceeded

-- 会话 A 提交后，B 立刻拿到锁
COMMIT;

-- 看当前谁持有锁、谁在等锁
SELECT * FROM performance_schema.data_locks;
SELECT * FROM performance_schema.data_lock_waits;
SHOW PROCESSLIST;'
FROM lesson WHERE slug = 'mysql-locks';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'会话 B 等的是 id = 3 这一条记录上的排他锁。注意锁的粒度是索引项：id 是主键，所以这里锁的正好是聚簇索引里 id = 3 那一条，别的行不受影响。如果换成 WHERE name = ''林一''（name 上没有索引），InnoDB 会扫全表找到目标行，扫描过程中给每一条扫描到的记录都加锁，效果接近锁全表 —— 这就是「没索引的 UPDATE 会锁库」的真实原因。另外要区分两种读：普通 SELECT 是快照读，走 MVCC 不加锁，所以读不会被写阻塞；而 UPDATE、DELETE、SELECT ... FOR UPDATE、SELECT ... LOCK IN SHARE MODE 是当前读，读的是最新版本并要加锁。'
FROM lesson WHERE slug = 'mysql-locks';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '锁类型速查',
'| 锁 | 锁住什么 | 典型触发场景 | 注意 |
| --- | --- | --- | --- |
| 记录锁 Record Lock | 索引上的一条记录 | WHERE id = 3 且走了索引 | 锁的是索引项，不是整行数据 |
| 间隙锁 Gap Lock | 两条记录之间的空隙 | RR 隔离级别下的范围条件 | 只阻止插入，不阻止同行更新 |
| 临键锁 Next-Key Lock | 记录 + 它前面的间隙 | RR 下的默认加锁方式 | 等于记录锁加间隙锁 |
| 插入意向锁 | 待插入的位置 | INSERT | 与间隙锁冲突，是等锁的常见来源 |
| 意向锁 IS / IX | 整张表 | 加行锁前自动加 | 用于快速判断表内有无行锁 |
| 元数据锁 MDL | 表结构 | ALTER TABLE 等 DDL | 长事务会让 DDL 一直排队 |
| 自增锁 AUTO-INC | 自增计数器 | INSERT 取自增值 | 8.0 默认改为轻量互斥，并发更好 |'
FROM lesson WHERE slug = 'mysql-locks';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'sql', '死锁复现与现场还原',
'-- 死锁复现：两个事务以相反顺序更新两行
-- 会话 A
START TRANSACTION;
UPDATE member SET age = 30 WHERE id = 1;
UPDATE member SET age = 30 WHERE id = 2;

-- 会话 B（与 A 的第二条几乎同时执行）
START TRANSACTION;
UPDATE member SET age = 31 WHERE id = 2;
UPDATE member SET age = 31 WHERE id = 1;
-- 其中一方立刻收到 Deadlock found when trying to get lock

-- 还原死锁现场
SHOW ENGINE INNODB STATUS;
-- 输出里找 LATEST DETECTED DEADLOCK 段，能看到两个事务各持有什么、在等什么

-- 等锁超时时间（只影响等待，不影响死锁检测）
SHOW VARIABLES LIKE ''innodb_lock_wait_timeout'';

-- 死锁统计
SELECT * FROM performance_schema.events_errors_summary_global_by_error
WHERE error_name = ''ER_LOCK_DEADLOCK'';'
FROM lesson WHERE slug = 'mysql-locks';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '锁问题的四条实战纪律',
'① 事务要短：把网络调用、文件读写、用户交互都挪到事务外面，事务里只留数据库操作，锁持有时间能降一个数量级。② 加锁顺序统一：所有涉及多行的更新都按主键升序处理，死锁大部分是「顺序不一致」造成的。③ 死锁不是错误而是常态：InnoDB 会主动检测并回滚代价小的一方，应用层必须能识别 1213 错误码并重试整个事务，而不是只重试那条 SQL。④ 别在事务里做大批量更新：一次更新十万行会持有十万个锁并生成巨大的 undo，改成分批提交（每批 500 到 1000 行）能显著减少锁冲突和主从延迟。'
FROM lesson WHERE slug = 'mysql-locks';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 复现课上的锁等待，在会话 B 卡住时从 data_locks 查出它等的是哪个索引、哪条记录。② 把 UPDATE 的条件改成没有索引的列，再用 data_locks 观察被锁的记录数量变化，解释为什么数量会暴涨。③ 复现一次死锁，从 SHOW ENGINE INNODB STATUS 的输出里抄出两个事务的 WAITING FOR 和 HOLDS THE LOCK(S) 两段，画出等待环。④ 写一段带重试逻辑的伪代码，要求识别死锁错误码 1213 并重试整个事务。'
FROM lesson WHERE slug = 'mysql-locks';

-- ============================================================
-- 第 6 课：深分页与覆盖索引
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'LIMIT 1000000, 10 这种写法的问题不在「取 10 行」，而在「先丢掉 100 万行」。MySQL 必须把前面 1000010 行都读出来（走二级索引还要逐行回表），才能扔掉前 100 万行返回最后 10 行。所以翻到第 10 万页时，耗时是第 1 页的上万倍。这一课给三种解法，从「不改接口」到「改接口」排列。'
FROM lesson WHERE slug = 'mysql-deep-paging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'sql', '三种翻页写法',
'-- ① 原始写法：offset 越大越慢
SELECT id, name, city FROM member ORDER BY id LIMIT 1000000, 10;

-- ② 延迟关联：先只在索引上翻页拿到主键，再回表取字段
SELECT m.id, m.name, m.city
FROM member m
JOIN (SELECT id FROM member ORDER BY id LIMIT 1000000, 10) t ON t.id = m.id;

-- ③ 游标分页：记住上一页最后一条的 id，彻底摆脱 offset
SELECT id, name, city FROM member WHERE id > 1000000 ORDER BY id LIMIT 10;

-- ④ 覆盖索引：翻页阶段只取索引里就有的列，不回表
SELECT id FROM member ORDER BY id LIMIT 1000000, 10;'
FROM lesson WHERE slug = 'mysql-deep-paging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'① 的成本是 offset + n 次索引查找，走二级索引时还要加 offset + n 次回表。② 把回表次数从 offset + n 降到 n：子查询只在 idx 上跑，拿到 10 个 id 后再回表 10 次，代价主要剩「扫 offset 行索引」，通常能快几倍到几十倍，但仍是线性增长。③ 是唯一真正与页数无关的方案：WHERE id > 上一页最后 id 直接从 B+ 树定位起点，扫 10 行就停，复杂度 O(n)。代价是接口必须改成「传游标」而不是「传页码」，也就不能直接跳到第 500 页。④ 适合只需要 id 的场景（比如导出、批量任务），因为索引叶子就够用，完全不回表。'
FROM lesson WHERE slug = 'mysql-deep-paging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '三种分页方案对比',
'| 方案 | 写法要点 | 深翻页成本 | 适合场景 |
| --- | --- | --- | --- |
| LIMIT offset, n | 直接写 | 随 offset 线性增长，还要叠加回表 | 前几十页、后台管理 |
| 延迟关联 | 子查询只取主键再 JOIN | 仍扫 offset 行索引，但回表只剩 n 次 | 必须支持跳页的列表 |
| 游标分页 | WHERE id > 上页最后 id | O(n)，与页数无关 | 信息流、无限滚动、导出 |
| 覆盖索引 | 只 SELECT 索引内的列 | 免回表，仍扫 offset 行 | 只要主键或少量列的批处理 |
| 预计算页码 | 单独存每页起始 id | O(n) | 数据变动少的报表 |'
FROM lesson WHERE slug = 'mysql-deep-paging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'sql', '排序字段不在索引里时',
'-- 按非索引列排序：即使有 WHERE 过滤，仍要 filesort 全量排序
EXPLAIN SELECT id, name FROM member
WHERE city = ''杭州'' ORDER BY created_at DESC LIMIT 10;

-- 建联合索引把「过滤 + 排序」一次吃掉
ALTER TABLE member ADD KEY idx_city_created (city, created_at);

EXPLAIN SELECT id, name, created_at FROM member
WHERE city = ''杭州'' ORDER BY created_at DESC LIMIT 10;

-- 覆盖索引 + 游标，是列表页最省资源的组合
EXPLAIN SELECT id, name, created_at FROM member
WHERE city = ''杭州'' AND created_at < ''2026-06-01''
ORDER BY created_at DESC LIMIT 10;'
FROM lesson WHERE slug = 'mysql-deep-paging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '分页优化的四个坑',
'① 以为加了 LIMIT 就不会全表扫描：LIMIT 只限制返回行数，不限制扫描行数，深翻页照样扫百万行。② 游标分页用非唯一列做游标：created_at 有重复值时，WHERE created_at < x 会漏掉或重复同秒的数据，要么叠加主键做复合游标，要么只用唯一列。③ COUNT(*) 比数据本身还慢：列表页同时算总数时，可以把 count 改成近似值（SHOW TABLE STATUS 的 table_rows），或加缓存、只在第一页算一次。④ 排序字段类型不一致：ORDER BY 的列如果发生隐式转换（字符串列按数字排），索引顺序用不上，必然 filesort。'
FROM lesson WHERE slug = 'mysql-deep-paging';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 造 10 万行数据，分别测 LIMIT 0,10、LIMIT 50000,10、LIMIT 99990,10 的耗时，画出耗时随 offset 变化的曲线。② 用延迟关联改写上面最慢的那条，对比耗时并解释省下来的是哪部分开销。③ 把列表接口改成游标分页，处理 created_at 重复值的情况，写出带复合游标（created_at + id）的 SQL。④ 为「按城市筛、按发布时间倒序、只返回 id 和标题」的列表页设计一个覆盖索引，并用 EXPLAIN 确认 Extra 里出现 Using index。'
FROM lesson WHERE slug = 'mysql-deep-paging';

-- 内容版本号同步（方便在课程页区分「已扩充」的课时）
UPDATE lesson
SET content_version = '0.2.0'
WHERE slug IN ('mysql-btree-cluster', 'mysql-composite-index', 'mysql-explain',
               'mysql-slowlog', 'mysql-locks', 'mysql-deep-paging');
