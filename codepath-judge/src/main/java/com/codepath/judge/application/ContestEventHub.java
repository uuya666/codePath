package com.codepath.judge.application;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.io.IOException;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

/**
 * 比赛房间 SSE：气球（首次 AC）、封榜状态、榜单脏标记；可选 Redis 跨实例。
 */
@Component
@RequiredArgsConstructor
public class ContestEventHub {

    public static final String REDIS_CHANNEL = "codepath:contest:events";

    private static final Logger log = LoggerFactory.getLogger(ContestEventHub.class);

    private final ObjectMapper objectMapper;
    private final ObjectProvider<StringRedisTemplate> redisProvider;
    private final Map<Long, CopyOnWriteArrayList<SseEmitter>> emitters = new ConcurrentHashMap<>();
    /** 上次推送的封榜布尔，用于检测翻转 */
    private final Map<Long, Boolean> lastFrozen = new ConcurrentHashMap<>();

    @Value("${codepath.contest.sse.redis-publish:false}")
    private boolean redisPublish;

    public SseEmitter subscribe(Long contestId) {
        SseEmitter emitter = new SseEmitter(0L); // 比赛页长连接，由心跳/客户端断开
        emitters.computeIfAbsent(contestId, id -> new CopyOnWriteArrayList<>()).add(emitter);
        emitter.onCompletion(() -> remove(contestId, emitter));
        emitter.onTimeout(() -> remove(contestId, emitter));
        emitter.onError(ex -> remove(contestId, emitter));
        return emitter;
    }

    public Set<Long> subscribedContestIds() {
        return Set.copyOf(emitters.keySet());
    }

    public boolean hasSubscribers(Long contestId) {
        List<SseEmitter> list = emitters.get(contestId);
        return list != null && !list.isEmpty();
    }

    public Boolean getLastFrozen(Long contestId) {
        return lastFrozen.get(contestId);
    }

    public void rememberFrozen(Long contestId, boolean frozen) {
        lastFrozen.put(contestId, frozen);
    }

    public void publish(Long contestId, String event, Object payload) {
        publishLocal(contestId, event, payload);
        if (!redisPublish || "ping".equals(event)) {
            return;
        }
        StringRedisTemplate redis = redisProvider.getIfAvailable();
        if (redis == null) {
            return;
        }
        try {
            Map<String, Object> envelope = new LinkedHashMap<>();
            envelope.put("contestId", contestId);
            envelope.put("event", event);
            envelope.put("payload", payload);
            redis.convertAndSend(REDIS_CHANNEL, objectMapper.writeValueAsString(envelope));
        } catch (Exception ex) {
            log.warn("contest SSE redis publish failed: {}", ex.getMessage());
        }
    }

    /** 仅本机（Redis 订阅回调用，避免环路） */
    public void publishLocal(Long contestId, String event, Object payload) {
        List<SseEmitter> list = emitters.get(contestId);
        if (list == null || list.isEmpty()) {
            return;
        }
        String json;
        try {
            json = objectMapper.writeValueAsString(payload);
        } catch (IOException e) {
            return;
        }
        for (SseEmitter emitter : list) {
            try {
                emitter.send(SseEmitter.event().name(event).data(json));
            } catch (IOException ex) {
                log.debug("contest SSE send failed contest={} event={}", contestId, event);
                remove(contestId, emitter);
            }
        }
    }

    public void publishBalloon(Long contestId, Map<String, Object> balloon) {
        publish(contestId, "balloon", balloon);
    }

    public void publishFreeze(Long contestId, Map<String, Object> body) {
        publish(contestId, "freeze", body);
        Object f = body.get("frozen");
        if (f instanceof Boolean b) {
            rememberFrozen(contestId, b);
        }
    }

    public void publishStandingsDirty(Long contestId) {
        publish(contestId, "standings", Map.of("contestId", contestId, "dirty", true));
    }

    /** 保活：清掉半开连接，前端可忽略 */
    @Scheduled(fixedDelayString = "${codepath.contest.sse.heartbeat-ms:20000}")
    public void heartbeat() {
        if (emitters.isEmpty()) {
            return;
        }
        Map<String, Object> ping = Map.of("at", Instant.now().toString());
        for (Long contestId : subscribedContestIds()) {
            publishLocal(contestId, "ping", ping);
        }
    }

    private void remove(Long contestId, SseEmitter emitter) {
        List<SseEmitter> list = emitters.get(contestId);
        if (list != null) {
            list.remove(emitter);
            if (list.isEmpty()) {
                emitters.remove(contestId);
                lastFrozen.remove(contestId);
            }
        }
    }
}
