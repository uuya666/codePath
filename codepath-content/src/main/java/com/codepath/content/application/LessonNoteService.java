package com.codepath.content.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class LessonNoteService {

    private final JdbcTemplate jdbcTemplate;

    public List<NoteView> list(Long userId, Long lessonId) {
        assertUser(userId);
        assertPublishedLesson(lessonId);
        return jdbcTemplate.query(
                """
                SELECT id, lesson_id, body_md, created_at, updated_at
                FROM lesson_note
                WHERE user_id=? AND lesson_id=?
                ORDER BY updated_at DESC, id DESC
                """,
                (rs, i) -> NoteView.builder()
                        .id(rs.getLong("id"))
                        .lessonId(rs.getLong("lesson_id"))
                        .bodyMd(rs.getString("body_md"))
                        .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                        .updatedAt(String.valueOf(rs.getTimestamp("updated_at")))
                        .build(),
                userId, lessonId);
    }

    @Transactional
    public NoteView create(Long userId, Long lessonId, String bodyMd) {
        assertUser(userId);
        assertPublishedLesson(lessonId);
        String body = requireBody(bodyMd);
        LocalDateTime now = LocalDateTime.now();
        jdbcTemplate.update(
                "INSERT INTO lesson_note(user_id, lesson_id, body_md, created_at, updated_at) VALUES (?,?,?,?,?)",
                userId, lessonId, body, now, now);
        Long id = jdbcTemplate.queryForObject(
                "SELECT MAX(id) FROM lesson_note WHERE user_id=? AND lesson_id=?", Long.class, userId, lessonId);
        return getOwned(userId, id);
    }

    @Transactional
    public NoteView update(Long userId, Long noteId, String bodyMd) {
        assertUser(userId);
        String body = requireBody(bodyMd);
        int n = jdbcTemplate.update(
                "UPDATE lesson_note SET body_md=?, updated_at=? WHERE id=? AND user_id=?",
                body, LocalDateTime.now(), noteId, userId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "笔记不存在");
        }
        return getOwned(userId, noteId);
    }

    @Transactional
    public void delete(Long userId, Long noteId) {
        assertUser(userId);
        int n = jdbcTemplate.update("DELETE FROM lesson_note WHERE id=? AND user_id=?", noteId, userId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "笔记不存在");
        }
    }

    private NoteView getOwned(Long userId, Long noteId) {
        List<NoteView> rows = jdbcTemplate.query(
                """
                SELECT id, lesson_id, body_md, created_at, updated_at
                FROM lesson_note WHERE id=? AND user_id=?
                """,
                (rs, i) -> NoteView.builder()
                        .id(rs.getLong("id"))
                        .lessonId(rs.getLong("lesson_id"))
                        .bodyMd(rs.getString("body_md"))
                        .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                        .updatedAt(String.valueOf(rs.getTimestamp("updated_at")))
                        .build(),
                noteId, userId);
        if (rows.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "笔记不存在");
        }
        return rows.get(0);
    }

    private void assertPublishedLesson(Long lessonId) {
        Integer n = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM lesson WHERE id=? AND status='PUBLISHED'", Integer.class, lessonId);
        if (n == null || n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "章节不存在或未发布");
        }
    }

    private static String requireBody(String bodyMd) {
        if (!StringUtils.hasText(bodyMd)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "笔记内容不能为空");
        }
        String body = bodyMd.trim();
        if (body.length() > 8000) {
            throw new BizException(ErrorCode.BAD_REQUEST, "笔记过长（最多 8000 字）");
        }
        return body;
    }

    private static void assertUser(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
    }

    @Data
    @Builder
    public static class NoteView {
        private Long id;
        private Long lessonId;
        private String bodyMd;
        private String createdAt;
        private String updatedAt;
    }
}
