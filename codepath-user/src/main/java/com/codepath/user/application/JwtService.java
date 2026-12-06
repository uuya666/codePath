package com.codepath.user.application;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Date;
import java.util.Map;

@Service
public class JwtService {

    /** 仓库里公开可见的默认开发密钥；命中它就说明 CODEPATH_JWT_SECRET 没生效，启动时告警。 */
    public static final String DEV_SECRET = "codepath-dev-secret-change-me-32bytes!!";
    /** JJWT HS256 的密钥下限（256 bit）。短于它 JJWT 直接抛 WeakKeyException，这里提前给出可读原因。 */
    private static final int MIN_SECRET_BYTES = 32;

    private static final Logger log = LoggerFactory.getLogger(JwtService.class);

    private final SecretKey key;
    private final long expireSeconds;

    public JwtService(
            @Value("${codepath.jwt.secret:" + DEV_SECRET + "}") String secret,
            @Value("${codepath.jwt.expire-seconds:604800}") long expireSeconds) {
        byte[] raw = secret == null ? new byte[0] : secret.getBytes(StandardCharsets.UTF_8);
        if (raw.length < MIN_SECRET_BYTES) {
            throw new IllegalStateException("codepath.jwt.secret 至少 " + MIN_SECRET_BYTES
                    + " 字节（HS256 下限），当前 " + raw.length
                    + " 字节；用 CODEPATH_JWT_SECRET 或仓库根 .env 覆盖，见 docs/ops-stack.md「JWT 密钥与轮换」");
        }
        if (DEV_SECRET.equals(secret)) {
            log.warn("codepath.jwt.secret 仍是仓库里的默认开发密钥：拿到仓库的人都能伪造 token。"
                    + "本地请在仓库根 .env 设 CODEPATH_JWT_SECRET=<32 字节以上随机串>，生产必须由环境变量注入。");
        }
        this.key = Keys.hmacShaKeyFor(raw);
        this.expireSeconds = expireSeconds;
    }

    public String issue(Long userId, String username, String role) {
        Instant now = Instant.now();
        return Jwts.builder()
                .subject(String.valueOf(userId))
                .claims(Map.of("username", username, "role", role))
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plusSeconds(expireSeconds)))
                .signWith(key)
                .compact();
    }

    public Claims parse(String token) {
        return Jwts.parser().verifyWith(key).build().parseSignedClaims(token).getPayload();
    }
}
