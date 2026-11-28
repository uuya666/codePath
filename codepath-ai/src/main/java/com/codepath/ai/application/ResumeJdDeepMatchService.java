package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.ai.infrastructure.TemplateLlmProvider;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.user.application.ResumeJdService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * 简历×JD 深度匹配：关键词基线 + LLM 缺口/训练建议；模型失败则结构化模板增强。
 */
@Service
@RequiredArgsConstructor
public class ResumeJdDeepMatchService {

    private final ResumeJdService resumeJdService;
    private final JdbcTemplate jdbcTemplate;
    private final List<LlmProvider> providers;
    private final TemplateLlmProvider templateLlmProvider;
    private final ObjectMapper objectMapper;
    private final AiCallLogService aiCallLogService;

    public DeepMatchResult match(Long userId, Long resumeId, Long jdId) {
        ResumeJdService.MatchResult base = resumeJdService.match(userId, resumeId, jdId);
        ResumeJdService.ResumeDetail resume = resumeJdService.getResume(userId, resumeId);
        Map<String, Object> jd = jdbcTemplate.query(
                "SELECT title, content_text FROM user_jd WHERE id=? AND user_id=?",
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "JD 不存在");
                    }
                    return Map.of(
                            "title", rs.getString("title"),
                            "content", rs.getString("content_text"));
                },
                jdId, userId);

        LlmProvider provider = providers.stream()
                .filter(p -> !"template".equals(p.name()))
                .findFirst()
                .orElse(templateLlmProvider);
        boolean template = "template".equals(provider.name());
        JsonNode analysis = null;
        String traceId = aiCallLogService.newTraceId();
        String system = """
                你是求职匹配分析器。只输出一个 JSON 对象（不要 Markdown），字段：
                score（0-100 整数，综合匹配分）,
                summary（字符串，两句话以内）,
                strengths（字符串数组，简历相对 JD 的匹配点）,
                gaps（字符串数组，缺口/风险）,
                skillGaps（字符串数组，建议补齐的技能关键词）,
                trainingHints（字符串数组，可执行的训练建议）.
                不要编造简历中没有的经历；信息不足时 gaps 说明「信息不足」。
                """;
        String userPrompt = "关键词基线分：" + base.getScore() + "\n基线摘要：" + base.getSummaryJson()
                + "\n\n简历标题：" + resume.getTitle()
                + "\n简历正文：\n" + clip(resume.getContentText(), 6000)
                + "\n\nJD 标题：" + jd.get("title")
                + "\nJD 正文：\n" + clip(String.valueOf(jd.get("content")), 6000);

        for (int attempt = 0; attempt < 3 && !template; attempt++) {
            long t0 = System.currentTimeMillis();
            try {
                String raw = provider.complete(system, userPrompt);
                analysis = validate(raw);
                aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                        .traceId(traceId)
                        .userId(userId)
                        .scene("resume_jd_deep_match")
                        .provider(provider.name())
                        .model(provider.name())
                        .templateVersion("resume-jd-deep-v1")
                        .latencyMs((int) (System.currentTimeMillis() - t0))
                        .success(true)
                        .schemaOk(true)
                        .degraded(false)
                        .build());
                break;
            } catch (Exception ex) {
                aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                        .traceId(traceId)
                        .userId(userId)
                        .scene("resume_jd_deep_match")
                        .provider(provider.name())
                        .model(provider.name())
                        .templateVersion("resume-jd-deep-v1")
                        .latencyMs((int) (System.currentTimeMillis() - t0))
                        .success(false)
                        .schemaOk(false)
                        .degraded(false)
                        .errorMessage(ex.getMessage())
                        .build());
            }
        }
        if (analysis == null) {
            analysis = templateAnalysis(base, String.valueOf(jd.get("content")), resume.getContentText());
            template = true;
        }

        int score = analysis.path("score").asInt(base.getScore());
        score = Math.min(100, Math.max(0, score));
        List<TrainingLink> links = suggestTraining(analysis);

        ObjectNode summary = objectMapper.createObjectNode();
        summary.put("method", template ? "deep-template-v1" : "deep-llm-v1");
        summary.put("keywordScore", base.getScore());
        summary.put("templateResult", template);
        summary.set("analysis", analysis);
        summary.set("trainingLinks", objectMapper.valueToTree(links));
        try {
            JsonNode kw = objectMapper.readTree(base.getSummaryJson() == null ? "{}" : base.getSummaryJson());
            summary.set("keywordBaseline", kw);
        } catch (Exception ignored) {
            summary.putObject("keywordBaseline");
        }

        String summaryJson;
        try {
            summaryJson = objectMapper.writerWithDefaultPrettyPrinter().writeValueAsString(summary);
        } catch (Exception e) {
            summaryJson = "{\"method\":\"deep-error\"}";
        }

        jdbcTemplate.update(
                "UPDATE resume_jd_match SET score=?, summary_json=? WHERE id=?",
                score, summaryJson, base.getMatchId());

        return DeepMatchResult.builder()
                .matchId(base.getMatchId())
                .resumeId(resumeId)
                .jdId(jdId)
                .score(score)
                .keywordScore(base.getScore())
                .templateResult(template)
                .summaryJson(summaryJson)
                .analysis(analysis)
                .trainingLinks(links)
                .build();
    }

    private List<TrainingLink> suggestTraining(JsonNode analysis) {
        List<String> skills = new ArrayList<>();
        for (JsonNode n : analysis.path("skillGaps")) {
            if (n.isTextual() && !n.asText().isBlank()) {
                skills.add(n.asText().trim());
            }
        }
        for (JsonNode n : analysis.path("gaps")) {
            if (n.isTextual() && !n.asText().isBlank() && skills.size() < 8) {
                skills.add(n.asText().trim());
            }
        }
        List<TrainingLink> out = new ArrayList<>();
        for (String skill : skills) {
            if (out.size() >= 8) {
                break;
            }
            String like = "%" + skill.toLowerCase(Locale.ROOT) + "%";
            List<Map<String, Object>> kps = jdbcTemplate.queryForList(
                    """
                    SELECT id, code, name FROM knowledge_point
                    WHERE LOWER(code) LIKE ? OR LOWER(name) LIKE ?
                    ORDER BY id LIMIT 2
                    """,
                    like, like);
            for (Map<String, Object> kp : kps) {
                long kpId = ((Number) kp.get("id")).longValue();
                List<Map<String, Object>> lessons = jdbcTemplate.queryForList(
                        """
                        SELECT c.slug AS course_slug, l.slug AS lesson_slug, l.title
                        FROM lesson_knowledge lk
                        JOIN lesson l ON l.id = lk.lesson_id AND l.status='PUBLISHED'
                        JOIN course c ON c.id = l.course_id
                        WHERE lk.knowledge_point_id=?
                        ORDER BY l.id LIMIT 2
                        """,
                        kpId);
                List<Map<String, Object>> problems = jdbcTemplate.queryForList(
                        """
                        SELECT p.id, p.slug, p.title FROM problem_knowledge pk
                        JOIN problem p ON p.id = pk.problem_id AND p.status='PUBLISHED'
                        WHERE pk.knowledge_point_id=?
                        ORDER BY p.id LIMIT 2
                        """,
                        kpId);
                out.add(TrainingLink.builder()
                        .skill(skill)
                        .knowledgeCode(String.valueOf(kp.get("code")))
                        .knowledgeName(String.valueOf(kp.get("name")))
                        .lessons(lessons.stream().map(m -> Map.of(
                                "courseSlug", String.valueOf(m.get("course_slug")),
                                "lessonSlug", String.valueOf(m.get("lesson_slug")),
                                "title", String.valueOf(m.get("title")))).toList())
                        .problems(problems.stream().map(m -> {
                            Map<String, Object> row = new LinkedHashMap<>();
                            row.put("id", ((Number) m.get("id")).longValue());
                            row.put("slug", String.valueOf(m.get("slug")));
                            row.put("title", String.valueOf(m.get("title")));
                            return row;
                        }).toList())
                        .build());
            }
        }
        return out;
    }

    private JsonNode validate(String raw) throws Exception {
        String t = raw == null ? "" : raw.trim();
        if (t.startsWith("```")) {
            int start = t.indexOf('{');
            int end = t.lastIndexOf('}');
            if (start >= 0 && end > start) {
                t = t.substring(start, end + 1);
            }
        }
        JsonNode node = objectMapper.readTree(t);
        if (!node.isObject() || !node.has("score") || !node.has("gaps")) {
            throw new IllegalArgumentException("schema incomplete");
        }
        return node;
    }

    private JsonNode templateAnalysis(ResumeJdService.MatchResult base, String jd, String resume) {
        ObjectNode n = objectMapper.createObjectNode();
        n.put("score", base.getScore());
        n.put("summary", "基于关键词重叠的模板增强结果（未调用真实模型）。");
        ArrayNode strengths = n.putArray("strengths");
        ArrayNode gaps = n.putArray("gaps");
        ArrayNode skillGaps = n.putArray("skillGaps");
        ArrayNode hints = n.putArray("trainingHints");
        try {
            JsonNode kw = objectMapper.readTree(base.getSummaryJson() == null ? "{}" : base.getSummaryJson());
            for (JsonNode m : kw.path("matchedKeywords")) {
                if (m.isTextual()) {
                    strengths.add("命中关键词：" + m.asText());
                }
            }
        } catch (Exception ignored) {
            /* ignore */
        }
        for (String token : List.of("redis", "kafka", "mysql", "spring", "docker", "kubernetes", "jvm")) {
            boolean inJd = jd != null && jd.toLowerCase(Locale.ROOT).contains(token);
            boolean inResume = resume != null && resume.toLowerCase(Locale.ROOT).contains(token);
            if (inJd && !inResume) {
                gaps.add("JD 提到 " + token + "，简历未见明确表述");
                skillGaps.add(token);
            }
        }
        if (gaps.isEmpty()) {
            gaps.add("信息不足或关键词已较覆盖；建议补充项目量化结果");
        }
        hints.add("针对 gaps 中的技能，优先补一节学习站课程并做 1～2 道相关题");
        hints.add("用 STAR 改写项目经历，对齐 JD 中的职责动词");
        return n;
    }

    private static String clip(String s, int max) {
        if (s == null) {
            return "";
        }
        return s.length() <= max ? s : s.substring(0, max);
    }

    @Data
    @Builder
    public static class DeepMatchResult {
        private Long matchId;
        private Long resumeId;
        private Long jdId;
        private int score;
        private int keywordScore;
        private boolean templateResult;
        private String summaryJson;
        private JsonNode analysis;
        private List<TrainingLink> trainingLinks;
    }

    @Data
    @Builder
    public static class TrainingLink {
        private String skill;
        private String knowledgeCode;
        private String knowledgeName;
        private List<Map<String, String>> lessons;
        private List<Map<String, Object>> problems;
    }
}
