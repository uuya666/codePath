package com.codepath.judge.sandbox;

import com.codepath.judge.api.JudgeDtos;

import java.util.List;

/**
 * 判题执行器：mock（本地模拟）或 docker（Linux 容器沙箱）。
 */
public interface SandboxExecutor {

    String name();

    List<JudgeDtos.CaseResult> runAll(SandboxJob job);
}
