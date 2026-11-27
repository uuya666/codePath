package com.codepath.judge.application;

import lombok.RequiredArgsConstructor;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;

/** 备用：直接 @Async；默认使用 {@link QueuedJudgeDispatcher} */
@Component
@ConditionalOnProperty(prefix = "codepath.judge.queue", name = "mode", havingValue = "direct-async")
@RequiredArgsConstructor
public class LocalAsyncJudgeDispatcher implements JudgeTaskDispatcher {

    private final JudgeService judgeService;

    @Override
    @Async
    public void dispatch(Long submissionId) {
        judgeService.processSubmission(submissionId);
    }

    @Override
    public JudgeQueueStats stats() {
        return JudgeQueueStats.builder()
                .mode("direct-async")
                .note("直接异步派发（无队列）")
                .workers(0)
                .capacity(0)
                .queueSize(0)
                .activeWorkers(0)
                .accepted(0)
                .completed(0)
                .failed(0)
                .rejectedFull(0)
                .build();
    }
}
