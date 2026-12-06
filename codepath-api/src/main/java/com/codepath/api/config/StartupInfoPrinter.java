package com.codepath.api.config;

import com.codepath.ai.application.AiProviderStatusService;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.ApplicationListener;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

/**
 * 启动完成后在控制台打印访问入口：接口地址、接口文档、健康检查、前端界面、运营后台，
 * 以及当前生效的 AI 模型（是真实 Provider 还是模板降级）。
 * 前端地址取 {@code codepath.web.frontend-url}，可用环境变量 CODEPATH_FRONTEND_URL 覆盖；
 * 运营后台取 {@code codepath.web.admin-url}，可用 CODEPATH_ADMIN_URL 覆盖。
 * 这两行只是给人看的提示，不代表后台可免鉴权访问（后台接口仍限 ADMIN / CONTENT_OPS）。
 */
@Component
@RequiredArgsConstructor
public class StartupInfoPrinter implements ApplicationListener<ApplicationReadyEvent> {

    private static final String RULE = "─".repeat(64);

    private final Environment environment;
    private final CodepathProperties properties;
    private final AiProviderStatusService aiProviderStatus;

    @Override
    public void onApplicationEvent(ApplicationReadyEvent event) {
        // local.server.port 是实际监听端口，server.port=0（随机端口）时也能取到
        String port = environment.getProperty("local.server.port",
                environment.getProperty("server.port", "8080"));
        String contextPath = environment.getProperty("server.servlet.context-path", "");
        String api = "http://localhost:" + port + contextPath;
        String docPath = environment.getProperty("springdoc.swagger-ui.path", "/swagger-ui.html");
        String actuatorPath = environment.getProperty("management.endpoints.web.base-path", "/actuator");
        String frontendUrl = properties.getWeb().getFrontendUrl();
        String adminUrl = properties.getWeb().getAdminUrl();

        StringBuilder sb = new StringBuilder();
        sb.append(System.lineSeparator()).append(RULE).append(System.lineSeparator());
        sb.append("  CodePath API 已启动").append(System.lineSeparator());
        sb.append("  接口地址  ").append(api).append("/api/v1").append(System.lineSeparator());
        sb.append("  接口文档  ").append(api).append(docPath).append(System.lineSeparator());
        sb.append("  健康检查  ").append(api).append(actuatorPath).append("/health").append(System.lineSeparator());
        if (frontendUrl != null && !frontendUrl.isBlank()) {
            sb.append("  前端界面  ").append(frontendUrl)
                    .append("   （未启动请执行 .\\scripts\\dev-web.ps1）").append(System.lineSeparator());
        }
        if (adminUrl != null && !adminUrl.isBlank()) {
            sb.append("  运营后台  ").append(adminUrl)
                    .append("   （未启动请执行 .\\scripts\\dev-admin.ps1）").append(System.lineSeparator());
        }
        AiProviderStatusService.StatusView ai = aiProviderStatus.status();
        sb.append("  AI 模型   ").append(ai.getModel()).append(" @ ").append(ai.getBaseUrl());
        if (!ai.isUsingTemplateFallback()) {
            sb.append("   （真实 Provider 已注册）");
        } else if (ai.isApiKeyConfigured()) {
            sb.append("   （密钥已配置但 Provider 未注册，当前模板降级）");
        } else {
            sb.append("   （未配置 CODEPATH_OPENAI_API_KEY，目录问答/评分走模板）");
        }
        sb.append(System.lineSeparator());
        sb.append(RULE);
        // 提示信息走 stdout：与 Spring 的 Started 日志相邻显示，不带日志前缀更好读
        System.out.println(sb);
    }
}
