package com.codepath.ai.application;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.stereotype.Component;

/**
 * 面试报告 JSON Schema 校验（README：失败最多重试 2 次）。
 */
@Component
public class ReportSchemaValidator {

    private final ObjectMapper objectMapper;

    public ReportSchemaValidator(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    public JsonNode parseAndValidate(String raw) throws Exception {
        JsonNode node = objectMapper.readTree(stripCodeFence(raw));
        requireNumber(node, "totalScore");
        requireNumber(node, "techScore");
        requireNumber(node, "depthScore");
        requireNumber(node, "followupScore");
        requireNumber(node, "structureScore");
        if (!node.path("evidence").isArray() && !node.path("evidence").isTextual()) {
            throw new IllegalArgumentException("evidence 必须存在");
        }
        if (!node.path("suggestions").isArray() && !node.path("suggestions").isTextual()) {
            throw new IllegalArgumentException("suggestions 必须存在");
        }
        return node;
    }

    private static void requireNumber(JsonNode node, String field) {
        JsonNode v = node.path(field);
        if (!v.isNumber() && !v.isIntegralNumber() && !v.isFloatingPointNumber()) {
            // 允许字符串数字
            if (!v.isTextual() || v.asText().isBlank()) {
                throw new IllegalArgumentException("缺少数值字段: " + field);
            }
            Double.parseDouble(v.asText());
        }
    }

    /** 兼容模型偶发的 ```json ... ``` 包裹 */
    static String stripCodeFence(String raw) {
        if (raw == null) {
            return "";
        }
        String s = raw.trim();
        if (!s.startsWith("```")) {
            return s;
        }
        int firstNl = s.indexOf('\n');
        if (firstNl > 0) {
            s = s.substring(firstNl + 1);
        }
        int fence = s.lastIndexOf("```");
        if (fence >= 0) {
            s = s.substring(0, fence);
        }
        return s.trim();
    }
}
