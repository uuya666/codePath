package com.codepath.common.storage;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

@Component
@ConditionalOnProperty(prefix = "codepath.storage", name = "enabled", havingValue = "false", matchIfMissing = true)
public class NoopObjectStorage implements ObjectStorage {

    @Override
    public boolean enabled() {
        return false;
    }

    @Override
    public String put(String objectKey, byte[] data, String contentType) {
        return objectKey;
    }

    @Override
    public byte[] get(String objectKey) {
        return new byte[0];
    }

    @Override
    public void delete(String objectKey) {
        // no-op
    }

    @Override
    public String bucket() {
        return "";
    }
}
