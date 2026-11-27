package com.codepath.api.application;

import com.codepath.api.config.CodepathProperties;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.concurrent.atomic.AtomicReference;

@Slf4j
@Service
@RequiredArgsConstructor
public class RetentionCleanupService {

    private final JdbcTemplate jdbcTemplate;
    private final CodepathProperties properties;
    private final AtomicReference<CleanupResult> lastResult = new AtomicReference<>();

    @Scheduled(cron = "${codepath.retention.cleanup-cron:0 30 3 * * *}")
    public void scheduledCleanup() {
        if (!properties.getRetention().isCleanupEnabled()) {
            return;
        }
        runCleanup();
    }

    public CleanupResult runCleanup() {
        CodepathProperties.Retention r = properties.getRetention();
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime msgCutoff = now.minusDays(Math.max(1, r.getInterviewMessagesDays()));
        LocalDateTime reportCutoff = now.minusDays(Math.max(1, r.getReportsDays()));

        LocalDateTime resumeCutoff = now.minusDays(Math.max(1, r.getResumeJdDays()));
        int messages = jdbcTemplate.update(
                "DELETE FROM interview_message WHERE created_at < ?", msgCutoff);
        int reports = jdbcTemplate.update(
                "DELETE FROM interview_report WHERE created_at < ?", reportCutoff);
        int aiLogs = jdbcTemplate.update(
                "DELETE FROM ai_call_log WHERE created_at < ?", reportCutoff);
        int matches = jdbcTemplate.update(
                "DELETE FROM resume_jd_match WHERE created_at < ?", resumeCutoff);
        int resumes = jdbcTemplate.update(
                "DELETE FROM user_resume WHERE updated_at < ?", resumeCutoff);
        int jds = jdbcTemplate.update(
                "DELETE FROM user_jd WHERE updated_at < ?", resumeCutoff);

        CleanupResult result = CleanupResult.builder()
                .ranAt(now.toString())
                .interviewMessagesDeleted(messages)
                .interviewReportsDeleted(reports)
                .aiCallLogsDeleted(aiLogs)
                .resumesDeleted(resumes)
                .jdsDeleted(jds)
                .matchesDeleted(matches)
                .messageCutoff(msgCutoff.toString())
                .reportCutoff(reportCutoff.toString())
                .resumeCutoff(resumeCutoff.toString())
                .resumeJdDaysConfigured(r.getResumeJdDays())
                .note("已清理过期简历/JD/匹配记录")
                .build();
        lastResult.set(result);
        log.info("retention cleanup: messages={}, reports={}, aiLogs={}, resumes={}, jds={}, matches={}",
                messages, reports, aiLogs, resumes, jds, matches);
        return result;
    }

    public CleanupResult status() {
        CleanupResult last = lastResult.get();
        if (last != null) {
            return last;
        }
        CodepathProperties.Retention r = properties.getRetention();
        return CleanupResult.builder()
                .ranAt(null)
                .interviewMessagesDeleted(0)
                .interviewReportsDeleted(0)
                .aiCallLogsDeleted(0)
                .resumesDeleted(0)
                .jdsDeleted(0)
                .matchesDeleted(0)
                .messageCutoff(LocalDateTime.now().minusDays(r.getInterviewMessagesDays()).toString())
                .reportCutoff(LocalDateTime.now().minusDays(r.getReportsDays()).toString())
                .resumeCutoff(LocalDateTime.now().minusDays(r.getResumeJdDays()).toString())
                .resumeJdDaysConfigured(r.getResumeJdDays())
                .note("尚未执行过清理")
                .build();
    }

    @Data
    @Builder
    public static class CleanupResult {
        private String ranAt;
        private int interviewMessagesDeleted;
        private int interviewReportsDeleted;
        private int aiCallLogsDeleted;
        private int resumesDeleted;
        private int jdsDeleted;
        private int matchesDeleted;
        private String messageCutoff;
        private String reportCutoff;
        private String resumeCutoff;
        private int resumeJdDaysConfigured;
        private String note;
    }
}
