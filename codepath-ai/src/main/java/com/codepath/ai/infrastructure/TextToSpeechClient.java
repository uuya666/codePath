package com.codepath.ai.infrastructure;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;

/**
 * OpenAI 兼容 /audio/speech；未配置或端点不支持时降级，由浏览器 speechSynthesis 接手。
 */
@Component
public class TextToSpeechClient {

    private static final Logger log = LoggerFactory.getLogger(TextToSpeechClient.class);

    private final String baseUrl;
    private final String apiKey;
    private final String model;
    private final String voice;
    private final double speed;
    private final boolean enabled;
    private final ObjectMapper objectMapper;
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    public TextToSpeechClient(
            @Value("${codepath.ai.openai.base-url:https://api.openai.com/v1}") String baseUrl,
            @Value("${codepath.ai.openai.api-key:}") String apiKey,
            @Value("${codepath.ai.tts.model:tts-1}") String model,
            @Value("${codepath.ai.tts.voice:alloy}") String voice,
            @Value("${codepath.ai.tts.speed:1.2}") double speed,
            @Value("${codepath.ai.tts.enabled:}") String enabledRaw,
            ObjectMapper objectMapper) {
        this.baseUrl = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
        this.apiKey = apiKey == null ? "" : apiKey;
        this.model = model;
        this.voice = voice;
        this.speed = Math.min(4.0, Math.max(0.25, speed));
        this.objectMapper = objectMapper;
        if ("false".equalsIgnoreCase(enabledRaw)) {
            this.enabled = false;
        } else if ("true".equalsIgnoreCase(enabledRaw)) {
            this.enabled = !this.apiKey.isBlank();
        } else {
            this.enabled = !this.apiKey.isBlank();
        }
    }

    public boolean available() {
        return enabled && !apiKey.isBlank();
    }

    public Map<String, Object> status() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("available", available());
        m.put("model", model);
        m.put("voice", voice);
        m.put("speed", speed);
        return m;
    }

    public Optional<byte[]> synthesize(String text) {
        if (!available() || text == null || text.isBlank()) {
            return Optional.empty();
        }
        String input = text.trim();
        if (input.length() > 4000) {
            input = input.substring(0, 4000);
        }
        try {
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("model", model);
            body.put("input", input);
            body.put("voice", voice);
            body.put("speed", speed);
            body.put("response_format", "mp3");
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(baseUrl + "/audio/speech"))
                    .timeout(Duration.ofSeconds(60))
                    .header("Authorization", "Bearer " + apiKey)
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(objectMapper.writeValueAsString(body)))
                    .build();
            HttpResponse<byte[]> response = httpClient.send(request, HttpResponse.BodyHandlers.ofByteArray());
            if (response.statusCode() >= 400) {
                String err = response.body() == null ? "" : new String(response.body());
                log.info("tts unavailable HTTP {}: {}", response.statusCode(),
                        err.length() > 160 ? err.substring(0, 160) : err);
                return Optional.empty();
            }
            byte[] audio = response.body();
            if (audio == null || audio.length == 0) {
                return Optional.empty();
            }
            return Optional.of(audio);
        } catch (Exception ex) {
            log.info("tts failed: {}", ex.getMessage());
            return Optional.empty();
        }
    }
}
