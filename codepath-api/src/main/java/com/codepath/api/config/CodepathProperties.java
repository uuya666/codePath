package com.codepath.api.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;

@Data
@ConfigurationProperties(prefix = "codepath")
public class CodepathProperties {

    private Anonymous anonymous = new Anonymous();
    private Retention retention = new Retention();

    @Data
    public static class Anonymous {
        /** mvp-defaults：访客只读公开接口的每分钟上限 */
        private int rateLimitPerMinute = 60;
        private boolean rateLimitEnabled = true;
    }

    @Data
    public static class Retention {
        private int interviewMessagesDays = 90;
        private int resumeJdDays = 30;
        private int reportsDays = 365;
        /** 开发期可缩短调度间隔；生产用 daily cron */
        private String cleanupCron = "0 30 3 * * *";
        private boolean cleanupEnabled = true;
    }
}
