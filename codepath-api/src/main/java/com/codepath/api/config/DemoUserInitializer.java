package com.codepath.api.config;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.codepath.user.domain.User;
import com.codepath.user.infrastructure.UserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

@Component
@RequiredArgsConstructor
public class DemoUserInitializer implements ApplicationRunner {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(ApplicationArguments args) {
        upsert("demo", "demo123", "演示用户", "USER", "Java后端", 12, 1L);
        upsert("admin", "admin123", "管理员", "ADMIN", null, null, null);
    }

    private void upsert(String username, String rawPassword, String displayName, String role,
                        String targetRole, Integer weeks, Long pathId) {
        User existing = userMapper.selectOne(new LambdaQueryWrapper<User>().eq(User::getUsername, username));
        if (existing == null) {
            User u = new User();
            u.setUsername(username);
            u.setPasswordHash(passwordEncoder.encode(rawPassword));
            u.setDisplayName(displayName);
            u.setRole(role);
            u.setTargetRole(targetRole);
            u.setPrepareWeeks(weeks);
            u.setLearningPathId(pathId);
            u.setCreatedAt(LocalDateTime.now());
            u.setUpdatedAt(LocalDateTime.now());
            userMapper.insert(u);
        } else if (existing.getPasswordHash() != null && existing.getPasswordHash().startsWith("{noop}")) {
            existing.setPasswordHash(passwordEncoder.encode(rawPassword));
            existing.setUpdatedAt(LocalDateTime.now());
            userMapper.updateById(existing);
        }
    }
}
