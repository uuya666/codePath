package com.codepath.content.infrastructure.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.codepath.content.domain.LearningProgress;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface LearningProgressMapper extends BaseMapper<LearningProgress> {
}
