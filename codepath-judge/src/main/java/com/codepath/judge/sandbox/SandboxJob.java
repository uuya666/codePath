package com.codepath.judge.sandbox;

import lombok.Builder;
import lombok.Data;

import java.util.List;

@Data
@Builder
public class SandboxJob {
    private String language;
    private String code;
    private int timeLimitMs;
    private int memoryLimitMb;
    private List<SandboxCase> cases;

    @Data
    @Builder
    public static class SandboxCase {
        private int index;
        private String input;
        private String expectedOutput;
        private boolean sample;
    }
}
