package com.codepath.content.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("course")
public class Course {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long categoryId;
    private String slug;
    private String title;
    private String summary;
    private String difficulty;
    private String coverUrl;
    private String status;
    private LocalDateTime updatedAt;
    private LocalDateTime createdAt;
}
