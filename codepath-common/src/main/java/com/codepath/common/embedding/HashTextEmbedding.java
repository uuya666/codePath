package com.codepath.common.embedding;

import java.nio.charset.StandardCharsets;
import java.util.Locale;

/**
 * 固定维度本地哈希向量，供 ES knn 与无云端 Key 时演示语义检索。
 */
public final class HashTextEmbedding {

    public static final int DIM = 256;
    public static final String MODEL = "hash-v1-" + DIM;

    private HashTextEmbedding() {
    }

    public static float[] embed(String text) {
        float[] v = new float[DIM];
        if (text == null || text.isBlank()) {
            return v;
        }
        String norm = text.toLowerCase(Locale.ROOT).replaceAll("\\s+", " ").trim();
        byte[] bytes = norm.getBytes(StandardCharsets.UTF_8);
        for (int i = 0; i < bytes.length; i++) {
            int h1 = mix(bytes[i] & 0xff, i);
            v[Math.floorMod(h1, DIM)] += 1.0f;
            if (i + 2 < bytes.length) {
                int tri = ((bytes[i] & 0xff) << 16) | ((bytes[i + 1] & 0xff) << 8) | (bytes[i + 2] & 0xff);
                int h3 = mix(tri, i * 31);
                v[Math.floorMod(h3, DIM)] += 1.5f;
            }
        }
        for (int i = 0; i < norm.length() - 1; i++) {
            char a = norm.charAt(i);
            char b = norm.charAt(i + 1);
            if (a > 127 || b > 127) {
                int h = mix((a << 16) ^ b, i * 17);
                v[Math.floorMod(h, DIM)] += 2.0f;
            }
        }
        return normalize(v);
    }

    public static float[] normalize(float[] v) {
        double sum = 0;
        for (float x : v) {
            sum += x * x;
        }
        if (sum <= 1e-12) {
            return v;
        }
        float inv = (float) (1.0 / Math.sqrt(sum));
        for (int i = 0; i < v.length; i++) {
            v[i] *= inv;
        }
        return v;
    }

    /** 余弦相似度；输入假定已 L2 归一化（{@link #embed} 输出即如此）。 */
    public static float cosine(float[] a, float[] b) {
        if (a == null || b == null || a.length == 0 || a.length != b.length) {
            return 0f;
        }
        double sum = 0;
        for (int i = 0; i < a.length; i++) {
            sum += (double) a[i] * b[i];
        }
        if (sum > 1.0) return 1f;
        if (sum < -1.0) return -1f;
        return (float) sum;
    }

    private static int mix(int x, int salt) {
        int h = x * 0x9E3779B9 ^ salt;
        h ^= (h >>> 16);
        h *= 0x85EBCA6B;
        h ^= (h >>> 13);
        return h;
    }
}
