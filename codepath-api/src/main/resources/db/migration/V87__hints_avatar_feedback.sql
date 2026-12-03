-- 题库提示/答案、用户头像、问题反馈（来自桌面 11.md 待做）

ALTER TABLE problem ADD COLUMN hint_md LONGTEXT NULL;
ALTER TABLE problem ADD COLUMN solution_md LONGTEXT NULL;

ALTER TABLE cp_user ADD COLUMN avatar_url LONGTEXT NULL;

CREATE TABLE IF NOT EXISTS user_feedback (
    id           BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id      BIGINT       NULL,
    category     VARCHAR(32)  NOT NULL DEFAULT 'OTHER',
    title        VARCHAR(200) NOT NULL,
    body_md      LONGTEXT     NOT NULL,
    contact      VARCHAR(128) NULL,
    status       VARCHAR(32)  NOT NULL DEFAULT 'OPEN',
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 演示题补提示与参考思路（不含可复制完整 AC 代码）
UPDATE problem SET
  hint_md = '先读入两个整数，再输出它们的和。注意输入可能跨行或含负号。',
  solution_md = '标准做法：一次读入 a、b，打印 a+b。边界是负数与较大绝对值，语言注意溢出类型即可。'
WHERE slug = 'sum-two-numbers' AND (hint_md IS NULL OR hint_md = '');

UPDATE problem SET
  hint_md = '比较大小即可，不必排序整个数组。',
  solution_md = '读入 a、b，输出 a>b ? a : b（或语言内置 max）。'
WHERE slug = 'max-of-two' AND (hint_md IS NULL OR hint_md = '');

UPDATE problem SET
  hint_md = '反复除以 10 并计数，直到变成 0；单独处理 n=0。',
  solution_md = '若 n=0 答案是 1；否则 while(n>0){ n/=10; cnt++; }。'
WHERE slug = 'count-digits' AND (hint_md IS NULL OR hint_md = '');

UPDATE problem SET
  hint_md = '从两端向中间交换，或直接用语言自带反转。',
  solution_md = '读入整行字符串，反转字符序列后输出。注意保留原字符，不要 trim 掉空格除非题面要求。'
WHERE slug = 'reverse-string' AND (hint_md IS NULL OR hint_md = '');

UPDATE problem SET
  hint_md = '按 1..n 枚举；先判断 15 的倍数，再分别判断 3 与 5。',
  solution_md = '循环 i=1..n：若 i%15==0 输出 FizzBuzz；否则若 %3 输出 Fizz；否则若 %5 输出 Buzz；否则输出 i。'
WHERE slug = 'fizzbuzz-n' AND (hint_md IS NULL OR hint_md = '');
