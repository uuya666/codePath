package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.content.application.ProjectCampScaffoldService;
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
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * AI 生成项目集训营：先校验/澄清，再预览完整方案，确认后落库；支持按意见修订。
 * 兼容旧客户端：action 为空时等同 CREATE（直接生成并创建）。
 */
@Service
@RequiredArgsConstructor
public class ProjectCampCraftService {

    public static final String ACTION_PREVIEW = "PREVIEW";
    public static final String ACTION_CREATE = "CREATE";
    public static final String ACTION_REVISE = "REVISE";

    public static final String STATUS_NEED_CLARIFICATION = "NEED_CLARIFICATION";
    public static final String STATUS_CONFLICT = "CONFLICT";
    public static final String STATUS_PREVIEW = "PREVIEW";
    public static final String STATUS_CREATED = "CREATED";

    private static final Set<String> VALID_ACTIONS = Set.of(ACTION_PREVIEW, ACTION_CREATE, ACTION_REVISE);
    private static final Set<String> VALID_CATEGORIES = Set.of(
            "erp", "wms", "ai-service", "o2o", "crm", "backend", "frontend", "basics", "algorithm", "general");

    private final JdbcTemplate jdbcTemplate;
    private final LlmProviderRouter llmProviderRouter;
    private final ObjectMapper objectMapper;
    private final AiCallLogService aiCallLogService;
    private final AiRuntimeSettings aiRuntimeSettings;
    private final ProjectCampService projectCampService;
    private final com.codepath.content.application.ProjectCampAssetService projectCampAssetService;
    private final ProjectCampScaffoldService projectCampScaffoldService;

    public GenerateResult generate(Long userId, GenerateRequest req) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (req == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请求体不能为空");
        }

        String action = normalizeAction(req.getAction());
        InputGate gate = gateInputs(req);
        if (!gate.conflicts().isEmpty()) {
            return GenerateResult.builder()
                    .status(STATUS_CONFLICT)
                    .conflicts(gate.conflicts())
                    .tips(List.of(
                            "请先消除冲突后再生成。",
                            "路径 A：压缩范围到可交付（砍 P0 / 改 Demo / 降低难度）。",
                            "路径 B：延长工期或增加人力后再生成（个人营仍建议 ≤40h）。"))
                    .build();
        }
        if (!gate.questions().isEmpty() && !Boolean.TRUE.equals(req.getSkipClarification())) {
            boolean answersCovered = answersCover(gate.questions(), req.getClarificationAnswers());
            if (!answersCovered && (ACTION_PREVIEW.equals(action) || ACTION_CREATE.equals(action) || ACTION_REVISE.equals(action))) {
                // CREATE 旧路径：若信息严重不足也先澄清；除非 skipClarification
                if (!(ACTION_CREATE.equals(action) && !StringUtils.hasText(req.getAction()))) {
                    return GenerateResult.builder()
                            .status(STATUS_NEED_CLARIFICATION)
                            .questions(gate.questions())
                            .tips(List.of("补全下列信息后再预览方案；也可勾选「按默认假设继续」跳过澄清。"))
                            .build();
                }
            }
        }

        List<String> problems = loadProblemCatalog();
        List<String> lessons = loadLessonCatalog();
        String difficulty = normalizeDifficulty(req.getDifficulty());
        String focus = StringUtils.hasText(req.getFocus()) ? req.getFocus().trim() : "综合实践";
        int hours = req.getEstimatedHours() == null ? 10 : Math.max(2, Math.min(40, req.getEstimatedHours()));
        String role = resolveRole(req, gate);
        String goal = req.getGoal() == null ? "" : req.getGoal().trim();
        String coreFeatures = textOrEmpty(req.getCoreFeatures());
        String constraints = textOrEmpty(req.getConstraints());
        String preferences = textOrEmpty(req.getPreferences());
        String industry = textOrEmpty(req.getIndustry());
        String painPoints = textOrEmpty(req.getPainPoints());
        String deliveryScope = textOrEmpty(req.getDeliveryScope());
        String answersBlock = formatAnswers(req.getClarificationAnswers());

        if (ACTION_REVISE.equals(action) && !StringUtils.hasText(req.getRevisionNotes())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "修订时请填写修改意见（revisionNotes）");
        }
        if (ACTION_REVISE.equals(action) && !StringUtils.hasText(req.getPreviousPlanJson())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "修订时需要上一版方案（previousPlanJson）");
        }

        // CREATE：若带了已确认方案，直接落库，不再调模型。
        // 信任边界：confirmedPlanJson 由客户端回传，因此不信任其中的 templateResult，
        // 一律以方案自身的 _template 标记（服务端生成时写入）为准。
        if (ACTION_CREATE.equals(action) && StringUtils.hasText(req.getConfirmedPlanJson())) {
            JsonNode plan = parsePlanJson(req.getConfirmedPlanJson());
            boolean templateResult = plan.path("_template").asBoolean(false);
            return persistPlan(userId, plan, goal, templateResult);
        }

        boolean[] degraded = {false};
        JsonNode node = runLlm(
                userId,
                ACTION_REVISE.equals(action) ? "camp_revise" : "camp_generate",
                ACTION_REVISE.equals(action) ? "camp-revise-v2" : "camp-generate-v3",
                buildSystemPrompt(),
                buildUserPrompt(action, goal, role, difficulty, focus, hours,
                        industry, painPoints, deliveryScope,
                        coreFeatures, constraints, preferences, answersBlock,
                        req.getRevisionNotes(), req.getPreviousPlanJson(),
                        problems, lessons),
                this::validatePlan,
                () -> {
                    degraded[0] = true;
                    return templatePlan(goal, role, difficulty, focus, hours,
                            industry, painPoints, deliveryScope,
                            coreFeatures, constraints, preferences, problems, lessons);
                });
        if (node.path("_template").asBoolean(false)) {
            degraded[0] = true;
        }

        if (ACTION_PREVIEW.equals(action) || ACTION_REVISE.equals(action)) {
            ProjectPlanPreview preview = toPreview(node);
            return GenerateResult.builder()
                    .status(STATUS_PREVIEW)
                    .preview(preview)
                    .planJson(writePlanJson(node))
                    .tips(mergeTips(readStringArray(node.path("tips")), degraded[0]))
                    .templateResult(degraded[0])
                    .traceId(node.path("traceId").asText(null))
                    .build();
        }

        return persistPlan(userId, node, goal, degraded[0]);
    }

    private GenerateResult persistPlan(Long userId, JsonNode node, String goalFallback, boolean templateResult) {
        ProjectCampService.CampDraft draft = toDraft(node, goalFallback);
        injectPlanGuide(draft, node);
        ProjectCampService.CampDetail camp = projectCampService.createOwnedCamp(userId, draft, templateResult);
        projectCampAssetService.ensureDefaults(camp);
        List<String> tips = mergeTips(readStringArray(node.path("tips")), templateResult);
        if (camp.getWarnings() != null && !camp.getWarnings().isEmpty()) {
            tips = new ArrayList<>(tips);
            tips.add("有 " + camp.getWarnings().size() + " 项题目/课时不可用，已降级为说明任务");
            for (String w : camp.getWarnings()) {
                if (tips.size() >= 10) break;
                tips.add(w);
            }
        }
        return GenerateResult.builder()
                .status(STATUS_CREATED)
                .camp(camp)
                .preview(toPreview(node))
                .planJson(writePlanJson(node))
                .tips(tips)
                .templateResult(templateResult)
                .traceId(node.path("traceId").asText(null))
                .build();
    }

    private static String normalizeAction(String raw) {
        if (!StringUtils.hasText(raw)) {
            return ACTION_CREATE; // 兼容旧客户端：直接创建
        }
        String a = raw.trim().toUpperCase(Locale.ROOT);
        if (!VALID_ACTIONS.contains(a)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "action 只能是 PREVIEW / CREATE / REVISE");
        }
        return a;
    }

    private InputGate gateInputs(GenerateRequest req) {
        List<String> conflicts = new ArrayList<>();
        List<ClarifyQuestion> questions = new ArrayList<>();

        String goal = req.getGoal() == null ? "" : req.getGoal().trim();
        if (!StringUtils.hasText(goal)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请填写项目目标");
        }
        if (goal.length() < 8) {
            conflicts.add("项目目标过短（至少约 8 字），无法判断业务边界；请写清场景与要达成的结果。");
        }
        if (goal.length() > 500) {
            conflicts.add("项目目标过长（上限 500 字），请压缩后再提交。");
        }

        Integer hours = req.getEstimatedHours();
        String difficulty = normalizeDifficulty(req.getDifficulty());
        if (hours != null && hours < 2) {
            conflicts.add("预估时长不能小于 2 小时。");
        }
        if (hours != null && hours > 40) {
            conflicts.add("预估时长不能超过 40 小时（个人营容量限制）。");
        }
        if (hours != null && hours <= 4 && "HARD".equals(difficulty)) {
            conflicts.add("时长 ≤4h 与难度「困难」冲突：请加长时长，或把难度降到中等/简单。");
        }
        if (hours != null && hours >= 30 && "EASY".equals(difficulty)
                && !StringUtils.hasText(req.getCoreFeatures())) {
            conflicts.add("时长 ≥30h 却标为「简单」且未写核心功能：请补核心功能清单，或调整难度/时长。");
        }

        String focus = textOrEmpty(req.getFocus());
        String goalLower = goal.toLowerCase(Locale.ROOT);
        if (focus.contains("外卖") && (goalLower.contains("erp") || goal.contains("进销存") || goal.contains("仓储"))) {
            conflicts.add("侧重点「外卖履约」与目标中的 ERP/仓储语义冲突：请统一侧重点或改写目标。");
        }
        if ((focus.contains("ERP") || focus.contains("进销存")) && (goal.contains("客服") && goal.contains("SSE"))) {
            conflicts.add("侧重点偏 ERP，目标却指向客服流式链路：请二选一作为本期主线，另一条放扩展点。");
        }

        String constraints = textOrEmpty(req.getConstraints());
        String preferences = textOrEmpty(req.getPreferences());
        if (constraints.toLowerCase(Locale.ROOT).contains("离线")
                && (preferences.toLowerCase(Locale.ROOT).contains("openai")
                || preferences.toLowerCase(Locale.ROOT).contains("公有云 api"))) {
            conflicts.add("约束要求离线部署，但偏好依赖公有云 API：请改偏好为本地/私有模型，或去掉离线约束。");
        }

        Map<String, String> answered = indexAnswers(req.getClarificationAnswers());

        if (!StringUtils.hasText(req.getIndustry())) {
            if (!answered.containsKey("industry")) {
                questions.add(ClarifyQuestion.builder()
                        .id("industry")
                        .question("行业/业务领域是什么？（如连锁烘焙报损、仓配履约、ToB 线索）")
                        .why("没有行业语境时，方案容易变成通用 CRUD 玩具")
                        .defaultValue("按目标推断的垂直业务场景")
                        .build());
            }
        }
        if (!StringUtils.hasText(req.getTargetRole()) || "通用技术岗".equals(req.getTargetRole().trim())) {
            if (!answered.containsKey("targetRole")) {
                questions.add(ClarifyQuestion.builder()
                        .id("targetRole")
                        .question("目标用户/岗位是谁？使用频次与熟练度如何？（如店长每日闭店、Java 后端）")
                        .why("岗位决定模块切分、课程选题与验收角色")
                        .defaultValue("Java 后端（日常开发）")
                        .build());
            }
        }
        if (!StringUtils.hasText(req.getPainPoints()) && goal.length() < 40) {
            if (!answered.containsKey("painPoints")) {
                questions.add(ClarifyQuestion.builder()
                        .id("painPoints")
                        .question("可观察痛点有哪些？（尽量带频次/耗时/错误率/损失；无数据写「需实测」）")
                        .why("功能点必须追溯到痛点，否则无法防玩具化")
                        .defaultValue("按目标拆 2–3 条可观察痛点，无数据处标需实测")
                        .build());
            }
        }
        if (!StringUtils.hasText(req.getCoreFeatures()) && goal.length() < 40) {
            if (!answered.containsKey("coreFeatures")) {
                questions.add(ClarifyQuestion.builder()
                        .id("coreFeatures")
                        .question("本期必须有的 2–5 个核心功能是什么？（一条一行也可）")
                        .why("没有核心功能时，生成的目录与模块容易空泛，无法验收")
                        .defaultValue("按目标拆 3 个主模块 + 1 条主流程闭环")
                        .build());
            }
        }
        if (!StringUtils.hasText(req.getConstraints()) && !StringUtils.hasText(req.getPreferences())) {
            if (!answered.containsKey("constraints")) {
                questions.add(ClarifyQuestion.builder()
                        .id("constraints")
                        .question("技术偏好与硬约束？（可写「无偏好」；是否 Mock 支付/短信、已有中间件等）")
                        .why("技术边界决定目录、依赖与扩展点，避免默认接真实三方")
                        .defaultValue("无强偏好；Vue3 + Spring Boot；支付/短信用 Mock；单机可跑")
                        .build());
            }
        }
        if (!StringUtils.hasText(req.getDeliveryScope()) && hours != null && hours >= 16) {
            if (!answered.containsKey("deliveryScope")) {
                questions.add(ClarifyQuestion.builder()
                        .id("deliveryScope")
                        .question("交付范围是 Demo / 可上线 MVP / 完整系统 / 仅方案？大概几人几周？")
                        .why("范围与人力决定 S/M/L 定级与 P0 上限，超限必须砍范围或加资源")
                        .defaultValue("可上线 MVP；按预估时长折算为个人营可完成切片")
                        .build());
            }
        } else if (!StringUtils.hasText(req.getConstraints()) && hours != null && hours >= 16
                && questions.stream().noneMatch(q -> "constraints".equals(q.getId()))) {
            if (!answered.containsKey("constraints")) {
                questions.add(ClarifyQuestion.builder()
                        .id("constraints")
                        .question("有哪些硬约束？（技术栈、是否可接第三方、能否上真实支付/短信等）")
                        .why("长周期项目若默认接真实三方，会超出个人营可交付范围")
                        .defaultValue("沿用 Vue3 + Spring Boot；支付/短信用 Mock；单机可跑")
                        .build());
            }
        }
        if (questions.size() > 5) {
            questions = new ArrayList<>(questions.subList(0, 5));
        }
        return new InputGate(conflicts, questions);
    }

    private static boolean answersCover(List<ClarifyQuestion> questions, List<ClarifyAnswer> answers) {
        if (questions == null || questions.isEmpty()) return true;
        Map<String, String> map = indexAnswers(answers);
        for (ClarifyQuestion q : questions) {
            if (!map.containsKey(q.getId()) || !StringUtils.hasText(map.get(q.getId()))) {
                return false;
            }
        }
        return true;
    }

    private static Map<String, String> indexAnswers(List<ClarifyAnswer> answers) {
        Map<String, String> map = new LinkedHashMap<>();
        if (answers == null) return map;
        for (ClarifyAnswer a : answers) {
            if (a == null || !StringUtils.hasText(a.getId())) continue;
            if (StringUtils.hasText(a.getAnswer())) {
                map.put(a.getId().trim(), a.getAnswer().trim());
            }
        }
        return map;
    }

    private static String resolveRole(GenerateRequest req, InputGate gate) {
        if (StringUtils.hasText(req.getTargetRole()) && !"通用技术岗".equals(req.getTargetRole().trim())) {
            return req.getTargetRole().trim();
        }
        Map<String, String> answered = indexAnswers(req.getClarificationAnswers());
        if (answered.containsKey("targetRole")) return answered.get("targetRole");
        for (ClarifyQuestion q : gate.questions()) {
            if ("targetRole".equals(q.getId()) && StringUtils.hasText(q.getDefaultValue())) {
                return q.getDefaultValue();
            }
        }
        return "Java 后端";
    }

    private static String formatAnswers(List<ClarifyAnswer> answers) {
        Map<String, String> map = indexAnswers(answers);
        if (map.isEmpty()) return "（无）";
        StringBuilder sb = new StringBuilder();
        map.forEach((k, v) -> sb.append("- ").append(k).append(": ").append(v).append('\n'));
        return sb.toString().trim();
    }

    private static String buildSystemPrompt() {
        return """
                你是项目方案架构师，同时会把方案落成 CodePath「项目集训营」的阶段任务。
                产出必须可直接用于评审、估算与排期，禁止玩具 Demo 与空话。
                只输出一个 JSON 对象（不要 Markdown 代码块），字段：
                title,
                planSummary（≤150字：做什么、给谁、多久、关键取舍）,
                assumptions（字符串数组：假设 / 依据 / 假设错误时的影响；无则空数组）,
                summary（≤120字，给集训营卡片用）,
                difficulty（EASY|MEDIUM|HARD）,
                category（erp|wms|ai-service|o2o|crm|backend|frontend|basics|algorithm|general）,
                scaleLevel（S|M|L，按人力×时间定级）,
                estimatedHours（整数）,
                painPoints（字符串数组，编号风格 T1…：可观察痛点）,
                outOfScope（字符串数组：本期不做及理由，至少 1 条）,
                tips（字符串数组，≤5）,
                directoryTree（字符串数组：仓库相对路径，含目录与关键文件，8~20 项）,
                modules（对象数组：name, responsibility, dependsOn 字符串数组；模块依赖不得成环；模块数服从 scaleLevel：S≤3/M≤6/L≤10）,
                keyConfigs（对象数组：path, purpose, notes）,
                initialFiles（对象数组：path, purpose；列出首批应创建的文件）,
                extensionPoints（对象数组：name, trigger, designReserve；必须有触发条件）,
                stages（1~4 项：title, summary, tasks）,
                scaffold（对象：实战物料领域定义，建营后据此生成接口文档/框架/前端/后端/数据库五类物料）：
                  domain（erp|wms|ai-service|o2o|crm|custom；业务吻合时优先用注册域），
                  custom 时必填 entity（PascalCase 英文）、table（snake_case，禁 SQL 保留字）、base（kebab-case REST 资源名）、label（中文名≤20字），
                  fields（1~8 项：name 驼峰, type string|text|int|long, label, required, editable, sample；状态/计数类字段 editable=false），
                  action（type none|adjust|advance|ask：adjust 指向数值字段；advance 指向字符串状态字段并给 flow 2~6 个大写状态；ask 需 question/answer 字段），
                  seeds（≤3 行、与 fields 对齐的虚构示例）, notes（扩展练习）。
                tasks 字段：title, taskType（PROBLEM|LESSON|GUIDE）, problemSlug?, courseSlug?, lessonSlug?, guideMd?, required.
                硬性规则（按优先级）：
                1) 防玩具化：painPoints 非空；modules/核心能力须能追溯到痛点；主流程相关 GUIDE 须点出异常分支；outOfScope 非空；禁用「赋能/闭环/抓手/一站式/全面提升」等空话；
                2) 复杂度匹配资源：先定 scaleLevel；个人营以小时折算，超时长的进 outOfScope 或 extensionPoints，不许硬塞；
                3) 信息不足时由服务端澄清，你不得编造未提供的法规条款号、性能数字、公司名或上线数据；推不出的写「待核实/需实测」；
                4) PROBLEM.problemSlug / LESSON 的 courseSlug/lessonSlug 必须来自给定清单，禁止编造；
                5) 每阶段≥1 任务；全营尽量≥2 个 PROBLEM（题库不足则能选尽选）；最后一阶段含 GUIDE 复盘；建议有任务覆盖「按方案搭目录」；
                6) 阶段名贴近真实业务模块；支付/短信/三方默认 Mock；
                7) 若用户提供了上一版方案与修订意见，在保留可复用部分的基础上按意见改，并在 tips 说明改了什么。
                8) scaffold 必须可追溯到 modules/核心功能：实体字段对应方案核心数据；业务吻合 ERP/WMS/AI客服/外卖/CRM 时用对应注册域；不编造与方案无关的字段。
                """;
    }

    private static String buildUserPrompt(
            String action,
            String goal,
            String role,
            String difficulty,
            String focus,
            int hours,
            String industry,
            String painPoints,
            String deliveryScope,
            String coreFeatures,
            String constraints,
            String preferences,
            String answersBlock,
            String revisionNotes,
            String previousPlanJson,
            List<String> problems,
            List<String> lessons) {
        StringBuilder sb = new StringBuilder();
        sb.append("动作：").append(action).append('\n');
        sb.append("学员目标：").append(goal).append('\n');
        sb.append("行业/业务：").append(StringUtils.hasText(industry) ? industry : "（未填，请结合目标推断并写入 assumptions）").append('\n');
        sb.append("目标岗位/用户：").append(role).append('\n');
        sb.append("可观察痛点：").append(StringUtils.hasText(painPoints) ? painPoints : "（未填，请合理拆 T1… 并标需实测）").append('\n');
        sb.append("交付范围：").append(StringUtils.hasText(deliveryScope) ? deliveryScope : "（未填，按个人营可完成 MVP 切片）").append('\n');
        sb.append("期望难度：").append(difficulty).append('\n');
        sb.append("侧重点：").append(focus).append('\n');
        sb.append("期望时长（小时）：").append(hours).append('\n');
        sb.append("核心功能：").append(StringUtils.hasText(coreFeatures) ? coreFeatures : "（未填，请合理拆分并写进 modules）").append('\n');
        sb.append("技术偏好与约束：").append(StringUtils.hasText(constraints) ? constraints : "（未填）").append('\n');
        sb.append("其他偏好：").append(StringUtils.hasText(preferences) ? preferences : "（未填）").append('\n');
        sb.append("澄清答复：\n").append(answersBlock).append('\n');
        if (ACTION_REVISE.equals(action)) {
            sb.append("修订意见：").append(revisionNotes).append('\n');
            sb.append("上一版方案 JSON：\n").append(previousPlanJson).append('\n');
        }
        sb.append("\n可用题目（slug | 标题 | 难度）：\n");
        sb.append(problems.isEmpty() ? "（暂无）" : String.join("\n", problems));
        sb.append("\n\n可用章节（courseSlug/lessonSlug | 标题）：\n");
        sb.append(lessons.isEmpty() ? "（暂无）" : String.join("\n", lessons));
        return sb.toString();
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
        String category = node.path("category").asText("general").trim().toLowerCase(Locale.ROOT);
        if (!VALID_CATEGORIES.contains(category)) {
            category = guessCategory(node.path("summary").asText(""), goalFallback);
        }
        return ProjectCampService.CampDraft.builder()
                .slugHint(node.path("title").asText(goalFallback))
                .title(node.path("title").asText(goalFallback + " · 集训营"))
                .summary(node.path("summary").asText("围绕「" + goalFallback + "」的个性化项目路径"))
                .difficulty(node.path("difficulty").asText("MEDIUM"))
                .category(category)
                .estimatedHours(node.path("estimatedHours").asInt(10))
                .planJson(writePlanJson(node))
                .stages(stages)
                .build();
    }

    /** 把目录/模块方案压进首阶段 GUIDE，便于营详情阅读。 */
    private void injectPlanGuide(ProjectCampService.CampDraft draft, JsonNode node) {
        String md = renderPlanMarkdown(node);
        ProjectCampService.TaskDraft guide = ProjectCampService.TaskDraft.builder()
                .title("阅读：项目方案（目录与模块）")
                .taskType("GUIDE")
                .guideMd(clip(md, 8000))
                .required(true)
                .build();
        List<ProjectCampService.StageDraft> stages = draft.getStages() == null
                ? new ArrayList<>() : new ArrayList<>(draft.getStages());
        if (stages.isEmpty()) {
            stages.add(ProjectCampService.StageDraft.builder()
                    .title("方案总览")
                    .summary("先读完整方案再动手")
                    .tasks(List.of(guide))
                    .build());
        } else {
            ProjectCampService.StageDraft first = stages.get(0);
            List<ProjectCampService.TaskDraft> tasks = first.getTasks() == null
                    ? new ArrayList<>() : new ArrayList<>(first.getTasks());
            tasks.add(0, guide);
            stages.set(0, ProjectCampService.StageDraft.builder()
                    .title(first.getTitle())
                    .summary(first.getSummary())
                    .tasks(tasks)
                    .build());
        }
        draft.setStages(stages);
    }

    private String renderPlanMarkdown(JsonNode node) {
        StringBuilder sb = new StringBuilder();
        sb.append("## ").append(node.path("title").asText("项目方案")).append('\n');
        String planSummary = node.path("planSummary").asText("");
        if (StringUtils.hasText(planSummary)) {
            sb.append("\n### 方案摘要\n").append(planSummary).append("\n");
        }
        sb.append("\n").append(node.path("summary").asText("")).append("\n");
        List<String> assumptions = readStringArray(node.path("assumptions"));
        if (!assumptions.isEmpty()) {
            sb.append("\n### 假设与待确认\n");
            for (String a : assumptions) sb.append("- ").append(a).append('\n');
        }
        List<String> pains = readStringArray(node.path("painPoints"));
        if (!pains.isEmpty()) {
            sb.append("\n### 痛点\n");
            for (String p : pains) sb.append("- ").append(p).append('\n');
        }
        if (StringUtils.hasText(node.path("scaleLevel").asText(null))) {
            sb.append("\n定级：").append(node.path("scaleLevel").asText()).append('\n');
        }
        List<String> out = readStringArray(node.path("outOfScope"));
        if (!out.isEmpty()) {
            sb.append("\n### 范围外\n");
            for (String o : out) sb.append("- ").append(o).append('\n');
        }
        sb.append("\n### 目录结构\n");
        for (JsonNode n : iterable(node.path("directoryTree"))) {
            if (n.isTextual()) sb.append("- `").append(n.asText()).append("`\n");
        }
        sb.append("\n### 模块职责\n");
        for (JsonNode m : iterable(node.path("modules"))) {
            sb.append("- **").append(m.path("name").asText("模块")).append("**：")
                    .append(m.path("responsibility").asText("")).append('\n');
        }
        sb.append("\n### 关键配置\n");
        for (JsonNode c : iterable(node.path("keyConfigs"))) {
            sb.append("- `").append(c.path("path").asText("")).append("` — ")
                    .append(c.path("purpose").asText(""));
            if (StringUtils.hasText(c.path("notes").asText(null))) {
                sb.append("（").append(c.path("notes").asText()).append('）');
            }
            sb.append('\n');
        }
        sb.append("\n### 初始文件\n");
        for (JsonNode f : iterable(node.path("initialFiles"))) {
            sb.append("- `").append(f.path("path").asText("")).append("` — ")
                    .append(f.path("purpose").asText("")).append('\n');
        }
        sb.append("\n### 可扩展点\n");
        for (JsonNode e : iterable(node.path("extensionPoints"))) {
            sb.append("- **").append(e.path("name").asText("")).append("**：触发=")
                    .append(e.path("trigger").asText("")).append("；预留=")
                    .append(e.path("designReserve").asText("")).append('\n');
        }
        return sb.toString();
    }

    private ProjectPlanPreview toPreview(JsonNode node) {
        return ProjectPlanPreview.builder()
                .title(node.path("title").asText(""))
                .planSummary(node.path("planSummary").asText(""))
                .summary(node.path("summary").asText(""))
                .difficulty(node.path("difficulty").asText("MEDIUM"))
                .category(node.path("category").asText("general"))
                .scaleLevel(node.path("scaleLevel").asText(""))
                .estimatedHours(node.path("estimatedHours").asInt(10))
                .assumptions(readStringArray(node.path("assumptions")))
                .painPoints(readStringArray(node.path("painPoints")))
                .outOfScope(readStringArray(node.path("outOfScope")))
                .directoryTree(readStringArray(node.path("directoryTree")))
                .modules(readModules(node.path("modules")))
                .keyConfigs(readConfigs(node.path("keyConfigs")))
                .initialFiles(readFiles(node.path("initialFiles")))
                .extensionPoints(readExtensions(node.path("extensionPoints")))
                .stages(readStagePreviews(node.path("stages")))
                .scaffold(projectCampScaffoldService.scaffoldBrief(node, node.path("category").asText("general")))
                .build();
    }

    private JsonNode validatePlan(String raw) throws Exception {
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
        // 方案块缺失时用空数组补齐，避免前端 NPE；模板路径会填默认值
        ensureArray(node, "directoryTree");
        ensureArray(node, "modules");
        ensureArray(node, "keyConfigs");
        ensureArray(node, "initialFiles");
        ensureArray(node, "extensionPoints");
        ensureArray(node, "assumptions");
        ensureArray(node, "painPoints");
        ensureArray(node, "outOfScope");
        if (node instanceof ObjectNode on) {
            JsonNode normalizedScaffold = projectCampScaffoldService.normalizeScaffold(on.get("scaffold"));
            if (normalizedScaffold != null) {
                on.set("scaffold", normalizedScaffold);
            } else {
                on.remove("scaffold");
            }
            if (!StringUtils.hasText(on.path("planSummary").asText(null))) {
                on.put("planSummary", clip(on.path("summary").asText(""), 150));
            }
            if (!StringUtils.hasText(on.path("scaleLevel").asText(null))) {
                int h = on.path("estimatedHours").asInt(10);
                on.put("scaleLevel", h <= 8 ? "S" : (h <= 24 ? "M" : "L"));
            }
            if (on.path("outOfScope").isArray() && on.path("outOfScope").isEmpty()) {
                on.withArray("outOfScope").add("真实支付/短信/持牌通道（默认 Mock，待核实后再接）");
            }
            if (on.path("painPoints").isArray() && on.path("painPoints").isEmpty()) {
                on.withArray("painPoints").add("T1：目标场景下的关键手工/对账成本（需实测）");
            }
        }
        return node;
    }

    private void ensureArray(JsonNode node, String field) {
        if (node instanceof ObjectNode on && (!on.has(field) || !on.get(field).isArray())) {
            on.putArray(field);
        }
    }

    /** 确认方案落库前的结构校验上限（客户端回传，需防止超大载荷）。 */
    private static final int MAX_STAGES = 12;
    private static final int MAX_TASKS_PER_STAGE = 20;

    /**
     * 解析客户端回传的确认方案。
     *
     * <p>该 JSON 完全由客户端控制，因此这里做与模型输出同级的结构校验，
     * 并限制阶段/任务规模，避免超大载荷落库。非法输入一律返回 400。
     */
    private JsonNode parsePlanJson(String json) {
        if (json != null && json.length() > 200_000) {
            throw new BizException(ErrorCode.BAD_REQUEST, "确认方案过大，请重新预览");
        }
        try {
            JsonNode node = objectMapper.readTree(json);
            if (node == null || !node.isObject()) {
                throw new BizException(ErrorCode.BAD_REQUEST, "确认方案 JSON 无效");
            }
            if (!node.path("title").isTextual() || node.path("title").asText("").isBlank()) {
                throw new BizException(ErrorCode.BAD_REQUEST, "确认方案缺少 title，请重新预览");
            }
            if (!node.has("stages") || !node.get("stages").isArray() || node.get("stages").isEmpty()) {
                throw new BizException(ErrorCode.BAD_REQUEST, "确认方案缺少 stages，请重新预览");
            }
            if (node.get("stages").size() > MAX_STAGES) {
                throw new BizException(ErrorCode.BAD_REQUEST,
                        "确认方案阶段数超过上限（" + MAX_STAGES + "），请重新预览");
            }
            for (JsonNode s : node.get("stages")) {
                if (!s.path("title").isTextual() || s.path("title").asText("").isBlank()) {
                    throw new BizException(ErrorCode.BAD_REQUEST, "确认方案存在缺少标题的阶段，请重新预览");
                }
                if (!s.has("tasks") || !s.get("tasks").isArray() || s.get("tasks").isEmpty()) {
                    throw new BizException(ErrorCode.BAD_REQUEST, "确认方案存在空阶段，请重新预览");
                }
                if (s.get("tasks").size() > MAX_TASKS_PER_STAGE) {
                    throw new BizException(ErrorCode.BAD_REQUEST,
                            "确认方案单阶段任务数超过上限（" + MAX_TASKS_PER_STAGE + "），请重新预览");
                }
            }
            ensureArray(node, "directoryTree");
            ensureArray(node, "modules");
            ensureArray(node, "keyConfigs");
            ensureArray(node, "initialFiles");
            ensureArray(node, "extensionPoints");
            ensureArray(node, "assumptions");
            ensureArray(node, "painPoints");
            ensureArray(node, "outOfScope");
            if (node instanceof ObjectNode on) {
                JsonNode normalizedScaffold = projectCampScaffoldService.normalizeScaffold(on.get("scaffold"));
                if (normalizedScaffold != null) {
                    on.set("scaffold", normalizedScaffold);
                } else {
                    on.remove("scaffold");
                }
            }
            return node;
        } catch (BizException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new BizException(ErrorCode.BAD_REQUEST, "确认方案 JSON 无效：" + ex.getMessage());
        }
    }

    private String writePlanJson(JsonNode node) {
        try {
            ObjectNode copy = node.deepCopy();
            copy.remove("traceId");
            // 保留 _template：CREATE 确认路径需要由服务端据此判定是否模板降级，
            // 不再信任客户端单独回传的 templateResult 字段。
            return objectMapper.writeValueAsString(copy);
        } catch (Exception e) {
            return "{}";
        }
    }

    private JsonNode templatePlan(
            String goal,
            String role,
            String difficulty,
            String focus,
            int hours,
            String industry,
            String painPoints,
            String deliveryScope,
            String coreFeatures,
            String constraints,
            String preferences,
            List<String> problems,
            List<String> lessons) {
        String category = guessCategory(focus + " " + goal + " " + industry, role);
        ObjectNode root = objectMapper.createObjectNode();
        root.put("title", clip(goal, 36) + " · 项目集训营");
        String scale = hours <= 8 ? "S" : (hours <= 24 ? "M" : "L");
        root.put("planSummary", clip(
                "为「" + (StringUtils.hasText(industry) ? industry : "目标业务") + "」做"
                        + (StringUtils.hasText(deliveryScope) ? deliveryScope : "可上线 MVP 切片")
                        + "；岗位 " + role + "；约 " + hours + "h；定级 " + scale
                        + "；支付/短信默认 Mock。", 150));
        root.put("summary", "模板方案：围绕「" + clip(goal, 50) + "」与岗位「" + role + "」组装目录、模块与训练阶段。侧重：" + focus);
        root.put("difficulty", difficulty);
        root.put("category", category);
        root.put("scaleLevel", scale);
        root.put("estimatedHours", hours);
        ObjectNode scaffold = root.putObject("scaffold");
        scaffold.put("domain", category);
        ArrayNode assumptions = root.putArray("assumptions");
        assumptions.add("假设：个人营可完成范围按 " + hours + "h 切片；超出进范围外（依据：预估时长）");
        if (StringUtils.hasText(deliveryScope)) {
            assumptions.add("交付口径：" + clip(deliveryScope, 100));
        }
        ArrayNode pains = root.putArray("painPoints");
        if (StringUtils.hasText(painPoints)) {
            for (String line : painPoints.split("[\\n;；]+")) {
                String t = line.trim();
                if (StringUtils.hasText(t)) pains.add(t);
            }
        }
        if (pains.isEmpty()) {
            pains.add("T1：目标场景下的手工对账/登记成本偏高（需实测）");
            pains.add("T2：缺少可定位品类或环节的结构化记录（需实测）");
        }
        ArrayNode out = root.putArray("outOfScope");
        out.add("真实支付/短信/持牌通道（默认 Mock，待核实后再接）");
        out.add("完整多租户与复杂权限体系（超出个人营容量）");
        ArrayNode tips = root.putArray("tips");
        tips.add("当前为模板降级；配置可用模型后可生成更贴合的模块与目录");
        tips.add("请先在预览里核对痛点追溯、范围外与定级，再创建集训营");
        if (StringUtils.hasText(constraints)) {
            tips.add("已记录约束：" + clip(constraints, 80));
        }
        if (StringUtils.hasText(preferences)) {
            tips.add("已记录偏好：" + clip(preferences, 80));
        }

        ArrayNode dirs = root.putArray("directoryTree");
        for (String p : defaultDirs(category)) dirs.add(p);

        ArrayNode modules = root.putArray("modules");
        addModule(modules, "api", "HTTP 接口与鉴权入口", List.of());
        addModule(modules, "domain", "核心业务规则与状态流转", List.of("api"));
        addModule(modules, "infra", "持久化、消息、缓存适配", List.of("domain"));
        if (StringUtils.hasText(coreFeatures)) {
            ObjectNode m = modules.addObject();
            m.put("name", "feature-slice");
            m.put("responsibility", "落实核心功能：" + clip(coreFeatures, 120));
            m.putArray("dependsOn").add("domain");
        }

        ArrayNode configs = root.putArray("keyConfigs");
        addConfig(configs, "application.yml", "数据源与功能开关", "开发默认 H2/本地；生产再切 MySQL");
        addConfig(configs, "apps/web/.env.development", "前端代理与 API 基址", "勿提交密钥");

        ArrayNode files = root.putArray("initialFiles");
        addFile(files, "README.md", "方案摘要与本地启动");
        addFile(files, "docs/CONTEXT.md", "实现进度与待确认");
        addFile(files, "src/main/java/.../Application.java", "启动类");

        ArrayNode ext = root.putArray("extensionPoints");
        ObjectNode e1 = ext.addObject();
        e1.put("name", "真实支付/短信");
        e1.put("trigger", "需要对接持牌渠道或生产短信通道时");
        e1.put("designReserve", "接口层保留 Mock 实现切换点，不在首版写死厂商 SDK");
        ObjectNode e2 = ext.addObject();
        e2.put("name", "多租户");
        e2.put("trigger", "出现第二家独立客户且数据必须隔离时");
        e2.put("designReserve", "表结构预留 tenant_id 字段讨论，首版不做行级隔离");

        // stages — reuse previous templateCamp logic
        ArrayNode stages = root.putArray("stages");
        ObjectNode s0 = stages.addObject();
        s0.put("title", "方案落地");
        s0.put("summary", "按目录创建骨架并核对配置");
        ArrayNode t0 = s0.putArray("tasks");
        ObjectNode g0 = t0.addObject();
        g0.put("title", "按目录结构建好空模块");
        g0.put("taskType", "GUIDE");
        g0.put("guideMd", "对照 directoryTree 建目录；不实现业务细节。");
        g0.put("required", true);

        ObjectNode s1 = stages.addObject();
        s1.put("title", "知识铺垫");
        s1.put("summary", "阅读相关章节");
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
            task.put("guideMd", "读完后概括与本项目模块的对应关系");
            task.put("required", lessonUsed == 0);
            lessonUsed++;
        }
        if (lessonUsed == 0) {
            ObjectNode task = t1.addObject();
            task.put("title", "明确本营目标");
            task.put("taskType", "GUIDE");
            task.put("guideMd", "写下 3 个可验收能力点：" + goal);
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
            task.put("guideMd", "完成 AC；对照业务约束想边界条件");
            task.put("required", true);
            problemUsed++;
        }
        if (problemUsed == 0) {
            ObjectNode task = t2.addObject();
            task.put("title", "练习沙箱热身");
            task.put("taskType", "GUIDE");
            task.put("guideMd", "题库暂无可用题，先在练习沙箱热身。");
            task.put("required", true);
        }

        ObjectNode s3 = stages.addObject();
        s3.put("title", "复盘收束");
        s3.put("summary", "沉淀可迁移表达");
        ArrayNode t3 = s3.putArray("tasks");
        ObjectNode guide = t3.addObject();
        guide.put("title", "项目复盘清单");
        guide.put("taskType", "GUIDE");
        guide.put("guideMd", "整理：模块边界、易错点、可写入简历的一句话（勿编造数据）。");
        guide.put("required", true);

        return root;
    }

    private static List<String> defaultDirs(String category) {
        List<String> base = new ArrayList<>(List.of(
                "apps/web/src/views/",
                "apps/web/src/components/",
                "codepath-api/src/main/java/com/codepath/api/",
                "codepath-api/src/main/resources/application.yml",
                "docs/CONTEXT.md",
                "README.md",
                "scripts/dev-api.ps1",
                "scripts/dev-web.ps1"
        ));
        if ("o2o".equals(category) || "erp".equals(category) || "wms".equals(category)) {
            base.add("codepath-api/src/main/resources/db/migration/");
            base.add("docs/domain-model.md");
        }
        if ("ai-service".equals(category)) {
            base.add("codepath-ai/src/main/java/com/codepath/ai/");
            base.add("docs/prompt-templates.md");
        }
        return base;
    }

    private static void addModule(ArrayNode modules, String name, String responsibility, List<String> deps) {
        ObjectNode m = modules.addObject();
        m.put("name", name);
        m.put("responsibility", responsibility);
        ArrayNode d = m.putArray("dependsOn");
        for (String x : deps) d.add(x);
    }

    private static void addConfig(ArrayNode arr, String path, String purpose, String notes) {
        ObjectNode n = arr.addObject();
        n.put("path", path);
        n.put("purpose", purpose);
        n.put("notes", notes);
    }

    private static void addFile(ArrayNode arr, String path, String purpose) {
        ObjectNode n = arr.addObject();
        n.put("path", path);
        n.put("purpose", purpose);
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
                LIMIT 60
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
        if (t.contains("erp") || t.contains("进销存") || t.contains("库存")) return "erp";
        if (t.contains("wms") || t.contains("仓储") || t.contains("拣货") || t.contains("库位")) return "wms";
        if (t.contains("客服") || t.contains("rag") || t.contains("智能客服") || t.contains("llm")) return "ai-service";
        if (t.contains("外卖") || t.contains("履约") || t.contains("o2o") || t.contains("到家") || t.contains("骑手")) return "o2o";
        if (t.contains("crm") || t.contains("线索") || t.contains("商机") || t.contains("销售")) return "crm";
        if (t.contains("算法") || t.contains("leetcode") || t.contains("笔试")) return "algorithm";
        if (t.contains("前端") || t.contains("vue") || t.contains("react")) return "frontend";
        if (t.contains("后端") || t.contains("java") || t.contains("spring")) return "backend";
        if (t.contains("入门") || t.contains("基础")) return "basics";
        return "general";
    }

    private static List<String> mergeTips(List<String> tips, boolean degraded) {
        List<String> out = new ArrayList<>(tips == null ? List.of() : tips);
        if (degraded && out.stream().noneMatch(t -> t.contains("模板"))) {
            out.add(0, "模型不可用，已用模板方案；确认后仍可创建集训营");
        }
        return out;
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

    private static List<ModulePreview> readModules(JsonNode node) {
        List<ModulePreview> out = new ArrayList<>();
        for (JsonNode n : iterable(node)) {
            out.add(ModulePreview.builder()
                    .name(n.path("name").asText(""))
                    .responsibility(n.path("responsibility").asText(""))
                    .dependsOn(readStringArray(n.path("dependsOn")))
                    .build());
        }
        return out;
    }

    private static List<ConfigPreview> readConfigs(JsonNode node) {
        List<ConfigPreview> out = new ArrayList<>();
        for (JsonNode n : iterable(node)) {
            out.add(ConfigPreview.builder()
                    .path(n.path("path").asText(""))
                    .purpose(n.path("purpose").asText(""))
                    .notes(n.path("notes").asText(""))
                    .build());
        }
        return out;
    }

    private static List<FilePreview> readFiles(JsonNode node) {
        List<FilePreview> out = new ArrayList<>();
        for (JsonNode n : iterable(node)) {
            out.add(FilePreview.builder()
                    .path(n.path("path").asText(""))
                    .purpose(n.path("purpose").asText(""))
                    .build());
        }
        return out;
    }

    private static List<ExtensionPreview> readExtensions(JsonNode node) {
        List<ExtensionPreview> out = new ArrayList<>();
        for (JsonNode n : iterable(node)) {
            out.add(ExtensionPreview.builder()
                    .name(n.path("name").asText(""))
                    .trigger(n.path("trigger").asText(""))
                    .designReserve(n.path("designReserve").asText(""))
                    .build());
        }
        return out;
    }

    private static List<StagePreview> readStagePreviews(JsonNode node) {
        List<StagePreview> out = new ArrayList<>();
        for (JsonNode s : iterable(node)) {
            List<String> taskTitles = new ArrayList<>();
            for (JsonNode t : iterable(s.path("tasks"))) {
                taskTitles.add(t.path("title").asText("任务"));
            }
            out.add(StagePreview.builder()
                    .title(s.path("title").asText(""))
                    .summary(s.path("summary").asText(""))
                    .taskTitles(taskTitles)
                    .build());
        }
        return out;
    }

    private static Iterable<JsonNode> iterable(JsonNode node) {
        if (node == null || !node.isArray()) return List.of();
        List<JsonNode> list = new ArrayList<>();
        node.forEach(list::add);
        return list;
    }

    private static String textOrNull(JsonNode n, String field) {
        String v = n.path(field).asText(null);
        return StringUtils.hasText(v) ? v.trim() : null;
    }

    private static String textOrEmpty(String s) {
        return s == null ? "" : s.trim();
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

    private static String clip(String s, int max) {
        if (s == null) return "";
        return s.length() <= max ? s : s.substring(0, max);
    }

    private record InputGate(List<String> conflicts, List<ClarifyQuestion> questions) {}

    @FunctionalInterface
    private interface Validator {
        JsonNode validate(String raw) throws Exception;
    }

    @Data
    public static class GenerateRequest {
        /** PREVIEW | CREATE | REVISE；空=CREATE（兼容） */
        private String action;
        private String goal;
        /** 行业/业务领域 */
        private String industry;
        private String targetRole;
        /** 可观察痛点 */
        private String painPoints;
        /** Demo / MVP / 完整系统 / 仅方案 + 人力工期说明 */
        private String deliveryScope;
        private String difficulty;
        private String focus;
        private Integer estimatedHours;
        private String coreFeatures;
        private String constraints;
        private String preferences;
        private List<ClarifyAnswer> clarificationAnswers;
        /** 用户明确按默认假设继续 */
        private Boolean skipClarification;
        private String revisionNotes;
        private String previousPlanJson;
        /** 预览确认后原样回传，CREATE 时直接落库 */
        private String confirmedPlanJson;
        private Boolean templateResult;
    }

    @Data
    @Builder
    public static class ClarifyQuestion {
        private String id;
        private String question;
        private String why;
        private String defaultValue;
    }

    @Data
    public static class ClarifyAnswer {
        private String id;
        private String answer;
    }

    @Data
    @Builder
    public static class GenerateResult {
        private String status;
        private List<String> conflicts;
        private List<ClarifyQuestion> questions;
        private ProjectPlanPreview preview;
        private String planJson;
        private ProjectCampService.CampDetail camp;
        private List<String> tips;
        private boolean templateResult;
        private String traceId;
    }

    @Data
    @Builder
    public static class ProjectPlanPreview {
        private String title;
        private String planSummary;
        private String summary;
        private String difficulty;
        private String category;
        private String scaleLevel;
        private Integer estimatedHours;
        private List<String> assumptions;
        private List<String> painPoints;
        private List<String> outOfScope;
        private List<String> directoryTree;
        private List<ModulePreview> modules;
        private List<ConfigPreview> keyConfigs;
        private List<FilePreview> initialFiles;
        private List<ExtensionPreview> extensionPoints;
        private List<StagePreview> stages;
        /** 实战物料摘要：实体/字段/动作/是否定制 */
        private Map<String, Object> scaffold;
    }

    @Data
    @Builder
    public static class ModulePreview {
        private String name;
        private String responsibility;
        private List<String> dependsOn;
    }

    @Data
    @Builder
    public static class ConfigPreview {
        private String path;
        private String purpose;
        private String notes;
    }

    @Data
    @Builder
    public static class FilePreview {
        private String path;
        private String purpose;
    }

    @Data
    @Builder
    public static class ExtensionPreview {
        private String name;
        private String trigger;
        private String designReserve;
    }

    @Data
    @Builder
    public static class StagePreview {
        private String title;
        private String summary;
        private List<String> taskTitles;
    }
}
