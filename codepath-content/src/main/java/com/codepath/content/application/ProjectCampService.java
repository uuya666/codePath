package com.codepath.content.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * 项目集训营：题库下的项目化路径（阶段 → 任务 → 题目/章节）。
 */
@Service
@RequiredArgsConstructor
public class ProjectCampService {

    private final JdbcTemplate jdbcTemplate;

    public List<CampSummary> list(Long userId) {
        List<CampSummary> camps;
        if (userId == null) {
            camps = jdbcTemplate.query(
                    """
                    SELECT id, slug, title, summary, difficulty, category, estimated_hours, sort_order,
                           owner_user_id, source, template_result
                    FROM project_camp
                    WHERE status = 'PUBLISHED' AND owner_user_id IS NULL
                    ORDER BY sort_order, id
                    """,
                    (rs, i) -> mapSummary(rs));
        } else {
            camps = jdbcTemplate.query(
                    """
                    SELECT id, slug, title, summary, difficulty, category, estimated_hours, sort_order,
                           owner_user_id, source, template_result
                    FROM project_camp
                    WHERE status = 'PUBLISHED'
                      AND (owner_user_id IS NULL OR owner_user_id = ?)
                    ORDER BY CASE WHEN owner_user_id = ? THEN 0 ELSE 1 END, sort_order, id DESC
                    """,
                    (rs, i) -> mapSummary(rs),
                    userId, userId);
        }

        for (CampSummary camp : camps) {
            fillCounts(camp, userId);
            camp.setMine(userId != null && camp.getOwnerUserId() != null && userId.equals(camp.getOwnerUserId()));
        }
        return camps;
    }

    /**
     * 持久化 AI / 模板生成的个人集训营，并自动开始进度。
     */
    public CampDetail createOwnedCamp(Long userId, CampDraft draft, boolean templateResult) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (draft == null || draft.getTitle() == null || draft.getTitle().isBlank()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "标题必填");
        }
        Integer owned = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM project_camp WHERE owner_user_id = ?", Integer.class, userId);
        if (owned != null && owned >= 20) {
            throw new BizException(ErrorCode.BAD_REQUEST, "个人集训营已达上限（20），请先删除不用的营");
        }

        Set<String> problemSlugs = new HashSet<>(jdbcTemplate.query(
                "SELECT slug FROM problem WHERE status = 'PUBLISHED'",
                (rs, i) -> rs.getString(1)));
        Set<String> lessonKeys = new HashSet<>(jdbcTemplate.query(
                """
                SELECT CONCAT(c.slug, '/', l.slug)
                FROM lesson l
                JOIN course c ON c.id = l.course_id
                WHERE c.status = 'PUBLISHED'
                """,
                (rs, i) -> rs.getString(1)));

        String slug = uniqueSlug(draft.getSlugHint() != null ? draft.getSlugHint() : draft.getTitle(), userId);
        String difficulty = normalizeDifficulty(draft.getDifficulty());
        String category = draft.getCategory() == null || draft.getCategory().isBlank()
                ? "general" : draft.getCategory().trim().toLowerCase(Locale.ROOT);
        int hours = draft.getEstimatedHours() == null ? 8 : Math.max(2, Math.min(40, draft.getEstimatedHours()));
        String summary = clip(draft.getSummary() == null || draft.getSummary().isBlank()
                ? "AI 生成的个性化项目集训营" : draft.getSummary().trim(), 500);
        LocalDateTime now = LocalDateTime.now();

        jdbcTemplate.update(
                """
                INSERT INTO project_camp(
                  slug, title, summary, difficulty, category, estimated_hours, sort_order, status,
                  owner_user_id, source, template_result, plan_json, created_at, updated_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                """,
                slug,
                clip(draft.getTitle().trim(), 120),
                summary,
                difficulty,
                clip(category, 60),
                hours,
                0,
                "PUBLISHED",
                userId,
                "AI",
                templateResult,
                draft.getPlanJson() == null ? null : clip(draft.getPlanJson(), 60000),
                Timestamp.valueOf(now),
                Timestamp.valueOf(now));

        Long campId = jdbcTemplate.queryForObject(
                "SELECT id FROM project_camp WHERE slug = ?", Long.class, slug);

        List<StageDraft> stages = draft.getStages() == null ? List.of() : draft.getStages();
        if (stages.isEmpty()) {
            stages = List.of(StageDraft.builder()
                    .title("编码实践")
                    .summary("完成下列题目")
                    .tasks(List.of())
                    .build());
        }
        List<String> skippedTasks = new ArrayList<>();
        int stageOrder = 1;
        for (StageDraft stage : stages) {
            if (stage == null || stage.getTitle() == null || stage.getTitle().isBlank()) continue;
            jdbcTemplate.update(
                    "INSERT INTO project_camp_stage(camp_id, title, summary, sort_order) VALUES (?,?,?,?)",
                    campId,
                    clip(stage.getTitle().trim(), 120),
                    clip(stage.getSummary() == null ? "" : stage.getSummary().trim(), 500),
                    stageOrder);
            Long stageId = jdbcTemplate.queryForObject(
                    "SELECT MAX(id) FROM project_camp_stage WHERE camp_id = ?", Long.class, campId);
            int taskOrder = 1;
            List<TaskDraft> tasks = stage.getTasks() == null ? List.of() : stage.getTasks();
            for (TaskDraft task : tasks) {
                if (task == null || task.getTitle() == null || task.getTitle().isBlank()) continue;
                String type = normalizeTaskType(task.getTaskType());
                String problemSlug = blankToNull(task.getProblemSlug());
                String courseSlug = blankToNull(task.getCourseSlug());
                String lessonSlug = blankToNull(task.getLessonSlug());
                String guideMd = task.getGuideMd() == null ? "" : task.getGuideMd().trim();
                if ("PROBLEM".equals(type)) {
                    if (problemSlug == null || !problemSlugs.contains(problemSlug)) {
                        skippedTasks.add(stage.getTitle().trim() + " / " + task.getTitle().trim()
                                + "（题目不存在：" + (problemSlug == null ? "空" : problemSlug) + "）");
                        type = "GUIDE";
                        problemSlug = null;
                        courseSlug = null;
                        lessonSlug = null;
                        if (guideMd.isBlank()) {
                            guideMd = "原计划关联题目不可用，已降级为阶段说明。请重新生成或手工替换任务。";
                        }
                    } else {
                        courseSlug = null;
                        lessonSlug = null;
                    }
                } else if ("LESSON".equals(type)) {
                    if (courseSlug == null || lessonSlug == null
                            || !lessonKeys.contains(courseSlug + "/" + lessonSlug)) {
                        skippedTasks.add(stage.getTitle().trim() + " / " + task.getTitle().trim()
                                + "（章节不存在："
                                + (courseSlug == null ? "?" : courseSlug) + "/"
                                + (lessonSlug == null ? "?" : lessonSlug) + "）");
                        type = "GUIDE";
                        problemSlug = null;
                        courseSlug = null;
                        lessonSlug = null;
                        if (guideMd.isBlank()) {
                            guideMd = "原计划关联课时不可用，已降级为阶段说明。请重新生成或手工替换任务。";
                        }
                    } else {
                        problemSlug = null;
                    }
                } else {
                    type = "GUIDE";
                    problemSlug = null;
                    courseSlug = null;
                    lessonSlug = null;
                }
                jdbcTemplate.update(
                        """
                        INSERT INTO project_camp_task(
                          stage_id, title, task_type, problem_slug, course_slug, lesson_slug,
                          guide_md, required_flag, sort_order)
                        VALUES (?,?,?,?,?,?,?,?,?)
                        """,
                        stageId,
                        clip(task.getTitle().trim(), 120),
                        type,
                        problemSlug,
                        courseSlug,
                        lessonSlug,
                        clip(guideMd, 8000),
                        task.getRequired() == null || task.getRequired(),
                        taskOrder++);
            }
            if (taskOrder == 1) {
                jdbcTemplate.update(
                        """
                        INSERT INTO project_camp_task(
                          stage_id, title, task_type, problem_slug, course_slug, lesson_slug,
                          guide_md, required_flag, sort_order)
                        VALUES (?,?,?,?,?,?,?,?,?)
                        """,
                        stageId,
                        "阶段说明",
                        "GUIDE",
                        null,
                        null,
                        null,
                        "本阶段暂无匹配到可用题目/章节，可先完成复盘或重新生成集训营。",
                        true,
                        1);
            }
            stageOrder++;
        }

        jdbcTemplate.update(
                """
                INSERT INTO user_camp_progress(user_id, camp_id, started_at, updated_at)
                VALUES (?,?,?,?)
                """,
                userId, campId, Timestamp.valueOf(now), Timestamp.valueOf(now));

        CampDetail detail = getBySlug(slug, userId);
        if (!skippedTasks.isEmpty()) {
            detail.setWarnings(List.copyOf(skippedTasks));
        }
        return detail;
    }

    public CampDetail updateOwnedCamp(Long userId, String slug, String title, String summary) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        CampDetail camp = getBySlug(slug, userId);
        if (camp.getOwnerUserId() == null || !userId.equals(camp.getOwnerUserId())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "只能修改自己的 AI 集训营");
        }
        String nextTitle = title == null || title.isBlank() ? camp.getTitle() : clip(title.trim(), 120);
        String nextSummary = summary == null || summary.isBlank()
                ? camp.getSummary()
                : clip(summary.trim(), 500);
        jdbcTemplate.update(
                """
                UPDATE project_camp
                SET title = ?, summary = ?, updated_at = ?
                WHERE id = ? AND owner_user_id = ?
                """,
                nextTitle,
                nextSummary,
                Timestamp.valueOf(LocalDateTime.now()),
                camp.getId(),
                userId);
        return getBySlug(slug, userId);
    }

    public void deleteOwnedCamp(Long userId, String slug) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        CampDetail camp = getBySlug(slug, userId);
        if (camp.getOwnerUserId() == null || !userId.equals(camp.getOwnerUserId())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "只能删除自己的 AI 集训营");
        }
        Long campId = camp.getId();
        List<Long> taskIds = jdbcTemplate.query(
                """
                SELECT t.id FROM project_camp_task t
                JOIN project_camp_stage s ON s.id = t.stage_id
                WHERE s.camp_id = ?
                """,
                (rs, i) -> rs.getLong(1),
                campId);
        for (Long taskId : taskIds) {
            jdbcTemplate.update("DELETE FROM user_camp_task_done WHERE task_id = ?", taskId);
        }
        jdbcTemplate.update("DELETE FROM user_camp_progress WHERE camp_id = ?", campId);
        List<Long> stageIds = jdbcTemplate.query(
                "SELECT id FROM project_camp_stage WHERE camp_id = ?",
                (rs, i) -> rs.getLong(1),
                campId);
        for (Long stageId : stageIds) {
            jdbcTemplate.update("DELETE FROM project_camp_task WHERE stage_id = ?", stageId);
        }
        jdbcTemplate.update("DELETE FROM project_camp_stage WHERE camp_id = ?", campId);
        jdbcTemplate.update("DELETE FROM project_camp WHERE id = ? AND owner_user_id = ?", campId, userId);
    }

    private String uniqueSlug(String hint, Long userId) {
        String base = slugify(hint);
        if (base.length() < 3) base = "camp";
        String candidate = "ai-" + userId + "-" + base;
        if (candidate.length() > 60) candidate = candidate.substring(0, 60);
        String slug = candidate;
        int i = 1;
        while (true) {
            Integer n = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM project_camp WHERE slug = ?", Integer.class, slug);
            if (n == null || n == 0) break;
            String suffix = "-" + i++;
            slug = candidate.substring(0, Math.min(candidate.length(), 60 - suffix.length())) + suffix;
        }
        return slug;
    }

    private static final Pattern NON_SLUG = Pattern.compile("[^a-z0-9\\-]+");

    private static String slugify(String raw) {
        String s = raw == null ? "" : raw.toLowerCase(Locale.ROOT).trim();
        s = s.replaceAll("[\\s_]+", "-");
        s = NON_SLUG.matcher(s).replaceAll("");
        s = s.replaceAll("-{2,}", "-");
        s = s.replaceAll("^-|-$", "");
        return s.isBlank() ? "camp" : s;
    }

    private static String normalizeDifficulty(String d) {
        if (d == null) return "MEDIUM";
        String u = d.trim().toUpperCase(Locale.ROOT);
        if (u.contains("EASY") || u.contains("简单")) return "EASY";
        if (u.contains("HARD") || u.contains("困难")) return "HARD";
        return "MEDIUM";
    }

    private static String normalizeTaskType(String t) {
        if (t == null) return "GUIDE";
        String u = t.trim().toUpperCase(Locale.ROOT);
        if (u.contains("PROBLEM") || u.contains("题")) return "PROBLEM";
        if (u.contains("LESSON") || u.contains("课") || u.contains("章")) return "LESSON";
        return "GUIDE";
    }

    private static String blankToNull(String v) {
        return v == null || v.isBlank() ? null : v.trim();
    }

    private static String clip(String s, int max) {
        if (s == null) return "";
        return s.length() <= max ? s : s.substring(0, max);
    }

    private CampSummary mapSummary(java.sql.ResultSet rs) throws java.sql.SQLException {
        Long owner = rs.getObject("owner_user_id") == null ? null : rs.getLong("owner_user_id");
        return CampSummary.builder()
                .id(rs.getLong("id"))
                .slug(rs.getString("slug"))
                .title(rs.getString("title"))
                .summary(rs.getString("summary"))
                .difficulty(rs.getString("difficulty"))
                .category(rs.getString("category"))
                .estimatedHours(rs.getInt("estimated_hours"))
                .sortOrder(rs.getInt("sort_order"))
                .ownerUserId(owner)
                .source(rs.getString("source"))
                .templateResult(rs.getBoolean("template_result"))
                .mine(false)
                .build();
    }

    public CampDetail getBySlug(String slug, Long userId) {
        if (slug == null || slug.isBlank()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "slug 必填");
        }
        CampDetail camp = jdbcTemplate.query(
                """
                SELECT id, slug, title, summary, difficulty, category, estimated_hours, sort_order,
                       owner_user_id, source, template_result
                FROM project_camp
                WHERE slug = ? AND status = 'PUBLISHED'
                """,
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "集训营不存在");
                    }
                    Long owner = rs.getObject("owner_user_id") == null ? null : rs.getLong("owner_user_id");
                    if (owner != null && (userId == null || !owner.equals(userId))) {
                        throw new BizException(ErrorCode.NOT_FOUND, "集训营不存在");
                    }
                    return CampDetail.builder()
                            .id(rs.getLong("id"))
                            .slug(rs.getString("slug"))
                            .title(rs.getString("title"))
                            .summary(rs.getString("summary"))
                            .difficulty(rs.getString("difficulty"))
                            .category(rs.getString("category"))
                            .estimatedHours(rs.getInt("estimated_hours"))
                            .sortOrder(rs.getInt("sort_order"))
                            .ownerUserId(owner)
                            .source(rs.getString("source"))
                            .templateResult(rs.getBoolean("template_result"))
                            .mine(owner != null && userId != null && owner.equals(userId))
                            .stages(new ArrayList<>())
                            .build();
                },
                slug.trim());

        List<StageView> stages = jdbcTemplate.query(
                """
                SELECT id, title, summary, sort_order
                FROM project_camp_stage
                WHERE camp_id = ?
                ORDER BY sort_order, id
                """,
                (rs, i) -> StageView.builder()
                        .id(rs.getLong("id"))
                        .title(rs.getString("title"))
                        .summary(rs.getString("summary"))
                        .sortOrder(rs.getInt("sort_order"))
                        .tasks(new ArrayList<>())
                        .build(),
                camp.getId());

        Map<Long, StageView> stageMap = new HashMap<>();
        for (StageView s : stages) {
            stageMap.put(s.getId(), s);
        }

        List<TaskView> tasks = jdbcTemplate.query(
                """
                SELECT t.id, t.stage_id, t.title, t.task_type, t.problem_slug, t.course_slug, t.lesson_slug,
                       t.guide_md, t.required_flag, t.sort_order,
                       p.id AS problem_id, p.title AS problem_title, p.difficulty AS problem_difficulty,
                       p.status AS problem_status
                FROM project_camp_task t
                JOIN project_camp_stage s ON s.id = t.stage_id
                LEFT JOIN problem p ON p.slug = t.problem_slug
                WHERE s.camp_id = ?
                ORDER BY s.sort_order, t.sort_order, t.id
                """,
                (rs, i) -> {
                    String type = rs.getString("task_type");
                    String problemSlug = rs.getString("problem_slug");
                    String courseSlug = rs.getString("course_slug");
                    String lessonSlug = rs.getString("lesson_slug");
                    String href = null;
                    if ("PROBLEM".equals(type) && problemSlug != null) {
                        href = "/problems/" + problemSlug;
                    } else if ("LESSON".equals(type) && courseSlug != null && lessonSlug != null) {
                        href = "/learn/" + courseSlug + "/" + lessonSlug;
                    } else if ("GUIDE".equals(type)) {
                        href = "/community";
                    }
                    Long problemId = rs.getObject("problem_id") == null ? null : rs.getLong("problem_id");
                    return TaskView.builder()
                            .id(rs.getLong("id"))
                            .stageId(rs.getLong("stage_id"))
                            .title(rs.getString("title"))
                            .taskType(type)
                            .problemSlug(problemSlug)
                            .problemId(problemId)
                            .problemTitle(rs.getString("problem_title"))
                            .problemDifficulty(rs.getString("problem_difficulty"))
                            .problemAvailable(problemId != null && "PUBLISHED".equals(rs.getString("problem_status")))
                            .courseSlug(courseSlug)
                            .lessonSlug(lessonSlug)
                            .guideMd(rs.getString("guide_md"))
                            .required(rs.getBoolean("required_flag"))
                            .sortOrder(rs.getInt("sort_order"))
                            .href(href)
                            .done(false)
                            .build();
                },
                camp.getId());

        Set<String> solved = userId == null ? Set.of() : loadSolvedProblemSlugs(userId);
        Set<Long> doneGuides = userId == null ? Set.of() : loadDoneGuideTasks(userId, camp.getId());

        int taskTotal = 0;
        int taskDone = 0;
        int problemTotal = 0;
        int problemDone = 0;

        for (TaskView t : tasks) {
            boolean done = false;
            if ("PROBLEM".equals(t.getTaskType()) && t.getProblemSlug() != null) {
                problemTotal++;
                done = solved.contains(t.getProblemSlug());
                if (done) problemDone++;
            } else if ("GUIDE".equals(t.getTaskType())) {
                done = doneGuides.contains(t.getId());
            } else if ("LESSON".equals(t.getTaskType())) {
                /* 章节阅读暂以「已开始本营」或手动完成标记；无进度表时默认未完成 */
                done = doneGuides.contains(t.getId());
            }
            t.setDone(done);
            taskTotal++;
            if (done) taskDone++;
            StageView stage = stageMap.get(t.getStageId());
            if (stage != null) {
                stage.getTasks().add(t);
            }
        }

        camp.setStages(stages);
        camp.setTaskTotal(taskTotal);
        camp.setTaskDone(taskDone);
        camp.setProblemTotal(problemTotal);
        camp.setProblemDone(problemDone);
        camp.setProgressPercent(taskTotal == 0 ? 0 : (int) Math.round(100.0 * taskDone / taskTotal));
        camp.setStarted(userId != null && isStarted(userId, camp.getId()));
        return camp;
    }

    public void start(Long userId, String slug) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        CampDetail camp = getBySlug(slug, userId);
        LocalDateTime now = LocalDateTime.now();
        int updated = jdbcTemplate.update(
                """
                UPDATE user_camp_progress SET updated_at = ? WHERE user_id = ? AND camp_id = ?
                """,
                Timestamp.valueOf(now), userId, camp.getId());
        if (updated == 0) {
            jdbcTemplate.update(
                    """
                    INSERT INTO user_camp_progress(user_id, camp_id, started_at, updated_at)
                    VALUES (?,?,?,?)
                    """,
                    userId, camp.getId(), Timestamp.valueOf(now), Timestamp.valueOf(now));
        }
    }

    public void completeTask(Long userId, String slug, Long taskId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (taskId == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "taskId 必填");
        }
        CampDetail camp = getBySlug(slug, userId);
        Map<String, Object> task = jdbcTemplate.query(
                """
                SELECT t.id, t.task_type
                FROM project_camp_task t
                JOIN project_camp_stage s ON s.id = t.stage_id
                WHERE t.id = ? AND s.camp_id = ?
                """,
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "任务不存在");
                    }
                    return Map.of(
                            "id", rs.getLong("id"),
                            "type", rs.getString("task_type"));
                },
                taskId, camp.getId());

        String type = String.valueOf(task.get("type"));
        if (!"GUIDE".equals(type) && !"LESSON".equals(type)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "编程题请通过提交 AC 自动完成");
        }

        start(userId, slug);
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_camp_task_done WHERE user_id = ? AND task_id = ?",
                Integer.class, userId, taskId);
        Timestamp now = Timestamp.valueOf(LocalDateTime.now());
        if (exists != null && exists > 0) {
            jdbcTemplate.update(
                    "UPDATE user_camp_task_done SET completed_at = ? WHERE user_id = ? AND task_id = ?",
                    now, userId, taskId);
        } else {
            jdbcTemplate.update(
                    "INSERT INTO user_camp_task_done(user_id, task_id, completed_at) VALUES (?,?,?)",
                    userId, taskId, now);
        }
    }

    public void uncompleteTask(Long userId, String slug, Long taskId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (taskId == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "taskId 必填");
        }
        CampDetail camp = getBySlug(slug, userId);
        Map<String, Object> task = jdbcTemplate.query(
                """
                SELECT t.id, t.task_type
                FROM project_camp_task t
                JOIN project_camp_stage s ON s.id = t.stage_id
                WHERE t.id = ? AND s.camp_id = ?
                """,
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "任务不存在");
                    }
                    return Map.of(
                            "id", rs.getLong("id"),
                            "type", rs.getString("task_type"));
                },
                taskId, camp.getId());
        String type = String.valueOf(task.get("type"));
        if (!"GUIDE".equals(type) && !"LESSON".equals(type)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "编程题进度由 AC 记录决定，无法手动撤销");
        }
        jdbcTemplate.update(
                "DELETE FROM user_camp_task_done WHERE user_id = ? AND task_id = ?",
                userId, taskId);
    }

    private void fillCounts(CampSummary camp, Long userId) {
        Integer taskTotal = jdbcTemplate.queryForObject(
                """
                SELECT COUNT(*) FROM project_camp_task t
                JOIN project_camp_stage s ON s.id = t.stage_id
                WHERE s.camp_id = ?
                """,
                Integer.class, camp.getId());
        Integer problemTotal = jdbcTemplate.queryForObject(
                """
                SELECT COUNT(*) FROM project_camp_task t
                JOIN project_camp_stage s ON s.id = t.stage_id
                WHERE s.camp_id = ? AND t.task_type = 'PROBLEM' AND t.problem_slug IS NOT NULL
                """,
                Integer.class, camp.getId());
        camp.setTaskTotal(taskTotal == null ? 0 : taskTotal);
        camp.setProblemTotal(problemTotal == null ? 0 : problemTotal);

        if (userId == null) {
            camp.setTaskDone(0);
            camp.setProblemDone(0);
            camp.setProgressPercent(0);
            camp.setStarted(false);
            return;
        }

        Set<String> solved = loadSolvedProblemSlugs(userId);
        List<String> problemSlugs = jdbcTemplate.query(
                """
                SELECT t.problem_slug FROM project_camp_task t
                JOIN project_camp_stage s ON s.id = t.stage_id
                WHERE s.camp_id = ? AND t.task_type = 'PROBLEM' AND t.problem_slug IS NOT NULL
                """,
                (rs, i) -> rs.getString(1),
                camp.getId());
        int problemDone = 0;
        for (String ps : problemSlugs) {
            if (solved.contains(ps)) problemDone++;
        }
        Set<Long> doneGuides = loadDoneGuideTasks(userId, camp.getId());
        int softDone = doneGuides.size();
        int taskDone = problemDone + softDone;
        int total = camp.getTaskTotal();
        camp.setProblemDone(problemDone);
        camp.setTaskDone(Math.min(taskDone, total));
        camp.setProgressPercent(total == 0 ? 0 : (int) Math.round(100.0 * camp.getTaskDone() / total));
        camp.setStarted(isStarted(userId, camp.getId()) || camp.getTaskDone() > 0);
    }

    private boolean isStarted(Long userId, Long campId) {
        Integer n = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_camp_progress WHERE user_id = ? AND camp_id = ?",
                Integer.class, userId, campId);
        return n != null && n > 0;
    }

    private Set<String> loadSolvedProblemSlugs(Long userId) {
        List<String> rows = jdbcTemplate.query(
                """
                SELECT DISTINCT p.slug
                FROM submission s
                JOIN judge_result jr ON jr.submission_id = s.id
                JOIN problem p ON p.id = s.problem_id
                WHERE s.user_id = ? AND jr.verdict_summary = 'AC'
                """,
                (rs, i) -> rs.getString(1),
                userId);
        return new HashSet<>(rows);
    }

    private Set<Long> loadDoneGuideTasks(Long userId, Long campId) {
        List<Long> rows = jdbcTemplate.query(
                """
                SELECT d.task_id
                FROM user_camp_task_done d
                JOIN project_camp_task t ON t.id = d.task_id
                JOIN project_camp_stage s ON s.id = t.stage_id
                WHERE d.user_id = ? AND s.camp_id = ?
                """,
                (rs, i) -> rs.getLong(1),
                userId, campId);
        return new HashSet<>(rows);
    }

    @Data
    @Builder
    public static class CampDraft {
        private String slugHint;
        /** 确认后的完整方案 JSON（含 scaffold），供物料定制生成 */
        private String planJson;
        private String title;
        private String summary;
        private String difficulty;
        private String category;
        private Integer estimatedHours;
        private List<StageDraft> stages;
    }

    @Data
    @Builder
    public static class StageDraft {
        private String title;
        private String summary;
        private List<TaskDraft> tasks;
    }

    @Data
    @Builder
    public static class TaskDraft {
        private String title;
        private String taskType;
        private String problemSlug;
        private String courseSlug;
        private String lessonSlug;
        private String guideMd;
        private Boolean required;
    }

    @Data
    @Builder
    public static class CampSummary {
        private Long id;
        private String slug;
        private String title;
        private String summary;
        private String difficulty;
        private String category;
        private Integer estimatedHours;
        private Integer sortOrder;
        private Long ownerUserId;
        private String source;
        private boolean templateResult;
        private boolean mine;
        private int taskTotal;
        private int taskDone;
        private int problemTotal;
        private int problemDone;
        private int progressPercent;
        private boolean started;
    }

    @Data
    @Builder
    public static class CampDetail {
        private Long id;
        private String slug;
        private String title;
        private String summary;
        private String difficulty;
        private String category;
        private Integer estimatedHours;
        private Integer sortOrder;
        private Long ownerUserId;
        private String source;
        private boolean templateResult;
        private boolean mine;
        private List<StageView> stages;
        private int taskTotal;
        private int taskDone;
        private int problemTotal;
        private int problemDone;
        private int progressPercent;
        private boolean started;
        /** CREATE 时无效 PROBLEM/LESSON 降级为 GUIDE 的说明（仅创建响应携带） */
        private List<String> warnings;
    }

    @Data
    @Builder
    public static class StageView {
        private Long id;
        private String title;
        private String summary;
        private Integer sortOrder;
        private List<TaskView> tasks;
    }

    @Data
    @Builder
    public static class TaskView {
        private Long id;
        private Long stageId;
        private String title;
        private String taskType;
        private String problemSlug;
        private Long problemId;
        private String problemTitle;
        private String problemDifficulty;
        private boolean problemAvailable;
        private String courseSlug;
        private String lessonSlug;
        private String guideMd;
        private boolean required;
        private Integer sortOrder;
        private String href;
        private boolean done;
    }
}
