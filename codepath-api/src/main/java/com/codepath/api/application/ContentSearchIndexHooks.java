package com.codepath.api.application;

import com.codepath.ai.application.ContentEmbeddingService;
import com.codepath.common.search.SearchIndexHooks;
import com.codepath.content.application.SearchService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;

/**
 * 内容发布后异步重建 ES / 向量索引（失败不影响发布事务）。
 */
@Component
public class ContentSearchIndexHooks implements SearchIndexHooks {

    private static final Logger log = LoggerFactory.getLogger(ContentSearchIndexHooks.class);

    private final SearchService searchService;
    private final ContentEmbeddingService contentEmbeddingService;

    public ContentSearchIndexHooks(SearchService searchService, ContentEmbeddingService contentEmbeddingService) {
        this.searchService = searchService;
        this.contentEmbeddingService = contentEmbeddingService;
    }

    @Override
    @Async
    public void onLessonPublished(Long lessonId) {
        refresh("lesson:" + lessonId);
    }

    @Override
    @Async
    public void onProblemPublished(Long problemId) {
        refresh("problem:" + problemId);
    }

    private void refresh(String reason) {
        try {
            var es = searchService.reindex();
            log.info("search reindex after {} => {}", reason, es);
        } catch (Exception ex) {
            log.warn("search reindex after {} failed: {}", reason, ex.getMessage());
        }
        try {
            var emb = contentEmbeddingService.reindexAll();
            log.info("embedding reindex after {} => upserted={}", reason, emb.get("upserted"));
        } catch (Exception ex) {
            log.warn("embedding reindex after {} failed: {}", reason, ex.getMessage());
        }
    }
}
