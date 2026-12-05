package com.codepath.content.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.sql.PreparedStatement;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * 项目集训营：题库下的项目化路径（阶段 → 任务 → 题目/章节）。
 *
 * <p>数据访问约定：全量 JdbcTemplate 手写 SQL（与本模块其它 Service 一致，无 JPA Entity）。
 *
 * <p>本轮加固要点：
 * <ul>
 *   <li>写操作全部标注 {@code @Transactional}，避免「有营无阶段/任务」的脏数据；</li>
 *   <li>插入后统一用 {@link GeneratedKeyHolder} 回填主键，替代 {@code SELECT MAX(id)}（并发不安全）；</li>
 *   <li>列表改为批量聚合查询，消除逐营 4~6 次查询的 N+1，并支持分类/来源过滤与分页；</li>
 *   <li>AC 题目查询按需限定 slug 集合，避免每次请求全表扫 submission；</li>
 *   <li>中文标题生成可读 slug（category + 标题短哈希），不再退化为 ai-{uid}-camp；</li>
 *   <li>进度统计口径在列表与详情间统一，逐任务判定，不再用 Math.min 掩盖重复计数。</li>
 * </ul>
 */
@Service
@RequiredArgsConstructor
public class ProjectCampService {

    /** 个人营数量上限（与前端展示的「个人营 n/20」保持一致）。 */
    public static final int MAX_OWNED_CAMPS = 20;

    /** 列表分页默认/最大页大小。 */
    private static final int DEFAULT_PAGE_SIZE = 50;
    private static final int MAX_PAGE_SIZE = 200;

    private final JdbcTemplate jdbcTemplate;

    // ============================================================
    // 列表
    // ============================================================

    /**
     * 兼容旧客户端：返回全量列表（官方营 + 自己的营），按「我的营优先」排序。
     */
    public List<CampSummary> list(Long userId) {
        return list(userId, CampQuery.builder().build()).getItems();
    }

    /**
     * 列表查询：支持分类/来源过滤与分页。
     *
     * @param userId 当前用户；匿名时仅返回官方营
     * @param query  过滤与分页条件；为 null 时等价于默认全量查询
     */
    public CampPage list(Long userId, CampQuery query) {
        CampQuery q = query == null ? CampQuery.builder().build() : query;

        StringBuilder where = new StringBuilder(" WHERE status = 'PUBLISHED'");
        List<Object> args = new ArrayList<>();
        if (userId == null) {
            where.append(" AND owner_user_id IS NULL");
        } else {
            where.append(" AND (owner_user_id IS NULL OR owner_user_id = ?)");
            args.add(userId);
        }
        String category = normalizeFilter(q.getCategory());
        if (category != null) {
            where.append(" AND category = ?");
            args.add(category);
        }
        String source = normalizeFilter(q.getSource());
        if ("AI".equals(source)) {
            // AI 营：仅自己可见的私有营
            if (userId == null) {
                return CampPage.builder().items(List.of()).total(0).page(1).size(0).build();
            }
            where.append(" AND owner_user_id = ?");
            args.add(userId);
        } else if ("SEED".equals(source)) {
            where.append(" AND owner_user_id IS NULL");
        }

        // 排序：自己的营优先，其次按运营排序与 id 倒序（新建的营靠前）
        String orderBy = userId == null
                ? " ORDER BY sort_order, id"
                : " ORDER BY CASE WHEN owner_user_id = ? THEN 0 ELSE 1 END, sort_order, id DESC";
        List<Object> orderArgs = new ArrayList<>(args);
        if (userId != null) {
            orderArgs.add(userId);
        }

        Long totalObj = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM project_camp" + where, Long.class, args.toArray());
        long total = totalObj == null ? 0L : totalObj;

        int page = q.getPage() == null || q.getPage() < 1 ? 1 : q.getPage();
        int size = q.getSize() == null || q.getSize() < 1
                ? DEFAULT_PAGE_SIZE : Math.min(q.getSize(), MAX_PAGE_SIZE);
        // size<=0 视为不分页（兼容旧调用）
        boolean paged = q.getSize() != null && q.getSize() > 0;
        int offset = paged ? (page - 1) * size : 0;

        String sql = "SELECT id, slug, title, summary, difficulty, category, estimated_hours, sort_order,"
                + " owner_user_id, source, template_result FROM project_camp"
                + where + orderBy
                + (paged ? " LIMIT ? OFFSET ?" : "");
        List<Object> queryArgs = new ArrayList<>(orderArgs);
        if (paged) {
            queryArgs.add(size);
            queryArgs.add(offset);
        }

        List<CampSummary> camps = jdbcTemplate.query(sql, (rs, i) -> mapSummary(rs), queryArgs.toArray());
        if (camps.isEmpty()) {
            return CampPage.builder().items(List.of()).total(total).page(page).size(paged ? size : 0).build();
        }

        for (CampSummary camp : camps) {
            camp.setMine(userId != null && camp.getOwnerUserId() != null
                    && userId.equals(camp.getOwnerUserId()));
        }
        fillCountsBatch(camps, userId);

        return CampPage.builder()
                .items(camps)
                .total(total)
                .page(page)
                .size(paged ? size : camps.size())
                .build();
    }

    // ============================================================
    // 创建 / 修改 / 删除
    // ============================================================

    /**
     * 持久化 AI / 模板生成的个人集训营，并自动开始进度。
     *
     * <p>整体在一个事务内完成：营 → 阶段 → 任务 → 进度，任一步失败全部回滚。
     * 无效的题目/章节引用会降级为 GUIDE 说明任务，并通过 {@code warnings} 回传。
     */
    @Transactional(rollbackFor = Exception.class)
    public CampDetail createOwnedCamp(Long userId, CampDraft draft, boolean templateResult) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (draft == null || draft.getTitle() == null || draft.getTitle().isBlank()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "标题必填");
        }

        // 上限口径与前端一致：只统计可见（PUBLISHED）的自有营
        Integer owned = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM project_camp WHERE owner_user_id = ? AND status = 'PUBLISHED'",
                Integer.class, userId);
        if (owned != null && owned >= MAX_OWNED_CAMPS) {
            throw new BizException(ErrorCode.BAD_REQUEST,
                    "个人集训营已达上限（" + MAX_OWNED_CAMPS + "），请先删除不用的营");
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

        String category = draft.getCategory() == null || draft.getCategory().isBlank()
                ? "general" : draft.getCategory().trim().toLowerCase(Locale.ROOT);
        String slug = uniqueSlug(
                draft.getSlugHint() != null ? draft.getSlugHint() : draft.getTitle(), category, userId);
        String difficulty = normalizeDifficulty(draft.getDifficulty());
        int hours = draft.getEstimatedHours() == null
                ? 8 : Math.max(2, Math.min(40, draft.getEstimatedHours()));
        String summary = clip(draft.getSummary() == null || draft.getSummary().isBlank()
                ? "AI 生成的个性化项目集训营" : draft.getSummary().trim(), 500);
        LocalDateTime now = LocalDateTime.now();

        Long campId = insertAndReturnKey(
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
            if (stage == null || stage.getTitle() == null || stage.getTitle().isBlank()) {
                continue;
            }
            Long stageId = insertAndReturnKey(
                    "INSERT INTO project_camp_stage(camp_id, title, summary, sort_order) VALUES (?,?,?,?)",
                    campId,
                    clip(stage.getTitle().trim(), 120),
                    clip(stage.getSummary() == null ? "" : stage.getSummary().trim(), 500),
                    stageOrder);

            int taskOrder = 1;
            List<TaskDraft> tasks = stage.getTasks() == null ? List.of() : stage.getTasks();
            for (TaskDraft task : tasks) {
                if (task == null || task.getTitle() == null || task.getTitle().isBlank()) {
                    continue;
                }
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

            // 阶段内没有任何有效任务时补一条说明，避免出现空阶段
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

    /** 仅允许修改自有营的标题与简介（阶段与任务需重新生成）。 */
    @Transactional(rollbackFor = Exception.class)
    public CampDetail updateOwnedCamp(Long userId, String slug, String title, String summary) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        CampDetail camp = getBySlug(slug, userId);
        assertOwner(userId, camp);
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

    /**
     * 删除自有营。
     *
     * <p>V101 已补齐 ON DELETE CASCADE 外键，这里仍显式按依赖顺序清理，
     * 以兼容外键尚未建立的旧库；所有删除在同一事务内完成。
     */
    @Transactional(rollbackFor = Exception.class)
    public void deleteOwnedCamp(Long userId, String slug) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        CampDetail camp = getBySlug(slug, userId);
        assertOwner(userId, camp);
        Long campId = camp.getId();

        jdbcTemplate.update(
                """
                DELETE FROM user_camp_task_done
                WHERE task_id IN (
                    SELECT t.id FROM project_camp_task t
                    JOIN project_camp_stage s ON s.id = t.stage_id
                    WHERE s.camp_id = ?
                )
                """,
                campId);
        jdbcTemplate.update("DELETE FROM user_camp_progress WHERE camp_id = ?", campId);
        jdbcTemplate.update(
                """
                DELETE FROM project_camp_task
                WHERE stage_id IN (SELECT id FROM project_camp_stage WHERE camp_id = ?)
                """,
                campId);
        jdbcTemplate.update("DELETE FROM project_camp_stage WHERE camp_id = ?", campId);
        // 物料与领取记录由 V85/V101 的外键级联清理；此处兜底删除，避免旧库残留
        jdbcTemplate.update(
                """
                DELETE FROM user_camp_asset_claim
                WHERE asset_id IN (SELECT id FROM project_camp_asset WHERE camp_id = ?)
                """,
                campId);
        jdbcTemplate.update("DELETE FROM project_camp_asset WHERE camp_id = ?", campId);
        jdbcTemplate.update("DELETE FROM project_camp WHERE id = ? AND owner_user_id = ?", campId, userId);
    }

    private void assertOwner(Long userId, CampDetail camp) {
        if (camp.getOwnerUserId() == null || !userId.equals(camp.getOwnerUserId())) {
            throw new BizException(ErrorCode.FORBIDDEN, "只能操作自己的 AI 集训营");
        }
    }

    // ============================================================
    // slug 生成
    // ============================================================

    private static final Pattern NON_SLUG = Pattern.compile("[^a-z0-9\\-]+");

    /**
     * 生成全局唯一 slug。
     *
     * <p>中文标题此前会退化为 {@code ai-{uid}-camp}，可读性差且不利于分享。
     * 现在优先保留标题中的 ASCII 词；若不足 3 个字符（典型如纯中文标题），
     * 退化为「分类 + 标题短哈希」，保证可读、稳定且不冲突。
     */
    private String uniqueSlug(String hint, String category, Long userId) {
        String base = slugify(hint, category);
        String candidate = "ai-" + userId + "-" + base;
        if (candidate.length() > 60) {
            candidate = candidate.substring(0, 60);
        }
        String slug = candidate;
        int i = 1;
        while (true) {
            Integer n = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM project_camp WHERE slug = ?", Integer.class, slug);
            if (n == null || n == 0) {
                return slug;
            }
            String suffix = "-" + i++;
            slug = candidate.substring(0, Math.min(candidate.length(), 60 - suffix.length())) + suffix;
        }
    }

    private static String slugify(String raw, String category) {
        String s = raw == null ? "" : raw.toLowerCase(Locale.ROOT).trim();
        s = s.replaceAll("[\\s_]+", "-");
        s = NON_SLUG.matcher(s).replaceAll("");
        s = s.replaceAll("-{2,}", "-");
        s = s.replaceAll("^-|-$", "");
        if (s.length() >= 3) {
            return s;
        }
        // 纯中文/符号标题：用分类 + 标题短哈希，保证可读且稳定
        String cat = category == null ? "" : category.toLowerCase(Locale.ROOT).trim();
        cat = NON_SLUG.matcher(cat).replaceAll("");
        if (cat.isBlank()) {
            cat = "camp";
        }
        return cat + "-" + shortHash(raw);
    }

    /** 标题的 6 位稳定短哈希（SHA-256 前 3 字节）。 */
    private static String shortHash(String raw) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] digest = md.digest((raw == null ? "" : raw).getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(6);
            for (int i = 0; i < 3; i++) {
                sb.append(String.format("%02x", digest[i]));
            }
            return sb.toString();
        } catch (Exception ex) {
            return "000000";
        }
    }

    // ============================================================
    // 详情
    // ============================================================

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
                    // 他人私有营一律按「不存在」处理，避免泄露 slug 是否有效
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

        Map<Long, StageView> stageMap = new LinkedHashMap<>();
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

        // 进度：仅查询本营涉及的题目与任务，避免全表扫描
        Set<String> neededProblemSlugs = new LinkedHashSet<>();
        for (TaskView t : tasks) {
            if ("PROBLEM".equals(t.getTaskType()) && t.getProblemSlug() != null) {
                neededProblemSlugs.add(t.getProblemSlug());
            }
        }
        Set<String> solved = userId == null || neededProblemSlugs.isEmpty()
                ? Set.of() : loadSolvedProblemSlugs(userId, neededProblemSlugs);
        Set<Long> doneSoftTasks = userId == null ? Set.of() : loadDoneTaskIds(userId, camp.getId());

        int taskTotal = 0;
        int taskDone = 0;
        int problemTotal = 0;
        int problemDone = 0;

        for (TaskView t : tasks) {
            boolean done = isTaskDone(t, solved, doneSoftTasks);
            if ("PROBLEM".equals(t.getTaskType()) && t.getProblemSlug() != null) {
                problemTotal++;
                if (done) {
                    problemDone++;
                }
            }
            t.setDone(done);
            taskTotal++;
            if (done) {
                taskDone++;
            }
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
        camp.setProgressPercent(percent(taskDone, taskTotal));
        camp.setStarted(userId != null && isStarted(userId, camp.getId()));
        return camp;
    }

    /**
     * 单任务完成判定（列表与详情共用同一口径）。
     *
     * <ul>
     *   <li>PROBLEM：该题存在 AC 提交即算完成（与营无关，历史 AC 同样计入）；</li>
     *   <li>GUIDE / LESSON：以 {@code user_camp_task_done} 的人工标记为准。</li>
     * </ul>
     */
    private static boolean isTaskDone(TaskView t, Set<String> solved, Set<Long> doneSoftTasks) {
        if ("PROBLEM".equals(t.getTaskType()) && t.getProblemSlug() != null) {
            return solved.contains(t.getProblemSlug());
        }
        return doneSoftTasks.contains(t.getId());
    }

    private static int percent(int done, int total) {
        return total == 0 ? 0 : (int) Math.round(100.0 * done / total);
    }

    // ============================================================
    // 进度
    // ============================================================

    @Transactional(rollbackFor = Exception.class)
    public void start(Long userId, String slug) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        CampDetail camp = getBySlug(slug, userId);
        upsertProgress(userId, camp.getId());
    }

    private void upsertProgress(Long userId, Long campId) {
        LocalDateTime now = LocalDateTime.now();
        int updated = jdbcTemplate.update(
                "UPDATE user_camp_progress SET updated_at = ? WHERE user_id = ? AND camp_id = ?",
                Timestamp.valueOf(now), userId, campId);
        if (updated == 0) {
            jdbcTemplate.update(
                    """
                    INSERT INTO user_camp_progress(user_id, camp_id, started_at, updated_at)
                    VALUES (?,?,?,?)
                    """,
                    userId, campId, Timestamp.valueOf(now), Timestamp.valueOf(now));
        }
    }

    /** 标记 GUIDE / LESSON 任务完成；编程题只能通过 AC 自动完成。 */
    @Transactional(rollbackFor = Exception.class)
    public void completeTask(Long userId, String slug, Long taskId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (taskId == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "taskId 必填");
        }
        CampDetail camp = getBySlug(slug, userId);
        String type = loadTaskType(camp.getId(), taskId);
        if (!"GUIDE".equals(type) && !"LESSON".equals(type)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "编程题请通过提交 AC 自动完成");
        }

        upsertProgress(userId, camp.getId());
        Timestamp now = Timestamp.valueOf(LocalDateTime.now());
        int updated = jdbcTemplate.update(
                "UPDATE user_camp_task_done SET completed_at = ? WHERE user_id = ? AND task_id = ?",
                now, userId, taskId);
        if (updated == 0) {
            jdbcTemplate.update(
                    "INSERT INTO user_camp_task_done(user_id, task_id, completed_at) VALUES (?,?,?)",
                    userId, taskId, now);
        }
    }

    /** 撤销 GUIDE / LESSON 的人工完成标记；编程题进度由 AC 记录决定，不可撤销。 */
    @Transactional(rollbackFor = Exception.class)
    public void uncompleteTask(Long userId, String slug, Long taskId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (taskId == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "taskId 必填");
        }
        CampDetail camp = getBySlug(slug, userId);
        String type = loadTaskType(camp.getId(), taskId);
        if (!"GUIDE".equals(type) && !"LESSON".equals(type)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "编程题进度由 AC 记录决定，无法手动撤销");
        }
        jdbcTemplate.update(
                "DELETE FROM user_camp_task_done WHERE user_id = ? AND task_id = ?",
                userId, taskId);
    }

    /** 校验任务归属当前营并返回任务类型。 */
    private String loadTaskType(Long campId, Long taskId) {
        return jdbcTemplate.query(
                """
                SELECT t.task_type
                FROM project_camp_task t
                JOIN project_camp_stage s ON s.id = t.stage_id
                WHERE t.id = ? AND s.camp_id = ?
                """,
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "任务不存在");
                    }
                    return rs.getString(1);
                },
                taskId, campId);
    }

    // ============================================================
    // 批量统计（消除列表 N+1）
    // ============================================================

    /**
     * 为一批营填充任务数、题目数、完成数与进度。
     *
     * <p>固定 5 次查询（与营数量无关），替代此前逐营 4~6 次查询。
     */
    private void fillCountsBatch(List<CampSummary> camps, Long userId) {
        List<Long> campIds = camps.stream().map(CampSummary::getId).toList();
        String in = placeholders(campIds.size());

        // ① 任务总数 / 题目总数
        Map<Long, int[]> totals = new HashMap<>();
        jdbcTemplate.query(
                "SELECT s.camp_id, COUNT(*) AS task_total,"
                        + " SUM(CASE WHEN t.task_type = 'PROBLEM' AND t.problem_slug IS NOT NULL"
                        + " THEN 1 ELSE 0 END) AS problem_total"
                        + " FROM project_camp_task t"
                        + " JOIN project_camp_stage s ON s.id = t.stage_id"
                        + " WHERE s.camp_id IN (" + in + ")"
                        + " GROUP BY s.camp_id",
                rs -> {
                    totals.put(rs.getLong("camp_id"), new int[]{
                            rs.getInt("task_total"), rs.getInt("problem_total")});
                },
                campIds.toArray());

        if (userId == null) {
            for (CampSummary camp : camps) {
                int[] t = totals.getOrDefault(camp.getId(), new int[]{0, 0});
                camp.setTaskTotal(t[0]);
                camp.setProblemTotal(t[1]);
                camp.setTaskDone(0);
                camp.setProblemDone(0);
                camp.setProgressPercent(0);
                camp.setStarted(false);
            }
            return;
        }

        // ② 各营涉及的题目 slug（按营分组）
        Map<Long, List<String>> problemSlugsByCamp = new HashMap<>();
        Set<String> allProblemSlugs = new LinkedHashSet<>();
        jdbcTemplate.query(
                "SELECT s.camp_id, t.problem_slug"
                        + " FROM project_camp_task t"
                        + " JOIN project_camp_stage s ON s.id = t.stage_id"
                        + " WHERE s.camp_id IN (" + in + ")"
                        + " AND t.task_type = 'PROBLEM' AND t.problem_slug IS NOT NULL",
                rs -> {
                    String ps = rs.getString("problem_slug");
                    problemSlugsByCamp.computeIfAbsent(rs.getLong("camp_id"), k -> new ArrayList<>()).add(ps);
                    allProblemSlugs.add(ps);
                },
                campIds.toArray());

        // ③ AC 题目（仅查涉及的 slug）
        Set<String> solved = allProblemSlugs.isEmpty()
                ? Set.of() : loadSolvedProblemSlugs(userId, allProblemSlugs);

        // ④ 人工完成的任务（按营分组，同时带出任务类型以区分 AC 完成，避免重复计数）
        Map<Long, Set<Long>> doneSoftTasksByCamp = new HashMap<>();
        jdbcTemplate.query(
                "SELECT s.camp_id, d.task_id"
                        + " FROM user_camp_task_done d"
                        + " JOIN project_camp_task t ON t.id = d.task_id"
                        + " JOIN project_camp_stage s ON s.id = t.stage_id"
                        + " WHERE d.user_id = ? AND s.camp_id IN (" + in + ")"
                        + " AND (t.task_type <> 'PROBLEM' OR t.problem_slug IS NULL)",
                rs -> {
                    doneSoftTasksByCamp.computeIfAbsent(rs.getLong("camp_id"), k -> new HashSet<>())
                            .add(rs.getLong("task_id"));
                },
                prepend(userId, campIds));

        // ⑤ 已开始的营
        Set<Long> startedCamps = new HashSet<>(jdbcTemplate.query(
                "SELECT camp_id FROM user_camp_progress WHERE user_id = ? AND camp_id IN (" + in + ")",
                (rs, i) -> rs.getLong(1),
                prepend(userId, campIds)));

        for (CampSummary camp : camps) {
            int[] t = totals.getOrDefault(camp.getId(), new int[]{0, 0});
            int taskTotal = t[0];
            int problemTotal = t[1];

            int problemDone = 0;
            for (String ps : problemSlugsByCamp.getOrDefault(camp.getId(), List.of())) {
                if (solved.contains(ps)) {
                    problemDone++;
                }
            }
            // 人工完成数：查询 ④ 已排除 PROBLEM 任务，不会与 AC 题目重复计数
            int softDone = doneSoftTasksByCamp.getOrDefault(camp.getId(), Set.of()).size();
            int taskDone = Math.min(problemDone + softDone, taskTotal);

            camp.setTaskTotal(taskTotal);
            camp.setProblemTotal(problemTotal);
            camp.setProblemDone(problemDone);
            camp.setTaskDone(taskDone);
            camp.setProgressPercent(percent(taskDone, taskTotal));
            camp.setStarted(startedCamps.contains(camp.getId()) || taskDone > 0);
        }
    }

    private static String placeholders(int n) {
        return String.join(",", Collections.nCopies(Math.max(n, 1), "?"));
    }

    private static Object[] prepend(Object first, List<Long> rest) {
        Object[] args = new Object[rest.size() + 1];
        args[0] = first;
        for (int i = 0; i < rest.size(); i++) {
            args[i + 1] = rest.get(i);
        }
        return args;
    }

    // ============================================================
    // 私有查询
    // ============================================================

    private boolean isStarted(Long userId, Long campId) {
        Integer n = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_camp_progress WHERE user_id = ? AND camp_id = ?",
                Integer.class, userId, campId);
        return n != null && n > 0;
    }

    /**
     * 查询用户已 AC 的题目 slug。
     *
     * @param slugs 限定范围；为空时直接返回空集合，避免无谓的全表扫描
     */
    private Set<String> loadSolvedProblemSlugs(Long userId, Set<String> slugs) {
        if (slugs == null || slugs.isEmpty()) {
            return Set.of();
        }
        List<Object> args = new ArrayList<>();
        args.add(userId);
        args.addAll(slugs);
        List<String> rows = jdbcTemplate.query(
                "SELECT DISTINCT p.slug"
                        + " FROM submission s"
                        + " JOIN judge_result jr ON jr.submission_id = s.id"
                        + " JOIN problem p ON p.id = s.problem_id"
                        + " WHERE s.user_id = ? AND jr.verdict_summary = 'AC'"
                        + " AND p.slug IN (" + placeholders(slugs.size()) + ")",
                (rs, i) -> rs.getString(1),
                args.toArray());
        return new HashSet<>(rows);
    }

    /** 查询用户在某营内人工标记完成的任务 id。 */
    private Set<Long> loadDoneTaskIds(Long userId, Long campId) {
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

    // ============================================================
    // 工具
    // ============================================================

    /**
     * 插入并回填自增主键（替代 SELECT MAX(id)，并发安全）。
     *
     * <p>注意：H2 在表含 {@code DEFAULT CURRENT_TIMESTAMP} 列时，{@code RETURN_GENERATED_KEYS}
     * 会返回多个键（id + 时间戳），此时 {@link GeneratedKeyHolder#getKey()} 会抛异常。
     * 因此这里显式指定主键列名，并从键集合中按列名兜底取值，兼容 H2 与 MySQL。
     */
    private Long insertAndReturnKey(String sql, Object... args) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(con -> {
            PreparedStatement ps = con.prepareStatement(sql, new String[]{"id"});
            for (int i = 0; i < args.length; i++) {
                ps.setObject(i + 1, args[i]);
            }
            return ps;
        }, keyHolder);

        // 注意：多列键时 getKey() 会抛异常而非返回 null，因此统一走 getKeys()
        Number key = null;
        Map<String, Object> keys = keyHolder.getKeys();
        if (keys != null) {
            for (Map.Entry<String, Object> e : keys.entrySet()) {
                if (e.getKey() != null && "id".equalsIgnoreCase(e.getKey())
                        && e.getValue() instanceof Number n) {
                    key = n;
                    break;
                }
            }
            if (key == null) {
                for (Object v : keys.values()) {
                    if (v instanceof Number n) {
                        key = n;
                        break;
                    }
                }
            }
        }
        if (key == null) {
            throw new BizException(ErrorCode.INTERNAL, "保存失败：未获取到主键");
        }
        return key.longValue();
    }

    private static String normalizeFilter(String raw) {
        if (raw == null || raw.isBlank() || "all".equalsIgnoreCase(raw.trim())) {
            return null;
        }
        return raw.trim().toLowerCase(Locale.ROOT);
    }

    private static String normalizeDifficulty(String d) {
        if (d == null) {
            return "MEDIUM";
        }
        String u = d.trim().toUpperCase(Locale.ROOT);
        if (u.contains("EASY") || u.contains("简单")) {
            return "EASY";
        }
        if (u.contains("HARD") || u.contains("困难")) {
            return "HARD";
        }
        return "MEDIUM";
    }

    private static String normalizeTaskType(String t) {
        if (t == null) {
            return "GUIDE";
        }
        String u = t.trim().toUpperCase(Locale.ROOT);
        if (u.contains("PROBLEM") || u.contains("题")) {
            return "PROBLEM";
        }
        if (u.contains("LESSON") || u.contains("课") || u.contains("章")) {
            return "LESSON";
        }
        return "GUIDE";
    }

    private static String blankToNull(String v) {
        return v == null || v.isBlank() ? null : v.trim();
    }

    private static String clip(String s, int max) {
        if (s == null) {
            return "";
        }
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

    // ============================================================
    // 内部模型
    // ============================================================

    /** 列表过滤与分页条件。 */
    @Data
    @Builder
    public static class CampQuery {
        /** 分类过滤（erp / wms / ai-service / o2o / crm 等），空或 all 表示不过滤 */
        private String category;
        /** 来源过滤：AI（仅自己的营）/ SEED（官方营），空或 all 表示不过滤 */
        private String source;
        /** 页码，从 1 开始 */
        private Integer page;
        /** 页大小；null 或 <=0 表示不分页（返回全量，兼容旧客户端） */
        private Integer size;
    }

    /** 列表分页结果。 */
    @Data
    @Builder
    public static class CampPage {
        private List<CampSummary> items;
        private long total;
        private int page;
        private int size;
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
