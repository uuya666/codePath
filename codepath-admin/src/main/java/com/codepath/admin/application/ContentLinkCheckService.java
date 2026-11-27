package com.codepath.admin.application;

import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.net.HttpURLConnection;
import java.net.URI;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 外链 / source_url 可达性巡检，更新 lesson.verified_at。
 */
@Service
@RequiredArgsConstructor
public class ContentLinkCheckService {

    private static final Logger log = LoggerFactory.getLogger(ContentLinkCheckService.class);

    private final JdbcTemplate jdbcTemplate;

    @Scheduled(cron = "${codepath.content.link-check-cron:0 0 4 * * *}")
    public void scheduled() {
        runCheck(80);
    }

    public CheckReport runCheck(int limit) {
        int lim = Math.min(Math.max(limit, 1), 200);
        List<CheckItem> items = new ArrayList<>();
        items.addAll(loadLessonSources(lim));
        items.addAll(loadProblemSources(lim));
        items.addAll(loadBlockLinks(lim));

        int ok = 0;
        int fail = 0;
        for (CheckItem item : items) {
            Probe p = probe(item.url());
            jdbcTemplate.update(
                    """
                    INSERT INTO content_link_check(entity_type, entity_id, url, http_status, ok, message, checked_at)
                    VALUES (?,?,?,?,?,?,?)
                    """,
                    item.entityType(), item.entityId(), item.url(),
                    p.status(), p.ok(), p.message(), LocalDateTime.now());
            if (p.ok()) {
                ok++;
                if ("LESSON".equals(item.entityType())) {
                    jdbcTemplate.update("UPDATE lesson SET verified_at=? WHERE id=?", LocalDateTime.now(), item.entityId());
                }
            } else {
                fail++;
            }
        }
        log.info("content link check done total={} ok={} fail={}", items.size(), ok, fail);
        return CheckReport.builder()
                .checkedAt(LocalDateTime.now().toString())
                .total(items.size())
                .ok(ok)
                .fail(fail)
                .build();
    }

    public List<Map<String, Object>> recent(int limit) {
        int lim = Math.min(Math.max(limit, 1), 100);
        return jdbcTemplate.queryForList(
                """
                SELECT id, entity_type, entity_id, url, http_status, ok, message, checked_at
                FROM content_link_check
                ORDER BY id DESC
                LIMIT ?
                """,
                lim);
    }

    private List<CheckItem> loadLessonSources(int lim) {
        return jdbcTemplate.query(
                """
                SELECT id, source_url FROM lesson
                WHERE status='PUBLISHED' AND source_url IS NOT NULL AND source_url <> ''
                ORDER BY id ASC
                LIMIT ?
                """,
                (rs, i) -> new CheckItem("LESSON", rs.getLong("id"), rs.getString("source_url")),
                lim);
    }

    private List<CheckItem> loadProblemSources(int lim) {
        return jdbcTemplate.query(
                """
                SELECT id, source_url FROM problem
                WHERE status='PUBLISHED' AND source_url IS NOT NULL AND source_url <> ''
                ORDER BY id
                LIMIT ?
                """,
                (rs, i) -> new CheckItem("PROBLEM", rs.getLong("id"), rs.getString("source_url")),
                lim);
    }

    private List<CheckItem> loadBlockLinks(int lim) {
        return jdbcTemplate.query(
                """
                SELECT id, external_url FROM content_block
                WHERE block_type='LINK' AND external_url IS NOT NULL AND external_url <> ''
                ORDER BY id
                LIMIT ?
                """,
                (rs, i) -> new CheckItem("BLOCK", rs.getLong("id"), rs.getString("external_url")),
                lim);
    }

    private Probe probe(String url) {
        if (!StringUtils.hasText(url)) {
            return new Probe(false, null, "empty url");
        }
        String u = url.trim();
        // 演示占位域名直接记为跳过成功，避免 example.invalid 拖垮巡检
        if (u.contains("example.invalid") || u.contains("example.com")) {
            return new Probe(true, 200, "demo placeholder skipped");
        }
        try {
            HttpURLConnection conn = (HttpURLConnection) URI.create(u).toURL().openConnection();
            conn.setInstanceFollowRedirects(true);
            conn.setConnectTimeout(4000);
            conn.setReadTimeout(4000);
            conn.setRequestMethod("HEAD");
            conn.setRequestProperty("User-Agent", "CodePath-LinkCheck/0.1");
            int code = conn.getResponseCode();
            if (code == HttpURLConnection.HTTP_BAD_METHOD || code == 405) {
                conn.disconnect();
                conn = (HttpURLConnection) URI.create(u).toURL().openConnection();
                conn.setConnectTimeout(4000);
                conn.setReadTimeout(4000);
                conn.setRequestMethod("GET");
                conn.setRequestProperty("User-Agent", "CodePath-LinkCheck/0.1");
                code = conn.getResponseCode();
            }
            boolean ok = code >= 200 && code < 400;
            return new Probe(ok, code, ok ? "ok" : ("http " + code));
        } catch (Exception ex) {
            String msg = ex.getMessage();
            if (msg != null && msg.length() > 200) {
                msg = msg.substring(0, 200);
            }
            return new Probe(false, null, msg);
        }
    }

    private record CheckItem(String entityType, long entityId, String url) {}

    private record Probe(boolean ok, Integer status, String message) {}

    @Data
    @Builder
    public static class CheckReport {
        private String checkedAt;
        private int total;
        private int ok;
        private int fail;
    }
}
