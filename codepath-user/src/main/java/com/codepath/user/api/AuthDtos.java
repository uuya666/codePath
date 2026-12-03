package com.codepath.user.api;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Builder;
import lombok.Data;

public final class AuthDtos {
    private AuthDtos() {}

    @Data
    public static class RegisterRequest {
        @NotBlank
        @Size(min = 3, max = 32)
        private String username;
        @NotBlank
        @Size(min = 6, max = 64)
        private String password;
        @NotBlank
        private String displayName;
        private String targetRole;
        private Integer prepareWeeks;
        private Long learningPathId;
    }

    @Data
    public static class LoginRequest {
        @NotBlank
        private String username;
        @NotBlank
        private String password;
    }

    @Data
    @Builder
    public static class AuthResponse {
        private String token;
        private Long userId;
        private String username;
        private String displayName;
        private String avatarUrl;
        private String role;
        private String targetRole;
        private Long learningPathId;
    }

    @Data
    public static class SelectPathRequest {
        @NotBlank
        private String targetRole;
        private Integer prepareWeeks;
        private Long learningPathId;
    }

    @Data
    public static class UpdateProfileRequest {
        @Size(min = 1, max = 64)
        private String displayName;
        private String targetRole;
        private Integer prepareWeeks;
        /** null=不改；空串=清除头像；建议前端压成小图 data URL */
        private String avatarUrl;
    }

    @Data
    public static class ChangePasswordRequest {
        @NotBlank
        private String currentPassword;
        @NotBlank
        @Size(min = 6, max = 64)
        private String newPassword;
    }

    @Data
    @Builder
    public static class ProfileView {
        private Long userId;
        private String username;
        private String displayName;
        private String avatarUrl;
        private String role;
        private String targetRole;
        private Integer prepareWeeks;
        private Long learningPathId;
    }
}
