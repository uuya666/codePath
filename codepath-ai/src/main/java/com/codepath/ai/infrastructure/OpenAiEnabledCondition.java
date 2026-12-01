package com.codepath.ai.infrastructure;

import org.springframework.context.annotation.Condition;
import org.springframework.context.annotation.ConditionContext;
import org.springframework.core.type.AnnotatedTypeMetadata;

/**
 * enabled=false → 不注册；其余情况一律注册，以便设置面板在运行时填入密钥后无需重启。
 * 未配置密钥时由 {@link com.codepath.ai.application.LlmProviderRouter} 回落到模板。
 */
public class OpenAiEnabledCondition implements Condition {

    @Override
    public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) {
        String enabled = context.getEnvironment()
                .getProperty("codepath.ai.openai.enabled", "")
                .trim();
        return !"false".equalsIgnoreCase(enabled);
    }
}
