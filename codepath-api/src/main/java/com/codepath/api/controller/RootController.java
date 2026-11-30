package com.codepath.api.controller;

import com.codepath.api.config.CodepathProperties;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 浏览器直接打开 :8080 时不再 403，引导去前端。
 */
@RestController
@RequiredArgsConstructor
public class RootController {

    private final CodepathProperties properties;

    @GetMapping(value = "/", produces = MediaType.TEXT_HTML_VALUE)
    public String indexHtml() {
        String frontendUrl = properties.getWeb().getFrontendUrl();
        return """
                <!doctype html>
                <html lang="zh-CN">
                <head>
                  <meta charset="utf-8"/>
                  <meta name="viewport" content="width=device-width,initial-scale=1"/>
                  <title>CodePath API</title>
                  <style>
                    body{margin:0;font-family:"Plus Jakarta Sans","Segoe UI",sans-serif;background:#f7f8fa;color:#1d2129}
                    .box{max-width:520px;margin:12vh auto;padding:2rem;background:#fff;border:1px solid #e5e6eb;border-radius:12px}
                    h1{font-size:1.35rem;margin:0 0 .5rem}
                    p{color:#86909c;line-height:1.6}
                    a.btn{display:inline-block;margin-top:1rem;padding:.55rem 1rem;background:#1677ff;color:#fff;
                      border-radius:8px;text-decoration:none;font-weight:600}
                    code{background:#f2f3f5;padding:.1rem .35rem;border-radius:4px}
                  </style>
                </head>
                <body>
                  <div class="box">
                    <h1>这里是 CodePath API（8080）</h1>
                    <p>界面请打开前端开发服务器 <code>__FRONTEND__</code>，不要直接浏览本端口。</p>
                    <p>健康检查：<a href="/actuator/health">/actuator/health</a></p>
                    <a class="btn" href="__FRONTEND__">打开前端</a>
                  </div>
                </body>
                </html>
                """.replace("__FRONTEND__", frontendUrl);
    }

    @GetMapping(value = "/", produces = MediaType.APPLICATION_JSON_VALUE)
    public Map<String, Object> indexJson() {
        return Map.of(
                "service", "codepath-api",
                "hint", "Open UI at " + properties.getWeb().getFrontendUrl(),
                "health", "/actuator/health"
        );
    }
}
