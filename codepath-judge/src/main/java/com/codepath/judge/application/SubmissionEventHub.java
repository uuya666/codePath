package com.codepath.judge.application;

import com.codepath.judge.api.JudgeDtos;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

/**
 * 判题状态 SSE 枢纽。README：前端优先 SSE；断线后轮询补查。
 * 跨进程：Worker 可 Redis PUBLISH，API 订阅后推本地 emitter。
 */
@Component
@RequiredArgsConstructor
public class SubmissionEventHub {

    public static final String REDIS_CHANNEL = "codepath:judge:submission";

    private static final Logger log = LoggerFactory.getLogger(SubmissionEventHub.class);

    private final ObjectMapper objectMapper;
    private final ObjectProvider<StringRedisTemplate> redisProvider;
    private final Map<Long, CopyOnWriteArrayList<SseEmitter>> emitters = new ConcurrentHashMap<>();

    @Value("${codepath.judge.sse.redis-publish:false}")
    private boolean redisPublish;

    public SseEmitter subscribe(Long submissionId) {
        SseEmitter emitter = new SseEmitter(120_000L);
        emitters.computeIfAbsent(submissionId, id -> new CopyOnWriteArrayList<>()).add(emitter);
        emitter.onCompletion(() -> remove(submissionId, emitter));
        emitter.onTimeout(() -> remove(submissionId, emitter));
        emitter.onError(ex -> remove(submissionId, emitter));
        return emitter;
    }

    /** 本地推送 + 可选 Redis 广播（Worker → API） */
    public void publish(Long submissionId, JudgeDtos.SubmissionStatus status) {
        publishLocal(submissionId, status);
        if (!redisPublish) {
            return;
        }
        StringRedisTemplate redis = redisProvider.getIfAvailable();
        if (redis == null) {
            return;
        }
        try {
            String payload = objectMapper.writeValueAsString(status);
            redis.convertAndSend(REDIS_CHANNEL, payload);
        } catch (Exception ex) {
            log.warn("judge SSE redis publish failed: {}", ex.getMessage());
        }
    }

    /** 仅推本机 SSE（Redis 订阅回调用，避免环路） */
    public void publishLocal(Long submissionId, JudgeDtos.SubmissionStatus status) {
        List<SseEmitter> list = emitters.get(submissionId);
        if (list == null || list.isEmpty()) {
            return;
        }
        for (SseEmitter emitter : list) {
            try {
                emitter.send(SseEmitter.event()
                        .name("status")
                        .data(objectMapper.writeValueAsString(status)));
                if ("COMPLETED".equals(status.getStatus()) || "SYSTEM_ERROR".equals(status.getStatus())) {
                    emitter.complete();
                }
            } catch (IOException ex) {
                log.debug("SSE send failed for submission {}", submissionId);
                remove(submissionId, emitter);
            }
        }
    }

    private void remove(Long submissionId, SseEmitter emitter) {
        List<SseEmitter> list = emitters.get(submissionId);
        if (list != null) {
            list.remove(emitter);
            if (list.isEmpty()) {
                emitters.remove(submissionId);
            }
        }
    }
}
