package com.codepath.ai.infrastructure;

import org.springframework.context.annotation.Condition;
import org.springframework.context.annotation.ConditionContext;
import org.springframework.core.type.AnnotatedTypeMetadata;
import org.springframework.util.StringUtils;

/**
 * enabled=true → 启用；enabled=false → 关闭；未显式设置时若配置了 api-key 则自动启用。
 */
public class OpenAiEnabledCondition implements Condition {

    @Override
    public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) {
        var env = context.getEnvironment();
        String enabled = env.getProperty("codepath.ai.openai.enabled", "").trim();
        if ("false".equalsIgnoreCase(enabled)) {
            return false;
        }
        if ("true".equalsIgnoreCase(enabled)) {
            return true;
        }
        return StringUtils.hasText(env.getProperty("codepath.ai.openai.api-key", ""));
    }
}
