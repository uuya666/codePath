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
    public static class DailyProblem {
        /** yyyy-MM-dd（Asia/Shanghai） */
        private String date;
        private Long id;
        private String slug;
        private String title;
        private String difficulty;
    }

    @Data
    @Builder
    public static class ProblemAttempt {
        private Long problemId;
        private String slug;
        private int attempts;
        private boolean solved;
        /** 优先 AC，否则最近一次 verdict */
        private String verdictSummary;
    }

    @Data
    @Builder
    public static class ProblemView {
        private Long id;
        private String slug;
        private String title;
        private String difficulty;
        private String descriptionMd;
        private String hintMd;
        private String solutionMd;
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
        /** 运行标准输出（练习沙箱 / 调试用；判题可不填） */
        private String stdout;
    }

    @Data
    public static class PracticeRunRequest {
        @NotBlank
        private String language;
        @NotBlank
        private String code;
        /** 可选标准输入 */
        private String stdin;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PracticeRunResponse {
        private String verdict;
        private String stdout;
        private String message;
        private Integer timeMs;
        private String sandbox;
    }

    /** 批量删除入参：一次提交的 id 列表 */
    @Data
    public static class BatchDeleteRequest {
        private List<Long> ids;
    }

    /** 批量删除结果：删掉了几条、哪些因为「不是本人 / 判题中」被跳过 */
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class BatchDeleteResult {
        private int deleted;
        private List<Long> skipped;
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
