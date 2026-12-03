package com.codepath.user.application;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.common.security.Role;
import com.codepath.user.api.AuthDtos;
import com.codepath.user.domain.User;
import com.codepath.user.infrastructure.UserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    @Transactional
    public AuthDtos.AuthResponse register(AuthDtos.RegisterRequest req) {
        Long exists = userMapper.selectCount(new LambdaQueryWrapper<User>()
                .eq(User::getUsername, req.getUsername()));
        if (exists != null && exists > 0) {
            throw new BizException(ErrorCode.CONFLICT, "用户名已存在");
        }
        User user = new User();
        user.setUsername(req.getUsername());
        user.setPasswordHash(passwordEncoder.encode(req.getPassword()));
        user.setDisplayName(req.getDisplayName());
        user.setRole(Role.USER.name());
        user.setTargetRole(req.getTargetRole());
        user.setPrepareWeeks(req.getPrepareWeeks());
        user.setLearningPathId(req.getLearningPathId() == null ? 1L : req.getLearningPathId());
        user.setCreatedAt(LocalDateTime.now());
        user.setUpdatedAt(LocalDateTime.now());
        userMapper.insert(user);
        return toAuth(user);
    }

    public AuthDtos.AuthResponse login(AuthDtos.LoginRequest req) {
        User user = userMapper.selectOne(new LambdaQueryWrapper<User>()
                .eq(User::getUsername, req.getUsername()));
        if (user == null || !passwordEncoder.matches(req.getPassword(), user.getPasswordHash())) {
            throw new BizException(ErrorCode.UNAUTHORIZED, "用户名或密码错误");
        }
        return toAuth(user);
    }

    @Transactional
    public AuthDtos.AuthResponse selectPath(Long userId, AuthDtos.SelectPathRequest req) {
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BizException(ErrorCode.NOT_FOUND, "用户不存在");
        }
        user.setTargetRole(req.getTargetRole());
        user.setPrepareWeeks(req.getPrepareWeeks());
        user.setLearningPathId(req.getLearningPathId() == null ? 1L : req.getLearningPathId());
        user.setUpdatedAt(LocalDateTime.now());
        userMapper.updateById(user);
        return toAuth(user);
    }

    public AuthDtos.ProfileView me(Long userId) {
        return toProfile(requireUser(userId));
    }

    @Transactional
    public AuthDtos.AuthResponse updateProfile(Long userId, AuthDtos.UpdateProfileRequest req) {
        User user = requireUser(userId);
        if (req.getDisplayName() != null && !req.getDisplayName().isBlank()) {
            user.setDisplayName(req.getDisplayName().trim());
        }
        if (req.getTargetRole() != null) {
            user.setTargetRole(req.getTargetRole().isBlank() ? null : req.getTargetRole().trim());
        }
        if (req.getPrepareWeeks() != null) {
            int weeks = Math.max(1, Math.min(52, req.getPrepareWeeks()));
            user.setPrepareWeeks(weeks);
        }
        if (req.getAvatarUrl() != null) {
            String av = req.getAvatarUrl().trim();
            if (av.isEmpty()) {
                user.setAvatarUrl(null);
            } else if (av.length() > 120_000) {
                throw new BizException(ErrorCode.BAD_REQUEST, "头像数据过大，请压缩后再上传");
            } else if (!(av.startsWith("http://") || av.startsWith("https://") || av.startsWith("data:image/"))) {
                throw new BizException(ErrorCode.BAD_REQUEST, "头像仅支持 http(s) 外链或图片 data URL");
            } else {
                user.setAvatarUrl(av);
            }
        }
        user.setUpdatedAt(LocalDateTime.now());
        userMapper.updateById(user);
        return toAuth(user);
    }

    @Transactional
    public void changePassword(Long userId, AuthDtos.ChangePasswordRequest req) {
        User user = requireUser(userId);
        if (!passwordEncoder.matches(req.getCurrentPassword(), user.getPasswordHash())) {
            throw new BizException(ErrorCode.UNAUTHORIZED, "当前密码不正确");
        }
        String next = req.getNewPassword() == null ? "" : req.getNewPassword().trim();
        if (next.length() < 6) {
            throw new BizException(ErrorCode.BAD_REQUEST, "新密码至少 6 位");
        }
        if (passwordEncoder.matches(next, user.getPasswordHash())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "新密码不能与当前密码相同");
        }
        user.setPasswordHash(passwordEncoder.encode(next));
        user.setUpdatedAt(LocalDateTime.now());
        userMapper.updateById(user);
    }

    public User requireUser(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BizException(ErrorCode.NOT_FOUND, "用户不存在");
        }
        return user;
    }

    private AuthDtos.ProfileView toProfile(User user) {
        return AuthDtos.ProfileView.builder()
                .userId(user.getId())
                .username(user.getUsername())
                .displayName(user.getDisplayName())
                .avatarUrl(user.getAvatarUrl())
                .role(user.getRole())
                .targetRole(user.getTargetRole())
                .prepareWeeks(user.getPrepareWeeks())
                .learningPathId(user.getLearningPathId())
                .build();
    }

    private AuthDtos.AuthResponse toAuth(User user) {
        return AuthDtos.AuthResponse.builder()
                .token(jwtService.issue(user.getId(), user.getUsername(), user.getRole()))
                .userId(user.getId())
                .username(user.getUsername())
                .displayName(user.getDisplayName())
                .avatarUrl(user.getAvatarUrl())
                .role(user.getRole())
                .targetRole(user.getTargetRole())
                .learningPathId(user.getLearningPathId())
                .build();
    }
}
