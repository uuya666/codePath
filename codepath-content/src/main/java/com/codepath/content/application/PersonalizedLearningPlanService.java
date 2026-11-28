package com.codepath.content.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * README「个性化学习计划」：结合用户路线、章节进度、错题与薄弱点生成下一步清单。
 */
@Service
@RequiredArgsConstructor
public class PersonalizedLearningPlanService {

    private final JdbcTemplate jdbcTemplate;
    private final ObjectMapper objectMapper;

    public PlanView getOrCreate(Long userId) {
        assertUser(userId);
        PlanView cached = loadCached(userId);
        if (cached != null) {
            return cached;
        }
        return refresh(userId);
    }

    @Transactional
    public PlanView refresh(Long userId) {
        assertUser(userId);
        Map<String, Object> user = loadUser(userId);
        Long pathId = user.get("learningPathId") == null ? 1L : ((Number) user.get("learningPathId")).longValue();
        Map<String, Object> path = loadPath(pathId);

        int completed = count(userId, "SELECT COUNT(*) FROM learning_progress WHERE user_id=? AND status='COMPLETED'");
        int totalLessons = preferredLessonTotal(pathId);
        int progressPercent = totalLessons <= 0 ? 0 : Math.min(100, completed * 100 / totalLessons);

        List<PlanStep> steps = new ArrayList<>();
        Set<String> seen = new HashSet<>();

        for (PlanStep s : nextLessons(userId, pathId, 3)) {
            addStep(steps, seen, s);
        }
        for (PlanStep s : mistakeSteps(userId, 3)) {
            addStep(steps, seen, s);
        }
        for (PlanStep s : weaknessSteps(userId, 3)) {
            addStep(steps, seen, s);
        }
        if (steps.stream().noneMatch(s -> "INTERVIEW".equals(s.getType()))) {
            addStep(steps, seen, PlanStep.builder()
                    .order(0)
                    .type("INTERVIEW")
                    .title("完成一次 AI 模拟面试")
                    .reason("用面试报告发现薄弱点，反哺下一轮训练")
                    .href("/interview")
                    .done(false)
                    .build());
        }
        if (steps.isEmpty()) {
            addStep(steps, seen, PlanStep.builder()
                    .order(0)
                    .type("LESSON")
                    .title("进入学习站挑选一门课")
                    .reason("当前路线暂无未完成章节，可浏览全部课程")
                    .href("/learn")
                    .done(false)
                    .build());
        }
        for (int i = 0; i < steps.size(); i++) {
            steps.get(i).setOrder(i + 1);
        }

        String summary = String.format(
                "围绕「%s」生成：优先补齐路线章节，再穿插错题重练与薄弱点复习（约 %s 周节奏）。",
                path.get("name"), path.get("prepareWeeks"));

        PlanView view = PlanView.builder()
                .userId(userId)
                .pathId(pathId)
                .pathName(String.valueOf(path.get("name")))
                .targetRole(String.valueOf(user.get("targetRole") == null ? path.get("targetRole") : user.get("targetRole")))
                .prepareWeeks(((Number) path.get("prepareWeeks")).intValue())
                .progressPercent(progressPercent)
                .completedLessons(completed)
                .preferredLessonTotal(totalLessons)
                .summary(summary)
                .steps(steps)
                .generatedAt(LocalDateTime.now().toString())
                .build();
        persist(userId, pathId, view);
        return view;
    }

    private PlanView loadCached(Long userId) {
        try {
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT plan_json, generated_at FROM user_learning_plan WHERE user_id=?", userId);
            if (rows.isEmpty()) {
                return null;
            }
            PlanView view = objectMapper.readValue(String.valueOf(rows.get(0).get("plan_json")), PlanView.class);
            Object ga = rows.get(0).get("generated_at");
            if (view.getGeneratedAt() == null && ga != null) {
                view.setGeneratedAt(String.valueOf(ga));
            }
            return view;
        } catch (Exception e) {
            return null;
        }
    }

    private void persist(Long userId, Long pathId, PlanView view) {
        try {
            String json = objectMapper.writeValueAsString(view);
            Integer n = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM user_learning_plan WHERE user_id=?", Integer.class, userId);
            if (n != null && n > 0) {
                jdbcTemplate.update(
                        "UPDATE user_learning_plan SET path_id=?, plan_json=?, generated_at=? WHERE user_id=?",
                        pathId, json, LocalDateTime.now(), userId);
            } else {
                jdbcTemplate.update(
                        "INSERT INTO user_learning_plan(user_id, path_id, plan_json, generated_at) VALUES (?,?,?,?)",
                        userId, pathId, json, LocalDateTime.now());
            }
        } catch (Exception ignored) {
            // 迁移未就绪时仍返回内存计划
        }
    }

    private List<PlanStep> nextLessons(Long userId, Long pathId, int limit) {
        return jdbcTemplate.query(
                """
                SELECT c.slug AS course_slug, c.title AS course_title,
                       l.id AS lesson_id, l.slug AS lesson_slug, l.title AS lesson_title,
                       cat.name AS category_name
                FROM lesson l
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                JOIN course_category cat ON cat.id = c.category_id
                LEFT JOIN learning_path_category lpc ON lpc.category_id = c.category_id AND lpc.path_id=?
                LEFT JOIN learning_progress lp ON lp.lesson_id = l.id AND lp.user_id=? AND lp.status='COMPLETED'
                WHERE l.status='PUBLISHED' AND lp.lesson_id IS NULL
                ORDER BY CASE WHEN lpc.path_id IS NULL THEN 1 ELSE 0 END,
                         COALESCE(lpc.sort_order, 99), c.id, l.sort_order, l.id
                LIMIT ?
                """,
                (rs, i) -> PlanStep.builder()
                        .type("LESSON")
                        .title(rs.getString("lesson_title"))
                        .reason("路线下一节 · " + rs.getString("category_name") + " / " + rs.getString("course_title"))
                        .href("/learn/" + rs.getString("course_slug") + "/" + rs.getString("lesson_slug"))
                        .courseSlug(rs.getString("course_slug"))
                        .lessonSlug(rs.getString("lesson_slug"))
                        .done(false)
                        .build(),
                pathId, userId, limit);
    }

    private List<PlanStep> mistakeSteps(Long userId, int limit) {
        return jdbcTemplate.query(
                """
                SELECT p.slug, p.title, p.difficulty
                FROM mistake m
                JOIN problem p ON p.id = m.problem_id AND p.status='PUBLISHED'
                WHERE m.user_id=?
                ORDER BY m.updated_at DESC
                LIMIT ?
                """,
                (rs, i) -> PlanStep.builder()
                        .type("PROBLEM")
                        .title(rs.getString("title"))
                        .reason("错题重练 · " + rs.getString("difficulty"))
                        .href("/problems/" + rs.getString("slug"))
                        .problemSlug(rs.getString("slug"))
                        .done(false)
                        .build(),
                userId, limit);
    }

    private List<PlanStep> weaknessSteps(Long userId, int limit) {
        List<PlanStep> out = new ArrayList<>();
        List<Map<String, Object>> weaknesses = jdbcTemplate.queryForList(
                """
                SELECT w.id, w.suggestion, kp.code, kp.name, kp.id AS kp_id
                FROM weakness w
                JOIN knowledge_point kp ON kp.id = w.knowledge_point_id
                WHERE w.user_id=?
                ORDER BY w.severity DESC, w.id DESC
                LIMIT ?
                """,
                userId, limit);
        for (Map<String, Object> w : weaknesses) {
            Long kpId = ((Number) w.get("kp_id")).longValue();
            List<Map<String, Object>> lessons = jdbcTemplate.queryForList(
                    """
                    SELECT c.slug AS course_slug, l.slug AS lesson_slug, l.title
                    FROM lesson_knowledge lk
                    JOIN lesson l ON l.id = lk.lesson_id AND l.status='PUBLISHED'
                    JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                    WHERE lk.knowledge_point_id=?
                    ORDER BY l.id LIMIT 1
                    """,
                    kpId);
            if (!lessons.isEmpty()) {
                Map<String, Object> les = lessons.get(0);
                out.add(PlanStep.builder()
                        .type("REVIEW")
                        .title(String.valueOf(les.get("title")))
                        .reason("薄弱点复习 · " + w.get("name") + "（" + w.get("code") + "）")
                        .href("/learn/" + les.get("course_slug") + "/" + les.get("lesson_slug"))
                        .courseSlug(String.valueOf(les.get("course_slug")))
                        .lessonSlug(String.valueOf(les.get("lesson_slug")))
                        .knowledgeCode(String.valueOf(w.get("code")))
                        .done(false)
                        .build());
            } else {
                out.add(PlanStep.builder()
                        .type("REVIEW")
                        .title("复习知识点 " + w.get("name"))
                        .reason(String.valueOf(w.get("suggestion") == null ? "面试薄弱点" : w.get("suggestion")))
                        .href("/knowledge/" + w.get("code"))
                        .knowledgeCode(String.valueOf(w.get("code")))
                        .done(false)
                        .build());
            }
        }
        return out;
    }

    private int preferredLessonTotal(Long pathId) {
        Integer n = jdbcTemplate.queryForObject(
                """
                SELECT COUNT(*)
                FROM lesson l
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                JOIN learning_path_category lpc ON lpc.category_id = c.category_id AND lpc.path_id=?
                WHERE l.status='PUBLISHED'
                """,
                Integer.class, pathId);
        if (n != null && n > 0) {
            return n;
        }
        Integer all = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM lesson WHERE status='PUBLISHED'", Integer.class);
        return all == null ? 0 : all;
    }

    private Map<String, Object> loadUser(Long userId) {
        return jdbcTemplate.query(
                "SELECT id, learning_path_id, target_role, prepare_weeks FROM cp_user WHERE id=?",
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.UNAUTHORIZED);
                    }
                    return Map.of(
                            "id", rs.getLong("id"),
                            "learningPathId", rs.getObject("learning_path_id") == null ? 1L : rs.getLong("learning_path_id"),
                            "targetRole", rs.getString("target_role") == null ? "" : rs.getString("target_role"),
                            "prepareWeeks", rs.getObject("prepare_weeks") == null ? 12 : rs.getInt("prepare_weeks"));
                },
                userId);
    }

    private Map<String, Object> loadPath(Long pathId) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT id, name, target_role, prepare_weeks, description FROM learning_path WHERE id=?", pathId);
        if (rows.isEmpty()) {
            return Map.of("id", pathId, "name", "默认路线", "targetRole", "通用", "prepareWeeks", 12, "description", "");
        }
        Map<String, Object> r = rows.get(0);
        return Map.of(
                "id", ((Number) r.get("id")).longValue(),
                "name", String.valueOf(r.get("name")),
                "targetRole", String.valueOf(r.get("target_role")),
                "prepareWeeks", ((Number) r.get("prepare_weeks")).intValue(),
                "description", String.valueOf(r.get("description")));
    }

    private int count(Long userId, String sql) {
        Integer n = jdbcTemplate.queryForObject(sql, Integer.class, userId);
        return n == null ? 0 : n;
    }

    private static void addStep(List<PlanStep> steps, Set<String> seen, PlanStep step) {
        String key = step.getType() + "|" + (step.getHref() == null ? step.getTitle() : step.getHref());
        if (seen.add(key)) {
            steps.add(step);
        }
    }

    private static void assertUser(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
    }

    @Data
    @Builder
    public static class PlanView {
        private Long userId;
        private Long pathId;
        private String pathName;
        private String targetRole;
        private int prepareWeeks;
        private int progressPercent;
        private int completedLessons;
        private int preferredLessonTotal;
        private String summary;
        private List<PlanStep> steps;
        private String generatedAt;
    }

    @Data
    @Builder
    public static class PlanStep {
        private int order;
        private String type;
        private String title;
        private String reason;
        private String href;
        private String courseSlug;
        private String lessonSlug;
        private String problemSlug;
        private String knowledgeCode;
        private boolean done;
    }
}
