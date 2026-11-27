package com.codepath.judge.application;

import com.codepath.judge.api.JudgeDtos;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.data.redis.connection.Message;
import org.springframework.data.redis.connection.MessageListener;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.listener.ChannelTopic;
import org.springframework.data.redis.listener.RedisMessageListenerContainer;
import org.springframework.stereotype.Component;

/**
 * API 侧订阅 Worker 发布的判题状态，桥接到本机 SSE。
 */
@Component
@ConditionalOnProperty(prefix = "codepath.judge.sse", name = "redis-subscribe", havingValue = "true")
public class SubmissionEventRedisBridge implements MessageListener {

    private static final Logger log = LoggerFactory.getLogger(SubmissionEventRedisBridge.class);

    private final SubmissionEventHub eventHub;
    private final ObjectMapper objectMapper;
    private final ObjectProvider<RedisConnectionFactory> connectionFactoryProvider;
    private RedisMessageListenerContainer container;

    @Value("${codepath.redis.enabled:false}")
    private boolean redisEnabled;

    public SubmissionEventRedisBridge(SubmissionEventHub eventHub,
                                      ObjectMapper objectMapper,
                                      ObjectProvider<RedisConnectionFactory> connectionFactoryProvider) {
        this.eventHub = eventHub;
        this.objectMapper = objectMapper;
        this.connectionFactoryProvider = connectionFactoryProvider;
    }

    @PostConstruct
    public void start() {
        if (!redisEnabled) {
            log.info("judge SSE redis-subscribe skipped (redis disabled)");
            return;
        }
        RedisConnectionFactory factory = connectionFactoryProvider.getIfAvailable();
        if (factory == null) {
            log.warn("judge SSE redis-subscribe enabled but RedisConnectionFactory missing");
            return;
        }
        container = new RedisMessageListenerContainer();
        container.setConnectionFactory(factory);
        container.addMessageListener(this, new ChannelTopic(SubmissionEventHub.REDIS_CHANNEL));
        container.afterPropertiesSet();
        container.start();
        log.info("judge SSE redis subscribe on {}", SubmissionEventHub.REDIS_CHANNEL);
    }

    @PreDestroy
    public void stop() {
        if (container != null) {
            container.stop();
        }
    }

    @Override
    public void onMessage(Message message, byte[] pattern) {
        try {
            JudgeDtos.SubmissionStatus status = objectMapper.readValue(message.getBody(), JudgeDtos.SubmissionStatus.class);
            if (status == null || status.getSubmissionId() == null) {
                return;
            }
            eventHub.publishLocal(status.getSubmissionId(), status);
        } catch (Exception ex) {
            log.debug("ignore bad judge SSE redis payload: {}", ex.getMessage());
        }
    }
}
