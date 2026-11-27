package com.codepath.api.config;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.connection.RedisStandaloneConfiguration;
import org.springframework.data.redis.connection.lettuce.LettuceConnectionFactory;
import org.springframework.data.redis.core.StringRedisTemplate;

@Configuration
@ConditionalOnProperty(prefix = "codepath.redis", name = "enabled", havingValue = "true")
public class RedisRateLimitConfig {

    @Bean
    public LettuceConnectionFactory lettuceConnectionFactory(org.springframework.core.env.Environment env) {
        String host = env.getProperty("codepath.redis.host", "127.0.0.1");
        int port = Integer.parseInt(env.getProperty("codepath.redis.port", "6379"));
        RedisStandaloneConfiguration cfg = new RedisStandaloneConfiguration(host, port);
        return new LettuceConnectionFactory(cfg);
    }

    @Bean
    public StringRedisTemplate stringRedisTemplate(LettuceConnectionFactory factory) {
        return new StringRedisTemplate(factory);
    }
}
