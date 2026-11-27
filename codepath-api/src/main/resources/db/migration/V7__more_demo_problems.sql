-- mvp-defaults：seed_problems ≈ 5；补齐已发布演示题与内容块样例

INSERT INTO problem (slug, title, difficulty, description_md, time_limit_ms, memory_limit_mb,
                     source_url, license_info, content_version, reviewer, reviewed_at, status)
SELECT 'max-of-two', '两数较大值', 'EASY',
       '输入两个整数 a、b，输出较大值。', 2000, 256,
       'https://example.invalid/max-of-two', '演示题目·原创', '0.1.0', 'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'max-of-two');

INSERT INTO problem (slug, title, difficulty, description_md, time_limit_ms, memory_limit_mb,
                     source_url, license_info, content_version, reviewer, reviewed_at, status)
SELECT 'count-digits', '统计位数', 'EASY',
       '输入一个非负整数 n，输出其十进制位数。', 2000, 256,
       'https://example.invalid/count-digits', '演示题目·原创', '0.1.0', 'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'count-digits');

INSERT INTO problem (slug, title, difficulty, description_md, time_limit_ms, memory_limit_mb,
                     source_url, license_info, content_version, reviewer, reviewed_at, status)
SELECT 'reverse-string', '反转字符串', 'EASY',
       '输入一行字符串，输出反转后的结果。', 2000, 256,
       'https://example.invalid/reverse-string', '演示题目·原创', '0.1.0', 'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'reverse-string');

INSERT INTO problem (slug, title, difficulty, description_md, time_limit_ms, memory_limit_mb,
                     source_url, license_info, content_version, reviewer, reviewed_at, status)
SELECT 'fizzbuzz-n', 'FizzBuzz（演示）', 'MEDIUM',
       '输入正整数 n，对 1..n：3 的倍数输出 Fizz，5 的倍数输出 Buzz，15 的倍数输出 FizzBuzz，否则输出数字，每行一个。',
       2000, 256,
       'https://example.invalid/fizzbuzz-n', '演示题目·原创', '0.1.0', 'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'fizzbuzz-n');

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, '3 5\n', '5\n', TRUE, 1, '0.1.0'
FROM problem p WHERE p.slug = 'max-of-two'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id);

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 2, '9 2\n', '9\n', FALSE, 1, '0.1.0'
FROM problem p WHERE p.slug = 'max-of-two'
  AND (SELECT COUNT(*) FROM test_case tc WHERE tc.problem_id = p.id) = 1;

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, '12345\n', '5\n', TRUE, 1, '0.1.0'
FROM problem p WHERE p.slug = 'count-digits'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id);

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, 'abc\n', 'cba\n', TRUE, 1, '0.1.0'
FROM problem p WHERE p.slug = 'reverse-string'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id);

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, '5\n', '1\n2\nFizz\n4\nBuzz\n', TRUE, 1, '0.1.0'
FROM problem p WHERE p.slug = 'fizzbuzz-n'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id);

INSERT INTO problem_knowledge (problem_id, knowledge_point_id)
SELECT p.id, 1 FROM problem p
WHERE p.slug IN ('max-of-two', 'count-digits')
  AND NOT EXISTS (SELECT 1 FROM problem_knowledge pk WHERE pk.problem_id = p.id AND pk.knowledge_point_id = 1);

INSERT INTO problem_knowledge (problem_id, knowledge_point_id)
SELECT p.id, 2 FROM problem p
WHERE p.slug IN ('reverse-string', 'fizzbuzz-n')
  AND NOT EXISTS (SELECT 1 FROM problem_knowledge pk WHERE pk.problem_id = p.id AND pk.knowledge_point_id = 2);

INSERT INTO lesson_problem (lesson_id, problem_id)
SELECT l.id, p.id FROM lesson l, problem p
WHERE l.slug = 'oop-basics' AND p.slug = 'max-of-two'
  AND NOT EXISTS (SELECT 1 FROM lesson_problem lp WHERE lp.lesson_id = l.id AND lp.problem_id = p.id);

INSERT INTO lesson_problem (lesson_id, problem_id)
SELECT l.id, p.id FROM lesson l, problem p
WHERE l.slug = 'http-methods-status' AND p.slug IN ('count-digits', 'reverse-string')
  AND NOT EXISTS (SELECT 1 FROM lesson_problem lp WHERE lp.lesson_id = l.id AND lp.problem_id = p.id);

INSERT INTO lesson_problem (lesson_id, problem_id)
SELECT l.id, p.id FROM lesson l, problem p
WHERE l.slug = 'junit-first-test' AND p.slug = 'fizzbuzz-n'
  AND NOT EXISTS (SELECT 1 FROM lesson_problem lp WHERE lp.lesson_id = l.id AND lp.problem_id = p.id);

-- 给 OOP 节补 CODE / TIP（该节原先只有段落）
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT l.id, 'CODE', 90, 'java', '多态示意',
       'interface Shape { double area(); }\nclass Circle implements Shape {\n  public double area() { return 1; }\n}'
FROM lesson l
WHERE l.slug = 'oop-basics'
  AND NOT EXISTS (
    SELECT 1 FROM content_block cb WHERE cb.lesson_id = l.id AND cb.block_type = 'CODE'
  );

INSERT INTO content_block (lesson_id, block_type, sort_order, title, body_md)
SELECT l.id, 'TIP', 91, '面试提示', '回答多态时先定义，再举可替换实现的例子，最后谈边界。'
FROM lesson l
WHERE l.slug = 'oop-basics'
  AND NOT EXISTS (
    SELECT 1 FROM content_block cb WHERE cb.lesson_id = l.id AND cb.block_type = 'TIP'
  );
