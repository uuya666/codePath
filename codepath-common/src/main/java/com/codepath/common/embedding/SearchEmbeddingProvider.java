package com.codepath.common.embedding;

/**
 * 供 ES knn 索引/查询使用的向量空间；多实现时取 Order 更高且 available 的第一个。
 */
public interface SearchEmbeddingProvider {

    String name();

    String model();

    int dims();

    boolean available();

    float[] embed(String text);
}
