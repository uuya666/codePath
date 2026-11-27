package com.codepath.ai.infrastructure;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Optional;
import java.util.UUID;

/**
 * 可选语音转写：走 OpenAI 兼容 /audio/transcriptions。
 * DeepSeek 等不支持该端点时自动降级，不影响面试文本流程。
 */
@Component
public class SpeechToTextClient {

    private static final Logger log = LoggerFactory.getLogger(SpeechToTextClient.class);

    private final String baseUrl;
    private final String apiKey;
    private final String model;
    private final boolean enabled;
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    public SpeechToTextClient(
            @Value("${codepath.ai.openai.base-url:https://api.openai.com/v1}") String baseUrl,
            @Value("${codepath.ai.openai.api-key:}") String apiKey,
            @Value("${codepath.ai.speech.model:whisper-1}") String model,
            @Value("${codepath.ai.speech.enabled:}") String enabledRaw) {
        this.baseUrl = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
        this.apiKey = apiKey == null ? "" : apiKey;
        this.model = model;
        // false=关闭；true=强制；空=有 api-key 时尝试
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

    public Optional<String> transcribe(byte[] audio, String filename, String contentType) {
        if (!available() || audio == null || audio.length == 0) {
            return Optional.empty();
        }
        String name = (filename == null || filename.isBlank()) ? "answer.webm" : filename;
        String mime = (contentType == null || contentType.isBlank()) ? "audio/webm" : contentType;
        String boundary = "----cp" + UUID.randomUUID().toString().replace("-", "");
        try {
            byte[] body = buildMultipart(boundary, name, mime, audio, model);
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(baseUrl + "/audio/transcriptions"))
                    .timeout(Duration.ofSeconds(60))
                    .header("Authorization", "Bearer " + apiKey)
                    .header("Content-Type", "multipart/form-data; boundary=" + boundary)
                    .POST(HttpRequest.BodyPublishers.ofByteArray(body))
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() >= 400) {
                log.info("speech transcription unavailable HTTP {}: {}", response.statusCode(),
                        truncate(response.body()));
                return Optional.empty();
            }
            String text = extractText(response.body());
            return text == null || text.isBlank() ? Optional.empty() : Optional.of(text.trim());
        } catch (Exception ex) {
            log.info("speech transcription skipped: {}", ex.getMessage());
            return Optional.empty();
        }
    }

    private static byte[] buildMultipart(String boundary, String filename, String mime, byte[] audio, String model) {
        String head = "--" + boundary + "\r\n"
                + "Content-Disposition: form-data; name=\"file\"; filename=\"" + filename + "\"\r\n"
                + "Content-Type: " + mime + "\r\n\r\n";
        String mid = "\r\n--" + boundary + "\r\n"
                + "Content-Disposition: form-data; name=\"model\"\r\n\r\n"
                + model + "\r\n--" + boundary + "--\r\n";
        byte[] headBytes = head.getBytes(StandardCharsets.UTF_8);
        byte[] midBytes = mid.getBytes(StandardCharsets.UTF_8);
        byte[] all = new byte[headBytes.length + audio.length + midBytes.length];
        System.arraycopy(headBytes, 0, all, 0, headBytes.length);
        System.arraycopy(audio, 0, all, headBytes.length, audio.length);
        System.arraycopy(midBytes, 0, all, headBytes.length + audio.length, midBytes.length);
        return all;
    }

    private static String extractText(String body) {
        if (body == null) {
            return null;
        }
        String t = body.trim();
        if (t.startsWith("{")) {
            int i = t.indexOf("\"text\"");
            if (i < 0) {
                return null;
            }
            int colon = t.indexOf(':', i);
            int q1 = t.indexOf('"', colon + 1);
            if (q1 < 0) {
                return null;
            }
            StringBuilder out = new StringBuilder();
            for (int p = q1 + 1; p < t.length(); p++) {
                char c = t.charAt(p);
                if (c == '\\' && p + 1 < t.length()) {
                    out.append(t.charAt(++p));
                    continue;
                }
                if (c == '"') {
                    break;
                }
                out.append(c);
            }
            return out.toString();
        }
        return t;
    }

    private static String truncate(String s) {
        if (s == null) {
            return "";
        }
        return s.length() > 160 ? s.substring(0, 160) : s;
    }
}
