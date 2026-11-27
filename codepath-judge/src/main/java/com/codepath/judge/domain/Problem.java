package com.codepath.judge.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("problem")
public class Problem {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String slug;
    private String title;
    private String difficulty;
    private String descriptionMd;
    private Integer timeLimitMs;
    private Integer memoryLimitMb;
    private String sourceUrl;
    private String licenseInfo;
    private String contentVersion;
    private String reviewer;
    private LocalDateTime reviewedAt;
    private String status;
}
