package com.codepath.content.application;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.codepath.common.api.PageResult;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import com.codepath.common.growth.GrowthAwarder;
import com.codepath.content.api.ContentDtos;
import com.codepath.content.domain.Chapter;
import com.codepath.content.domain.ContentBlock;
import com.codepath.content.domain.Course;
import com.codepath.content.domain.CourseCategory;
import com.codepath.content.domain.LearningProgress;
import com.codepath.content.domain.Lesson;
import com.codepath.content.infrastructure.mapper.ChapterMapper;
import com.codepath.content.infrastructure.mapper.ContentBlockMapper;
import com.codepath.content.infrastructure.mapper.CourseCategoryMapper;
import com.codepath.content.infrastructure.mapper.CourseMapper;
import com.codepath.content.infrastructure.mapper.LearningProgressMapper;
import com.codepath.content.infrastructure.mapper.LessonMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ContentService {

    private final CourseCategoryMapper categoryMapper;
    private final CourseMapper courseMapper;
    private final ChapterMapper chapterMapper;
    private final LessonMapper lessonMapper;
    private final ContentBlockMapper contentBlockMapper;
    private final LearningProgressMapper progressMapper;
    private final JdbcTemplate jdbcTemplate;
    private final org.springframework.beans.factory.ObjectProvider<GrowthAwarder> growthAwarder;

    public List<ContentDtos.CategoryView> listCategories() {
        return categoryMapper.selectList(new LambdaQueryWrapper<CourseCategory>()
                        .eq(CourseCategory::getVisible, true)
                        .orderByAsc(CourseCategory::getSortOrder))
                .stream()
                .map(c -> ContentDtos.CategoryView.builder()
                        .id(c.getId())
                        .code(c.getCode())
                        .name(c.getName())
                        .sortOrder(c.getSortOrder())
                        .visible(c.getVisible())
                        .description(c.getDescription())
                        .build())
                .toList();
    }

    public PageResult<ContentDtos.CourseCard> searchCourses(String categoryCode, String keyword,
                                                            int page, int size, Long userId) {
        Long categoryId = null;
        if (StringUtils.hasText(categoryCode) && !"all".equalsIgnoreCase(categoryCode)) {
            CourseCategory cat = categoryMapper.selectOne(new LambdaQueryWrapper<CourseCategory>()
                    .eq(CourseCategory::getCode, categoryCode));
            if (cat == null) {
                throw new BizException(ErrorCode.NOT_FOUND, "内容域不存在");
            }
            categoryId = cat.getId();
        }

        LambdaQueryWrapper<Course> qw = new LambdaQueryWrapper<Course>()
                .eq(Course::getStatus, "PUBLISHED")
                .eq(categoryId != null, Course::getCategoryId, categoryId)
                .and(StringUtils.hasText(keyword), w -> w
                        .like(Course::getTitle, keyword)
                        .or()
                        .like(Course::getSummary, keyword))
                .orderByDesc(Course::getUpdatedAt);

        Page<Course> result = courseMapper.selectPage(new Page<>(page, size), qw);
        Map<Long, CourseCategory> categories = categoryMapper.selectList(null).stream()
                .collect(Collectors.toMap(CourseCategory::getId, c -> c));

        List<ContentDtos.CourseCard> items = result.getRecords().stream().map(course -> {
            CourseCategory cat = categories.get(course.getCategoryId());
            return ContentDtos.CourseCard.builder()
                    .id(course.getId())
                    .slug(course.getSlug())
                    .title(course.getTitle())
                    .summary(course.getSummary())
                    .difficulty(course.getDifficulty())
                    .categoryCode(cat == null ? null : cat.getCode())
                    .categoryName(cat == null ? null : cat.getName())
                    .updatedAt(course.getUpdatedAt())
                    .progressPercent(calcCourseProgress(userId, course.getId()))
                    .build();
        }).toList();

        return new PageResult<>(result.getTotal(), page, size, items);
    }

    public ContentDtos.LessonDetail getLesson(String courseSlug, String lessonSlug, Long userId) {
        Course course = requirePublishedCourse(courseSlug);
        Lesson lesson = lessonMapper.selectOne(new LambdaQueryWrapper<Lesson>()
                .eq(Lesson::getCourseId, course.getId())
                .eq(Lesson::getSlug, lessonSlug)
                .eq(Lesson::getStatus, "PUBLISHED"));
        if (lesson == null) {
            throw new BizException(ErrorCode.NOT_FOUND, "章节不存在");
        }
        return buildLessonDetail(course, lesson, userId);
    }

    public ContentDtos.LessonDetail getLessonById(Long lessonId, Long userId) {
        Lesson lesson = lessonMapper.selectById(lessonId);
        if (lesson == null || !"PUBLISHED".equals(lesson.getStatus())) {
            throw new BizException(ErrorCode.NOT_FOUND, "章节不存在");
        }
        Course course = courseMapper.selectById(lesson.getCourseId());
        if (course == null || !"PUBLISHED".equals(course.getStatus())) {
            throw new BizException(ErrorCode.NOT_FOUND, "课程不存在");
        }
        return buildLessonDetail(course, lesson, userId);
    }

    @Transactional
    public void completeLesson(Long userId, Long lessonId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        Lesson lesson = lessonMapper.selectById(lessonId);
        if (lesson == null || !"PUBLISHED".equals(lesson.getStatus())) {
            throw new BizException(ErrorCode.NOT_FOUND, "章节不存在");
        }
        LearningProgress existing = progressMapper.selectOne(new LambdaQueryWrapper<LearningProgress>()
                .eq(LearningProgress::getUserId, userId)
                .eq(LearningProgress::getLessonId, lessonId));
        LocalDateTime now = LocalDateTime.now();
        if (existing == null) {
            LearningProgress p = new LearningProgress();
            p.setUserId(userId);
            p.setCourseId(lesson.getCourseId());
            p.setLessonId(lessonId);
            p.setStatus("COMPLETED");
            p.setCompletedAt(now);
            p.setUpdatedAt(now);
            progressMapper.insert(p);
        } else {
            existing.setStatus("COMPLETED");
            existing.setCompletedAt(now);
            existing.setUpdatedAt(now);
            progressMapper.updateById(existing);
        }
        GrowthAwarder awarder = growthAwarder.getIfAvailable();
        if (awarder != null) {
            awarder.award(userId, "LESSON_COMPLETE", "LESSON", String.valueOf(lessonId));
        }
    }

    private ContentDtos.LessonDetail buildLessonDetail(Course course, Lesson lesson, Long userId) {
        List<ContentBlock> blocks = contentBlockMapper.selectList(new LambdaQueryWrapper<ContentBlock>()
                .eq(ContentBlock::getLessonId, lesson.getId())
                .orderByAsc(ContentBlock::getSortOrder));

        List<Lesson> ordered = orderedLessons(course.getId());
        int idx = -1;
        for (int i = 0; i < ordered.size(); i++) {
            if (Objects.equals(ordered.get(i).getId(), lesson.getId())) {
                idx = i;
                break;
            }
        }
        Lesson prev = idx > 0 ? ordered.get(idx - 1) : null;
        Lesson next = (idx >= 0 && idx < ordered.size() - 1) ? ordered.get(idx + 1) : null;

        Set<Long> completed = completedLessonIds(userId, course.getId());

        return ContentDtos.LessonDetail.builder()
                .id(lesson.getId())
                .slug(lesson.getSlug())
                .title(lesson.getTitle())
                .courseId(course.getId())
                .courseSlug(course.getSlug())
                .courseTitle(course.getTitle())
                .courseSummary(course.getSummary())
                .contentVersion(lesson.getContentVersion())
                .sourceUrl(lesson.getSourceUrl())
                .licenseInfo(lesson.getLicenseInfo())
                .blocks(blocks.stream().map(b -> ContentDtos.ContentBlockView.builder()
                        .id(b.getId())
                        .blockType(b.getBlockType())
                        .language(b.getLanguage())
                        .title(b.getTitle())
                        .bodyMd(b.getBodyMd())
                        .externalUrl(b.getExternalUrl())
                        .build()).toList())
                .catalog(buildCatalog(course.getId(), lesson.getId(), completed))
                .prevLessonId(prev == null ? null : prev.getId())
                .prevLessonSlug(prev == null ? null : prev.getSlug())
                .nextLessonId(next == null ? null : next.getId())
                .nextLessonSlug(next == null ? null : next.getSlug())
                .relatedProblems(loadRelatedProblems(lesson.getId()))
                .completed(completed.contains(lesson.getId()))
                .build();
    }

    private List<ContentDtos.ChapterNav> buildCatalog(Long courseId, Long currentLessonId, Set<Long> completed) {
        List<Chapter> chapters = chapterMapper.selectList(new LambdaQueryWrapper<Chapter>()
                .eq(Chapter::getCourseId, courseId)
                .orderByAsc(Chapter::getSortOrder));
        List<Lesson> lessons = lessonMapper.selectList(new LambdaQueryWrapper<Lesson>()
                .eq(Lesson::getCourseId, courseId)
                .eq(Lesson::getStatus, "PUBLISHED")
                .orderByAsc(Lesson::getSortOrder));
        Map<Long, List<Lesson>> byChapter = lessons.stream()
                .collect(Collectors.groupingBy(Lesson::getChapterId));

        List<ContentDtos.ChapterNav> nav = new ArrayList<>();
        for (Chapter ch : chapters) {
            List<Lesson> chapterLessons = byChapter.getOrDefault(ch.getId(), List.of()).stream()
                    .sorted(Comparator.comparing(Lesson::getSortOrder))
                    .toList();
            nav.add(ContentDtos.ChapterNav.builder()
                    .id(ch.getId())
                    .title(ch.getTitle())
                    .lessons(chapterLessons.stream().map(l -> ContentDtos.LessonNavItem.builder()
                            .id(l.getId())
                            .slug(l.getSlug())
                            .title(l.getTitle())
                            .sortOrder(l.getSortOrder())
                            .current(Objects.equals(l.getId(), currentLessonId))
                            .completed(completed.contains(l.getId()))
                            .build()).toList())
                    .build());
        }
        return nav;
    }

    private List<Lesson> orderedLessons(Long courseId) {
        List<Chapter> chapters = chapterMapper.selectList(new LambdaQueryWrapper<Chapter>()
                .eq(Chapter::getCourseId, courseId)
                .orderByAsc(Chapter::getSortOrder));
        List<Lesson> all = new ArrayList<>();
        for (Chapter ch : chapters) {
            all.addAll(lessonMapper.selectList(new LambdaQueryWrapper<Lesson>()
                    .eq(Lesson::getChapterId, ch.getId())
                    .eq(Lesson::getStatus, "PUBLISHED")
                    .orderByAsc(Lesson::getSortOrder)));
        }
        return all;
    }

    private Course requirePublishedCourse(String slug) {
        Course course = courseMapper.selectOne(new LambdaQueryWrapper<Course>()
                .eq(Course::getSlug, slug)
                .eq(Course::getStatus, "PUBLISHED"));
        if (course == null) {
            throw new BizException(ErrorCode.NOT_FOUND, "课程不存在");
        }
        return course;
    }

    private Integer calcCourseProgress(Long userId, Long courseId) {
        if (userId == null) {
            return 0;
        }
        Long total = lessonMapper.selectCount(new LambdaQueryWrapper<Lesson>()
                .eq(Lesson::getCourseId, courseId)
                .eq(Lesson::getStatus, "PUBLISHED"));
        if (total == 0) {
            return 0;
        }
        Long done = progressMapper.selectCount(new LambdaQueryWrapper<LearningProgress>()
                .eq(LearningProgress::getUserId, userId)
                .eq(LearningProgress::getCourseId, courseId)
                .eq(LearningProgress::getStatus, "COMPLETED"));
        return (int) Math.round(done * 100.0 / total);
    }

    private Set<Long> completedLessonIds(Long userId, Long courseId) {
        if (userId == null) {
            return Set.of();
        }
        return progressMapper.selectList(new LambdaQueryWrapper<LearningProgress>()
                        .eq(LearningProgress::getUserId, userId)
                        .eq(LearningProgress::getCourseId, courseId)
                        .eq(LearningProgress::getStatus, "COMPLETED"))
                .stream()
                .map(LearningProgress::getLessonId)
                .collect(Collectors.toSet());
    }

    private List<ContentDtos.RelatedProblem> loadRelatedProblems(Long lessonId) {
        return jdbcTemplate.query(
                """
                SELECT p.id, p.slug, p.title, p.difficulty
                FROM lesson_problem lp
                JOIN problem p ON p.id = lp.problem_id
                WHERE lp.lesson_id = ? AND p.status = 'PUBLISHED'
                """,
                (rs, rowNum) -> ContentDtos.RelatedProblem.builder()
                        .id(rs.getLong("id"))
                        .slug(rs.getString("slug"))
                        .title(rs.getString("title"))
                        .difficulty(rs.getString("difficulty"))
                        .build(),
                lessonId);
    }
}
