package com.codepath.content.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class CourseFavoriteService {

    private final JdbcTemplate jdbcTemplate;

    public List<String> list(Long userId) {
        requireUser(userId);
        return jdbcTemplate.query(
                "SELECT course_slug FROM user_course_favorite WHERE user_id=? ORDER BY created_at DESC, course_slug",
                (rs, i) -> rs.getString("course_slug"),
                userId);
    }

    @Transactional
    public void add(Long userId, String slug) {
        requireUser(userId);
        String s = normalizeSlug(slug);
        assertPublishedCourse(s);
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_course_favorite WHERE user_id=? AND course_slug=?",
                Integer.class, userId, s);
        if (exists != null && exists > 0) {
            return;
        }
        jdbcTemplate.update(
                "INSERT INTO user_course_favorite(user_id, course_slug, created_at) VALUES (?,?,CURRENT_TIMESTAMP)",
                userId, s);
    }

    @Transactional
    public void remove(Long userId, String slug) {
        requireUser(userId);
        jdbcTemplate.update(
                "DELETE FROM user_course_favorite WHERE user_id=? AND course_slug=?",
                userId, normalizeSlug(slug));
    }

    /** 用合并后的全集覆盖服务端收藏（用于本机与云端对齐）。 */
    @Transactional
    public List<String> replaceAll(Long userId, List<String> slugs) {
        requireUser(userId);
        Set<String> unique = new LinkedHashSet<>();
        if (slugs != null) {
            for (String raw : slugs) {
                if (!StringUtils.hasText(raw)) {
                    continue;
                }
                String s = normalizeSlug(raw);
                if (isPublishedCourse(s)) {
                    unique.add(s);
                }
            }
        }
        jdbcTemplate.update("DELETE FROM user_course_favorite WHERE user_id=?", userId);
        for (String s : unique) {
            jdbcTemplate.update(
                    "INSERT INTO user_course_favorite(user_id, course_slug, created_at) VALUES (?,?,CURRENT_TIMESTAMP)",
                    userId, s);
        }
        return new ArrayList<>(unique);
    }

    private void assertPublishedCourse(String slug) {
        if (!isPublishedCourse(slug)) {
            throw new BizException(ErrorCode.NOT_FOUND, "课程不存在或未发布");
        }
    }

    private boolean isPublishedCourse(String slug) {
        Integer n = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM course WHERE slug=? AND status='PUBLISHED'",
                Integer.class, slug);
        return n != null && n > 0;
    }

    private static String normalizeSlug(String slug) {
        if (!StringUtils.hasText(slug)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "课程 slug 无效");
        }
        return slug.trim();
    }

    private static void requireUser(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
    }
}
