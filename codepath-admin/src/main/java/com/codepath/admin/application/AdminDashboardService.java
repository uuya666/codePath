package com.codepath.admin.application;

import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AdminDashboardService {

    private static final DateTimeFormatter DAY = DateTimeFormatter.ISO_LOCAL_DATE;

    private final JdbcTemplate jdbcTemplate;

    public DashboardView overview() {
        return DashboardView.builder()
                .userCount(count("SELECT COUNT(*) FROM cp_user"))
                .publishedLessons(count("SELECT COUNT(*) FROM lesson WHERE status='PUBLISHED'"))
                .pendingLessons(count("SELECT COUNT(*) FROM lesson WHERE status='PENDING_REVIEW'"))
                .draftLessons(count("SELECT COUNT(*) FROM lesson WHERE status='DRAFT'"))
                .publishedProblems(count("SELECT COUNT(*) FROM problem WHERE status='PUBLISHED'"))
                .pendingProblems(count("SELECT COUNT(*) FROM problem WHERE status='PENDING_REVIEW'"))
                .submissionCount(count("SELECT COUNT(*) FROM submission"))
                .interviewSessions(count("SELECT COUNT(*) FROM interview_session"))
                .aiCallLogs(countSafe("SELECT COUNT(*) FROM ai_call_log"))
                .mistakes(count("SELECT COUNT(*) FROM mistake"))
                .communityPosts(countSafe("SELECT COUNT(*) FROM community_post WHERE status='PUBLISHED'"))
                .weaknesses(countSafe("SELECT COUNT(*) FROM weakness"))
                .trend7d(buildTrend7d())
                .quality(buildQuality())
                .build();
    }

    private List<DayPoint> buildTrend7d() {
        LocalDate today = LocalDate.now();
        Map<String, long[]> byDay = new LinkedHashMap<>();
        for (int i = 6; i >= 0; i--) {
            byDay.put(today.minusDays(i).format(DAY), new long[]{0, 0, 0, 0});
        }
        fillDaily(byDay, 0, """
                SELECT CAST(created_at AS DATE) AS d, COUNT(*) AS c
                FROM submission
                WHERE created_at >= ?
                GROUP BY CAST(created_at AS DATE)
                """);
        fillDaily(byDay, 1, """
                SELECT CAST(created_at AS DATE) AS d, COUNT(*) AS c
                FROM interview_session
                WHERE created_at >= ?
                GROUP BY CAST(created_at AS DATE)
                """);
        fillDaily(byDay, 2, """
                SELECT CAST(created_at AS DATE) AS d, COUNT(*) AS c
                FROM ai_call_log
                WHERE created_at >= ?
                GROUP BY CAST(created_at AS DATE)
                """);
        fillDaily(byDay, 3, """
                SELECT CAST(created_at AS DATE) AS d, COUNT(*) AS c
                FROM cp_user
                WHERE created_at >= ?
                GROUP BY CAST(created_at AS DATE)
                """);
        List<DayPoint> out = new ArrayList<>();
        byDay.forEach((day, v) -> out.add(DayPoint.builder()
                .day(day)
                .submissions(v[0])
                .interviews(v[1])
                .aiCalls(v[2])
                .newUsers(v[3])
                .build()));
        return out;
    }

    private void fillDaily(Map<String, long[]> byDay, int idx, String sql) {
        LocalDate since = LocalDate.now().minusDays(6);
        try {
            jdbcTemplate.query(sql, rs -> {
                String d = String.valueOf(rs.getObject("d"));
                if (d != null && d.length() >= 10) {
                    d = d.substring(0, 10);
                }
                long[] slot = byDay.get(d);
                if (slot != null) {
                    slot[idx] = rs.getLong("c");
                }
            }, java.sql.Timestamp.valueOf(since.atStartOfDay()));
        } catch (Exception ignored) {
            // 表不存在或方言差异时跳过该序列
        }
    }

    private Map<String, Object> buildQuality() {
        java.sql.Timestamp since = java.sql.Timestamp.valueOf(LocalDate.now().minusDays(6).atStartOfDay());
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("pendingReviewTotal",
                count("SELECT COUNT(*) FROM lesson WHERE status='PENDING_REVIEW'")
                        + count("SELECT COUNT(*) FROM problem WHERE status='PENDING_REVIEW'"));
        long calls = countSince("SELECT COUNT(*) FROM ai_call_log WHERE created_at >= ?", since);
        long degraded = countSince(
                "SELECT COUNT(*) FROM ai_call_log WHERE degraded=TRUE AND created_at >= ?", since);
        long failed = countSince(
                "SELECT COUNT(*) FROM ai_call_log WHERE success=FALSE AND created_at >= ?", since);
        m.put("aiCalls7d", calls);
        m.put("aiDegraded7d", degraded);
        m.put("aiFailed7d", failed);
        m.put("aiDegradedRate7d", calls == 0 ? 0.0 : Math.round(degraded * 1000.0 / calls) / 10.0);
        m.put("openWeaknesses", countSafe("SELECT COUNT(*) FROM weakness"));
        m.put("hint", calls == 0
                ? "近 7 日无 AI 调用；配置密钥并完成面试后可观察降级率"
                : "降级率偏高时请检查 Provider / 模型与 schema 校验");
        return m;
    }

    private long countSince(String sql, java.sql.Timestamp since) {
        try {
            Long n = jdbcTemplate.queryForObject(sql, Long.class, since);
            return n == null ? 0 : n;
        } catch (Exception e) {
            return 0;
        }
    }

    private long count(String sql) {
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        return n == null ? 0 : n;
    }

    private long countSafe(String sql) {
        try {
            return count(sql);
        } catch (Exception e) {
            return 0;
        }
    }

    @Data
    @Builder
    public static class DashboardView {
        private long userCount;
        private long publishedLessons;
        private long pendingLessons;
        private long draftLessons;
        private long publishedProblems;
        private long pendingProblems;
        private long submissionCount;
        private long interviewSessions;
        private long aiCallLogs;
        private long mistakes;
        private long communityPosts;
        private long weaknesses;
        private List<DayPoint> trend7d;
        private Map<String, Object> quality;
    }

    @Data
    @Builder
    public static class DayPoint {
        private String day;
        private long submissions;
        private long interviews;
        private long aiCalls;
        private long newUsers;
    }
}
