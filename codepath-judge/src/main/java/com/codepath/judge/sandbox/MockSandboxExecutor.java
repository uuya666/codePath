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
            String expected = c.getExpectedOutput() == null ? "" : c.getExpectedOutput().trim();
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

    private static boolean looksLikeCorrectSum(String code, String expected) {
        String normalized = code.toLowerCase(Locale.ROOT);
        return (normalized.contains("a+b")
                || (normalized.contains("+") && normalized.contains("print"))
                || normalized.contains("system.out")
                || normalized.contains("cout"))
                && !expected.isBlank();
    }
}
