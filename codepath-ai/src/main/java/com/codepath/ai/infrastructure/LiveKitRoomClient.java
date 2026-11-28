package com.codepath.ai.infrastructure;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * LiveKit RoomService（Twirp）：服务端向房间发 Data，无需 WebRTC 推媒体。
 */
@Component
public class LiveKitRoomClient {

    private static final Logger log = LoggerFactory.getLogger(LiveKitRoomClient.class);

    private final LiveKitTokenService tokenService;
    private final ObjectMapper objectMapper;
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(8))
            .build();

    public LiveKitRoomClient(LiveKitTokenService tokenService, ObjectMapper objectMapper) {
        this.tokenService = tokenService;
        this.objectMapper = objectMapper;
    }

    public boolean available() {
        return tokenService.available() && !tokenService.httpBaseUrl().isBlank();
    }

    /**
     * @return true 若 HTTP 成功（房间无人时 LiveKit 仍可能返回 200）
     */
    public boolean sendData(String roomName, String topic, Map<String, Object> payload) {
        if (!available() || roomName == null || roomName.isBlank() || payload == null) {
            return false;
        }
        try {
            byte[] raw = objectMapper.writeValueAsBytes(payload);
            String adminToken = tokenService.createRoomAdminToken("api-tts-" + roomName, roomName);
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("room", roomName);
            body.put("data", Base64.getEncoder().encodeToString(raw));
            body.put("kind", "RELIABLE");
            if (topic != null && !topic.isBlank()) {
                body.put("topic", topic);
            }
            String base = tokenService.httpBaseUrl().replaceAll("/$", "");
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(base + "/twirp/livekit.RoomService/SendData"))
                    .timeout(Duration.ofSeconds(15))
                    .header("Authorization", "Bearer " + adminToken)
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(objectMapper.writeValueAsString(body)))
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() >= 400) {
                String err = response.body() == null ? "" : response.body();
                log.info("LiveKit SendData HTTP {}: {}", response.statusCode(),
                        err.length() > 160 ? err.substring(0, 160) : err);
                return false;
            }
            return true;
        } catch (Exception ex) {
            log.info("LiveKit SendData failed: {}", ex.getMessage());
            return false;
        }
    }

    public Map<String, Object> status() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("available", available());
        m.put("httpBase", tokenService.httpBaseUrl());
        m.put("hint", available()
                ? "可通过 RoomService SendData 通知房间内端拉取面试官 TTS"
                : "未配置 LiveKit");
        return m;
    }
}
