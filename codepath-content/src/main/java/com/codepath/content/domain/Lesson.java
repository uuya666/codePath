package com.codepath.content.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("lesson")
public class Lesson {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long chapterId;
    private Long courseId;
    private String slug;
    private String title;
    private Integer sortOrder;
    private String sourceUrl;
    private String licenseInfo;
    private String contentVersion;
    private String reviewer;
    private LocalDateTime reviewedAt;
    private LocalDateTime verifiedAt;
    private String status;

    public boolean isPublishable() {
        return sourceUrl != null && !sourceUrl.isBlank()
                && licenseInfo != null && !licenseInfo.isBlank()
                && contentVersion != null && !contentVersion.isBlank()
                && reviewer != null && !reviewer.isBlank()
                && reviewedAt != null;
    }
}
