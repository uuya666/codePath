package com.codepath.ai.application;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * 按用户薄弱点 / 错题关联知识点组装面试题计划；不足时用默认题库补齐。
 * 追问可由 LLM 自适应生成，本题库作开场与降级。
 */
@Component
@RequiredArgsConstructor
public class InterviewPlanBuilder {

    public static final int DEFAULT_MAX_FOLLOWUPS = 2;

    private static final List<QuestionSeed> DEFAULT_BANK = List.of(
            new QuestionSeed("java.oop", "请解释面向对象的三大特性，并各举一个边界例子。"),
            new QuestionSeed("arch.layer", "如何设计一个分层后端服务？模块之间如何依赖？"),
            new QuestionSeed("java.jdk", "JDK 与 JRE 的职责边界是什么？你日常会用哪些排查工具？"),
            new QuestionSeed("http.basics", "GET 与 POST 的语义差异是什么？幂等性如何理解？"),
            new QuestionSeed("java.collection", "HashMap 在并发下可能出现什么问题？你会如何选型？"),
            new QuestionSeed("java.oop", "接口与抽象类分别适合什么场景？请结合可测试性说明。"),
            new QuestionSeed("arch.layer", "如果需要支持多端复用领域逻辑，你会如何调整模块边界？")
    );

    private final JdbcTemplate jdbcTemplate;
    private final ObjectMapper objectMapper;

    public Plan build(Long userId, String topicHint) {
        Set<String> preferred = new LinkedHashSet<>();
        if (StringUtils.hasText(topicHint)) {
            String t = topicHint.trim().toLowerCase();
            for (QuestionSeed s : DEFAULT_BANK) {
                if (s.knowledge().contains(t) || s.text().toLowerCase().contains(t)) {
                    preferred.add(s.knowledge());
                }
            }
        }
        preferred.addAll(loadWeaknessCodes(userId));
        preferred.addAll(loadMistakeCodes(userId));

        List<QuestionSeed> selected = new ArrayList<>();
        Set<String> usedTexts = new LinkedHashSet<>();
        for (String code : preferred) {
            for (QuestionSeed s : DEFAULT_BANK) {
                if (s.knowledge().equals(code) && usedTexts.add(s.text())) {
                    selected.add(s);
                    break;
                }
            }
            if (selected.size() >= 2) {
                break;
            }
        }
        for (QuestionSeed s : DEFAULT_BANK) {
            if (selected.size() >= 2) {
                break;
            }
            if (usedTexts.add(s.text())) {
                selected.add(s);
            }
        }

        ArrayNode questions = objectMapper.createArrayNode();
        int id = 1;
        for (QuestionSeed s : selected) {
            ObjectNode q = objectMapper.createObjectNode();
            q.put("id", id++);
            q.put("text", s.text());
            q.put("knowledge", s.knowledge());
            questions.add(q);
        }
        ObjectNode root = objectMapper.createObjectNode();
        root.set("questions", questions);
        root.put("remaining", questions.size());
        root.put("followupsUsed", 0);
        root.put("maxFollowups", DEFAULT_MAX_FOLLOWUPS);
        // 开场已发出 questions[0]，下一道题库题下标为 1
        root.put("bankCursor", 1);
        root.put("source", preferred.isEmpty() ? "default" : "adaptive");
        ArrayNode src = objectMapper.createArrayNode();
        preferred.forEach(src::add);
        root.set("preferredKnowledge", src);

        QuestionSeed first = selected.get(0);
        return new Plan(root.toString(), first.text(), first.knowledge(), questions.size());
    }

    public PlanMeta meta(String planJson) {
        try {
            JsonNode root = objectMapper.readTree(planJson == null ? "{}" : planJson);
            var arr = root.path("questions");
            int qSize = arr.isArray() ? arr.size() : 0;
            int followupsUsed = root.path("followupsUsed").asInt(0);
            int maxFollowups = root.path("maxFollowups").asInt(DEFAULT_MAX_FOLLOWUPS);
            // 兼容旧 plan：无 bankCursor 时用 followups+答案近似，默认 1
            int bankCursor = root.has("bankCursor") ? root.path("bankCursor").asInt(1) : 1;
            String persona = root.path("persona").asText("tech");
            List<String> preferred = new ArrayList<>();
            for (JsonNode n : root.path("preferredKnowledge")) {
                if (n.isTextual()) {
                    preferred.add(n.asText());
                }
            }
            List<String> bankTexts = new ArrayList<>();
            if (arr.isArray()) {
                for (JsonNode q : arr) {
                    bankTexts.add(q.path("text").asText(""));
                }
            }
            return new PlanMeta(qSize, followupsUsed, maxFollowups, bankCursor, persona, preferred, bankTexts);
        } catch (Exception e) {
            return new PlanMeta(0, 0, DEFAULT_MAX_FOLLOWUPS, 1, "tech", List.of(), List.of());
        }
    }

    /** 发出下一道题库题（不占用自适应追问配额） */
    public NextQuestion nextBankQuestion(String planJson) {
        try {
            PlanMeta m = meta(planJson);
            var root = objectMapper.readTree(planJson == null ? "{}" : planJson);
            var arr = root.path("questions");
            if (!arr.isArray() || arr.isEmpty()) {
                return NextQuestion.finishFallback();
            }
            int cursor = m.bankCursor();
            if (cursor >= arr.size()) {
                return NextQuestion.done(arr.size());
            }
            var q = arr.get(cursor);
            int remaining = Math.max(0, arr.size() - cursor - 1)
                    + Math.max(0, m.maxFollowups() - m.followupsUsed());
            return NextQuestion.ask(q.path("text").asText(), q.path("knowledge").asText(), remaining, false);
        } catch (Exception e) {
            return NextQuestion.finishFallback();
        }
    }

    /** @deprecated 兼容旧调用：按 userAnswerCount；新逻辑请用 nextBankQuestion + bankCursor */
    public NextQuestion nextAfterAnswer(String planJson, int userAnswerCount) {
        return nextBankQuestion(planJson);
    }

    public String bumpFollowupsUsed(String planJson) {
        return patchInt(planJson, "followupsUsed", meta(planJson).followupsUsed() + 1);
    }

    public String bumpBankCursor(String planJson) {
        return patchInt(planJson, "bankCursor", meta(planJson).bankCursor() + 1);
    }

    public String markAdaptiveSource(String planJson) {
        try {
            JsonNode node = objectMapper.readTree(planJson == null ? "{}" : planJson);
            if (node instanceof ObjectNode on) {
                on.put("source", "llm-adaptive");
                return objectMapper.writeValueAsString(on);
            }
        } catch (Exception ignored) {
            /* keep */
        }
        return planJson;
    }

    private String patchInt(String planJson, String field, int value) {
        try {
            JsonNode node = objectMapper.readTree(planJson == null ? "{}" : planJson);
            if (node instanceof ObjectNode on) {
                on.put(field, value);
                return objectMapper.writeValueAsString(on);
            }
        } catch (Exception ignored) {
            /* keep */
        }
        return planJson;
    }

    private List<String> loadWeaknessCodes(Long userId) {
        return jdbcTemplate.query(
                """
                SELECT kp.code
                FROM weakness w
                JOIN knowledge_point kp ON kp.id = w.knowledge_point_id
                WHERE w.user_id=?
                ORDER BY w.severity DESC, w.created_at DESC
                LIMIT 8
                """,
                (rs, i) -> rs.getString("code"),
                userId);
    }

    private List<String> loadMistakeCodes(Long userId) {
        return jdbcTemplate.query(
                """
                SELECT kp.code
                FROM mistake m
                JOIN problem_knowledge pk ON pk.problem_id = m.problem_id
                JOIN knowledge_point kp ON kp.id = pk.knowledge_point_id
                WHERE m.user_id=?
                ORDER BY m.updated_at DESC
                LIMIT 8
                """,
                (rs, i) -> rs.getString("code"),
                userId);
    }

    public record Plan(String planJson, String firstQuestion, String firstKnowledge, int remaining) {}

    public record PlanMeta(
            int questionCount,
            int followupsUsed,
            int maxFollowups,
            int bankCursor,
            String persona,
            List<String> preferredKnowledge,
            List<String> bankTexts) {}

    public record NextQuestion(
            boolean finished,
            String text,
            String knowledge,
            int remaining,
            boolean llmAdaptive,
            boolean alreadyStreamed) {
        static NextQuestion done(int total) {
            return new NextQuestion(true, null, null, 0, false, false);
        }

        static NextQuestion finishFallback() {
            return new NextQuestion(true, null, null, 0, false, false);
        }

        static NextQuestion ask(String text, String knowledge, int remaining, boolean llm) {
            return new NextQuestion(false, text, knowledge, remaining, llm, false);
        }

        static NextQuestion askStreamed(String text, String knowledge, int remaining) {
            return new NextQuestion(false, text, knowledge, remaining, true, true);
        }
    }

    private record QuestionSeed(String knowledge, String text) {}
}
