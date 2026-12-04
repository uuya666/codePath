-- 修复测试用例里被写成字面量的换行/制表符。
--
-- 背景：种子脚本按 MySQL 习惯写 '1 2\n'，MySQL 会把它解释成真换行；
-- 但 H2（MODE=MySQL）不处理反斜杠转义，落库的就是「反斜杠 + n」两个字符。
-- 结果真机判题时程序读到的是 "1 2\n" 这 4 个字符，input().split() 抛 ValueError，
-- 全部用例必然 RE —— 这也是此前只有 mock 判题才「全 AC」的原因。
--
-- 注意搜索串不能写成 '\n'：在 MySQL 上那已经是一个换行符，替换等于空操作。
-- 统一用 CONCAT(CHAR(92), 'n') 拼出「反斜杠 + n」，两个引擎语义一致；重复执行无副作用。

UPDATE test_case
SET input_data = REPLACE(
    REPLACE(
      REPLACE(input_data, CONCAT(CHAR(92), 'r'), ''),
      CONCAT(CHAR(92), 'n'), CHAR(10)),
    CONCAT(CHAR(92), 't'), CHAR(9));

UPDATE test_case
SET expected_output = REPLACE(
    REPLACE(
      REPLACE(expected_output, CONCAT(CHAR(92), 'r'), ''),
      CONCAT(CHAR(92), 'n'), CHAR(10)),
    CONCAT(CHAR(92), 't'), CHAR(9));
