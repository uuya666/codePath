package com.codepath.judge.application;

import com.fasterxml.jackson.databind.JsonNode;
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
 * 跨实例比赛 SSE：订阅 Redis 后推本机 emitter。
 */
@Component
@ConditionalOnProperty(prefix = "codepath.contest.sse", name = "redis-subscribe", havingValue = "true")
public class ContestEventRedisBridge implements MessageListener {

    private static final Logger log = LoggerFactory.getLogger(ContestEventRedisBridge.class);

    private final ContestEventHub eventHub;
    private final ObjectMapper objectMapper;
    private final ObjectProvider<RedisConnectionFactory> connectionFactoryProvider;
    private RedisMessageListenerContainer container;

    @Value("${codepath.redis.enabled:false}")
    private boolean redisEnabled;

    public ContestEventRedisBridge(ContestEventHub eventHub,
                                   ObjectMapper objectMapper,
                                   ObjectProvider<RedisConnectionFactory> connectionFactoryProvider) {
        this.eventHub = eventHub;
        this.objectMapper = objectMapper;
        this.connectionFactoryProvider = connectionFactoryProvider;
    }

    @PostConstruct
    public void start() {
        if (!redisEnabled) {
            log.info("contest SSE redis-subscribe skipped (redis disabled)");
            return;
        }
        RedisConnectionFactory factory = connectionFactoryProvider.getIfAvailable();
        if (factory == null) {
            log.warn("contest SSE redis-subscribe enabled but RedisConnectionFactory missing");
            return;
        }
        container = new RedisMessageListenerContainer();
        container.setConnectionFactory(factory);
        container.addMessageListener(this, new ChannelTopic(ContestEventHub.REDIS_CHANNEL));
        container.afterPropertiesSet();
        container.start();
        log.info("contest SSE redis subscribe on {}", ContestEventHub.REDIS_CHANNEL);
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
            JsonNode root = objectMapper.readTree(message.getBody());
            long contestId = root.path("contestId").asLong(0);
            String event = root.path("event").asText(null);
            if (contestId <= 0 || event == null || event.isBlank() || "ping".equals(event)) {
                return;
            }
            JsonNode payload = root.get("payload");
            Object data = payload == null || payload.isNull()
                    ? java.util.Map.of()
                    : objectMapper.treeToValue(payload, Object.class);
            eventHub.publishLocal(contestId, event, data);
        } catch (Exception ex) {
            log.debug("ignore bad contest SSE redis payload: {}", ex.getMessage());
        }
    }
}
