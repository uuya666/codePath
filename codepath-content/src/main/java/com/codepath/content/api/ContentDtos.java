package com.codepath.content.api;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

public final class ContentDtos {
    private ContentDtos() {}

    @Data
    @Builder
    public static class CategoryView {
        private Long id;
        private String code;
        private String name;
        private Integer sortOrder;
        private Boolean visible;
        private String description;
    }

    @Data
    @Builder
    public static class CourseCard {
        private Long id;
        private String slug;
        private String title;
        private String summary;
        private String difficulty;
        private String categoryCode;
        private String categoryName;
        private LocalDateTime updatedAt;
        private Integer progressPercent;
    }

    @Data
    @Builder
    public static class LessonNavItem {
        private Long id;
        private String slug;
        private String title;
        private Integer sortOrder;
        private boolean current;
        private boolean completed;
    }

    @Data
    @Builder
    public static class ChapterNav {
        private Long id;
        private String title;
        private List<LessonNavItem> lessons;
    }

    @Data
    @Builder
    public static class ContentBlockView {
        private Long id;
        private String blockType;
        private String language;
        private String title;
        private String bodyMd;
        private String externalUrl;
    }

    @Data
    @Builder
    public static class RelatedProblem {
        private Long id;
        private String slug;
        private String title;
        private String difficulty;
    }

    @Data
    @Builder
    public static class LessonDetail {
        private Long id;
        private String slug;
        private String title;
        private Long courseId;
        private String courseSlug;
        private String courseTitle;
        private String courseSummary;
        private String contentVersion;
        private String sourceUrl;
        private String licenseInfo;
        private List<ContentBlockView> blocks;
        private List<ChapterNav> catalog;
        private Long prevLessonId;
        private String prevLessonSlug;
        private Long nextLessonId;
        private String nextLessonSlug;
        private List<RelatedProblem> relatedProblems;
        private boolean completed;
    }

    @Data
    public static class CompleteLessonRequest {
        private Long lessonId;
    }
}
