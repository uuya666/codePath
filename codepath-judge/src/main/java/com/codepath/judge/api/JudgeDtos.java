package com.codepath.judge.api;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

public final class JudgeDtos {
    private JudgeDtos() {}

    @Data
    @Builder
    public static class ProblemSummary {
        private Long id;
        private String slug;
        private String title;
        private String difficulty;
    }

    @Data
    @Builder
    public static class ProblemView {
        private Long id;
        private String slug;
        private String title;
        private String difficulty;
        private String descriptionMd;
        private Integer timeLimitMs;
        private Integer memoryLimitMb;
        private List<SampleCase> samples;
    }

    @Data
    @Builder
    public static class SampleCase {
        private String input;
        private String output;
    }

    @Data
    public static class SubmitRequest {
        @NotNull
        private Long problemId;
        @NotBlank
        private String language;
        @NotBlank
        private String code;
        /** 可选：在比赛中提交时传入 */
        private Long contestId;
    }

    @Data
    @Builder
    public static class SubmitResponse {
        private Long submissionId;
        private String status;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class CaseResult {
        private int index;
        private String verdict;
        private Integer timeMs;
        private Integer memoryKb;
        private boolean sample;
        private String message;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class SubmissionStatus {
        private Long submissionId;
        private String status;
        private String verdictSummary;
        private Integer passedCount;
        private Integer totalCount;
        private Integer maxTimeMs;
        private Integer maxMemoryKb;
        private String systemError;
        private List<CaseResult> cases;
    }

    @Data
    @Builder
    public static class SubmissionSummary {
        private Long submissionId;
        private Long problemId;
        private String problemSlug;
        private String problemTitle;
        private String language;
        private String status;
        private String verdictSummary;
        private String createdAt;
    }
}
