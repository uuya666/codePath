package com.codepath.content.infrastructure.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.codepath.content.domain.ContentBlock;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface ContentBlockMapper extends BaseMapper<ContentBlock> {
}
