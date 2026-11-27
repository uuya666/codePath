package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.ai.infrastructure.SpeechToTextClient;
import com.codepath.ai.infrastructure.TemplateLlmProvider;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.common.growth.GrowthAwarder;
import com.codepath.common.storage.ObjectStorage;
import org.springframework.beans.factory.ObjectProvider;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class InterviewService {

    private final JdbcTemplate jdbcTemplate;
    private final TemplateLlmProvider templateLlmProvider;
    private final List<LlmProvider> providers;
    private final ReportSchemaValidator reportSchemaValidator;
    private final InterviewEventHub eventHub;
    private final AiCallLogService aiCallLogService;
    private final InterviewPlanBuilder planBuilder;
    private final ObjectStorage objectStorage;
    private final ObjectMapper objectMapper;
    private final ObjectProvider<GrowthAwarder> growthAwarder;
    private final SpeechToTextClient speechToTextClient;

    @Value("${codepath.ai.interview-token-budget:8000}")
    private int defaultTokenBudget;

    @Transactional
    public SessionView start(Long userId, StartRequest req) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        InterviewPlanBuilder.Plan plan = planBuilder.build(userId, req.getTopic());
        int seedTokens = estimateTokens(plan.firstQuestion());
        jdbcTemplate.update(
                """
                INSERT INTO interview_session(user_id, target_role, difficulty, topic, status, plan_json,
                  token_used, token_budget, created_at)
                VALUES (?,?,?,?,?,?,?,?,?)
                """,
                userId, req.getTargetRole(), req.getDifficulty(), req.getTopic(), "ACTIVE", plan.planJson(),
                seedTokens, defaultTokenBudget, LocalDateTime.now());
        Long sessionId = jdbcTemplate.queryForObject("SELECT MAX(id) FROM interview_session WHERE user_id=?", Long.class, userId);
        jdbcTemplate.update(
                "INSERT INTO interview_message(session_id, role, content, knowledge_codes, created_at) VALUES (?,?,?,?,?)",
                sessionId, "ASSISTANT", plan.firstQuestion(), plan.firstKnowledge(), LocalDateTime.now());
        return SessionView.builder()
                .sessionId(sessionId)
                .status("ACTIVE")
                .currentQuestion(plan.firstQuestion())
                .remainingQuestions(Math.max(0, plan.remaining() - 1))
                .tokenUsed(seedTokens)
                .tokenBudget(defaultTokenBudget)
                .build();
    }

    @Transactional
    public SessionView answer(Long userId, Long sessionId, String answer) {
        return answer(userId, sessionId, answer, null);
    }

    @Transactional
    public SessionView answer(Long userId, Long sessionId, String answer, String audioUri) {
        Map<String, Object> session = loadOwnedSession(userId, sessionId);
        if (!"ACTIVE".equals(String.valueOf(session.get("status")))) {
            throw new BizException(ErrorCode.BAD_REQUEST, "面试已结束");
        }
        if (!StringUtils.hasText(answer)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "回答不能为空");
        }
        int used = intVal(session.get("token_used"));
        int budget = intVal(session.get("token_budget"));
        if (budget <= 0) {
            budget = defaultTokenBudget;
        }
        int answerTokens = estimateTokens(answer);
        if (used + answerTokens > budget) {
            eventHub.publish(sessionId, "progress", Map.of(
                    "stage", "budget",
                    "message", "会话 token 预算已用尽，提前结束并生成报告"));
            insertUserMessage(sessionId, answer, audioUri);
            addTokens(sessionId, answerTokens);
            return finish(userId, sessionId);
        }
        insertUserMessage(sessionId, answer, audioUri);
        addTokens(sessionId, answerTokens);

        Integer msgCount = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM interview_message WHERE session_id=? AND role='USER'", Integer.class, sessionId);
        int answers = msgCount == null ? 0 : msgCount;
        InterviewPlanBuilder.NextQuestion next = planBuilder.nextAfterAnswer(
                String.valueOf(session.get("plan_json")), answers);
        if (next.finished()) {
            eventHub.publish(sessionId, "progress", Map.of("stage", "scoring", "message", "回答充分，正在生成报告…"));
            return finish(userId, sessionId);
        }
        String followup = next.text();
        String knowledge = next.knowledge() == null ? "" : next.knowledge();
        int followTokens = estimateTokens(followup);
        jdbcTemplate.update(
                "INSERT INTO interview_message(session_id, role, content, knowledge_codes, created_at) VALUES (?,?,?,?,?)",
                sessionId, "ASSISTANT", followup, knowledge, LocalDateTime.now());
        addTokens(sessionId, followTokens);
        SessionView view = SessionView.builder()
                .sessionId(sessionId)
                .status("ACTIVE")
                .currentQuestion(followup)
                .remainingQuestions(next.remaining())
                .tokenUsed(used + answerTokens + followTokens)
                .tokenBudget(budget)
                .build();
        // 流式推送追问文本（按字符），便于前端展示「生成中」
        StringBuilder buf = new StringBuilder();
        for (int i = 0; i < followup.length(); i++) {
            buf.append(followup.charAt(i));
            eventHub.publish(sessionId, "delta", Map.of("text", buf.toString(), "done", false));
        }
        eventHub.publish(sessionId, "question", view);
        return view;
    }

    /**
     * 语音回答首版：上传录音 → 可选转写 → 填入文本框后仍走原 answer 流程。
     */
    public VoiceUploadResult uploadVoice(Long userId, Long sessionId, byte[] audio, String contentType, String filename) {
        Map<String, Object> session = loadOwnedSession(userId, sessionId);
        if (!"ACTIVE".equals(String.valueOf(session.get("status")))) {
            throw new BizException(ErrorCode.BAD_REQUEST, "面试已结束");
        }
        if (audio == null || audio.length == 0) {
            throw new BizException(ErrorCode.BAD_REQUEST, "录音为空");
        }
        if (audio.length > 10 * 1024 * 1024) {
            throw new BizException(ErrorCode.BAD_REQUEST, "录音超过 10MB");
        }
        String ext = guessAudioExt(filename, contentType);
        String key = "interviews/" + userId + "/" + sessionId + "/" + UUID.randomUUID() + "." + ext;
        String audioUri = null;
        boolean stored = false;
        if (objectStorage.enabled()) {
            objectStorage.put(key, audio, contentType == null ? "audio/webm" : contentType);
            audioUri = objectStorage.toUri(key);
            stored = true;
        }
        String transcript = speechToTextClient.transcribe(audio, filename == null ? ("answer." + ext) : filename, contentType)
                .orElse(null);
        String note;
        if (transcript != null) {
            note = "已转写，请核对后提交";
        } else if (speechToTextClient.available()) {
            note = "转写服务暂不可用，请手动输入或编辑回答";
        } else {
            note = "当前未启用语音转写，录音已" + (stored ? "保存" : "接收") + "，请手动输入回答";
        }
        return VoiceUploadResult.builder()
                .sessionId(sessionId)
                .audioUri(audioUri)
                .storageEnabled(objectStorage.enabled())
                .stored(stored)
                .transcript(transcript)
                .transcribed(transcript != null)
                .note(note)
                .build();
    }

    private void insertUserMessage(Long sessionId, String answer, String audioUri) {
        if (StringUtils.hasText(audioUri)) {
            try {
                jdbcTemplate.update(
                        "INSERT INTO interview_message(session_id, role, content, audio_uri, created_at) VALUES (?,?,?,?,?)",
                        sessionId, "USER", answer, audioUri, LocalDateTime.now());
                return;
            } catch (Exception ignored) {
                // 迁移未执行时退回无 audio_uri 写入
            }
        }
        jdbcTemplate.update(
                "INSERT INTO interview_message(session_id, role, content, created_at) VALUES (?,?,?,?)",
                sessionId, "USER", answer, LocalDateTime.now());
    }

    private static String guessAudioExt(String filename, String contentType) {
        if (filename != null && filename.contains(".")) {
            String e = filename.substring(filename.lastIndexOf('.') + 1).toLowerCase();
            if (e.matches("[a-z0-9]{2,5}")) {
                return e;
            }
        }
        if (contentType != null) {
            if (contentType.contains("wav")) return "wav";
            if (contentType.contains("mpeg") || contentType.contains("mp3")) return "mp3";
            if (contentType.contains("ogg")) return "ogg";
            if (contentType.contains("mp4") || contentType.contains("m4a")) return "m4a";
        }
        return "webm";
    }

    @Transactional
    public SessionView finish(Long userId, Long sessionId) {
        loadOwnedSession(userId, sessionId);
        Integer existing = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM interview_report WHERE session_id=?", Integer.class, sessionId);
        if (existing != null && existing > 0) {
            SessionView done = SessionView.builder()
                    .sessionId(sessionId)
                    .status("COMPLETED")
                    .report(getReport(userId, sessionId))
                    .build();
            eventHub.publish(sessionId, "completed", done);
            return done;
        }

        eventHub.publish(sessionId, "progress", Map.of("stage", "scoring", "message", "正在按 rubric 评分…"));
        Map<String, Object> live = loadOwnedSession(userId, sessionId);
        int used = intVal(live.get("token_used"));
        int budget = intVal(live.get("token_budget"));
        if (budget <= 0) {
            budget = defaultTokenBudget;
        }
        LlmProvider provider = providers.stream()
                .filter(p -> !"template".equals(p.name()))
                .findFirst()
                .orElse(templateLlmProvider);
        boolean isTemplate = "template".equals(provider.name());
        // 预算不足时跳过真实模型，直接模板
        if (!isTemplate && used >= budget) {
            eventHub.publish(sessionId, "progress", Map.of(
                    "stage", "budget",
                    "message", "token 预算不足，降级为模板评分"));
            isTemplate = true;
            provider = templateLlmProvider;
        }
        String system = """
                你是技术面试评分器。只输出一个 JSON 对象（不要 Markdown 代码块），字段：
                totalScore,techScore,depthScore,followupScore,structureScore（均为 0-100 数字）,
                evidence（字符串数组，引用候选人原话或要点）,
                suggestions（字符串数组，可执行改进建议）,
                weaknesses（对象数组，项含 knowledgeCode 与 suggestion；knowledgeCode 优先用 java.oop / arch.layer / java.collection 等已有编码）。
                权重：技术正确性30、分析深度30、追问应对20、表达结构20。不得推断性别年龄等个人属性。
                必须依据下方对话内容评分，禁止无依据地给 0 分。
                """;
        String transcript = loadTranscript(sessionId);
        String userPrompt = "面试会话 #" + sessionId + " 对话如下，请生成结构化评分报告：\n\n" + transcript;
        String traceId = aiCallLogService.newTraceId();
        JsonNode node = null;
        // 首次 + 最多重试 2 次
        for (int attempt = 0; attempt < 3 && !isTemplate; attempt++) {
            long t0 = System.currentTimeMillis();
            try {
                eventHub.publish(sessionId, "progress", Map.of(
                        "stage", "model",
                        "message", "模型调用中（第 " + (attempt + 1) + " 次）…",
                        "attempt", attempt + 1));
                String raw = provider.complete(system, userPrompt);
                node = reportSchemaValidator.parseAndValidate(raw);
                int pt = estimateTokens(system + userPrompt);
                int ct = estimateTokens(raw);
                addTokens(sessionId, pt + ct);
                aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                        .traceId(traceId)
                        .userId(userId)
                        .sessionId(sessionId)
                        .scene("interview_report")
                        .provider(provider.name())
                        .model(provider.name())
                        .templateVersion("rubric-v1")
                        .promptTokens(pt)
                        .completionTokens(ct)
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
                        .sessionId(sessionId)
                        .scene("interview_report")
                        .provider(provider.name())
                        .model(provider.name())
                        .templateVersion("rubric-v1")
                        .latencyMs((int) (System.currentTimeMillis() - t0))
                        .success(false)
                        .schemaOk(false)
                        .degraded(false)
                        .errorMessage(ex.getMessage())
                        .build());
                if (attempt == 2) {
                    break;
                }
            }
        }
        if (node == null) {
            long t0 = System.currentTimeMillis();
            try {
                eventHub.publish(sessionId, "progress", Map.of(
                        "stage", "fallback",
                        "message", "模型不可用或校验失败，降级为模板结果"));
                String raw = templateLlmProvider.complete(system, userPrompt);
                node = reportSchemaValidator.parseAndValidate(raw);
                isTemplate = true;
                int pt = estimateTokens(system + userPrompt);
                int ct = estimateTokens(raw);
                addTokens(sessionId, pt + ct);
                aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                        .traceId(traceId)
                        .userId(userId)
                        .sessionId(sessionId)
                        .scene("interview_report")
                        .provider("template")
                        .model("template")
                        .templateVersion("rubric-v1")
                        .promptTokens(pt)
                        .completionTokens(ct)
                        .latencyMs((int) (System.currentTimeMillis() - t0))
                        .success(true)
                        .schemaOk(true)
                        .degraded(true)
                        .build());
            } catch (Exception e) {
                aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                        .traceId(traceId)
                        .userId(userId)
                        .sessionId(sessionId)
                        .scene("interview_report")
                        .provider("template")
                        .model("template")
                        .templateVersion("rubric-v1")
                        .latencyMs((int) (System.currentTimeMillis() - t0))
                        .success(false)
                        .schemaOk(false)
                        .degraded(true)
                        .errorMessage(e.getMessage())
                        .build());
                eventHub.publish(sessionId, "error", Map.of("message", "AI 输出结构校验失败"));
                throw new BizException(ErrorCode.AI_SCHEMA_INVALID);
            }
        }
        jdbcTemplate.update(
                "UPDATE interview_session SET status='COMPLETED', finished_at=? WHERE id=?",
                LocalDateTime.now(), sessionId);
        jdbcTemplate.update(
                """
                INSERT INTO interview_report(session_id, user_id, total_score, tech_score, depth_score, followup_score, structure_score,
                  evidence_json, suggestions_json, is_template, created_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,?)
                """,
                sessionId, userId,
                scoreOf(node, "totalScore"),
                scoreOf(node, "techScore"),
                scoreOf(node, "depthScore"),
                scoreOf(node, "followupScore"),
                scoreOf(node, "structureScore"),
                jsonArrayText(node.path("evidence")),
                jsonArrayText(node.path("suggestions")),
                isTemplate,
                LocalDateTime.now());

        // 薄弱点回链
        JsonNode weaknesses = node.path("weaknesses");
        if (weaknesses.isArray()) {
            for (JsonNode w : weaknesses) {
                String code = w.path("knowledgeCode").asText();
                Long kpId = jdbcTemplate.query(
                        "SELECT id FROM knowledge_point WHERE code=?",
                        rs -> rs.next() ? rs.getLong(1) : null,
                        code);
                if (kpId != null) {
                    jdbcTemplate.update(
                            "INSERT INTO weakness(user_id, knowledge_point_id, source_type, source_id, severity, suggestion, created_at) VALUES (?,?,?,?,?,?,?)",
                            userId, kpId, "INTERVIEW", sessionId, 2, w.path("suggestion").asText(), LocalDateTime.now());
                }
            }
        }

        Map<String, Object> after = loadOwnedSession(userId, sessionId);
        SessionView completed = SessionView.builder()
                .sessionId(sessionId)
                .status("COMPLETED")
                .tokenUsed(intVal(after.get("token_used")))
                .tokenBudget(intVal(after.get("token_budget")))
                .report(getReport(userId, sessionId))
                .build();
        GrowthAwarder awarder = growthAwarder.getIfAvailable();
        if (awarder != null) {
            awarder.award(userId, "INTERVIEW_COMPLETE", "INTERVIEW", String.valueOf(sessionId));
        }
        eventHub.publish(sessionId, "completed", completed);
        return completed;
    }

    /** 供 SSE 订阅前校验会话归属（会话可尚未生成报告） */
    public void assertOwned(Long userId, Long sessionId) {
        loadOwnedSession(userId, sessionId);
    }

    /** 导出报告到对象存储（MinIO）；未启用时仅返回 JSON 正文 */
    public ExportResult exportReport(Long userId, Long sessionId) {
        ReportView report = getReport(userId, sessionId);
        try {
            String json = objectMapper.writerWithDefaultPrettyPrinter().writeValueAsString(report);
            String objectKey = null;
            if (objectStorage.enabled()) {
                String key = "reports/" + userId + "/interview-" + sessionId + ".json";
                objectStorage.put(key, json.getBytes(StandardCharsets.UTF_8), "application/json");
                objectKey = objectStorage.toUri(key);
            }
            return ExportResult.builder()
                    .sessionId(sessionId)
                    .objectKey(objectKey)
                    .storageEnabled(objectStorage.enabled())
                    .json(json)
                    .build();
        } catch (Exception e) {
            throw new BizException(ErrorCode.BAD_REQUEST, "报告导出失败: " + e.getMessage());
        }
    }

    public ReportView getReport(Long userId, Long sessionId) {
        loadOwnedSession(userId, sessionId);
        return jdbcTemplate.query(
                "SELECT * FROM interview_report WHERE session_id=?",
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "报告不存在");
                    }
                    List<WeaknessLink> links = jdbcTemplate.query(
                            """
                            SELECT w.id, kp.id AS kp_id, kp.code, kp.name, w.suggestion
                            FROM weakness w
                            JOIN knowledge_point kp ON kp.id = w.knowledge_point_id
                            WHERE w.user_id=? AND w.source_type='INTERVIEW' AND w.source_id=?
                            """,
                            (r, i) -> {
                                long kpId = r.getLong("kp_id");
                                return WeaknessLink.builder()
                                        .weaknessId(r.getLong("id"))
                                        .knowledgePointId(kpId)
                                        .knowledgeCode(r.getString("code"))
                                        .knowledgeName(r.getString("name"))
                                        .suggestion(r.getString("suggestion"))
                                        .relatedLessons(loadRelatedLessons(kpId))
                                        .relatedProblems(loadRelatedProblems(kpId))
                                        .build();
                            },
                            userId, sessionId);
                    return ReportView.builder()
                            .sessionId(sessionId)
                            .totalScore(rs.getBigDecimal("total_score"))
                            .techScore(rs.getBigDecimal("tech_score"))
                            .depthScore(rs.getBigDecimal("depth_score"))
                            .followupScore(rs.getBigDecimal("followup_score"))
                            .structureScore(rs.getBigDecimal("structure_score"))
                            .evidenceJson(rs.getString("evidence_json"))
                            .suggestionsJson(rs.getString("suggestions_json"))
                            .templateResult(rs.getBoolean("is_template"))
                            .weaknesses(links)
                            .build();
                },
                sessionId);
    }

    private Map<String, Object> loadOwnedSession(Long userId, Long sessionId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT * FROM interview_session WHERE id=?", sessionId);
        if (rows.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "会话不存在");
        }
        Map<String, Object> session = rows.get(0);
        if (!userId.equals(((Number) session.get("user_id")).longValue())) {
            throw new BizException(ErrorCode.FORBIDDEN, "无权访问他人面试会话");
        }
        return session;
    }

    private String loadTranscript(Long sessionId) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT role, content FROM interview_message WHERE session_id=? ORDER BY id",
                sessionId);
        if (rows.isEmpty()) {
            return "（无对话记录）";
        }
        StringBuilder sb = new StringBuilder();
        for (Map<String, Object> row : rows) {
            sb.append(row.get("role")).append(": ").append(row.get("content")).append("\n");
        }
        return sb.toString().trim();
    }

    private static BigDecimal scoreOf(JsonNode node, String field) {
        JsonNode v = node.path(field);
        if (v.isNumber()) {
            return v.decimalValue();
        }
        if (v.isTextual()) {
            try {
                return new BigDecimal(v.asText().trim());
            } catch (Exception ignored) {
                return BigDecimal.ZERO;
            }
        }
        return BigDecimal.ZERO;
    }

    private static String jsonArrayText(JsonNode node) {
        if (node == null || node.isMissingNode() || node.isNull()) {
            return "[]";
        }
        if (node.isArray()) {
            return node.toString();
        }
        if (node.isTextual()) {
            String t = node.asText();
            return t.startsWith("[") ? t : "[\"" + t.replace("\"", "\\\"") + "\"]";
        }
        return node.toString();
    }

    /** MVP 粗估：约 4 字符 ≈ 1 token */
    private static int estimateTokens(String text) {
        if (text == null || text.isEmpty()) {
            return 0;
        }
        return Math.max(1, text.length() / 4);
    }

    private void addTokens(Long sessionId, int delta) {
        if (delta <= 0) {
            return;
        }
        jdbcTemplate.update(
                "UPDATE interview_session SET token_used = COALESCE(token_used,0) + ? WHERE id=?",
                delta, sessionId);
    }

    private static int intVal(Object v) {
        if (v == null) {
            return 0;
        }
        if (v instanceof Number n) {
            return n.intValue();
        }
        try {
            return Integer.parseInt(String.valueOf(v));
        } catch (Exception e) {
            return 0;
        }
    }

    private List<RelatedLessonRef> loadRelatedLessons(long knowledgePointId) {
        return jdbcTemplate.query(
                """
                SELECT c.slug AS course_slug, l.slug AS lesson_slug, l.title AS lesson_title
                FROM lesson_knowledge lk
                JOIN lesson l ON l.id = lk.lesson_id AND l.status='PUBLISHED'
                JOIN course c ON c.id = l.course_id AND c.status='PUBLISHED'
                WHERE lk.knowledge_point_id=?
                ORDER BY l.id LIMIT 5
                """,
                (rs, i) -> RelatedLessonRef.builder()
                        .courseSlug(rs.getString("course_slug"))
                        .lessonSlug(rs.getString("lesson_slug"))
                        .lessonTitle(rs.getString("lesson_title"))
                        .build(),
                knowledgePointId);
    }

    private List<RelatedProblemRef> loadRelatedProblems(long knowledgePointId) {
        return jdbcTemplate.query(
                """
                SELECT p.id, p.slug, p.title, p.difficulty
                FROM problem_knowledge pk
                JOIN problem p ON p.id = pk.problem_id AND p.status='PUBLISHED'
                WHERE pk.knowledge_point_id=?
                ORDER BY p.id LIMIT 5
                """,
                (rs, i) -> RelatedProblemRef.builder()
                        .id(rs.getLong("id"))
                        .slug(rs.getString("slug"))
                        .title(rs.getString("title"))
                        .difficulty(rs.getString("difficulty"))
                        .build(),
                knowledgePointId);
    }

    @Data
    public static class StartRequest {
        private String targetRole;
        private String difficulty;
        private String topic;
    }

    @Data
    @Builder
    public static class ExportResult {
        private Long sessionId;
        private String objectKey;
        private boolean storageEnabled;
        private String json;
    }

    @Data
    @Builder
    public static class VoiceUploadResult {
        private Long sessionId;
        private String audioUri;
        private boolean storageEnabled;
        private boolean stored;
        private String transcript;
        private boolean transcribed;
        private String note;
    }

    @Data
    @Builder
    public static class SessionView {
        private Long sessionId;
        private String status;
        private String currentQuestion;
        private Integer remainingQuestions;
        private Integer tokenUsed;
        private Integer tokenBudget;
        private ReportView report;
    }

    @Data
    @Builder
    public static class ReportView {
        private Long sessionId;
        private BigDecimal totalScore;
        private BigDecimal techScore;
        private BigDecimal depthScore;
        private BigDecimal followupScore;
        private BigDecimal structureScore;
        private String evidenceJson;
        private String suggestionsJson;
        private boolean templateResult;
        private List<WeaknessLink> weaknesses;
    }

    @Data
    @Builder
    public static class WeaknessLink {
        private Long weaknessId;
        private Long knowledgePointId;
        private String knowledgeCode;
        private String knowledgeName;
        private String suggestion;
        private List<RelatedLessonRef> relatedLessons;
        private List<RelatedProblemRef> relatedProblems;
    }

    @Data
    @Builder
    public static class RelatedLessonRef {
        private String courseSlug;
        private String lessonSlug;
        private String lessonTitle;
    }

    @Data
    @Builder
    public static class RelatedProblemRef {
        private Long id;
        private String slug;
        private String title;
        private String difficulty;
    }
}
