package com.codepath.admin.application;

import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AuditService {

    private final JdbcTemplate jdbcTemplate;

    public void record(Long actorId, String action, String targetType, Long targetId, String detail) {
        jdbcTemplate.update(
                "INSERT INTO audit_log(actor_id, action, target_type, target_id, detail, created_at) VALUES (?,?,?,?,?,?)",
                actorId, action, targetType, targetId, detail, LocalDateTime.now());
    }

    public List<Map<String, Object>> recent(int limit) {
        return jdbcTemplate.queryForList(
                """
                SELECT a.id, a.actor_id, u.username AS actor_name, a.action, a.target_type, a.target_id, a.detail, a.created_at
                FROM audit_log a
                LEFT JOIN cp_user u ON u.id = a.actor_id
                ORDER BY a.id DESC
                LIMIT ?
                """,
                Math.min(Math.max(limit, 1), 200));
    }
}
