package com.codepath.api;

import com.codepath.ai.infrastructure.LiveKitProperties;
import com.codepath.ai.infrastructure.LiveKitTokenService;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.junit.jupiter.api.Test;

import java.nio.charset.StandardCharsets;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class LiveKitTokenServiceTest {

    @Test
    void unavailableWhenDisabled() {
        LiveKitProperties props = new LiveKitProperties();
        props.setEnabled(false);
        props.setUrl("ws://127.0.0.1:7880");
        props.setApiKey("devkey");
        props.setApiSecret("codepath_livekit_dev_secret_32b!!");
        LiveKitTokenService svc = new LiveKitTokenService(props);
        assertFalse(svc.available());
        assertThrows(IllegalStateException.class, () -> svc.createToken("u1", "n", "interview-1"));
    }

    @Test
    void rejectsShortSecret() {
        assertThrows(IllegalStateException.class,
                () -> LiveKitTokenService.hmacSha256Key("secret"));
    }

    @Test
    void issuesHs256TokenWithVideoGrant() {
        String secret = "codepath_livekit_dev_secret_32b!!";
        LiveKitProperties props = new LiveKitProperties();
        props.setEnabled(true);
        props.setUrl("ws://127.0.0.1:7880");
        props.setApiKey("devkey");
        props.setApiSecret(secret);
        props.setTokenTtlSeconds(600);
        LiveKitTokenService svc = new LiveKitTokenService(props);
        assertTrue(svc.available());
        assertEquals("http://127.0.0.1:7880", svc.httpBaseUrl());

        String jwt = svc.createToken("u9-s3", "candidate-9", "interview-3");
        Claims claims = Jwts.parser()
                .verifyWith(Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8)))
                .requireIssuer("devkey")
                .build()
                .parseSignedClaims(jwt)
                .getPayload();
        assertEquals("u9-s3", claims.getSubject());
        assertEquals("candidate-9", claims.get("name", String.class));
        @SuppressWarnings("unchecked")
        Map<String, Object> video = claims.get("video", Map.class);
        assertEquals(true, video.get("roomJoin"));
        assertEquals("interview-3", video.get("room"));
        assertEquals(true, video.get("canPublish"));
    }
}
