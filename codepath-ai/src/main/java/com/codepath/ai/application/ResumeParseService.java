package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.ai.infrastructure.TemplateLlmProvider;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * 简历解析：JSON Schema 校验，失败最多重试 2 次，仍失败则模板结果。
 */
@Service
@RequiredArgsConstructor
public class ResumeParseService {

    private final JdbcTemplate jdbcTemplate;
    private final List<LlmProvider> providers;
    private final TemplateLlmProvider templateLlmProvider;
    private final ObjectMapper objectMapper;
    private final AiCallLogService aiCallLogService;

    public ParseResult parse(Long userId, Long resumeId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        Map<String, Object> row = jdbcTemplate.query(
                "SELECT id, title, content_text, parsed_json FROM user_resume WHERE id=? AND user_id=?",
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "简历不存在");
                    }
                    return Map.of(
                            "id", rs.getLong("id"),
                            "title", rs.getString("title"),
                            "content", rs.getString("content_text"),
                            "parsed", rs.getString("parsed_json") == null ? "" : rs.getString("parsed_json"));
                },
                resumeId, userId);

        String system = """
                你是简历结构化解析器。只输出一个 JSON 对象（不要 Markdown 代码块），字段：
                summary（字符串，一句话摘要）,
                skills（字符串数组）,
                experiences（对象数组，项含 company, title, period, highlights 字符串数组）,
                education（对象数组，项含 school, degree, period）,
                strengths（字符串数组）,
                gaps（字符串数组，相对常见 Java 后端校招要求的缺口）.
                不得推断性别年龄等个人属性；信息不足时用空数组。
                """;
        String userPrompt = "简历标题：" + row.get("title") + "\n\n正文：\n" + row.get("content");

        LlmProvider provider = providers.stream()
                .filter(p -> !"template".equals(p.name()))
                .findFirst()
                .orElse(templateLlmProvider);
        boolean template = "template".equals(provider.name());
        JsonNode node = null;
        String traceId = aiCallLogService.newTraceId();

        for (int attempt = 0; attempt < 3 && !template; attempt++) {
            long t0 = System.currentTimeMillis();
            try {
                String raw = provider.complete(system, userPrompt);
                node = validate(raw);
                aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                        .traceId(traceId)
                        .userId(userId)
                        .sessionId(null)
                        .scene("resume_parse")
                        .provider(provider.name())
                        .model(provider.name())
                        .templateVersion("resume-v1")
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
                        .scene("resume_parse")
                        .provider(provider.name())
                        .model(provider.name())
                        .templateVersion("resume-v1")
                        .latencyMs((int) (System.currentTimeMillis() - t0))
                        .success(false)
                        .schemaOk(false)
                        .degraded(false)
                        .errorMessage(ex.getMessage())
                        .build());
            }
        }
        if (node == null) {
            node = templateParse(String.valueOf(row.get("content")));
            template = true;
        }

        String json;
        try {
            json = objectMapper.writerWithDefaultPrettyPrinter().writeValueAsString(node);
        } catch (Exception e) {
            throw new BizException(ErrorCode.BAD_REQUEST, "序列化失败");
        }
        jdbcTemplate.update(
                "UPDATE user_resume SET parsed_json=?, parse_template=?, updated_at=? WHERE id=? AND user_id=?",
                json, template, LocalDateTime.now(), resumeId, userId);

        return ParseResult.builder()
                .resumeId(resumeId)
                .templateResult(template)
                .parsedJson(json)
                .build();
    }

    private JsonNode validate(String raw) throws Exception {
        JsonNode node = objectMapper.readTree(ReportSchemaValidator.stripCodeFence(raw));
        if (!node.path("summary").isTextual() && !node.path("summary").isMissingNode()) {
            // allow missing then fill
        }
        if (!node.has("skills") || !node.get("skills").isArray()) {
            throw new IllegalArgumentException("skills 必须为数组");
        }
        if (!node.has("experiences") || !node.get("experiences").isArray()) {
            throw new IllegalArgumentException("experiences 必须为数组");
        }
        if (!node.has("education") || !node.get("education").isArray()) {
            throw new IllegalArgumentException("education 必须为数组");
        }
        if (!node.has("strengths") || !node.get("strengths").isArray()) {
            throw new IllegalArgumentException("strengths 必须为数组");
        }
        if (!node.has("gaps") || !node.get("gaps").isArray()) {
            throw new IllegalArgumentException("gaps 必须为数组");
        }
        if (!node.has("summary") || node.path("summary").asText("").isBlank()) {
            ((ObjectNode) node).put("summary", "结构化摘要待补充");
        }
        return node;
    }

    private JsonNode templateParse(String content) {
        ObjectNode root = objectMapper.createObjectNode();
        root.put("summary", "模板解析：从正文提取关键词（模型不可用或校验失败）");
        ArrayNode skills = root.putArray("skills");
        for (String kw : List.of("Java", "Spring", "MySQL", "Redis", "Docker", "HTTP")) {
            if (content != null && content.toLowerCase().contains(kw.toLowerCase())) {
                skills.add(kw);
            }
        }
        if (skills.isEmpty()) {
            skills.add("待补充");
        }
        root.putArray("experiences");
        root.putArray("education");
        root.putArray("strengths").add("已沉淀可检索文本简历");
        root.putArray("gaps").add("建议补充量化项目结果与中间件实战细节");
        return root;
    }

    @Data
    @Builder
    public static class ParseResult {
        private Long resumeId;
        private boolean templateResult;
        private String parsedJson;
    }
}
