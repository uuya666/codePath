package com.codepath.judge.application;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.rocketmq.client.exception.MQClientException;
import org.apache.rocketmq.client.producer.DefaultMQProducer;
import org.apache.rocketmq.client.producer.SendResult;
import org.apache.rocketmq.client.producer.SendStatus;
import org.apache.rocketmq.common.message.Message;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

import java.nio.charset.StandardCharsets;
import java.util.concurrent.atomic.AtomicLong;

/**
 * RocketMQ Producer：API 投递判题任务。
 * 消费端见 {@link RocketMqJudgeConsumer}（可同进程或独立 Worker）。
 */
@Slf4j
@Component
@ConditionalOnProperty(prefix = "codepath.judge.queue", name = "mode", havingValue = "rocketmq")
@RequiredArgsConstructor
public class RocketMqJudgeDispatcher implements JudgeTaskDispatcher {

    @Value("${codepath.rocketmq.name-server:127.0.0.1:9876}")
    private String nameServer;

    @Value("${codepath.judge.queue.topic:TP_CODEPATH_JUDGE}")
    private String topic;

    @Value("${codepath.judge.queue.tag:SUBMIT}")
    private String tag;

    @Value("${codepath.judge.queue.producer-group:GID_CODEPATH_JUDGE_PRODUCER}")
    private String producerGroup;

    @Value("${codepath.judge.queue.workers:2}")
    private int workerCount;

    @Value("${codepath.judge.queue.consume:true}")
    private boolean consumeEnabled;

    @Value("${codepath.judge.queue.produce:true}")
    private boolean produceEnabled;

    private DefaultMQProducer producer;
    private final AtomicLong accepted = new AtomicLong();
    private final AtomicLong rejected = new AtomicLong();

    @PostConstruct
    void start() throws MQClientException {
        if (!produceEnabled) {
            log.info("RocketMqJudgeDispatcher producer disabled (produce=false)");
            return;
        }
        producer = new DefaultMQProducer(producerGroup);
        producer.setNamesrvAddr(nameServer);
        producer.setRetryTimesWhenSendFailed(2);
        producer.start();
        log.info("RocketMqJudgeDispatcher(producer) started namesrv={} topic={} consumeElsewhere={}",
                nameServer, topic, !consumeEnabled);
    }

    @PreDestroy
    void stop() {
        if (producer != null) {
            producer.shutdown();
        }
    }

    @Override
    public void dispatch(Long submissionId) {
        if (submissionId == null) {
            return;
        }
        if (producer == null) {
            throw new IllegalStateException("判题 Producer 未启用（codepath.judge.queue.produce=false）");
        }
        try {
            Message message = new Message(topic, tag,
                    String.valueOf(submissionId).getBytes(StandardCharsets.UTF_8));
            message.setKeys(String.valueOf(submissionId));
            SendResult result = producer.send(message, 5000);
            if (result.getSendStatus() != SendStatus.SEND_OK) {
                rejected.incrementAndGet();
                throw new IllegalStateException("RocketMQ 发送失败: " + result.getSendStatus());
            }
            accepted.incrementAndGet();
        } catch (IllegalStateException e) {
            throw e;
        } catch (Exception e) {
            rejected.incrementAndGet();
            log.warn("RocketMQ dispatch failed submissionId={}: {}", submissionId, e.getMessage());
            throw new IllegalStateException("判题任务投递失败: " + e.getMessage(), e);
        }
    }

    @Override
    public JudgeQueueStats stats() {
        return JudgeQueueStats.builder()
                .mode("rocketmq")
                .note(consumeEnabled
                        ? "RocketMQ Producer + 同进程/集群 Consumer"
                        : "RocketMQ 仅 Producer；消费由独立 judge-worker 执行")
                .nameServer(nameServer)
                .topic(topic)
                .consumerGroup("GID_CODEPATH_JUDGE")
                .workers(Math.max(1, workerCount))
                .capacity(-1)
                .queueSize(-1)
                .activeWorkers(0)
                .accepted(accepted.get())
                .completed(0)
                .failed(0)
                .rejectedFull(rejected.get())
                .build();
    }
}
