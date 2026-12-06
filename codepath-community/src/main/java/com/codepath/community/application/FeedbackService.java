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
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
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
        return listAll(limit, null, null, null);
    }

    /**
     * 运营后台列表：状态 / 分类 / 关键词三个筛选，全部可选。
     * 关键词同时匹配标题、正文、提交人用户名——反馈里最常见的是「用户说某某页面坏了」，
     * 只搜标题会漏掉写在正文里的复现路径。
     */
    public List<FeedbackView> listAll(int limit, String status, String category, String keyword) {
        int lim = Math.min(Math.max(limit, 1), 200);
        StringBuilder sql = new StringBuilder("""
                SELECT f.id, f.user_id, f.category, f.title, f.body_md, f.contact, f.status, f.created_at,
                       u.username, u.display_name
                FROM user_feedback f
                LEFT JOIN cp_user u ON u.id = f.user_id
                WHERE 1=1
                """);
        List<Object> args = new ArrayList<>();
        String st = normalizeStatus(status);
        if (st != null) {
            sql.append(" AND f.status=?");
            args.add(st);
        }
        String cat = normalizeCategoryFilter(category);
        if (cat != null) {
            sql.append(" AND f.category=?");
            args.add(cat);
        }
        if (StringUtils.hasText(keyword)) {
            sql.append("""
                     AND (LOWER(f.title) LIKE ? OR LOWER(f.body_md) LIKE ? OR LOWER(COALESCE(u.username,'')) LIKE ?)
                    """);
            String like = "%" + keyword.trim().toLowerCase(Locale.ROOT) + "%";
            args.add(like);
            args.add(like);
            args.add(like);
        }
        sql.append(" ORDER BY f.id DESC LIMIT ?");
        args.add(lim);
        return jdbcTemplate.query(sql.toString(), this::mapAllRow, args.toArray());
    }

    /** 后台顶部统计：总量 + 三个状态各多少条。状态值是封闭集合，直接一次 GROUP BY 拿全 */
    public Map<String, Long> counts() {
        Map<String, Long> counts = new LinkedHashMap<>();
        counts.put("all", 0L);
        counts.put("open", 0L);
        counts.put("done", 0L);
        counts.put("ignored", 0L);
        jdbcTemplate.query("SELECT status, COUNT(*) AS c FROM user_feedback GROUP BY status", (rs) -> {
            String st = rs.getString("status");
            long c = rs.getLong("c");
            counts.merge("all", c, Long::sum);
            switch (st == null ? "" : st.toUpperCase(Locale.ROOT)) {
                case "OPEN" -> counts.put("open", c);
                case "DONE" -> counts.put("done", c);
                case "IGNORED" -> counts.put("ignored", c);
                default -> { }
            }
        });
        return counts;
    }

    public void updateStatus(Long id, String status) {
        String st = normalizeStatus(status);
        if (st == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "状态仅支持 OPEN / DONE / IGNORED");
        }
        int n = jdbcTemplate.update(
                "UPDATE user_feedback SET status=?, updated_at=CURRENT_TIMESTAMP WHERE id=?",
                st, id);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "反馈不存在");
        }
    }

    private FeedbackView mapAllRow(java.sql.ResultSet rs, int i) throws java.sql.SQLException {
        FeedbackView view = mapRow(rs, i);
        view.setUsername(rs.getString("username"));
        view.setDisplayName(rs.getString("display_name"));
        return view;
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

    /** 筛选参数用：空串/null 表示不筛，非法值直接 40000，不静默当成「不筛」 */
    private static String normalizeStatus(String status) {
        if (!StringUtils.hasText(status)) {
            return null;
        }
        String st = status.trim().toUpperCase(Locale.ROOT);
        if (!Set.of("OPEN", "DONE", "IGNORED").contains(st)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "状态仅支持 OPEN / DONE / IGNORED");
        }
        return st;
    }

    private static String normalizeCategoryFilter(String category) {
        if (!StringUtils.hasText(category)) {
            return null;
        }
        String c = category.trim().toUpperCase(Locale.ROOT);
        if (!CATEGORIES.contains(c)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "分类仅支持 BUG / FEATURE / CONTENT / ACCOUNT / OTHER");
        }
        return c;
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
