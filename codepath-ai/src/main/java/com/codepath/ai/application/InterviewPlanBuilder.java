package com.codepath.ai.application;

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
 */
@Component
@RequiredArgsConstructor
public class InterviewPlanBuilder {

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
        root.put("source", preferred.isEmpty() ? "default" : "adaptive");
        ArrayNode src = objectMapper.createArrayNode();
        preferred.forEach(src::add);
        root.set("preferredKnowledge", src);

        QuestionSeed first = selected.get(0);
        return new Plan(root.toString(), first.text(), first.knowledge(), questions.size());
    }

    public NextQuestion nextAfterAnswer(String planJson, int userAnswerCount) {
        try {
            var root = objectMapper.readTree(planJson == null ? "{}" : planJson);
            var arr = root.path("questions");
            if (!arr.isArray() || arr.isEmpty()) {
                return NextQuestion.finishFallback();
            }
            // userAnswerCount 已写入本轮回答后：1 → 出第 2 题；>=questions → 结束
            if (userAnswerCount >= arr.size()) {
                return NextQuestion.done(arr.size());
            }
            var q = arr.get(userAnswerCount);
            int remaining = Math.max(0, arr.size() - userAnswerCount - 1);
            return new NextQuestion(false, q.path("text").asText(), q.path("knowledge").asText(), remaining);
        } catch (Exception e) {
            return NextQuestion.finishFallback();
        }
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

    public record NextQuestion(boolean finished, String text, String knowledge, int remaining) {
        static NextQuestion done(int total) {
            return new NextQuestion(true, null, null, 0);
        }

        static NextQuestion finishFallback() {
            return new NextQuestion(true, null, null, 0);
        }
    }

    private record QuestionSeed(String knowledge, String text) {}
}
