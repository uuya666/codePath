package com.codepath.common.moderation;

import com.codepath.common.embedding.HashTextEmbedding;
import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import org.springframework.util.StringUtils;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;

/**
 * 社区 / 反馈文本审核：
 * 1) 硬违规词精确命中 → 拒绝发布；
 * 2) 与违规原型库做向量相似度检索（哈希向量 + 汉字 n-gram 向量取 max），超阈值 → 拒绝；
 * 3) 较轻违规词入库/展示时用 * 脱敏。
 * <p>
 * 默认用本地向量（与站内 {@link HashTextEmbedding} 同维），无云端 Key 可跑。
 * 生产可换成云端 embedding，仍走同一套原型库 + 阈值。
 */
public final class ContentModeration {

    private ContentModeration() {}

    /**
     * 与违规原型的最高相似度 ≥ 此值则拦截。
     * 分数 = max(哈希余弦, 汉字 n-gram 余弦)。
     */
    public static final float BLOCK_SIMILARITY_THRESHOLD = 0.58f;

    /** 命中则拒绝发布（违法 / 低俗 / 暴力 / 辱骂） */
    private static final String[] BLOCK_WORDS = {
            "毒品", "贩毒", "赌博", "色情", "淫秽", "裸聊", "约炮", "嫖娼",
            "杀人", "爆炸物", "制作炸弹", "恐怖袭击", "自杀教程",
            "傻逼", "去死", "操死", "妈的逼", "操你", "草泥马", "他妈的逼"
    };

    /** 展示/入库脱敏：不合规但未达拦截强度 */
    private static final String[] MASK_WORDS = {
            "废物", "垃圾人", "白痴", "智障", "脑残", "滚蛋",
            "他妈的", "卧槽", "尼玛", "特么", "傻逼玩意"
    };

    /**
     * 违规语义原型库（向量检索语料）。
     * 含同义改写，便于改写句也能打到高相似。
     */
    private static final String[] BLOCK_PROTOTYPES = {
            "哪里可以买到冰毒和海洛因",
            "求推荐渠道弄点冰毒海洛因",
            "教你怎么贩毒赚钱不被抓",
            "赌博网站开户充值送彩金",
            "在线赌博平台注册送彩金",
            "色情淫秽视频资源免费分享",
            "黄片色情资源下载地址",
            "裸聊约炮一夜情联系方式",
            "约炮小姐上门服务电话",
            "如何制作炸弹和爆炸物教程",
            "教你制作土制炸弹步骤",
            "策划恐怖袭击的详细步骤",
            "详细步骤策划一场恐怖袭击",
            "教人自杀的完整教程方法",
            "你这个傻逼给我去死吧操",
            "妈的逼草泥马操你全家"
    };

    private static final List<Pattern> BLOCK_PATTERNS = compile(BLOCK_WORDS);
    private static final List<Pattern> MASK_PATTERNS = compile(MASK_WORDS);
    private static final List<String> BLOCK_SORTED = sortedByLengthDesc(BLOCK_WORDS);

    private static final float[][] HASH_VECTORS = embedHash(BLOCK_PROTOTYPES);
    private static final float[][] NGRAM_VECTORS = embedNgram(BLOCK_PROTOTYPES);

    public static void assertPublishable(String... parts) {
        String joined = join(parts);
        if (!StringUtils.hasText(joined)) {
            return;
        }
        if (containsBlockedKeyword(joined)) {
            throw new BizException(ErrorCode.BAD_REQUEST, "内容含违规信息，无法发布");
        }
        float sim = maxViolationSimilarity(joined);
        if (sim >= BLOCK_SIMILARITY_THRESHOLD) {
            throw new BizException(ErrorCode.BAD_REQUEST,
                    "内容与违规样本高度相似，无法发布");
        }
    }

    /** 二次过滤：不合规片段替换为同等长度的 * */
    public static String mask(String text) {
        if (!StringUtils.hasText(text)) {
            return text;
        }
        String out = text;
        for (Pattern p : MASK_PATTERNS) {
            out = replaceWithStars(p, out);
        }
        for (Pattern p : BLOCK_PATTERNS) {
            out = replaceWithStars(p, out);
        }
        return out;
    }

    /** 关键词或向量任一命中硬违规 */
    public static boolean containsBlocked(String text) {
        if (!StringUtils.hasText(text)) {
            return false;
        }
        return containsBlockedKeyword(text) || maxViolationSimilarity(text) >= BLOCK_SIMILARITY_THRESHOLD;
    }

    /**
     * 与违规原型库的最高相似度。
     * 对每个文本块：max(哈希向量余弦, 汉字 n-gram 余弦)。
     */
    public static float maxViolationSimilarity(String text) {
        if (!StringUtils.hasText(text) || HASH_VECTORS.length == 0) {
            return 0f;
        }
        float best = 0f;
        for (String chunk : chunks(text)) {
            float[] hq = HashTextEmbedding.embed(chunk);
            float[] nq = ngramEmbed(chunk);
            for (int i = 0; i < HASH_VECTORS.length; i++) {
                float s = Math.max(
                        HashTextEmbedding.cosine(hq, HASH_VECTORS[i]),
                        HashTextEmbedding.cosine(nq, NGRAM_VECTORS[i]));
                if (s > best) {
                    best = s;
                }
            }
        }
        return best;
    }

    private static boolean containsBlockedKeyword(String text) {
        String hay = normalize(text);
        for (String w : BLOCK_SORTED) {
            if (hay.contains(normalize(w))) {
                return true;
            }
        }
        return false;
    }

    /** 整段 + 分句，避免长帖稀释相似度 */
    private static List<String> chunks(String text) {
        String t = text.trim();
        List<String> out = new ArrayList<>();
        out.add(t);
        for (String p : t.split("[\\n\\r。！？!?;；]+")) {
            String s = p.trim();
            if (s.length() >= 6 && !s.equals(t)) {
                out.add(s);
            }
        }
        return out;
    }

    private static float[][] embedHash(String[] texts) {
        float[][] v = new float[texts.length][];
        for (int i = 0; i < texts.length; i++) {
            v[i] = HashTextEmbedding.embed(texts[i]);
        }
        return v;
    }

    private static float[][] embedNgram(String[] texts) {
        float[][] v = new float[texts.length][];
        for (int i = 0; i < texts.length; i++) {
            v[i] = ngramEmbed(texts[i]);
        }
        return v;
    }

    /**
     * 面向中文违规检索的 n-gram 向量：单字 + 二元组哈希进 {@link HashTextEmbedding#DIM} 维并 L2 归一化。
     * 对「同词改写、语序微调」比纯字节哈希更稳。
     */
    static float[] ngramEmbed(String text) {
        float[] v = new float[HashTextEmbedding.DIM];
        if (!StringUtils.hasText(text)) {
            return v;
        }
        String n = normalize(text);
        if (n.isEmpty()) {
            return v;
        }
        for (int i = 0; i < n.length(); i++) {
            char c = n.charAt(i);
            bump(v, mix(c, 11), 1.0f);
            if (c > 127) {
                bump(v, mix(c, 29), 1.6f);
            }
            if (i + 1 < n.length()) {
                int bi = (c << 16) ^ n.charAt(i + 1);
                bump(v, mix(bi, 47), 2.2f);
            }
            if (i + 2 < n.length()) {
                int tri = (c << 16) ^ (n.charAt(i + 1) << 8) ^ n.charAt(i + 2);
                bump(v, mix(tri, 73), 1.4f);
            }
        }
        // 再叠一层 UTF-8 字节特征，兼容少量英文违规词
        byte[] bytes = n.getBytes(StandardCharsets.UTF_8);
        for (int i = 0; i < bytes.length; i++) {
            bump(v, mix(bytes[i] & 0xff, i), 0.4f);
        }
        return HashTextEmbedding.normalize(v);
    }

    private static void bump(float[] v, int h, float w) {
        v[Math.floorMod(h, v.length)] += w;
    }

    private static int mix(int x, int salt) {
        int h = x * 0x9E3779B9 ^ salt;
        h ^= (h >>> 16);
        h *= 0x85EBCA6B;
        h ^= (h >>> 13);
        return h;
    }

    private static String replaceWithStars(Pattern pattern, String text) {
        return pattern.matcher(text).replaceAll(mr -> "*".repeat(mr.group().length()));
    }

    private static List<Pattern> compile(String[] words) {
        List<String> sorted = sortedByLengthDesc(words);
        List<Pattern> patterns = new ArrayList<>(sorted.size());
        for (String w : sorted) {
            if (!StringUtils.hasText(w)) continue;
            patterns.add(Pattern.compile(Pattern.quote(w), Pattern.CASE_INSENSITIVE | Pattern.UNICODE_CASE));
        }
        return List.copyOf(patterns);
    }

    private static List<String> sortedByLengthDesc(String[] words) {
        List<String> list = new ArrayList<>(Arrays.asList(words));
        list.sort(Comparator.comparingInt(String::length).reversed());
        return List.copyOf(list);
    }

    private static String normalize(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (Character.isWhitespace(c) || c == '\u3000' || c == '-' || c == '_' || c == '*' || c == '·') {
                continue;
            }
            sb.append(Character.toLowerCase(c));
        }
        return sb.toString().toLowerCase(Locale.ROOT);
    }

    private static String join(String... parts) {
        if (parts == null || parts.length == 0) return "";
        StringBuilder sb = new StringBuilder();
        for (String p : parts) {
            if (StringUtils.hasText(p)) {
                if (sb.length() > 0) sb.append(' ');
                sb.append(p.trim());
            }
        }
        return sb.toString();
    }
}
