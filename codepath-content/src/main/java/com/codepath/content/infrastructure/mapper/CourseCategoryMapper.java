package com.codepath.content.infrastructure.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.codepath.content.domain.CourseCategory;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface CourseCategoryMapper extends BaseMapper<CourseCategory> {
}
