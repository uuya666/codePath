package com.codepath.ai.infrastructure;

import com.codepath.common.embedding.HashTextEmbedding;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

/**
 * 无云端 Key 时的本地哈希向量：可演示语义检索链路（非真正语义模型）。
 */
@Component
@Order(100)
public class LocalHashEmbeddingClient implements EmbeddingClient {

    public static final int DIM = HashTextEmbedding.DIM;

    @Override
    public String name() {
        return "local_hash";
    }

    @Override
    public String model() {
        return HashTextEmbedding.MODEL;
    }

    @Override
    public boolean available() {
        return true;
    }

    @Override
    public int dimensions() {
        return DIM;
    }

    @Override
    public float[] embed(String text) {
        return HashTextEmbedding.embed(text);
    }

    public static float[] normalize(float[] v) {
        return HashTextEmbedding.normalize(v);
    }
}
