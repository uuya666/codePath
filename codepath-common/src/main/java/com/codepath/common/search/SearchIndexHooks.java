package com.codepath.common.search;

/**
 * 内容发布后的检索索引钩子；无实现时发布流程仍可用。
 */
public interface SearchIndexHooks {

    default void onLessonPublished(Long lessonId) {
    }

    default void onProblemPublished(Long problemId) {
    }
}
