package com.codepath.ai.application;

import com.codepath.ai.infrastructure.LiveKitRoomClient;
import com.codepath.ai.infrastructure.LiveKitTokenService;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

/**
 * 面试 WebRTC：优先 LiveKit SFU Token；未配置时回退本机 SDP/ICE 信令中继。
 */
@Service
@RequiredArgsConstructor
public class InterviewRtcService {

    private final InterviewService interviewService;
    private final InterviewEventHub eventHub;
    private final LiveKitTokenService liveKitTokenService;
    private final LiveKitRoomClient liveKitRoomClient;

    private final Map<Long, Room> rooms = new ConcurrentHashMap<>();

    public static String roomName(Long sessionId) {
        return "interview-" + sessionId;
    }

    public Map<String, Object> status(Long userId, Long sessionId) {
        interviewService.assertOwned(userId, sessionId);
        Room room = rooms.get(sessionId);
        boolean sfu = liveKitTokenService.available();
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("sessionId", sessionId);
        m.put("mode", sfu ? "livekit" : "signaling-only");
        m.put("sfu", sfu);
        m.put("livekit", liveKitTokenService.status());
        m.put("roomData", liveKitRoomClient.status());
        m.put("hint", sfu
                ? "LiveKit 已配置：客户端用 /rtc/sfu-token 入房；服务端可 SendData 通知 TTS"
                : "未配置 LiveKit，使用本机信令 + local-coach；媒体存证仍走 /voice");
        if (room == null) {
            m.put("peers", List.of());
            m.put("signalCount", 0);
            return m;
        }
        m.put("peers", new ArrayList<>(room.peers));
        m.put("signalCount", room.signals.size());
        m.put("updatedAt", room.updatedAt.toString());
        return m;
    }

    /**
     * 签发 SFU 入房凭证；房间名固定为 interview-{sessionId}。
     */
    public Map<String, Object> issueSfuToken(Long userId, Long sessionId) {
        interviewService.assertOwned(userId, sessionId);
        if (!liveKitTokenService.available()) {
            throw new IllegalStateException("LiveKit SFU 未启用");
        }
        String room = roomName(sessionId);
        String identity = "u" + userId + "-s" + sessionId;
        String token = liveKitTokenService.createToken(identity, "candidate-" + userId, room);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("provider", "livekit");
        m.put("url", liveKitTokenService.url());
        m.put("token", token);
        m.put("room", room);
        m.put("identity", identity);
        eventHub.publish(sessionId, "rtc", Map.of(
                "type", "sfu-join",
                "role", "candidate",
                "provider", "livekit",
                "room", room,
                "at", Instant.now().toString()));
        return m;
    }

    /**
     * 云端 TTS 就绪后：SSE 通知 + LiveKit Data（房间内其他端拉取 /question-audio，免依赖媒体轨）。
     */
    public void notifyInterviewerTtsReady(Long sessionId, String text) {
        if (sessionId == null || !StringUtils.hasText(text)) {
            return;
        }
        String clipped = text.trim();
        if (clipped.length() > 500) {
            clipped = clipped.substring(0, 500);
        }
        String q = URLEncoder.encode(clipped, StandardCharsets.UTF_8);
        String path = "/api/v1/interviews/" + sessionId + "/question-audio?text=" + q;
        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("type", "interviewer-tts");
        payload.put("sessionId", sessionId);
        payload.put("path", path);
        payload.put("textHash", Integer.toHexString(clipped.hashCode()));
        payload.put("at", Instant.now().toString());
        eventHub.publish(sessionId, "tts", payload);
        if (liveKitRoomClient.available()) {
            liveKitRoomClient.sendData(roomName(sessionId), "interviewer-tts", payload);
        }
    }

    public Map<String, Object> signal(Long userId, Long sessionId, SignalRequest req) {
        interviewService.assertOwned(userId, sessionId);
        if (req == null || !StringUtils.hasText(req.getType())) {
            throw new IllegalArgumentException("type 必填：offer|answer|ice|leave|join");
        }
        String type = req.getType().trim().toLowerCase();
        String role = StringUtils.hasText(req.getRole()) ? req.getRole().trim() : "candidate";
        Room room = rooms.computeIfAbsent(sessionId, id -> new Room());
        room.updatedAt = Instant.now();
        room.peers.add(role);

        if ("leave".equals(type)) {
            room.peers.remove(role);
            Map<String, Object> payload = basePayload(sessionId, type, role, req);
            eventHub.publish(sessionId, "rtc", payload);
            return payload;
        }
        if ("join".equals(type)) {
            Map<String, Object> payload = basePayload(sessionId, type, role, req);
            eventHub.publish(sessionId, "rtc", payload);
            return payload;
        }
        if (!StringUtils.hasText(req.getSdp()) && req.getCandidate() == null && !"ice".equals(type)) {
            if ("offer".equals(type) || "answer".equals(type)) {
                throw new IllegalArgumentException(type + " 需要 sdp");
            }
        }

        SignalRecord rec = SignalRecord.builder()
                .type(type)
                .role(role)
                .sdp(req.getSdp())
                .sdpType(req.getSdpType())
                .candidate(req.getCandidate())
                .at(Instant.now())
                .build();
        room.signals.add(rec);
        if (room.signals.size() > 80) {
            room.signals.subList(0, room.signals.size() - 80).clear();
        }

        Map<String, Object> payload = basePayload(sessionId, type, role, req);
        eventHub.publish(sessionId, "rtc", payload);
        return payload;
    }

    private static Map<String, Object> basePayload(Long sessionId, String type, String role, SignalRequest req) {
        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("sessionId", sessionId);
        payload.put("type", type);
        payload.put("role", role);
        if (StringUtils.hasText(req.getSdp())) {
            payload.put("sdp", req.getSdp());
            payload.put("sdpType", req.getSdpType());
        }
        if (req.getCandidate() != null) {
            payload.put("candidate", req.getCandidate());
        }
        payload.put("at", Instant.now().toString());
        return payload;
    }

    @Data
    public static class SignalRequest {
        private String type;
        private String role;
        private String sdp;
        private String sdpType;
        private Map<String, Object> candidate;
    }

    @Data
    @Builder
    private static class SignalRecord {
        private String type;
        private String role;
        private String sdp;
        private String sdpType;
        private Map<String, Object> candidate;
        private Instant at;
    }

    private static class Room {
        final CopyOnWriteArrayList<String> peers = new CopyOnWriteArrayList<>();
        final CopyOnWriteArrayList<SignalRecord> signals = new CopyOnWriteArrayList<>();
        volatile Instant updatedAt = Instant.now();
    }
}
