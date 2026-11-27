package com.codepath.admin.application;

import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AdminDashboardService {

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
                .build();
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
    }
}
