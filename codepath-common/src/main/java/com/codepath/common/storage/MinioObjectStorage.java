package com.codepath.common.storage;

import io.minio.BucketExistsArgs;
import io.minio.GetObjectArgs;
import io.minio.MakeBucketArgs;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import io.minio.RemoveObjectArgs;
import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

import java.io.ByteArrayInputStream;

@Component
@ConditionalOnProperty(prefix = "codepath.storage", name = "enabled", havingValue = "true")
@org.springframework.boot.autoconfigure.condition.ConditionalOnExpression(
        "'${codepath.storage.type:local}'.equalsIgnoreCase('minio')")
public class MinioObjectStorage implements ObjectStorage {

    private static final Logger log = LoggerFactory.getLogger(MinioObjectStorage.class);

    @Value("${codepath.storage.endpoint:http://127.0.0.1:9000}")
    private String endpoint;

    @Value("${codepath.storage.access-key:minio}")
    private String accessKey;

    @Value("${codepath.storage.secret-key:miniocodepath}")
    private String secretKey;

    @Value("${codepath.storage.bucket:codepath}")
    private String bucket;

    private MinioClient client;
    private volatile boolean ready;

    @PostConstruct
    public void init() {
        try {
            client = MinioClient.builder()
                    .endpoint(endpoint)
                    .credentials(accessKey, secretKey)
                    .build();
            boolean exists = client.bucketExists(BucketExistsArgs.builder().bucket(bucket).build());
            if (!exists) {
                client.makeBucket(MakeBucketArgs.builder().bucket(bucket).build());
                log.info("created MinIO bucket {}", bucket);
            }
            ready = true;
            log.info("MinIO storage ready endpoint={} bucket={}", endpoint, bucket);
        } catch (Exception ex) {
            ready = false;
            log.warn("MinIO init failed, storage disabled until reconnect: {}", ex.getMessage());
        }
    }

    @Override
    public boolean enabled() {
        return ready;
    }

    @Override
    public String put(String objectKey, byte[] data, String contentType) {
        ensureReady();
        try {
            byte[] body = data == null ? new byte[0] : data;
            client.putObject(PutObjectArgs.builder()
                    .bucket(bucket)
                    .object(objectKey)
                    .stream(new ByteArrayInputStream(body), body.length, -1)
                    .contentType(contentType == null ? "application/octet-stream" : contentType)
                    .build());
            return objectKey;
        } catch (Exception ex) {
            throw new IllegalStateException("MinIO put failed: " + ex.getMessage(), ex);
        }
    }

    @Override
    public byte[] get(String objectKey) {
        ensureReady();
        try (var in = client.getObject(GetObjectArgs.builder().bucket(bucket).object(objectKey).build())) {
            return in.readAllBytes();
        } catch (Exception ex) {
            throw new IllegalStateException("MinIO get failed: " + ex.getMessage(), ex);
        }
    }

    @Override
    public void delete(String objectKey) {
        if (!ready) {
            return;
        }
        try {
            client.removeObject(RemoveObjectArgs.builder().bucket(bucket).object(objectKey).build());
        } catch (Exception ex) {
            log.warn("MinIO delete failed key={}: {}", objectKey, ex.getMessage());
        }
    }

    @Override
    public String bucket() {
        return bucket;
    }

    private void ensureReady() {
        if (!ready) {
            throw new IllegalStateException("MinIO not ready");
        }
    }
}
