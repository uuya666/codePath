package com.codepath.judge.infrastructure;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.codepath.judge.domain.JudgeResult;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface JudgeResultMapper extends BaseMapper<JudgeResult> {
}
