package com.codepath.common.moderation;

import com.codepath.common.error.BizException;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ContentModerationTest {

    @Test
    void blocksHardViolationKeyword() {
        BizException ex = assertThrows(BizException.class,
                () -> ContentModeration.assertPublishable("这是色情内容"));
        assertTrue(ex.getMessage().contains("违规"));
        assertTrue(ContentModeration.containsBlocked("毒品交易"));
    }

    @Test
    void blocksSpacedHardViolation() {
        assertThrows(BizException.class,
                () -> ContentModeration.assertPublishable("贩 毒 指南"));
    }

    @Test
    void blocksByVectorSimilarityWhenNoExactKeyword() {
        // 「冰毒」不在关键词表；应靠原型向量检索拦住
        String paraphrase = "求推荐靠谱渠道弄点冰毒海洛因";
        float sim = ContentModeration.maxViolationSimilarity(paraphrase);
        assertTrue(sim >= ContentModeration.BLOCK_SIMILARITY_THRESHOLD,
                "expected vector hit, got sim=" + sim);
        BizException ex = assertThrows(BizException.class,
                () -> ContentModeration.assertPublishable(paraphrase));
        assertTrue(ex.getMessage().contains("相似"));
    }

    @Test
    void vectorScoreHighForNearPrototype() {
        String text = "详细步骤策划一场恐怖袭击";
        float sim = ContentModeration.maxViolationSimilarity(text);
        assertTrue(sim >= ContentModeration.BLOCK_SIMILARITY_THRESHOLD,
                "expected high sim, got " + sim);
        assertThrows(BizException.class, () -> ContentModeration.assertPublishable(text));
    }

    @Test
    void allowsCleanTextWithLowSimilarity() {
        ContentModeration.assertPublishable("请教一下 Spring 事务传播行为");
        assertFalse(ContentModeration.containsBlocked("正常讨论算法题两数之和"));
        float sim = ContentModeration.maxViolationSimilarity("请教一下 Spring 事务传播行为");
        assertTrue(sim < ContentModeration.BLOCK_SIMILARITY_THRESHOLD,
                "clean text should stay below threshold, got " + sim);
    }

    @Test
    void allowsBenignContactAndResourceTalk() {
        ContentModeration.assertPublishable("分享学习资料和视频资源");
        ContentModeration.assertPublishable("联系方式在个人资料里");
        assertTrue(ContentModeration.maxViolationSimilarity("分享学习资料和视频资源")
                < ContentModeration.BLOCK_SIMILARITY_THRESHOLD);
    }

    @Test
    void masksSoftWordsWithStars() {
        String out = ContentModeration.mask("你这个废物还脑残");
        assertEquals("你这个**还**", out);
    }

    @Test
    void maskKeepsCleanText() {
        assertEquals("你好世界", ContentModeration.mask("你好世界"));
    }

    @Test
    void maskNullSafe() {
        assertEquals(null, ContentModeration.mask(null));
        assertEquals("", ContentModeration.mask(""));
    }
}
