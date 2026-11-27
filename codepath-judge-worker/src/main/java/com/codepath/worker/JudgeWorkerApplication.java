package com.codepath.worker;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * 独立判题 Worker：无业务 HTTP，只消费 RocketMQ 并执行沙箱。
 */
@SpringBootApplication(scanBasePackages = {
        "com.codepath.judge",
        "com.codepath.common",
        "com.codepath.worker"
})
@MapperScan("com.codepath.judge.infrastructure")
public class JudgeWorkerApplication {

    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(JudgeWorkerApplication.class);
        app.setWebApplicationType(org.springframework.boot.WebApplicationType.SERVLET);
        app.run(args);
    }
}
