package com.codepath.api.controller;

import com.codepath.common.api.ApiResponse;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/courses")
@RequiredArgsConstructor
public class CourseEntryController {

    private final JdbcTemplate jdbcTemplate;

    @GetMapping("/{courseSlug}/entry")
    public ApiResponse<Map<String, Object>> entry(@PathVariable String courseSlug) {
        Map<String, Object> row = jdbcTemplate.query(
                """
                SELECT c.slug AS course_slug, l.slug AS lesson_slug, l.title AS lesson_title
                FROM course c
                JOIN chapter ch ON ch.course_id = c.id
                JOIN lesson l ON l.chapter_id = ch.id AND l.status = 'PUBLISHED'
                WHERE c.slug = ? AND c.status = 'PUBLISHED'
                ORDER BY ch.sort_order ASC, l.sort_order ASC
                LIMIT 1
                """,
                rs -> rs.next()
                        ? Map.<String, Object>of(
                        "courseSlug", rs.getString("course_slug"),
                        "lessonSlug", rs.getString("lesson_slug"),
                        "lessonTitle", rs.getString("lesson_title"))
                        : null,
                courseSlug);
        if (row == null) {
            throw new BizException(ErrorCode.NOT_FOUND, "课程暂无已发布章节");
        }
        return ApiResponse.ok(row);
    }
}
