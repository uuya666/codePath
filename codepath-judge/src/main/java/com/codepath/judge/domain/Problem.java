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
    /** 思路提示：只给方向，不给可复制 AC 代码 */
    private String hintMd;
    /** 参考答案说明：可含思路与伪代码，避免整段可提交源码 */
    private String solutionMd;
    private Integer timeLimitMs;
    private Integer memoryLimitMb;
    private String sourceUrl;
    private String licenseInfo;
    private String contentVersion;
    private String reviewer;
    private LocalDateTime reviewedAt;
    private String status;
}
