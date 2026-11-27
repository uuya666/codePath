package com.codepath.content.application;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;

/**
 * 可选 Elasticsearch 后端；失败时由 SearchService 降级 LIKE。
 */
@Component
@ConditionalOnProperty(prefix = "codepath.search", name = "backend", havingValue = "elasticsearch")
public class ElasticsearchSearchBackend {

    private static final Logger log = LoggerFactory.getLogger(ElasticsearchSearchBackend.class);
    private static final String INDEX = "codepath_content";

    private final JdbcTemplate jdbcTemplate;
    private final ObjectMapper objectMapper;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();

    @Value("${codepath.search.elasticsearch.url:http://127.0.0.1:9200}")
    private String esUrl;

    private volatile boolean ready;

    public ElasticsearchSearchBackend(JdbcTemplate jdbcTemplate, ObjectMapper objectMapper) {
        this.jdbcTemplate = jdbcTemplate;
        this.objectMapper = objectMapper;
    }

    @PostConstruct
    public void init() {
        try {
            ensureIndex();
            reindexAll();
            ready = true;
            log.info("Elasticsearch search backend ready at {}", esUrl);
        } catch (Exception ex) {
            ready = false;
            log.warn("Elasticsearch init failed, search will fall back to LIKE: {}", ex.getMessage());
        }
    }

    public boolean isReady() {
        return ready;
    }

    public SearchService.SearchResult search(String keyword, int limit) throws Exception {
        ObjectNode body = objectMapper.createObjectNode();
        body.put("size", limit * 3);
        ObjectNode query = body.putObject("query").putObject("multi_match");
        query.put("query", keyword);
        query.set("fields", objectMapper.createArrayNode().add("title^3").add("summary").add("body"));
        JsonNode resp = post("/" + INDEX + "/_search", body.toString());
        List<SearchService.Hit> courses = new ArrayList<>();
        List<SearchService.Hit> lessons = new ArrayList<>();
        List<SearchService.Hit> problems = new ArrayList<>();
        JsonNode hits = resp.path("hits").path("hits");
        if (hits.isArray()) {
            for (JsonNode h : hits) {
                JsonNode src = h.path("_source");
                String type = src.path("type").asText();
                SearchService.Hit hit = SearchService.Hit.builder()
                        .type(type)
                        .title(src.path("title").asText())
                        .summary(src.path("summary").asText(null))
                        .categoryName(textOrNull(src, "categoryName"))
                        .courseSlug(textOrNull(src, "courseSlug"))
                        .lessonSlug(textOrNull(src, "lessonSlug"))
                        .problemSlug(textOrNull(src, "problemSlug"))
                        .path(src.path("path").asText("/"))
                        .build();
                switch (type) {
                    case "course" -> { if (courses.size() < limit) courses.add(hit); }
                    case "lesson" -> { if (lessons.size() < limit) lessons.add(hit); }
                    case "problem" -> { if (problems.size() < limit) problems.add(hit); }
                    default -> { }
                }
            }
        }
        return SearchService.SearchResult.builder()
                .query(keyword)
                .backend("elasticsearch")
                .courses(courses)
                .lessons(lessons)
                .problems(problems)
                .build();
    }

    public void reindexAll() throws Exception {
        deleteIndexQuiet();
        ensureIndex();
        List<ObjectNode> docs = new ArrayList<>();
        jdbcTemplate.query(
                """
                SELECT c.slug, c.title, c.summary, cat.name AS category_name
                FROM course c
                JOIN course_category cat ON cat.id = c.category_id
                WHERE c.status='PUBLISHED'
                """,
                rs -> {
                    ObjectNode d = objectMapper.createObjectNode();
                    d.put("type", "course");
                    d.put("title", rs.getString("title"));
                    d.put("summary", rs.getString("summary"));
                    d.put("categoryName", rs.getString("category_name"));
                    d.put("courseSlug", rs.getString("slug"));
                    d.put("path", "/learn");
                    docs.add(d);
                });
        jdbcTemplate.query(
                """
                SELECT l.slug AS lesson_slug, l.title, c.slug AS course_slug, c.title AS course_title
                FROM lesson l
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                WHERE l.status='PUBLISHED'
                """,
                rs -> {
                    ObjectNode d = objectMapper.createObjectNode();
                    d.put("type", "lesson");
                    d.put("title", rs.getString("title"));
                    d.put("summary", rs.getString("course_title"));
                    d.put("courseSlug", rs.getString("course_slug"));
                    d.put("lessonSlug", rs.getString("lesson_slug"));
                    d.put("path", "/learn/" + rs.getString("course_slug") + "/" + rs.getString("lesson_slug"));
                    docs.add(d);
                });
        jdbcTemplate.query(
                """
                SELECT slug, title, difficulty, description_md
                FROM problem WHERE status='PUBLISHED'
                """,
                rs -> {
                    ObjectNode d = objectMapper.createObjectNode();
                    d.put("type", "problem");
                    d.put("title", rs.getString("title"));
                    d.put("summary", rs.getString("difficulty"));
                    d.put("body", rs.getString("description_md"));
                    d.put("problemSlug", rs.getString("slug"));
                    d.put("path", "/problems/" + rs.getString("slug"));
                    docs.add(d);
                });
        if (docs.isEmpty()) {
            return;
        }
        StringBuilder bulk = new StringBuilder();
        int i = 0;
        for (ObjectNode d : docs) {
            String id = d.path("type").asText() + "-" + (++i);
            bulk.append("{\"index\":{\"_index\":\"").append(INDEX).append("\",\"_id\":\"").append(id).append("\"}}\n");
            bulk.append(d).append('\n');
        }
        post("/_bulk?refresh=true", bulk.toString());
    }

    private void ensureIndex() throws Exception {
        HttpRequest head = HttpRequest.newBuilder(URI.create(trimUrl(esUrl) + "/" + INDEX))
                .timeout(Duration.ofSeconds(5)).method("HEAD", HttpRequest.BodyPublishers.noBody()).build();
        HttpResponse<Void> resp = http.send(head, HttpResponse.BodyHandlers.discarding());
        if (resp.statusCode() == 200) {
            return;
        }
        ObjectNode mapping = objectMapper.createObjectNode();
        ObjectNode props = mapping.putObject("mappings").putObject("properties");
        props.putObject("type").put("type", "keyword");
        props.putObject("title").put("type", "text");
        props.putObject("summary").put("type", "text");
        props.putObject("body").put("type", "text");
        props.putObject("path").put("type", "keyword");
        put("/" + INDEX, mapping.toString());
    }

    private void deleteIndexQuiet() {
        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create(trimUrl(esUrl) + "/" + INDEX))
                    .timeout(Duration.ofSeconds(5)).DELETE().build();
            http.send(req, HttpResponse.BodyHandlers.discarding());
        } catch (Exception ignored) {
            // first boot
        }
    }

    private JsonNode post(String path, String body) throws Exception {
        HttpRequest req = HttpRequest.newBuilder(URI.create(trimUrl(esUrl) + path))
                .timeout(Duration.ofSeconds(15))
                .header("Content-Type", path.contains("_bulk") ? "application/x-ndjson" : "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(body, StandardCharsets.UTF_8))
                .build();
        HttpResponse<String> resp = http.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        if (resp.statusCode() >= 300) {
            throw new IllegalStateException("ES HTTP " + resp.statusCode() + ": " + resp.body());
        }
        return objectMapper.readTree(resp.body());
    }

    private void put(String path, String body) throws Exception {
        HttpRequest req = HttpRequest.newBuilder(URI.create(trimUrl(esUrl) + path))
                .timeout(Duration.ofSeconds(10))
                .header("Content-Type", "application/json")
                .PUT(HttpRequest.BodyPublishers.ofString(body, StandardCharsets.UTF_8))
                .build();
        HttpResponse<String> resp = http.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        if (resp.statusCode() >= 300) {
            throw new IllegalStateException("ES HTTP " + resp.statusCode() + ": " + resp.body());
        }
    }

    private static String trimUrl(String url) {
        if (url.endsWith("/")) {
            return url.substring(0, url.length() - 1);
        }
        return url;
    }

    private static String textOrNull(JsonNode n, String field) {
        JsonNode v = n.get(field);
        return v == null || v.isNull() ? null : v.asText();
    }
}
