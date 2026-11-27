package com.codepath.common.storage;

/**
 * 对象存储抽象：开发用 MinIO，生产可换 OSS。
 */
public interface ObjectStorage {

    boolean enabled();

    /** @return 对象键；失败抛异常或由实现决定降级 */
    String put(String objectKey, byte[] data, String contentType);

    byte[] get(String objectKey);

    void delete(String objectKey);

    String bucket();

    /** 持久化用 URI，如 local://bucket/key 或 minio://bucket/key */
    default String toUri(String objectKey) {
        String scheme = getClass().getSimpleName().toLowerCase().contains("minio") ? "minio" : "local";
        return scheme + "://" + bucket() + "/" + objectKey;
    }

    default String fromUri(String uri) {
        if (uri == null) {
            return null;
        }
        String p1 = "minio://" + bucket() + "/";
        String p2 = "local://" + bucket() + "/";
        if (uri.startsWith(p1)) {
            return uri.substring(p1.length());
        }
        if (uri.startsWith(p2)) {
            return uri.substring(p2.length());
        }
        return null;
    }
}
