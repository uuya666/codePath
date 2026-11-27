package com.codepath.judge.application;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class JudgeQueueStats {
    private String mode;
    private String note;
    private String nameServer;
    private String topic;
    private String consumerGroup;
    private int workers;
    private int capacity;
    private int queueSize;
    private int activeWorkers;
    private long accepted;
    private long completed;
    private long failed;
    private long rejectedFull;
}
