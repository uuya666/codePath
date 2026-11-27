package com.codepath.community.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

/**
 * README「训练反馈」：汇总判题错题与面试薄弱点，给出下一步训练入口。
 */
@Service
@RequiredArgsConstructor
public class TrainingFeedbackService {

    private final JdbcTemplate jdbcTemplate;

    public Dashboard dashboard(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        Integer completedLessons = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM learning_progress WHERE user_id=? AND status='COMPLETED'",
                Integer.class, userId);
        Integer mistakeCount = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM mistake WHERE user_id=?", Integer.class, userId);
        Integer interviewCount = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM interview_session WHERE user_id=? AND status='COMPLETED'",
                Integer.class, userId);
        Integer submissionCount = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM submission WHERE user_id=?", Integer.class, userId);

        return Dashboard.builder()
                .completedLessons(nz(completedLessons))
                .mistakeCount(nz(mistakeCount))
                .completedInterviews(nz(interviewCount))
                .submissionCount(nz(submissionCount))
                .weaknesses(listWeaknesses(userId))
                .recommendedProblems(recommendProblems(userId))
                .build();
    }

    public List<WeaknessItem> listWeaknesses(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        List<WeaknessItem> items = jdbcTemplate.query(
                """
                SELECT w.id, w.source_type, w.source_id, w.severity, w.suggestion, w.created_at,
                       kp.id AS kp_id, kp.code AS kp_code, kp.name AS kp_name
                FROM weakness w
                JOIN knowledge_point kp ON kp.id = w.knowledge_point_id
                WHERE w.user_id=?
                ORDER BY w.severity DESC, w.id DESC
                """,
                (rs, i) -> WeaknessItem.builder()
                        .id(rs.getLong("id"))
                        .sourceType(rs.getString("source_type"))
                        .sourceId(rs.getLong("source_id"))
                        .severity(rs.getInt("severity"))
                        .suggestion(rs.getString("suggestion"))
                        .knowledgePointId(rs.getLong("kp_id"))
                        .knowledgeCode(rs.getString("kp_code"))
                        .knowledgeName(rs.getString("kp_name"))
                        .createdAt(rs.getTimestamp("created_at").toLocalDateTime().toString())
                        .build(),
                userId);
        for (WeaknessItem w : items) {
            w.setRelatedLessons(relatedLessons(w.getKnowledgePointId()));
            w.setRelatedProblems(relatedProblems(w.getKnowledgePointId()));
        }
        return items;
    }

    private List<RelatedLesson> relatedLessons(Long knowledgePointId) {
        return jdbcTemplate.query(
                """
                SELECT c.slug AS course_slug, l.slug AS lesson_slug, l.title AS lesson_title
                FROM lesson_knowledge lk
                JOIN lesson l ON l.id = lk.lesson_id AND l.status='PUBLISHED'
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                WHERE lk.knowledge_point_id=?
                ORDER BY l.id LIMIT 5
                """,
                (rs, i) -> RelatedLesson.builder()
                        .courseSlug(rs.getString("course_slug"))
                        .lessonSlug(rs.getString("lesson_slug"))
                        .lessonTitle(rs.getString("lesson_title"))
                        .build(),
                knowledgePointId);
    }

    private List<RelatedProblem> relatedProblems(Long knowledgePointId) {
        return jdbcTemplate.query(
                """
                SELECT p.id, p.slug, p.title, p.difficulty
                FROM problem_knowledge pk
                JOIN problem p ON p.id = pk.problem_id AND p.status='PUBLISHED'
                WHERE pk.knowledge_point_id=?
                ORDER BY p.id LIMIT 5
                """,
                (rs, i) -> RelatedProblem.builder()
                        .id(rs.getLong("id"))
                        .slug(rs.getString("slug"))
                        .title(rs.getString("title"))
                        .difficulty(rs.getString("difficulty"))
                        .build(),
                knowledgePointId);
    }

    private List<RecommendedProblem> recommendProblems(Long userId) {
        // 优先：错题关联题；其次：薄弱知识点关联题；去重
        List<RecommendedProblem> fromMistakes = jdbcTemplate.query(
                """
                SELECT p.id, p.slug, p.title, p.difficulty, 'MISTAKE' AS reason
                FROM mistake m
                JOIN problem p ON p.id = m.problem_id
                WHERE m.user_id=? AND p.status='PUBLISHED'
                ORDER BY m.updated_at DESC
                LIMIT 5
                """,
                (rs, i) -> RecommendedProblem.builder()
                        .id(rs.getLong("id"))
                        .slug(rs.getString("slug"))
                        .title(rs.getString("title"))
                        .difficulty(rs.getString("difficulty"))
                        .reason(rs.getString("reason"))
                        .build(),
                userId);

        List<RecommendedProblem> fromWeakness = jdbcTemplate.query(
                """
                SELECT p.id, p.slug, p.title, p.difficulty, 'WEAKNESS' AS reason
                FROM weakness w
                JOIN problem_knowledge pk ON pk.knowledge_point_id = w.knowledge_point_id
                JOIN problem p ON p.id = pk.problem_id
                WHERE w.user_id=? AND p.status='PUBLISHED'
                GROUP BY p.id, p.slug, p.title, p.difficulty
                LIMIT 5
                """,
                (rs, i) -> RecommendedProblem.builder()
                        .id(rs.getLong("id"))
                        .slug(rs.getString("slug"))
                        .title(rs.getString("title"))
                        .difficulty(rs.getString("difficulty"))
                        .reason(rs.getString("reason"))
                        .build(),
                userId);

        List<RecommendedProblem> merged = new ArrayList<>(fromMistakes);
        for (RecommendedProblem p : fromWeakness) {
            boolean exists = merged.stream().anyMatch(x -> x.getId().equals(p.getId()));
            if (!exists) {
                merged.add(p);
            }
        }
        if (merged.isEmpty()) {
            // 冷启动：给已发布演示题
            return jdbcTemplate.query(
                    "SELECT id, slug, title, difficulty FROM problem WHERE status='PUBLISHED' ORDER BY id LIMIT 3",
                    (rs, i) -> RecommendedProblem.builder()
                            .id(rs.getLong("id"))
                            .slug(rs.getString("slug"))
                            .title(rs.getString("title"))
                            .difficulty(rs.getString("difficulty"))
                            .reason("SEED")
                            .build());
        }
        return merged.size() > 8 ? merged.subList(0, 8) : merged;
    }

    private static int nz(Integer v) {
        return v == null ? 0 : v;
    }

    @Data
    @Builder
    public static class Dashboard {
        private int completedLessons;
        private int mistakeCount;
        private int completedInterviews;
        private int submissionCount;
        private List<WeaknessItem> weaknesses;
        private List<RecommendedProblem> recommendedProblems;
    }

    @Data
    @Builder
    public static class WeaknessItem {
        private Long id;
        private String sourceType;
        private Long sourceId;
        private int severity;
        private String suggestion;
        private Long knowledgePointId;
        private String knowledgeCode;
        private String knowledgeName;
        private String createdAt;
        private List<RelatedLesson> relatedLessons;
        private List<RelatedProblem> relatedProblems;
    }

    @Data
    @Builder
    public static class RelatedLesson {
        private String courseSlug;
        private String lessonSlug;
        private String lessonTitle;
    }

    @Data
    @Builder
    public static class RelatedProblem {
        private Long id;
        private String slug;
        private String title;
        private String difficulty;
    }

    @Data
    @Builder
    public static class RecommendedProblem {
        private Long id;
        private String slug;
        private String title;
        private String difficulty;
        private String reason;
    }
}
