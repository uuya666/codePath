package com.codepath.judge.infrastructure;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.codepath.judge.domain.Submission;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface SubmissionMapper extends BaseMapper<Submission> {
}
