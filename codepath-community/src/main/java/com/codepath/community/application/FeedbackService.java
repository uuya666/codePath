package com.codepath.community.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.common.moderation.ContentModeration;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class FeedbackService {

    private static final Set<String> CATEGORIES = Set.of(
            "BUG", "FEATURE", "CONTENT", "ACCOUNT", "OTHER");

    private final JdbcTemplate jdbcTemplate;

    public FeedbackView create(Long userId, String category, String title, String body, String contact) {
        if (!StringUtils.hasText(title) || !StringUtils.hasText(body)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "标题与内容必填");
        }
        String cat = normalizeCategory(category);
        String t = title.trim();
        String b = body.trim();
        ContentModeration.assertPublishable(t, b);
        String safeTitle = ContentModeration.mask(t);
        String safeBody = ContentModeration.mask(b);
        LocalDateTime now = LocalDateTime.now();
        jdbcTemplate.update(
                """
                INSERT INTO user_feedback(user_id, category, title, body_md, contact, status, created_at, updated_at)
                VALUES (?,?,?,?,?,?,?,?)
                """,
                userId,
                cat,
                safeTitle,
                safeBody,
                blankToNull(contact),
                "OPEN",
                now,
                now);
        Long id = jdbcTemplate.queryForObject("SELECT MAX(id) FROM user_feedback", Long.class);
        return FeedbackView.builder()
                .id(id)
                .userId(userId)
                .category(cat)
                .title(safeTitle)
                .bodyMd(safeBody)
                .contact(blankToNull(contact))
                .status("OPEN")
                .createdAt(now.toString())
                .build();
    }

    public List<FeedbackView> listMine(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        return jdbcTemplate.query(
                """
                SELECT id, user_id, category, title, body_md, contact, status, created_at
                FROM user_feedback
                WHERE user_id=?
                ORDER BY id DESC
                LIMIT 50
                """,
                this::mapRow,
                userId);
    }

    public List<FeedbackView> listAll(int limit) {
        int lim = Math.min(Math.max(limit, 1), 200);
        return jdbcTemplate.query(
                """
                SELECT f.id, f.user_id, f.category, f.title, f.body_md, f.contact, f.status, f.created_at,
                       u.username, u.display_name
                FROM user_feedback f
                LEFT JOIN cp_user u ON u.id = f.user_id
                ORDER BY f.id DESC
                LIMIT ?
                """,
                (rs, i) -> FeedbackView.builder()
                        .id(rs.getLong("id"))
                        .userId(rs.getObject("user_id") == null ? null : rs.getLong("user_id"))
                        .category(rs.getString("category"))
                        .title(rs.getString("title"))
                        .bodyMd(rs.getString("body_md"))
                        .contact(rs.getString("contact"))
                        .status(rs.getString("status"))
                        .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                        .username(rs.getString("username"))
                        .displayName(rs.getString("display_name"))
                        .build(),
                lim);
    }

    public void updateStatus(Long id, String status) {
        String st = status == null ? "" : status.trim().toUpperCase(Locale.ROOT);
        if (!Set.of("OPEN", "DONE", "IGNORED").contains(st)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "状态仅支持 OPEN / DONE / IGNORED");
        }
        int n = jdbcTemplate.update(
                "UPDATE user_feedback SET status=?, updated_at=CURRENT_TIMESTAMP WHERE id=?",
                st, id);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "反馈不存在");
        }
    }

    private FeedbackView mapRow(java.sql.ResultSet rs, int i) throws java.sql.SQLException {
        return FeedbackView.builder()
                .id(rs.getLong("id"))
                .userId(rs.getObject("user_id") == null ? null : rs.getLong("user_id"))
                .category(rs.getString("category"))
                .title(rs.getString("title"))
                .bodyMd(rs.getString("body_md"))
                .contact(rs.getString("contact"))
                .status(rs.getString("status"))
                .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                .build();
    }

    private static String normalizeCategory(String category) {
        String c = category == null ? "OTHER" : category.trim().toUpperCase(Locale.ROOT);
        return CATEGORIES.contains(c) ? c : "OTHER";
    }

    private static String blankToNull(String s) {
        return StringUtils.hasText(s) ? s.trim() : null;
    }

    @Data
    @Builder
    public static class FeedbackView {
        private Long id;
        private Long userId;
        private String category;
        private String title;
        private String bodyMd;
        private String contact;
        private String status;
        private String createdAt;
        private String username;
        private String displayName;
    }
}
