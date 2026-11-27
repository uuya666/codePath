package com.codepath.content.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("content_block")
public class ContentBlock {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long lessonId;
    private String blockType;
    private Integer sortOrder;
    private String language;
    private String title;
    private String bodyMd;
    private String externalUrl;
}
