package com.codepath.judge.application;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.common.growth.GrowthAwarder;
import com.codepath.common.storage.ObjectStorage;
import org.springframework.beans.factory.ObjectProvider;
import com.codepath.judge.api.JudgeDtos;
import com.codepath.judge.domain.JudgeResult;
import com.codepath.judge.domain.Problem;
import com.codepath.judge.domain.Submission;
import com.codepath.judge.infrastructure.JudgeResultMapper;
import com.codepath.judge.infrastructure.ProblemMapper;
import com.codepath.judge.infrastructure.SubmissionMapper;
import com.codepath.judge.sandbox.JudgeLanguages;
import com.codepath.judge.sandbox.SandboxExecutor;
import com.codepath.judge.sandbox.SandboxJob;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HexFormat;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 判题编排：PENDING → QUEUED → RUNNING → COMPLETED | SYSTEM_ERROR。
 * 具体执行委托 {@link SandboxExecutor}（mock 或 docker 沙箱）。
 */
@Service
@RequiredArgsConstructor
public class JudgeService {

    private final ProblemMapper problemMapper;
    private final SubmissionMapper submissionMapper;
    private final JudgeResultMapper judgeResultMapper;
    private final JdbcTemplate jdbcTemplate;
    private final ObjectMapper objectMapper;
    private final SubmissionEventHub eventHub;
    private final SandboxExecutor sandboxExecutor;
    private final ObjectStorage objectStorage;
    private final ObjectProvider<GrowthAwarder> growthAwarder;
    private final Map<Long, String> codeStore = new ConcurrentHashMap<>();

    /** 批量删除单次上限：够用且能挡住误传的超大 id 列表 */
    private static final int BATCH_DELETE_LIMIT = 100;

    public List<JudgeDtos.ProblemSummary> listPublished(String difficulty) {
        LambdaQueryWrapper<Problem> q = new LambdaQueryWrapper<Problem>()
                .eq(Problem::getStatus, "PUBLISHED")
                .orderByAsc(Problem::getId);
        if (difficulty != null && !difficulty.isBlank()) {
            q.eq(Problem::getDifficulty, difficulty.trim().toUpperCase(Locale.ROOT));
        }
        return problemMapper.selectList(q).stream()
                .map(p -> JudgeDtos.ProblemSummary.builder()
                        .id(p.getId())
                        .slug(p.getSlug())
                        .title(p.getTitle())
                        .difficulty(p.getDifficulty())
                        .build())
                .toList();
    }

    /** 当前用户对各题的尝试汇总（已通过 / 做过）。未登录返回空列表。 */
    public List<JudgeDtos.ProblemAttempt> listAttempts(Long userId) {
        if (userId == null) {
            return List.of();
        }
        return jdbcTemplate.query(
                """
                SELECT p.id AS problem_id, p.slug,
                       COUNT(s.id) AS attempts,
                       MAX(CASE WHEN jr.verdict_summary = 'AC' THEN 1 ELSE 0 END) AS solved,
                       MAX(s.id) AS last_id
                FROM submission s
                JOIN problem p ON p.id = s.problem_id
                LEFT JOIN judge_result jr ON jr.submission_id = s.id
                WHERE s.user_id = ?
                GROUP BY p.id, p.slug
                ORDER BY p.id
                """,
                (rs, i) -> {
                    long lastId = rs.getLong("last_id");
                    boolean solved = rs.getInt("solved") > 0;
                    String verdict = solved ? "AC" : latestVerdict(lastId);
                    return JudgeDtos.ProblemAttempt.builder()
                            .problemId(rs.getLong("problem_id"))
                            .slug(rs.getString("slug"))
                            .attempts(rs.getInt("attempts"))
                            .solved(solved)
                            .verdictSummary(verdict)
                            .build();
                },
                userId);
    }

    private String latestVerdict(long submissionId) {
        if (submissionId <= 0) {
            return null;
        }
        try {
            return jdbcTemplate.query(
                    "SELECT verdict_summary FROM judge_result WHERE submission_id=?",
                    rs -> rs.next() ? rs.getString(1) : null,
                    submissionId);
        } catch (Exception ex) {
            return null;
        }
    }

    /** 按东八区日期在已发布题库中稳定轮换「今日一题」。 */
    public JudgeDtos.DailyProblem dailyProblem() {
        List<JudgeDtos.ProblemSummary> all = listPublished(null);
        if (all.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "暂无已发布题目");
        }
        java.time.LocalDate day = java.time.LocalDate.now(java.time.ZoneId.of("Asia/Shanghai"));
        int idx = Math.floorMod((int) day.toEpochDay(), all.size());
        JudgeDtos.ProblemSummary p = all.get(idx);
        return JudgeDtos.DailyProblem.builder()
                .date(day.toString())
                .id(p.getId())
                .slug(p.getSlug())
                .title(p.getTitle())
                .difficulty(p.getDifficulty())
                .build();
    }

    public JudgeDtos.ProblemView getProblem(String slug) {
        Problem p = problemMapper.selectOne(new LambdaQueryWrapper<Problem>()
                .eq(Problem::getSlug, slug)
                .eq(Problem::getStatus, "PUBLISHED"));
        if (p == null) {
            throw new BizException(ErrorCode.NOT_FOUND, "题目不存在");
        }
        List<JudgeDtos.SampleCase> samples = jdbcTemplate.query(
                "SELECT input_data, expected_output FROM test_case WHERE problem_id=? AND is_sample=TRUE ORDER BY sort_order",
                (rs, i) -> JudgeDtos.SampleCase.builder()
                        .input(rs.getString("input_data"))
                        .output(rs.getString("expected_output"))
                        .build(),
                p.getId());
        return JudgeDtos.ProblemView.builder()
                .id(p.getId())
                .slug(p.getSlug())
                .title(p.getTitle())
                .difficulty(p.getDifficulty())
                .descriptionMd(p.getDescriptionMd())
                .hintMd(p.getHintMd())
                .solutionMd(p.getSolutionMd())
                .timeLimitMs(p.getTimeLimitMs())
                .memoryLimitMb(p.getMemoryLimitMb())
                .samples(samples)
                .build();
    }

    public List<JudgeDtos.SubmissionSummary> listMine(Long userId, Long problemId, int limit) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        int lim = Math.min(Math.max(limit, 1), 100);
        if (problemId != null) {
            return jdbcTemplate.query(
                    """
                    SELECT s.id, s.problem_id, p.slug, p.title, s.language, s.status, s.created_at,
                           jr.verdict_summary
                    FROM submission s
                    JOIN problem p ON p.id = s.problem_id
                    LEFT JOIN judge_result jr ON jr.submission_id = s.id
                    WHERE s.user_id=? AND s.problem_id=?
                    ORDER BY s.id DESC
                    LIMIT ?
                    """,
                    (rs, i) -> JudgeDtos.SubmissionSummary.builder()
                            .submissionId(rs.getLong("id"))
                            .problemId(rs.getLong("problem_id"))
                            .problemSlug(rs.getString("slug"))
                            .problemTitle(rs.getString("title"))
                            .language(rs.getString("language"))
                            .status(rs.getString("status"))
                            .verdictSummary(rs.getString("verdict_summary"))
                            .createdAt(rs.getTimestamp("created_at").toLocalDateTime().toString())
                            .build(),
                    userId, problemId, lim);
        }
        return jdbcTemplate.query(
                """
                SELECT s.id, s.problem_id, p.slug, p.title, s.language, s.status, s.created_at,
                       jr.verdict_summary
                FROM submission s
                JOIN problem p ON p.id = s.problem_id
                LEFT JOIN judge_result jr ON jr.submission_id = s.id
                WHERE s.user_id=?
                ORDER BY s.id DESC
                LIMIT ?
                """,
                (rs, i) -> JudgeDtos.SubmissionSummary.builder()
                        .submissionId(rs.getLong("id"))
                        .problemId(rs.getLong("problem_id"))
                        .problemSlug(rs.getString("slug"))
                        .problemTitle(rs.getString("title"))
                        .language(rs.getString("language"))
                        .status(rs.getString("status"))
                        .verdictSummary(rs.getString("verdict_summary"))
                        .createdAt(rs.getTimestamp("created_at").toLocalDateTime().toString())
                        .build(),
                userId, lim);
    }

    /**
     * 删除本人一条提交记录。
     * <p>只删自己的、只删判题结束的；判题明细一起删，错题本里的「最后一次提交」指针摘空，
     * 否则错题卡会从已删除的 submission 读代码。
     * <p>注意：集训营任务完成度是按 AC 提交实时算的，删掉 AC 后对应任务会重新变为未完成。
     */
    @Transactional
    public void deleteSubmission(Long userId, Long submissionId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (submissionId == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "缺少提交 id");
        }
        Submission s = submissionMapper.selectById(submissionId);
        if (s == null || !userId.equals(s.getUserId())) {
            throw new BizException(ErrorCode.NOT_FOUND, "提交记录不存在");
        }
        String st = s.getStatus() == null ? "" : s.getStatus().toUpperCase(Locale.ROOT);
        if ("PENDING".equals(st) || "QUEUED".equals(st) || "RUNNING".equals(st)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "判题进行中，稍后再删");
        }
        jdbcTemplate.update(
                "UPDATE mistake SET last_submission_id = NULL, last_code_hash = NULL"
                        + " WHERE user_id = ? AND last_submission_id = ?",
                userId, submissionId);
        jdbcTemplate.update("DELETE FROM judge_result WHERE submission_id = ?", submissionId);
        submissionMapper.deleteById(submissionId);
    }

    /**
     * 批量删除本人提交记录。
     * <p>与单条删除同规则，但「跳过」而不是抛错：不是本人的、判题中的（PENDING/QUEUED/RUNNING）放进
     * skipped 回传，调用方按 deleted/skipped 给出结果提示。一条脏 id 不该让整批回滚。
     * <p>判题明细与错题本指针同样一起清理；AC 提交删掉后集训营任务完成度会重新变回未完成。
     */
    @Transactional
    public JudgeDtos.BatchDeleteResult deleteSubmissions(Long userId, List<Long> ids) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (ids == null || ids.isEmpty()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "未选择要删除的记录");
        }
        LinkedHashSet<Long> unique = new LinkedHashSet<>();
        for (Long id : ids) {
            if (id != null) unique.add(id);
        }
        if (unique.isEmpty()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "未选择要删除的记录");
        }
        if (unique.size() > BATCH_DELETE_LIMIT) {
            throw new BizException(ErrorCode.BAD_REQUEST, "一次最多删除 " + BATCH_DELETE_LIMIT + " 条");
        }

        Map<Long, Submission> owned = new HashMap<>();
        for (Submission s : submissionMapper.selectBatchIds(unique)) {
            if (userId.equals(s.getUserId())) owned.put(s.getId(), s);
        }

        List<Long> deletable = new ArrayList<>();
        List<Long> skipped = new ArrayList<>();
        for (Long id : unique) {
            Submission s = owned.get(id);
            if (s == null) {
                skipped.add(id);
                continue;
            }
            String st = s.getStatus() == null ? "" : s.getStatus().toUpperCase(Locale.ROOT);
            if ("PENDING".equals(st) || "QUEUED".equals(st) || "RUNNING".equals(st)) {
                skipped.add(id);
                continue;
            }
            deletable.add(id);
        }

        if (!deletable.isEmpty()) {
            String marks = String.join(",", Collections.nCopies(deletable.size(), "?"));
            List<Object> mistakeArgs = new ArrayList<>(deletable.size() + 1);
            mistakeArgs.add(userId);
            mistakeArgs.addAll(deletable);
            jdbcTemplate.update("UPDATE mistake SET last_submission_id = NULL, last_code_hash = NULL"
                    + " WHERE user_id = ? AND last_submission_id IN (" + marks + ")", mistakeArgs.toArray());
            jdbcTemplate.update("DELETE FROM judge_result WHERE submission_id IN (" + marks + ")",
                    deletable.toArray());
            submissionMapper.deleteBatchIds(deletable);
        }
        return JudgeDtos.BatchDeleteResult.builder()
                .deleted(deletable.size())
                .skipped(skipped)
                .build();
    }

    @Transactional
    public JudgeDtos.SubmitResponse submit(Long userId, JudgeDtos.SubmitRequest req) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        String lang = JudgeLanguages.normalize(req.getLanguage());
        if (!JudgeLanguages.isSupported(lang)) {
            throw new BizException(ErrorCode.BAD_REQUEST,
                    "不支持的语言，支持 " + String.join("/", JudgeLanguages.SUPPORTED));
        }
        Problem p = problemMapper.selectById(req.getProblemId());
        if (p == null || !"PUBLISHED".equals(p.getStatus())) {
            throw new BizException(ErrorCode.NOT_FOUND, "题目不存在");
        }
        LocalDateTime now = LocalDateTime.now();
        Submission s = new Submission();
        s.setUserId(userId);
        s.setProblemId(req.getProblemId());
        s.setLanguage(lang);
        s.setCodeHash(sha256(req.getCode()));
        s.setSourceCode(req.getCode());
        s.setStatus("PENDING");
        s.setCreatedAt(now);
        s.setUpdatedAt(now);
        // 先插入拿 id，再写对象存储键
        s.setCodeObjectKey("db://" + s.getCodeHash());
        submissionMapper.insert(s);
        if (objectStorage.enabled()) {
            try {
                String key = "submissions/" + s.getUserId() + "/" + s.getId() + "/" + s.getCodeHash() + ".txt";
                objectStorage.put(key, req.getCode().getBytes(StandardCharsets.UTF_8), "text/plain; charset=utf-8");
                s.setCodeObjectKey(objectStorage.toUri(key));
                submissionMapper.updateById(s);
            } catch (Exception ex) {
                // 快照失败不阻断提交，DB source_code 兜底
            }
        }
        codeStore.put(s.getId(), req.getCode());
        return JudgeDtos.SubmitResponse.builder()
                .submissionId(s.getId())
                .status(s.getStatus())
                .build();
    }

    /** 由派发器调用；勿在 Controller 直接开线程 */
    public void processSubmission(Long submissionId) {
        Submission s = submissionMapper.selectById(submissionId);
        if (s == null) {
            return;
        }
        try {
            updateStatus(s, "QUEUED");
            updateStatus(s, "RUNNING");
            Problem problem = problemMapper.selectById(s.getProblemId());
            List<Map<String, Object>> cases = jdbcTemplate.queryForList(
                    "SELECT sort_order, input_data, expected_output, is_sample FROM test_case WHERE problem_id=? ORDER BY sort_order",
                    s.getProblemId());
            String code = resolveSourceCode(s);
            List<SandboxJob.SandboxCase> sandboxCases = new ArrayList<>();
            for (int i = 0; i < cases.size(); i++) {
                Map<String, Object> c = cases.get(i);
                sandboxCases.add(SandboxJob.SandboxCase.builder()
                        .index(i + 1)
                        .input(String.valueOf(c.get("input_data")))
                        .expectedOutput(String.valueOf(c.get("expected_output")))
                        .sample(Boolean.TRUE.equals(c.get("is_sample")) || Boolean.TRUE.equals(toBool(c.get("is_sample"))))
                        .build());
            }
            int timeLimit = problem != null && problem.getTimeLimitMs() != null ? problem.getTimeLimitMs() : 2000;
            int memLimit = problem != null && problem.getMemoryLimitMb() != null ? problem.getMemoryLimitMb() : 256;
            List<JudgeDtos.CaseResult> results = sandboxExecutor.runAll(SandboxJob.builder()
                    .language(s.getLanguage())
                    .code(code)
                    .timeLimitMs(timeLimit)
                    .memoryLimitMb(memLimit)
                    .cases(sandboxCases)
                    .build());

            int passed = 0;
            int maxTime = 0;
            int maxMem = 0;
            for (JudgeDtos.CaseResult r : results) {
                if ("AC".equals(r.getVerdict())) {
                    passed++;
                }
                if (r.getTimeMs() != null) {
                    maxTime = Math.max(maxTime, r.getTimeMs());
                }
                if (r.getMemoryKb() != null) {
                    maxMem = Math.max(maxMem, r.getMemoryKb());
                }
            }
            String summary = summarize(results, passed);
            JudgeResult jr = new JudgeResult();
            jr.setSubmissionId(submissionId);
            jr.setVerdictSummary(summary);
            jr.setPassedCount(passed);
            jr.setTotalCount(Math.max(results.size(), cases.size()));
            jr.setMaxTimeMs(maxTime);
            jr.setMaxMemoryKb(maxMem);
            jr.setCaseResultsJson(objectMapper.writeValueAsString(results));
            jr.setFinishedAt(LocalDateTime.now());
            judgeResultMapper.insert(jr);
            updateStatus(s, "COMPLETED");
            if ("AC".equals(summary)) {
                GrowthAwarder awarder = growthAwarder.getIfAvailable();
                if (awarder != null) {
                    awarder.award(s.getUserId(), "JUDGE_AC", "SUBMISSION", String.valueOf(submissionId));
                }
            }
            if (!"AC".equals(summary)) {
                Integer exists = jdbcTemplate.queryForObject(
                        "SELECT COUNT(*) FROM mistake WHERE user_id=? AND problem_id=?",
                        Integer.class, s.getUserId(), s.getProblemId());
                if (exists != null && exists > 0) {
                    jdbcTemplate.update(
                            "UPDATE mistake SET last_submission_id=?, last_code_hash=?, updated_at=CURRENT_TIMESTAMP WHERE user_id=? AND problem_id=?",
                            submissionId, s.getCodeHash(), s.getUserId(), s.getProblemId());
                } else {
                    jdbcTemplate.update(
                            "INSERT INTO mistake(user_id, problem_id, last_submission_id, last_code_hash, created_at, updated_at) VALUES (?,?,?,?,CURRENT_TIMESTAMP,CURRENT_TIMESTAMP)",
                            s.getUserId(), s.getProblemId(), submissionId, s.getCodeHash());
                }
            }
        } catch (Exception ex) {
            JudgeResult jr = new JudgeResult();
            jr.setSubmissionId(submissionId);
            jr.setVerdictSummary("SYSTEM_ERROR");
            jr.setPassedCount(0);
            jr.setTotalCount(0);
            jr.setSystemError("判题执行失败（系统错误，非用户代码错误）: " + ex.getMessage());
            jr.setFinishedAt(LocalDateTime.now());
            try {
                jr.setCaseResultsJson("[]");
                judgeResultMapper.insert(jr);
            } catch (Exception ignored) {
                // ignore secondary
            }
            updateStatus(s, "SYSTEM_ERROR");
        }
    }

    public JudgeDtos.SubmissionStatus status(Long userId, Long submissionId) {
        Submission s = submissionMapper.selectById(submissionId);
        if (s == null) {
            throw new BizException(ErrorCode.NOT_FOUND, "提交不存在");
        }
        if (userId != null && !userId.equals(s.getUserId())) {
            throw new BizException(ErrorCode.FORBIDDEN, "无权查看他人提交");
        }
        JudgeResult jr = judgeResultMapper.selectOne(new LambdaQueryWrapper<JudgeResult>()
                .eq(JudgeResult::getSubmissionId, submissionId));
        List<JudgeDtos.CaseResult> cases = List.of();
        if (jr != null && jr.getCaseResultsJson() != null) {
            try {
                cases = objectMapper.readValue(jr.getCaseResultsJson(),
                        objectMapper.getTypeFactory().constructCollectionType(List.class, JudgeDtos.CaseResult.class));
            } catch (JsonProcessingException e) {
                cases = List.of();
            }
        }
        return JudgeDtos.SubmissionStatus.builder()
                .submissionId(submissionId)
                .status(s.getStatus())
                .verdictSummary(jr == null ? null : jr.getVerdictSummary())
                .passedCount(jr == null ? null : jr.getPassedCount())
                .totalCount(jr == null ? null : jr.getTotalCount())
                .maxTimeMs(jr == null ? null : jr.getMaxTimeMs())
                .maxMemoryKb(jr == null ? null : jr.getMaxMemoryKb())
                .systemError(jr == null ? null : jr.getSystemError())
                .cases(cases)
                .build();
    }

    public String sandboxName() {
        return sandboxExecutor.name();
    }

    /** 练习沙箱：同步跑一段代码，返回 stdout（expectedOutput=null 表示不比对答案）。 */
    public JudgeDtos.PracticeRunResponse practiceRun(JudgeDtos.PracticeRunRequest req) {
        String language = JudgeLanguages.normalize(req.getLanguage());
        if (!JudgeLanguages.isSupported(language)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "不支持的语言: " + language);
        }
        String code = req.getCode() == null ? "" : req.getCode();
        if (code.isBlank()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "代码不能为空");
        }
        if (code.length() > 200_000) {
            throw new BizException(ErrorCode.BAD_REQUEST, "代码过长");
        }
        String stdin = req.getStdin() == null ? "" : req.getStdin();
        if (stdin.length() > 100_000) {
            throw new BizException(ErrorCode.BAD_REQUEST, "标准输入过长");
        }
        try {
            List<JudgeDtos.CaseResult> results = sandboxExecutor.runAll(SandboxJob.builder()
                    .language(language)
                    .code(code)
                    .timeLimitMs(3000)
                    .memoryLimitMb(256)
                    .cases(List.of(SandboxJob.SandboxCase.builder()
                            .index(1)
                            .input(stdin)
                            .expectedOutput(null)
                            .sample(true)
                            .build()))
                    .build());
            JudgeDtos.CaseResult r = results.isEmpty() ? null : results.get(0);
            if (r == null) {
                return JudgeDtos.PracticeRunResponse.builder()
                        .verdict("SYSTEM_ERROR")
                        .stdout("")
                        .message("沙箱无返回结果")
                        .timeMs(0)
                        .sandbox(sandboxExecutor.name())
                        .build();
            }
            String verdict = r.getVerdict();
            if ("AC".equals(verdict)) {
                verdict = "OK";
            }
            return JudgeDtos.PracticeRunResponse.builder()
                    .verdict(verdict)
                    .stdout(r.getStdout() == null ? "" : r.getStdout())
                    .message(r.getMessage())
                    .timeMs(r.getTimeMs())
                    .sandbox(sandboxExecutor.name())
                    .build();
        } catch (Exception ex) {
            return JudgeDtos.PracticeRunResponse.builder()
                    .verdict("SYSTEM_ERROR")
                    .stdout("")
                    .message(ex.getMessage() == null ? "沙箱执行失败" : ex.getMessage())
                    .timeMs(0)
                    .sandbox(sandboxExecutor.name())
                    .build();
        }
    }

    private void updateStatus(Submission s, String status) {
        s.setStatus(status);
        s.setUpdatedAt(LocalDateTime.now());
        submissionMapper.updateById(s);
        eventHub.publish(s.getId(), status(s.getUserId(), s.getId()));
    }

    private static String summarize(List<JudgeDtos.CaseResult> results, int passed) {
        if (results.isEmpty()) {
            return "SYSTEM_ERROR";
        }
        for (JudgeDtos.CaseResult r : results) {
            if ("CE".equals(r.getVerdict())) {
                return "CE";
            }
        }
        for (String v : List.of("SYSTEM_ERROR", "TLE", "RE", "WA")) {
            for (JudgeDtos.CaseResult r : results) {
                if (v.equals(r.getVerdict())) {
                    return v;
                }
            }
        }
        return passed == results.size() ? "AC" : "WA";
    }

    private static Boolean toBool(Object v) {
        if (v instanceof Boolean b) {
            return b;
        }
        if (v instanceof Number n) {
            return n.intValue() != 0;
        }
        return false;
    }

    private String resolveSourceCode(Submission s) {
        String cached = codeStore.get(s.getId());
        if (cached != null && !cached.isEmpty()) {
            return cached;
        }
        if (s.getSourceCode() != null && !s.getSourceCode().isEmpty()) {
            return s.getSourceCode();
        }
        String objectKey = objectStorage.fromUri(s.getCodeObjectKey());
        if (objectStorage.enabled() && objectKey != null) {
            try {
                return new String(objectStorage.get(objectKey), StandardCharsets.UTF_8);
            } catch (Exception ignored) {
                // fall through
            }
        }
        return "";
    }

    private static String sha256(String code) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            return HexFormat.of().formatHex(md.digest(code.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }
}
