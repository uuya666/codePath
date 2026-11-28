package com.codepath.ai.application;

import com.codepath.ai.infrastructure.EmbeddingClient;
import com.codepath.ai.infrastructure.LocalHashEmbeddingClient;
import com.codepath.common.embedding.HashTextEmbedding;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 内容块向量索引与语义检索（README：关键词与向量混合检索的向量侧）。
 */
@Service
@RequiredArgsConstructor
public class ContentEmbeddingService {

    private static final Logger log = LoggerFactory.getLogger(ContentEmbeddingService.class);
    private static final double MIN_SCORE = 0.12;

    private final JdbcTemplate jdbcTemplate;
    private final List<EmbeddingClient> embeddingClients;
    private final LocalHashEmbeddingClient localHashEmbeddingClient;
    private final ObjectMapper objectMapper;

    public EmbeddingClient activeClient() {
        return embeddingClients.stream()
                .filter(c -> !"local_hash".equals(c.name()) && c.available())
                .findFirst()
                .orElse(localHashEmbeddingClient);
    }

    public Map<String, Object> status() {
        EmbeddingClient client = activeClient();
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("provider", client.name());
        m.put("model", client.model());
        m.put("available", client.available());
        m.put("dimensions", client.dimensions());
        m.put("esAligned", client.dimensions() == HashTextEmbedding.DIM
                || "local_hash".equals(client.name()));
        try {
            Integer n = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM content_block_embedding", Integer.class);
            m.put("indexedBlocks", n == null ? 0 : n);
        } catch (Exception e) {
            m.put("indexedBlocks", 0);
            m.put("hint", "表未就绪，请确认 Flyway V16");
        }
        return m;
    }

    @Transactional
    public Map<String, Object> reindexAll() {
        EmbeddingClient client = activeClient();
        List<Map<String, Object>> blocks = jdbcTemplate.queryForList(
                """
                SELECT cb.id AS block_id, cb.body_md,
                       l.id AS lesson_id, l.title AS lesson_title, l.content_version,
                       c.id AS course_id
                FROM content_block cb
                JOIN lesson l ON l.id = cb.lesson_id AND l.status='PUBLISHED'
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                WHERE cb.body_md IS NOT NULL AND LENGTH(TRIM(cb.body_md)) > 0
                ORDER BY cb.id
                """);
        int upserted = 0;
        int failed = 0;
        for (Map<String, Object> b : blocks) {
            try {
                String body = String.valueOf(b.get("body_md"));
                String hash = sha256(body);
                Long blockId = ((Number) b.get("block_id")).longValue();
                if (unchanged(blockId, hash, client)) {
                    continue;
                }
                float[] vec = client.embed(trimForEmbed(body));
                upsert(blockId,
                        ((Number) b.get("lesson_id")).longValue(),
                        ((Number) b.get("course_id")).longValue(),
                        client, vec, hash);
                upserted++;
            } catch (Exception ex) {
                failed++;
                log.info("embed block failed: {}", ex.getMessage());
                // 云端失败时对该块回退本地向量，保证索引可建
                try {
                    String body = String.valueOf(b.get("body_md"));
                    float[] vec = localHashEmbeddingClient.embed(trimForEmbed(body));
                    upsert(((Number) b.get("block_id")).longValue(),
                            ((Number) b.get("lesson_id")).longValue(),
                            ((Number) b.get("course_id")).longValue(),
                            localHashEmbeddingClient, vec, sha256(body));
                    upserted++;
                    failed--;
                } catch (Exception ignored) {
                    // skip
                }
            }
        }
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("ok", true);
        result.put("provider", client.name());
        result.put("model", client.model());
        result.put("scanned", blocks.size());
        result.put("upserted", upserted);
        result.put("failed", Math.max(0, failed));
        return result;
    }

    /**
     * 课程尚无向量时懒加载建索引（避免必须先点 Admin 重建）。
     */
    public synchronized int ensureCourseIndexed(long courseId) {
        try {
            Integer n = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM content_block_embedding WHERE course_id=?", Integer.class, courseId);
            if (n != null && n > 0) {
                return 0;
            }
        } catch (Exception e) {
            return 0;
        }
        EmbeddingClient client = activeClient();
        List<Map<String, Object>> blocks = jdbcTemplate.queryForList(
                """
                SELECT cb.id AS block_id, cb.body_md, l.id AS lesson_id, c.id AS course_id
                FROM content_block cb
                JOIN lesson l ON l.id = cb.lesson_id AND l.status='PUBLISHED'
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                WHERE c.id=? AND cb.body_md IS NOT NULL AND LENGTH(TRIM(cb.body_md)) > 0
                """,
                courseId);
        int upserted = 0;
        for (Map<String, Object> b : blocks) {
            try {
                String body = String.valueOf(b.get("body_md"));
                float[] vec;
                EmbeddingClient used = client;
                try {
                    vec = client.embed(trimForEmbed(body));
                } catch (Exception ex) {
                    used = localHashEmbeddingClient;
                    vec = localHashEmbeddingClient.embed(trimForEmbed(body));
                }
                upsert(((Number) b.get("block_id")).longValue(),
                        ((Number) b.get("lesson_id")).longValue(),
                        courseId, used, vec, sha256(body));
                upserted++;
            } catch (Exception ignored) {
                // skip
            }
        }
        log.info("lazy embedding courseId={} upserted={}", courseId, upserted);
        return upserted;
    }

    public List<BlockHit> search(long courseId, long lessonId, String question, int limit) {
        if (!StringUtils.hasText(question)) {
            return List.of();
        }
        ensureCourseIndexed(courseId);
        EmbeddingClient client = activeClient();
        float[] qv;
        try {
            qv = client.embed(question.trim());
        } catch (Exception ex) {
            log.info("query embed failed, local fallback: {}", ex.getMessage());
            qv = localHashEmbeddingClient.embed(question.trim());
            client = localHashEmbeddingClient;
        }
        final String provider = client.name();
        List<Map<String, Object>> rows;
        try {
            rows = jdbcTemplate.queryForList(
                    """
                    SELECT e.block_id, e.lesson_id, e.vector_json, e.provider,
                           l.title AS lesson_title, l.content_version, cb.body_md
                    FROM content_block_embedding e
                    JOIN lesson l ON l.id = e.lesson_id
                    JOIN content_block cb ON cb.id = e.block_id
                    WHERE e.course_id=? AND e.provider=?
                    """,
                    courseId, provider);
            if (rows.isEmpty()) {
                // 兼容：索引可能由 local_hash 建成
                rows = jdbcTemplate.queryForList(
                        """
                        SELECT e.block_id, e.lesson_id, e.vector_json, e.provider,
                               l.title AS lesson_title, l.content_version, cb.body_md
                        FROM content_block_embedding e
                        JOIN lesson l ON l.id = e.lesson_id
                        JOIN content_block cb ON cb.id = e.block_id
                        WHERE e.course_id=?
                        """,
                        courseId);
            }
        } catch (Exception e) {
            return List.of();
        }
        List<BlockHit> scored = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            try {
                float[] vv = parseVector(String.valueOf(row.get("vector_json")));
                double score = cosine(qv, vv);
                long lid = ((Number) row.get("lesson_id")).longValue();
                if (lid == lessonId) {
                    score += 0.05;
                }
                if (score < MIN_SCORE) {
                    continue;
                }
                scored.add(BlockHit.builder()
                        .blockId(((Number) row.get("block_id")).longValue())
                        .lessonId(lid)
                        .lessonTitle(String.valueOf(row.get("lesson_title")))
                        .contentVersion(row.get("content_version") == null ? "0.1.0" : String.valueOf(row.get("content_version")))
                        .excerpt(trimExcerpt(String.valueOf(row.get("body_md")), 200))
                        .score(score)
                        .provider(String.valueOf(row.get("provider")))
                        .build());
            } catch (Exception ignored) {
                // skip bad row
            }
        }
        scored.sort(Comparator.comparingDouble(BlockHit::getScore).reversed());
        if (scored.size() > limit) {
            return scored.subList(0, limit);
        }
        return scored;
    }

    private boolean unchanged(Long blockId, String hash, EmbeddingClient client) {
        try {
            Integer n = jdbcTemplate.queryForObject(
                    """
                    SELECT COUNT(*) FROM content_block_embedding
                    WHERE block_id=? AND content_hash=? AND provider=? AND model=?
                    """,
                    Integer.class, blockId, hash, client.name(), client.model());
            return n != null && n > 0;
        } catch (Exception e) {
            return false;
        }
    }

    private void upsert(Long blockId, Long lessonId, Long courseId, EmbeddingClient client, float[] vec, String hash)
            throws Exception {
        String json = objectMapper.writeValueAsString(vec);
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM content_block_embedding WHERE block_id=?", Integer.class, blockId);
        if (exists != null && exists > 0) {
            jdbcTemplate.update(
                    """
                    UPDATE content_block_embedding
                    SET lesson_id=?, course_id=?, provider=?, model=?, dim=?, vector_json=?, content_hash=?, updated_at=?
                    WHERE block_id=?
                    """,
                    lessonId, courseId, client.name(), client.model(), vec.length, json, hash, LocalDateTime.now(), blockId);
        } else {
            jdbcTemplate.update(
                    """
                    INSERT INTO content_block_embedding
                    (block_id, lesson_id, course_id, provider, model, dim, vector_json, content_hash, updated_at)
                    VALUES (?,?,?,?,?,?,?,?,?)
                    """,
                    blockId, lessonId, courseId, client.name(), client.model(), vec.length, json, hash, LocalDateTime.now());
        }
    }

    private float[] parseVector(String json) throws Exception {
        float[] raw = objectMapper.readValue(json, float[].class);
        return LocalHashEmbeddingClient.normalize(raw);
    }

    private static double cosine(float[] a, float[] b) {
        int n = Math.min(a.length, b.length);
        double dot = 0;
        double na = 0;
        double nb = 0;
        for (int i = 0; i < n; i++) {
            dot += a[i] * b[i];
            na += a[i] * a[i];
            nb += b[i] * b[i];
        }
        if (na < 1e-12 || nb < 1e-12) {
            return 0;
        }
        return dot / (Math.sqrt(na) * Math.sqrt(nb));
    }

    private static String trimForEmbed(String body) {
        String t = body == null ? "" : body.trim();
        return t.length() > 4000 ? t.substring(0, 4000) : t;
    }

    private static String trimExcerpt(String body, int max) {
        if (body == null) {
            return "";
        }
        String t = body.replace('\n', ' ').trim();
        return t.length() <= max ? t : t.substring(0, max) + "…";
    }

    private static String sha256(String s) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            return HexFormat.of().formatHex(md.digest(s.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            return Integer.toHexString(s.hashCode());
        }
    }

    @Data
    @Builder
    public static class BlockHit {
        private long blockId;
        private long lessonId;
        private String lessonTitle;
        private String contentVersion;
        private String excerpt;
        private double score;
        private String provider;
    }
}
