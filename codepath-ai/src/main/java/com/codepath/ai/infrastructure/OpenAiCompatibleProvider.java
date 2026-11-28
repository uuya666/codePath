package com.codepath.ai.infrastructure;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Conditional;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Consumer;

/**
 * OpenAI 兼容 Provider。业务代码只依赖 {@link LlmProvider}，不直接绑厂商 SDK。
 * 见 {@link OpenAiEnabledCondition}：显式 enabled 或配置了 api-key 时注册。
 */
@Component
@Conditional(OpenAiEnabledCondition.class)
public class OpenAiCompatibleProvider implements LlmProvider {

    private static final Logger log = LoggerFactory.getLogger(OpenAiCompatibleProvider.class);

    private final String baseUrl;
    private final String apiKey;
    private final String model;
    private final ObjectMapper objectMapper;
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    public OpenAiCompatibleProvider(
            @Value("${codepath.ai.openai.base-url:https://api.openai.com/v1}") String baseUrl,
            @Value("${codepath.ai.openai.api-key:}") String apiKey,
            @Value("${codepath.ai.openai.model:gpt-4o-mini}") String model,
            ObjectMapper objectMapper) {
        this.baseUrl = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
        this.apiKey = apiKey;
        this.model = model;
        this.objectMapper = objectMapper;
    }

    @Override
    public String name() {
        return "openai_compatible";
    }

    @Override
    public String complete(String systemPrompt, String userPrompt) {
        return chat(systemPrompt, userPrompt, false, true, null);
    }

    @Override
    public String streamComplete(String systemPrompt, String userPrompt, Consumer<String> onDelta) {
        return chat(systemPrompt, userPrompt, true, false, onDelta);
    }

    private String chat(
            String systemPrompt,
            String userPrompt,
            boolean stream,
            boolean jsonObject,
            Consumer<String> onDelta) {
        if (apiKey == null || apiKey.isBlank()) {
            throw new IllegalStateException("OpenAI api-key 未配置");
        }
        try {
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("model", model);
            body.put("temperature", 0.2);
            body.put("stream", stream);
            if (jsonObject && !stream) {
                body.put("response_format", Map.of("type", "json_object"));
            }
            List<Map<String, String>> messages = new ArrayList<>();
            messages.add(Map.of("role", "system", "content", systemPrompt));
            messages.add(Map.of("role", "user", "content", userPrompt));
            body.put("messages", messages);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(baseUrl + "/chat/completions"))
                    .timeout(Duration.ofSeconds(90))
                    .header("Authorization", "Bearer " + apiKey)
                    .header("Content-Type", MediaType.APPLICATION_JSON_VALUE)
                    .POST(HttpRequest.BodyPublishers.ofString(objectMapper.writeValueAsString(body)))
                    .build();

            if (!stream) {
                HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
                if (response.statusCode() >= 400) {
                    log.warn("OpenAI compatible call failed: {}", response.statusCode());
                    throw new IllegalStateException("模型调用失败 HTTP " + response.statusCode());
                }
                JsonNode root = objectMapper.readTree(response.body());
                return root.path("choices").path(0).path("message").path("content").asText();
            }

            HttpResponse<InputStream> response = httpClient.send(request, HttpResponse.BodyHandlers.ofInputStream());
            if (response.statusCode() >= 400) {
                String err = new String(response.body().readAllBytes(), StandardCharsets.UTF_8);
                log.warn("OpenAI stream failed: {} {}", response.statusCode(), err);
                throw new IllegalStateException("模型流式调用失败 HTTP " + response.statusCode());
            }
            StringBuilder full = new StringBuilder();
            try (BufferedReader reader = new BufferedReader(
                    new InputStreamReader(response.body(), StandardCharsets.UTF_8))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    if (line.isBlank()) {
                        continue;
                    }
                    if (!line.startsWith("data:")) {
                        continue;
                    }
                    String data = line.substring(5).trim();
                    if ("[DONE]".equals(data)) {
                        break;
                    }
                    JsonNode root = objectMapper.readTree(data);
                    String piece = root.path("choices").path(0).path("delta").path("content").asText("");
                    if (piece == null || piece.isEmpty()) {
                        // 部分兼容实现把整段放在 message.content
                        piece = root.path("choices").path(0).path("message").path("content").asText("");
                    }
                    if (!piece.isEmpty()) {
                        full.append(piece);
                        if (onDelta != null) {
                            onDelta.accept(piece);
                        }
                    }
                }
            }
            return full.toString();
        } catch (IllegalStateException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new IllegalStateException("模型调用异常: " + ex.getMessage(), ex);
        }
    }
}
