package com.codepath.judge.application;

/**
 * 判题任务派发点。可切换内存队列 / RocketMQ / 直接异步。
 */
public interface JudgeTaskDispatcher {

    void dispatch(Long submissionId);

    JudgeQueueStats stats();
}
