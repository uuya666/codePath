package com.codepath.admin.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AdminContentService {

    private final JdbcTemplate jdbcTemplate;
    private final AuditService auditService;

    public List<Map<String, Object>> listCategories() {
        return jdbcTemplate.queryForList(
                "SELECT id, code, name, sort_order, visible, description FROM course_category ORDER BY sort_order");
    }

    @Transactional
    public void setCategoryVisible(Long actorId, Long categoryId, boolean visible) {
        int n = jdbcTemplate.update("UPDATE course_category SET visible=? WHERE id=?", visible, categoryId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "内容域不存在");
        }
        auditService.record(actorId, visible ? "SHOW_CATEGORY" : "HIDE_CATEGORY", "CourseCategory", categoryId, null);
    }

    public List<LessonAdminView> listLessons(String status) {
        String sql = """
                SELECT l.id, l.course_id, c.title AS course_title, l.slug, l.title, l.status,
                       l.source_url, l.license_info, l.content_version, l.reviewer, l.reviewed_at, l.verified_at
                FROM lesson l
                JOIN course c ON c.id = l.course_id
                """;
        if (status != null && !status.isBlank()) {
            return jdbcTemplate.query(sql + " WHERE l.status=? ORDER BY l.id DESC",
                    (rs, i) -> mapLesson(rs), status);
        }
        return jdbcTemplate.query(sql + " ORDER BY l.id DESC", (rs, i) -> mapLesson(rs));
    }

    /**
     * 内容运营：DRAFT → PENDING_REVIEW（须具备来源/授权/版本）
     */
    @Transactional
    public void submitLessonForReview(Long actorId, Long lessonId) {
        Map<String, Object> row = requireLessonRow(lessonId);
        String status = String.valueOf(row.get("status"));
        if (!"DRAFT".equals(status) && !"REJECTED".equals(status)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "仅草稿或已驳回章节可提交审核");
        }
        assertPublishMeta(row, "pending");
        int n = jdbcTemplate.update("UPDATE lesson SET status='PENDING_REVIEW' WHERE id=?", lessonId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "章节不存在");
        }
        auditService.record(actorId, "SUBMIT_LESSON_REVIEW", "Lesson", lessonId, String.valueOf(row.get("title")));
    }

    /**
     * 管理员：PENDING_REVIEW → PUBLISHED（亦可兼容旧流程从 DRAFT 直接发布）
     */
    @Transactional
    public void publishLesson(Long actorId, Long lessonId, String reviewer) {
        Map<String, Object> row = requireLessonRow(lessonId);
        String status = String.valueOf(row.get("status"));
        if (!"PENDING_REVIEW".equals(status) && !"DRAFT".equals(status) && !"REJECTED".equals(status)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "当前状态不可发布: " + status);
        }
        if (reviewer == null || reviewer.isBlank()) {
            throw new BizException(ErrorCode.CONTENT_UNPUBLISHABLE);
        }
        assertPublishMeta(row, reviewer);
        LocalDateTime now = LocalDateTime.now();
        jdbcTemplate.update(
                "UPDATE lesson SET status='PUBLISHED', reviewer=?, reviewed_at=?, verified_at=COALESCE(verified_at, ?) WHERE id=?",
                reviewer, now, now, lessonId);
        jdbcTemplate.update(
                """
                UPDATE course SET status='PUBLISHED', updated_at=?
                WHERE id=(SELECT course_id FROM lesson WHERE id=?) AND status<>'PUBLISHED'
                """,
                now, lessonId);
        auditService.record(actorId, "PUBLISH_LESSON", "Lesson", lessonId,
                "reviewer=" + reviewer + ",title=" + row.get("title"));
    }

    @Transactional
    public void rejectLesson(Long actorId, Long lessonId, String reason) {
        Map<String, Object> row = requireLessonRow(lessonId);
        if (!"PENDING_REVIEW".equals(String.valueOf(row.get("status")))) {
            throw new BizException(ErrorCode.BAD_REQUEST, "仅待审核章节可驳回");
        }
        jdbcTemplate.update("UPDATE lesson SET status='REJECTED' WHERE id=?", lessonId);
        auditService.record(actorId, "REJECT_LESSON", "Lesson", lessonId,
                reason == null || reason.isBlank() ? "驳回" : reason);
    }

    @Transactional
    public void unpublishLesson(Long actorId, Long lessonId) {
        int n = jdbcTemplate.update("UPDATE lesson SET status='DRAFT' WHERE id=?", lessonId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "章节不存在");
        }
        auditService.record(actorId, "UNPUBLISH_LESSON", "Lesson", lessonId, null);
    }

    private Map<String, Object> requireLessonRow(Long lessonId) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList("SELECT * FROM lesson WHERE id=?", lessonId);
        if (rows.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "章节不存在");
        }
        return rows.get(0);
    }

    private void assertPublishMeta(Map<String, Object> row, String reviewerPlaceholder) {
        if (isBlank(row.get("source_url")) || isBlank(row.get("license_info")) || isBlank(row.get("content_version"))) {
            throw new BizException(ErrorCode.CONTENT_UNPUBLISHABLE);
        }
    }

    public List<Map<String, Object>> listProblems(String status) {
        String base = """
                SELECT id, slug, title, difficulty, status, source_url, license_info, content_version, reviewer, reviewed_at
                FROM problem
                """;
        List<Map<String, Object>> rows;
        if (status != null && !status.isBlank()) {
            rows = jdbcTemplate.queryForList(base + " WHERE status=? ORDER BY id DESC", status);
        } else {
            rows = jdbcTemplate.queryForList(base + " ORDER BY id DESC");
        }
        for (Map<String, Object> row : rows) {
            boolean publishable = !isBlank(row.get("source_url"))
                    && !isBlank(row.get("license_info"))
                    && !isBlank(row.get("content_version"));
            row.put("publishable", publishable);
            row.put("sourceUrl", row.get("source_url"));
            row.put("licenseInfo", row.get("license_info"));
            row.put("contentVersion", row.get("content_version"));
            row.put("reviewedAt", row.get("reviewed_at"));
        }
        return rows;
    }

    @Transactional
    public void submitProblemForReview(Long actorId, Long problemId) {
        Map<String, Object> row = requireProblemRow(problemId);
        String status = String.valueOf(row.get("status"));
        if (!"DRAFT".equals(status) && !"REJECTED".equals(status)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "仅草稿或已驳回题目可提交审核");
        }
        if (isBlank(row.get("source_url")) || isBlank(row.get("license_info")) || isBlank(row.get("content_version"))) {
            throw new BizException(ErrorCode.CONTENT_UNPUBLISHABLE);
        }
        jdbcTemplate.update("UPDATE problem SET status='PENDING_REVIEW' WHERE id=?", problemId);
        auditService.record(actorId, "SUBMIT_PROBLEM_REVIEW", "Problem", problemId, String.valueOf(row.get("slug")));
    }

    @Transactional
    public void publishProblem(Long actorId, Long problemId, String reviewer) {
        Map<String, Object> row = requireProblemRow(problemId);
        String status = String.valueOf(row.get("status"));
        if (!"PENDING_REVIEW".equals(status) && !"DRAFT".equals(status) && !"REJECTED".equals(status)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "当前状态不可发布: " + status);
        }
        if (isBlank(row.get("source_url")) || isBlank(row.get("license_info"))
                || isBlank(row.get("content_version")) || reviewer == null || reviewer.isBlank()) {
            throw new BizException(ErrorCode.CONTENT_UNPUBLISHABLE);
        }
        jdbcTemplate.update(
                "UPDATE problem SET status='PUBLISHED', reviewer=?, reviewed_at=? WHERE id=?",
                reviewer, LocalDateTime.now(), problemId);
        auditService.record(actorId, "PUBLISH_PROBLEM", "Problem", problemId, "slug=" + row.get("slug"));
    }

    @Transactional
    public void rejectProblem(Long actorId, Long problemId, String reason) {
        Map<String, Object> row = requireProblemRow(problemId);
        if (!"PENDING_REVIEW".equals(String.valueOf(row.get("status")))) {
            throw new BizException(ErrorCode.BAD_REQUEST, "仅待审核题目可驳回");
        }
        jdbcTemplate.update("UPDATE problem SET status='REJECTED' WHERE id=?", problemId);
        auditService.record(actorId, "REJECT_PROBLEM", "Problem", problemId,
                reason == null || reason.isBlank() ? "驳回" : reason);
    }

    private Map<String, Object> requireProblemRow(Long problemId) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList("SELECT * FROM problem WHERE id=?", problemId);
        if (rows.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "题目不存在");
        }
        return rows.get(0);
    }

    public List<Map<String, Object>> listUsers() {
        return jdbcTemplate.queryForList(
                "SELECT id, username, display_name, role, target_role, prepare_weeks, learning_path_id, created_at FROM cp_user ORDER BY id");
    }

    @Transactional
    public Long createDraftLesson(Long actorId, CreateDraftRequest req) {
        Long courseId = req.getCourseId();
        Long count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM course WHERE id=?", Long.class, courseId);
        if (count == null || count == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "课程不存在");
        }
        Long chapterId = jdbcTemplate.query(
                "SELECT id FROM chapter WHERE course_id=? ORDER BY sort_order LIMIT 1",
                rs -> rs.next() ? rs.getLong(1) : null,
                courseId);
        if (chapterId == null) {
            jdbcTemplate.update("INSERT INTO chapter(course_id, title, sort_order) VALUES (?,?,1)", courseId, "未命名章节");
            chapterId = jdbcTemplate.queryForObject("SELECT MAX(id) FROM chapter WHERE course_id=?", Long.class, courseId);
        }
        Integer sort = jdbcTemplate.queryForObject(
                "SELECT COALESCE(MAX(sort_order),0)+1 FROM lesson WHERE chapter_id=?", Integer.class, chapterId);
        jdbcTemplate.update(
                """
                INSERT INTO lesson(chapter_id, course_id, slug, title, sort_order, source_url, license_info,
                  content_version, reviewer, reviewed_at, verified_at, status)
                VALUES (?,?,?,?,?,?,?,?,NULL,NULL,NULL,'DRAFT')
                """,
                chapterId, courseId, req.getSlug(), req.getTitle(), sort,
                req.getSourceUrl(), req.getLicenseInfo(),
                req.getContentVersion() == null ? "0.1.0" : req.getContentVersion());
        Long lessonId = jdbcTemplate.queryForObject("SELECT MAX(id) FROM lesson WHERE course_id=?", Long.class, courseId);
        if (req.getBodyMd() != null && !req.getBodyMd().isBlank()) {
            jdbcTemplate.update(
                    "INSERT INTO content_block(lesson_id, block_type, sort_order, body_md) VALUES (?,?,1,?)",
                    lessonId, "PARAGRAPH", req.getBodyMd());
        }
        auditService.record(actorId, "CREATE_DRAFT_LESSON", "Lesson", lessonId, req.getSlug());
        return lessonId;
    }

    public Map<String, Object> getLessonDetail(Long lessonId) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList("SELECT * FROM lesson WHERE id=?", lessonId);
        if (rows.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "章节不存在");
        }
        List<Map<String, Object>> blocks = jdbcTemplate.queryForList(
                "SELECT id, block_type, sort_order, language, title, body_md, external_url FROM content_block WHERE lesson_id=? ORDER BY sort_order",
                lessonId);
        java.util.HashMap<String, Object> result = new java.util.HashMap<>();
        result.put("lesson", rows.get(0));
        result.put("blocks", blocks);
        return result;
    }

    @Transactional
    public void updateLessonBody(Long actorId, Long lessonId, UpdateLessonRequest req) {
        Long count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM lesson WHERE id=?", Long.class, lessonId);
        if (count == null || count == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "章节不存在");
        }
        jdbcTemplate.update(
                """
                UPDATE lesson SET title=COALESCE(?, title),
                  source_url=COALESCE(?, source_url),
                  license_info=COALESCE(?, license_info),
                  content_version=COALESCE(?, content_version)
                WHERE id=?
                """,
                req.getTitle(), req.getSourceUrl(), req.getLicenseInfo(), req.getContentVersion(), lessonId);
        if (req.getBlocks() != null) {
            replaceBlocks(lessonId, req.getBlocks());
        } else if (req.getBodyMd() != null) {
            // 兼容旧客户端：只改首段 PARAGRAPH
            Long blockId = jdbcTemplate.query(
                    "SELECT MIN(id) FROM content_block WHERE lesson_id=? AND block_type='PARAGRAPH'",
                    rs -> rs.next() ? (rs.getObject(1) == null ? null : rs.getLong(1)) : null,
                    lessonId);
            if (blockId != null) {
                jdbcTemplate.update("UPDATE content_block SET body_md=? WHERE id=?", req.getBodyMd(), blockId);
            } else {
                jdbcTemplate.update(
                        "INSERT INTO content_block(lesson_id, block_type, sort_order, body_md) VALUES (?,?,1,?)",
                        lessonId, "PARAGRAPH", req.getBodyMd());
            }
        }
        auditService.record(actorId, "UPDATE_LESSON", "Lesson", lessonId, req.getTitle());
    }

    private void replaceBlocks(Long lessonId, List<BlockInput> blocks) {
        jdbcTemplate.update("DELETE FROM content_block WHERE lesson_id=?", lessonId);
        int order = 1;
        for (BlockInput b : blocks) {
            if (b == null || b.getBlockType() == null || b.getBlockType().isBlank()) {
                continue;
            }
            String type = b.getBlockType().trim().toUpperCase();
            if (!List.of("PARAGRAPH", "CODE", "TIP", "TABLE", "LINK").contains(type)) {
                throw new BizException(ErrorCode.BAD_REQUEST, "不支持的内容块类型: " + type);
            }
            if ("LINK".equals(type) && isBlank(b.getExternalUrl())) {
                throw new BizException(ErrorCode.BAD_REQUEST, "LINK 块必须提供 externalUrl");
            }
            jdbcTemplate.update(
                    """
                    INSERT INTO content_block(lesson_id, block_type, sort_order, language, title, body_md, external_url)
                    VALUES (?,?,?,?,?,?,?)
                    """,
                    lessonId, type, order++,
                    blankToNull(b.getLanguage()),
                    blankToNull(b.getTitle()),
                    b.getBodyMd(),
                    blankToNull(b.getExternalUrl()));
        }
    }

    private static String blankToNull(String s) {
        return s == null || s.isBlank() ? null : s;
    }

    @Transactional
    public Long createProblem(Long actorId, UpsertProblemRequest req) {
        jdbcTemplate.update(
                """
                INSERT INTO problem(slug, title, difficulty, description_md, time_limit_ms, memory_limit_mb,
                  source_url, license_info, content_version, status)
                VALUES (?,?,?,?,?,?,?,?,?,'DRAFT')
                """,
                req.getSlug(), req.getTitle(), req.getDifficulty(), req.getDescriptionMd(),
                req.getTimeLimitMs() == null ? 2000 : req.getTimeLimitMs(),
                req.getMemoryLimitMb() == null ? 256 : req.getMemoryLimitMb(),
                req.getSourceUrl(), req.getLicenseInfo(),
                req.getContentVersion() == null ? "0.1.0" : req.getContentVersion());
        Long problemId = jdbcTemplate.queryForObject("SELECT MAX(id) FROM problem WHERE slug=?", Long.class, req.getSlug());
        replaceTestCases(problemId, req.getTestCases());
        auditService.record(actorId, "CREATE_PROBLEM", "Problem", problemId, req.getSlug());
        return problemId;
    }

    @Transactional
    public void updateProblem(Long actorId, Long problemId, UpsertProblemRequest req) {
        int n = jdbcTemplate.update(
                """
                UPDATE problem SET title=COALESCE(?, title), difficulty=COALESCE(?, difficulty),
                  description_md=COALESCE(?, description_md),
                  time_limit_ms=COALESCE(?, time_limit_ms), memory_limit_mb=COALESCE(?, memory_limit_mb),
                  source_url=COALESCE(?, source_url), license_info=COALESCE(?, license_info),
                  content_version=COALESCE(?, content_version)
                WHERE id=?
                """,
                req.getTitle(), req.getDifficulty(), req.getDescriptionMd(),
                req.getTimeLimitMs(), req.getMemoryLimitMb(),
                req.getSourceUrl(), req.getLicenseInfo(), req.getContentVersion(), problemId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "题目不存在");
        }
        if (req.getTestCases() != null) {
            replaceTestCases(problemId, req.getTestCases());
        }
        auditService.record(actorId, "UPDATE_PROBLEM", "Problem", problemId, null);
    }

    public List<Map<String, Object>> listTestCases(Long problemId) {
        return jdbcTemplate.queryForList(
                "SELECT id, sort_order, input_data, expected_output, is_sample, score_weight, version FROM test_case WHERE problem_id=? ORDER BY sort_order",
                problemId);
    }

    private void replaceTestCases(Long problemId, List<TestCaseInput> cases) {
        if (cases == null) {
            return;
        }
        jdbcTemplate.update("DELETE FROM test_case WHERE problem_id=?", problemId);
        int i = 1;
        for (TestCaseInput c : cases) {
            jdbcTemplate.update(
                    """
                    INSERT INTO test_case(problem_id, sort_order, input_data, expected_output, is_sample, score_weight, version)
                    VALUES (?,?,?,?,?,?,?)
                    """,
                    problemId, i++, c.getInputData(), c.getExpectedOutput(),
                    Boolean.TRUE.equals(c.getSample()), c.getScoreWeight() == null ? 1 : c.getScoreWeight(),
                    c.getVersion() == null ? "0.1.0" : c.getVersion());
        }
    }

    private static LessonAdminView mapLesson(java.sql.ResultSet rs) throws java.sql.SQLException {
        return LessonAdminView.builder()
                .id(rs.getLong("id"))
                .courseId(rs.getLong("course_id"))
                .courseTitle(rs.getString("course_title"))
                .slug(rs.getString("slug"))
                .title(rs.getString("title"))
                .status(rs.getString("status"))
                .sourceUrl(rs.getString("source_url"))
                .licenseInfo(rs.getString("license_info"))
                .contentVersion(rs.getString("content_version"))
                .reviewer(rs.getString("reviewer"))
                .reviewedAt(rs.getTimestamp("reviewed_at") == null ? null : rs.getTimestamp("reviewed_at").toLocalDateTime())
                .verifiedAt(rs.getTimestamp("verified_at") == null ? null : rs.getTimestamp("verified_at").toLocalDateTime())
                .publishable(!isBlank(rs.getString("source_url"))
                        && !isBlank(rs.getString("license_info"))
                        && !isBlank(rs.getString("content_version")))
                .build();
    }

    private static boolean isBlank(Object v) {
        return v == null || String.valueOf(v).isBlank();
    }

    private static String nullToEmpty(String s) {
        return s == null ? "" : s;
    }

    @Data
    @Builder
    public static class LessonAdminView {
        private Long id;
        private Long courseId;
        private String courseTitle;
        private String slug;
        private String title;
        private String status;
        private String sourceUrl;
        private String licenseInfo;
        private String contentVersion;
        private String reviewer;
        private LocalDateTime reviewedAt;
        private LocalDateTime verifiedAt;
        private boolean publishable;
    }

    @Data
    public static class CreateDraftRequest {
        private Long courseId;
        private String slug;
        private String title;
        private String sourceUrl;
        private String licenseInfo;
        private String contentVersion;
        private String bodyMd;
    }

    @Data
    public static class UpdateLessonRequest {
        private String title;
        private String sourceUrl;
        private String licenseInfo;
        private String contentVersion;
        /** @deprecated 仅兼容旧前端；优先使用 blocks */
        private String bodyMd;
        private List<BlockInput> blocks;
    }

    @Data
    public static class BlockInput {
        private String blockType;
        private String language;
        private String title;
        private String bodyMd;
        private String externalUrl;
    }

    @Data
    public static class UpsertProblemRequest {
        private String slug;
        private String title;
        private String difficulty;
        private String descriptionMd;
        private Integer timeLimitMs;
        private Integer memoryLimitMb;
        private String sourceUrl;
        private String licenseInfo;
        private String contentVersion;
        private List<TestCaseInput> testCases;
    }

    @Data
    public static class TestCaseInput {
        private String inputData;
        private String expectedOutput;
        private Boolean sample;
        private Integer scoreWeight;
        private String version;
    }
}
