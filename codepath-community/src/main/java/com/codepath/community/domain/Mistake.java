package com.codepath.community.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("mistake")
public class Mistake {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long userId;
    private Long problemId;
    private Long lastSubmissionId;
    private String lastCodeHash;
    private String note;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
