package com.codepath.community.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.common.growth.GrowthAwarder;
import com.codepath.common.moderation.ContentModeration;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CommunityPostService {

    private final JdbcTemplate jdbcTemplate;
    private final ObjectProvider<GrowthAwarder> growthAwarder;

    public List<PostSummary> list(String category, int limit) {
        int lim = Math.min(Math.max(limit, 1), 50);
        if (StringUtils.hasText(category)) {
            return jdbcTemplate.query(
                    """
                    SELECT p.id, p.user_id, p.title, p.category_code, p.created_at, u.display_name, u.username,
                           LEFT(p.body_md, 160) AS preview
                    FROM community_post p
                    JOIN cp_user u ON u.id = p.user_id
                    WHERE p.status='PUBLISHED' AND p.category_code=?
                    ORDER BY p.id DESC
                    LIMIT ?
                    """,
                    this::mapSummary, category.trim(), lim);
        }
        return jdbcTemplate.query(
                """
                SELECT p.id, p.user_id, p.title, p.category_code, p.created_at, u.display_name, u.username,
                       LEFT(p.body_md, 160) AS preview
                FROM community_post p
                JOIN cp_user u ON u.id = p.user_id
                WHERE p.status='PUBLISHED'
                ORDER BY p.id DESC
                LIMIT ?
                """,
                this::mapSummary, lim);
    }

    public PostDetail get(Long id) {
        PostDetail detail = jdbcTemplate.query(
                """
                SELECT p.id, p.user_id, p.title, p.body_md, p.category_code, p.created_at,
                       u.display_name, u.username
                FROM community_post p
                JOIN cp_user u ON u.id = p.user_id
                WHERE p.id=? AND p.status='PUBLISHED'
                """,
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "帖子不存在");
                    }
                    return PostDetail.builder()
                            .id(rs.getLong("id"))
                            .userId(rs.getLong("user_id"))
                            .title(ContentModeration.mask(rs.getString("title")))
                            .bodyMd(ContentModeration.mask(rs.getString("body_md")))
                            .categoryCode(rs.getString("category_code"))
                            .authorName(rs.getString("display_name"))
                            .authorUsername(rs.getString("username"))
                            .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                            .build();
                },
                id);
        List<CommentView> comments = jdbcTemplate.query(
                """
                SELECT c.id, c.body_md, c.created_at, u.display_name
                FROM community_comment c
                JOIN cp_user u ON u.id = c.user_id
                WHERE c.post_id=?
                ORDER BY c.id
                LIMIT 100
                """,
                (rs, i) -> CommentView.builder()
                        .id(rs.getLong("id"))
                        .bodyMd(ContentModeration.mask(rs.getString("body_md")))
                        .authorName(rs.getString("display_name"))
                        .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                        .build(),
                id);
        detail.setComments(comments);
        return detail;
    }

    public PostSummary create(Long userId, String title, String bodyMd, String categoryCode) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (!StringUtils.hasText(title) || !StringUtils.hasText(bodyMd)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "标题与正文必填");
        }
        ContentModeration.assertPublishable(title, bodyMd);
        String safeTitle = ContentModeration.mask(title.trim());
        String safeBody = ContentModeration.mask(bodyMd.trim());
        LocalDateTime now = LocalDateTime.now();
        jdbcTemplate.update(
                """
                INSERT INTO community_post(user_id, title, body_md, category_code, status, created_at, updated_at)
                VALUES (?,?,?,?,?,?,?)
                """,
                userId, safeTitle, safeBody, blankToNull(categoryCode), "PUBLISHED", now, now);
        Long id = jdbcTemplate.queryForObject("SELECT MAX(id) FROM community_post WHERE user_id=?", Long.class, userId);
        GrowthAwarder awarder = growthAwarder.getIfAvailable();
        if (awarder != null) {
            awarder.award(userId, "COMMUNITY_POST", "POST", String.valueOf(id));
        }
        return PostSummary.builder()
                .id(id)
                .userId(userId)
                .title(safeTitle)
                .categoryCode(blankToNull(categoryCode))
                .preview(safeBody.length() > 160 ? safeBody.substring(0, 160) : safeBody)
                .createdAt(now.toString())
                .build();
    }

    public CommentView comment(Long userId, Long postId, String body) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (!StringUtils.hasText(body)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "评论不能为空");
        }
        ContentModeration.assertPublishable(body);
        String safeBody = ContentModeration.mask(body.trim());
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM community_post WHERE id=? AND status='PUBLISHED'", Integer.class, postId);
        if (exists == null || exists == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "帖子不存在");
        }
        LocalDateTime now = LocalDateTime.now();
        jdbcTemplate.update(
                "INSERT INTO community_comment(post_id, user_id, body_md, created_at) VALUES (?,?,?,?)",
                postId, userId, safeBody, now);
        Long id = jdbcTemplate.queryForObject("SELECT MAX(id) FROM community_comment WHERE post_id=?", Long.class, postId);
        String name = jdbcTemplate.query(
                "SELECT display_name FROM cp_user WHERE id=?",
                rs -> rs.next() ? rs.getString(1) : "用户",
                userId);
        return CommentView.builder()
                .id(id)
                .bodyMd(safeBody)
                .authorName(name)
                .createdAt(now.toString())
                .build();
    }

    /** 作者软删除：status → DELETED，列表与详情不再可见。 */
    public void deleteOwn(Long userId, Long postId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        Long owner = jdbcTemplate.query(
                "SELECT user_id FROM community_post WHERE id=? AND status='PUBLISHED'",
                rs -> rs.next() ? rs.getLong(1) : null,
                postId);
        if (owner == null) {
            throw new BizException(ErrorCode.NOT_FOUND, "帖子不存在");
        }
        if (!owner.equals(userId)) {
            throw new BizException(ErrorCode.FORBIDDEN, "只能删除自己的帖子");
        }
        int n = jdbcTemplate.update(
                "UPDATE community_post SET status='DELETED', updated_at=CURRENT_TIMESTAMP WHERE id=? AND user_id=?",
                postId, userId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "帖子不存在");
        }
    }

    private PostSummary mapSummary(java.sql.ResultSet rs, int i) throws java.sql.SQLException {
        return PostSummary.builder()
                .id(rs.getLong("id"))
                .userId(rs.getLong("user_id"))
                .title(ContentModeration.mask(rs.getString("title")))
                .categoryCode(rs.getString("category_code"))
                .preview(ContentModeration.mask(rs.getString("preview")))
                .authorName(rs.getString("display_name"))
                .authorUsername(rs.getString("username"))
                .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                .build();
    }

    private static String blankToNull(String s) {
        return StringUtils.hasText(s) ? s.trim() : null;
    }

    @Data
    @Builder
    public static class PostSummary {
        private Long id;
        private Long userId;
        private String title;
        private String categoryCode;
        private String preview;
        private String authorName;
        private String authorUsername;
        private String createdAt;
    }

    @Data
    @Builder
    public static class PostDetail {
        private Long id;
        private Long userId;
        private String title;
        private String bodyMd;
        private String categoryCode;
        private String authorName;
        private String authorUsername;
        private String createdAt;
        private List<CommentView> comments;
    }

    @Data
    @Builder
    public static class CommentView {
        private Long id;
        private String bodyMd;
        private String authorName;
        private String createdAt;
    }
}
