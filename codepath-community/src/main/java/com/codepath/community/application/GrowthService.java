package com.codepath.community.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.common.growth.GrowthAwarder;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import org.springframework.jdbc.core.JdbcTemplate;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class GrowthService implements GrowthAwarder {

    /** 表缺失或空时的兜底，与 V13 种子一致 */
    private static final Map<String, Integer> DEFAULT_POINTS = Map.of(
            "CHECKIN", 5,
            "LESSON_COMPLETE", 10,
            "JUDGE_AC", 15,
            "INTERVIEW_COMPLETE", 25,
            "COMMUNITY_POST", 8
    );

    private static final Map<String, String> DEFAULT_ABILITY = Map.of(
            "LESSON_COMPLETE", "knowledge",
            "JUDGE_AC", "coding",
            "INTERVIEW_COMPLETE", "interview",
            "COMMUNITY_POST", "community",
            "CHECKIN", "consistency"
    );

    private static final Map<String, String> DEFAULT_LABEL = Map.of(
            "CHECKIN", "每日打卡",
            "LESSON_COMPLETE", "完成章节",
            "JUDGE_AC", "判题 AC",
            "INTERVIEW_COMPLETE", "完成面试",
            "COMMUNITY_POST", "社区发帖"
    );

    private final JdbcTemplate jdbcTemplate;

    public GrowthProfile profile(Long userId) {
        assertUser(userId);
        ensureRow(userId);
        Map<String, Object> g = jdbcTemplate.queryForMap(
                "SELECT total_points, checkin_streak, last_checkin_date FROM user_growth WHERE user_id=?", userId);
        List<AbilityItem> abilities = jdbcTemplate.query(
                "SELECT dimension, score FROM user_ability WHERE user_id=? ORDER BY dimension",
                (rs, i) -> AbilityItem.builder()
                        .dimension(rs.getString("dimension"))
                        .score(rs.getInt("score"))
                        .build(),
                userId);
        boolean checkedToday = false;
        Object last = g.get("last_checkin_date");
        if (last != null) {
            LocalDate d = last instanceof LocalDate ld ? ld : LocalDate.parse(String.valueOf(last).substring(0, 10));
            checkedToday = d.equals(LocalDate.now());
        }
        List<String> checkinDays = jdbcTemplate.query(
                """
                SELECT checkin_date FROM user_checkin
                WHERE user_id=? AND checkin_date >= ?
                ORDER BY checkin_date
                """,
                (rs, i) -> rs.getDate("checkin_date").toLocalDate().toString(),
                userId,
                LocalDate.now().minusDays(83));
        return GrowthProfile.builder()
                .userId(userId)
                .totalPoints(((Number) g.get("total_points")).intValue())
                .checkinStreak(((Number) g.get("checkin_streak")).intValue())
                .lastCheckinDate(last == null ? null : String.valueOf(last).substring(0, 10))
                .checkedInToday(checkedToday)
                .checkinDays(checkinDays)
                .abilities(abilities)
                .recent(recentLedger(userId, 10))
                .build();
    }

    @Transactional
    public CheckinResult checkin(Long userId) {
        assertUser(userId);
        ensureRow(userId);
        LocalDate today = LocalDate.now();
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_checkin WHERE user_id=? AND checkin_date=?",
                Integer.class, userId, today);
        if (exists != null && exists > 0) {
            throw new BizException(ErrorCode.BAD_REQUEST, "今日已打卡");
        }
        Map<String, Object> g = jdbcTemplate.queryForMap(
                "SELECT checkin_streak, last_checkin_date FROM user_growth WHERE user_id=?", userId);
        int streak = ((Number) g.get("checkin_streak")).intValue();
        Object last = g.get("last_checkin_date");
        LocalDate lastDate = null;
        if (last != null) {
            lastDate = last instanceof LocalDate ld ? ld : LocalDate.parse(String.valueOf(last).substring(0, 10));
        }
        if (lastDate != null && lastDate.equals(today.minusDays(1))) {
            streak += 1;
        } else {
            streak = 1;
        }
        ActionConfig cfg = resolveAction("CHECKIN");
        if (!cfg.enabled()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "打卡奖励已关闭");
        }
        int bonus = Math.min(10, Math.max(0, streak - 1));
        int points = cfg.points() + bonus;
        jdbcTemplate.update(
                "INSERT INTO user_checkin(user_id, checkin_date, points, created_at) VALUES (?,?,?,?)",
                userId, today, points, LocalDateTime.now());
        jdbcTemplate.update(
                "UPDATE user_growth SET checkin_streak=?, last_checkin_date=?, updated_at=? WHERE user_id=?",
                streak, today, LocalDateTime.now(), userId);
        applyPoints(userId, "CHECKIN", points, "CHECKIN", today.toString(), cfg.label() + " +" + points);
        String dim = cfg.abilityDimension() == null ? "consistency" : cfg.abilityDimension();
        bumpAbility(userId, dim, Math.min(5, 1 + bonus / 2));
        return CheckinResult.builder()
                .points(points)
                .streak(streak)
                .checkinDate(today.toString())
                .build();
    }

    @Override
    @Transactional
    public void award(Long userId, String actionCode, String refType, String refId) {
        if (userId == null || actionCode == null) {
            return;
        }
        ActionConfig cfg = resolveAction(actionCode);
        if (!cfg.enabled() || cfg.points() <= 0) {
            return;
        }
        int pts = cfg.points();
        // 同一业务引用只奖一次
        if (refType != null && refId != null) {
            Integer dup = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM growth_ledger WHERE user_id=? AND action_code=? AND ref_type=? AND ref_id=?",
                    Integer.class, userId, actionCode, refType, refId);
            if (dup != null && dup > 0) {
                return;
            }
        }
        ensureRow(userId);
        applyPoints(userId, actionCode, pts, refType, refId, cfg.label() + " +" + pts);
        String dim = cfg.abilityDimension();
        if (dim != null && !dim.isBlank()) {
            bumpAbility(userId, dim, Math.max(1, pts / 5));
        }
    }

    public List<ActionConfigView> listActionConfigs() {
        ensureConfigSeeded();
        return jdbcTemplate.query(
                """
                SELECT action_code, label, points, ability_dimension, enabled, updated_at
                FROM growth_action_config
                ORDER BY action_code
                """,
                (rs, i) -> ActionConfigView.builder()
                        .actionCode(rs.getString("action_code"))
                        .label(rs.getString("label"))
                        .points(rs.getInt("points"))
                        .abilityDimension(rs.getString("ability_dimension"))
                        .enabled(rs.getBoolean("enabled"))
                        .updatedAt(String.valueOf(rs.getTimestamp("updated_at")))
                        .build());
    }

    @Transactional
    public ActionConfigView updateActionConfig(String actionCode, Integer points, Boolean enabled, String label, String abilityDimension) {
        ensureConfigSeeded();
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM growth_action_config WHERE action_code=?", Integer.class, actionCode);
        if (exists == null || exists == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "未知动作: " + actionCode);
        }
        ActionConfig current = resolveAction(actionCode);
        int nextPoints = points == null ? current.points() : Math.max(0, Math.min(1000, points));
        boolean nextEnabled = enabled == null ? current.enabled() : enabled;
        String nextLabel = (label == null || label.isBlank()) ? current.label() : label.trim();
        String nextDim = abilityDimension == null ? current.abilityDimension() : (abilityDimension.isBlank() ? null : abilityDimension.trim());
        jdbcTemplate.update(
                """
                UPDATE growth_action_config
                SET points=?, enabled=?, label=?, ability_dimension=?, updated_at=?
                WHERE action_code=?
                """,
                nextPoints, nextEnabled, nextLabel, nextDim, LocalDateTime.now(), actionCode);
        return ActionConfigView.builder()
                .actionCode(actionCode)
                .label(nextLabel)
                .points(nextPoints)
                .abilityDimension(nextDim)
                .enabled(nextEnabled)
                .updatedAt(LocalDateTime.now().toString())
                .build();
    }

    private ActionConfig resolveAction(String actionCode) {
        try {
            List<ActionConfig> rows = jdbcTemplate.query(
                    """
                    SELECT action_code, label, points, ability_dimension, enabled
                    FROM growth_action_config WHERE action_code=?
                    """,
                    (rs, i) -> new ActionConfig(
                            rs.getString("action_code"),
                            rs.getString("label"),
                            rs.getInt("points"),
                            rs.getString("ability_dimension"),
                            rs.getBoolean("enabled")),
                    actionCode);
            if (!rows.isEmpty()) {
                return rows.get(0);
            }
        } catch (Exception ignored) {
            // 迁移未执行时走默认
        }
        Integer pts = DEFAULT_POINTS.get(actionCode);
        if (pts == null) {
            return new ActionConfig(actionCode, actionCode, -1, null, false);
        }
        return new ActionConfig(
                actionCode,
                DEFAULT_LABEL.getOrDefault(actionCode, actionCode),
                pts,
                DEFAULT_ABILITY.get(actionCode),
                true);
    }

    private void ensureConfigSeeded() {
        try {
            Integer n = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM growth_action_config", Integer.class);
            if (n != null && n > 0) {
                return;
            }
        } catch (Exception e) {
            throw new BizException(ErrorCode.BAD_REQUEST, "成长配置表未就绪，请确认 Flyway V13 已执行");
        }
        for (String code : DEFAULT_POINTS.keySet()) {
            jdbcTemplate.update(
                    """
                    INSERT INTO growth_action_config(action_code, label, points, ability_dimension, enabled, updated_at)
                    VALUES (?,?,?,?,?,?)
                    """,
                    code,
                    DEFAULT_LABEL.getOrDefault(code, code),
                    DEFAULT_POINTS.get(code),
                    DEFAULT_ABILITY.get(code),
                    true,
                    LocalDateTime.now());
        }
    }

    private record ActionConfig(String actionCode, String label, int points, String abilityDimension, boolean enabled) {}

    public List<LeaderboardEntry> leaderboard(String type, int limit) {
        int lim = Math.min(Math.max(limit, 1), 50);
        if ("streak".equalsIgnoreCase(type)) {
            return jdbcTemplate.query(
                    """
                    SELECT g.user_id, g.checkin_streak AS score, u.display_name, u.username
                    FROM user_growth g
                    JOIN cp_user u ON u.id = g.user_id
                    ORDER BY g.checkin_streak DESC, g.total_points DESC
                    LIMIT ?
                    """,
                    (rs, i) -> LeaderboardEntry.builder()
                            .rank(i + 1)
                            .userId(rs.getLong("user_id"))
                            .displayName(rs.getString("display_name"))
                            .username(rs.getString("username"))
                            .score(rs.getInt("score"))
                            .metric("streak")
                            .build(),
                    lim);
        }
        return jdbcTemplate.query(
                """
                SELECT g.user_id, g.total_points AS score, u.display_name, u.username
                FROM user_growth g
                JOIN cp_user u ON u.id = g.user_id
                ORDER BY g.total_points DESC, g.checkin_streak DESC
                LIMIT ?
                """,
                (rs, i) -> LeaderboardEntry.builder()
                        .rank(i + 1)
                        .userId(rs.getLong("user_id"))
                        .displayName(rs.getString("display_name"))
                        .username(rs.getString("username"))
                        .score(rs.getInt("score"))
                        .metric("points")
                        .build(),
                lim);
    }

    private List<LedgerItem> recentLedger(Long userId, int limit) {
        return jdbcTemplate.query(
                """
                SELECT action_code, points, remark, created_at
                FROM growth_ledger WHERE user_id=?
                ORDER BY id DESC LIMIT ?
                """,
                (rs, i) -> LedgerItem.builder()
                        .actionCode(rs.getString("action_code"))
                        .points(rs.getInt("points"))
                        .remark(rs.getString("remark"))
                        .createdAt(String.valueOf(rs.getTimestamp("created_at")))
                        .build(),
                userId, limit);
    }

    private void applyPoints(Long userId, String action, int points, String refType, String refId, String remark) {
        jdbcTemplate.update(
                "UPDATE user_growth SET total_points = total_points + ?, updated_at=? WHERE user_id=?",
                points, LocalDateTime.now(), userId);
        jdbcTemplate.update(
                """
                INSERT INTO growth_ledger(user_id, action_code, points, ref_type, ref_id, remark, created_at)
                VALUES (?,?,?,?,?,?,?)
                """,
                userId, action, points, refType, refId, remark, LocalDateTime.now());
    }

    private void bumpAbility(Long userId, String dimension, int delta) {
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_ability WHERE user_id=? AND dimension=?",
                Integer.class, userId, dimension);
        if (exists != null && exists > 0) {
            jdbcTemplate.update(
                    """
                    UPDATE user_ability SET score = CASE WHEN score + ? > 100 THEN 100 ELSE score + ? END,
                      updated_at=? WHERE user_id=? AND dimension=?
                    """,
                    delta, delta, LocalDateTime.now(), userId, dimension);
        } else {
            jdbcTemplate.update(
                    "INSERT INTO user_ability(user_id, dimension, score, updated_at) VALUES (?,?,?,?)",
                    userId, dimension, Math.min(100, delta), LocalDateTime.now());
        }
    }

    private void ensureRow(Long userId) {
        Integer n = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_growth WHERE user_id=?", Integer.class, userId);
        if (n == null || n == 0) {
            jdbcTemplate.update(
                    "INSERT INTO user_growth(user_id, total_points, checkin_streak, updated_at) VALUES (?,?,?,?)",
                    userId, 0, 0, LocalDateTime.now());
        }
    }

    private void assertUser(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
    }

    @Data
    @Builder
    public static class GrowthProfile {
        private Long userId;
        private int totalPoints;
        private int checkinStreak;
        private String lastCheckinDate;
        private boolean checkedInToday;
        /** 近 12 周已打卡日期（yyyy-MM-dd），供日历热力图 */
        private List<String> checkinDays;
        private List<AbilityItem> abilities;
        private List<LedgerItem> recent;
    }

    @Data
    @Builder
    public static class AbilityItem {
        private String dimension;
        private int score;
    }

    @Data
    @Builder
    public static class LedgerItem {
        private String actionCode;
        private int points;
        private String remark;
        private String createdAt;
    }

    @Data
    @Builder
    public static class CheckinResult {
        private int points;
        private int streak;
        private String checkinDate;
    }

    @Data
    @Builder
    public static class LeaderboardEntry {
        private int rank;
        private Long userId;
        private String displayName;
        private String username;
        private int score;
        private String metric;
    }

    @Data
    @Builder
    public static class ActionConfigView {
        private String actionCode;
        private String label;
        private int points;
        private String abilityDimension;
        private boolean enabled;
        private String updatedAt;
    }
}
