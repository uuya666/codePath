package com.codepath.api.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;

@Data
@ConfigurationProperties(prefix = "codepath")
public class CodepathProperties {

    private Anonymous anonymous = new Anonymous();
    private Retention retention = new Retention();
    private Web web = new Web();

    @Data
    public static class Anonymous {
        /** mvp-defaults：访客只读公开接口的每分钟上限 */
        private int rateLimitPerMinute = 60;
        private boolean rateLimitEnabled = true;
    }

    @Data
    public static class Web {
        /** 启动日志与 8080 根路径引导页展示的前端地址，可用 CODEPATH_FRONTEND_URL 覆盖 */
        private String frontendUrl = "http://localhost:5173";
        /** 运营后台（apps/admin）地址，只用于启动日志与引导页提示，可用 CODEPATH_ADMIN_URL 覆盖 */
        private String adminUrl = "http://localhost:5174";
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
