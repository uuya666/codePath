package com.codepath.judge.infrastructure;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.codepath.judge.domain.Problem;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface ProblemMapper extends BaseMapper<Problem> {
}
