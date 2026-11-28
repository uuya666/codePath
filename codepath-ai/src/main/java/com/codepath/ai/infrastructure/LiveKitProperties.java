package com.codepath.ai.infrastructure;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * LiveKit SFU；未配置 key/secret 时关闭，面试 RTC 回退本地信令。
 */
@Component
@ConfigurationProperties(prefix = "codepath.ai.livekit")
public class LiveKitProperties {

    /** ws(s)://host:7880 */
    private String url = "";
    private String apiKey = "";
    private String apiSecret = "";
    private boolean enabled;
    /** token 有效期秒 */
    private int tokenTtlSeconds = 7200;

    public boolean isConfigured() {
        return enabled
                && url != null && !url.isBlank()
                && apiKey != null && !apiKey.isBlank()
                && apiSecret != null && !apiSecret.isBlank();
    }

    public String getUrl() {
        return url;
    }

    public void setUrl(String url) {
        this.url = url;
    }

    public String getApiKey() {
        return apiKey;
    }

    public void setApiKey(String apiKey) {
        this.apiKey = apiKey;
    }

    public String getApiSecret() {
        return apiSecret;
    }

    public void setApiSecret(String apiSecret) {
        this.apiSecret = apiSecret;
    }

    public boolean isEnabled() {
        return enabled;
    }

    public void setEnabled(boolean enabled) {
        this.enabled = enabled;
    }

    public int getTokenTtlSeconds() {
        return tokenTtlSeconds;
    }

    public void setTokenTtlSeconds(int tokenTtlSeconds) {
        this.tokenTtlSeconds = tokenTtlSeconds;
    }
}
