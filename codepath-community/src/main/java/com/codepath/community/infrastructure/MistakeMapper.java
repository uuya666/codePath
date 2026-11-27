package com.codepath.community.infrastructure;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.codepath.community.domain.Mistake;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface MistakeMapper extends BaseMapper<Mistake> {
}
