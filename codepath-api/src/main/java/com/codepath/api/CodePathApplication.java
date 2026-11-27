package com.codepath.api;

import org.mybatis.spring.annotation.MapperScan;
import com.codepath.api.config.CodepathProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.scheduling.annotation.EnableAsync;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication(scanBasePackages = "com.codepath")
@MapperScan({
        "com.codepath.user.infrastructure",
        "com.codepath.content.infrastructure.mapper",
        "com.codepath.judge.infrastructure",
        "com.codepath.community.infrastructure",
        "com.codepath.admin.infrastructure"
})
@EnableAsync
@EnableScheduling
@EnableConfigurationProperties(CodepathProperties.class)
public class CodePathApplication {
    public static void main(String[] args) {
        SpringApplication.run(CodePathApplication.class, args);
    }
}
