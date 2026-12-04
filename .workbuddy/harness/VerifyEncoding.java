package com.codepath.judge.sandbox;

import com.codepath.judge.api.JudgeDtos;

import java.util.ArrayList;
import java.util.List;

/** 独立复验：只调 LocalProcessExecutor，不发 HTTP、不经过 Spring。 */
public class VerifyEncoding {

    static int fail = 0;

    public static void main(String[] args) {
        // 1. Java 缺分号（截图那条）
        caseRun("1 Java 缺分号", "java",
                "import java.util.*;\npublic class Main {\n  public static void main(String[] a) {\n    int sum = 0, in = 1;\n    sum *= in\n    System.out.println(sum);\n  }\n}\n",
                null, "CE");
        // 2. Java 运行时异常
        caseRun("2 Java 1/0", "java",
                "public class Main {\n  public static void main(String[] a) {\n    int x = 1 / 0;\n    System.out.println(x);\n  }\n}\n",
                null, "RE");
        // 3. Python 语法错
        caseRun("3 Python 语法错", "python", "print(\n", null, "RE");
        // 4. Python 中文输出
        caseRun("4 Python 中文输出", "python", "print(\"中文测试\")\n", "中文测试", "AC");
        // 5. Python 读中文 stdin
        caseRun("5 Python 读中文输入", "python", "s = input()\nprint(s)\n", "中文输入", "AC", "中文输入\n");
        // 6. Java 中文输出
        caseRun("6 Java 中文输出", "java",
                "public class Main {\n  public static void main(String[] a) {\n    System.out.println(\"中文输出\");\n  }\n}\n",
                "中文输出", "AC");
        // 7. Python 吐 GBK 字节（专验第二级回退）
        caseRun("7 Python 吐 GBK 字节", "python",
                "import sys\nsys.stdout.buffer.write(\"中文\".encode('gbk'))\n", "中文", "AC");
        // 8-12 回归
        caseRun("8 print(1+2) vs 3", "python", "print(1+2)\n", "3", "AC");
        caseRun("9 print(1+3) vs 3", "python", "print(1+3)\n", "3", "WA");
        caseRun("10 尾随空行", "python", "print(3)\n", "3\n\n", "AC");
        caseRun("11 cpp 不支持", "cpp", "int main(){}\n", "x", "SYSTEM_ERROR");
        caseRun("12 死循环 TLE", "python", "while True:\n    pass\n", null, "TLE");

        System.out.println(fail == 0 ? "ALL PASS" : ("FAILED " + fail));
        System.exit(fail == 0 ? 0 : 1);
    }

    static void caseRun(String tag, String lang, String code, String expected, String wantVerdict) {
        caseRun(tag, lang, code, expected, wantVerdict, null);
    }

    static void caseRun(String tag, String lang, String code, String expected, String wantVerdict, String stdin) {
        SandboxJob.SandboxCase c = SandboxJob.SandboxCase.builder()
                .index(1).input(stdin).expectedOutput(expected).sample(true).build();
        SandboxJob job = SandboxJob.builder()
                .language(lang).code(code).timeLimitMs(1000).memoryLimitMb(256)
                .cases(List.of(c)).build();
        List<JudgeDtos.CaseResult> results = new LocalProcessExecutor().runAll(job);
        JudgeDtos.CaseResult r = results.isEmpty() ? null : results.get(0);
        String verdict = r == null ? "NULL" : r.getVerdict();
        String msg = r == null ? "" : String.valueOf(r.getMessage());
        String out = r == null ? "" : String.valueOf(r.getStdout());
        boolean noBad = !msg.contains("\uFFFD") && !out.contains("\uFFFD");
        boolean ok = wantVerdict.equals(verdict) && noBad;
        if (!ok) fail++;
        List<String> bits = new ArrayList<>();
        bits.add(ok ? "PASS" : "FAIL");
        bits.add("verdict=" + verdict);
        bits.add("want=" + wantVerdict);
        bits.add("U+FFFD=" + !noBad);
        if (!msg.isEmpty() && !" ".equals(msg)) bits.add("msg=" + oneLine(msg));
        if (!out.isEmpty()) bits.add("stdout=" + oneLine(out));
        System.out.println(tag + " -> " + String.join(" | ", bits));
    }

    static String oneLine(String s) {
        String t = s.replace("\r\n", "\\n").replace("\n", "\\n").replace("\t", "  ");
        return t.length() > 160 ? t.substring(0, 160) + "…" : t;
    }
}
