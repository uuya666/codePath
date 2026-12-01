package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.ai.infrastructure.TemplateLlmProvider;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.List;

/** 按运行时设置选择真实 Provider 或模板降级。 */
@Component
@RequiredArgsConstructor
public class LlmProviderRouter {

    private final List<LlmProvider> providers;
    private final TemplateLlmProvider templateLlmProvider;
    private final AiRuntimeSettings aiRuntimeSettings;

    public LlmProvider resolve() {
        if (!aiRuntimeSettings.isUsable()) {
            return templateLlmProvider;
        }
        return providers.stream()
                .filter(p -> !"template".equals(p.name()))
                .findFirst()
                .orElse(templateLlmProvider);
    }

    public TemplateLlmProvider template() {
        return templateLlmProvider;
    }
}
