package com.codepath.judge.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("judge_result")
public class JudgeResult {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long submissionId;
    private String verdictSummary;
    private Integer passedCount;
    private Integer totalCount;
    private Integer maxTimeMs;
    private Integer maxMemoryKb;
    private String systemError;
    private String caseResultsJson;
    private LocalDateTime finishedAt;
}
