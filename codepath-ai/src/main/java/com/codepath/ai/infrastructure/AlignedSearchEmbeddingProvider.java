package com.codepath.ai.infrastructure;

import com.codepath.common.embedding.HashTextEmbedding;
import com.codepath.common.embedding.SearchEmbeddingProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * 当云端 embedding 维度与 ES 索引维度一致时，优先用于 knn 双写/查询。
 */
@Component
@Order(10)
public class AlignedSearchEmbeddingProvider implements SearchEmbeddingProvider {

    private final List<EmbeddingClient> embeddingClients;
    private final LocalHashEmbeddingClient localHashEmbeddingClient;
    private final int targetDims;

    public AlignedSearchEmbeddingProvider(
            List<EmbeddingClient> embeddingClients,
            LocalHashEmbeddingClient localHashEmbeddingClient,
            @Value("${codepath.search.elasticsearch.embedding-dims:" + HashTextEmbedding.DIM + "}") int targetDims) {
        this.embeddingClients = embeddingClients;
        this.localHashEmbeddingClient = localHashEmbeddingClient;
        this.targetDims = targetDims > 0 ? targetDims : HashTextEmbedding.DIM;
    }

    private EmbeddingClient aligned() {
        return embeddingClients.stream()
                .filter(c -> !"local_hash".equals(c.name()) && c.available())
                .filter(c -> c.dimensions() == targetDims)
                .findFirst()
                .orElse(null);
    }

    @Override
    public String name() {
        EmbeddingClient c = aligned();
        return c == null ? "cloud-unaligned" : c.name();
    }

    @Override
    public String model() {
        EmbeddingClient c = aligned();
        return c == null ? "" : c.model();
    }

    @Override
    public int dims() {
        return targetDims;
    }

    @Override
    public boolean available() {
        return aligned() != null;
    }

    @Override
    public float[] embed(String text) {
        EmbeddingClient c = aligned();
        if (c == null) {
            throw new IllegalStateException("no cloud embedding aligned to dims=" + targetDims);
        }
        try {
            float[] v = c.embed(text);
            if (v.length != targetDims) {
                throw new IllegalStateException("embedding length " + v.length + " != " + targetDims);
            }
            return v;
        } catch (RuntimeException ex) {
            // 单次失败时回退哈希，避免整批索引中断
            return localHashEmbeddingClient.embed(text);
        }
    }
}
