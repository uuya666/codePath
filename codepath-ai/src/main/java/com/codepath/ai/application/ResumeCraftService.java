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
    private final AiRuntimeSettings aiRuntimeSettings;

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
                contentText（字符串，完整纯文本简历；用【章节名】分段，章节顺序：
                联系与意向、个人优势、教育经历、专业技能、项目经历、实习经历、荣誉证书）,
                missing（字符串数组，用户未提供、需手动补的字段路径或中文名，最多 12 条）,
                tips（字符串数组，给求职者的补充建议，最多 6 条）.
                硬性规则：
                1) 不得编造公司、学校、证书或量化数字；不足处写「待补充」并列入 missing；
                2) 不得推断性别/年龄等敏感属性（用户未提供则不要写）；
                3) 专业技能写成「类别：内容」行；单条 bullet ≤60 字；整份尽量一页；
                4) 语气与 style 一致；面向中国互联网技术岗；专有名词保留原文大小写。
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
                contentText（字符串，优化后的完整纯文本简历，保持【章节名】分段）,
                changes（字符串数组，改动摘要，最多 8 条）,
                changeDetails（对象数组，最多 8 条；每项 path/before/after/reason，供前端逐条回退）,
                missing（字符串数组，仍待用户补充的项，最多 12 条）,
                tips（字符串数组，后续可改进点，最多 6 条）.
                硬性规则：
                1) 保留事实，不编造经历与数据；量化缺失写「待补充数字」并列入 missing；
                2) 改写幅度不超过语义范围；changeDetails.before 必须来自原稿原文片段；
                3) 按 focus 侧重；有 JD 则对齐关键词，禁止堆砌无关词；
                4) 不得推断敏感属性；单条 bullet ≤60 字。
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
                contentText（字符串，润色后的完整纯文本简历，保持【章节名】分段）,
                changes（字符串数组，措辞/结构调整说明，最多 8 条）,
                changeDetails（对象数组，最多 8 条；每项 path/before/after/reason）,
                missing（字符串数组，最多 12 条）,
                tips（字符串数组，排版与投递建议，最多 6 条）.
                硬性规则：
                1) 只做表达与结构包装，不改变事实、不新增虚假项目或数字；
                2) 按 style 与 length 调整语气与篇幅；bullet 用成果导向动词开头；
                3) changeDetails.before 取自原稿；不得推断敏感属性。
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
                this::validatePolish,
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
        String modelName = configuredModelName(templateOnly);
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
                        .model(modelName)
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
                        .model(modelName)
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
        List<String> missing = readStringArray(node.path("missing"));
        List<ChangeDetail> details = readChangeDetails(node.path("changeDetails"));
        String title = node.path("title").asText("未命名简历");
        String content = node.path("contentText").asText("");
        String traceId = node.path("traceId").asText(null);
        boolean degraded = templateResult || node.path("_template").asBoolean(false);
        if (missing.isEmpty()) {
            missing = inferMissing(content);
        }
        return CraftResult.builder()
                .resumeId(resumeId)
                .title(title)
                .contentText(content)
                .changes(changes)
                .changeDetails(details)
                .missing(missing)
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
        requireArray(node, "changeDetails");
        requireArray(node, "tips");
        return node;
    }

    private JsonNode validatePolish(String raw) throws Exception {
        JsonNode node = objectMapper.readTree(ReportSchemaValidator.stripCodeFence(raw));
        requireText(node, "title");
        requireText(node, "contentText");
        requireArray(node, "changes");
        requireArray(node, "changeDetails");
        requireArray(node, "tips");
        return node;
    }

    private String configuredModelName(boolean templateOnly) {
        if (templateOnly) return "template";
        try {
            String model = aiRuntimeSettings.snapshot().model();
            return StringUtils.hasText(model) ? model : "unknown";
        } catch (Exception ex) {
            return "unknown";
        }
    }

    private static List<ChangeDetail> readChangeDetails(JsonNode node) {
        List<ChangeDetail> out = new ArrayList<>();
        if (node == null || !node.isArray()) return out;
        for (JsonNode n : node) {
            if (n == null || !n.isObject()) continue;
            String before = n.path("before").asText("");
            String after = n.path("after").asText("");
            if (before.isBlank() && after.isBlank()) continue;
            out.add(ChangeDetail.builder()
                    .path(n.path("path").asText("contentText"))
                    .before(before)
                    .after(after)
                    .reason(n.path("reason").asText(""))
                    .build());
        }
        return out;
    }

    private static List<String> inferMissing(String content) {
        List<String> missing = new ArrayList<>();
        if (content == null) content = "";
        if (content.contains("待补充")) missing.add("含「待补充」占位");
        if (!content.contains("【个人优势】") && !content.contains("个人优势")) missing.add("个人优势");
        if (!content.contains("【教育经历】") && !content.contains("教育经历")) missing.add("教育经历");
        if (!content.contains("【专业技能】") && !content.contains("专业技能") && !content.contains("【技能】")) {
            missing.add("专业技能");
        }
        if (!content.contains("【项目经历】") && !content.contains("项目经历")) missing.add("项目经历");
        return missing;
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
                【联系与意向】
                求职意向：%s｜工作年限：%s｜风格：%s

                【个人优势】
                - 面向「%s」方向；熟悉 %s。
                - （模板生成：请用真实项目与量化结果替换「待补充」。）

                【教育经历】
                %s

                【专业技能】
                综合：%s

                【项目经历】
                - %s
                - 待补充：职责、技术栈、个人贡献、结果指标

                【荣誉证书】
                - 待补充：证书 / 获奖 / 开源
                """.formatted(role, years, tone, role, skillLine, education, skillLine, highlights);
        root.put("contentText", body.trim());
        ArrayNode missing = root.putArray("missing");
        if (!StringUtils.hasText(education) || education.contains("待补充")) missing.add("教育经历");
        if (!StringUtils.hasText(highlights) || highlights.contains("待补充")) missing.add("项目经历量化结果");
        missing.add("联系方式（电话/邮箱）");
        ArrayNode tips = root.putArray("tips");
        tips.add("模板结果：配置可用模型后可获得更贴合 JD 的正文");
        tips.add("每段经历补上可验证的结果数字（QPS、耗时、成本等）");
        tips.add("技能区按岗位关键词排序，删除无关技术");
        tips.add("包装只改措辞，投递前务必替换所有「待补充」");
        return root;
    }

    private JsonNode templateOptimize(ResumeRow resume, String focus, String jdSnippet) {
        ObjectNode root = objectMapper.createObjectNode();
        root.put("title", resume.title() + " · 优化稿（模板）");
        String content = resume.content().trim();
        StringBuilder sb = new StringBuilder();
        sb.append(content);
        if (!content.contains("【改写清单】")) {
            sb.append("\n\n【改写清单 · ").append(focus).append("】\n");
            sb.append("- 将职责描述改为「动作 + 场景 + 结果」\n");
            sb.append("- 补充待量化指标（延迟 / 吞吐 / 成本 / 人数）\n");
            sb.append("- 删除空泛形容词，保留可验证事实\n");
            if (StringUtils.hasText(jdSnippet)) {
                sb.append("- 对齐 JD 关键词：").append(extractKeywords(jdSnippet)).append('\n');
            }
        }
        root.put("contentText", sb.toString().trim());
        ArrayNode changes = root.putArray("changes");
        changes.add("模板降级：文末追加了 " + focus + " 改写清单（未改写原稿事实）");
        ArrayNode details = root.putArray("changeDetails");
        ObjectNode d0 = details.addObject();
        d0.put("path", "appendix.checklist");
        d0.put("before", "");
        d0.put("after", "追加「改写清单 · " + focus + "」");
        d0.put("reason", "模型不可用时的可执行提示，不改变事实");
        ArrayNode missing = root.putArray("missing");
        for (String m : inferMissing(content)) missing.add(m);
        missing.add("项目成果量化指标（metric）");
        ArrayNode tips = root.putArray("tips");
        tips.add("配置模型后可自动改写 bullet 并给出可回退的 changeDetails");
        tips.add("优先改与目标岗位重合度最高的 3 段经历");
        return root;
    }

    private JsonNode templatePolish(ResumeRow resume, String style, String length) {
        ObjectNode root = objectMapper.createObjectNode();
        root.put("title", resume.title() + " · 包装稿（模板）");
        String content = resume.content().trim();
        String polished = content
                .replace("\r\n", "\n")
                .replaceAll("(?m)^[\\-•]\\s*", "· ");
        if ("short".equals(length) && polished.length() > 1200) {
            polished = polished.substring(0, 1200) + "\n…（模板已截断，请人工精简）";
        }
        root.put("contentText", polished);
        ArrayNode changes = root.putArray("changes");
        changes.add("统一列表符号为「·」");
        changes.add("风格=" + style + "，篇幅=" + length + "（模板包装，未新增事实）");
        ArrayNode details = root.putArray("changeDetails");
        ObjectNode d0 = details.addObject();
        d0.put("path", "contentText.bullets");
        d0.put("before", "- / • 列表前缀");
        d0.put("after", "· 统一前缀");
        d0.put("reason", "版式统一，便于 A4 导出");
        ArrayNode missing = root.putArray("missing");
        for (String m : inferMissing(polished)) missing.add(m);
        ArrayNode tips = root.putArray("tips");
        tips.add("一页纸优先：教育与早期经历可压缩到两行");
        tips.add("摘要控制在 3 行内，突出岗位匹配点");
        tips.add("包装不做事实生成，请人工核对数字与公司名");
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
            case "metric", "metrics", "量化", "量化成果", "量化结果" -> "量化结果";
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
    public static class ChangeDetail {
        private String path;
        private String before;
        private String after;
        private String reason;
    }

    @Data
    @Builder
    public static class CraftResult {
        private Long resumeId;
        private String title;
        private String contentText;
        private List<String> changes;
        private List<ChangeDetail> changeDetails;
        private List<String> missing;
        private List<String> tips;
        private boolean templateResult;
        private String traceId;
    }
}
