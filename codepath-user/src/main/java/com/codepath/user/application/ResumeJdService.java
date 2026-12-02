package com.codepath.user.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.common.storage.ObjectStorage;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 简历 / JD 基础 CRUD + 简易关键词匹配（深度 AI 匹配后续）。
 */
@Service
@RequiredArgsConstructor
public class ResumeJdService {

    private final JdbcTemplate jdbcTemplate;
    private final ObjectStorage objectStorage;
    private final ObjectMapper objectMapper;

    public List<ResumeView> listResumes(Long userId) {
        assertUser(userId);
        return jdbcTemplate.query(
                """
                SELECT id, title, LEFT(content_text, 200) AS preview, object_key, created_at, updated_at
                FROM user_resume WHERE user_id=? ORDER BY id DESC
                """,
                (rs, i) -> ResumeView.builder()
                        .id(rs.getLong("id"))
                        .title(rs.getString("title"))
                        .preview(rs.getString("preview"))
                        .objectKey(rs.getString("object_key"))
                        .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                        .updatedAt(String.valueOf(rs.getTimestamp("updated_at")))
                        .build(),
                userId);
    }

    public ResumeView saveResume(Long userId, String title, String content) {
        assertUser(userId);
        if (!StringUtils.hasText(title) || !StringUtils.hasText(content)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "标题与正文必填");
        }
        LocalDateTime now = LocalDateTime.now();
        jdbcTemplate.update(
                "INSERT INTO user_resume(user_id, title, content_text, created_at, updated_at) VALUES (?,?,?,?,?)",
                userId, title.trim(), content, now, now);
        Long id = jdbcTemplate.queryForObject("SELECT MAX(id) FROM user_resume WHERE user_id=?", Long.class, userId);
        String objectKey = null;
        if (objectStorage.enabled()) {
            try {
                String key = "resumes/" + userId + "/" + id + ".txt";
                objectStorage.put(key, content.getBytes(StandardCharsets.UTF_8), "text/plain; charset=utf-8");
                objectKey = objectStorage.toUri(key);
                jdbcTemplate.update("UPDATE user_resume SET object_key=? WHERE id=?", objectKey, id);
            } catch (Exception ignored) {
                // DB 正文已存
            }
        }
        return ResumeView.builder()
                .id(id)
                .title(title.trim())
                .preview(content.length() > 200 ? content.substring(0, 200) : content)
                .objectKey(objectKey)
                .createdAt(now.toString())
                .updatedAt(now.toString())
                .build();
    }

    public ResumeDetail getResume(Long userId, Long id) {
        assertUser(userId);
        return jdbcTemplate.query(
                "SELECT id, title, content_text, object_key, created_at FROM user_resume WHERE id=? AND user_id=?",
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "简历不存在");
                    }
                    return ResumeDetail.builder()
                            .id(rs.getLong("id"))
                            .title(rs.getString("title"))
                            .contentText(rs.getString("content_text"))
                            .objectKey(rs.getString("object_key"))
                            .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                            .build();
                },
                id, userId);
    }

    public ResumeView updateResume(Long userId, Long id, String title, String content) {
        assertUser(userId);
        if (!StringUtils.hasText(title) || !StringUtils.hasText(content)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "标题与正文必填");
        }
        LocalDateTime now = LocalDateTime.now();
        int n = jdbcTemplate.update(
                "UPDATE user_resume SET title=?, content_text=?, parsed_json=NULL, parse_template=NULL, updated_at=? WHERE id=? AND user_id=?",
                title.trim(), content, now, id, userId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "简历不存在");
        }
        String objectKey = null;
        if (objectStorage.enabled()) {
            try {
                String key = "resumes/" + userId + "/" + id + ".txt";
                objectStorage.put(key, content.getBytes(StandardCharsets.UTF_8), "text/plain; charset=utf-8");
                objectKey = objectStorage.toUri(key);
                jdbcTemplate.update("UPDATE user_resume SET object_key=? WHERE id=?", objectKey, id);
            } catch (Exception ignored) {
                // DB 正文已存
            }
        }
        return ResumeView.builder()
                .id(id)
                .title(title.trim())
                .preview(content.length() > 200 ? content.substring(0, 200) : content)
                .objectKey(objectKey)
                .createdAt(now.toString())
                .updatedAt(now.toString())
                .build();
    }

    public void deleteResume(Long userId, Long id) {
        assertUser(userId);
        int n = jdbcTemplate.update("DELETE FROM user_resume WHERE id=? AND user_id=?", id, userId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "简历不存在");
        }
    }

    public List<JdView> listJds(Long userId) {
        assertUser(userId);
        return jdbcTemplate.query(
                """
                SELECT id, title, LEFT(content_text, 200) AS preview, created_at, updated_at
                FROM user_jd WHERE user_id=? ORDER BY id DESC
                """,
                (rs, i) -> JdView.builder()
                        .id(rs.getLong("id"))
                        .title(rs.getString("title"))
                        .preview(rs.getString("preview"))
                        .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                        .updatedAt(String.valueOf(rs.getTimestamp("updated_at")))
                        .build(),
                userId);
    }

    public JdView saveJd(Long userId, String title, String content) {
        assertUser(userId);
        if (!StringUtils.hasText(title) || !StringUtils.hasText(content)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "标题与正文必填");
        }
        LocalDateTime now = LocalDateTime.now();
        jdbcTemplate.update(
                "INSERT INTO user_jd(user_id, title, content_text, created_at, updated_at) VALUES (?,?,?,?,?)",
                userId, title.trim(), content, now, now);
        Long id = jdbcTemplate.queryForObject("SELECT MAX(id) FROM user_jd WHERE user_id=?", Long.class, userId);
        return JdView.builder()
                .id(id)
                .title(title.trim())
                .preview(content.length() > 200 ? content.substring(0, 200) : content)
                .createdAt(now.toString())
                .updatedAt(now.toString())
                .build();
    }

    public JdDetail getJd(Long userId, Long id) {
        assertUser(userId);
        return jdbcTemplate.query(
                "SELECT id, title, content_text, created_at, updated_at FROM user_jd WHERE id=? AND user_id=?",
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "JD 不存在");
                    }
                    return JdDetail.builder()
                            .id(rs.getLong("id"))
                            .title(rs.getString("title"))
                            .contentText(rs.getString("content_text"))
                            .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                            .updatedAt(String.valueOf(rs.getTimestamp("updated_at")))
                            .build();
                },
                id, userId);
    }

    public JdView updateJd(Long userId, Long id, String title, String content) {
        assertUser(userId);
        if (!StringUtils.hasText(title) || !StringUtils.hasText(content)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "标题与正文必填");
        }
        LocalDateTime now = LocalDateTime.now();
        int n = jdbcTemplate.update(
                "UPDATE user_jd SET title=?, content_text=?, updated_at=? WHERE id=? AND user_id=?",
                title.trim(), content, now, id, userId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "JD 不存在");
        }
        return JdView.builder()
                .id(id)
                .title(title.trim())
                .preview(content.length() > 200 ? content.substring(0, 200) : content)
                .createdAt(now.toString())
                .updatedAt(now.toString())
                .build();
    }

    public void deleteJd(Long userId, Long id) {
        assertUser(userId);
        int n = jdbcTemplate.update("DELETE FROM user_jd WHERE id=? AND user_id=?", id, userId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "JD 不存在");
        }
    }

    public MatchResult match(Long userId, Long resumeId, Long jdId) {
        assertUser(userId);
        ResumeDetail resume = getResume(userId, resumeId);
        Map<String, Object> jd = jdbcTemplate.query(
                "SELECT id, title, content_text FROM user_jd WHERE id=? AND user_id=?",
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "JD 不存在");
                    }
                    return Map.of(
                            "id", rs.getLong("id"),
                            "title", rs.getString("title"),
                            "content", rs.getString("content_text"));
                },
                jdId, userId);

        Set<String> resumeTokens = tokenize(resume.getContentText());
        Set<String> jdTokens = tokenize(String.valueOf(jd.get("content")));
        Set<String> hit = resumeTokens.stream().filter(jdTokens::contains).collect(Collectors.toCollection(LinkedHashSet::new));
        int denom = Math.max(jdTokens.size(), 1);
        int score = (int) Math.round(100.0 * hit.size() / denom);
        score = Math.min(100, Math.max(0, score));

        String summaryJson;
        try {
            summaryJson = objectMapper.writeValueAsString(Map.of(
                    "matchedKeywords", hit.stream().limit(20).toList(),
                    "jdKeywordCount", jdTokens.size(),
                    "resumeKeywordCount", resumeTokens.size(),
                    "method", "keyword-overlap-v1"));
        } catch (Exception e) {
            summaryJson = "{\"method\":\"keyword-overlap-v1\"}";
        }
        jdbcTemplate.update(
                """
                INSERT INTO resume_jd_match(user_id, resume_id, jd_id, score, summary_json, created_at)
                VALUES (?,?,?,?,?,?)
                """,
                userId, resumeId, jdId, score, summaryJson, LocalDateTime.now());
        Long matchId = jdbcTemplate.queryForObject(
                "SELECT MAX(id) FROM resume_jd_match WHERE user_id=?", Long.class, userId);
        return MatchResult.builder()
                .matchId(matchId)
                .resumeId(resumeId)
                .jdId(jdId)
                .score(score)
                .summaryJson(summaryJson)
                .build();
    }

    private Set<String> tokenize(String text) {
        if (text == null) {
            return Set.of();
        }
        return Arrays.stream(text.toLowerCase(Locale.ROOT).split("[^\\p{IsAlphabetic}\\p{IsDigit}+#./]+"))
                .map(String::trim)
                .filter(t -> t.length() >= 2)
                .filter(t -> !STOP.contains(t))
                .collect(Collectors.toCollection(LinkedHashSet::new));
    }

    private static final Set<String> STOP = Set.of(
            "and", "or", "the", "a", "an", "to", "of", "in", "for", "with", "on",
            "以及", "或者", "我们", "负责", "相关", "工作", "经验", "要求", "岗位");

    private void assertUser(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
    }

    @Data
    @Builder
    public static class ResumeView {
        private Long id;
        private String title;
        private String preview;
        private String objectKey;
        private String createdAt;
        private String updatedAt;
    }

    @Data
    @Builder
    public static class ResumeDetail {
        private Long id;
        private String title;
        private String contentText;
        private String objectKey;
        private String createdAt;
    }

    @Data
    @Builder
    public static class JdView {
        private Long id;
        private String title;
        private String preview;
        private String createdAt;
        private String updatedAt;
    }

    @Data
    @Builder
    public static class JdDetail {
        private Long id;
        private String title;
        private String contentText;
        private String createdAt;
        private String updatedAt;
    }

    @Data
    @Builder
    public static class MatchResult {
        private Long matchId;
        private Long resumeId;
        private Long jdId;
        private int score;
        private String summaryJson;
    }
}
