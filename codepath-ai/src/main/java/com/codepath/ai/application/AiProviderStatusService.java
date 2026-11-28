package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.ai.infrastructure.SpeechToTextClient;
import com.codepath.ai.infrastructure.TextToSpeechClient;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AiProviderStatusService {

    private final List<LlmProvider> providers;
    private final SpeechToTextClient speechToTextClient;
    private final TextToSpeechClient textToSpeechClient;

    @Value("${codepath.ai.openai.enabled:}")
    private String openaiEnabledFlag;

    @Value("${codepath.ai.openai.api-key:}")
    private String apiKey;

    @Value("${codepath.ai.openai.base-url:https://api.openai.com/v1}")
    private String baseUrl;

    @Value("${codepath.ai.openai.model:gpt-4o-mini}")
    private String model;

    public StatusView status() {
        boolean keyOk = apiKey != null && !apiKey.isBlank();
        boolean forcedOff = "false".equalsIgnoreCase(openaiEnabledFlag == null ? "" : openaiEnabledFlag.trim());
        boolean forcedOn = "true".equalsIgnoreCase(openaiEnabledFlag == null ? "" : openaiEnabledFlag.trim());
        boolean providerRegistered = providers.stream().anyMatch(p -> !"template".equals(p.name()));
        List<String> names = providers.stream().map(LlmProvider::name).toList();
        String active = names.stream()
                .filter(n -> !"template".equals(n))
                .findFirst()
                .orElse("template");
        String hint;
        if (forcedOff) {
            hint = "CODEPATH_OPENAI_ENABLED=false，强制模板降级";
        } else if (providerRegistered) {
            hint = "真实 Provider 已注册；调用失败会降级模板并写 ai_call_log.degraded";
        } else if (!keyOk) {
            hint = "未配置 CODEPATH_OPENAI_API_KEY，使用模板评分；配置密钥后将自动启用（可用 ENABLED=false 关闭）";
        } else {
            hint = "已配置密钥但 Provider 未注册，请检查启动日志";
        }
        return StatusView.builder()
                .openaiEnabled(forcedOn || (providerRegistered && !forcedOff))
                .apiKeyConfigured(keyOk)
                .baseUrl(baseUrl)
                .model(model)
                .registeredProviders(names)
                .preferredProvider(active)
                .usingTemplateFallback("template".equals(active))
                .speech(Map.of("sttAvailable", speechToTextClient.available()))
                .tts(textToSpeechClient.status())
                .hint(hint)
                .build();
    }

    @Data
    @Builder
    public static class StatusView {
        private boolean openaiEnabled;
        private boolean apiKeyConfigured;
        private String baseUrl;
        private String model;
        private List<String> registeredProviders;
        private String preferredProvider;
        private boolean usingTemplateFallback;
        private Map<String, Object> speech;
        private Map<String, Object> tts;
        private String hint;
    }
}
