package com.codepath.judge.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("submission")
public class Submission {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long userId;
    private Long problemId;
    /** 可选：比赛内提交 */
    private Long contestId;
    private String language;
    private String codeObjectKey;
    private String codeHash;
    /** 提交源码（MVP 本地持久化；生产可改对象存储） */
    private String sourceCode;
    private String status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
