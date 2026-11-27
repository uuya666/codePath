package com.codepath.common.storage;

import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * 本地目录对象存储：MinIO 镜像拉不到时仍可演示代码快照 / 报告导出。
 */
@Component
@ConditionalOnProperty(prefix = "codepath.storage", name = "enabled", havingValue = "true")
@org.springframework.boot.autoconfigure.condition.ConditionalOnExpression(
        "'${codepath.storage.type:local}'.equalsIgnoreCase('local')")
public class LocalFsObjectStorage implements ObjectStorage {

    private static final Logger log = LoggerFactory.getLogger(LocalFsObjectStorage.class);

    @Value("${codepath.storage.local-dir:./data/object-store}")
    private String localDir;

    @Value("${codepath.storage.bucket:codepath}")
    private String bucket;

    private Path root;

    @PostConstruct
    public void init() throws IOException {
        root = Path.of(localDir, bucket).toAbsolutePath().normalize();
        Files.createDirectories(root);
        log.info("Local FS storage ready root={}", root);
    }

    @Override
    public boolean enabled() {
        return true;
    }

    @Override
    public String put(String objectKey, byte[] data, String contentType) {
        try {
            Path target = resolve(objectKey);
            Files.createDirectories(target.getParent());
            Files.write(target, data == null ? new byte[0] : data);
            return objectKey;
        } catch (IOException ex) {
            throw new IllegalStateException("local put failed: " + ex.getMessage(), ex);
        }
    }

    @Override
    public byte[] get(String objectKey) {
        try {
            return Files.readAllBytes(resolve(objectKey));
        } catch (IOException ex) {
            throw new IllegalStateException("local get failed: " + ex.getMessage(), ex);
        }
    }

    @Override
    public void delete(String objectKey) {
        try {
            Files.deleteIfExists(resolve(objectKey));
        } catch (IOException ex) {
            log.warn("local delete failed key={}: {}", objectKey, ex.getMessage());
        }
    }

    @Override
    public String bucket() {
        return bucket;
    }

    private Path resolve(String objectKey) {
        Path p = root.resolve(objectKey).normalize();
        if (!p.startsWith(root)) {
            throw new IllegalArgumentException("invalid object key");
        }
        return p;
    }
}
