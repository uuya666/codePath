package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.content.application.ProjectCampService;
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
import java.util.List;
import java.util.Locale;

/**
 * AI 生成项目集训营：从目标/岗位生成阶段与任务，并落库为个人营。
 */
@Service
@RequiredArgsConstructor
public class ProjectCampCraftService {

    private final JdbcTemplate jdbcTemplate;
    private final LlmProviderRouter llmProviderRouter;
    private final ObjectMapper objectMapper;
    private final AiCallLogService aiCallLogService;
    private final ProjectCampService projectCampService;

    public GenerateResult generate(Long userId, GenerateRequest req) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (req == null || !StringUtils.hasText(req.getGoal())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请填写项目目标");
        }

        List<String> problems = loadProblemCatalog();
        List<String> lessons = loadLessonCatalog();
        String difficulty = normalizeDifficulty(req.getDifficulty());
        String focus = StringUtils.hasText(req.getFocus()) ? req.getFocus().trim() : "综合实践";
        int hours = req.getEstimatedHours() == null ? 10 : Math.max(2, Math.min(40, req.getEstimatedHours()));
        String role = StringUtils.hasText(req.getTargetRole()) ? req.getTargetRole().trim() : "通用技术岗";

        String system = """
                你是编程学习路径设计师。只输出一个 JSON 对象（不要 Markdown 代码块），字段：
                title（字符串）,
                summary（字符串，不超过 120 字）,
                difficulty（EASY|MEDIUM|HARD）,
                category（basics|algorithm|backend|frontend|general 之一）,
                estimatedHours（整数）,
                tips（字符串数组，最多 5 条建议）,
                stages（对象数组，1~4 项；每项含 title, summary, tasks）.
                tasks 每项字段：title, taskType（PROBLEM|LESSON|GUIDE）, problemSlug（可选）,
                courseSlug（可选）, lessonSlug（可选）, guideMd（可选）, required（布尔）.
                硬性规则：
                1) PROBLEM 的 problemSlug 必须从「可用题目」列表中选择，禁止编造；
                2) LESSON 的 courseSlug/lessonSlug 必须从「可用章节」列表中选择，禁止编造；
                3) 每个阶段至少 1 个任务；全营至少 2 个 PROBLEM（若题库不足则能选尽选）；
                4) 最后一阶段建议含 1 个 GUIDE 复盘；
                5) 不得编造不存在的公司项目或虚假数据。
                """;

        String userPrompt = """
                学员目标：%s
                目标岗位：%s
                期望难度：%s
                侧重点：%s
                期望时长（小时）：%d

                可用题目（slug | 标题 | 难度）：
                %s

                可用章节（courseSlug/lessonSlug | 标题）：
                %s
                """.formatted(
                req.getGoal().trim(),
                role,
                difficulty,
                focus,
                hours,
                problems.isEmpty() ? "（暂无）" : String.join("\n", problems),
                lessons.isEmpty() ? "（暂无）" : String.join("\n", lessons));

        boolean[] degraded = {false};
        JsonNode node = runLlm(
                userId,
                "camp_generate",
                "camp-generate-v1",
                system,
                userPrompt,
                this::validateCamp,
                () -> {
                    degraded[0] = true;
                    return templateCamp(req.getGoal().trim(), role, difficulty, focus, hours, problems, lessons);
                });
        if (node.path("_template").asBoolean(false)) {
            degraded[0] = true;
        }

        ProjectCampService.CampDraft draft = toDraft(node, req.getGoal().trim());
        ProjectCampService.CampDetail camp = projectCampService.createOwnedCamp(userId, draft, degraded[0]);

        return GenerateResult.builder()
                .camp(camp)
                .tips(readStringArray(node.path("tips")))
                .templateResult(degraded[0])
                .traceId(node.path("traceId").asText(null))
                .build();
    }

    private ProjectCampService.CampDraft toDraft(JsonNode node, String goalFallback) {
        List<ProjectCampService.StageDraft> stages = new ArrayList<>();
        JsonNode stagesNode = node.path("stages");
        if (stagesNode.isArray()) {
            for (JsonNode s : stagesNode) {
                List<ProjectCampService.TaskDraft> tasks = new ArrayList<>();
                JsonNode tasksNode = s.path("tasks");
                if (tasksNode.isArray()) {
                    for (JsonNode t : tasksNode) {
                        tasks.add(ProjectCampService.TaskDraft.builder()
                                .title(t.path("title").asText("未命名任务"))
                                .taskType(t.path("taskType").asText("GUIDE"))
                                .problemSlug(textOrNull(t, "problemSlug"))
                                .courseSlug(textOrNull(t, "courseSlug"))
                                .lessonSlug(textOrNull(t, "lessonSlug"))
                                .guideMd(textOrNull(t, "guideMd"))
                                .required(!t.has("required") || t.path("required").asBoolean(true))
                                .build());
                    }
                }
                stages.add(ProjectCampService.StageDraft.builder()
                        .title(s.path("title").asText("阶段"))
                        .summary(s.path("summary").asText(""))
                        .tasks(tasks)
                        .build());
            }
        }
        return ProjectCampService.CampDraft.builder()
                .slugHint(node.path("title").asText(goalFallback))
                .title(node.path("title").asText(goalFallback + " · 集训营"))
                .summary(node.path("summary").asText("围绕「" + goalFallback + "」的个性化项目路径"))
                .difficulty(node.path("difficulty").asText("MEDIUM"))
                .category(node.path("category").asText("general"))
                .estimatedHours(node.path("estimatedHours").asInt(10))
                .stages(stages)
                .build();
    }

    private JsonNode validateCamp(String raw) throws Exception {
        JsonNode node = objectMapper.readTree(ReportSchemaValidator.stripCodeFence(raw));
        if (!node.path("title").isTextual() || node.path("title").asText("").isBlank()) {
            throw new IllegalArgumentException("title 必填");
        }
        if (!node.has("stages") || !node.get("stages").isArray() || node.get("stages").isEmpty()) {
            throw new IllegalArgumentException("stages 不能为空");
        }
        for (JsonNode s : node.get("stages")) {
            if (!s.path("title").isTextual() || s.path("title").asText("").isBlank()) {
                throw new IllegalArgumentException("stage.title 必填");
            }
            if (!s.has("tasks") || !s.get("tasks").isArray() || s.get("tasks").isEmpty()) {
                throw new IllegalArgumentException("stage.tasks 不能为空");
            }
        }
        return node;
    }

    private JsonNode templateCamp(
            String goal,
            String role,
            String difficulty,
            String focus,
            int hours,
            List<String> problems,
            List<String> lessons) {
        ObjectNode root = objectMapper.createObjectNode();
        root.put("title", clip(goal, 40) + " · 项目集训营");
        root.put("summary", "模板生成：围绕「" + clip(goal, 60) + "」与岗位「" + role + "」组装可用题目/章节。侧重：" + focus);
        root.put("difficulty", difficulty);
        root.put("category", guessCategory(focus, role));
        root.put("estimatedHours", hours);
        ArrayNode tips = root.putArray("tips");
        tips.add("当前为模板降级结果；配置可用模型后可生成更贴合目标的阶段划分");
        tips.add("请按阶段顺序完成刷题；AC 会自动计入进度");

        ArrayNode stages = root.putArray("stages");
        ObjectNode s1 = stages.addObject();
        s1.put("title", "知识铺垫");
        s1.put("summary", "先阅读相关章节建立上下文");
        ArrayNode t1 = s1.putArray("tasks");
        int lessonUsed = 0;
        for (String row : lessons) {
            if (lessonUsed >= 2) break;
            String[] parts = row.split(" \\| ", 2);
            String key = parts[0].trim();
            String[] slugs = key.split("/", 2);
            if (slugs.length != 2) continue;
            ObjectNode task = t1.addObject();
            task.put("title", "阅读：" + (parts.length > 1 ? parts[1] : key));
            task.put("taskType", "LESSON");
            task.put("courseSlug", slugs[0]);
            task.put("lessonSlug", slugs[1]);
            task.put("guideMd", "读完后用自己的话概括本节要点");
            task.put("required", lessonUsed == 0);
            lessonUsed++;
        }
        if (lessonUsed == 0) {
            ObjectNode task = t1.addObject();
            task.put("title", "明确本营目标");
            task.put("taskType", "GUIDE");
            task.put("guideMd", "写下你想通过本营掌握的 3 个能力点：" + goal);
            task.put("required", true);
        }

        ObjectNode s2 = stages.addObject();
        s2.put("title", "编码实践");
        s2.put("summary", "用题库题目完成提交闭环");
        ArrayNode t2 = s2.putArray("tasks");
        int problemUsed = 0;
        for (String row : problems) {
            if (problemUsed >= 4) break;
            String[] parts = row.split(" \\| ", 3);
            String slug = parts[0].trim();
            String title = parts.length > 1 ? parts[1].trim() : slug;
            ObjectNode task = t2.addObject();
            task.put("title", title);
            task.put("taskType", "PROBLEM");
            task.put("problemSlug", slug);
            task.put("guideMd", "完成 AC；关注输入输出与边界");
            task.put("required", true);
            problemUsed++;
        }
        if (problemUsed == 0) {
            ObjectNode task = t2.addObject();
            task.put("title", "前往练习沙箱热身");
            task.put("taskType", "GUIDE");
            task.put("guideMd", "题库暂无可用题，先在练习沙箱写一段代码热身，再回来刷题。");
            task.put("required", true);
        }

        ObjectNode s3 = stages.addObject();
        s3.put("title", "复盘收束");
        s3.put("summary", "沉淀可迁移的模板与表达");
        ArrayNode t3 = s3.putArray("tasks");
        ObjectNode guide = t3.addObject();
        guide.put("title", "项目复盘清单");
        guide.put("taskType", "GUIDE");
        guide.put("guideMd", "整理：本题套路、易错点、可写入简历的一句话成果（勿编造数据）。");
        guide.put("required", true);

        return root;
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

    private List<String> loadProblemCatalog() {
        return jdbcTemplate.query(
                """
                SELECT slug, title, difficulty FROM problem
                WHERE status = 'PUBLISHED'
                ORDER BY CASE difficulty WHEN 'EASY' THEN 1 WHEN 'MEDIUM' THEN 2 ELSE 3 END, id
                LIMIT 40
                """,
                (rs, i) -> rs.getString("slug") + " | " + rs.getString("title") + " | " + rs.getString("difficulty"));
    }

    private List<String> loadLessonCatalog() {
        return jdbcTemplate.query(
                """
                SELECT c.slug AS course_slug, l.slug AS lesson_slug, l.title
                FROM lesson l
                JOIN course c ON c.id = l.course_id
                WHERE c.status = 'PUBLISHED'
                ORDER BY c.id, l.sort_order
                LIMIT 40
                """,
                (rs, i) -> rs.getString("course_slug") + "/" + rs.getString("lesson_slug")
                        + " | " + rs.getString("title"));
    }

    private static String normalizeDifficulty(String d) {
        if (d == null) return "MEDIUM";
        String u = d.trim().toUpperCase(Locale.ROOT);
        if (u.contains("EASY") || u.contains("简单")) return "EASY";
        if (u.contains("HARD") || u.contains("困难")) return "HARD";
        return "MEDIUM";
    }

    private static String guessCategory(String focus, String role) {
        String t = (focus + " " + role).toLowerCase(Locale.ROOT);
        if (t.contains("算法") || t.contains("leetcode") || t.contains("笔试")) return "algorithm";
        if (t.contains("前端") || t.contains("vue") || t.contains("react")) return "frontend";
        if (t.contains("后端") || t.contains("java") || t.contains("spring")) return "backend";
        if (t.contains("入门") || t.contains("基础")) return "basics";
        return "general";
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

    private static String textOrNull(JsonNode n, String field) {
        String v = n.path(field).asText(null);
        return StringUtils.hasText(v) ? v.trim() : null;
    }

    private static String clip(String s, int max) {
        if (s == null) return "";
        return s.length() <= max ? s : s.substring(0, max);
    }

    @FunctionalInterface
    private interface Validator {
        JsonNode validate(String raw) throws Exception;
    }

    @Data
    public static class GenerateRequest {
        private String goal;
        private String targetRole;
        private String difficulty;
        private String focus;
        private Integer estimatedHours;
    }

    @Data
    @Builder
    public static class GenerateResult {
        private ProjectCampService.CampDetail camp;
        private List<String> tips;
        private boolean templateResult;
        private String traceId;
    }
}
