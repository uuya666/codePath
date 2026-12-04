package com.codepath.content.application;

import com.codepath.common.error.BizException;
import com.codepath.common.error.ErrorCode;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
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
 */
@Service
@RequiredArgsConstructor
public class ProjectCampAssetService {

    private static final Set<String> KINDS = Set.of(
            "API_DOC", "FRAMEWORK", "FRONTEND", "BACKEND", "DATABASE");

    private static final List<String> KIND_ORDER = List.of(
            "API_DOC", "FRAMEWORK", "FRONTEND", "BACKEND", "DATABASE");

    private final JdbcTemplate jdbcTemplate;
    private final ProjectCampService projectCampService;
    private final ProjectCampScaffoldService scaffoldService;

    public List<AssetView> list(String slug, Long userId) {
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        ensureDefaultAssets(camp);
        Long uid = userId == null ? -1L : userId;
        return jdbcTemplate.query(
                """
                SELECT a.id, a.code, a.kind, a.title, a.summary, a.filename, a.sort_order,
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
                        .claimed(rs.getBoolean("claimed"))
                        .build(),
                uid, camp.getId());
    }

    public List<AssetView> claim(String slug, Long userId, List<Long> assetIds) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        if (assetIds == null || assetIds.isEmpty()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请至少选择一项物料");
        }
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        Timestamp now = Timestamp.valueOf(LocalDateTime.now());
        for (Long assetId : assetIds) {
            if (assetId == null) continue;
            Integer ok = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM project_camp_asset WHERE id = ? AND camp_id = ?",
                    Integer.class, assetId, camp.getId());
            if (ok == null || ok == 0) {
                throw new BizException(ErrorCode.NOT_FOUND, "物料不存在：" + assetId);
            }
            insertClaimIfAbsent(userId, assetId, now);
        }
        return list(slug, userId);
    }

    /** 在线预览：返回 Markdown 正文，不自动领取；匿名可读。 */
    public AssetContent preview(String slug, Long userId, Long assetId) {
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        ensureDefaultAssets(camp);
        return findContent(camp, userId, assetId);
    }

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
    public BundleResult bundle(String slug, Long userId, List<Long> assetIds) {
        if (userId == null) {
            throw new BizException(ErrorCode.UNAUTHORIZED);
        }
        ProjectCampService.CampDetail camp = projectCampService.getBySlug(slug, userId);
        ensureDefaultAssets(camp);
        List<AssetView> all = list(slug, userId);
        List<AssetView> chosen;
        if (assetIds == null || assetIds.isEmpty()) {
            chosen = all;
        } else {
            for (Long id : assetIds) {
                if (id == null || all.stream().noneMatch(a -> a.getId().equals(id))) {
                    throw new BizException(ErrorCode.NOT_FOUND, "物料不存在：" + id);
                }
            }
            chosen = all.stream().filter(a -> assetIds.contains(a.getId())).toList();
        }
        if (chosen.isEmpty()) {
            throw new BizException(ErrorCode.BAD_REQUEST, "请至少选择一项物料");
        }
        claim(slug, userId, chosen.stream().map(AssetView::getId).toList());

        Set<String> kinds = new java.util.HashSet<>();
        chosen.forEach(a -> kinds.add(a.getKind()));
        Map<String, String> files = new LinkedHashMap<>(
                scaffoldService.files(camp, kinds, planJsonOf(camp.getId())));
        for (AssetView a : chosen) {
            AssetContent content = findContent(camp, userId, a.getId());
            files.put("docs/materials/" + a.getCode() + ".md",
                    content.getContentMd() == null ? "" : content.getContentMd());
        }
        return BundleResult.builder()
                .filename(camp.getSlug() + "-scaffold.zip")
                .bytes(zip(files))
                .build();
    }

    /** 幂等领取：H2 MODE=MySQL / MySQL 通用写法（先查后插，与 CourseFavoriteService 一致）。 */
    private void insertClaimIfAbsent(Long userId, Long assetId, Timestamp now) {
        Integer exists = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_camp_asset_claim WHERE user_id = ? AND asset_id = ?",
                Integer.class, userId, assetId);
        if (exists != null && exists > 0) return;
        jdbcTemplate.update(
                "INSERT INTO user_camp_asset_claim(user_id, asset_id, claimed_at) VALUES (?,?,?)",
                userId, assetId, now);
    }

    private AssetContent findContent(ProjectCampService.CampDetail camp, Long userId, Long assetId) {
        Long uid = userId == null ? -1L : userId;
        return jdbcTemplate.query(
                """
                SELECT a.id, a.code, a.kind, a.title, a.summary, a.filename, a.content_md,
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
                            .claimed(rs.getBoolean("claimed"))
                            .build();
                },
                uid, assetId, camp.getId());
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

    /** 创建营后立刻补默认物料（幂等）。 */
    public void ensureDefaults(ProjectCampService.CampDetail camp) {
        if (camp == null || camp.getId() == null) return;
        ensureDefaultAssets(camp);
    }

    /** AI 营或未种子营：按 category 补默认 5 包；旧占位稿升级为完整实战稿。 */
    private void ensureDefaultAssets(ProjectCampService.CampDetail camp) {
        Integer count = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM project_camp_asset WHERE camp_id = ?",
                Integer.class, camp.getId());
        String planJson = planJsonOf(camp.getId());
        if (count != null && count > 0) {
            refreshLegacyPlaceholders(camp, planJson);
            // 生成器为物料正文唯一真相源：已有包与脚手架同源刷新（含官方 SEED ERP 完整稿）
            refreshGeneratedContent(camp, planJson);
            return;
        }
        List<Map<String, Object>> packs = defaultPacks(camp, planJson);
        int order = 10;
        for (Map<String, Object> p : packs) {
            jdbcTemplate.update(
                    """
                    INSERT INTO project_camp_asset(camp_id, code, kind, title, summary, content_md, filename, sort_order)
                    SELECT ?,?,?,?,?,?,?,?
                    WHERE NOT EXISTS (
                        SELECT 1 FROM project_camp_asset WHERE camp_id = ? AND code = ?
                    )
                    """,
                    camp.getId(),
                    p.get("code"),
                    p.get("kind"),
                    p.get("title"),
                    p.get("summary"),
                    p.get("contentMd"),
                    p.get("filename"),
                    order,
                    camp.getId(),
                    p.get("code"));
            order += 10;
        }
    }
    /** 把已有 5 类物料的 title/summary/content_md 与当前脚手架生成器对齐。 */
    private void refreshGeneratedContent(ProjectCampService.CampDetail camp, String planJson) {
        for (Map<String, Object> p : defaultPacks(camp, planJson)) {
            jdbcTemplate.update(
                    """
                    UPDATE project_camp_asset
                    SET title = ?, summary = ?, content_md = ?, filename = ?
                    WHERE camp_id = ? AND code = ?
                    """,
                    p.get("title"), p.get("summary"), p.get("contentMd"), p.get("filename"),
                    camp.getId(), p.get("code"));
        }
    }

    /** 旧版默认包是 TODO 占位稿：与历史内容精确匹配时升级为完整实战稿（官方 SEED 营由 refreshGeneratedContent 覆盖）。 */
    private void refreshLegacyPlaceholders(ProjectCampService.CampDetail camp, String planJson) {
        if (camp.getSource() != null && "SEED".equalsIgnoreCase(camp.getSource().trim())) return;
        String label = camp.getTitle() == null ? "项目" : camp.getTitle();
        Map<String, String> legacy = legacyContents(label);
        List<Map<String, Object>> packs = defaultPacks(camp, planJson);
        for (Map<String, Object> p : packs) {
            String code = String.valueOf(p.get("code"));
            String old = legacy.get(code);
            if (old == null) continue;
            jdbcTemplate.update(
                    """
                    UPDATE project_camp_asset
                    SET title = ?, summary = ?, content_md = ?, filename = ?
                    WHERE camp_id = ? AND code = ? AND content_md = ?
                    """,
                    p.get("title"), p.get("summary"), p.get("contentMd"), p.get("filename"),
                    camp.getId(), code, old);
        }
    }

    /** 历史占位稿原文（用于精确匹配升级，避免误伤官方营或人工内容）。 */
    private static Map<String, String> legacyContents(String label) {
        Map<String, String> out = new LinkedHashMap<>();
        out.put("api-doc", "# " + label + " · 接口文档\n\n> 示例接口，默认 Mock。\n\n"
                + "| Method | Path | 说明 |\n| --- | --- | --- |\n"
                + "| GET | `/api/health` | 健康检查 |\n| GET | `/api/resources` | 列表 |\n"
                + "| POST | `/api/resources` | 创建 |\n");
        out.put("framework", "# " + label + " · 基础框架\n\n建议：`apps/api` + `apps/web` + `db/migrations`。\n本地先起依赖再跑 API。\n");
        out.put("frontend", "# " + label + " · 前端\n\n```vue\n<script setup lang=\"ts\">\n// TODO: 对接 /api/resources\n</script>\n```\n");
        out.put("backend", "# " + label + " · 后端\n\n```java\n@RestController\n@RequestMapping(\"/api/resources\")\nclass ResourceController { }\n```\n");
        out.put("database", "# " + label + " · 数据库\n\n```sql\nCREATE TABLE resource(\n"
                + "  id BIGSERIAL PRIMARY KEY,\n  name VARCHAR(120) NOT NULL,\n"
                + "  created_at TIMESTAMP NOT NULL DEFAULT NOW()\n);\n```\n");
        return out;
    }

    /** 读取营的确认方案 JSON（AI 营含 scaffold 领域定义）。 */
    private String planJsonOf(Long campId) {
        if (campId == null) return null;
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
        private boolean claimed;
    }

    @Data
    @Builder
    public static class BundleResult {
        private String filename;
        private byte[] bytes;
    }
}