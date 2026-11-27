package com.codepath.ai.infrastructure;

import org.springframework.stereotype.Component;

/**
 * 降级链路末级：模板结果。不得伪装为新的 AI 分析（isTemplate=true）。
 */
@Component
public class TemplateLlmProvider implements LlmProvider {
    @Override
    public String name() {
        return "template";
    }

    @Override
    public String complete(String systemPrompt, String userPrompt) {
        return """
                {
                  "totalScore": 62.0,
                  "techScore": 65.0,
                  "depthScore": 60.0,
                  "followupScore": 58.0,
                  "structureScore": 64.0,
                  "evidence": ["回答覆盖了基本概念，但缺少边界条件讨论"],
                  "weaknesses": [{"knowledgeCode": "java.oop", "suggestion": "复习封装与多态边界案例"}],
                  "suggestions": ["用具体项目例子说明取舍", "主动补充复杂度与失败场景"]
                }
                """;
    }
}
