package com.codepath.user.infrastructure;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.codepath.user.domain.User;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface UserMapper extends BaseMapper<User> {
}
