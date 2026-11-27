package com.codepath.ai.infrastructure;

/**
 * 统一模型 Provider 接口。业务代码不得直接依赖厂商 SDK。
 */
public interface LlmProvider {
    String name();
    String complete(String systemPrompt, String userPrompt);
}
