package com.codepath.judge.sandbox;

import com.codepath.judge.api.JudgeDtos;

import java.util.List;

/**
 * 判题执行器：docker（Linux 容器沙箱）、local（本机运行时，开发用）或 mock（仅练习沙箱）。
 */
public interface SandboxExecutor {

    String name();

    List<JudgeDtos.CaseResult> runAll(SandboxJob job);
}
