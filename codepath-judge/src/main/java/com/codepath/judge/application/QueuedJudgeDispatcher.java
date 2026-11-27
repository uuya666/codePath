package com.codepath.judge.application;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

/**
 * 内存队列判题派发（默认）。设置 codepath.judge.queue.mode=rocketmq 切换到 {@link RocketMqJudgeDispatcher}。
 */
@Slf4j
@Component
@ConditionalOnProperty(prefix = "codepath.judge.queue", name = "mode", havingValue = "in-memory", matchIfMissing = true)
@RequiredArgsConstructor
public class QueuedJudgeDispatcher implements JudgeTaskDispatcher {

    private final JudgeService judgeService;

    @Value("${codepath.judge.queue.workers:2}")
    private int workerCount;

    @Value("${codepath.judge.queue.capacity:200}")
    private int capacity;

    private BlockingQueue<Long> queue;
    private final List<Thread> workers = new ArrayList<>();
    private final AtomicBoolean running = new AtomicBoolean(false);

    private final AtomicInteger queuedApprox = new AtomicInteger();
    private final AtomicInteger active = new AtomicInteger();
    private final AtomicLong accepted = new AtomicLong();
    private final AtomicLong completed = new AtomicLong();
    private final AtomicLong failed = new AtomicLong();
    private final AtomicLong rejected = new AtomicLong();

    @PostConstruct
    void start() {
        queue = new LinkedBlockingQueue<>(Math.max(10, capacity));
        running.set(true);
        int n = Math.max(1, workerCount);
        for (int i = 0; i < n; i++) {
            Thread t = new Thread(this::loop, "judge-worker-" + i);
            t.setDaemon(true);
            t.start();
            workers.add(t);
        }
        log.info("QueuedJudgeDispatcher started workers={} capacity={}", n, capacity);
    }

    @PreDestroy
    void stop() {
        running.set(false);
        for (Thread t : workers) {
            t.interrupt();
        }
    }

    @Override
    public void dispatch(Long submissionId) {
        if (submissionId == null) {
            return;
        }
        boolean ok = queue.offer(submissionId);
        if (!ok) {
            rejected.incrementAndGet();
            log.warn("judge queue full, reject submissionId={}", submissionId);
            throw new IllegalStateException("判题队列已满，请稍后重试");
        }
        accepted.incrementAndGet();
        queuedApprox.set(queue.size());
    }

    private void loop() {
        while (running.get()) {
            try {
                Long id = queue.poll(500, TimeUnit.MILLISECONDS);
                if (id == null) {
                    continue;
                }
                queuedApprox.set(queue.size());
                active.incrementAndGet();
                try {
                    judgeService.processSubmission(id);
                    completed.incrementAndGet();
                } catch (Exception ex) {
                    failed.incrementAndGet();
                    log.warn("judge worker failed submissionId={}: {}", id, ex.getMessage());
                } finally {
                    active.decrementAndGet();
                    queuedApprox.set(queue.size());
                }
            } catch (InterruptedException ie) {
                Thread.currentThread().interrupt();
                break;
            }
        }
    }

    @Override
    public JudgeQueueStats stats() {
        return JudgeQueueStats.builder()
                .mode("in_memory_queue")
                .note("内存队列；设置 CODEPATH_JUDGE_QUEUE_MODE=rocketmq 切换 RocketMQ")
                .workers(workers.size())
                .capacity(capacity)
                .queueSize(queue == null ? 0 : queue.size())
                .activeWorkers(active.get())
                .accepted(accepted.get())
                .completed(completed.get())
                .failed(failed.get())
                .rejectedFull(rejected.get())
                .build();
    }
}
