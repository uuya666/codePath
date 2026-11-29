package com.codepath.content.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.Map;

/**
 * 知识点回链：薄弱点 / 面试报告 → 关联课程章节与题目。
 */
@Service
@RequiredArgsConstructor
public class KnowledgeService {

    private final JdbcTemplate jdbcTemplate;

    public RelatedView relatedByCode(String code) {
        if (!StringUtils.hasText(code)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "知识点编码不能为空");
        }
        List<Map<String, Object>> kps = jdbcTemplate.queryForList(
                "SELECT id, code, name, description, category_code FROM knowledge_point WHERE code=?", code.trim());
        if (kps.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "知识点不存在");
        }
        Map<String, Object> kp = kps.get(0);
        long kpId = ((Number) kp.get("id")).longValue();

        List<RelatedLesson> lessons = jdbcTemplate.query(
                """
                SELECT c.slug AS course_slug, l.slug AS lesson_slug, l.title AS lesson_title, c.title AS course_title
                FROM lesson_knowledge lk
                JOIN lesson l ON l.id = lk.lesson_id AND l.status='PUBLISHED'
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                WHERE lk.knowledge_point_id=?
                ORDER BY l.id
                LIMIT 8
                """,
                (rs, i) -> RelatedLesson.builder()
                        .courseSlug(rs.getString("course_slug"))
                        .lessonSlug(rs.getString("lesson_slug"))
                        .lessonTitle(rs.getString("lesson_title"))
                        .courseTitle(rs.getString("course_title"))
                        .build(),
                kpId);

        List<RelatedProblem> problems = jdbcTemplate.query(
                """
                SELECT p.id, p.slug, p.title, p.difficulty
                FROM problem_knowledge pk
                JOIN problem p ON p.id = pk.problem_id AND p.status='PUBLISHED'
                WHERE pk.knowledge_point_id=?
                ORDER BY p.id
                LIMIT 8
                """,
                (rs, i) -> RelatedProblem.builder()
                        .id(rs.getLong("id"))
                        .slug(rs.getString("slug"))
                        .title(rs.getString("title"))
                        .difficulty(rs.getString("difficulty"))
                        .build(),
                kpId);

        return RelatedView.builder()
                .knowledgePointId(kpId)
                .knowledgeCode(String.valueOf(kp.get("code")))
                .knowledgeName(String.valueOf(kp.get("name")))
                .description(kp.get("description") == null ? null : String.valueOf(kp.get("description")))
                .categoryCode(kp.get("category_code") == null ? null : String.valueOf(kp.get("category_code")))
                .lessons(lessons)
                .problems(problems)
                .build();
    }

    @Data
    @Builder
    public static class RelatedView {
        private Long knowledgePointId;
        private String knowledgeCode;
        private String knowledgeName;
        private String description;
        private String categoryCode;
        private List<RelatedLesson> lessons;
        private List<RelatedProblem> problems;
    }

    @Data
    @Builder
    public static class RelatedLesson {
        private String courseSlug;
        private String lessonSlug;
        private String lessonTitle;
        private String courseTitle;
    }

    @Data
    @Builder
    public static class RelatedProblem {
        private Long id;
        private String slug;
        private String title;
        private String difficulty;
    }
}
