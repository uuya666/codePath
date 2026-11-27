package com.codepath.judge.application;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.rocketmq.client.consumer.DefaultMQPushConsumer;
import org.apache.rocketmq.client.consumer.listener.ConsumeConcurrentlyStatus;
import org.apache.rocketmq.client.consumer.listener.MessageListenerConcurrently;
import org.apache.rocketmq.client.exception.MQClientException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

import java.nio.charset.StandardCharsets;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

/**
 * RocketMQ Consumer：拉取判题任务并调用 {@link JudgeService}。
 * 可与 API 同进程（consume=true），或由 codepath-judge-worker 独立进程消费。
 */
@Slf4j
@Component
@ConditionalOnProperty(prefix = "codepath.judge.queue", name = "mode", havingValue = "rocketmq")
@RequiredArgsConstructor
public class RocketMqJudgeConsumer {

    private final JudgeService judgeService;

    @Value("${codepath.rocketmq.name-server:127.0.0.1:9876}")
    private String nameServer;

    @Value("${codepath.judge.queue.topic:TP_CODEPATH_JUDGE}")
    private String topic;

    @Value("${codepath.judge.queue.tag:SUBMIT}")
    private String tag;

    @Value("${codepath.judge.queue.consumer-group:GID_CODEPATH_JUDGE}")
    private String consumerGroup;

    @Value("${codepath.judge.queue.workers:2}")
    private int workerCount;

    @Value("${codepath.judge.queue.consume:true}")
    private boolean consumeEnabled;

    private DefaultMQPushConsumer consumer;
    private final AtomicInteger active = new AtomicInteger();
    private final AtomicLong completed = new AtomicLong();
    private final AtomicLong failed = new AtomicLong();

    @PostConstruct
    void start() throws MQClientException {
        if (!consumeEnabled) {
            log.info("RocketMqJudgeConsumer disabled (codepath.judge.queue.consume=false)");
            return;
        }
        consumer = new DefaultMQPushConsumer(consumerGroup);
        consumer.setNamesrvAddr(nameServer);
        consumer.setConsumeThreadMin(Math.max(1, workerCount));
        consumer.setConsumeThreadMax(Math.max(1, workerCount));
        consumer.subscribe(topic, tag);
        consumer.registerMessageListener((MessageListenerConcurrently) (msgs, context) -> {
            for (var msg : msgs) {
                String body = new String(msg.getBody(), StandardCharsets.UTF_8).trim();
                Long submissionId;
                try {
                    submissionId = Long.parseLong(body);
                } catch (NumberFormatException e) {
                    failed.incrementAndGet();
                    log.warn("invalid judge message body={}", body);
                    continue;
                }
                active.incrementAndGet();
                try {
                    judgeService.processSubmission(submissionId);
                    completed.incrementAndGet();
                } catch (Exception ex) {
                    failed.incrementAndGet();
                    log.warn("rocketmq judge failed submissionId={}: {}", submissionId, ex.getMessage());
                    return ConsumeConcurrentlyStatus.RECONSUME_LATER;
                } finally {
                    active.decrementAndGet();
                }
            }
            return ConsumeConcurrentlyStatus.CONSUME_SUCCESS;
        });
        consumer.start();
        log.info("RocketMqJudgeConsumer started namesrv={} topic={} group={} threads={}",
                nameServer, topic, consumerGroup, workerCount);
    }

    @PreDestroy
    void stop() {
        if (consumer != null) {
            consumer.shutdown();
        }
    }

    public long completed() {
        return completed.get();
    }

    public long failed() {
        return failed.get();
    }

    public int activeWorkers() {
        return active.get();
    }
}
