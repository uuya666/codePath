package com.codepath.user.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("cp_user")
public class User {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String username;
    private String passwordHash;
    private String displayName;
    /** 头像：外链或 data URL（前端压缩后写入） */
    private String avatarUrl;
    private String role;
    private String targetRole;
    private Integer prepareWeeks;
    private Long learningPathId;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
