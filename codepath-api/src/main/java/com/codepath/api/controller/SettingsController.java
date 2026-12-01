package com.codepath.api.controller;

import com.codepath.ai.application.AiRuntimeSettings;
import com.codepath.ai.infrastructure.LlmProvider;
import com.codepath.common.api.ApiResponse;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 用户端设置：当前仅支持 AI 模型自定义（OpenAI 兼容接口）。
 */
@RestController
@RequestMapping("/api/v1/settings")
@RequiredArgsConstructor
public class SettingsController {

    private final AiRuntimeSettings aiRuntimeSettings;
    private final List<LlmProvider> providers;

    @GetMapping("/ai-model")
    public ApiResponse<?> getAiModel() {
        return ApiResponse.ok(aiRuntimeSettings.view());
    }

    @PutMapping("/ai-model")
    public ApiResponse<?> updateAiModel(@RequestBody UpdateBody body) {
        if (body == null) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请求体不能为空");
        }
        if (StringUtils.hasText(body.baseUrl()) && !looksLikeHttpUrl(body.baseUrl())) {
            throw new BizException(ErrorCode.BAD_REQUEST, "Base URL 需以 http:// 或 https:// 开头");
        }
        if (StringUtils.hasText(body.model()) && body.model().trim().length() > 128) {
            throw new BizException(ErrorCode.BAD_REQUEST, "模型名过长");
        }
        return ApiResponse.ok(aiRuntimeSettings.update(
                new AiRuntimeSettings.UpdateReq(body.enabled(), body.baseUrl(), body.model(), body.apiKey())));
    }

    @PostMapping("/ai-model/reset")
    public ApiResponse<?> resetAiModel() {
        return ApiResponse.ok(aiRuntimeSettings.clearOverride());
    }

    /** 用当前配置发一条极短补全，验证连通性。 */
    @PostMapping("/ai-model/test")
    public ApiResponse<?> testAiModel() {
        if (!aiRuntimeSettings.isUsable()) {
            Map<String, Object> fail = new LinkedHashMap<>();
            fail.put("ok", false);
            fail.put("message", aiRuntimeSettings.view().getHint());
            return ApiResponse.ok(fail);
        }
        LlmProvider provider = providers.stream()
                .filter(p -> !"template".equals(p.name()))
                .findFirst()
                .orElse(null);
        if (provider == null) {
            Map<String, Object> fail = new LinkedHashMap<>();
            fail.put("ok", false);
            fail.put("message", "未注册真实模型 Provider");
            return ApiResponse.ok(fail);
        }
        long t0 = System.currentTimeMillis();
        try {
            String reply = provider.complete(
                    "You are a connectivity probe. Reply with exactly: ok",
                    "ping");
            Map<String, Object> ok = new LinkedHashMap<>();
            ok.put("ok", true);
            ok.put("latencyMs", System.currentTimeMillis() - t0);
            ok.put("model", aiRuntimeSettings.snapshot().model());
            ok.put("preview", reply == null ? "" : reply.substring(0, Math.min(reply.length(), 120)));
            return ApiResponse.ok(ok);
        } catch (Exception ex) {
            Map<String, Object> fail = new LinkedHashMap<>();
            fail.put("ok", false);
            fail.put("latencyMs", System.currentTimeMillis() - t0);
            fail.put("message", ex.getMessage() == null ? "调用失败" : ex.getMessage());
            return ApiResponse.ok(fail);
        }
    }

    private static boolean looksLikeHttpUrl(String url) {
        String u = url.trim().toLowerCase();
        return u.startsWith("http://") || u.startsWith("https://");
    }

    public record UpdateBody(Boolean enabled, String baseUrl, String model, String apiKey) {}
}
