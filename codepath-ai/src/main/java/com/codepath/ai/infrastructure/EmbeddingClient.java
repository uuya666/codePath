package com.codepath.ai.infrastructure;

/**
 * 文本向量化；业务侧只依赖本接口。
 */
public interface EmbeddingClient {

    String name();

    String model();

    boolean available();

    float[] embed(String text);

    /** 向量维度；未知时返回 -1。 */
    default int dimensions() {
        return -1;
    }
}
