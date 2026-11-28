package com.codepath.ai.infrastructure;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Conditional;
import org.springframework.core.annotation.Order;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * OpenAI 兼容 /embeddings；可通过 dimensions 与 ES dense_vector 对齐（text-embedding-3-*）。
 */
@Component
@Order(1)
@Conditional(OpenAiEnabledCondition.class)
public class OpenAiEmbeddingClient implements EmbeddingClient {

    private static final Logger log = LoggerFactory.getLogger(OpenAiEmbeddingClient.class);

    private final String baseUrl;
    private final String apiKey;
    private final String model;
    private final int dimensions;
    private final boolean enabled;
    private final ObjectMapper objectMapper;
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    public OpenAiEmbeddingClient(
            @Value("${codepath.ai.openai.base-url:https://api.openai.com/v1}") String baseUrl,
            @Value("${codepath.ai.openai.api-key:}") String apiKey,
            @Value("${codepath.ai.embedding.model:text-embedding-3-small}") String model,
            @Value("${codepath.ai.embedding.dimensions:256}") int dimensions,
            @Value("${codepath.ai.embedding.enabled:}") String enabledRaw,
            ObjectMapper objectMapper) {
        this.baseUrl = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
        this.apiKey = apiKey == null ? "" : apiKey;
        this.model = model;
        this.dimensions = dimensions;
        this.objectMapper = objectMapper;
        if ("false".equalsIgnoreCase(enabledRaw)) {
            this.enabled = false;
        } else if ("true".equalsIgnoreCase(enabledRaw)) {
            this.enabled = !this.apiKey.isBlank();
        } else {
            this.enabled = !this.apiKey.isBlank();
        }
    }

    @Override
    public String name() {
        return "openai_embedding";
    }

    @Override
    public String model() {
        return model;
    }

    @Override
    public int dimensions() {
        return dimensions > 0 ? dimensions : -1;
    }

    @Override
    public boolean available() {
        return enabled && !apiKey.isBlank();
    }

    @Override
    public float[] embed(String text) {
        if (!available()) {
            throw new IllegalStateException("embedding client unavailable");
        }
        try {
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("model", model);
            body.put("input", text == null ? "" : text);
            if (dimensions > 0) {
                body.put("dimensions", dimensions);
            }
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(baseUrl + "/embeddings"))
                    .timeout(Duration.ofSeconds(45))
                    .header("Authorization", "Bearer " + apiKey)
                    .header("Content-Type", MediaType.APPLICATION_JSON_VALUE)
                    .POST(HttpRequest.BodyPublishers.ofString(objectMapper.writeValueAsString(body)))
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() >= 400) {
                log.info("embedding HTTP {}: {}", response.statusCode(), truncate(response.body()));
                throw new IllegalStateException("embedding HTTP " + response.statusCode());
            }
            JsonNode root = objectMapper.readTree(response.body());
            JsonNode arr = root.path("data").path(0).path("embedding");
            if (!arr.isArray() || arr.isEmpty()) {
                throw new IllegalStateException("embedding empty");
            }
            float[] v = new float[arr.size()];
            for (int i = 0; i < arr.size(); i++) {
                v[i] = (float) arr.get(i).asDouble();
            }
            return LocalHashEmbeddingClient.normalize(v);
        } catch (IllegalStateException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new IllegalStateException("embedding failed: " + ex.getMessage(), ex);
        }
    }

    private static String truncate(String s) {
        if (s == null) {
            return "";
        }
        return s.length() > 160 ? s.substring(0, 160) : s;
    }
}
