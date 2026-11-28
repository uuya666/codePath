package com.codepath.common.embedding;

import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

/**
 * 默认本地哈希向量空间（与 ES dense_vector 维度一致）。
 */
@Component
@Order(100)
public class HashSearchEmbeddingProvider implements SearchEmbeddingProvider {

    @Override
    public String name() {
        return "hash";
    }

    @Override
    public String model() {
        return HashTextEmbedding.MODEL;
    }

    @Override
    public int dims() {
        return HashTextEmbedding.DIM;
    }

    @Override
    public boolean available() {
        return true;
    }

    @Override
    public float[] embed(String text) {
        return HashTextEmbedding.embed(text);
    }
}
