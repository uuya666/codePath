package com.codepath.ai.infrastructure;

import java.util.function.Consumer;

/**
 * 统一模型 Provider 接口。业务代码不得直接依赖厂商 SDK。
 */
public interface LlmProvider {
    String name();

    String complete(String systemPrompt, String userPrompt);

    /**
     * 流式补全：每段增量回调 onDelta；默认实现为一次 {@link #complete} 后整段回调。
     * @return 完整文本
     */
    default String streamComplete(String systemPrompt, String userPrompt, Consumer<String> onDelta) {
        String all = complete(systemPrompt, userPrompt);
        if (onDelta != null && all != null && !all.isEmpty()) {
            onDelta.accept(all);
        }
        return all == null ? "" : all;
    }
}
