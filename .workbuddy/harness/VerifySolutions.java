package com.codepath.judge.sandbox;

import com.codepath.judge.api.JudgeDtos;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 从迁移脚本里把 solution_md 原样抠出来，按语言跑真实用例，验证「参考答案里的代码」是可 AC 的。
 */
public class VerifySolutions {

    static final Path SQL = Path.of("codepath-api/src/main/resources/db/migration/V102__problem_solutions_with_code.sql");

    /** 用例：slug -> 若干组 [输入, 期望输出] */
    static final Map<String, String[][]> CASES = new LinkedHashMap<>();
    static {
        CASES.put("sum-two-numbers", new String[][]{{"1 2\n", "3\n"}, {"10 -3\n", "7\n"}, {"-7 7\n", "0\n"}});
        CASES.put("max-of-two", new String[][]{{"3 5\n", "5\n"}, {"9 2\n", "9\n"}, {"-4 -9\n", "-4\n"}});
        CASES.put("count-digits", new String[][]{{"12345\n", "5\n"}, {"0\n", "1\n"}, {"9\n", "1\n"}});
        CASES.put("reverse-string", new String[][]{{"abc\n", "cba\n"}, {"a b c\n", "c b a\n"}});
        CASES.put("fizzbuzz-n", new String[][]{{"5\n", "1\n2\nFizz\n4\nBuzz\n"}, {"15\n",
                "1\n2\nFizz\n4\nBuzz\nFizz\n7\n8\nFizz\nBuzz\n11\nFizz\n13\n14\nFizzBuzz\n"}});
        CASES.put("abs-diff", new String[][]{{"3 10\n", "7\n"}, {"-5 2\n", "7\n"}});
        CASES.put("sum-1-to-n", new String[][]{{"3\n", "6\n"}, {"1\n", "1\n"}, {"100\n", "5050\n"}});
        CASES.put("parity-check", new String[][]{{"4\n", "even\n"}, {"7\n", "odd\n"}, {"-1\n", "odd\n"}});
        CASES.put("char-count", new String[][]{{"abc\n", "3\n"}, {"a b\n", "3\n"}, {"\n", "0\n"}});
        CASES.put("min-of-three", new String[][]{{"3 1 2\n", "1\n"}, {"9 9 9\n", "9\n"}, {"-2 0 -5\n", "-5\n"}});
        CASES.put("is-palindrome-digits", new String[][]{{"121\n", "YES\n"}, {"10\n", "NO\n"}, {"0\n", "YES\n"}, {"1221\n", "YES\n"}});
    }

    public static void main(String[] args) throws Exception {
        String sql = Files.readString(SQL, StandardCharsets.UTF_8);
        Map<String, String> solutions = new LinkedHashMap<>();
        Pattern p = Pattern.compile("UPDATE problem SET solution_md = '((?:[^']|'')*)'\\s*\\nWHERE slug = '([a-z0-9-]+)';", Pattern.DOTALL);
        Matcher m = p.matcher(sql);
        while (m.find()) {
            solutions.put(m.group(2), unescape(m.group(1)));
        }
        System.out.println("parsed solutions: " + solutions.keySet());

        int fail = 0;
        LocalProcessExecutor exec = new LocalProcessExecutor();
        for (Map.Entry<String, String> e : solutions.entrySet()) {
            String slug = e.getKey();
            Map<String, String> blocks = fences(e.getValue());
            System.out.println("\n== " + slug + "  语言：" + blocks.keySet());
            for (Map.Entry<String, String> b : blocks.entrySet()) {
                String lang = b.getKey();
                String code = b.getValue();
                String[][] cases = CASES.getOrDefault(slug, new String[0][]);
                List<SandboxJob.SandboxCase> list = new ArrayList<>();
                for (int i = 0; i < cases.length; i++) {
                    list.add(SandboxJob.SandboxCase.builder()
                            .index(i + 1).input(cases[i][0]).expectedOutput(cases[i][1]).sample(i == 0).build());
                }
                SandboxJob job = SandboxJob.builder().language(lang).code(code)
                        .timeLimitMs(2000).memoryLimitMb(256).cases(list).build();
                List<JudgeDtos.CaseResult> results = exec.runAll(job);
                StringBuilder sb = new StringBuilder();
                boolean ok = true;
                for (JudgeDtos.CaseResult r : results) {
                    boolean pass = "AC".equals(r.getVerdict());
                    ok &= pass;
                    sb.append("  #").append(r.getIndex()).append(' ').append(r.getVerdict());
                    if (!pass) {
                        sb.append(" msg=").append(oneLine(String.valueOf(r.getMessage())));
                        sb.append(" out=").append(oneLine(String.valueOf(r.getStdout())));
                    }
                }
                if (!ok) fail++;
                System.out.println((ok ? "PASS " : "FAIL ") + pad(lang, 10) + sb);
            }
        }
        System.out.println("\n" + (fail == 0 ? "ALL PASS" : "FAILED " + fail));
        System.exit(fail == 0 ? 0 : 1);
    }

    static String pad(String s, int n) {
        return s.length() >= n ? s : s + " ".repeat(n - s.length());
    }

    static String oneLine(String s) {
        String t = s.replace("\r\n", "\\n").replace("\n", "\\n");
        return t.length() > 120 ? t.substring(0, 120) + "…" : t;
    }

    /** SQL 字面量反转义：'' -> ' ，\n -> 换行，\\ -> \ */
    static String unescape(String raw) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < raw.length(); i++) {
            char c = raw.charAt(i);
            if (c == '\'' && i + 1 < raw.length() && raw.charAt(i + 1) == '\'') {
                sb.append('\'');
                i++;
            } else if (c == '\\' && i + 1 < raw.length()) {
                char n = raw.charAt(++i);
                switch (n) {
                    case 'n' -> sb.append('\n');
                    case 't' -> sb.append('\t');
                    case 'r' -> sb.append('\r');
                    case '\\' -> sb.append('\\');
                    default -> sb.append(n);
                }
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }

    /** 抠出 ```lang ... ``` 块 */
    static Map<String, String> fences(String md) {
        Map<String, String> out = new LinkedHashMap<>();
        String[] lines = md.split("\n", -1);
        for (int i = 0; i < lines.length; i++) {
            String line = lines[i].trim();
            if (!line.startsWith("```")) continue;
            String lang = line.substring(3).trim();
            StringBuilder buf = new StringBuilder();
            i++;
            while (i < lines.length && !lines[i].trim().startsWith("```")) {
                if (buf.length() > 0) buf.append('\n');
                buf.append(lines[i]);
                i++;
            }
            out.put(lang, buf.toString());
        }
        return out;
    }
}
