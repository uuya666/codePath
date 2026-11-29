package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.ai.infrastructure.SpeechToTextClient;
import com.codepath.ai.infrastructure.TemplateLlmProvider;
import com.codepath.ai.infrastructure.TextToSpeechClient;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.common.growth.GrowthAwarder;
import com.codepath.common.storage.ObjectStorage;
import org.springframework.beans.factory.ObjectProvider;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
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
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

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
    private final TextToSpeechClient textToSpeechClient;
    private final ObjectProvider<InterviewRtcService> interviewRtcService;

    /** sessionId|textHash -> mp3 */
    private final ConcurrentHashMap<String, byte[]> questionAudioCache = new ConcurrentHashMap<>();

    @Value("${codepath.ai.interview-token-budget:8000}")
    private int defaultTokenBudget;

    @Transactional
    public SessionView start(Long userId, StartRequest req) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        InterviewPlanBuilder.Plan plan = planBuilder.build(userId, req.getTopic());
        String persona = normalizePersona(req.getPersona());
        String opening = withPersona(plan.firstQuestion(), persona);
        String planJson = attachPersona(plan.planJson(), persona);
        int seedTokens = estimateTokens(opening);
        jdbcTemplate.update(
                """
                INSERT INTO interview_session(user_id, target_role, difficulty, topic, status, plan_json,
                  token_used, token_budget, created_at)
                VALUES (?,?,?,?,?,?,?,?,?)
                """,
                userId, req.getTargetRole(), req.getDifficulty(), req.getTopic(), "ACTIVE", planJson,
                seedTokens, defaultTokenBudget, LocalDateTime.now());
        Long sessionId = jdbcTemplate.queryForObject("SELECT MAX(id) FROM interview_session WHERE user_id=?", Long.class, userId);
        jdbcTemplate.update(
                "INSERT INTO interview_message(session_id, role, content, knowledge_codes, created_at) VALUES (?,?,?,?,?)",
                sessionId, "ASSISTANT", opening, plan.firstKnowledge(), LocalDateTime.now());
        return SessionView.builder()
                .sessionId(sessionId)
                .status("ACTIVE")
                .currentQuestion(opening)
                .remainingQuestions(Math.max(0, plan.remaining() - 1))
                .tokenUsed(seedTokens)
                .tokenBudget(defaultTokenBudget)
                .persona(persona)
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
        String planJson = String.valueOf(session.get("plan_json"));
        InterviewPlanBuilder.PlanMeta meta = planBuilder.meta(planJson);

        eventHub.publish(sessionId, "progress", Map.of(
                "stage", "followup",
                "message", "正在根据回答生成追问…"));

        InterviewPlanBuilder.NextQuestion next = resolveNextQuestion(
                userId, sessionId, session, planJson, meta, answers, used, budget);
        if (next.finished()) {
            eventHub.publish(sessionId, "progress", Map.of("stage", "scoring", "message", "回答充分，正在生成报告…"));
            return finish(userId, sessionId);
        }

        String persona = meta.persona() == null ? "tech" : meta.persona();
        String followup = withPersona(next.text(), persona);
        String knowledge = next.knowledge() == null ? "" : next.knowledge();
        if (next.llmAdaptive()) {
            planJson = planBuilder.bumpFollowupsUsed(planBuilder.markAdaptiveSource(planJson));
        } else {
            planJson = planBuilder.bumpBankCursor(planJson);
        }
        jdbcTemplate.update("UPDATE interview_session SET plan_json=? WHERE id=?", planJson, sessionId);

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
                .persona(persona)
                .build();
        if (!next.alreadyStreamed()) {
            publishQuestionDeltas(sessionId, followup);
        } else {
            // 真流式已推正文；再推带角色前缀的最终文本
            eventHub.publish(sessionId, "delta", Map.of("text", followup, "done", true, "stream", true));
        }
        eventHub.publish(sessionId, "question", view);
        return view;
    }

    /**
     * 优先 LLM 自适应追问；失败或模板 Provider 时降级固定题库。
     */
    private InterviewPlanBuilder.NextQuestion resolveNextQuestion(
            Long userId,
            Long sessionId,
            Map<String, Object> session,
            String planJson,
            InterviewPlanBuilder.PlanMeta meta,
            int answers,
            int used,
            int budget) {
        boolean bankDone = meta.bankCursor() >= meta.questionCount();
        boolean followDone = meta.followupsUsed() >= meta.maxFollowups();
        if (bankDone && followDone) {
            return InterviewPlanBuilder.NextQuestion.done(meta.questionCount());
        }

        LlmProvider provider = providers.stream()
                .filter(p -> !"template".equals(p.name()))
                .findFirst()
                .orElse(templateLlmProvider);
        boolean canCallLlm = !"template".equals(provider.name()) && used < budget;

        // 仍有自适应配额时优先 LLM；否则走题库
        if (canCallLlm && !followDone) {
            InterviewPlanBuilder.NextQuestion llmNext = tryLlmFollowup(
                    userId, sessionId, session, planJson, meta, answers, provider);
            if (llmNext != null) {
                return llmNext;
            }
            eventHub.publish(sessionId, "progress", Map.of(
                    "stage", "followup",
                    "message", "追问生成降级为题库"));
        }

        if (!bankDone) {
            return planBuilder.nextBankQuestion(planJson);
        }
        return InterviewPlanBuilder.NextQuestion.done(meta.questionCount());
    }

    private InterviewPlanBuilder.NextQuestion tryLlmFollowup(
            Long userId,
            Long sessionId,
            Map<String, Object> session,
            String planJson,
            InterviewPlanBuilder.PlanMeta meta,
            int answers,
            LlmProvider provider) {
        String preferred = meta.preferredKnowledge() == null || meta.preferredKnowledge().isEmpty()
                ? "java.oop, arch.layer"
                : String.join(", ", meta.preferredKnowledge());
        int bankLeft = Math.max(0, meta.questionCount() - meta.bankCursor());
        int followLeft = Math.max(0, meta.maxFollowups() - meta.followupsUsed());
        String userPrompt = "岗位：" + session.get("target_role")
                + "\n难度：" + session.get("difficulty")
                + "\n主题：" + session.get("topic")
                + "\n角色：" + meta.persona()
                + "\n优先知识点：" + preferred
                + "\n已回答轮次：" + answers
                + "\n题库剩余题数：" + bankLeft
                + "\n剩余自适应追问配额：" + followLeft
                + "\n题库原文（勿原样重复）：\n- " + String.join("\n- ", meta.bankTexts())
                + "\n\n对话：\n" + loadTranscript(sessionId);

        // 纯文本协议便于真流式：结束输出 [[FINISH]]；追问直接输出正文
        String streamSystem = """
                你是技术面试官。根据候选人最新回答决定：
                - 若应结束面试评估：只输出字面量 [[FINISH]]（不要其它字）
                - 若需追问：只输出追问正文（1～3 句），不要角色前缀、不要 JSON、不要 Markdown；
                  可在最后单独一行写 [[KNOWLEDGE:编码]]（如 java.oop）。
                追问须具体可答，禁止重复题库原题；不得推断性别年龄等个人属性。
                """;

        String traceId = aiCallLogService.newTraceId();
        long t0 = System.currentTimeMillis();
        String persona = meta.persona() == null ? "tech" : meta.persona();
        try {
            StringBuilder streamed = new StringBuilder();
            String raw = provider.streamComplete(streamSystem, userPrompt, chunk -> {
                if (chunk == null || chunk.isEmpty()) {
                    return;
                }
                streamed.append(chunk);
                String soFar = streamed.toString().trim();
                if (soFar.startsWith("[[FINISH]]") || soFar.equals("[[FINISH]]")) {
                    return;
                }
                String visible = stripKnowledgeTag(soFar);
                if (!StringUtils.hasText(visible)) {
                    return;
                }
                eventHub.publish(sessionId, "delta", Map.of(
                        "text", withPersona(visible, persona),
                        "done", false,
                        "stream", true));
            });
            int pt = estimateTokens(streamSystem + userPrompt);
            int ct = estimateTokens(raw);
            addTokens(sessionId, pt + ct);
            aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                    .traceId(traceId)
                    .userId(userId)
                    .sessionId(sessionId)
                    .scene("interview_followup")
                    .provider(provider.name())
                    .model(provider.name())
                    .templateVersion("followup-stream-v1")
                    .promptTokens(pt)
                    .completionTokens(ct)
                    .latencyMs((int) (System.currentTimeMillis() - t0))
                    .success(true)
                    .schemaOk(true)
                    .degraded(false)
                    .build());

            return interpretFollowupText(raw, planJson, meta);
        } catch (Exception streamEx) {
            // 流式失败：回退 JSON complete
            logFollowupFailure(traceId, userId, sessionId, provider, t0, streamEx, true);
            return tryLlmFollowupJsonFallback(userId, sessionId, session, planJson, meta, answers, provider, userPrompt);
        }
    }

    private InterviewPlanBuilder.NextQuestion tryLlmFollowupJsonFallback(
            Long userId,
            Long sessionId,
            Map<String, Object> session,
            String planJson,
            InterviewPlanBuilder.PlanMeta meta,
            int answers,
            LlmProvider provider,
            String userPrompt) {
        String system = """
                你是技术面试官。只输出一个 JSON 对象（不要 Markdown），字段：
                action（ASK 或 FINISH）,
                question（追问原文，action=ASK 时必填，一句到三句，不要角色前缀）,
                knowledge（知识点编码，如 java.oop / arch.layer / java.collection，可空字符串）,
                reason（简短原因）.
                规则：依据候选人最新回答决定深入追问或结束；追问须具体、可回答，禁止重复已问原题；
                不得推断性别年龄等个人属性。若信息已足够评估或达到轮次上限，选 FINISH。
                """;
        String traceId = aiCallLogService.newTraceId();
        long t0 = System.currentTimeMillis();
        try {
            String raw = provider.complete(system, userPrompt);
            JsonNode node = parseFollowupJson(raw);
            String action = node.path("action").asText("ASK").trim().toUpperCase();
            int pt = estimateTokens(system + userPrompt);
            int ct = estimateTokens(raw);
            addTokens(sessionId, pt + ct);
            aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                    .traceId(traceId)
                    .userId(userId)
                    .sessionId(sessionId)
                    .scene("interview_followup")
                    .provider(provider.name())
                    .model(provider.name())
                    .templateVersion("followup-v1")
                    .promptTokens(pt)
                    .completionTokens(ct)
                    .latencyMs((int) (System.currentTimeMillis() - t0))
                    .success(true)
                    .schemaOk(true)
                    .degraded(true)
                    .build());
            if ("FINISH".equals(action)) {
                if (meta.bankCursor() < meta.questionCount()) {
                    return planBuilder.nextBankQuestion(planJson);
                }
                return InterviewPlanBuilder.NextQuestion.done(meta.questionCount());
            }
            String q = node.path("question").asText("").trim();
            String knowledge = node.path("knowledge").asText("");
            return buildAskOrBank(q, knowledge, planJson, meta, false);
        } catch (Exception ex) {
            logFollowupFailure(traceId, userId, sessionId, provider, t0, ex, false);
            return null;
        }
    }

    private InterviewPlanBuilder.NextQuestion interpretFollowupText(
            String raw, String planJson, InterviewPlanBuilder.PlanMeta meta) {
        String t = raw == null ? "" : raw.trim();
        if (t.startsWith("[[FINISH]]") || "[[FINISH]]".equalsIgnoreCase(t)) {
            if (meta.bankCursor() < meta.questionCount()) {
                return planBuilder.nextBankQuestion(planJson);
            }
            return InterviewPlanBuilder.NextQuestion.done(meta.questionCount());
        }
        String knowledge = "";
        int k = t.lastIndexOf("[[KNOWLEDGE:");
        if (k >= 0) {
            int end = t.indexOf("]]", k);
            if (end > k) {
                knowledge = t.substring(k + "[[KNOWLEDGE:".length(), end).trim();
                t = t.substring(0, k).trim();
            }
        }
        return buildAskOrBank(t, knowledge, planJson, meta, true);
    }

    private InterviewPlanBuilder.NextQuestion buildAskOrBank(
            String q, String knowledge, String planJson, InterviewPlanBuilder.PlanMeta meta, boolean streamed) {
        if (!StringUtils.hasText(q) || q.length() < 8) {
            return null;
        }
        for (String bank : meta.bankTexts()) {
            if (bank != null && !bank.isBlank()
                    && (q.equals(bank) || (q.length() > 20 && (q.contains(bank) || bank.contains(q))))) {
                if (meta.bankCursor() < meta.questionCount()) {
                    return planBuilder.nextBankQuestion(planJson);
                }
                return InterviewPlanBuilder.NextQuestion.done(meta.questionCount());
            }
        }
        int remaining = Math.max(0, meta.questionCount() - meta.bankCursor())
                + Math.max(0, meta.maxFollowups() - meta.followupsUsed() - 1);
        if (streamed) {
            return InterviewPlanBuilder.NextQuestion.askStreamed(q, knowledge, remaining);
        }
        return InterviewPlanBuilder.NextQuestion.ask(q, knowledge, remaining, true);
    }

    private static String stripKnowledgeTag(String text) {
        if (text == null) {
            return "";
        }
        int k = text.lastIndexOf("[[KNOWLEDGE:");
        if (k >= 0) {
            return text.substring(0, k).trim();
        }
        if (text.startsWith("[[FINISH]]")) {
            return "";
        }
        return text.trim();
    }

    private void logFollowupFailure(
            String traceId, Long userId, Long sessionId, LlmProvider provider,
            long t0, Exception ex, boolean streaming) {
        aiCallLogService.record(AiCallLogService.AiCallRecord.builder()
                .traceId(traceId)
                .userId(userId)
                .sessionId(sessionId)
                .scene("interview_followup")
                .provider(provider.name())
                .model(provider.name())
                .templateVersion(streaming ? "followup-stream-v1" : "followup-v1")
                .latencyMs((int) (System.currentTimeMillis() - t0))
                .success(false)
                .schemaOk(false)
                .degraded(true)
                .errorMessage(ex.getMessage())
                .build());
    }

    private JsonNode parseFollowupJson(String raw) throws Exception {
        String t = raw == null ? "" : raw.trim();
        if (t.startsWith("```")) {
            int start = t.indexOf('{');
            int end = t.lastIndexOf('}');
            if (start >= 0 && end > start) {
                t = t.substring(start, end + 1);
            }
        }
        JsonNode node = objectMapper.readTree(t);
        if (!node.isObject() || !node.has("action")) {
            throw new IllegalArgumentException("followup schema incomplete");
        }
        return node;
    }

    /** 题库降级：按词块推送 delta */
    private void publishQuestionDeltas(Long sessionId, String followup) {
        if (!StringUtils.hasText(followup)) {
            return;
        }
        StringBuilder buf = new StringBuilder();
        int n = followup.length();
        int i = 0;
        while (i < n) {
            int end = Math.min(n, i + 12);
            // 尽量在标点处切开
            for (int j = i + 4; j < end; j++) {
                char c = followup.charAt(j);
                if ("，。？！；、,.!;?".indexOf(c) >= 0) {
                    end = j + 1;
                    break;
                }
            }
            buf.append(followup, i, end);
            i = end;
            eventHub.publish(sessionId, "delta", Map.of(
                    "text", buf.toString(),
                    "done", i >= n));
        }
    }

    /**
     * 面试官当前问题 TTS（mp3）。无云端 TTS 时返回 empty，前端回退浏览器朗读。
     */
    public Optional<byte[]> synthesizeQuestionAudio(Long userId, Long sessionId, String overrideText) {
        loadOwnedSession(userId, sessionId);
        String text = StringUtils.hasText(overrideText) ? overrideText.trim() : currentQuestionText(sessionId);
        if (!StringUtils.hasText(text)) {
            return Optional.empty();
        }
        if (!textToSpeechClient.available()) {
            return Optional.empty();
        }
        String cacheKey = sessionId + "|" + Integer.toHexString(text.hashCode());
        byte[] cached = questionAudioCache.get(cacheKey);
        if (cached != null && cached.length > 0) {
            notifyTtsReady(sessionId, text);
            return Optional.of(cached);
        }
        Optional<byte[]> audio = textToSpeechClient.synthesize(text);
        audio.ifPresent(bytes -> {
            if (questionAudioCache.size() > 64) {
                questionAudioCache.clear();
            }
            questionAudioCache.put(cacheKey, bytes);
            notifyTtsReady(sessionId, text);
        });
        return audio;
    }

    private void notifyTtsReady(Long sessionId, String text) {
        InterviewRtcService rtc = interviewRtcService.getIfAvailable();
        if (rtc != null) {
            try {
                rtc.notifyInterviewerTtsReady(sessionId, text);
            } catch (Exception ignored) {
                /* 通知失败不影响音频响应 */
            }
        }
    }

    private String currentQuestionText(Long sessionId) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                """
                SELECT content FROM interview_message
                WHERE session_id=? AND role='ASSISTANT'
                ORDER BY id DESC LIMIT 1
                """,
                sessionId);
        if (rows.isEmpty()) {
            return null;
        }
        Object c = rows.get(0).get("content");
        return c == null ? null : String.valueOf(c);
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
                        "message", "模型评分流式生成中（第 " + (attempt + 1) + " 次）…",
                        "attempt", attempt + 1));
                StringBuilder streamed = new StringBuilder();
                final int[] lastEmit = {0};
                final int attemptNo = attempt + 1;
                String raw = provider.streamComplete(system, userPrompt, chunk -> {
                    if (chunk == null || chunk.isEmpty()) {
                        return;
                    }
                    streamed.append(chunk);
                    int n = streamed.length();
                    if (n - lastEmit[0] < 48 && n < 120) {
                        return;
                    }
                    lastEmit[0] = n;
                    String preview = streamed.toString();
                    if (preview.length() > 1200) {
                        preview = preview.substring(0, 1200) + "\n…";
                    }
                    eventHub.publish(sessionId, "progress", Map.of(
                            "stage", "model_stream",
                            "message", "报告生成中… " + n + " 字符",
                            "chars", n,
                            "preview", preview,
                            "attempt", attemptNo));
                });
                if (!StringUtils.hasText(raw)) {
                    raw = streamed.toString();
                }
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

    /** 当前用户面试历史（新 → 旧） */
    public List<SessionSummary> listSessions(Long userId, int limit) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        int lim = Math.min(Math.max(limit, 1), 50);
        return jdbcTemplate.query(
                """
                SELECT s.id, s.target_role, s.difficulty, s.topic, s.status, s.created_at, s.finished_at,
                       r.total_score, r.is_template
                FROM interview_session s
                LEFT JOIN interview_report r ON r.session_id = s.id
                WHERE s.user_id = ? AND s.status <> 'DELETED'
                ORDER BY s.id DESC
                LIMIT ?
                """,
                (rs, i) -> SessionSummary.builder()
                        .sessionId(rs.getLong("id"))
                        .targetRole(rs.getString("target_role"))
                        .difficulty(rs.getString("difficulty"))
                        .topic(rs.getString("topic"))
                        .status(rs.getString("status"))
                        .createdAt(rs.getTimestamp("created_at") == null ? null : rs.getTimestamp("created_at").toLocalDateTime().toString())
                        .finishedAt(rs.getTimestamp("finished_at") == null ? null : rs.getTimestamp("finished_at").toLocalDateTime().toString())
                        .totalScore(rs.getBigDecimal("total_score"))
                        .templateResult(rs.getObject("is_template") != null && rs.getBoolean("is_template"))
                        .hasReport(rs.getObject("total_score") != null)
                        .build(),
                userId, lim);
    }

    /** 作者软删除面试历史（status → DELETED）。 */
    public void deleteOwn(Long userId, Long sessionId) {
        Map<String, Object> session = loadOwnedSession(userId, sessionId);
        if ("DELETED".equals(String.valueOf(session.get("status")))) {
            return;
        }
        int n = jdbcTemplate.update(
                "UPDATE interview_session SET status='DELETED' WHERE id=? AND user_id=?",
                sessionId, userId);
        if (n == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "会话不存在");
        }
    }

    /** 打开已有会话：进行中可续答，已完成带回报告 */
    public SessionView openSession(Long userId, Long sessionId) {
        Map<String, Object> session = loadOwnedSession(userId, sessionId);
        String status = String.valueOf(session.get("status"));
        if ("DELETED".equals(status)) {
            throw new BizException(ErrorCode.NOT_FOUND, "会话不存在");
        }
        String persona = extractPersona(session.get("plan_json"));
        String currentQuestion = loadLastAssistantMessage(sessionId);
        int remaining = estimateRemaining(session.get("plan_json"), sessionId);
        SessionView.SessionViewBuilder builder = SessionView.builder()
                .sessionId(sessionId)
                .status(status)
                .currentQuestion(currentQuestion)
                .remainingQuestions(Math.max(0, remaining))
                .tokenUsed(intVal(session.get("token_used")))
                .tokenBudget(intVal(session.get("token_budget")))
                .persona(persona);
        if ("COMPLETED".equals(status)) {
            try {
                builder.report(getReport(userId, sessionId));
            } catch (BizException ignored) {
                /* 报告尚未落库时仍允许打开会话摘要 */
            }
        }
        return builder.build();
    }

    private String loadLastAssistantMessage(Long sessionId) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                """
                SELECT content FROM interview_message
                WHERE session_id=? AND role='ASSISTANT'
                ORDER BY id DESC LIMIT 1
                """,
                sessionId);
        if (rows.isEmpty()) {
            return null;
        }
        Object content = rows.get(0).get("content");
        return content == null ? null : String.valueOf(content);
    }

    private int estimateRemaining(Object planJson, Long sessionId) {
        int planned = 0;
        try {
            if (planJson != null && StringUtils.hasText(String.valueOf(planJson))) {
                JsonNode root = objectMapper.readTree(String.valueOf(planJson));
                JsonNode qs = root.path("questions");
                if (qs.isArray()) {
                    planned = qs.size();
                } else if (root.path("remaining").isNumber()) {
                    return Math.max(0, root.path("remaining").asInt());
                }
            }
        } catch (Exception ignored) {
            /* fall through */
        }
        if (planned <= 0) {
            return 0;
        }
        Integer asked = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM interview_message WHERE session_id=? AND role='ASSISTANT'",
                Integer.class,
                sessionId);
        return Math.max(0, planned - (asked == null ? 0 : asked));
    }

    private String extractPersona(Object planJson) {
        try {
            if (planJson == null || !StringUtils.hasText(String.valueOf(planJson))) {
                return "tech";
            }
            JsonNode root = objectMapper.readTree(String.valueOf(planJson));
            String p = root.path("persona").asText(null);
            return normalizePersona(p);
        } catch (Exception e) {
            return "tech";
        }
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
        if ("DELETED".equals(String.valueOf(session.get("status")))) {
            throw new BizException(ErrorCode.NOT_FOUND, "会话不存在");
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

    private static String normalizePersona(String persona) {
        if (!StringUtils.hasText(persona)) {
            return "tech";
        }
        String p = persona.trim().toLowerCase();
        return switch (p) {
            case "hr", "manager", "tech" -> p;
            default -> "tech";
        };
    }

    private static String withPersona(String question, String persona) {
        return switch (persona) {
            case "hr" -> "【HR 面试官】请用项目经历说明：" + question;
            case "manager" -> "【业务/团队负责人】请从交付与协作角度回答：" + question;
            default -> "【技术面试官】" + question;
        };
    }

    private String attachPersona(String planJson, String persona) {
        try {
            var root = objectMapper.readTree(planJson == null ? "{}" : planJson);
            if (root instanceof ObjectNode on) {
                on.put("persona", persona);
                return objectMapper.writeValueAsString(on);
            }
        } catch (Exception ignored) {
            // keep original
        }
        return planJson;
    }

    @Data
    public static class StartRequest {
        private String targetRole;
        private String difficulty;
        private String topic;
        /** tech | hr | manager */
        private String persona;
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
    public static class SessionSummary {
        private Long sessionId;
        private String targetRole;
        private String difficulty;
        private String topic;
        private String status;
        private String createdAt;
        private String finishedAt;
        private BigDecimal totalScore;
        private boolean templateResult;
        private boolean hasReport;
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
        private String persona;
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
