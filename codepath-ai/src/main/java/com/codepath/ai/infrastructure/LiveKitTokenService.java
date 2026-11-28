package com.codepath.ai.infrastructure;

import io.jsonwebtoken.Jwts;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 签发 LiveKit AccessToken（HS256，kid=apiKey）。
 */
@Service
@RequiredArgsConstructor
public class LiveKitTokenService {

    private final LiveKitProperties properties;

    public boolean available() {
        return properties.isConfigured();
    }

    public Map<String, Object> status() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("provider", "livekit");
        m.put("configured", available());
        m.put("enabled", properties.isEnabled());
        m.put("url", properties.getUrl() == null ? "" : properties.getUrl());
        return m;
    }

    public String createToken(String identity, String name, String roomName) {
        return createToken(identity, name, roomName, false);
    }

    /** roomAdmin：RoomService HTTP（SendData 等） */
    public String createRoomAdminToken(String identity, String roomName) {
        return createToken(identity, identity, roomName, true);
    }

    public String createToken(String identity, String name, String roomName, boolean roomAdmin) {
        if (!available()) {
            throw new IllegalStateException("LiveKit 未配置");
        }
        Instant now = Instant.now();
        Instant exp = now.plusSeconds(Math.max(60, properties.getTokenTtlSeconds()));
        Map<String, Object> video = new LinkedHashMap<>();
        video.put("roomJoin", true);
        video.put("room", roomName);
        video.put("canPublish", true);
        video.put("canSubscribe", true);
        video.put("canPublishData", true);
        if (roomAdmin) {
            video.put("roomAdmin", true);
        }

        // LiveKit 允许短 secret（如 --dev 的 secret）；勿用 Keys.hmacShaKeyFor 的 256bit 校验
        SecretKey key = new SecretKeySpec(
                properties.getApiSecret().getBytes(StandardCharsets.UTF_8), "HmacSHA256");
        return Jwts.builder()
                .header().add("kid", properties.getApiKey()).and()
                .issuer(properties.getApiKey())
                .subject(identity)
                .claim("name", name == null ? identity : name)
                .claim("video", video)
                .issuedAt(Date.from(now))
                .notBefore(Date.from(now.minusSeconds(10)))
                .expiration(Date.from(exp))
                .signWith(key)
                .compact();
    }

    public String url() {
        return properties.getUrl();
    }

    /** ws(s):// → http(s):// 供 RoomService Twirp */
    public String httpBaseUrl() {
        String u = properties.getUrl();
        if (u == null || u.isBlank()) {
            return "";
        }
        if (u.startsWith("wss://")) {
            return "https://" + u.substring(6);
        }
        if (u.startsWith("ws://")) {
            return "http://" + u.substring(5);
        }
        return u;
    }
}
