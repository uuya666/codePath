package com.codepath.content.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

/**
 * 集训营可选物料：接口文档 / 框架 / 前端 / 后端 / 数据库，用户勾选获取并下载。
 * 单包下载为 Markdown 实战稿；勾选组合可打包为多文件可运行脚手架 ZIP。
 *
 * <p>本轮加固要点：
 * <ul>
 *   <li><b>读接口纯读化</b>：{@code list} / {@code preview} / {@code bundle} 不再写库。
 *       此前每次 GET 都会用生成器重写 5 条物料正文，既让读接口产生写副作用、
 *       又会静默还原人工修改，还导致每次请求重新生成 5 份完整 Markdown。</li>
 *   <li><b>版本化刷新</b>：物料新增 {@code generator_version}，正文只在版本落后时由显式刷新动作升级；
 *       {@code manual_locked} 标记人工改过的正文，刷新时跳过。</li>
 *   <li><b>消除 N+1</b>：打包时一次查询取出全部所选物料正文，领取改为批量校验。</li>
 * </ul>
 */
@Service
@RequiredArgsConstructor
public class ProjectCampAssetService {

    /** 当前生成器版本：物料正文 generator_version 低于此值时视为待升级。 */
    public static final int GENERATOR_VERSION = 1;

    private static final Set<String> KINDS = Set.of(
            "API_DOC", "FRAMEWORK", "FRONTEND", "BACKEND", "DATABASE");

    private static final List<String> KIND_ORDER = List.of(
            "API_DOC", "FRAMEWORK", "FRONTEND", "BACKEND", "DATABASE");

    private final JdbcTemplate jdbcTemplate;
    private final ProjectCampService projectCampService;
    private final ProjectCampScaffoldService scaffoldService;

    // ============================================================
    // 读接口（纯读，无任何写副作用）
    // ============================================================

    /** 物料列表：匿名可读，已登录时带出领取状态。 */
    public List<AssetView> list(String slug, Long userId) {
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        Long uid = userId == null ? -1L : userId;
        return jdbcTemplate.query(
                """
                SELECT a.id, a.code, a.kind, a.title, a.summary, a.filename, a.sort_order,
                       a.generator_version, a.manual_locked,
                       CASE WHEN c.asset_id IS NULL THEN FALSE ELSE TRUE END AS claimed
                FROM project_camp_asset a
                LEFT JOIN user_camp_asset_claim c
                  ON c.asset_id = a.id AND c.user_id = ?
                WHERE a.camp_id = ?
                ORDER BY a.sort_order, a.id
                """,
                (rs, i) -> AssetView.builder()
                        .id(rs.getLong("id"))
                        .code(rs.getString("code"))
                        .kind(rs.getString("kind"))
                        .title(rs.getString("title"))
                        .summary(rs.getString("summary"))
                        .filename(rs.getString("filename"))
                        .sortOrder(rs.getInt("sort_order"))
                        .generatorVersion(rs.getInt("generator_version"))
                        .manualLocked(rs.getBoolean("manual_locked"))
                        .claimed(rs.getBoolean("claimed"))
                        .build(),
                uid, camp.getId());
    }

    /** 在线预览：返回 Markdown 正文，不自动领取；匿名可读。 */
    public AssetContent preview(String slug, Long userId, Long assetId) {
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        return findContent(camp, userId, assetId);
    }

    // ============================================================
    // 写接口
    // ============================================================

    /** 勾选领取（幂等）；返回领取后的最新列表。 */
    @Transactional(rollbackFor = Exception.class)
    public List<AssetView> claim(String slug, Long userId, List<Long> assetIds) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (assetIds == null || assetIds.isEmpty()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请至少选择一项物料");
        }
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);

        List<Long> ids = assetIds.stream().filter(java.util.Objects::nonNull).distinct().toList();
        if (ids.isEmpty()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请至少选择一项物料");
        }
        // 批量校验归属，避免逐个 COUNT
        List<Long> found = jdbcTemplate.query(
                "SELECT id FROM project_camp_asset WHERE camp_id = ? AND id IN ("
                        + placeholders(ids.size()) + ")",
                (rs, i) -> rs.getLong(1),
                prepend(camp.getId(), ids));
        Set<Long> foundSet = new HashSet<>(found);
        for (Long id : ids) {
            if (!foundSet.contains(id)) {
                throw new BizException(ErrorCode.NOT_FOUND, "物料不存在：" + id);
            }
        }

        Timestamp now = Timestamp.valueOf(LocalDateTime.now());
        for (Long id : ids) {
            insertClaimIfAbsent(userId, id, now);
        }
        return list(slug, userId);
    }

    /** 单包下载：未领取则自动领取。 */
    @Transactional(rollbackFor = Exception.class)
    public AssetContent download(String slug, Long userId, Long assetId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        AssetContent content = findContent(camp, userId, assetId);
        if (!content.isClaimed()) {
            insertClaimIfAbsent(userId, assetId, Timestamp.valueOf(LocalDateTime.now()));
            content.setClaimed(true);
        }
        return content;
    }

    /**
     * 勾选组合打包：按所选物料类型生成多文件可运行脚手架 ZIP，
     * 并附营内物料原稿（docs/materials/）；未领取的自动领取。ids 为空时打包全部。
     */
    @Transactional(rollbackFor = Exception.class)
    public BundleResult bundle(String slug, Long userId, List<Long> assetIds) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        List<AssetView> all = list(slug, userId);
        if (all.isEmpty()) {
            throw new BizException(ErrorCode.NOT_FOUND, "该集训营暂无物料");
        }

        List<AssetView> chosen;
        if (assetIds == null || assetIds.isEmpty()) {
            chosen = all;
        } else {
            List<Long> ids = assetIds.stream().filter(java.util.Objects::nonNull).distinct().toList();
            Set<Long> allIds = new HashSet<>(all.stream().map(AssetView::getId).toList());
            for (Long id : ids) {
                if (!allIds.contains(id)) {
                    throw new BizException(ErrorCode.NOT_FOUND, "物料不存在：" + id);
                }
            }
            chosen = all.stream().filter(a -> ids.contains(a.getId())).toList();
        }
        if (chosen.isEmpty()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请至少选择一项物料");
        }

        Timestamp now = Timestamp.valueOf(LocalDateTime.now());
        for (AssetView a : chosen) {
            insertClaimIfAbsent(userId, a.getId(), now);
        }

        Set<String> kinds = new HashSet<>();
        chosen.forEach(a -> kinds.add(a.getKind()));
        Map<String, String> files = new LinkedHashMap<>(
                scaffoldService.files(camp, kinds, planJsonOf(camp.getId())));

        // 一次查询取出全部所选正文，避免逐个 findContent
        List<Long> chosenIds = chosen.stream().map(AssetView::getId).toList();
        Map<Long, AssetContent> contents = loadContents(camp.getId(), chosenIds);
        for (AssetView a : chosen) {
            AssetContent content = contents.get(a.getId());
            files.put("docs/materials/" + a.getCode() + ".md",
                    content == null || content.getContentMd() == null ? "" : content.getContentMd());
        }

        return BundleResult.builder()
                .filename(camp.getSlug() + "-scaffold.zip")
                .bytes(zip(files))
                .build();
    }

    /**
     * 显式刷新物料正文：把版本落后的物料升级到当前生成器版本。
     *
     * <p>仅营所有者可调用；{@code manual_locked} 的物料会被跳过，避免覆盖人工内容。
     * 营内缺失的物料种类会被补齐。
     *
     * @return 实际新增或更新的物料条数
     */
    @Transactional(rollbackFor = Exception.class)
    public int refresh(String slug, Long userId) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        if (camp.getOwnerUserId() == null || !userId.equals(camp.getOwnerUserId())) {
            throw new BizException(ErrorCode.FORBIDDEN, "只能刷新自己的 AI 集训营物料");
        }
        return ensureAssets(camp, false);
    }

    /**
     * 标记/取消物料的人工锁。锁定后刷新不会覆盖该物料正文。
     * 人工在后台或数据库改过正文后应加锁，避免被生成器静默还原。
     */
    @Transactional(rollbackFor = Exception.class)
    public AssetView setManualLock(String slug, Long userId, Long assetId, boolean locked) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        if (camp.getOwnerUserId() == null || !userId.equals(camp.getOwnerUserId())) {
            throw new BizException(ErrorCode.FORBIDDEN, "只能操作自己的 AI 集训营物料");
        }
        int updated = jdbcTemplate.update(
                "UPDATE project_camp_asset SET manual_locked = ? WHERE id = ? AND camp_id = ?",
                locked, assetId, camp.getId());
        if (updated == 0) {
            throw new BizException(ErrorCode.NOT_FOUND, "物料不存在");
        }
        return list(slug, userId).stream()
                .filter(a -> a.getId().equals(assetId))
                .findFirst()
                .orElseThrow(() -> new BizException(ErrorCode.NOT_FOUND, "物料不存在"));
    }

    // ============================================================
    // 物料补齐与版本升级
    // ============================================================

    /** 创建营后立刻补默认物料（幂等）。 */
    @Transactional(rollbackFor = Exception.class)
    public void ensureDefaults(ProjectCampService.CampDetail camp) {
        if (camp == null || camp.getId() == null) {
            return;
        }
        ensureAssets(camp, false);
    }

    /**
     * 启动期一次性回填：为缺失物料的营补齐 5 包，并把版本落后的正文升级到当前生成器版本。
     *
     * <p>幂等：已是最新版本或已人工加锁的物料不会被改写，因此可安全重复执行。
     * 这是把「读接口写副作用」迁移为「启动期一次性升级」的关键入口。
     *
     * @return 实际新增或更新的物料条数
     */
    @Transactional(rollbackFor = Exception.class)
    public int backfillAll() {
        List<ProjectCampService.CampDetail> camps = jdbcTemplate.query(
                """
                SELECT id, slug, title, summary, difficulty, category, estimated_hours, sort_order,
                       owner_user_id, source, template_result
                FROM project_camp
                WHERE status = 'PUBLISHED'
                """,
                (rs, i) -> {
                    Long owner = rs.getObject("owner_user_id") == null ? null : rs.getLong("owner_user_id");
                    return ProjectCampService.CampDetail.builder()
                            .id(rs.getLong("id"))
                            .slug(rs.getString("slug"))
                            .title(rs.getString("title"))
                            .summary(rs.getString("summary"))
                            .difficulty(rs.getString("difficulty"))
                            .category(rs.getString("category"))
                            .estimatedHours(rs.getInt("estimated_hours"))
                            .sortOrder(rs.getInt("sort_order"))
                            .ownerUserId(owner)
                            .source(rs.getString("source"))
                            .templateResult(rs.getBoolean("template_result"))
                            .stages(new ArrayList<>())
                            .build();
                });
        int changed = 0;
        for (ProjectCampService.CampDetail camp : camps) {
            changed += ensureAssets(camp, false);
        }
        return changed;
    }

    /**
     * 幂等补齐 + 版本升级。
     *
     * @param force 为 true 时忽略版本号强制重写（仍跳过人工锁）
     */
    private int ensureAssets(ProjectCampService.CampDetail camp, boolean force) {
        String planJson = planJsonOf(camp.getId());
        List<Map<String, Object>> packs = defaultPacks(camp, planJson);

        Map<String, int[]> existing = new HashMap<>();
        jdbcTemplate.query(
                "SELECT code, generator_version, manual_locked FROM project_camp_asset WHERE camp_id = ?",
                rs -> {
                    existing.put(rs.getString("code"), new int[]{
                            rs.getInt("generator_version"),
                            rs.getBoolean("manual_locked") ? 1 : 0});
                },
                camp.getId());

        int changed = 0;
        int order = 10;
        for (Map<String, Object> p : packs) {
            String code = String.valueOf(p.get("code"));
            int[] state = existing.get(code);
            if (state == null) {
                // 缺失：插入（NOT EXISTS 兜底并发重复插入）
                jdbcTemplate.update(
                        """
                        INSERT INTO project_camp_asset(
                          camp_id, code, kind, title, summary, content_md, filename, sort_order, generator_version)
                        SELECT ?,?,?,?,?,?,?,?,?
                        WHERE NOT EXISTS (
                            SELECT 1 FROM project_camp_asset WHERE camp_id = ? AND code = ?
                        )
                        """,
                        camp.getId(),
                        code,
                        p.get("kind"),
                        p.get("title"),
                        p.get("summary"),
                        p.get("contentMd"),
                        p.get("filename"),
                        order,
                        GENERATOR_VERSION,
                        camp.getId(),
                        code);
                changed++;
            } else if (state[1] == 1) {
                // 人工加锁：跳过，绝不覆盖人工内容
                continue;
            } else if (force || state[0] < GENERATOR_VERSION) {
                // 版本落后：升级到当前生成器版本
                jdbcTemplate.update(
                        """
                        UPDATE project_camp_asset
                        SET title = ?, summary = ?, content_md = ?, filename = ?, generator_version = ?
                        WHERE camp_id = ? AND code = ? AND manual_locked = FALSE
                        """,
                        p.get("title"), p.get("summary"), p.get("contentMd"), p.get("filename"),
                        GENERATOR_VERSION, camp.getId(), code);
                changed++;
            }
            order += 10;
        }
        return changed;
    }

    // ============================================================
    // 私有查询
    // ============================================================

    /** 幂等领取：H2 MODE=MySQL / MySQL 通用写法（先查后插，与 CourseFavoriteService 一致）。 */
    private void insertClaimIfAbsent(Long userId, Long assetId, Timestamp now) {
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_camp_asset_claim WHERE user_id = ? AND asset_id = ?",
                Integer.class, userId, assetId);
        if (exists != null && exists > 0) {
            return;
        }
        jdbcTemplate.update(
                "INSERT INTO user_camp_asset_claim(user_id, asset_id, claimed_at) VALUES (?,?,?)",
                userId, assetId, now);
    }

    private AssetContent findContent(ProjectCampService.CampDetail camp, Long userId, Long assetId) {
        Long uid = userId == null ? -1L : userId;
        return jdbcTemplate.query(
                """
                SELECT a.id, a.code, a.kind, a.title, a.summary, a.filename, a.content_md,
                       a.generator_version, a.manual_locked,
                       CASE WHEN c.asset_id IS NULL THEN FALSE ELSE TRUE END AS claimed
                FROM project_camp_asset a
                LEFT JOIN user_camp_asset_claim c
                  ON c.asset_id = a.id AND c.user_id = ?
                WHERE a.id = ? AND a.camp_id = ?
                """,
                rs -> {
                    if (!rs.next()) {
                        throw new BizException(ErrorCode.NOT_FOUND, "物料不存在");
                    }
                    return AssetContent.builder()
                            .id(rs.getLong("id"))
                            .code(rs.getString("code"))
                            .kind(rs.getString("kind"))
                            .title(rs.getString("title"))
                            .summary(rs.getString("summary"))
                            .filename(rs.getString("filename"))
                            .contentMd(rs.getString("content_md"))
                            .generatorVersion(rs.getInt("generator_version"))
                            .manualLocked(rs.getBoolean("manual_locked"))
                            .claimed(rs.getBoolean("claimed"))
                            .build();
                },
                uid, assetId, camp.getId());
    }

    /** 批量取正文（打包用），避免逐条查询。 */
    private Map<Long, AssetContent> loadContents(Long campId, List<Long> assetIds) {
        if (assetIds == null || assetIds.isEmpty()) {
            return Map.of();
        }
        Map<Long, AssetContent> out = new HashMap<>();
        jdbcTemplate.query(
                "SELECT id, code, kind, title, summary, filename, content_md,"
                        + " generator_version, manual_locked"
                        + " FROM project_camp_asset WHERE camp_id = ? AND id IN ("
                        + placeholders(assetIds.size()) + ")",
                rs -> {
                    AssetContent content = AssetContent.builder()
                            .id(rs.getLong("id"))
                            .code(rs.getString("code"))
                            .kind(rs.getString("kind"))
                            .title(rs.getString("title"))
                            .summary(rs.getString("summary"))
                            .filename(rs.getString("filename"))
                            .contentMd(rs.getString("content_md"))
                            .generatorVersion(rs.getInt("generator_version"))
                            .manualLocked(rs.getBoolean("manual_locked"))
                            .claimed(true)
                            .build();
                    out.put(content.getId(), content);
                },
                prepend(campId, assetIds));
        return out;
    }

    private static byte[] zip(Map<String, String> files) {
        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        try (ZipOutputStream zos = new ZipOutputStream(bos, StandardCharsets.UTF_8)) {
            for (Map.Entry<String, String> e : files.entrySet()) {
                zos.putNextEntry(new ZipEntry(e.getKey()));
                zos.write((e.getValue() == null ? "" : e.getValue()).getBytes(StandardCharsets.UTF_8));
                zos.closeEntry();
            }
        } catch (IOException ex) {
            throw new BizException(ErrorCode.INTERNAL, "脚手架打包失败");
        }
        return bos.toByteArray();
    }

    private static String placeholders(int n) {
        return String.join(",", java.util.Collections.nCopies(Math.max(n, 1), "?"));
    }

    private static Object[] prepend(Object first, List<Long> rest) {
        Object[] args = new Object[rest.size() + 1];
        args[0] = first;
        for (int i = 0; i < rest.size(); i++) {
            args[i + 1] = rest.get(i);
        }
        return args;
    }

    /** 读取营的确认方案 JSON（AI 营含 scaffold 领域定义）。 */
    private String planJsonOf(Long campId) {
        if (campId == null) {
            return null;
        }
        return jdbcTemplate.query(
                "SELECT plan_json FROM project_camp WHERE id = ?",
                rs -> rs.next() ? rs.getString(1) : null,
                campId);
    }

    /** 默认 5 包：内容来自脚手架生成器的完整实战稿（有方案时按方案定制）。 */
    private List<Map<String, Object>> defaultPacks(ProjectCampService.CampDetail camp, String planJson) {
        String cat = camp.getCategory() == null ? "general" : camp.getCategory().trim().toLowerCase(Locale.ROOT);
        Map<String, Object> brief = scaffoldService.scaffoldBrief(planJson, cat);
        boolean custom = Boolean.TRUE.equals(brief.get("custom"));
        String entity = String.valueOf(brief.get("entity"));
        String dlabel = String.valueOf(brief.get("label"));
        String prefix = custom ? dlabel : switch (cat) {
            case "erp" -> "ERP";
            case "wms" -> "WMS";
            case "ai-service" -> "AI客服";
            case "o2o" -> "外卖";
            case "crm" -> "CRM";
            default -> "项目";
        };
        List<Map<String, Object>> out = new ArrayList<>();
        for (String kind : KIND_ORDER) {
            String code = codeOf(kind);
            String title = prefix + " " + switch (kind) {
                case "API_DOC" -> "接口文档";
                case "FRAMEWORK" -> "基础框架";
                case "FRONTEND" -> "前端代码";
                case "BACKEND" -> "后端代码";
                default -> "数据库脚本";
            };
            String summary = switch (kind) {
                case "API_DOC" -> (custom ? dlabel + " " : "") + "REST 契约：字段、示例与错误码，可直接联调";
                case "FRAMEWORK" -> "目录树、模块职责与本地启动说明";
                case "FRONTEND" -> custom ? "Vue3 + Vite 的" + dlabel + "页面与 API 客户端，代理到 8080"
                        : "Vue3 + Vite 页面与 API 客户端，代理到 8080";
                case "BACKEND" -> custom ? entity + " 的 Controller / Service / 实体（Spring Boot 3 + JPA）"
                        : "Spring Boot 3 + JPA 的 Controller / Service / 实体";
                default -> (custom ? dlabel + " " : "") + "核心表 DDL 与种子数据，附 Postgres / H2 说明";
            };
            String filename = cat + "-" + ("DATABASE".equals(kind) ? "database.sql" : code) + ".md";
            out.add(pack(code, kind, title, summary, scaffoldService.kindMarkdown(camp, kind, planJson), filename));
        }
        return out;
    }

    private static String codeOf(String kind) {
        return switch (kind) {
            case "API_DOC" -> "api-doc";
            case "FRAMEWORK" -> "framework";
            case "FRONTEND" -> "frontend";
            case "BACKEND" -> "backend";
            case "DATABASE" -> "database";
            default -> kind.toLowerCase(Locale.ROOT);
        };
    }

    private static Map<String, Object> pack(
            String code, String kind, String title, String summary, String md, String filename) {
        if (!KINDS.contains(kind)) {
            throw new IllegalArgumentException("bad kind");
        }
        return Map.of(
                "code", code,
                "kind", kind,
                "title", title,
                "summary", summary,
                "contentMd", md,
                "filename", StringUtils.hasText(filename) ? filename : code + ".md");
    }

    // ============================================================
    // 内部模型
    // ============================================================

    @Data
    @Builder
    public static class AssetView {
        private Long id;
        private String code;
        private String kind;
        private String title;
        private String summary;
        private String filename;
        private Integer sortOrder;
        /** 正文由生成器产出的版本号；低于当前版本表示待升级 */
        private int generatorVersion;
        /** 人工加锁：刷新时跳过，避免覆盖人工内容 */
        private boolean manualLocked;
        private boolean claimed;
    }

    @Data
    @Builder
    public static class AssetContent {
        private Long id;
        private String code;
        private String kind;
        private String title;
        private String summary;
        private String filename;
        private String contentMd;
        private int generatorVersion;
        private boolean manualLocked;
        private boolean claimed;
    }

    @Data
    @Builder
    public static class BundleResult {
        private String filename;
        private byte[] bytes;
    }
}
