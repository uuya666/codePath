package com.codepath.judge.sandbox;

import com.codepath.judge.api.JudgeDtos;

import java.util.ArrayList;
import java.util.List;

/**
 * 本地模拟判题（测试 / 显式 mock）。
 *
 * <p>只用于练习沙箱演示：题库判题（expectedOutput != null）无法真实执行，
 * 一律返回 SYSTEM_ERROR，绝不返回 AC，避免把错误答案判为正确。
 */
public class MockSandboxExecutor implements SandboxExecutor {

    private static final String NOT_REAL_SANDBOX =
            "未启用真实沙箱，无法判定对错；请配置 Docker 沙箱或在支持的语言下使用本机判题";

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
            int index = c.getIndex() > 0 ? c.getIndex() : i;
            // 练习沙箱：expectedOutput == null，不比对答案
            if (c.getExpectedOutput() == null) {
                results.add(JudgeDtos.CaseResult.builder()
                        .index(index)
                        .verdict("AC")
                        .timeMs(8 + i)
                        .memoryKb(1024)
                        .sample(c.isSample())
                        .message("当前为 mock 沙箱，未真实执行。构建 Docker 镜像后可在此运行代码。")
                        .stdout(mockPlaygroundStdout(job.getLanguage(), code, c.getInput()))
                        .build());
                continue;
            }
            // 题库判题：mock 没有执行能力，不能给出 AC/WA，只能报告系统错误
            results.add(JudgeDtos.CaseResult.builder()
                    .index(index)
                    .verdict("SYSTEM_ERROR")
                    .timeMs(0)
                    .memoryKb(null)
                    .sample(c.isSample())
                    .message(NOT_REAL_SANDBOX)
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
}
