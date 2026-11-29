package com.codepath.content.application;

import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.Map;

/**
 * 站内检索：auto/elasticsearch 优先 ES hybrid，失败或 like 时降级 MySQL LIKE。
 */
@Service
@RequiredArgsConstructor
public class SearchService {

    private static final Logger log = LoggerFactory.getLogger(SearchService.class);

    private final JdbcTemplate jdbcTemplate;
    private final ObjectProvider<ElasticsearchSearchBackend> elasticsearchProvider;

    @Value("${codepath.search.backend:auto}")
    private String searchBackend;

    public SearchResult search(String q, int limit) {
        String keyword = q == null ? "" : q.trim();
        int lim = Math.min(Math.max(limit, 1), 30);
        if (!StringUtils.hasText(keyword)) {
            return SearchResult.builder()
                    .query(keyword)
                    .backend("none")
                    .courses(List.of())
                    .lessons(List.of())
                    .problems(List.of())
                    .knowledgePoints(List.of())
                    .build();
        }
        if (forceLike()) {
            return searchLike(keyword, lim);
        }
        ElasticsearchSearchBackend es = elasticsearchProvider.getIfAvailable();
        if (es != null && es.isReady()) {
            try {
                return es.search(keyword, lim);
            } catch (Exception ex) {
                log.warn("ES search failed, fallback LIKE: {}", ex.getMessage());
            }
        }
        return searchLike(keyword, lim);
    }

    private boolean forceLike() {
        return "like".equalsIgnoreCase(searchBackend == null ? "" : searchBackend.trim());
    }

    /**
     * 目录问答检索：ES 可用时搜内容块，否则返回空由调用方走 JDBC 关键词。
     */
    public List<ElasticsearchSearchBackend.BlockHit> searchBlocksForRag(
            long courseId, long lessonId, String question, int limit) {
        ElasticsearchSearchBackend es = elasticsearchProvider.getIfAvailable();
        if (es == null || !es.isReady() || !StringUtils.hasText(question)) {
            return List.of();
        }
        try {
            return es.searchBlocks(courseId, lessonId, question.trim(), limit);
        } catch (Exception ex) {
            log.warn("ES block search failed: {}", ex.getMessage());
            return List.of();
        }
    }

    public Map<String, Object> searchBackendStatus() {
        String configured = searchBackend == null ? "auto" : searchBackend.trim();
        ElasticsearchSearchBackend es = elasticsearchProvider.getIfAvailable();
        if (forceLike() || es == null) {
            return Map.of(
                    "backend", "like",
                    "configured", configured,
                    "ready", false,
                    "hint", forceLike()
                            ? "显式 LIKE；可用 CODEPATH_SEARCH_BACKEND=auto|elasticsearch"
                            : "ES 未注册；启动 ES 后设 CODEPATH_SEARCH_BACKEND=auto（compose profile es）");
        }
        Map<String, Object> st = new java.util.LinkedHashMap<>(es.status());
        st.put("configured", configured);
        st.put("backend", es.isReady() ? "elasticsearch" : "like-fallback");
        st.put("ready", es.isReady());
        if (!es.isReady()) {
            st.put("hint", "ES 未就绪，查询降级 LIKE；检查 " + st.getOrDefault("url", "CODEPATH_ES_URL"));
        }
        return st;
    }

    public Map<String, Object> reindex() {
        ElasticsearchSearchBackend es = elasticsearchProvider.getIfAvailable();
        if (es == null) {
            return Map.of("ok", false, "message", "未启用 Elasticsearch 后端");
        }
        try {
            int count = es.reindexAndCount();
            return Map.of("ok", true, "docCount", count, "backend", "elasticsearch");
        } catch (Exception ex) {
            log.warn("ES reindex failed: {}", ex.getMessage());
            return Map.of("ok", false, "message", ex.getMessage());
        }
    }

    private SearchResult searchLike(String keyword, int lim) {
        String like = "%" + keyword + "%";
        List<Hit> courses = jdbcTemplate.query(
                """
                SELECT c.slug, c.title, c.summary, cat.name AS category_name,
                       (SELECT l.slug FROM lesson l
                        JOIN chapter ch ON ch.id = l.chapter_id
                        WHERE l.course_id = c.id AND l.status='PUBLISHED'
                        ORDER BY ch.sort_order, l.sort_order, l.id
                        LIMIT 1) AS lesson_slug
                FROM course c
                JOIN course_category cat ON cat.id = c.category_id
                WHERE c.status='PUBLISHED' AND (c.title LIKE ? OR c.summary LIKE ? OR c.slug LIKE ?)
                ORDER BY c.updated_at DESC
                LIMIT ?
                """,
                (rs, i) -> {
                    String slug = rs.getString("slug");
                    String lessonSlug = rs.getString("lesson_slug");
                    return Hit.builder()
                            .type("course")
                            .title(rs.getString("title"))
                            .summary(rs.getString("summary"))
                            .categoryName(rs.getString("category_name"))
                            .courseSlug(slug)
                            .lessonSlug(lessonSlug)
                            .path(lessonSlug == null ? "/learn?q=" + slug : "/learn/" + slug + "/" + lessonSlug)
                            .build();
                },
                like, like, like, lim);

        List<Hit> lessons = jdbcTemplate.query(
                """
                SELECT l.slug AS lesson_slug, l.title, c.slug AS course_slug, c.title AS course_title
                FROM lesson l
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                WHERE l.status='PUBLISHED' AND l.title LIKE ?
                ORDER BY l.id DESC
                LIMIT ?
                """,
                (rs, i) -> Hit.builder()
                        .type("lesson")
                        .title(rs.getString("title"))
                        .summary(rs.getString("course_title"))
                        .courseSlug(rs.getString("course_slug"))
                        .lessonSlug(rs.getString("lesson_slug"))
                        .path("/learn/" + rs.getString("course_slug") + "/" + rs.getString("lesson_slug"))
                        .build(),
                like, lim);

        List<Hit> problems = jdbcTemplate.query(
                """
                SELECT slug, title, difficulty, description_md
                FROM problem
                WHERE status='PUBLISHED' AND (title LIKE ? OR description_md LIKE ?)
                ORDER BY id
                LIMIT ?
                """,
                (rs, i) -> Hit.builder()
                        .type("problem")
                        .title(rs.getString("title"))
                        .summary(rs.getString("difficulty"))
                        .problemSlug(rs.getString("slug"))
                        .path("/problems/" + rs.getString("slug"))
                        .build(),
                like, like, lim);

        List<Hit> knowledgePoints = jdbcTemplate.query(
                """
                SELECT code, name, description, category_code
                FROM knowledge_point
                WHERE name LIKE ? OR code LIKE ? OR COALESCE(description, '') LIKE ?
                ORDER BY name
                LIMIT ?
                """,
                (rs, i) -> {
                    String code = rs.getString("code");
                    return Hit.builder()
                            .type("knowledge")
                            .title(rs.getString("name"))
                            .summary(rs.getString("description"))
                            .categoryName(rs.getString("category_code"))
                            .knowledgeCode(code)
                            .path("/knowledge/" + code)
                            .build();
                },
                like, like, like, lim);

        return SearchResult.builder()
                .query(keyword)
                .backend("like")
                .courses(courses)
                .lessons(lessons)
                .problems(problems)
                .knowledgePoints(knowledgePoints)
                .build();
    }

    @Data
    @Builder
    public static class SearchResult {
        private String query;
        private String backend;
        private List<Hit> courses;
        private List<Hit> lessons;
        private List<Hit> problems;
        private List<Hit> knowledgePoints;
    }

    @Data
    @Builder
    public static class Hit {
        private String type;
        private String title;
        private String summary;
        private String categoryName;
        private String courseSlug;
        private String lessonSlug;
        private String problemSlug;
        private String knowledgeCode;
        private String path;
    }
}
