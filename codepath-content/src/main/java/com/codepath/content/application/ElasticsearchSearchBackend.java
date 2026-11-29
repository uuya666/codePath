package com.codepath.content.application;

import com.codepath.common.embedding.HashTextEmbedding;
import com.codepath.common.embedding.SearchEmbeddingProvider;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

import lombok.Builder;
import lombok.Data;

/**
 * 可选 Elasticsearch 后端；backend=elasticsearch|auto 时注册，失败由 SearchService 降级 LIKE。
 */
@Component
@ConditionalOnExpression("!'like'.equalsIgnoreCase('${codepath.search.backend:auto}')")
public class ElasticsearchSearchBackend {

    private static final Logger log = LoggerFactory.getLogger(ElasticsearchSearchBackend.class);
    private static final String INDEX = "codepath_content";

    private final JdbcTemplate jdbcTemplate;
    private final ObjectMapper objectMapper;
    private final List<SearchEmbeddingProvider> embeddingProviders;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();

    @Value("${codepath.search.elasticsearch.url:http://127.0.0.1:9200}")
    private String esUrl;

    @Value("${codepath.search.elasticsearch.embedding-dims:" + HashTextEmbedding.DIM + "}")
    private int embeddingDims;

    private volatile boolean ready;

    public ElasticsearchSearchBackend(
            JdbcTemplate jdbcTemplate,
            ObjectMapper objectMapper,
            List<SearchEmbeddingProvider> embeddingProviders) {
        this.jdbcTemplate = jdbcTemplate;
        this.objectMapper = objectMapper;
        this.embeddingProviders = embeddingProviders == null ? List.of() : embeddingProviders;
    }

    private SearchEmbeddingProvider embedding() {
        return embeddingProviders.stream()
                .filter(SearchEmbeddingProvider::available)
                .filter(p -> p.dims() == embeddingDims)
                .findFirst()
                .orElseGet(() -> new SearchEmbeddingProvider() {
                    @Override
                    public String name() {
                        return "hash";
                    }

                    @Override
                    public String model() {
                        return HashTextEmbedding.MODEL;
                    }

                    @Override
                    public int dims() {
                        return HashTextEmbedding.DIM;
                    }

                    @Override
                    public boolean available() {
                        return true;
                    }

                    @Override
                    public float[] embed(String text) {
                        return HashTextEmbedding.embed(text);
                    }
                });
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
        List<SearchService.Hit> courses = new ArrayList<>();
        List<SearchService.Hit> lessons = new ArrayList<>();
        List<SearchService.Hit> problems = new ArrayList<>();

        ObjectNode body = objectMapper.createObjectNode();
        body.put("size", limit * 4);
        ObjectNode query = body.putObject("query").putObject("multi_match");
        query.put("query", keyword);
        query.set("fields", objectMapper.createArrayNode().add("title^3").add("summary").add("body"));
        JsonNode resp = post("/" + INDEX + "/_search", body.toString());
        collectTypedHits(resp, limit, courses, lessons, problems);

        // 语义：全站内容块 knn，聚合成章节命中并入结果
        boolean usedKnn = false;
        try {
            List<BlockHit> knn = searchBlocksKnnGlobal(keyword, Math.max(limit * 2, 10));
            usedKnn = !knn.isEmpty();
            for (BlockHit b : knn) {
                if (lessons.size() >= limit) {
                    break;
                }
                String path = b.getPath() == null ? "/learn" : b.getPath();
                boolean exists = lessons.stream().anyMatch(h -> Objects.equals(h.getPath(), path));
                if (exists) {
                    continue;
                }
                lessons.add(SearchService.Hit.builder()
                        .type("lesson")
                        .title(b.getLessonTitle())
                        .summary("语义相关 · " + trimExcerpt(b.getExcerpt(), 80))
                        .courseSlug(b.getCourseSlug())
                        .lessonSlug(b.getLessonSlug())
                        .path(path)
                        .build());
            }
        } catch (Exception ex) {
            log.info("site knn merge skipped: {}", ex.getMessage());
        }

        return SearchService.SearchResult.builder()
                .query(keyword)
                .backend(usedKnn ? "elasticsearch-hybrid" : "elasticsearch")
                .courses(courses)
                .lessons(lessons.size() > limit ? lessons.subList(0, limit) : lessons)
                .problems(problems)
                .knowledgePoints(List.of())
                .build();
    }

    private void collectTypedHits(
            JsonNode resp,
            int limit,
            List<SearchService.Hit> courses,
            List<SearchService.Hit> lessons,
            List<SearchService.Hit> problems) {
        JsonNode hits = resp.path("hits").path("hits");
        if (!hits.isArray()) {
            return;
        }
        for (JsonNode h : hits) {
            JsonNode src = h.path("_source");
            String type = src.path("type").asText();
            if ("block".equals(type)) {
                // 块命中提升为章节
                type = "lesson";
            }
            SearchService.Hit hit = SearchService.Hit.builder()
                    .type(type)
                    .title(src.path("title").asText())
                    .summary(src.path("summary").asText(null) != null
                            ? src.path("summary").asText(null)
                            : trimExcerpt(src.path("body").asText(""), 100))
                    .categoryName(textOrNull(src, "categoryName"))
                    .courseSlug(textOrNull(src, "courseSlug"))
                    .lessonSlug(textOrNull(src, "lessonSlug"))
                    .problemSlug(textOrNull(src, "problemSlug"))
                    .path(src.path("path").asText("/"))
                    .build();
            switch (type) {
                case "course" -> { if (courses.size() < limit) courses.add(hit); }
                case "lesson" -> {
                    if (lessons.size() < limit
                            && lessons.stream().noneMatch(x -> Objects.equals(x.getPath(), hit.getPath()))) {
                        lessons.add(hit);
                    }
                }
                case "problem" -> { if (problems.size() < limit) problems.add(hit); }
                default -> { }
            }
        }
    }

    private List<BlockHit> searchBlocksKnnGlobal(String question, int lim) throws Exception {
        float[] qv = embedding().embed(question);
        ObjectNode body = objectMapper.createObjectNode();
        body.put("size", lim);
        ObjectNode knn = body.putObject("knn");
        knn.put("field", "embedding");
        ArrayNode qArr = knn.putArray("query_vector");
        for (float v : qv) {
            qArr.add(v);
        }
        knn.put("k", lim);
        knn.put("num_candidates", Math.max(50, lim * 8));
        knn.putObject("filter").putObject("term").put("type", "block");
        JsonNode resp = post("/" + INDEX + "/_search", body.toString());
        return parseBlockHits(resp, 0L, 1.0);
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
                SELECT l.id AS lesson_id, l.slug AS lesson_slug, l.title, l.content_version,
                       c.id AS course_id, c.slug AS course_slug, c.title AS course_title
                FROM lesson l
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                WHERE l.status='PUBLISHED'
                """,
                rs -> {
                    ObjectNode d = objectMapper.createObjectNode();
                    d.put("type", "lesson");
                    d.put("lessonId", rs.getLong("lesson_id"));
                    d.put("courseId", rs.getLong("course_id"));
                    d.put("title", rs.getString("title"));
                    d.put("summary", rs.getString("course_title"));
                    d.put("contentVersion", rs.getString("content_version") == null ? "0.1.0" : rs.getString("content_version"));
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
        // 内容块：供目录内问答 RAG 使用
        jdbcTemplate.query(
                """
                SELECT cb.id AS block_id, cb.body_md, cb.block_type,
                       l.id AS lesson_id, l.slug AS lesson_slug, l.title AS lesson_title, l.content_version,
                       c.id AS course_id, c.slug AS course_slug
                FROM content_block cb
                JOIN lesson l ON l.id = cb.lesson_id AND l.status='PUBLISHED'
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                WHERE cb.body_md IS NOT NULL AND LENGTH(TRIM(cb.body_md)) > 0
                """,
                rs -> {
                    ObjectNode d = objectMapper.createObjectNode();
                    d.put("type", "block");
                    d.put("blockId", rs.getLong("block_id"));
                    d.put("blockType", rs.getString("block_type"));
                    d.put("lessonId", rs.getLong("lesson_id"));
                    d.put("courseId", rs.getLong("course_id"));
                    d.put("title", rs.getString("lesson_title"));
                    d.put("contentVersion", rs.getString("content_version") == null ? "0.1.0" : rs.getString("content_version"));
                    d.put("courseSlug", rs.getString("course_slug"));
                    d.put("lessonSlug", rs.getString("lesson_slug"));
                    String bodyMd = rs.getString("body_md");
                    d.put("body", bodyMd);
                    d.put("path", "/learn/" + rs.getString("course_slug") + "/" + rs.getString("lesson_slug"));
                    // 与 SearchEmbeddingProvider 对齐：云端 dims 匹配时双写云端向量，否则哈希
                    float[] emb = embedding().embed(bodyMd);
                    ArrayNode arr = d.putArray("embedding");
                    for (float v : emb) {
                        arr.add(v);
                    }
                    docs.add(d);
                });
        if (docs.isEmpty()) {
            return;
        }
        StringBuilder bulk = new StringBuilder();
        for (ObjectNode d : docs) {
            String type = d.path("type").asText();
            String id = switch (type) {
                case "course" -> "course-" + d.path("courseSlug").asText();
                case "lesson" -> "lesson-" + d.path("lessonId").asLong();
                case "problem" -> "problem-" + d.path("problemSlug").asText();
                case "block" -> "block-" + d.path("blockId").asLong();
                default -> type + "-" + System.nanoTime();
            };
            bulk.append("{\"index\":{\"_index\":\"").append(INDEX).append("\",\"_id\":\"").append(id).append("\"}}\n");
            bulk.append(d).append('\n');
        }
        post("/_bulk?refresh=true", bulk.toString());
    }

    /**
     * 目录问答 RAG：关键词 + knn 混合（同课程过滤，当前章节加权）。
     */
    public List<BlockHit> searchBlocks(long courseId, long lessonId, String question, int limit) throws Exception {
        int lim = Math.min(Math.max(limit, 1), 12);
        List<BlockHit> knnHits = searchBlocksKnn(courseId, lessonId, question, lim);
        List<BlockHit> textHits = searchBlocksText(courseId, lessonId, question, lim);
        return mergeHits(knnHits, textHits, lim);
    }

    private List<BlockHit> searchBlocksKnn(long courseId, long lessonId, String question, int lim) {
        try {
            float[] qv = embedding().embed(question);
            ObjectNode body = objectMapper.createObjectNode();
            body.put("size", lim);
            ObjectNode knn = body.putObject("knn");
            knn.put("field", "embedding");
            ArrayNode qArr = knn.putArray("query_vector");
            for (float v : qv) {
                qArr.add(v);
            }
            knn.put("k", lim);
            knn.put("num_candidates", Math.max(50, lim * 8));
            var filter = knn.putObject("filter").putObject("bool").putArray("filter");
            filter.addObject().putObject("term").put("type", "block");
            filter.addObject().putObject("term").put("courseId", courseId);
            JsonNode resp = post("/" + INDEX + "/_search", body.toString());
            return parseBlockHits(resp, lessonId, 1.0);
        } catch (Exception ex) {
            log.info("ES knn unavailable, text-only: {}", ex.getMessage());
            return List.of();
        }
    }

    private List<BlockHit> searchBlocksText(long courseId, long lessonId, String question, int lim) throws Exception {
        ObjectNode body = objectMapper.createObjectNode();
        body.put("size", lim);
        ObjectNode bool = body.putObject("query").putObject("bool");
        var filter = bool.putArray("filter");
        filter.addObject().putObject("term").put("type", "block");
        filter.addObject().putObject("term").put("courseId", courseId);
        ObjectNode must = bool.putObject("must").putObject("multi_match");
        must.put("query", question);
        must.set("fields", objectMapper.createArrayNode().add("body^4").add("title^2"));
        ObjectNode lessonBoost = bool.putArray("should").addObject().putObject("term").putObject("lessonId");
        lessonBoost.put("value", lessonId);
        lessonBoost.put("boost", 2.5);
        bool.put("minimum_should_match", 0);
        JsonNode resp = post("/" + INDEX + "/_search", body.toString());
        return parseBlockHits(resp, lessonId, 1.0);
    }

    private List<BlockHit> parseBlockHits(JsonNode resp, long lessonId, double scoreScale) {
        List<BlockHit> hits = new ArrayList<>();
        JsonNode arr = resp.path("hits").path("hits");
        if (!arr.isArray()) {
            return hits;
        }
        for (JsonNode h : arr) {
            JsonNode src = h.path("_source");
            String bodyText = src.path("body").asText("");
            double score = h.path("_score").asDouble(0) * scoreScale;
            if (src.path("lessonId").asLong() == lessonId) {
                score += 0.05;
            }
            hits.add(BlockHit.builder()
                    .lessonId(src.path("lessonId").asLong())
                    .courseId(src.path("courseId").asLong())
                    .blockId(src.path("blockId").asLong())
                    .lessonTitle(src.path("title").asText(""))
                    .contentVersion(src.path("contentVersion").asText("0.1.0"))
                    .courseSlug(textOrNull(src, "courseSlug"))
                    .lessonSlug(textOrNull(src, "lessonSlug"))
                    .path(src.path("path").asText("/learn"))
                    .excerpt(trimExcerpt(bodyText, 200))
                    .score(score)
                    .build());
        }
        return hits;
    }

    private static List<BlockHit> mergeHits(List<BlockHit> knn, List<BlockHit> text, int lim) {
        Map<Long, BlockHit> best = new LinkedHashMap<>();
        // 简易 RRF：排名倒数融合
        addRrf(best, knn, 60);
        addRrf(best, text, 60);
        return best.values().stream()
                .sorted((a, b) -> Double.compare(b.getScore(), a.getScore()))
                .limit(lim)
                .toList();
    }

    private static void addRrf(Map<Long, BlockHit> best, List<BlockHit> list, int k) {
        for (int i = 0; i < list.size(); i++) {
            BlockHit h = list.get(i);
            double rrf = 1.0 / (k + i + 1);
            BlockHit prev = best.get(h.getBlockId());
            if (prev == null) {
                best.put(h.getBlockId(), BlockHit.builder()
                        .lessonId(h.getLessonId())
                        .courseId(h.getCourseId())
                        .blockId(h.getBlockId())
                        .lessonTitle(h.getLessonTitle())
                        .contentVersion(h.getContentVersion())
                        .courseSlug(h.getCourseSlug())
                        .lessonSlug(h.getLessonSlug())
                        .path(h.getPath())
                        .excerpt(h.getExcerpt())
                        .score(rrf)
                        .build());
            } else {
                prev.setScore(prev.getScore() + rrf);
            }
        }
    }

    public Map<String, Object> status() {
        SearchEmbeddingProvider emb = embedding();
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("ready", ready);
        m.put("url", esUrl);
        m.put("index", INDEX);
        m.put("knn", true);
        m.put("embeddingDims", embeddingDims);
        m.put("embeddingProvider", emb.name());
        m.put("embeddingModel", emb.model());
        m.put("cloudAligned", !"hash".equals(emb.name()));
        if (!ready) {
            m.put("docCount", 0);
            return m;
        }
        try {
            JsonNode resp = get("/" + INDEX + "/_count");
            m.put("docCount", resp.path("count").asLong(0));
        } catch (Exception ex) {
            m.put("docCount", -1);
            m.put("error", ex.getMessage());
        }
        return m;
    }

    public int reindexAndCount() throws Exception {
        reindexAll();
        ready = true;
        JsonNode resp = get("/" + INDEX + "/_count");
        return resp.path("count").asInt(0);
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
        props.putObject("contentVersion").put("type", "keyword");
        props.putObject("courseSlug").put("type", "keyword");
        props.putObject("lessonSlug").put("type", "keyword");
        props.putObject("problemSlug").put("type", "keyword");
        props.putObject("blockType").put("type", "keyword");
        props.putObject("lessonId").put("type", "long");
        props.putObject("courseId").put("type", "long");
        props.putObject("blockId").put("type", "long");
        ObjectNode emb = props.putObject("embedding");
        emb.put("type", "dense_vector");
        emb.put("dims", embeddingDims > 0 ? embeddingDims : HashTextEmbedding.DIM);
        emb.put("index", true);
        emb.put("similarity", "cosine");
        put("/" + INDEX, mapping.toString());
    }

    private JsonNode get(String path) throws Exception {
        HttpRequest req = HttpRequest.newBuilder(URI.create(trimUrl(esUrl) + path))
                .timeout(Duration.ofSeconds(10))
                .GET()
                .build();
        HttpResponse<String> resp = http.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        if (resp.statusCode() >= 300) {
            throw new IllegalStateException("ES HTTP " + resp.statusCode() + ": " + resp.body());
        }
        return objectMapper.readTree(resp.body());
    }

    private static String trimExcerpt(String body, int max) {
        if (body == null) {
            return "";
        }
        String t = body.replace('\n', ' ').trim();
        return t.length() <= max ? t : t.substring(0, max) + "…";
    }

    @Data
    @Builder
    public static class BlockHit {
        private long lessonId;
        private long courseId;
        private long blockId;
        private String lessonTitle;
        private String contentVersion;
        private String courseSlug;
        private String lessonSlug;
        private String path;
        private String excerpt;
        private double score;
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
