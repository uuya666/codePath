package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.ai.infrastructure.SpeechToTextClient;
import com.codepath.ai.infrastructure.TextToSpeechClient;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AiProviderStatusService {

    private final List<LlmProvider> providers;
    private final SpeechToTextClient speechToTextClient;
    private final TextToSpeechClient textToSpeechClient;
    private final AiRuntimeSettings aiRuntimeSettings;
    private final LlmProviderRouter llmProviderRouter;

    public StatusView status() {
        AiRuntimeSettings.View runtime = aiRuntimeSettings.view();
        List<String> names = providers.stream().map(LlmProvider::name).toList();
        String active = llmProviderRouter.resolve().name();
        return StatusView.builder()
                .openaiEnabled(runtime.isEnabled() && !runtime.isForcedOff())
                .apiKeyConfigured(runtime.isApiKeyConfigured())
                .baseUrl(runtime.getBaseUrl())
                .model(runtime.getModel())
                .registeredProviders(names)
                .preferredProvider(active)
                .usingTemplateFallback("template".equals(active))
                .speech(Map.of("sttAvailable", speechToTextClient.available()))
                .tts(textToSpeechClient.status())
                .hint(runtime.getHint())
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
