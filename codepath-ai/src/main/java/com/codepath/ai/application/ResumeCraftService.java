package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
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
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.stream.Collectors;

/**
 * 简历 AI 生成 / 优化 / 包装润色。模型不可用或 schema 失败时返回模板结果（templateResult=true）。
 */
@Service
@RequiredArgsConstructor
public class ResumeCraftService {

    private final JdbcTemplate jdbcTemplate;
    private final LlmProviderRouter llmProviderRouter;
    private final ObjectMapper objectMapper;
    private final AiCallLogService aiCallLogService;

    public CraftResult generate(Long userId, GenerateRequest req) {
        assertUser(userId);
        if (req == null || !StringUtils.hasText(req.getTargetRole())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "目标岗位必填");
        }
        String jdSnippet = loadJdSnippet(userId, req.getJdId(), req.getJdText());
        String skills = joinList(req.getSkills());
        String highlights = blankTo(req.getHighlights(), "待补充项目亮点");
        String education = blankTo(req.getEducation(), "待补充教育经历");
        String years = blankTo(req.getYears(), "应届 / 1 年以内");
        String tone = normalizeTone(req.getTone());

        String system = """
                你是中文技术简历撰写助手。只输出一个 JSON 对象（不要 Markdown 代码块），字段：
                title（字符串，简历标题）,
                contentText（字符串，完整纯文本简历，使用换行分段，含：个人摘要、技能、项目/经历、教育）,
                tips（字符串数组，给求职者的补充建议，最多 6 条）.
                规则：不得编造不存在的公司、学校、证书或量化数据；信息不足处写「待补充」；
                不得推断性别年龄等敏感属性；语气与 style 一致；面向中国互联网技术岗。
                """;
        String userPrompt = """
                目标岗位：%s
                工作年限：%s
                技能关键词：%s
                项目/经历要点：%s
                教育经历：%s
                语气风格：%s
                参考 JD（可空）：
                %s
                """.formatted(
                req.getTargetRole().trim(),
                years,
                skills.isBlank() ? "待补充" : skills,
                highlights,
                education,
                tone,
                jdSnippet.isBlank() ? "（无）" : jdSnippet);

        boolean[] degraded = {false};
        JsonNode node = runLlm(
                userId,
                "resume_generate",
                "resume-generate-v1",
                system,
                userPrompt,
                this::validateGenerate,
                () -> {
                    degraded[0] = true;
                    return templateGenerate(req.getTargetRole().trim(), years, skills, highlights, education, tone);
                });
        if (node.path("_template").asBoolean(false)) {
            degraded[0] = true;
        }
        return toCraftResult(null, node, degraded[0]);
    }

    public CraftResult optimize(Long userId, OptimizeRequest req) {
        assertUser(userId);
        if (req == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请求体不能为空");
        }
        ResumeRow resume = resolveResume(userId, req.getResumeId(), req.getContent(), req.getTitle());
        String jdSnippet = loadJdSnippet(userId, req.getJdId(), req.getJdText());
        String focus = normalizeFocus(req.getFocus());

        String system = """
                你是技术简历优化顾问。只输出一个 JSON 对象（不要 Markdown 代码块），字段：
                title（字符串）,
                contentText（字符串，优化后的完整纯文本简历）,
                changes（字符串数组，相对原稿的改动说明，最多 8 条）,
                tips（字符串数组，后续可改进点，最多 6 条）.
                规则：保留事实，不编造经历与数据；可改写 bullet、补充 STAR/量化建议（量化处用「待补充数字」）；
                按 focus 侧重；若有 JD 则对齐关键词与职责，但不要堆砌无关词；不得推断敏感属性。
                """;
        String userPrompt = """
                优化侧重：%s
                原标题：%s
                原稿：
                %s

                目标 JD（可空）：
                %s
                """.formatted(focus, resume.title(), resume.content(), jdSnippet.isBlank() ? "（无）" : jdSnippet);

        boolean[] degraded = {false};
        JsonNode node = runLlm(
                userId,
                "resume_optimize",
                "resume-optimize-v1",
                system,
                userPrompt,
                this::validateOptimize,
                () -> {
                    degraded[0] = true;
                    return templateOptimize(resume, focus, jdSnippet);
                });
        if (node.path("_template").asBoolean(false)) {
            degraded[0] = true;
        }
        CraftResult result = toCraftResult(resume.id(), node, degraded[0]);
        return result;
    }

    public CraftResult polish(Long userId, PolishRequest req) {
        assertUser(userId);
        if (req == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请求体不能为空");
        }
        ResumeRow resume = resolveResume(userId, req.getResumeId(), req.getContent(), req.getTitle());
        String style = normalizeStyle(req.getStyle());
        String length = normalizeLength(req.getLength());

        String system = """
                你是技术简历文案包装助手。只输出一个 JSON 对象（不要 Markdown 代码块），字段：
                title（字符串）,
                contentText（字符串，润色后的完整纯文本简历）,
                changes（字符串数组，措辞/结构调整说明，最多 8 条）,
                tips（字符串数组，排版与投递建议，最多 6 条）.
                规则：只做表达与结构包装，不改变事实、不新增虚假项目；
                按 style 与 length 调整语气与篇幅；bullet 用成果导向动词开头；不得推断敏感属性。
                """;
        String userPrompt = """
                包装风格：%s
                篇幅：%s
                原标题：%s
                原稿：
                %s
                """.formatted(style, length, resume.title(), resume.content());

        boolean[] degraded = {false};
        JsonNode node = runLlm(
                userId,
                "resume_polish",
                "resume-polish-v1",
                system,
                userPrompt,
                this::validateOptimize,
                () -> {
                    degraded[0] = true;
                    return templatePolish(resume, style, length);
                });
        if (node.path("_template").asBoolean(false)) {
            degraded[0] = true;
        }
        return toCraftResult(resume.id(), node, degraded[0]);
    }

    private JsonNode runLlm(
            Long userId,
            String scene,
            String templateVersion,
            String system,
            String userPrompt,
            Validator validator,
            java.util.function.Supplier<JsonNode> templateFn) {
        LlmProvider provider = llmProviderRouter.resolve();
        boolean templateOnly = "template".equals(provider.name());
        JsonNode node = null;
        String traceId = aiCallLogService.newTraceId();

        for (int attempt = 0; attempt < 3 && !templateOnly; attempt++) {
            long t0 = System.currentTimeMillis();
            try {
                String raw = provider.complete(system, userPrompt);
                node = validator.validate(raw);
                aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                        .traceId(traceId)
                        .userId(userId)
                        .sessionId(null)
                        .scene(scene)
                        .provider(provider.name())
                        .model(provider.name())
                        .templateVersion(templateVersion)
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
                        .scene(scene)
                        .provider(provider.name())
                        .model(provider.name())
                        .templateVersion(templateVersion)
                        .latencyMs((int) (System.currentTimeMillis() - t0))
                        .success(false)
                        .schemaOk(false)
                        .degraded(false)
                        .errorMessage(ex.getMessage())
                        .build());
            }
        }
        if (node == null) {
            node = templateFn.get();
            if (node instanceof ObjectNode on) {
                on.put("_template", true);
            }
            aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                    .traceId(traceId)
                    .userId(userId)
                    .scene(scene)
                    .provider(templateOnly ? provider.name() : "template_fallback")
                    .model("template")
                    .templateVersion(templateVersion)
                    .latencyMs(0)
                    .success(true)
                    .schemaOk(true)
                    .degraded(true)
                    .build());
        }
        if (node instanceof ObjectNode on) {
            on.put("traceId", traceId);
        }
        return node;
    }

    private CraftResult toCraftResult(Long resumeId, JsonNode node, boolean templateResult) {
        List<String> changes = readStringArray(node.path("changes"));
        List<String> tips = readStringArray(node.path("tips"));
        String title = node.path("title").asText("未命名简历");
        String content = node.path("contentText").asText("");
        String traceId = node.path("traceId").asText(null);
        boolean degraded = templateResult || node.path("_template").asBoolean(false);
        return CraftResult.builder()
                .resumeId(resumeId)
                .title(title)
                .contentText(content)
                .changes(changes)
                .tips(tips)
                .templateResult(degraded)
                .traceId(traceId)
                .build();
    }

    private JsonNode validateGenerate(String raw) throws Exception {
        JsonNode node = objectMapper.readTree(ReportSchemaValidator.stripCodeFence(raw));
        requireText(node, "title");
        requireText(node, "contentText");
        requireArray(node, "tips");
        return node;
    }

    private JsonNode validateOptimize(String raw) throws Exception {
        JsonNode node = objectMapper.readTree(ReportSchemaValidator.stripCodeFence(raw));
        requireText(node, "title");
        requireText(node, "contentText");
        requireArray(node, "changes");
        requireArray(node, "tips");
        return node;
    }

    private void requireText(JsonNode node, String field) {
        if (!node.has(field) || !node.get(field).isTextual() || node.get(field).asText("").isBlank()) {
            throw new IllegalArgumentException(field + " 必须为非空字符串");
        }
    }

    private void requireArray(JsonNode node, String field) {
        if (!node.has(field) || !node.get(field).isArray()) {
            throw new IllegalArgumentException(field + " 必须为数组");
        }
    }

    private JsonNode templateGenerate(
            String role, String years, String skills, String highlights, String education, String tone) {
        ObjectNode root = objectMapper.createObjectNode();
        root.put("title", role + " · 求职简历（模板）");
        String skillLine = skills.isBlank() ? "Java / Spring Boot / MySQL / Redis（待补充）" : skills;
        String body = """
                【个人摘要】
                面向「%s」方向的求职者，工作年限：%s。熟悉 %s。风格：%s。
                （模板生成：请用真实项目与量化结果替换「待补充」。）

                【技能】
                %s

                【项目 / 经历】
                - %s
                - 待补充：职责、技术栈、个人贡献、结果指标

                【教育经历】
                %s

                【其他】
                - 待补充：开源 / 博客 / 证书
                """.formatted(role, years, skillLine, tone, skillLine, highlights, education);
        root.put("contentText", body.trim());
        ArrayNode tips = root.putArray("tips");
        tips.add("模板结果：配置可用模型后可获得更贴合 JD 的正文");
        tips.add("每段经历补上可验证的结果数字（QPS、耗时、成本等）");
        tips.add("技能区按岗位关键词排序，删除无关技术");
        return root;
    }

    private JsonNode templateOptimize(ResumeRow resume, String focus, String jdSnippet) {
        ObjectNode root = objectMapper.createObjectNode();
        root.put("title", resume.title() + " · 优化稿（模板）");
        String content = resume.content().trim();
        StringBuilder sb = new StringBuilder();
        sb.append("【优化说明 · ").append(focus).append("】\n");
        sb.append("以下为模板优化骨架：已保留原稿，并在文首加入可执行改写清单。\n\n");
        if (StringUtils.hasText(jdSnippet)) {
            sb.append("【JD 关键词提示】\n");
            sb.append(extractKeywords(jdSnippet)).append("\n\n");
        }
        sb.append("【改写清单】\n");
        sb.append("- 将职责描述改为「动作 + 场景 + 结果」\n");
        sb.append("- 补充待量化指标（延迟 / 吞吐 / 成本 / 人数）\n");
        sb.append("- 删除空泛形容词，保留可验证事实\n\n");
        sb.append("【原稿正文】\n").append(content);
        root.put("contentText", sb.toString());
        ArrayNode changes = root.putArray("changes");
        changes.add("模板降级：在文首插入了 " + focus + " 改写清单");
        if (StringUtils.hasText(jdSnippet)) {
            changes.add("提取了 JD 关键词供对齐");
        }
        ArrayNode tips = root.putArray("tips");
        tips.add("配置模型后可自动改写 bullet 并给出 diff 级改动");
        tips.add("优先改与目标岗位重合度最高的 3 段经历");
        return root;
    }

    private JsonNode templatePolish(ResumeRow resume, String style, String length) {
        ObjectNode root = objectMapper.createObjectNode();
        root.put("title", resume.title() + " · 包装稿（模板）");
        String content = resume.content().trim();
        String header = "【包装风格：" + style + " · 篇幅：" + length + "】\n"
                + "模板包装：统一小节标题，保留事实，建议投递前再精简一行摘要。\n\n";
        String polished = content
                .replace("\r\n", "\n")
                .replaceAll("(?m)^[\\-•]\\s*", "· ");
        if ("short".equals(length) && polished.length() > 1200) {
            polished = polished.substring(0, 1200) + "\n…（模板已截断，请人工精简）";
        }
        root.put("contentText", header + polished);
        ArrayNode changes = root.putArray("changes");
        changes.add("统一列表符号为「·」");
        changes.add("添加风格/篇幅说明头");
        ArrayNode tips = root.putArray("tips");
        tips.add("一页纸优先：教育与早期经历可压缩到两行");
        tips.add("摘要控制在 3 行内，突出岗位匹配点");
        return root;
    }

    private ResumeRow resolveResume(Long userId, Long resumeId, String content, String title) {
        if (resumeId != null) {
            return jdbcTemplate.query(
                    "SELECT id, title, content_text FROM user_resume WHERE id=? AND user_id=?",
                    rs -> {
                        if (!rs.next()) {
                            throw new BizException(ErrorCode.NOT_FOUND, "简历不存在");
                        }
                        return new ResumeRow(
                                rs.getLong("id"),
                                rs.getString("title"),
                                rs.getString("content_text") == null ? "" : rs.getString("content_text"));
                    },
                    resumeId, userId);
        }
        if (!StringUtils.hasText(content)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请提供 resumeId 或 content");
        }
        return new ResumeRow(null, blankTo(title, "未命名简历"), content.trim());
    }

    private String loadJdSnippet(Long userId, Long jdId, String jdText) {
        if (StringUtils.hasText(jdText)) {
            return clip(jdText.trim(), 4000);
        }
        if (jdId == null) {
            return "";
        }
        return jdbcTemplate.query(
                "SELECT title, content_text FROM user_jd WHERE id=? AND user_id=?",
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "JD 不存在");
                    }
                    String title = rs.getString("title");
                    String body = rs.getString("content_text");
                    return clip(title + "\n" + body, 4000);
                },
                jdId, userId);
    }

    private static String extractKeywords(String jd) {
        return Arrays.stream(jd.toLowerCase(Locale.ROOT).split("[^\\p{IsAlphabetic}\\p{IsDigit}+#./]+"))
                .map(String::trim)
                .filter(t -> t.length() >= 2)
                .distinct()
                .limit(18)
                .collect(Collectors.joining(" · "));
    }

    private static List<String> readStringArray(JsonNode node) {
        List<String> out = new ArrayList<>();
        if (node != null && node.isArray()) {
            for (JsonNode n : node) {
                if (n != null && n.isTextual() && StringUtils.hasText(n.asText())) {
                    out.add(n.asText().trim());
                }
            }
        }
        return out;
    }

    private static String joinList(List<String> items) {
        if (items == null || items.isEmpty()) {
            return "";
        }
        return items.stream()
                .filter(StringUtils::hasText)
                .map(String::trim)
                .collect(Collectors.joining(" / "));
    }

    private static String blankTo(String v, String fallback) {
        return StringUtils.hasText(v) ? v.trim() : fallback;
    }

    private static String clip(String s, int max) {
        if (s == null) {
            return "";
        }
        return s.length() <= max ? s : s.substring(0, max) + "…";
    }

    private static String normalizeTone(String tone) {
        String t = tone == null ? "" : tone.trim().toLowerCase(Locale.ROOT);
        return switch (t) {
            case "campus", "校招", "校招简洁" -> "校招简洁";
            case "pro", "社招", "成果导向" -> "社招成果导向";
            case "en", "english", "英文" -> "英文简洁";
            default -> StringUtils.hasText(tone) ? tone.trim() : "社招成果导向";
        };
    }

    private static String normalizeFocus(String focus) {
        String f = focus == null ? "" : focus.trim().toLowerCase(Locale.ROOT);
        return switch (f) {
            case "star" -> "STAR 叙述";
            case "metrics", "量化" -> "量化结果";
            case "ats" -> "ATS 关键词";
            case "short", "精简" -> "精简篇幅";
            default -> StringUtils.hasText(focus) ? focus.trim() : "STAR + 量化";
        };
    }

    private static String normalizeStyle(String style) {
        return normalizeTone(style);
    }

    private static String normalizeLength(String length) {
        String l = length == null ? "" : length.trim().toLowerCase(Locale.ROOT);
        return switch (l) {
            case "short", "短" -> "short";
            case "long", "长" -> "long";
            default -> "medium";
        };
    }

    private void assertUser(Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
    }

    @FunctionalInterface
    private interface Validator {
        JsonNode validate(String raw) throws Exception;
    }

    private record ResumeRow(Long id, String title, String content) {}

    @Data
    public static class GenerateRequest {
        private String targetRole;
        private String years;
        private List<String> skills;
        private String highlights;
        private String education;
        private String tone;
        private Long jdId;
        private String jdText;
    }

    @Data
    public static class OptimizeRequest {
        private Long resumeId;
        private String title;
        private String content;
        private Long jdId;
        private String jdText;
        private String focus;
    }

    @Data
    public static class PolishRequest {
        private Long resumeId;
        private String title;
        private String content;
        private String style;
        private String length;
    }

    @Data
    @Builder
    public static class CraftResult {
        private Long resumeId;
        private String title;
        private String contentText;
        private List<String> changes;
        private List<String> tips;
        private boolean templateResult;
        private String traceId;
    }
}
