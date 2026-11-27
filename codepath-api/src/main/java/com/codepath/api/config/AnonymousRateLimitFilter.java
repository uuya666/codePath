package com.codepath.api.config;

import com.codepath.common.error.ErrorCode;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 对未带 JWT 的访客请求做按 IP 滑动窗口限流（mvp-defaults 60/min）。
 * 若启用 Redis（codepath.redis.enabled=true）则用 Redis 计数，否则本机内存。
 */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 20)
public class AnonymousRateLimitFilter extends OncePerRequestFilter {

    private final CodepathProperties properties;
    private final StringRedisTemplate redis;
    private final Map<String, Deque<Long>> windows = new ConcurrentHashMap<>();

    public AnonymousRateLimitFilter(CodepathProperties properties,
                                    ObjectProvider<StringRedisTemplate> redisProvider) {
        this.properties = properties;
        this.redis = redisProvider.getIfAvailable();
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        if (!properties.getAnonymous().isRateLimitEnabled()) {
            return true;
        }
        String path = request.getRequestURI();
        if (!path.startsWith("/api/v1/")) {
            return true;
        }
        if (path.startsWith("/api/v1/auth/")) {
            return true;
        }
        String auth = request.getHeader("Authorization");
        if (auth != null && auth.startsWith("Bearer ") && auth.length() > 7) {
            return true;
        }
        if (request.getParameter("access_token") != null && !request.getParameter("access_token").isBlank()) {
            return true;
        }
        return false;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        int limit = Math.max(1, properties.getAnonymous().getRateLimitPerMinute());
        String key = clientKey(request);
        boolean allowed;
        int remaining;
        if (redis != null) {
            Long used = redisRate(key, limit);
            allowed = used != null && used <= limit;
            remaining = allowed ? Math.max(0, limit - used.intValue()) : 0;
        } else {
            long now = System.currentTimeMillis();
            long windowStart = now - 60_000L;
            Deque<Long> q = windows.computeIfAbsent(key, k -> new ArrayDeque<>());
            synchronized (q) {
                while (!q.isEmpty() && q.peekFirst() < windowStart) {
                    q.pollFirst();
                }
                if (q.size() >= limit) {
                    allowed = false;
                    remaining = 0;
                } else {
                    q.addLast(now);
                    allowed = true;
                    remaining = Math.max(0, limit - q.size());
                }
            }
            if (windows.size() > 10_000) {
                windows.entrySet().removeIf(e -> {
                    Deque<Long> d = e.getValue();
                    synchronized (d) {
                        return d.isEmpty() || d.peekLast() < windowStart;
                    }
                });
            }
        }
        response.setHeader("X-RateLimit-Limit", String.valueOf(limit));
        response.setHeader("X-RateLimit-Remaining", String.valueOf(remaining));
        response.setHeader("X-RateLimit-Window", "60");
        response.setHeader("X-RateLimit-Store", redis != null ? "redis" : "memory");
        if (!allowed) {
            response.setHeader("Retry-After", "60");
            response.setStatus(429);
            response.setCharacterEncoding(StandardCharsets.UTF_8.name());
            response.setContentType(MediaType.APPLICATION_JSON_VALUE);
            response.getWriter().write(
                    "{\"code\":" + ErrorCode.TOO_MANY_REQUESTS.getCode()
                            + ",\"message\":\"" + ErrorCode.TOO_MANY_REQUESTS.getDefaultMessage()
                            + "\",\"data\":null}");
            return;
        }
        filterChain.doFilter(request, response);
    }

    /** 固定 60s 窗口 INCR；返回当前窗口计数 */
    private Long redisRate(String clientKey, int limit) {
        String redisKey = "cp:rl:anon:" + clientKey;
        Long count = redis.opsForValue().increment(redisKey);
        if (count != null && count == 1L) {
            redis.expire(redisKey, Duration.ofSeconds(60));
        }
        return count;
    }

    private static String clientKey(HttpServletRequest request) {
        String xff = request.getHeader("X-Forwarded-For");
        if (xff != null && !xff.isBlank()) {
            return xff.split(",")[0].trim();
        }
        return request.getRemoteAddr() == null ? "unknown" : request.getRemoteAddr();
    }
}
