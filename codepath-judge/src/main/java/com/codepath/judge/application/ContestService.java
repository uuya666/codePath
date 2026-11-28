package com.codepath.judge.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 比赛：报名、赛时校验、得分榜（题目分求和 + 首次 AC 罚时分钟）。
 */
@Service
@RequiredArgsConstructor
public class ContestService {

    /** ICPC 风格：每题首次 AC 的赛内分钟 + 此前每次非 AC 再 +20 分钟 */
    private static final int WRONG_PENALTY_MINUTES = 20;

    private final JdbcTemplate jdbcTemplate;
    private final ContestEventHub eventHub;

    public List<ContestSummary> listVisible() {
        return jdbcTemplate.query(
                """
                SELECT id, slug, title, status, start_at, end_at,
                  (SELECT COUNT(*) FROM contest_problem cp WHERE cp.contest_id = c.id) AS problem_count,
                  (SELECT COUNT(*) FROM contest_registration r WHERE r.contest_id = c.id) AS reg_count
                FROM contest c
                WHERE status IN ('PUBLISHED','RUNNING','ENDED')
                ORDER BY start_at DESC
                """,
                (rs, i) -> ContestSummary.builder()
                        .id(rs.getLong("id"))
                        .slug(rs.getString("slug"))
                        .title(rs.getString("title"))
                        .status(effectiveStatus(rs.getString("status"),
                                rs.getTimestamp("start_at").toLocalDateTime(),
                                rs.getTimestamp("end_at").toLocalDateTime()))
                        .startAt(rs.getTimestamp("start_at").toLocalDateTime())
                        .endAt(rs.getTimestamp("end_at").toLocalDateTime())
                        .problemCount(rs.getInt("problem_count"))
                        .registrationCount(rs.getInt("reg_count"))
                        .build());
    }

    public ContestDetail getBySlug(String slug, Long userId) {
        Map<String, Object> row = loadBySlug(slug);
        long id = ((Number) row.get("id")).longValue();
        LocalDateTime start = ((Timestamp) row.get("start_at")).toLocalDateTime();
        LocalDateTime end = ((Timestamp) row.get("end_at")).toLocalDateTime();
        String status = effectiveStatus(String.valueOf(row.get("status")), start, end);
        boolean registered = false;
        if (userId != null) {
            Integer n = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM contest_registration WHERE contest_id=? AND user_id=?",
                    Integer.class, id, userId);
            registered = n != null && n > 0;
        }
        List<ContestProblem> problems = jdbcTemplate.query(
                """
                SELECT p.id, p.slug, p.title, p.difficulty, cp.sort_order, cp.score
                FROM contest_problem cp
                JOIN problem p ON p.id = cp.problem_id AND p.status='PUBLISHED'
                WHERE cp.contest_id=?
                ORDER BY cp.sort_order, p.id
                """,
                (rs, i) -> ContestProblem.builder()
                        .problemId(rs.getLong("id"))
                        .slug(rs.getString("slug"))
                        .title(rs.getString("title"))
                        .difficulty(rs.getString("difficulty"))
                        .sortOrder(rs.getInt("sort_order"))
                        .score(rs.getInt("score"))
                        .build(),
                id);
        int freezeMin = freezeMinutesOf(row);
        LocalDateTime freezeAt = freezeMin > 0 ? end.minusMinutes(freezeMin) : null;
        boolean frozen = isFrozenNow(start, end, freezeMin);
        return ContestDetail.builder()
                .id(id)
                .slug(String.valueOf(row.get("slug")))
                .title(String.valueOf(row.get("title")))
                .descriptionMd(row.get("description_md") == null ? "" : String.valueOf(row.get("description_md")))
                .status(status)
                .startAt(start)
                .endAt(end)
                .registered(registered)
                .wrongPenaltyMinutes(WRONG_PENALTY_MINUTES)
                .scoringHint("罚时 = 首次 AC 距开赛分钟数 + 此前每次非 AC × " + WRONG_PENALTY_MINUTES)
                .freezeMinutesBeforeEnd(freezeMin)
                .freezeAt(freezeAt)
                .frozen(frozen)
                .problems(problems)
                .build();
    }

    @Transactional
    public void register(Long userId, String slug) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        Map<String, Object> row = loadBySlug(slug);
        long id = ((Number) row.get("id")).longValue();
        LocalDateTime end = ((Timestamp) row.get("end_at")).toLocalDateTime();
        if (LocalDateTime.now().isAfter(end)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "比赛已结束，无法报名");
        }
        if ("DRAFT".equals(String.valueOf(row.get("status")))) {
            throw new BizException(ErrorCode.BAD_REQUEST, "比赛未发布");
        }
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM contest_registration WHERE contest_id=? AND user_id=?",
                Integer.class, id, userId);
        if (exists != null && exists > 0) {
            return;
        }
        jdbcTemplate.update(
                "INSERT INTO contest_registration(contest_id, user_id, registered_at) VALUES (?,?,?)",
                id, userId, Timestamp.valueOf(LocalDateTime.now()));
    }

    public long assertCanSubmit(Long userId, Long contestId, Long problemId) {
        if (userId == null || contestId == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "比赛提交缺少参数");
        }
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT * FROM contest WHERE id=?", contestId);
        if (rows.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "比赛不存在");
        }
        Map<String, Object> c = rows.get(0);
        LocalDateTime start = ((Timestamp) c.get("start_at")).toLocalDateTime();
        LocalDateTime end = ((Timestamp) c.get("end_at")).toLocalDateTime();
        LocalDateTime now = LocalDateTime.now();
        if (now.isBefore(start) || now.isAfter(end)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "不在比赛时段内");
        }
        if ("DRAFT".equals(String.valueOf(c.get("status")))) {
            throw new BizException(ErrorCode.BAD_REQUEST, "比赛未发布");
        }
        Integer reg = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM contest_registration WHERE contest_id=? AND user_id=?",
                Integer.class, contestId, userId);
        if (reg == null || reg == 0) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请先报名比赛");
        }
        Integer in = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM contest_problem WHERE contest_id=? AND problem_id=?",
                Integer.class, contestId, problemId);
        if (in == null || in == 0) {
            throw new BizException(ErrorCode.BAD_REQUEST, "题目不在本场比赛中");
        }
        return contestId;
    }

    /**
     * @param live true=忽略封榜（运营实时榜）；false=封榜窗口内只统计冻结点及之前的提交，结束后自动解封
     */
    public StandingsBoard standings(String slug, int limit, boolean live) {
        Map<String, Object> contest = loadBySlug(slug);
        long contestId = ((Number) contest.get("id")).longValue();
        LocalDateTime start = ((Timestamp) contest.get("start_at")).toLocalDateTime();
        LocalDateTime end = ((Timestamp) contest.get("end_at")).toLocalDateTime();
        int freezeMin = freezeMinutesOf(contest);
        LocalDateTime freezeAt = freezeMin > 0 ? end.minusMinutes(freezeMin) : null;
        boolean frozen = !live && isFrozenNow(start, end, freezeMin);
        Timestamp cutoff = frozen && freezeAt != null ? Timestamp.valueOf(freezeAt) : null;
        int lim = Math.min(Math.max(limit, 1), 200);

        List<Map<String, Object>> regs = jdbcTemplate.queryForList(
                """
                SELECT r.user_id, u.username, u.display_name
                FROM contest_registration r
                JOIN cp_user u ON u.id = r.user_id
                WHERE r.contest_id=?
                """,
                contestId);
        List<Map<String, Object>> problems = jdbcTemplate.queryForList(
                """
                SELECT cp.problem_id, cp.score, cp.sort_order, p.slug, p.title
                FROM contest_problem cp
                JOIN problem p ON p.id = cp.problem_id
                WHERE cp.contest_id=?
                ORDER BY cp.sort_order, p.id
                """,
                contestId);

        List<ProblemColumn> columns = new ArrayList<>();
        for (Map<String, Object> p : problems) {
            columns.add(ProblemColumn.builder()
                    .problemId(((Number) p.get("problem_id")).longValue())
                    .slug(String.valueOf(p.get("slug")))
                    .title(String.valueOf(p.get("title")))
                    .score(((Number) p.get("score")).intValue())
                    .build());
        }

        List<StandingRow> rows = new ArrayList<>();
        for (Map<String, Object> reg : regs) {
            long uid = ((Number) reg.get("user_id")).longValue();
            int score = 0;
            int penalty = 0;
            int solved = 0;
            int wrongTotal = 0;
            List<ProblemCell> cells = new ArrayList<>();
            for (Map<String, Object> p : problems) {
                long pid = ((Number) p.get("problem_id")).longValue();
                int pscore = ((Number) p.get("score")).intValue();
                List<Map<String, Object>> acs = findFirstAc(contestId, uid, pid, cutoff);
                if (acs.isEmpty()) {
                    int attempts = countFinished(contestId, uid, pid, cutoff, null);
                    cells.add(ProblemCell.builder()
                            .problemId(pid)
                            .state(attempts > 0 ? "TRIED" : "NONE")
                            .attempts(attempts)
                            .wrongBeforeAc(attempts)
                            .build());
                    wrongTotal += attempts;
                    continue;
                }
                LocalDateTime at = ((Timestamp) acs.get(0).get("created_at")).toLocalDateTime();
                long acId = ((Number) acs.get(0).get("id")).longValue();
                int wrongBefore = countFinished(contestId, uid, pid, cutoff, acId);
                int acMinutes = (int) Math.max(0, ChronoUnit.MINUTES.between(start, at));
                int cellPenalty = acMinutes + wrongBefore * WRONG_PENALTY_MINUTES;
                score += pscore;
                solved++;
                penalty += cellPenalty;
                wrongTotal += wrongBefore;
                cells.add(ProblemCell.builder()
                        .problemId(pid)
                        .state("AC")
                        .attempts(wrongBefore + 1)
                        .wrongBeforeAc(wrongBefore)
                        .acMinutes(acMinutes)
                        .penaltyMinutes(cellPenalty)
                        .build());
            }
            rows.add(StandingRow.builder()
                    .userId(uid)
                    .username(String.valueOf(reg.get("username")))
                    .displayName(reg.get("display_name") == null ? null : String.valueOf(reg.get("display_name")))
                    .solved(solved)
                    .score(score)
                    .penaltyMinutes(penalty)
                    .wrongAttempts(wrongTotal)
                    .cells(cells)
                    .build());
        }
        rows.sort(Comparator
                .comparingInt(StandingRow::getScore).reversed()
                .thenComparingInt(StandingRow::getPenaltyMinutes)
                .thenComparingLong(StandingRow::getUserId));
        for (int i = 0; i < rows.size(); i++) {
            rows.get(i).setRank(i + 1);
        }
        List<StandingRow> page = rows.size() > lim ? rows.subList(0, lim) : rows;
        return StandingsBoard.builder()
                .contestId(contestId)
                .slug(slug)
                .wrongPenaltyMinutes(WRONG_PENALTY_MINUTES)
                .ruleHint("罚时 = 首次 AC 相对开赛分钟数 + 此前每次非 AC × " + WRONG_PENALTY_MINUTES)
                .freezeMinutesBeforeEnd(freezeMin)
                .freezeAt(freezeAt)
                .frozen(frozen)
                .live(live)
                .columns(columns)
                .rows(page)
                .build();
    }

    private List<Map<String, Object>> findFirstAc(long contestId, long uid, long pid, Timestamp cutoff) {
        if (cutoff == null) {
            return jdbcTemplate.queryForList(
                    """
                    SELECT s.id, s.created_at
                    FROM submission s
                    JOIN judge_result jr ON jr.submission_id = s.id
                    WHERE s.contest_id=? AND s.user_id=? AND s.problem_id=?
                      AND jr.total_count > 0 AND jr.passed_count = jr.total_count
                    ORDER BY s.created_at ASC
                    LIMIT 1
                    """,
                    contestId, uid, pid);
        }
        return jdbcTemplate.queryForList(
                """
                SELECT s.id, s.created_at
                FROM submission s
                JOIN judge_result jr ON jr.submission_id = s.id
                WHERE s.contest_id=? AND s.user_id=? AND s.problem_id=?
                  AND s.created_at <= ?
                  AND jr.total_count > 0 AND jr.passed_count = jr.total_count
                ORDER BY s.created_at ASC
                LIMIT 1
                """,
                contestId, uid, pid, cutoff);
    }

    /** beforeAcId 非空时只统计 id < beforeAcId 的非 AC；否则统计全部已完成提交 */
    private int countFinished(long contestId, long uid, long pid, Timestamp cutoff, Long beforeAcId) {
        StringBuilder sql = new StringBuilder(
                """
                SELECT COUNT(*) FROM submission s
                JOIN judge_result jr ON jr.submission_id = s.id
                WHERE s.contest_id=? AND s.user_id=? AND s.problem_id=?
                  AND s.status IN ('COMPLETED','SYSTEM_ERROR')
                """);
        List<Object> args = new ArrayList<>();
        args.add(contestId);
        args.add(uid);
        args.add(pid);
        if (beforeAcId != null) {
            sql.append(" AND s.id < ? AND NOT (jr.total_count > 0 AND jr.passed_count = jr.total_count)");
            args.add(beforeAcId);
        }
        if (cutoff != null) {
            sql.append(" AND s.created_at <= ?");
            args.add(cutoff);
        }
        Integer n = jdbcTemplate.queryForObject(sql.toString(), Integer.class, args.toArray());
        return n == null ? 0 : n;
    }

    private static int freezeMinutesOf(Map<String, Object> row) {
        Object v = row.get("freeze_minutes_before_end");
        if (v == null) {
            return 0;
        }
        return Math.max(0, ((Number) v).intValue());
    }

    private static boolean isFrozenNow(LocalDateTime start, LocalDateTime end, int freezeMin) {
        if (freezeMin <= 0) {
            return false;
        }
        LocalDateTime now = LocalDateTime.now();
        if (now.isBefore(start) || !now.isBefore(end)) {
            return false; // 未开赛或已结束：不解封前不冻 / 结束后解封
        }
        LocalDateTime freezeAt = end.minusMinutes(freezeMin);
        return !now.isBefore(freezeAt);
    }

    @Transactional
    public long adminCreate(CreateContestRequest req) {
        if (!StringUtils.hasText(req.getSlug()) || !StringUtils.hasText(req.getTitle())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "slug/title 必填");
        }
        if (req.getStartAt() == null || req.getEndAt() == null || !req.getEndAt().isAfter(req.getStartAt())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "时间窗口无效");
        }
        int freezeMin = req.getFreezeMinutesBeforeEnd() == null
                ? 0 : Math.max(0, req.getFreezeMinutesBeforeEnd());
        jdbcTemplate.update(
                """
                INSERT INTO contest(slug, title, description_md, status, start_at, end_at, freeze_minutes_before_end)
                VALUES (?,?,?,'DRAFT',?,?,?)
                """,
                req.getSlug().trim(), req.getTitle().trim(),
                req.getDescriptionMd(),
                Timestamp.valueOf(req.getStartAt()),
                Timestamp.valueOf(req.getEndAt()),
                freezeMin);
        Long id = jdbcTemplate.queryForObject(
                "SELECT id FROM contest WHERE slug=?", Long.class, req.getSlug().trim());
        if (req.getProblemIds() != null) {
            int ord = 1;
            for (Long pid : req.getProblemIds()) {
                if (pid == null) {
                    continue;
                }
                jdbcTemplate.update(
                        "INSERT INTO contest_problem(contest_id, problem_id, sort_order, score) VALUES (?,?,?,?)",
                        id, pid, ord++, req.getDefaultScore() == null ? 100 : req.getDefaultScore());
            }
        }
        return id == null ? 0 : id;
    }

    @Transactional
    public void adminPublish(Long contestId) {
        int n = jdbcTemplate.update(
                "UPDATE contest SET status='PUBLISHED' WHERE id=? AND status='DRAFT'", contestId);
        if (n == 0) {
            throw new BizException(ErrorCode.BAD_REQUEST, "仅草稿可发布或不存在");
        }
    }

    public List<Map<String, Object>> adminList() {
        return jdbcTemplate.queryForList(
                "SELECT id, slug, title, status, start_at, end_at, freeze_minutes_before_end FROM contest ORDER BY id DESC");
    }

    @Transactional
    public void adminUpdateFreeze(Long contestId, int freezeMinutesBeforeEnd) {
        int n = jdbcTemplate.update(
                "UPDATE contest SET freeze_minutes_before_end=? WHERE id=?",
                Math.max(0, freezeMinutesBeforeEnd), contestId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "比赛不存在");
        }
        if (eventHub.hasSubscribers(contestId)) {
            eventHub.publishFreeze(contestId, freezePayload(contestId));
        }
    }

    /** 比赛页 SSE：初始推送封榜快照，之后推气球 / 封榜翻转 / 榜脏 */
    public SseEmitter subscribeEvents(String slug) {
        Map<String, Object> contest = loadBySlug(slug);
        long contestId = ((Number) contest.get("id")).longValue();
        SseEmitter emitter = eventHub.subscribe(contestId);
        Map<String, Object> hello = new LinkedHashMap<>();
        hello.put("contestId", contestId);
        hello.put("slug", slug);
        eventHub.publish(contestId, "hello", hello);
        eventHub.publishFreeze(contestId, freezePayload(contestId));
        return emitter;
    }

    /**
     * 判题 AC 后：若为本场该题首次 AC 则发气球，并标记榜单需刷新。
     * 封榜窗口内公开页仍可收气球，但公开榜数据以冻结点为准（前端按 frozen 决定是否刷新）。
     */
    public void onContestAccepted(Long contestId, Long userId, Long problemId, Long submissionId) {
        if (contestId == null || userId == null || problemId == null) {
            return;
        }
        Integer prior = jdbcTemplate.queryForObject(
                """
                SELECT COUNT(*) FROM submission s
                JOIN judge_result jr ON jr.submission_id = s.id
                WHERE s.contest_id=? AND s.user_id=? AND s.problem_id=?
                  AND jr.verdict_summary='AC' AND s.id < ?
                """,
                Integer.class, contestId, userId, problemId, submissionId == null ? 0L : submissionId);
        boolean firstAc = prior == null || prior == 0;
        if (firstAc) {
            String display = resolveDisplayName(userId);
            String problemTitle = resolveProblemTitle(problemId);
            Map<String, Object> balloon = new LinkedHashMap<>();
            balloon.put("contestId", contestId);
            balloon.put("userId", userId);
            balloon.put("displayName", display);
            balloon.put("problemId", problemId);
            balloon.put("problemTitle", problemTitle);
            balloon.put("submissionId", submissionId);
            balloon.put("at", LocalDateTime.now().toString());
            eventHub.publishBalloon(contestId, balloon);
        }
        eventHub.publishStandingsDirty(contestId);
    }

    /** 有订阅者的比赛：检测封榜状态翻转并广播 */
    @Scheduled(fixedDelayString = "${codepath.contest.freeze-watch-ms:15000}")
    public void watchFreezeTransitions() {
        for (Long contestId : eventHub.subscribedContestIds()) {
            Map<String, Object> payload = freezePayload(contestId);
            boolean frozen = Boolean.TRUE.equals(payload.get("frozen"));
            Boolean last = eventHub.getLastFrozen(contestId);
            if (last == null || last != frozen) {
                eventHub.publishFreeze(contestId, payload);
            }
        }
    }

    private Map<String, Object> freezePayload(long contestId) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT id, slug, start_at, end_at, freeze_minutes_before_end FROM contest WHERE id=?",
                contestId);
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("contestId", contestId);
        if (rows.isEmpty()) {
            out.put("frozen", false);
            return out;
        }
        Map<String, Object> row = rows.get(0);
        LocalDateTime start = ((Timestamp) row.get("start_at")).toLocalDateTime();
        LocalDateTime end = ((Timestamp) row.get("end_at")).toLocalDateTime();
        int freezeMin = freezeMinutesOf(row);
        LocalDateTime freezeAt = freezeMin > 0 ? end.minusMinutes(freezeMin) : null;
        boolean frozen = isFrozenNow(start, end, freezeMin);
        out.put("slug", String.valueOf(row.get("slug")));
        out.put("freezeMinutesBeforeEnd", freezeMin);
        out.put("freezeAt", freezeAt);
        out.put("frozen", frozen);
        out.put("at", LocalDateTime.now().toString());
        return out;
    }

    private String resolveDisplayName(long userId) {
        List<Map<String, Object>> u = jdbcTemplate.queryForList(
                "SELECT username, display_name FROM cp_user WHERE id=?", userId);
        if (u.isEmpty()) {
            return "user#" + userId;
        }
        Object dn = u.get(0).get("display_name");
        if (dn != null && StringUtils.hasText(String.valueOf(dn))) {
            return String.valueOf(dn);
        }
        return String.valueOf(u.get(0).get("username"));
    }

    private String resolveProblemTitle(long problemId) {
        List<Map<String, Object>> p = jdbcTemplate.queryForList(
                "SELECT title FROM problem WHERE id=?", problemId);
        return p.isEmpty() ? ("#" + problemId) : String.valueOf(p.get(0).get("title"));
    }

    private Map<String, Object> loadBySlug(String slug) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT * FROM contest WHERE slug=?", slug);
        if (rows.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "比赛不存在");
        }
        return rows.get(0);
    }

    private static String effectiveStatus(String stored, LocalDateTime start, LocalDateTime end) {
        if ("DRAFT".equals(stored)) {
            return "DRAFT";
        }
        LocalDateTime now = LocalDateTime.now();
        if (now.isBefore(start)) {
            return "PUBLISHED";
        }
        if (now.isAfter(end)) {
            return "ENDED";
        }
        return "RUNNING";
    }

    @Data
    @Builder
    public static class ContestSummary {
        private Long id;
        private String slug;
        private String title;
        private String status;
        private LocalDateTime startAt;
        private LocalDateTime endAt;
        private int problemCount;
        private int registrationCount;
    }

    @Data
    @Builder
    public static class ContestDetail {
        private Long id;
        private String slug;
        private String title;
        private String descriptionMd;
        private String status;
        private LocalDateTime startAt;
        private LocalDateTime endAt;
        private boolean registered;
        private int wrongPenaltyMinutes;
        private String scoringHint;
        private int freezeMinutesBeforeEnd;
        private LocalDateTime freezeAt;
        private boolean frozen;
        private List<ContestProblem> problems;
    }

    @Data
    @Builder
    public static class ContestProblem {
        private Long problemId;
        private String slug;
        private String title;
        private String difficulty;
        private int sortOrder;
        private int score;
    }

    @Data
    @Builder
    public static class StandingsBoard {
        private Long contestId;
        private String slug;
        private int wrongPenaltyMinutes;
        private String ruleHint;
        private int freezeMinutesBeforeEnd;
        private LocalDateTime freezeAt;
        private boolean frozen;
        private boolean live;
        private List<ProblemColumn> columns;
        private List<StandingRow> rows;
    }

    @Data
    @Builder
    public static class ProblemColumn {
        private Long problemId;
        private String slug;
        private String title;
        private int score;
    }

    @Data
    @Builder
    public static class ProblemCell {
        private Long problemId;
        /** NONE | TRIED | AC */
        private String state;
        private int attempts;
        private int wrongBeforeAc;
        private Integer acMinutes;
        private Integer penaltyMinutes;
    }

    @Data
    @Builder
    public static class StandingRow {
        private int rank;
        private Long userId;
        private String username;
        private String displayName;
        private int solved;
        private int score;
        private int penaltyMinutes;
        private int wrongAttempts;
        private List<ProblemCell> cells;
    }

    @Data
    public static class CreateContestRequest {
        private String slug;
        private String title;
        private String descriptionMd;
        private LocalDateTime startAt;
        private LocalDateTime endAt;
        private List<Long> problemIds;
        private Integer defaultScore;
        /** 结束前多少分钟封榜；0 表示不封榜 */
        private Integer freezeMinutesBeforeEnd;
    }
}
