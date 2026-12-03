-- 题库加题：若干已发布演示题（含提示 / 参考答案 / 用例）

INSERT INTO problem (slug, title, difficulty, description_md, hint_md, solution_md,
                     time_limit_ms, memory_limit_mb, source_url, license_info, content_version,
                     reviewer, reviewed_at, status)
SELECT 'abs-diff', '两数之差绝对值', 'EASY',
       '输入两个整数 a、b，输出 |a-b|。\n\n**输入**\n\n一行两个整数。\n\n**输出**\n\n一行一个非负整数。',
       '先求差再取绝对值，或用条件交换保证大减小。',
       '读入 a、b，输出 Math.abs(a-b)（或等价写法）。注意负数差值。',
       2000, 256, 'https://example.invalid/abs-diff', '演示题目·原创', '0.1.0',
       'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'abs-diff');

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, '3 10\n', '7\n', TRUE, 1, '0.1.0' FROM problem p WHERE p.slug = 'abs-diff'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 1);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 2, '-5 2\n', '7\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'abs-diff'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 2);

INSERT INTO problem (slug, title, difficulty, description_md, hint_md, solution_md,
                     time_limit_ms, memory_limit_mb, source_url, license_info, content_version,
                     reviewer, reviewed_at, status)
SELECT 'sum-1-to-n', '前 n 项和', 'EASY',
       '输入正整数 n（1 ≤ n ≤ 10000），输出 1+2+…+n。\n\n**输入**\n\n一行一个整数 n。\n\n**输出**\n\n一行一个整数。',
       '可用公式 n(n+1)/2，也可用循环累加。注意整除时机。',
       '优先用公式：ans = n * (n + 1) / 2；在 32 位语言里可先用 64 位再转回。',
       2000, 256, 'https://example.invalid/sum-1-to-n', '演示题目·原创', '0.1.0',
       'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'sum-1-to-n');

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, '3\n', '6\n', TRUE, 1, '0.1.0' FROM problem p WHERE p.slug = 'sum-1-to-n'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 1);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 2, '1\n', '1\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'sum-1-to-n'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 2);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 3, '100\n', '5050\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'sum-1-to-n'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 3);

INSERT INTO problem (slug, title, difficulty, description_md, hint_md, solution_md,
                     time_limit_ms, memory_limit_mb, source_url, license_info, content_version,
                     reviewer, reviewed_at, status)
SELECT 'parity-check', '奇偶判断', 'EASY',
       '输入一个整数 x，若为偶数输出 `even`，奇数输出 `odd`（小写，不含引号）。\n\n**输入**\n\n一行一个整数。\n\n**输出**\n\n一行一个单词。',
       '用取模：x % 2 == 0 为偶数。注意负数在部分语言里取模符号跟随被除数。',
       '读入 x；若 x 对 2 取模为 0 输出 even，否则 odd。可用位运算 (x & 1) 判断奇偶（注意符号扩展）。',
       2000, 256, 'https://example.invalid/parity-check', '演示题目·原创', '0.1.0',
       'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'parity-check');

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, '4\n', 'even\n', TRUE, 1, '0.1.0' FROM problem p WHERE p.slug = 'parity-check'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 1);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 2, '7\n', 'odd\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'parity-check'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 2);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 3, '-1\n', 'odd\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'parity-check'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 3);

INSERT INTO problem (slug, title, difficulty, description_md, hint_md, solution_md,
                     time_limit_ms, memory_limit_mb, source_url, license_info, content_version,
                     reviewer, reviewed_at, status)
SELECT 'char-count', '统计字符数', 'EASY',
       '输入一行字符串（可能为空），输出其字符个数（按 Unicode 码点计，与常见编程题「字符串长度」一致即可）。\n\n**输入**\n\n一行文本（可能含空格）。\n\n**输出**\n\n一行一个整数。',
       '整行读入后取 length；不要用按空白 split。',
       '读入整行（含空串），输出字符串长度。Java 用 scanner.nextLine()；Python 注意 rstrip 换行即可。',
       2000, 256, 'https://example.invalid/char-count', '演示题目·原创', '0.1.0',
       'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'char-count');

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, 'abc\n', '3\n', TRUE, 1, '0.1.0' FROM problem p WHERE p.slug = 'char-count'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 1);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 2, 'a b\n', '3\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'char-count'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 2);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 3, '\n', '0\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'char-count'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 3);

INSERT INTO problem (slug, title, difficulty, description_md, hint_md, solution_md,
                     time_limit_ms, memory_limit_mb, source_url, license_info, content_version,
                     reviewer, reviewed_at, status)
SELECT 'min-of-three', '三数最小值', 'EASY',
       '输入三个整数 a、b、c，输出其中的最小值。\n\n**输入**\n\n一行三个整数。\n\n**输出**\n\n一行一个整数。',
       '两两比较，或调用语言内置 min。',
       '读入三个数，输出 min(a, min(b, c))。',
       2000, 256, 'https://example.invalid/min-of-three', '演示题目·原创', '0.1.0',
       'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'min-of-three');

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, '3 1 2\n', '1\n', TRUE, 1, '0.1.0' FROM problem p WHERE p.slug = 'min-of-three'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 1);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 2, '9 9 9\n', '9\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'min-of-three'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 2);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 3, '-2 0 -5\n', '-5\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'min-of-three'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 3);

INSERT INTO problem (slug, title, difficulty, description_md, hint_md, solution_md,
                     time_limit_ms, memory_limit_mb, source_url, license_info, content_version,
                     reviewer, reviewed_at, status)
SELECT 'is-palindrome-digits', '数字回文', 'MEDIUM',
       '输入一个非负整数 n（0 ≤ n ≤ 10^9），判断其十进制表示是否回文。是则输出 `YES`，否则 `NO`。\n\n**输入**\n\n一行一个整数。\n\n**输出**\n\n一行 YES 或 NO。',
       '转成字符串后双指针；或反转数字后与原数比较（注意前导零只对 0 本身有意义）。',
       '将 n 转为字符串 s，检查 s[i]==s[len-1-i]。或数学反转：rev=0; x=n; while(x){rev=rev*10+x%10;x/=10;} 比较 rev==n。',
       2000, 256, 'https://example.invalid/is-palindrome-digits', '演示题目·原创', '0.1.0',
       'seed-reviewer', CURRENT_TIMESTAMP, 'PUBLISHED'
WHERE NOT EXISTS (SELECT 1 FROM problem WHERE slug = 'is-palindrome-digits');

INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 1, '121\n', 'YES\n', TRUE, 1, '0.1.0' FROM problem p WHERE p.slug = 'is-palindrome-digits'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 1);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 2, '10\n', 'NO\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'is-palindrome-digits'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 2);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 3, '0\n', 'YES\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'is-palindrome-digits'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 3);
INSERT INTO test_case (problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
SELECT p.id, 4, '1221\n', 'YES\n', FALSE, 1, '0.1.0' FROM problem p WHERE p.slug = 'is-palindrome-digits'
  AND NOT EXISTS (SELECT 1 FROM test_case tc WHERE tc.problem_id = p.id AND tc.sort_order = 4);
