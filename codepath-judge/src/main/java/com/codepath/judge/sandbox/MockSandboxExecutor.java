package com.codepath.judge.sandbox;

import com.codepath.judge.api.JudgeDtos;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * 本地模拟判题（测试 / auto 降级 / 显式 mock）。
 */
public class MockSandboxExecutor implements SandboxExecutor {

    @Override
    public String name() {
        return "mock";
    }

    @Override
    public List<JudgeDtos.CaseResult> runAll(SandboxJob job) {
        List<JudgeDtos.CaseResult> results = new ArrayList<>();
        String code = job.getCode() == null ? "" : job.getCode();
        int i = 0;
        for (SandboxJob.SandboxCase c : job.getCases()) {
            i++;
            // 练习沙箱：expectedOutput == null，不比对答案
            if (c.getExpectedOutput() == null) {
                results.add(JudgeDtos.CaseResult.builder()
                        .index(c.getIndex() > 0 ? c.getIndex() : i)
                        .verdict("AC")
                        .timeMs(8 + i)
                        .memoryKb(1024)
                        .sample(c.isSample())
                        .message("当前为 mock 沙箱，未真实执行。构建 Docker 镜像后可在此运行代码。")
                        .stdout(mockPlaygroundStdout(job.getLanguage(), code, c.getInput()))
                        .build());
                continue;
            }
            String expected = c.getExpectedOutput().trim();
            boolean ok = code.contains(expected)
                    || looksLikeCorrectSum(code, expected);
            results.add(JudgeDtos.CaseResult.builder()
                    .index(c.getIndex() > 0 ? c.getIndex() : i)
                    .verdict(ok ? "AC" : "WA")
                    .timeMs(5 + i)
                    .memoryKb(1024)
                    .sample(c.isSample())
                    .message(ok ? null : "输出与期望不符")
                    .build());
        }
        return results;
    }

    private static String mockPlaygroundStdout(String language, String code, String stdin) {
        StringBuilder sb = new StringBuilder();
        sb.append("[mock] language=").append(language == null ? "?" : language).append('\n');
        if (stdin != null && !stdin.isBlank()) {
            sb.append("[mock] stdin bytes=").append(stdin.getBytes(java.nio.charset.StandardCharsets.UTF_8).length).append('\n');
        }
        sb.append("[mock] source lines=").append(code.split("\\R", -1).length).append('\n');
        return sb.toString();
    }

    private static boolean looksLikeCorrectSum(String code, String expected) {
        String normalized = code.toLowerCase(Locale.ROOT);
        return (normalized.contains("a+b")
                || (normalized.contains("+") && normalized.contains("print"))
                || normalized.contains("system.out")
                || normalized.contains("cout"))
                && !expected.isBlank();
    }
}
