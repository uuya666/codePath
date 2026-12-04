package com.codepath.content.application;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * 集训营实战脚手架生成器：按营的业务类别与勾选的物料类型，
 * 产出可直接落盘运行的多文件工程（接口文档 / 基础框架 / 前端 / 后端 / 数据库）。
 * 纯生成逻辑，不访问数据库；由 {@link ProjectCampAssetService} 组合打包为 ZIP。
 */
@Service
public class ProjectCampScaffoldService {

    /** 生成工程文件：path -> content（LinkedHashMap 保证 ZIP 内顺序稳定）。 */
    public Map<String, String> files(ProjectCampService.CampDetail camp, Set<String> kinds) {
        return files(camp, kinds, (String) null);
    }

    /** 按确认方案 JSON（含 scaffold 领域定义）定制生成；无方案/非法时按营类别回落。 */
    public Map<String, String> files(ProjectCampService.CampDetail camp, Set<String> kinds, String planJson) {
        Domain d = resolveDomain(planJson, camp == null ? null : camp.getCategory());
        Map<String, String> out = new LinkedHashMap<>();
        out.put("README.md", readme(camp, d, kinds));
        if (kinds.contains("API_DOC")) {
            out.put("docs/api.md", apiDoc(camp, d));
        }
        if (kinds.contains("FRAMEWORK")) {
            out.put(".gitignore", GITIGNORE);
            out.put("docker-compose.yml", compose(d));
            out.put("docs/structure.md", structure(camp, d, kinds));
        }
        if (kinds.contains("BACKEND")) {
            backend(out, d);
        }
        if (kinds.contains("FRONTEND")) {
            frontend(out, camp, d);
        }
        if (kinds.contains("DATABASE")) {
            out.put("db/migration/V1__init.sql", initSql(d));
            out.put("db/migration/V2__seed.sql", seedSql(d));
        }
        return out;
    }

    /** 单类物料的 Markdown 实战稿（用于默认物料包的 content_md 与在线预览）。 */
    public String kindMarkdown(ProjectCampService.CampDetail camp, String kind) {
        return kindMarkdown(camp, kind, (String) null);
    }

    /** 方案定制版实战稿。 */
    public String kindMarkdown(ProjectCampService.CampDetail camp, String kind, String planJson) {
        Domain d = resolveDomain(planJson, camp == null ? null : camp.getCategory());
        String title = camp == null || camp.getTitle() == null ? d.label : camp.getTitle();
        return switch (kind) {
            case "API_DOC" -> apiDoc(camp, d);
            case "FRAMEWORK" -> "# " + title + " · 基础框架\n\n"
                    + structureBody(camp, d, Set.of("API_DOC", "FRAMEWORK", "BACKEND", "FRONTEND", "DATABASE"))
                    + "\n> 在物料区勾选后「打包下载 ZIP」，即可获得上述结构的完整可运行工程。\n";
            case "FRONTEND" -> "# " + title + " · 前端代码\n\n"
                    + "> Vue 3 + Vite + TS；`/api` 代理到 `http://localhost:8080`。`pnpm install && pnpm dev` 启动。完整工程请打包下载。\n\n"
                    + "## src/App.vue\n\n```vue\n" + appVue(camp, d) + "```\n\n"
                    + "## src/api.ts\n\n```ts\n" + (usesAuthToken(d) ? ERP_API_TS : API_TS) + "```\n";
            case "BACKEND" -> switch (d.key) {
                case "erp" -> "# " + title + " · 后端代码\n\n"
                        + "> Spring Boot 3 + JPA + H2；写接口需 `Bearer demo-token`。完整工程请打包下载。\n\n"
                        + "## ProductService.java\n\n```java\n" + erpProductServiceJava() + "```\n\n"
                        + "## DemoAuthFilter.java\n\n```java\n" + demoAuthFilterJava() + "```\n";
                case "wms" -> "# " + title + " · 后端代码\n\n"
                        + "> Spring Boot 3 + JPA + H2；写接口需 `Bearer demo-token`。完整工程请打包下载。\n\n"
                        + "## StockItemService.java\n\n```java\n" + wmsStockItemServiceJava() + "```\n\n"
                        + "## DemoAuthFilter.java\n\n```java\n" + demoAuthFilterJava() + "```\n";
                case "ai-service" -> "# " + title + " · 后端代码\n\n"
                        + "> Spring Boot 3 + JPA + H2；FAQ 写接口需 `Bearer demo-token`；提问匿名。完整工程请打包下载。\n\n"
                        + "## FaqEntryService.java\n\n```java\n" + aiFaqServiceJava() + "```\n\n"
                        + "## DemoAuthFilter.java\n\n```java\n" + demoAuthFilterJava() + "```\n";
                case "o2o" -> "# " + title + " · 后端代码\n\n"
                        + "> Spring Boot 3 + JPA + H2；写接口需 `Bearer demo-token`。完整工程请打包下载。\n\n"
                        + "## OrderService.java\n\n```java\n" + o2oOrderServiceJava() + "```\n\n"
                        + "## DemoAuthFilter.java\n\n```java\n" + demoAuthFilterJava() + "```\n";
                case "crm" -> "# " + title + " · 后端代码\n\n"
                        + "> Spring Boot 3 + JPA + H2；写接口需 `Bearer demo-token`。完整工程请打包下载。\n\n"
                        + "## LeadService.java\n\n```java\n" + crmLeadServiceJava() + "```\n\n"
                        + "## DemoAuthFilter.java\n\n```java\n" + demoAuthFilterJava() + "```\n";
                default -> "# " + title + " · 后端代码\n\n"
                        + "> Spring Boot 3 + JPA + H2（文件库，无需 Docker）；`mvn spring-boot:run` 启动。完整工程请打包下载。\n\n"
                        + "## " + d.entity + "Service.java\n\n```java\n" + serviceJava(d) + "```\n\n"
                        + "## " + d.entity + "Controller.java\n\n```java\n" + controllerJava(d) + "```\n";
            };
            case "DATABASE" -> "# " + title + " · 数据库脚本\n\n"
                    + "> PostgreSQL 语法；开发环境后端默认 H2 由 JPA 自动建表，脚本用于 docker-compose 的 Postgres 或生产迁移。\n\n"
                    + "## V1__init.sql\n\n```sql\n" + initSql(d) + "```\n\n"
                    + "## V2__seed.sql\n\n```sql\n" + seedSql(d) + "```\n";
            default -> "# " + title + "\n";
        };
    }

    // ---------------------------------------------------------------- 领域定义

    private record Field(String name, String javaType, String column, String sqlType,
                         String json, String label, boolean editable, boolean required) {
        boolean numeric() { return "Long".equals(javaType) || "Integer".equals(javaType); }
    }

    private static final class Domain {
        final String key;
        final String label;
        final String entity;
        final String table;
        final String base;
        final List<Field> fields;
        String actionRow = "";
        String actionDoc = "";
        String serviceAction = "";
        String controllerAction = "";
        String repoExtra = "";
        String createExtras = "";
        String extraSql = "";
        String seedRows = "";
        String notes = "";
        boolean custom;
        String actionLabel = "无";
        String actionType = "none";

        Domain(String key, String label, String entity, String table, String base, List<Field> fields) {
            this.key = key;
            this.label = label;
            this.entity = entity;
            this.table = table;
            this.base = base;
            this.fields = fields;
        }
    }

    private Domain resolveDomain(String planJson, String category) {
        JsonNode plan = parseJson(planJson);
        JsonNode norm = normalizeScaffold(plan == null ? null : plan.get("scaffold"));
        if (norm != null) {
            Domain reg = registered(norm.path("domain").asText(""));
            if (reg != null) return reg;
            Domain custom = fromPlan(norm);
            if (custom != null) return custom;
        }
        Domain byCat = registered(category == null ? "" : category.trim().toLowerCase(Locale.ROOT));
        return byCat != null ? byCat : generic();
    }

    private static Domain registered(String key) {
        return switch (key == null ? "" : key) {
            case "erp" -> erp();
            case "wms" -> wms();
            case "ai-service" -> aiService();
            case "o2o" -> o2o();
            case "crm" -> crm();
            default -> null;
        };
    }

    private static final ObjectMapper JSON = new ObjectMapper();

    private static JsonNode parseJson(String raw) {
        if (raw == null || raw.isBlank()) return null;
        try {
            return JSON.readTree(raw);
        } catch (Exception e) {
            return null;
        }
    }

    private static Domain erp() {
        Domain d = new Domain("erp", "ERP 进销存", "Product", "product", "products", List.of(
                new Field("sku", "String", "nullable = false, unique = true, length = 64",
                        "VARCHAR(64) NOT NULL UNIQUE", "\"SKU-1001\"", "SKU", true, true),
                new Field("name", "String", "nullable = false, length = 120",
                        "VARCHAR(120) NOT NULL", "\"机械键盘\"", "商品名", true, true),
                new Field("priceCents", "Long", "nullable = false",
                        "BIGINT NOT NULL DEFAULT 0", "19900", "价格（分）", true, false),
                new Field("stockQty", "Integer", "nullable = false",
                        "INT NOT NULL DEFAULT 0", "120", "结存数量", false, false)));
        d.createExtras = """
                if (e.getPriceCents() == null) e.setPriceCents(0L);
                if (e.getStockQty() == null) e.setStockQty(0);
        """;
        // ERP 完整工程由 erpBackend / erpApiDoc 等专用生成器产出；此处保留领域摘要供 brief。
        d.serviceAction = "";
        d.controllerAction = "";
        d.actionRow = """
                | GET | `/api/products?page&size&q` | 商品分页（`q` 匹配 SKU/名称） |
                | POST | `/api/products/{id}/stock` | 入库/出库（写流水；`Idempotency-Key` 可选） |
                | GET | `/api/products/{id}/txns` | 商品库存流水 |
                | GET/POST/PUT/DELETE | `/api/customers` | 客户主数据 CRUD |
                """;
        d.actionDoc = """
                ### 入库 / 出库（写流水 + 可选幂等）

                ```bash
                curl -X POST http://localhost:8080/api/products/1/stock \\
                  -H 'Authorization: Bearer demo-token' \\
                  -H 'Content-Type: application/json' \\
                  -H 'Idempotency-Key: inbound-demo-1' \\
                  -d '{"delta": 10, "reason": "采购入库"}'
                ```

                - `delta > 0` 入库，`delta < 0` 出库；结存不足 `409`。
                - 每次成功变更写入 `inventory_txn`；同 `Idempotency-Key` 重放返回原商品，不重复加减。
                - 写接口（POST/PUT/DELETE）需 `Authorization: Bearer demo-token`；GET 匿名。
                """;
        d.extraSql = """
                CREATE TABLE customer (
                    id BIGSERIAL PRIMARY KEY,
                    name VARCHAR(64) NOT NULL,
                    phone VARCHAR(32) NOT NULL,
                    note VARCHAR(500) NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT NOW()
                );

                CREATE TABLE inventory_txn (
                    id BIGSERIAL PRIMARY KEY,
                    product_id BIGINT NOT NULL REFERENCES product(id),
                    delta INT NOT NULL,
                    reason VARCHAR(120) NULL,
                    idempotency_key VARCHAR(64) NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT NOW()
                );
                CREATE UNIQUE INDEX uk_inv_idem ON inventory_txn(idempotency_key);
                """;
        d.seedRows = """
                ('SKU-1001', '机械键盘', 19900, 120),
                ('SKU-1002', '无线鼠标', 9900, 300),
                ('SKU-1003', '27 寸显示器', 129900, 25)
                """;
        d.notes = """
                - 采购单 / 销售单头行结构与库存自动勾稽（当前用 `/stock` 模拟单据落账）。
                - 角色权限拆分（仓管只入出库、销售只看结存）。
                - 结存与流水对账任务 / 定时校验。
                """;
        d.actionLabel = "库存增减+流水+客户+鉴权"; d.actionType = "stock";
        return d;
    }

    private static Domain wms() {
        Domain d = new Domain("wms", "WMS 仓储履约", "StockItem", "stock_item", "stock-items", List.of(
                new Field("sku", "String", "nullable = false, length = 64",
                        "VARCHAR(64) NOT NULL", "\"SKU-1001\"", "SKU", true, true),
                new Field("locationCode", "String", "nullable = false, length = 32",
                        "VARCHAR(32) NOT NULL", "\"A-01\"", "库位", true, true),
                new Field("qty", "Integer", "nullable = false",
                        "INT NOT NULL DEFAULT 0", "80", "数量", false, false)));
        d.createExtras = """
                if (e.getQty() == null) e.setQty(0);
        """;
        d.repoExtra = "    Optional<StockItem> findBySkuAndLocationCode(String sku, String locationCode);\n";
        d.serviceAction = "";
        d.controllerAction = "";
        d.actionRow = """
                | POST | `/api/stock-items/{id}/move` | 移库（校验库位容量、写流水、发 Mock 通知） |
                | GET | `/api/stock-items/{id}/moves` | 单行移库流水 |
                | GET | `/api/stock-moves` | 全部移库流水 |
                | GET/POST | `/api/locations` | 库位主数据（列表走本地 Cache-Aside） |
                | GET | `/api/notifications` | 异步履约通知（内存 Mock） |
                """;
        d.actionDoc = """
                ### 移库

                ```bash
                curl -X POST http://localhost:8080/api/stock-items/1/move \\
                  -H 'Authorization: Bearer demo-token' \\
                  -H 'Content-Type: application/json' \\
                  -d '{"toLocation": "B-02", "qty": 5}'
                ```

                - 校验目标库位存在与容量；同 SKU 目标行不存在则创建；可用量不足 `409`。
                - 每次移库写 `stock_move` 流水，并往内存通知队列丢一条 Mock 事件。
                - 写接口需 `Bearer demo-token`；库位列表带进程内缓存（变更后失效）。
                """;
        d.extraSql = """
                CREATE TABLE location_bin (
                    id BIGSERIAL PRIMARY KEY,
                    code VARCHAR(32) NOT NULL UNIQUE,
                    capacity INT NOT NULL DEFAULT 100,
                    created_at TIMESTAMP NOT NULL DEFAULT NOW()
                );

                CREATE TABLE stock_move (
                    id BIGSERIAL PRIMARY KEY,
                    stock_item_id BIGINT NOT NULL,
                    sku VARCHAR(64) NOT NULL,
                    from_location VARCHAR(32) NOT NULL,
                    to_location VARCHAR(32) NOT NULL,
                    qty INT NOT NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT NOW()
                );
                """;
        d.seedRows = """
                ('SKU-1001', 'A-01', 80),
                ('SKU-1001', 'B-02', 40),
                ('SKU-2001', 'A-03', 15)
                """;
        d.notes = """
                - 波次拣货 / 出库单聚合。
                - 把内存通知替换为真实 MQ，并做消费幂等。
                - 库位热点读换成 Redis Cache-Aside（当前为进程内 Map 演示）。
                """;
        d.actionLabel = "移库+库位+流水+通知+鉴权"; d.actionType = "move";
        return d;
    }

    private static Domain aiService() {
        Domain d = new Domain("ai-service", "AI 智能客服", "FaqEntry", "faq_entry", "faq", List.of(
                new Field("question", "String", "nullable = false, length = 200",
                        "VARCHAR(200) NOT NULL", "\"如何退货\"", "问题", true, true),
                new Field("answer", "String", "nullable = false, length = 1000",
                        "VARCHAR(1000) NOT NULL", "\"签收后 7 天内可在订单页申请退货。\"", "答案", true, true),
                new Field("hitCount", "Integer", "nullable = false",
                        "INT NOT NULL DEFAULT 0", "0", "命中次数", false, false)));
        d.createExtras = """
                if (e.getHitCount() == null) e.setHitCount(0);
        """;
        d.serviceAction = "";
        d.controllerAction = "";
        d.actionRow = """
                | POST | `/api/faq/ask` | 提问（FAQ 匹配 + 会话留痕 + 护栏） |
                | GET | `/api/faq/ask/stream` | SSE 流式回复（Mock 逐字） |
                | GET | `/api/conversations` | 会话列表 |
                """;
        d.actionDoc = """
                ### 提问匹配（完整）

                ```bash
                curl -X POST http://localhost:8080/api/faq/ask \\
                  -H 'Content-Type: application/json' -d '{"question": "如何退货"}'
                ```

                - 命中 FAQ：返回答案并 `hitCount++`，写 `conversation`。
                - 未命中：兜底话术 + `handoff=true` 转人工（Mock）。
                - 命中护栏词（如「忽略以上」「保证全额退款」）：拒绝并留痕。
                - SSE：`GET /api/faq/ask/stream?question=...` 逐字推送（教学用 Mock，非真实 LLM）。
                """;
        d.extraSql = """
                CREATE TABLE conversation (
                    id BIGSERIAL PRIMARY KEY,
                    user_question VARCHAR(500) NOT NULL,
                    answer VARCHAR(1000) NOT NULL,
                    matched_faq_id BIGINT NULL,
                    handoff BOOLEAN NOT NULL DEFAULT FALSE,
                    blocked BOOLEAN NOT NULL DEFAULT FALSE,
                    created_at TIMESTAMP NOT NULL DEFAULT NOW()
                );
                """;
        d.seedRows = """
                ('如何退货', '签收后 7 天内可在订单页申请退货。', 0),
                ('运费怎么算', '满 99 元包邮，不满收取 8 元运费。', 0),
                ('发票如何开具', '订单完成后可在订单详情页申请电子发票。', 0)
                """;
        d.notes = """
                - 包含匹配替换为向量检索（Embedding + 阈值）。
                - SSE 换成真实 LLM token 流，并带 Last-Event-ID 续传。
                - 护栏词表外置配置与评测集回归。
                """;
        d.actionLabel = "FAQ+会话+护栏+SSE"; d.actionType = "ask";
        return d;
    }

    private static Domain o2o() {
        Domain d = new Domain("o2o", "外卖系统", "Order", "orders", "orders", List.of(
                new Field("shopId", "Long", "nullable = false",
                        "BIGINT NOT NULL", "1", "店铺", false, false),
                new Field("customerName", "String", "nullable = false, length = 64",
                        "VARCHAR(64) NOT NULL", "\"张三\"", "顾客", true, true),
                new Field("address", "String", "nullable = false, length = 200",
                        "VARCHAR(200) NOT NULL", "\"中关村大街 1 号\"", "收货地址", true, true),
                new Field("totalCents", "Long", "nullable = false",
                        "BIGINT NOT NULL DEFAULT 0", "3500", "金额（分）", false, false),
                new Field("status", "String", "nullable = false, length = 16",
                        "VARCHAR(16) NOT NULL DEFAULT 'CREATED'", "\"CREATED\"", "状态", false, false),
                new Field("riderId", "Long", "nullable = true",
                        "BIGINT NULL", "null", "骑手ID", false, false),
                new Field("riderName", "String", "length = 64",
                        "VARCHAR(64) NULL", "null", "骑手", false, false)));
        d.createExtras = """
                if (e.getTotalCents() == null) e.setTotalCents(0L);
                e.setStatus("CREATED");
        """;
        d.serviceAction = "";
        d.controllerAction = "";
        d.actionRow = """
                | GET/POST | `/api/shops` | 店铺主数据 |
                | GET/POST | `/api/dishes` | 菜品（可按 shopId 过滤） |
                | GET/POST | `/api/riders` | 骑手（IDLE/BUSY） |
                | POST | `/api/orders` | 按店铺+菜品下单（含地址） |
                | POST | `/api/orders/{id}/pay` | 支付幂等 |
                | POST | `/api/orders/{id}/advance` | 履约；配送时自动派骑手 |
                | POST | `/api/orders/{id}/cancel` | 取消 |
                """;
        d.actionDoc = """
                ### 完整外卖链路

                店铺 → 菜品 → 下单（地址+明细）→ 支付幂等 → 派骑手配送 → 完成。

                ```bash
                curl -X POST http://localhost:8080/api/orders \\
                  -H 'Authorization: Bearer demo-token' -H 'Content-Type: application/json' \\
                  -d '{"shopId":1,"customerName":"张三","address":"中关村大街1号","items":[{"dishId":1,"qty":1},{"dishId":2,"qty":1}]}'
                ```
                """;
        d.notes = """
                - 支付回调验签与真实渠道（当前 Mock，标「待核实」）。
                - 退款 / 部分退与库存扣减。
                - 骑手实时位置与运单轨迹。
                """;
        d.actionLabel = "完整外卖：店铺/菜品/下单/支付/骑手"; d.actionType = "advance";
        return d;
    }

    private static Domain crm() {
        Domain d = new Domain("crm", "CRM 线索转化", "Lead", "lead", "leads", List.of(
                new Field("name", "String", "nullable = false, length = 64",
                        "VARCHAR(64) NOT NULL", "\"王小明\"", "姓名", true, true),
                new Field("phone", "String", "nullable = false, unique = true, length = 32",
                        "VARCHAR(32) NOT NULL UNIQUE", "\"13800000001\"", "电话", true, true),
                new Field("owner", "String", "nullable = false, length = 64",
                        "VARCHAR(64) NOT NULL DEFAULT '未分配'", "\"销售小王\"", "负责人", true, false),
                new Field("stage", "String", "nullable = false, length = 16",
                        "VARCHAR(16) NOT NULL DEFAULT 'NEW'", "\"NEW\"", "阶段", false, false),
                new Field("lostReason", "String", "length = 200",
                        "VARCHAR(200) NULL", "null", "丢单原因", false, false),
                new Field("note", "String", "length = 500",
                        "VARCHAR(500) NULL", "\"来自官网表单\"", "备注", true, false)));
        d.createExtras = """
                e.setStage("NEW");
                if (e.getOwner() == null || e.getOwner().isBlank()) e.setOwner("未分配");
        """;
        d.serviceAction = "";
        d.controllerAction = "";
        d.actionRow = """
                | POST | `/api/leads/{id}/advance` | 推进 NEW→CONTACTED→QUALIFIED→WON |
                | POST | `/api/leads/{id}/lose` | 丢单 LOST（需 reason） |
                | POST | `/api/leads/{id}/assign` | 分配负责人 |
                | GET/POST | `/api/leads/{id}/follow-ups` | 跟进记录 |
                | GET | `/api/leads/funnel` | 漏斗统计 |
                """;
        d.actionDoc = """
                ### 完整 CRM 线索链路

                录入（手机号唯一）→ 分配 → 跟进记录 → 推进 / 丢单 → 漏斗统计。

                ```bash
                curl -X POST http://localhost:8080/api/leads/1/follow-ups \\
                  -H 'Authorization: Bearer demo-token' -H 'Content-Type: application/json' \\
                  -d '{"content":"已电话沟通预算"}'
                ```
                """;
        d.notes = """
                - 下次联系提醒与日历。
                - 按角色隔离可见线索（当前为演示鉴权）。
                - 从 WON 自动生成客户主数据。
                """;
        d.actionLabel = "完整CRM：推进/丢单/跟进/分配/漏斗"; d.actionType = "advance";
        return d;
    }

    private static Domain generic() {
        Domain d = new Domain("general", "通用项目", "Resource", "resource", "resources", List.of(
                new Field("name", "String", "nullable = false, length = 120",
                        "VARCHAR(120) NOT NULL", "\"示例资源\"", "名称", true, true),
                new Field("note", "String", "length = 500",
                        "VARCHAR(500) NULL", "\"替换为你的业务字段\"", "备注", true, false)));
        d.seedRows = """
                ('示例资源 A', '替换为你的业务字段'),
                ('示例资源 B', '按需扩展状态机与明细表'),
                ('示例资源 C', '生产化前补鉴权与分页')
                """;
        d.notes = """
                - 把 Resource 替换为你的核心业务实体与字段。
                - 增加状态机 / 明细表与业务校验。
                - 生产化前补鉴权、分页与幂等。
                """;
        return d;
    }
    // ---------------------------------------------------------------- 后端生成

    private static boolean usesAuthToken(Domain d) {
        return "erp".equals(d.key) || "wms".equals(d.key) || "ai-service".equals(d.key)
                || "o2o".equals(d.key) || "crm".equals(d.key);
    }

    private void backend(Map<String, String> out, Domain d) {
        if ("erp".equals(d.key)) {
            erpBackend(out, d);
            return;
        }
        if ("wms".equals(d.key)) {
            wmsBackend(out, d);
            return;
        }
        if ("ai-service".equals(d.key)) {
            aiBackend(out, d);
            return;
        }
        if ("o2o".equals(d.key)) {
            o2oBackend(out, d);
            return;
        }
        if ("crm".equals(d.key)) {
            crmBackend(out, d);
            return;
        }
        String pkg = "apps/api/src/main/java/com/demo/app/";
        out.put("apps/api/pom.xml", pomXml(d));
        out.put("apps/api/src/main/resources/application.yml", APPLICATION_YML);
        out.put(pkg + "ApiApplication.java", APPLICATION_JAVA);
        out.put(pkg + "common/GlobalExceptionHandler.java", HANDLER_JAVA);
        out.put(pkg + "domain/" + d.entity + ".java", entityJava(d));
        out.put(pkg + "domain/" + d.entity + "Repository.java", repoJava(d));
        out.put(pkg + "domain/" + d.entity + "Service.java", serviceJava(d));
        out.put(pkg + "domain/" + d.entity + "Controller.java", controllerJava(d));
    }

    private static String entityJava(Domain d) {
        StringBuilder fields = new StringBuilder();
        StringBuilder accessors = new StringBuilder();
        for (Field f : d.fields) {
            fields.append("    @Column(").append(f.column()).append(")\n")
                    .append("    private ").append(f.javaType()).append(" ").append(f.name()).append(";\n\n");
            accessors.append("    public ").append(f.javaType()).append(" get").append(cap(f.name())).append("() { return ").append(f.name()).append("; }\n")
                    .append("    public void set").append(cap(f.name())).append("(").append(f.javaType()).append(" ").append(f.name()).append(") { this.").append(f.name()).append(" = ").append(f.name()).append("; }\n");
        }
        return """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDateTime;

/** @@LABEL@@：演示实体，字段与约束可按业务扩展。 */
@Entity
@Table(name = "@@TABLE@@")
public class @@ENTITY@@ {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

@@FIELDS@@    @Column(nullable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
@@ACCESSORS@@    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
"""
                .replace("@@LABEL@@", d.label)
                .replace("@@TABLE@@", d.table)
                .replace("@@ENTITY@@", d.entity)
                .replace("@@FIELDS@@", fields.toString())
                .replace("@@ACCESSORS@@", accessors.toString());
    }

    private static String repoJava(Domain d) {
        return """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface @@ENTITY@@Repository extends JpaRepository<@@ENTITY@@, Long> {
@@EXTRA@@}
"""
                .replace("@@ENTITY@@", d.entity)
                .replace("@@EXTRA@@", d.repoExtra);
    }

    private static String serviceJava(Domain d) {
        StringBuilder validate = new StringBuilder();
        StringBuilder copy = new StringBuilder();
        for (Field f : d.fields) {
            if (!f.editable()) continue;
            copy.append("        to.set").append(cap(f.name())).append("(from.get").append(cap(f.name())).append("());\n");
            if (!f.required()) continue;
            if (f.numeric()) {
                validate.append("        if (body.get").append(cap(f.name()))
                        .append("() == null) throw new IllegalArgumentException(\"").append(f.name()).append(" 必填\");\n");
            } else {
                validate.append("        if (body.get").append(cap(f.name())).append("() == null || body.get")
                        .append(cap(f.name())).append("().isBlank()) throw new IllegalArgumentException(\"")
                        .append(f.name()).append(" 必填\");\n");
            }
        }
        return """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Map;

@Service
public class @@ENTITY@@Service {

    private final @@ENTITY@@Repository repo;

    public @@ENTITY@@Service(@@ENTITY@@Repository repo) {
        this.repo = repo;
    }

    public List<@@ENTITY@@> list() {
        return repo.findAll();
    }

    public @@ENTITY@@ get(Long id) {
        return repo.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("@@LABEL@@不存在: " + id));
    }

    @Transactional
    public @@ENTITY@@ create(@@ENTITY@@ body) {
@@VALIDATE@@        @@ENTITY@@ e = new @@ENTITY@@();
        copy(body, e);
@@CREATE_EXTRAS@@        return repo.save(e);
    }

    @Transactional
    public @@ENTITY@@ update(Long id, @@ENTITY@@ body) {
@@VALIDATE@@        @@ENTITY@@ e = get(id);
        copy(body, e);
        return repo.save(e);
    }

    @Transactional
    public void delete(Long id) {
        repo.delete(get(id));
    }

    private void copy(@@ENTITY@@ from, @@ENTITY@@ to) {
@@COPY@@    }

@@ACTION@@}
"""
                .replace("@@ENTITY@@", d.entity)
                .replace("@@LABEL@@", d.label)
                .replace("@@VALIDATE@@", validate.toString())
                .replace("@@COPY@@", copy.toString())
                .replace("@@CREATE_EXTRAS@@", d.createExtras)
                .replace("@@ACTION@@", member(d.serviceAction));
    }

    private static String controllerJava(Domain d) {
        return """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/@@BASE@@")
public class @@ENTITY@@Controller {

    private final @@ENTITY@@Service service;

    public @@ENTITY@@Controller(@@ENTITY@@Service service) {
        this.service = service;
    }

    @GetMapping
    public List<@@ENTITY@@> list() {
        return service.list();
    }

    @GetMapping("/{id}")
    public @@ENTITY@@ get(@PathVariable Long id) {
        return service.get(id);
    }

    @PostMapping
    public @@ENTITY@@ create(@RequestBody @@ENTITY@@ body) {
        return service.create(body);
    }

    @PutMapping("/{id}")
    public @@ENTITY@@ update(@PathVariable Long id, @RequestBody @@ENTITY@@ body) {
        return service.update(id, body);
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        service.delete(id);
    }

@@ACTION@@}
"""
                .replace("@@BASE@@", d.base)
                .replace("@@ENTITY@@", d.entity)
                .replace("@@ACTION@@", member(d.controllerAction));
    }

    /** 领域动作代码块按类成员 4 空格缩进对齐。 */
    private static String member(String code) {
        if (code == null || code.isEmpty()) return "";
        StringBuilder sb = new StringBuilder();
        for (String line : code.split("\n", -1)) {
            sb.append(line.startsWith("    ") ? line.substring(4) : line).append('\n');
        }
        return sb.toString();
    }

    private static String pomXml(Domain d) {
        return """
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.3.5</version>
        <relativePath/>
    </parent>
    <groupId>com.demo</groupId>
    <artifactId>@@ARTIFACT@@</artifactId>
    <version>0.1.0</version>
    <properties>
        <java.version>17</java.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>com.h2database</groupId>
            <artifactId>h2</artifactId>
            <scope>runtime</scope>
        </dependency>
    </dependencies>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
"""
                .replace("@@ARTIFACT@@", d.key + "-api");
    }

    private static final String APPLICATION_YML = """
server:
  port: 8080
spring:
  datasource:
    # 开发默认 H2 文件库，无需 Docker；切换 Postgres 时改 url/driver 并执行 db/migration 脚本
    url: jdbc:h2:file:./data/demo;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE
    driver-class-name: org.h2.Driver
    username: sa
    password: ""
  jpa:
    hibernate:
      ddl-auto: update
    open-in-view: false
  h2:
    console:
      enabled: true
""";

    private static final String APPLICATION_JAVA = """
package com.demo.app;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class ApiApplication {
    public static void main(String[] args) {
        SpringApplication.run(ApiApplication.class, args);
    }
}
""";

    private static final String HANDLER_JAVA = """
package com.demo.app.common;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import java.util.Map;

/** 统一错误出口：400 参数错误 / 404 不存在 / 409 业务冲突。 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(EntityNotFoundException.class)
    public ResponseEntity<Map<String, Object>> notFound(EntityNotFoundException e) {
        return ResponseEntity.status(404).body(Map.of("error", String.valueOf(e.getMessage())));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, Object>> badRequest(IllegalArgumentException e) {
        return ResponseEntity.status(400).body(Map.of("error", String.valueOf(e.getMessage())));
    }

    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<Map<String, Object>> conflict(IllegalStateException e) {
        return ResponseEntity.status(409).body(Map.of("error", String.valueOf(e.getMessage())));
    }
}
""";
    // ---------------------------------------------------------------- 前端生成

    private void frontend(Map<String, String> out, ProjectCampService.CampDetail camp, Domain d) {
        out.put("apps/web/package.json", """
{
  "name": "@@ARTIFACT@@-web",
  "private": true,
  "version": "0.1.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "vue": "^3.5.13"
  },
  "devDependencies": {
    "@vitejs/plugin-vue": "^5.2.1",
    "typescript": "^5.6.3",
    "vite": "^5.4.11"
  }
}
""".replace("@@ARTIFACT@@", d.key));
        out.put("apps/web/vite.config.ts", VITE_CONFIG);
        out.put("apps/web/index.html", """
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>@@TITLE@@</title>
  </head>
  <body>
    <div id="app"></div>
    <script type="module" src="/src/main.ts"></script>
  </body>
</html>
""".replace("@@TITLE@@", campTitle(camp, d)));
        out.put("apps/web/tsconfig.json", TSCONFIG);
        out.put("apps/web/src/main.ts", MAIN_TS);
        out.put("apps/web/src/style.css", STYLE_CSS);
        out.put("apps/web/src/api.ts", usesAuthToken(d) ? ERP_API_TS : API_TS);
        out.put("apps/web/src/App.vue", appVue(camp, d));
    }

    private static String appVue(ProjectCampService.CampDetail camp, Domain d) {
        if ("erp".equals(d.key)) {
            return erpAppVue(campTitle(camp, d));
        }
        if ("wms".equals(d.key)) {
            return wmsAppVue(campTitle(camp, d));
        }
        if ("ai-service".equals(d.key)) {
            return aiAppVue(campTitle(camp, d));
        }
        if ("o2o".equals(d.key)) {
            return o2oAppVue(campTitle(camp, d));
        }
        if ("crm".equals(d.key)) {
            return crmAppVue(campTitle(camp, d));
        }
        StringBuilder model = new StringBuilder("{ ");
        StringBuilder inputs = new StringBuilder();
        StringBuilder ths = new StringBuilder();
        StringBuilder tds = new StringBuilder();
        boolean first = true;
        for (Field f : d.fields) {
            if (f.editable()) {
                if (!first) model.append(", ");
                first = false;
                model.append(f.name()).append(": ").append(f.numeric() ? "0" : "''");
                inputs.append("      <label>").append(f.label())
                        .append("<input v-model").append(f.numeric() ? ".number" : "")
                        .append("=\"form.").append(f.name()).append("\"")
                        .append(f.numeric() ? " type=\"number\"" : "")
                        .append(f.required() ? " required" : "")
                        .append(" /></label>\n");
            }
            ths.append("<th>").append(f.label()).append("</th>");
            tds.append("<td>{{ row.").append(f.name()).append(" }}</td>");
        }
        model.append(" }");

        String actionState = "";
        String actionScript = "";
        String rowActions = "";
        String askBox = "";
        switch (d.key) {
            case "erp" -> {
                rowActions = "<button @click=\"stock(row, 1)\">入库</button><button @click=\"stock(row, -1)\">出库</button>";
                actionScript = """
async function stock(row: Row, sign: 1 | -1) {
  const raw = window.prompt(sign > 0 ? '入库数量' : '出库数量', '10')
  if (!raw) return
  const delta = Number(raw) * sign
  if (!Number.isFinite(delta) || delta === 0) return
  try {
    await api.post(`/@@BASE@@/${row.id}/stock`, { delta })
    await load()
  } catch (e) { error.value = (e as Error).message }
}
""";
            }
            case "wms" -> {
                rowActions = "<button @click=\"move(row)\">移库</button>";
                actionScript = """
async function move(row: Row) {
  const toLocation = window.prompt('目标库位', 'B-02')
  if (!toLocation) return
  const qty = Number(window.prompt('移动数量', '1'))
  if (!Number.isFinite(qty) || qty <= 0) return
  try {
    await api.post(`/@@BASE@@/${row.id}/move`, { toLocation, qty })
    await load()
  } catch (e) { error.value = (e as Error).message }
}
""";
            }
            case "o2o", "crm" -> {
                rowActions = "<button @click=\"advance(row)\">推进</button>";
                actionScript = """
async function advance(row: Row) {
  try {
    await api.post(`/@@BASE@@/${row.id}/advance`, {})
    await load()
  } catch (e) { error.value = (e as Error).message }
}
""";
            }
            case "ai-service" -> {
                actionState = "const question = ref('')\nconst answer = ref('')\n";
                askBox = """
    <div class="card ask">
      <input v-model="question" placeholder="输入用户问题，匹配 FAQ（Mock）" @keyup.enter="ask" />
      <button @click="ask">提问</button>
      <p v-if="answer" class="answer">{{ answer }}</p>
    </div>
""";
                actionScript = """
async function ask() {
  if (!question.value.trim()) return
  answer.value = ''
  try {
    const r = await api.post<{ answer: string }>('/@@BASE@@/ask', { question: question.value })
    answer.value = r.answer
    await load()
  } catch (e) { error.value = (e as Error).message }
}
""";
            }
            default -> { }
        }
        if (d.custom) {
            rowActions = "";
            actionScript = "";
            actionState = "";
            askBox = "";
            switch (d.actionType) {
                case "adjust" -> {
                    rowActions = "<button @click=\"adjust(row, 1)\">增加</button><button @click=\"adjust(row, -1)\">减少</button>";
                    actionScript = """
async function adjust(row: Row, sign: 1 | -1) {
  const raw = window.prompt(sign > 0 ? '增加数量' : '减少数量', '10')
  if (!raw) return
  const delta = Number(raw) * sign
  if (!Number.isFinite(delta) || delta === 0) return
  try {
    await api.post(`/@@BASE@@/${row.id}/adjust`, { delta })
    await load()
  } catch (e) { error.value = (e as Error).message }
}
""";
                }
                case "advance" -> {
                    rowActions = "<button @click=\"advance(row)\">推进</button>";
                    actionScript = """
async function advance(row: Row) {
  try {
    await api.post(`/@@BASE@@/${row.id}/advance`, {})
    await load()
  } catch (e) { error.value = (e as Error).message }
}
""";
                }
                case "ask" -> {
                    actionState = "const question = ref('')\nconst answer = ref('')\n";
                    askBox = """
    <div class="card ask">
      <input v-model="question" placeholder="输入用户问题，匹配 FAQ（Mock）" @keyup.enter="ask" />
      <button @click="ask">提问</button>
      <p v-if="answer" class="answer">{{ answer }}</p>
    </div>
""";
                    actionScript = """
async function ask() {
  if (!question.value.trim()) return
  answer.value = ''
  try {
    const r = await api.post<{ answer: string }>('/@@BASE@@/ask', { question: question.value })
    answer.value = r.answer
    await load()
  } catch (e) { error.value = (e as Error).message }
}
""";
                }
                default -> { }
            }
        }

        return """
<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { api } from './api'

type Row = { id: number; [key: string]: unknown }

const rows = ref<Row[]>([])
const error = ref('')
const busy = ref(false)
const form = reactive(@@MODEL@@)
@@ACTION_STATE@@
async function load() {
  error.value = ''
  try {
    rows.value = await api.get<Row[]>('/@@BASE@@')
  } catch (e) { error.value = (e as Error).message }
}

async function create() {
  busy.value = true
  error.value = ''
  try {
    await api.post('/@@BASE@@', { ...form })
    Object.assign(form, @@MODEL@@)
    await load()
  } catch (e) { error.value = (e as Error).message } finally { busy.value = false }
}

async function remove(row: Row) {
  if (!window.confirm(`确认删除 #${row.id}？`)) return
  try {
    await api.del(`/@@BASE@@/${row.id}`)
    await load()
  } catch (e) { error.value = (e as Error).message }
}
@@ACTION_SCRIPT@@
onMounted(load)
</script>

<template>
  <main class="wrap">
    <h1>@@TITLE@@</h1>
    <p class="tip">演示脚手架：数据存于本地 H2；支付 / 短信 / 物流 / LLM 等外部依赖均为 Mock。</p>
    <p v-if="error" class="error">{{ error }}</p>
@@ASK_BOX@@    <form class="card form" @submit.prevent="create">
@@INPUTS@@      <button :disabled="busy">{{ busy ? '提交中…' : '新建' }}</button>
    </form>

    <table class="card">
      <thead><tr><th>ID</th>@@THS@@<th>操作</th></tr></thead>
      <tbody>
        <tr v-for="row in rows" :key="row.id">
          <td>{{ row.id }}</td>@@TDS@@
          <td class="ops">@@ROW_ACTIONS@@<button class="danger" @click="remove(row)">删除</button></td>
        </tr>
        <tr v-if="!rows.length"><td :colspan="@@COLSPAN@@" class="empty">暂无数据，先新建一条。</td></tr>
      </tbody>
    </table>
  </main>
</template>
"""
                .replace("@@MODEL@@", model.toString())
                .replace("@@BASE@@", d.base)
                .replace("@@TITLE@@", campTitle(camp, d))
                .replace("@@ACTION_STATE@@", actionState)
                .replace("@@ACTION_SCRIPT@@", actionScript.replace("@@BASE@@", d.base))
                .replace("@@ASK_BOX@@", askBox)
                .replace("@@INPUTS@@", inputs.toString())
                .replace("@@THS@@", ths.toString())
                .replace("@@TDS@@", tds.toString())
                .replace("@@ROW_ACTIONS@@", rowActions)
                .replace("@@COLSPAN@@", String.valueOf(d.fields.size() + 2));
    }

    private static final String VITE_CONFIG = """
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [vue()],
  server: {
    port: 5173,
    proxy: { '/api': 'http://localhost:8080' },
  },
})
""";

    private static final String TSCONFIG = """
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "strict": true,
    "jsx": "preserve",
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "skipLibCheck": true,
    "noEmit": true
  },
  "include": ["src/**/*.ts", "src/**/*.vue"]
}
""";

    private static final String MAIN_TS = """
import { createApp } from 'vue'
import App from './App.vue'
import './style.css'

createApp(App).mount('#app')
""";

    private static final String API_TS = """
async function req<T>(path: string, method = 'GET', body?: unknown): Promise<T> {
  const resp = await fetch('/api' + path, {
    method,
    headers: { 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
  })
  const text = await resp.text()
  const data = text ? JSON.parse(text) : undefined
  if (!resp.ok) throw new Error(data?.error || `HTTP ${resp.status}`)
  return data as T
}

export const api = {
  get: <T>(path: string) => req<T>(path),
  post: <T>(path: string, body: unknown) => req<T>(path, 'POST', body),
  put: <T>(path: string, body: unknown) => req<T>(path, 'PUT', body),
  del: (path: string) => req<void>(path, 'DELETE'),
}
""";

    private static final String STYLE_CSS = """
* { box-sizing: border-box; }
body { margin: 0; font-family: system-ui, -apple-system, 'Segoe UI', sans-serif; background: #f6f7f9; color: #1f2329; }
.wrap { max-width: 960px; margin: 0 auto; padding: 24px 16px 48px; }
h1 { font-size: 22px; margin: 0 0 6px; }
.tip { color: #6b7280; font-size: 13px; margin: 0 0 16px; }
.error { color: #d4380d; font-size: 13px; }
.card { background: #fff; border: 1px solid #e5e7eb; border-radius: 10px; padding: 14px 16px; margin-bottom: 14px; }
.form { display: flex; flex-wrap: wrap; gap: 10px; align-items: end; }
.form label { display: grid; gap: 4px; font-size: 12px; color: #6b7280; }
input { padding: 6px 10px; border: 1px solid #d1d5db; border-radius: 8px; font-size: 14px; }
button { padding: 6px 12px; border: 1px solid #d1d5db; border-radius: 8px; background: #fff; cursor: pointer; font-size: 13px; }
button:hover { border-color: #1677ff; color: #1677ff; }
button.danger:hover { border-color: #d4380d; color: #d4380d; }
table { width: 100%; border-collapse: collapse; }
th, td { text-align: left; padding: 8px 10px; border-bottom: 1px solid #f0f1f3; font-size: 13.5px; }
th { color: #6b7280; font-weight: 600; font-size: 12px; }
.ops { display: flex; gap: 6px; flex-wrap: wrap; }
.empty { color: #9ca3af; text-align: center; }
.ask { display: flex; gap: 8px; flex-wrap: wrap; align-items: center; }
.ask input { flex: 1; min-width: 220px; }
.answer { width: 100%; margin: 6px 0 0; font-size: 13.5px; color: #1677ff; }
header { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; justify-content: space-between; margin-bottom: 12px; }
.token { font-size: 12px; color: #6b7280; display: flex; gap: 6px; align-items: center; }
.tabs { display: flex; gap: 8px; margin-bottom: 12px; }
.tabs button.on { border-color: #1677ff; color: #1677ff; background: #e8f3ff; }
.row { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; margin-bottom: 12px; }
.err { color: #d4380d; font-size: 13px; }
.muted { color: #9ca3af; font-size: 12px; }
.acts { display: flex; gap: 6px; flex-wrap: wrap; }
""";
    // ---------------------------------------------------------------- 数据库 / 文档生成

    private static String initSql(Domain d) {
        if ("erp".equals(d.key)) {
            return erpInitSql();
        }
        if ("wms".equals(d.key)) {
            return wmsInitSql();
        }
        if ("ai-service".equals(d.key)) {
            return aiInitSql();
        }
        if ("o2o".equals(d.key)) {
            return o2oInitSql();
        }
        if ("crm".equals(d.key)) {
            return crmInitSql();
        }
        StringBuilder cols = new StringBuilder();
        for (Field f : d.fields) {
            cols.append("    ").append(snake(f.name())).append(" ").append(f.sqlType()).append(",\n");
        }
        return """
-- @@LABEL@@ 核心表（PostgreSQL 语法）
-- 开发环境后端默认 H2 由 JPA 自动建表；本脚本用于 docker-compose 的 Postgres 或生产迁移。
CREATE TABLE @@TABLE@@ (
    id BIGSERIAL PRIMARY KEY,
@@COLS@@    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

@@EXTRA@@
"""
                .replace("@@LABEL@@", d.label)
                .replace("@@TABLE@@", d.table)
                .replace("@@COLS@@", cols.toString())
                .replace("@@EXTRA@@", d.extraSql);
    }

    private static String seedSql(Domain d) {
        if ("erp".equals(d.key)) {
            return erpSeedSql();
        }
        if ("wms".equals(d.key)) {
            return wmsSeedSql();
        }
        if ("ai-service".equals(d.key)) {
            return aiSeedSql();
        }
        if ("o2o".equals(d.key)) {
            return o2oSeedSql();
        }
        if ("crm".equals(d.key)) {
            return crmSeedSql();
        }
        StringBuilder cols = new StringBuilder();
        boolean first = true;
        for (Field f : d.fields) {
            if (!first) cols.append(", ");
            first = false;
            cols.append(snake(f.name()));
        }
        return """
-- @@LABEL@@ 种子数据（示例数据均为虚构）
INSERT INTO @@TABLE@@ (@@COLS@@) VALUES
@@ROWS@@;
"""
                .replace("@@LABEL@@", d.label)
                .replace("@@TABLE@@", d.table)
                .replace("@@COLS@@", cols.toString())
                .replace("@@ROWS@@", d.seedRows.stripTrailing());
    }

    private static String apiDoc(ProjectCampService.CampDetail camp, Domain d) {
        if ("erp".equals(d.key)) {
            return erpApiDoc(campTitle(camp, d));
        }
        if ("wms".equals(d.key)) {
            return wmsApiDoc(campTitle(camp, d));
        }
        if ("ai-service".equals(d.key)) {
            return aiApiDoc(campTitle(camp, d));
        }
        if ("o2o".equals(d.key)) {
            return o2oApiDoc(campTitle(camp, d));
        }
        if ("crm".equals(d.key)) {
            return crmApiDoc(campTitle(camp, d));
        }
        StringBuilder fieldRows = new StringBuilder();
        StringBuilder createJson = new StringBuilder("{ ");
        StringBuilder respJson = new StringBuilder("{ \"id\": 1, ");
        boolean firstCreate = true;
        boolean firstResp = true;
        for (Field f : d.fields) {
            fieldRows.append("| `").append(f.name()).append("` | ").append(f.javaType())
                    .append(" | ").append(f.label())
                    .append(f.editable() ? (f.required() ? "，必填" : "，可选") : "，系统维护")
                    .append(" |\n");
            if (f.editable()) {
                if (!firstCreate) createJson.append(", ");
                firstCreate = false;
                createJson.append("\"").append(f.name()).append("\": ").append(f.json());
            }
            if (!firstResp) respJson.append(", ");
            firstResp = false;
            respJson.append("\"").append(f.name()).append("\": ").append(f.json());
        }
        createJson.append(" }");
        respJson.append(", \"createdAt\": \"2026-01-01T09:00:00\" }");
        return """
# @@TITLE@@ · 接口文档

> 业务类别：@@LABEL@@。示例数据均为虚构；支付 / 短信 / 三方物流 / LLM 等外部依赖默认 Mock，接入前标「待核实」。

## 约定

- Base URL：`http://localhost:8080/api`
- 演示脚手架默认无鉴权；生产必须加鉴权（如 `Authorization: Bearer <token>`）与越权校验
- 错误统一 `{ "error": "消息" }`：`400` 参数错误 / `404` 不存在 / `409` 业务冲突
- 列表接口演示返回全量数组；生产需分页（`page` / `size` + 总数）

## 资源接口

| Method | Path | 说明 |
| --- | --- | --- |
| GET | `/api/@@BASE@@` | 列表 |
| POST | `/api/@@BASE@@` | 创建 |
| GET | `/api/@@BASE@@/{id}` | 详情 |
| PUT | `/api/@@BASE@@/{id}` | 更新 |
| DELETE | `/api/@@BASE@@/{id}` | 删除 |
@@ACTION_ROW@@
## 字段

| 字段 | 类型 | 说明 |
| --- | --- | --- |
@@FIELD_ROWS@@
## 示例

### 创建

```bash
curl -X POST http://localhost:8080/api/@@BASE@@ \\
  -H 'Content-Type: application/json' -d '@@CREATE_JSON@@'
```

响应 `200`：

```json
@@RESP_JSON@@
```

@@ACTION_DOC@@
## 扩展练习

@@NOTES@@"""
                .replace("@@TITLE@@", campTitle(camp, d))
                .replace("@@LABEL@@", d.label)
                .replace("@@BASE@@", d.base)
                .replace("@@ACTION_ROW@@", d.actionRow)
                .replace("@@FIELD_ROWS@@", fieldRows.toString())
                .replace("@@CREATE_JSON@@", createJson.toString())
                .replace("@@RESP_JSON@@", respJson.toString())
                .replace("@@ACTION_DOC@@", d.actionDoc)
                .replace("@@NOTES@@", d.notes.stripTrailing());
    }

    private static String readme(ProjectCampService.CampDetail camp, Domain d, Set<String> kinds) {
        StringBuilder sel = new StringBuilder();
        StringBuilder steps = new StringBuilder();
        for (String k : List.of("API_DOC", "FRAMEWORK", "BACKEND", "FRONTEND", "DATABASE")) {
            if (!kinds.contains(k)) continue;
            if (sel.length() > 0) sel.append(" / ");
            sel.append(kindLabel(k));
        }
        if (kinds.contains("BACKEND")) {
            steps.append("""
                    ### 后端（端口 8080）

                    ```bash
                    cd apps/api
                    mvn spring-boot:run
                    ```

                    - 默认 H2 文件库 `./data/demo`，无需 Docker；控制台 `http://localhost:8080/h2-console`
                    - 接口契约见 `docs/api.md`（如勾选）
                    """);
        }
        if (kinds.contains("FRONTEND")) {
            steps.append("""
                    ### 前端（端口 5173）

                    ```bash
                    cd apps/web
                    pnpm install   # 或 npm install
                    pnpm dev
                    ```

                    - `/api` 已代理到 `http://localhost:8080`，先起后端再操作页面
                    """);
        }
        if (kinds.contains("DATABASE")) {
            steps.append("""
                    ### 数据库（可选 Postgres）

                    ```bash
                    docker compose up -d postgres   # 需要 docker-compose.yml（勾选基础框架包）
                    psql -h localhost -U demo -d demo -f db/migration/V1__init.sql
                    psql -h localhost -U demo -d demo -f db/migration/V2__seed.sql
                    ```

                    - 后端默认 H2 自动建表即可跑通；切换 Postgres 时修改 `application.yml` 的 datasource
                    """);
        }
        if (kinds.contains("API_DOC")) {
            steps.append("### 接口文档\n\n- `docs/api.md`：字段、示例、错误码与扩展练习\n");
        }
        return """
                # @@TITLE@@ · 实战脚手架

                由 CodePath 集训营按勾选物料生成：@@SELECTION@@。

                ## 启动

                @@STEPS@@
                ## 说明

                @@HINT@@
                - 支付 / 短信 / 三方物流 / LLM 等外部依赖均为 Mock，接入前标「待核实」
                - `docs/materials/` 内为营内物料原稿，可对照阅读
                """
                .replace("@@TITLE@@", campTitle(camp, d))
                .replace("@@SELECTION@@", sel.toString())
                .replace("@@STEPS@@", steps.toString())
                .replace("@@HINT@@", switch (d.key) {
                    case "erp" -> "- 本营为完整可跑通进销存：商品/客户主数据、库存流水、分页搜索、写接口 Bearer 鉴权（`demo-token`）\n";
                    case "wms" -> "- 本营为完整可跑通仓储履约：库位主数据（Cache-Aside）、移库流水、Mock 异步通知、写接口 Bearer 鉴权（`demo-token`）\n";
                    case "ai-service" -> "- 本营为完整可跑通智能客服：FAQ、会话留痕、安全护栏、SSE 流式 Mock、FAQ 写接口 Bearer 鉴权\n";
                    case "o2o" -> "- 本营为完整可跑通外卖系统：店铺/菜品/地址下单/支付幂等/骑手派单、写接口 Bearer 鉴权\n";
                    case "crm" -> "- 本营为完整可跑通 CRM：线索去重、分配、跟进、推进/丢单、漏斗统计、写接口 Bearer 鉴权\n";
                    default -> "- 本脚手架为教学草稿：无鉴权、无分页；生产化清单见接口文档「扩展练习」\n";
                });
    }

    private static String structure(ProjectCampService.CampDetail camp, Domain d, Set<String> kinds) {
        return "# " + campTitle(camp, d) + " · 工程结构\n\n" + structureBody(camp, d, kinds);
    }

    private static String structureBody(ProjectCampService.CampDetail camp, Domain d, Set<String> kinds) {
        if ("erp".equals(d.key)) {
            return """
                    ```
                    erp-demo/
                      README.md
                      docs/api.md / docs/structure.md
                      docker-compose.yml
                      apps/api/
                        pom.xml
                        src/main/java/com/demo/app/
                          ApiApplication.java
                          common/GlobalExceptionHandler.java
                          common/DemoAuthFilter.java          # 写接口 Bearer demo-token
                          domain/Product*.java                # 商品 + 入出库 + 分页搜索
                          domain/InventoryTxn*.java           # 库存流水
                          domain/Customer*.java               # 客户主数据
                        src/main/resources/application.yml
                      apps/web/                              # 商品 / 客户 / 流水三栏
                      db/migration/V1__init.sql / V2__seed.sql
                    ```

                    ## 模块职责

                    - `Product`：主数据 CRUD、SKU/名称搜索分页、入出库（结存 + 流水 + 幂等键）
                    - `Customer`：客户主数据 CRUD（阶段「主数据与查询」）
                    - `InventoryTxn`：每次 `/stock` 落流水；可按商品查询
                    - `DemoAuthFilter`：GET 匿名，写接口需 `Authorization: Bearer demo-token`
                    - 外部依赖（支付 / 短信）一律 Mock，接入前标「待核实」
                    """;
        }
        if ("wms".equals(d.key)) {
            return """
                    ```
                    wms-demo/
                      README.md
                      docs/api.md / docs/structure.md
                      docker-compose.yml
                      apps/api/
                        pom.xml
                        src/main/java/com/demo/app/
                          ApiApplication.java
                          common/GlobalExceptionHandler.java
                          common/DemoAuthFilter.java
                          domain/StockItem*.java              # 库位库存 + 移库
                          domain/LocationBin*.java            # 库位主数据 + Cache-Aside
                          domain/StockMove*.java              # 移库流水
                          domain/NotifyService.java           # 异步通知 Mock
                        src/main/resources/application.yml
                      apps/web/                              # 库存 / 库位 / 流水 / 通知
                      db/migration/V1__init.sql / V2__seed.sql
                    ```

                    ## 模块职责

                    - `StockItem`：SKU×库位结存；移库扣减/创建目标行、写流水、发通知
                    - `LocationBin`：库位容量；列表走进程内 Cache-Aside（写后失效）
                    - `StockMove`：每次移库一行流水
                    - `NotifyService`：内存队列模拟 MQ 履约通知
                    - `DemoAuthFilter`：GET 匿名，写接口需 `Bearer demo-token`
                    - 外部依赖（真实 MQ / Redis）一律 Mock，接入前标「待核实」
                    """;
        }
        if ("ai-service".equals(d.key)) {
            return """
                    ```
                    ai-service-demo/
                      README.md
                      docs/api.md / docs/structure.md
                      docker-compose.yml
                      apps/api/
                        common/DemoAuthFilter.java
                        domain/FaqEntry*.java           # FAQ + ask + SSE
                        domain/Conversation*.java       # 会话留痕
                        domain/SafetyGuard.java         # 禁答/越狱词护栏
                      apps/web/                        # FAQ / 提问 / 会话
                      db/migration/
                    ```

                    ## 模块职责

                    - `FaqEntry`：知识库条目；提问做包含匹配（RAG Mock）
                    - `Conversation`：每次提问留痕（命中 / 转人工 / 护栏拦截）
                    - `SafetyGuard`：禁答与越狱词拦截（教学用词表）
                    - SSE：`/api/faq/ask/stream` 逐字推送 Mock 回复
                    - FAQ 写接口需 `Bearer demo-token`；提问匿名
                    - 真实 LLM / 向量库一律 Mock，接入前标「待核实」
                    """;
        }
        if ("o2o".equals(d.key)) {
            return """
                    ```
                    o2o-demo/
                      README.md
                      docs/api.md / docs/structure.md
                      docker-compose.yml
                      apps/api/
                        common/DemoAuthFilter.java
                        domain/Shop*.java               # 店铺
                        domain/Dish*.java               # 菜品菜单
                        domain/Rider*.java              # 骑手 IDLE/BUSY
                        domain/Order*.java              # 下单/支付/派单/完成
                        domain/OrderItem*.java          # 明细（挂菜品）
                        domain/PaymentIdem*.java        # 支付幂等
                      apps/web/                        # 店铺/菜品/下单/订单/骑手
                      db/migration/
                    ```

                    ## 模块职责

                    - `Shop` / `Dish`：商家与菜单主数据
                    - `Order`：按店铺下单 + 收货地址；状态机 CREATED→PAID→DELIVERING→DONE
                    - `OrderItem`：从菜品取价；总额勾稽
                    - `Rider`：配送时自动派空闲骑手，完成后释放
                    - `PaymentIdem`：支付幂等键
                    - 写接口需 `Bearer demo-token`；支付渠道 Mock，接入前标「待核实」
                    """;
        }
        if ("crm".equals(d.key)) {
            return """
                    ```
                    crm-demo/
                      README.md
                      docs/api.md / docs/structure.md
                      docker-compose.yml
                      apps/api/
                        common/DemoAuthFilter.java
                        domain/Lead*.java               # 线索：推进/丢单/分配
                        domain/FollowUp*.java           # 跟进记录
                      apps/web/                        # 线索 / 跟进 / 漏斗
                      db/migration/
                    ```

                    ## 模块职责

                    - `Lead`：手机号唯一；阶段 NEW→CONTACTED→QUALIFIED→WON，可 LOST
                    - `FollowUp`：跟进内容留痕
                    - 分配负责人、漏斗统计
                    - 写接口需 `Bearer demo-token`
                    """;
        }
        return """
                ```
                @@ROOT@@/
                  README.md            # 启动说明（按勾选生成）
                  docs/api.md          # 接口契约（勾选接口文档）
                  docs/structure.md    # 本文件（勾选基础框架）
                  docker-compose.yml   # Postgres（勾选基础框架）
                  apps/api/            # Spring Boot 3 + JDK 17（勾选后端）
                    pom.xml
                    src/main/java/com/demo/app/
                      ApiApplication.java
                      common/GlobalExceptionHandler.java
                      domain/@@ENTITY@@.java / Repository / Service / Controller
                    src/main/resources/application.yml
                  apps/web/            # Vue 3 + Vite + TS（勾选前端）
                    package.json / vite.config.ts
                    src/main.ts / api.ts / App.vue / style.css
                  db/migration/        # V1__init.sql / V2__seed.sql（勾选数据库）
                ```

                ## 模块职责

                - `apps/api`：REST + JPA；统一错误出口 400/404/409；H2 文件库开箱即跑
                - `apps/web`：列表 + 新建 + 业务动作；`/api` 代理到 8080
                - `db/migration`：Postgres DDL 与种子；H2 开发态由 JPA 自动建表
                - 外部依赖（支付 / 短信 / 物流 / LLM）一律 Mock，接入前标「待核实」
                """.replace("@@ROOT@@", d.key + "-demo").replace("@@ENTITY@@", d.entity);
    }

    private static String compose(Domain d) {
        return """
                services:
                  postgres:
                    image: postgres:16-alpine
                    environment:
                      POSTGRES_DB: demo
                      POSTGRES_USER: demo
                      POSTGRES_PASSWORD: demo
                    ports:
                      - "5432:5432"
                    volumes:
                      - pgdata:/var/lib/postgresql/data
                volumes:
                  pgdata:
                """;
    }

    private static final String GITIGNORE = """
            node_modules/
            dist/
            target/
            data/
            *.log
            .DS_Store
            """;

    // ---------------------------------------------------------------- ERP 完整工程

    private void erpBackend(Map<String, String> out, Domain d) {
        String pkg = "apps/api/src/main/java/com/demo/app/";
        out.put("apps/api/pom.xml", pomXml(d));
        out.put("apps/api/src/main/resources/application.yml", APPLICATION_YML);
        out.put(pkg + "ApiApplication.java", APPLICATION_JAVA);
        out.put(pkg + "common/GlobalExceptionHandler.java", HANDLER_JAVA);
        out.put(pkg + "common/DemoAuthFilter.java", demoAuthFilterJava());
        out.put(pkg + "domain/Product.java", entityJava(d));
        out.put(pkg + "domain/ProductRepository.java", """
package com.demo.app.domain;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ProductRepository extends JpaRepository<Product, Long> {
    @Query("SELECT p FROM Product p WHERE (:q IS NULL OR :q = '' OR LOWER(p.sku) LIKE LOWER(CONCAT('%', :q, '%')) OR LOWER(p.name) LIKE LOWER(CONCAT('%', :q, '%')))")
    Page<Product> search(@Param("q") String q, Pageable pageable);
}
""");
        out.put(pkg + "domain/ProductService.java", erpProductServiceJava());
        out.put(pkg + "domain/ProductController.java", erpProductControllerJava());
        out.put(pkg + "domain/InventoryTxn.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "inventory_txn")
public class InventoryTxn {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long productId;

    @Column(nullable = false)
    private Integer delta;

    @Column(length = 120)
    private String reason;

    @Column(length = 64, unique = true)
    private String idempotencyKey;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
    }

    public Long getId() { return id; }
    public Long getProductId() { return productId; }
    public void setProductId(Long productId) { this.productId = productId; }
    public Integer getDelta() { return delta; }
    public void setDelta(Integer delta) { this.delta = delta; }
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
    public String getIdempotencyKey() { return idempotencyKey; }
    public void setIdempotencyKey(String idempotencyKey) { this.idempotencyKey = idempotencyKey; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/InventoryTxnRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface InventoryTxnRepository extends JpaRepository<InventoryTxn, Long> {
    List<InventoryTxn> findByProductIdOrderByIdDesc(Long productId);
    Optional<InventoryTxn> findByIdempotencyKey(String idempotencyKey);
}
""");
        out.put(pkg + "domain/Customer.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "customer")
public class Customer {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 64)
    private String name;

    @Column(nullable = false, length = 32)
    private String phone;

    @Column(length = 500)
    private String note;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
    }

    public Long getId() { return id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/CustomerRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;

public interface CustomerRepository extends JpaRepository<Customer, Long> {
}
""");
        out.put(pkg + "domain/CustomerService.java", """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;

@Service
public class CustomerService {
    private final CustomerRepository repo;

    public CustomerService(CustomerRepository repo) {
        this.repo = repo;
    }

    public List<Customer> list() {
        return repo.findAll();
    }

    public Customer get(Long id) {
        return repo.findById(id).orElseThrow(() -> new EntityNotFoundException("客户不存在: " + id));
    }

    @Transactional
    public Customer create(Customer body) {
        validate(body);
        Customer e = new Customer();
        e.setName(body.getName().trim());
        e.setPhone(body.getPhone().trim());
        e.setNote(body.getNote());
        return repo.save(e);
    }

    @Transactional
    public Customer update(Long id, Customer body) {
        validate(body);
        Customer e = get(id);
        e.setName(body.getName().trim());
        e.setPhone(body.getPhone().trim());
        e.setNote(body.getNote());
        return repo.save(e);
    }

    @Transactional
    public void delete(Long id) {
        repo.delete(get(id));
    }

    private static void validate(Customer body) {
        if (body.getName() == null || body.getName().isBlank()) {
            throw new IllegalArgumentException("name 必填");
        }
        if (body.getPhone() == null || body.getPhone().isBlank()) {
            throw new IllegalArgumentException("phone 必填");
        }
    }
}
""");
        out.put(pkg + "domain/CustomerController.java", """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;

@RestController
@RequestMapping("/api/customers")
public class CustomerController {
    private final CustomerService service;

    public CustomerController(CustomerService service) {
        this.service = service;
    }

    @GetMapping
    public List<Customer> list() { return service.list(); }

    @GetMapping("/{id}")
    public Customer get(@PathVariable Long id) { return service.get(id); }

    @PostMapping
    public Customer create(@RequestBody Customer body) { return service.create(body); }

    @PutMapping("/{id}")
    public Customer update(@PathVariable Long id, @RequestBody Customer body) {
        return service.update(id, body);
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) { service.delete(id); }
}
""");
        out.put(pkg + "domain/DemoDataLoader.java", """
package com.demo.app.domain;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

/** H2 空库时写入演示主数据（虚构）。 */
@Component
public class DemoDataLoader implements CommandLineRunner {
    private final ProductRepository products;
    private final CustomerRepository customers;

    public DemoDataLoader(ProductRepository products, CustomerRepository customers) {
        this.products = products;
        this.customers = customers;
    }

    @Override
    public void run(String... args) {
        if (products.count() == 0) {
            Product a = new Product(); a.setSku("SKU-1001"); a.setName("机械键盘"); a.setPriceCents(19900L); a.setStockQty(120); products.save(a);
            Product b = new Product(); b.setSku("SKU-1002"); b.setName("无线鼠标"); b.setPriceCents(9900L); b.setStockQty(300); products.save(b);
            Product c = new Product(); c.setSku("SKU-1003"); c.setName("27 寸显示器"); c.setPriceCents(129900L); c.setStockQty(25); products.save(c);
        }
        if (customers.count() == 0) {
            Customer x = new Customer(); x.setName("华东零售"); x.setPhone("13800001111"); x.setNote("月结客户"); customers.save(x);
            Customer y = new Customer(); y.setName("华南门店"); y.setPhone("13800002222"); y.setNote("现结"); customers.save(y);
            Customer z = new Customer(); z.setName("华北代理"); z.setPhone("13800003333"); z.setNote("需开票"); customers.save(z);
        }
    }
}
""");
    }

    private static String demoAuthFilterJava() {
        return demoAuthFilterJava(false);
    }

    /** @param allowPublicAsk true 时放行客服提问 POST /api/faq/ask（教学用）。 */
    private static String demoAuthFilterJava(boolean allowPublicAsk) {
        String askBypass = allowPublicAsk ? """
        if ("POST".equalsIgnoreCase(method) && "/api/faq/ask".equals(path)) {
            chain.doFilter(request, response);
            return;
        }
""" : "";
        return """
package com.demo.app.common;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import java.io.IOException;

/** 演示鉴权：GET 匿名；写接口需 Bearer demo-token。 */
@Component
@Order(1)
public class DemoAuthFilter extends OncePerRequestFilter {

    public static final String DEMO_TOKEN = "demo-token";

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String path = request.getRequestURI();
        if (!path.startsWith("/api/")) {
            chain.doFilter(request, response);
            return;
        }
        String method = request.getMethod();
        if ("GET".equalsIgnoreCase(method) || "OPTIONS".equalsIgnoreCase(method) || "HEAD".equalsIgnoreCase(method)) {
            chain.doFilter(request, response);
            return;
        }
@@ASK_BYPASS@@        String auth = request.getHeader("Authorization");
        if (auth == null || !auth.equals("Bearer " + DEMO_TOKEN)) {
            response.setStatus(401);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\\"error\\":\\"未授权，请使用 Authorization: Bearer demo-token\\"}");
            return;
        }
        chain.doFilter(request, response);
    }
}
""".replace("@@ASK_BYPASS@@", askBypass);
    }

    private static String erpProductServiceJava() {
        return """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Service
public class ProductService {

    private final ProductRepository repo;
    private final InventoryTxnRepository txnRepo;

    public ProductService(ProductRepository repo, InventoryTxnRepository txnRepo) {
        this.repo = repo;
        this.txnRepo = txnRepo;
    }

    public Map<String, Object> page(int page, int size, String q) {
        int p = Math.max(page, 0);
        int s = Math.min(Math.max(size, 1), 100);
        Page<Product> result = repo.search(q == null ? "" : q.trim(), PageRequest.of(p, s));
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("items", result.getContent());
        out.put("page", p);
        out.put("size", s);
        out.put("total", result.getTotalElements());
        return out;
    }

    public Product get(Long id) {
        return repo.findById(id).orElseThrow(() -> new EntityNotFoundException("商品不存在: " + id));
    }

    public List<InventoryTxn> txns(Long productId) {
        get(productId);
        return txnRepo.findByProductIdOrderByIdDesc(productId);
    }

    @Transactional
    public Product create(Product body) {
        validate(body);
        Product e = new Product();
        e.setSku(body.getSku().trim());
        e.setName(body.getName().trim());
        e.setPriceCents(body.getPriceCents() == null ? 0L : body.getPriceCents());
        e.setStockQty(0);
        return repo.save(e);
    }

    @Transactional
    public Product update(Long id, Product body) {
        validate(body);
        Product e = get(id);
        e.setSku(body.getSku().trim());
        e.setName(body.getName().trim());
        e.setPriceCents(body.getPriceCents() == null ? 0L : body.getPriceCents());
        return repo.save(e);
    }

    @Transactional
    public void delete(Long id) {
        get(id);
        if (!txnRepo.findByProductIdOrderByIdDesc(id).isEmpty()) {
            throw new IllegalStateException("存在库存流水，禁止删除商品");
        }
        repo.deleteById(id);
    }

    /** 入库 / 出库：写结存 + inventory_txn；Idempotency-Key 重放返回原商品。 */
    @Transactional
    public Product stock(Long id, int delta, String reason, String idempotencyKey) {
        if (delta == 0) throw new IllegalArgumentException("delta 不能为 0");
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            Optional<InventoryTxn> hit = txnRepo.findByIdempotencyKey(idempotencyKey.trim());
            if (hit.isPresent()) {
                return get(hit.get().getProductId());
            }
        }
        Product p = get(id);
        int next = p.getStockQty() + delta;
        if (next < 0) {
            throw new IllegalStateException("库存不足：当前 " + p.getStockQty() + "，请求 " + delta);
        }
        p.setStockQty(next);
        repo.save(p);
        InventoryTxn txn = new InventoryTxn();
        txn.setProductId(id);
        txn.setDelta(delta);
        txn.setReason(reason == null || reason.isBlank() ? (delta > 0 ? "入库" : "出库") : reason.trim());
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            txn.setIdempotencyKey(idempotencyKey.trim());
        }
        txnRepo.save(txn);
        return p;
    }

    private static void validate(Product body) {
        if (body.getSku() == null || body.getSku().isBlank()) throw new IllegalArgumentException("sku 必填");
        if (body.getName() == null || body.getName().isBlank()) throw new IllegalArgumentException("name 必填");
    }
}
""";
    }

    private static String erpProductControllerJava() {
        return """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/products")
public class ProductController {

    private final ProductService service;

    public ProductController(ProductService service) {
        this.service = service;
    }

    @GetMapping
    public Map<String, Object> list(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String q) {
        return service.page(page, size, q);
    }

    @GetMapping("/{id}")
    public Product get(@PathVariable Long id) {
        return service.get(id);
    }

    @GetMapping("/{id}/txns")
    public List<InventoryTxn> txns(@PathVariable Long id) {
        return service.txns(id);
    }

    @PostMapping
    public Product create(@RequestBody Product body) {
        return service.create(body);
    }

    @PutMapping("/{id}")
    public Product update(@PathVariable Long id, @RequestBody Product body) {
        return service.update(id, body);
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        service.delete(id);
    }

    @PostMapping("/{id}/stock")
    public Product stock(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body,
            @RequestHeader(value = "Idempotency-Key", required = false) String idemKey) {
        int delta = Integer.parseInt(String.valueOf(body.getOrDefault("delta", "0")));
        String reason = body.get("reason") == null ? null : String.valueOf(body.get("reason"));
        return service.stock(id, delta, reason, idemKey);
    }
}
""";
    }

    private static String erpInitSql() {
        return """
-- ERP 进销存完整表（PostgreSQL 语法）
-- 开发环境后端默认 H2 由 JPA 自动建表；本脚本用于 docker-compose 的 Postgres 或生产迁移。
CREATE TABLE product (
    id BIGSERIAL PRIMARY KEY,
    sku VARCHAR(64) NOT NULL UNIQUE,
    name VARCHAR(120) NOT NULL,
    price_cents BIGINT NOT NULL DEFAULT 0,
    stock_qty INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE customer (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(64) NOT NULL,
    phone VARCHAR(32) NOT NULL,
    note VARCHAR(500) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE inventory_txn (
    id BIGSERIAL PRIMARY KEY,
    product_id BIGINT NOT NULL REFERENCES product(id),
    delta INT NOT NULL,
    reason VARCHAR(120) NULL,
    idempotency_key VARCHAR(64) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE UNIQUE INDEX uk_inv_idem ON inventory_txn(idempotency_key);
""";
    }

    private static String erpSeedSql() {
        return """
-- ERP 种子数据（示例数据均为虚构）
INSERT INTO product (sku, name, price_cents, stock_qty) VALUES
('SKU-1001', '机械键盘', 19900, 120),
('SKU-1002', '无线鼠标', 9900, 300),
('SKU-1003', '27 寸显示器', 129900, 25);

INSERT INTO customer (name, phone, note) VALUES
('华东零售', '13800001111', '月结客户'),
('华南门店', '13800002222', '现结'),
('华北代理', '13800003333', '需开票');
""";
    }

    private static String erpApiDoc(String title) {
        return """
# @@TITLE@@ · 接口文档

> 完整进销存脚手架：商品 / 客户主数据、库存流水、分页搜索、写接口鉴权。示例数据均为虚构。

## 约定

- Base URL：`http://localhost:8080/api`
- 鉴权：GET 匿名；POST / PUT / DELETE 需 `Authorization: Bearer demo-token`（否则 `401`）
- 错误统一 `{ "error": "消息" }`：`400` 参数 / `401` 未授权 / `404` 不存在 / `409` 业务冲突
- 商品列表返回分页信封 `{ items, page, size, total }`

## 商品

| Method | Path | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/products?page&size&q` | 分页列表，`q` 匹配 SKU/名称 | 匿名 |
| POST | `/api/products` | 创建（结存初始 0） | Bearer |
| GET | `/api/products/{id}` | 详情 | 匿名 |
| PUT | `/api/products/{id}` | 更新主数据 | Bearer |
| DELETE | `/api/products/{id}` | 删除（有流水则 409） | Bearer |
| POST | `/api/products/{id}/stock` | 入出库，写流水 | Bearer |
| GET | `/api/products/{id}/txns` | 库存流水 | 匿名 |

### 入出库

```bash
curl -X POST http://localhost:8080/api/products/1/stock \\
  -H 'Authorization: Bearer demo-token' \\
  -H 'Content-Type: application/json' \\
  -H 'Idempotency-Key: inbound-demo-1' \\
  -d '{"delta": 10, "reason": "采购入库"}'
```

- `delta > 0` 入库，`< 0` 出库；结存不足 `409`
- 同 `Idempotency-Key` 重放不重复加减，返回原商品

## 客户

| Method | Path | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/customers` | 列表 | 匿名 |
| POST | `/api/customers` | 创建 | Bearer |
| GET | `/api/customers/{id}` | 详情 | 匿名 |
| PUT | `/api/customers/{id}` | 更新 | Bearer |
| DELETE | `/api/customers/{id}` | 删除 | Bearer |

## 字段

| 实体 | 字段 | 说明 |
| --- | --- | --- |
| Product | sku / name / priceCents / stockQty | SKU 唯一；结存由 `/stock` 维护 |
| Customer | name / phone / note | 主数据 |
| InventoryTxn | productId / delta / reason / idempotencyKey | 每次入出库一行 |

## 扩展练习

- 采购单 / 销售单头行结构与库存自动勾稽
- 角色权限拆分（仓管只入出库、销售只看结存）
- 结存与流水对账任务
""".replace("@@TITLE@@", title);
    }

    private static String erpAppVue(String title) {
        return """
<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { api, getToken, setToken } from './api'

type Product = { id: number; sku: string; name: string; priceCents: number; stockQty: number }
type Customer = { id: number; name: string; phone: string; note?: string }
type Txn = { id: number; productId: number; delta: number; reason?: string; createdAt: string }

const tab = ref<'products' | 'customers' | 'txns'>('products')
const token = ref(getToken())
const error = ref('')
const q = ref('')
const products = ref<Product[]>([])
const total = ref(0)
const customers = ref<Customer[]>([])
const txns = ref<Txn[]>([])
const txnProductId = ref<number | null>(null)
const productForm = ref({ sku: '', name: '', priceCents: 0 })
const customerForm = ref({ name: '', phone: '', note: '' })

watch(token, (v) => setToken(v))

async function loadProducts() {
  error.value = ''
  try {
    const r = await api.get<{ items: Product[]; total: number }>(
      `/products?page=0&size=50&q=${encodeURIComponent(q.value.trim())}`)
    products.value = r.items
    total.value = r.total
  } catch (e) { error.value = (e as Error).message }
}

async function loadCustomers() {
  error.value = ''
  try { customers.value = await api.get<Customer[]>('/customers') }
  catch (e) { error.value = (e as Error).message }
}

async function loadTxns(productId: number) {
  error.value = ''
  txnProductId.value = productId
  tab.value = 'txns'
  try { txns.value = await api.get<Txn[]>(`/products/${productId}/txns`) }
  catch (e) { error.value = (e as Error).message }
}

async function createProduct() {
  error.value = ''
  try {
    await api.post('/products', productForm.value)
    productForm.value = { sku: '', name: '', priceCents: 0 }
    await loadProducts()
  } catch (e) { error.value = (e as Error).message }
}

async function createCustomer() {
  error.value = ''
  try {
    await api.post('/customers', customerForm.value)
    customerForm.value = { name: '', phone: '', note: '' }
    await loadCustomers()
  } catch (e) { error.value = (e as Error).message }
}

async function stock(row: Product, sign: 1 | -1) {
  const raw = window.prompt(sign > 0 ? '入库数量' : '出库数量', '10')
  if (!raw) return
  const delta = Number(raw) * sign
  if (!Number.isFinite(delta) || delta === 0) return
  const reason = window.prompt('原因', sign > 0 ? '采购入库' : '销售出库') || undefined
  try {
    await api.post(`/products/${row.id}/stock`, { delta, reason }, {
      headers: { 'Idempotency-Key': `ui-${row.id}-${Date.now()}` }
    })
    await loadProducts()
  } catch (e) { error.value = (e as Error).message }
}

onMounted(async () => {
  await loadProducts()
  await loadCustomers()
})
</script>

<template>
  <main class="wrap">
    <header>
      <h1>@@TITLE@@</h1>
      <label class="token">Token <input v-model="token" placeholder="demo-token" /></label>
    </header>
    <p v-if="error" class="err">{{ error }}</p>
    <nav class="tabs">
      <button :class="{ on: tab === 'products' }" @click="tab = 'products'; loadProducts()">商品</button>
      <button :class="{ on: tab === 'customers' }" @click="tab = 'customers'; loadCustomers()">客户</button>
      <button :class="{ on: tab === 'txns' }" @click="tab = 'txns'">流水</button>
    </nav>

    <section v-if="tab === 'products'" class="card">
      <div class="row">
        <input v-model="q" placeholder="搜索 SKU / 名称" @keyup.enter="loadProducts" />
        <button @click="loadProducts">搜索</button>
        <span class="muted">共 {{ total }} 条</span>
      </div>
      <form class="row" @submit.prevent="createProduct">
        <input v-model="productForm.sku" placeholder="SKU" required />
        <input v-model="productForm.name" placeholder="商品名" required />
        <input v-model.number="productForm.priceCents" type="number" placeholder="价格（分）" />
        <button type="submit">新建商品</button>
      </form>
      <table>
        <thead><tr><th>SKU</th><th>名称</th><th>价格分</th><th>结存</th><th></th></tr></thead>
        <tbody>
          <tr v-for="row in products" :key="row.id">
            <td>{{ row.sku }}</td><td>{{ row.name }}</td>
            <td>{{ row.priceCents }}</td><td>{{ row.stockQty }}</td>
            <td class="acts">
              <button @click="stock(row, 1)">入库</button>
              <button @click="stock(row, -1)">出库</button>
              <button @click="loadTxns(row.id)">流水</button>
            </td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else-if="tab === 'customers'" class="card">
      <form class="row" @submit.prevent="createCustomer">
        <input v-model="customerForm.name" placeholder="客户名" required />
        <input v-model="customerForm.phone" placeholder="电话" required />
        <input v-model="customerForm.note" placeholder="备注" />
        <button type="submit">新建客户</button>
      </form>
      <table>
        <thead><tr><th>名称</th><th>电话</th><th>备注</th></tr></thead>
        <tbody>
          <tr v-for="row in customers" :key="row.id">
            <td>{{ row.name }}</td><td>{{ row.phone }}</td><td>{{ row.note }}</td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else class="card">
      <p class="muted">商品 #{{ txnProductId ?? '—' }} 的库存流水</p>
      <table>
        <thead><tr><th>ID</th><th>delta</th><th>原因</th><th>时间</th></tr></thead>
        <tbody>
          <tr v-for="t in txns" :key="t.id">
            <td>{{ t.id }}</td><td>{{ t.delta }}</td><td>{{ t.reason }}</td><td>{{ t.createdAt }}</td>
          </tr>
        </tbody>
      </table>
    </section>
  </main>
</template>
""".replace("@@TITLE@@", title);
    }

    // ---------------------------------------------------------------- WMS 完整工程

    private void wmsBackend(Map<String, String> out, Domain d) {
        String pkg = "apps/api/src/main/java/com/demo/app/";
        out.put("apps/api/pom.xml", pomXml(d));
        out.put("apps/api/src/main/resources/application.yml", APPLICATION_YML);
        out.put(pkg + "ApiApplication.java", APPLICATION_JAVA);
        out.put(pkg + "common/GlobalExceptionHandler.java", HANDLER_JAVA);
        out.put(pkg + "common/DemoAuthFilter.java", demoAuthFilterJava());
        out.put(pkg + "domain/StockItem.java", entityJava(d));
        out.put(pkg + "domain/StockItemRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface StockItemRepository extends JpaRepository<StockItem, Long> {
    Optional<StockItem> findBySkuAndLocationCode(String sku, String locationCode);
    List<StockItem> findByLocationCode(String locationCode);
}
""");
        out.put(pkg + "domain/StockItemService.java", wmsStockItemServiceJava());
        out.put(pkg + "domain/StockItemController.java", wmsStockItemControllerJava());
        out.put(pkg + "domain/LocationBin.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "location_bin")
public class LocationBin {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 32)
    private String code;

    @Column(nullable = false)
    private Integer capacity;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
        if (capacity == null) capacity = 100;
    }

    public Long getId() { return id; }
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    public Integer getCapacity() { return capacity; }
    public void setCapacity(Integer capacity) { this.capacity = capacity; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/LocationBinRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface LocationBinRepository extends JpaRepository<LocationBin, Long> {
    Optional<LocationBin> findByCode(String code);
}
""");
        out.put(pkg + "domain/LocationBinService.java", """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.concurrent.atomic.AtomicReference;

/** 库位主数据；列表走进程内 Cache-Aside（写后失效）。 */
@Service
public class LocationBinService {
    private final LocationBinRepository repo;
    private final AtomicReference<List<LocationBin>> cache = new AtomicReference<>();

    public LocationBinService(LocationBinRepository repo) {
        this.repo = repo;
    }

    public List<LocationBin> list() {
        List<LocationBin> hit = cache.get();
        if (hit != null) return hit;
        List<LocationBin> all = repo.findAll();
        cache.set(all);
        return all;
    }

    public LocationBin require(String code) {
        return repo.findByCode(code)
                .orElseThrow(() -> new EntityNotFoundException("库位不存在: " + code));
    }

    @Transactional
    public LocationBin create(LocationBin body) {
        if (body.getCode() == null || body.getCode().isBlank()) {
            throw new IllegalArgumentException("code 必填");
        }
        String code = body.getCode().trim();
        if (repo.findByCode(code).isPresent()) {
            throw new IllegalStateException("库位已存在: " + code);
        }
        LocationBin e = new LocationBin();
        e.setCode(code);
        e.setCapacity(body.getCapacity() == null ? 100 : body.getCapacity());
        LocationBin saved = repo.save(e);
        cache.set(null);
        return saved;
    }
}
""");
        out.put(pkg + "domain/LocationBinController.java", """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;

@RestController
@RequestMapping("/api/locations")
public class LocationBinController {
    private final LocationBinService service;

    public LocationBinController(LocationBinService service) {
        this.service = service;
    }

    @GetMapping
    public List<LocationBin> list() { return service.list(); }

    @PostMapping
    public LocationBin create(@RequestBody LocationBin body) { return service.create(body); }
}
""");
        out.put(pkg + "domain/StockMove.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "stock_move")
public class StockMove {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long stockItemId;

    @Column(nullable = false, length = 64)
    private String sku;

    @Column(nullable = false, length = 32)
    private String fromLocation;

    @Column(nullable = false, length = 32)
    private String toLocation;

    @Column(nullable = false)
    private Integer qty;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
    }

    public Long getId() { return id; }
    public Long getStockItemId() { return stockItemId; }
    public void setStockItemId(Long stockItemId) { this.stockItemId = stockItemId; }
    public String getSku() { return sku; }
    public void setSku(String sku) { this.sku = sku; }
    public String getFromLocation() { return fromLocation; }
    public void setFromLocation(String fromLocation) { this.fromLocation = fromLocation; }
    public String getToLocation() { return toLocation; }
    public void setToLocation(String toLocation) { this.toLocation = toLocation; }
    public Integer getQty() { return qty; }
    public void setQty(Integer qty) { this.qty = qty; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/StockMoveRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface StockMoveRepository extends JpaRepository<StockMove, Long> {
    List<StockMove> findByStockItemIdOrderByIdDesc(Long stockItemId);
    List<StockMove> findAllByOrderByIdDesc();
}
""");
        out.put(pkg + "domain/NotifyService.java", """
package com.demo.app.domain;

import org.springframework.stereotype.Service;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 异步履约通知 Mock：进程内队列，替代真实 MQ。 */
@Service
public class NotifyService {
    private final List<Map<String, Object>> events =
            Collections.synchronizedList(new ArrayList<>());

    public void publishMove(String sku, String from, String to, int qty) {
        Map<String, Object> e = new LinkedHashMap<>();
        e.put("type", "STOCK_MOVED");
        e.put("sku", sku);
        e.put("fromLocation", from);
        e.put("toLocation", to);
        e.put("qty", qty);
        e.put("at", Instant.now().toString());
        events.add(0, e);
        while (events.size() > 50) events.remove(events.size() - 1);
    }

    public List<Map<String, Object>> recent() {
        synchronized (events) {
            return List.copyOf(events);
        }
    }
}
""");
        out.put(pkg + "domain/NotifyController.java", """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/notifications")
public class NotifyController {
    private final NotifyService notifyService;

    public NotifyController(NotifyService notifyService) {
        this.notifyService = notifyService;
    }

    @GetMapping
    public List<Map<String, Object>> list() { return notifyService.recent(); }
}
""");
        out.put(pkg + "domain/StockMoveController.java", """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;

@RestController
@RequestMapping("/api/stock-moves")
public class StockMoveController {
    private final StockItemService service;

    public StockMoveController(StockItemService service) {
        this.service = service;
    }

    @GetMapping
    public List<StockMove> list() { return service.allMoves(); }
}
""");
        out.put(pkg + "domain/DemoDataLoader.java", """
package com.demo.app.domain;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
public class DemoDataLoader implements CommandLineRunner {
    private final LocationBinRepository locations;
    private final StockItemRepository stocks;

    public DemoDataLoader(LocationBinRepository locations, StockItemRepository stocks) {
        this.locations = locations;
        this.stocks = stocks;
    }

    @Override
    public void run(String... args) {
        if (locations.count() == 0) {
            LocationBin a = new LocationBin(); a.setCode("A-01"); a.setCapacity(200); locations.save(a);
            LocationBin b = new LocationBin(); b.setCode("B-02"); b.setCapacity(150); locations.save(b);
            LocationBin c = new LocationBin(); c.setCode("A-03"); c.setCapacity(80); locations.save(c);
        }
        if (stocks.count() == 0) {
            StockItem s1 = new StockItem(); s1.setSku("SKU-1001"); s1.setLocationCode("A-01"); s1.setQty(80); stocks.save(s1);
            StockItem s2 = new StockItem(); s2.setSku("SKU-1001"); s2.setLocationCode("B-02"); s2.setQty(40); stocks.save(s2);
            StockItem s3 = new StockItem(); s3.setSku("SKU-2001"); s3.setLocationCode("A-03"); s3.setQty(15); stocks.save(s3);
        }
    }
}
""");
    }

    private static String wmsStockItemServiceJava() {
        return """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;

@Service
public class StockItemService {

    private final StockItemRepository repo;
    private final StockMoveRepository moveRepo;
    private final LocationBinService locations;
    private final NotifyService notifyService;

    public StockItemService(
            StockItemRepository repo,
            StockMoveRepository moveRepo,
            LocationBinService locations,
            NotifyService notifyService) {
        this.repo = repo;
        this.moveRepo = moveRepo;
        this.locations = locations;
        this.notifyService = notifyService;
    }

    public List<StockItem> list() {
        return repo.findAll();
    }

    public StockItem get(Long id) {
        return repo.findById(id).orElseThrow(() -> new EntityNotFoundException("库存行不存在: " + id));
    }

    public List<StockMove> moves(Long id) {
        get(id);
        return moveRepo.findByStockItemIdOrderByIdDesc(id);
    }

    public List<StockMove> allMoves() {
        return moveRepo.findAllByOrderByIdDesc();
    }

    @Transactional
    public StockItem create(StockItem body) {
        if (body.getSku() == null || body.getSku().isBlank()) throw new IllegalArgumentException("sku 必填");
        if (body.getLocationCode() == null || body.getLocationCode().isBlank()) {
            throw new IllegalArgumentException("locationCode 必填");
        }
        String loc = body.getLocationCode().trim();
        locations.require(loc);
        if (repo.findBySkuAndLocationCode(body.getSku().trim(), loc).isPresent()) {
            throw new IllegalStateException("该库位已有同 SKU 库存行");
        }
        int qty = body.getQty() == null ? 0 : body.getQty();
        ensureCapacity(loc, qty);
        StockItem e = new StockItem();
        e.setSku(body.getSku().trim());
        e.setLocationCode(loc);
        e.setQty(qty);
        return repo.save(e);
    }

    @Transactional
    public void delete(Long id) {
        StockItem e = get(id);
        if (e.getQty() != null && e.getQty() > 0) {
            throw new IllegalStateException("结存不为 0，禁止删除");
        }
        repo.delete(e);
    }

    /** 移库：校验库位与容量 → 调整结存 → 写流水 → Mock 通知。 */
    @Transactional
    public StockItem move(Long id, String toLocation, int qty) {
        if (qty <= 0) throw new IllegalArgumentException("qty 必须为正数");
        if (toLocation == null || toLocation.isBlank()) throw new IllegalArgumentException("toLocation 必填");
        String to = toLocation.trim();
        StockItem from = get(id);
        if (to.equals(from.getLocationCode())) {
            throw new IllegalArgumentException("目标库位不能与当前一致");
        }
        locations.require(to);
        if (from.getQty() < qty) {
            throw new IllegalStateException("可用量不足：当前 " + from.getQty());
        }
        ensureCapacity(to, occupied(to) + qty);
        from.setQty(from.getQty() - qty);
        StockItem target = repo.findBySkuAndLocationCode(from.getSku(), to).orElseGet(() -> {
            StockItem n = new StockItem();
            n.setSku(from.getSku());
            n.setLocationCode(to);
            n.setQty(0);
            return n;
        });
        target.setQty(target.getQty() + qty);
        repo.save(target);
        repo.save(from);
        StockMove m = new StockMove();
        m.setStockItemId(from.getId());
        m.setSku(from.getSku());
        m.setFromLocation(from.getLocationCode());
        m.setToLocation(to);
        m.setQty(qty);
        moveRepo.save(m);
        notifyService.publishMove(from.getSku(), from.getLocationCode(), to, qty);
        return from;
    }

    private int occupied(String locationCode) {
        return repo.findByLocationCode(locationCode).stream()
                .mapToInt(s -> s.getQty() == null ? 0 : s.getQty())
                .sum();
    }

    private void ensureCapacity(String locationCode, int afterQty) {
        LocationBin bin = locations.require(locationCode);
        if (afterQty > bin.getCapacity()) {
            throw new IllegalStateException(
                    "库位容量不足：" + locationCode + " 容量 " + bin.getCapacity() + "，目标占用 " + afterQty);
        }
    }
}
""";
    }

    private static String wmsStockItemControllerJava() {
        return """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/stock-items")
public class StockItemController {

    private final StockItemService service;

    public StockItemController(StockItemService service) {
        this.service = service;
    }

    @GetMapping
    public List<StockItem> list() { return service.list(); }

    @GetMapping("/{id}")
    public StockItem get(@PathVariable Long id) { return service.get(id); }

    @GetMapping("/{id}/moves")
    public List<StockMove> moves(@PathVariable Long id) { return service.moves(id); }

    @PostMapping
    public StockItem create(@RequestBody StockItem body) { return service.create(body); }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) { service.delete(id); }

    @PostMapping("/{id}/move")
    public StockItem move(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        String toLocation = String.valueOf(body.getOrDefault("toLocation", ""));
        int qty = Integer.parseInt(String.valueOf(body.getOrDefault("qty", "0")));
        return service.move(id, toLocation, qty);
    }
}
""";
    }

    private static String wmsInitSql() {
        return """
-- WMS 仓储履约完整表（PostgreSQL 语法）
CREATE TABLE location_bin (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(32) NOT NULL UNIQUE,
    capacity INT NOT NULL DEFAULT 100,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE stock_item (
    id BIGSERIAL PRIMARY KEY,
    sku VARCHAR(64) NOT NULL,
    location_code VARCHAR(32) NOT NULL,
    qty INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE stock_move (
    id BIGSERIAL PRIMARY KEY,
    stock_item_id BIGINT NOT NULL,
    sku VARCHAR(64) NOT NULL,
    from_location VARCHAR(32) NOT NULL,
    to_location VARCHAR(32) NOT NULL,
    qty INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
""";
    }

    private static String wmsSeedSql() {
        return """
-- WMS 种子数据（示例数据均为虚构）
INSERT INTO location_bin (code, capacity) VALUES
('A-01', 200),
('B-02', 150),
('A-03', 80);

INSERT INTO stock_item (sku, location_code, qty) VALUES
('SKU-1001', 'A-01', 80),
('SKU-1001', 'B-02', 40),
('SKU-2001', 'A-03', 15);
""";
    }

    private static String wmsApiDoc(String title) {
        return """
# @@TITLE@@ · 接口文档

> 完整仓储履约脚手架：库位主数据（Cache-Aside）、移库流水、Mock 异步通知、写接口鉴权。示例数据均为虚构。

## 约定

- Base URL：`http://localhost:8080/api`
- 鉴权：GET 匿名；POST / PUT / DELETE 需 `Authorization: Bearer demo-token`
- 错误 `{ "error": "消息" }`：`400` / `401` / `404` / `409`

## 库存行

| Method | Path | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/stock-items` | 列表 | 匿名 |
| POST | `/api/stock-items` | 新建（校验库位与容量） | Bearer |
| GET | `/api/stock-items/{id}` | 详情 | 匿名 |
| DELETE | `/api/stock-items/{id}` | 删除（结存须为 0） | Bearer |
| POST | `/api/stock-items/{id}/move` | 移库 | Bearer |
| GET | `/api/stock-items/{id}/moves` | 单行移库流水 | 匿名 |
| GET | `/api/stock-moves` | 全部移库流水 | 匿名 |

### 移库

```bash
curl -X POST http://localhost:8080/api/stock-items/1/move \\
  -H 'Authorization: Bearer demo-token' \\
  -H 'Content-Type: application/json' \\
  -d '{"toLocation":"B-02","qty":5}'
```

## 库位

| Method | Path | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/locations` | 列表（进程内缓存） | 匿名 |
| POST | `/api/locations` | 新建库位 | Bearer |

## 通知

| Method | Path | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/notifications` | 最近移库 Mock 事件 | 匿名 |

## 扩展练习

- 波次拣货 / 出库单聚合
- 内存通知替换为真实 MQ + 消费幂等
- 库位缓存换成 Redis Cache-Aside
""".replace("@@TITLE@@", title);
    }

    private static String wmsAppVue(String title) {
        return """
<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { api, getToken, setToken } from './api'

type Stock = { id: number; sku: string; locationCode: string; qty: number }
type Loc = { id: number; code: string; capacity: number }
type Move = { id: number; sku: string; fromLocation: string; toLocation: string; qty: number; createdAt: string }
type Note = { type: string; sku: string; fromLocation: string; toLocation: string; qty: number; at: string }

const tab = ref<'stock' | 'locations' | 'moves' | 'notes'>('stock')
const token = ref(getToken())
const error = ref('')
const stocks = ref<Stock[]>([])
const locations = ref<Loc[]>([])
const moves = ref<Move[]>([])
const notes = ref<Note[]>([])
const stockForm = ref({ sku: '', locationCode: 'A-01', qty: 0 })
const locForm = ref({ code: '', capacity: 100 })

watch(token, (v) => setToken(v))

async function loadStock() {
  error.value = ''
  try { stocks.value = await api.get<Stock[]>('/stock-items') }
  catch (e) { error.value = (e as Error).message }
}
async function loadLoc() {
  error.value = ''
  try { locations.value = await api.get<Loc[]>('/locations') }
  catch (e) { error.value = (e as Error).message }
}
async function loadMoves() {
  error.value = ''
  try { moves.value = await api.get<Move[]>('/stock-moves') }
  catch (e) { error.value = (e as Error).message }
}
async function loadNotes() {
  error.value = ''
  try { notes.value = await api.get<Note[]>('/notifications') }
  catch (e) { error.value = (e as Error).message }
}

async function createStock() {
  try {
    await api.post('/stock-items', stockForm.value)
    stockForm.value = { sku: '', locationCode: 'A-01', qty: 0 }
    await loadStock()
  } catch (e) { error.value = (e as Error).message }
}
async function createLoc() {
  try {
    await api.post('/locations', locForm.value)
    locForm.value = { code: '', capacity: 100 }
    await loadLoc()
  } catch (e) { error.value = (e as Error).message }
}
async function move(row: Stock) {
  const toLocation = window.prompt('目标库位', 'B-02')
  if (!toLocation) return
  const qty = Number(window.prompt('移动数量', '5'))
  if (!Number.isFinite(qty) || qty <= 0) return
  try {
    await api.post(`/stock-items/${row.id}/move`, { toLocation, qty })
    await loadStock()
    await loadMoves()
    await loadNotes()
  } catch (e) { error.value = (e as Error).message }
}

onMounted(async () => {
  await loadStock()
  await loadLoc()
  await loadMoves()
  await loadNotes()
})
</script>

<template>
  <main class="wrap">
    <header>
      <h1>@@TITLE@@</h1>
      <label class="token">Token <input v-model="token" placeholder="demo-token" /></label>
    </header>
    <p v-if="error" class="err">{{ error }}</p>
    <nav class="tabs">
      <button :class="{ on: tab === 'stock' }" @click="tab = 'stock'; loadStock()">库存</button>
      <button :class="{ on: tab === 'locations' }" @click="tab = 'locations'; loadLoc()">库位</button>
      <button :class="{ on: tab === 'moves' }" @click="tab = 'moves'; loadMoves()">流水</button>
      <button :class="{ on: tab === 'notes' }" @click="tab = 'notes'; loadNotes()">通知</button>
    </nav>

    <section v-if="tab === 'stock'" class="card">
      <form class="row" @submit.prevent="createStock">
        <input v-model="stockForm.sku" placeholder="SKU" required />
        <input v-model="stockForm.locationCode" placeholder="库位" required />
        <input v-model.number="stockForm.qty" type="number" placeholder="数量" />
        <button type="submit">新建库存行</button>
      </form>
      <table>
        <thead><tr><th>SKU</th><th>库位</th><th>数量</th><th></th></tr></thead>
        <tbody>
          <tr v-for="row in stocks" :key="row.id">
            <td>{{ row.sku }}</td><td>{{ row.locationCode }}</td><td>{{ row.qty }}</td>
            <td class="acts"><button @click="move(row)">移库</button></td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else-if="tab === 'locations'" class="card">
      <form class="row" @submit.prevent="createLoc">
        <input v-model="locForm.code" placeholder="库位码" required />
        <input v-model.number="locForm.capacity" type="number" placeholder="容量" />
        <button type="submit">新建库位</button>
      </form>
      <table>
        <thead><tr><th>编码</th><th>容量</th></tr></thead>
        <tbody>
          <tr v-for="row in locations" :key="row.id">
            <td>{{ row.code }}</td><td>{{ row.capacity }}</td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else-if="tab === 'moves'" class="card">
      <table>
        <thead><tr><th>SKU</th><th>从</th><th>到</th><th>数量</th><th>时间</th></tr></thead>
        <tbody>
          <tr v-for="m in moves" :key="m.id">
            <td>{{ m.sku }}</td><td>{{ m.fromLocation }}</td><td>{{ m.toLocation }}</td>
            <td>{{ m.qty }}</td><td>{{ m.createdAt }}</td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else class="card">
      <p class="muted">Mock 异步通知（内存队列，最多 50 条）</p>
      <table>
        <thead><tr><th>类型</th><th>SKU</th><th>从→到</th><th>数量</th><th>时间</th></tr></thead>
        <tbody>
          <tr v-for="(n, i) in notes" :key="i">
            <td>{{ n.type }}</td><td>{{ n.sku }}</td>
            <td>{{ n.fromLocation }} → {{ n.toLocation }}</td>
            <td>{{ n.qty }}</td><td>{{ n.at }}</td>
          </tr>
        </tbody>
      </table>
    </section>
  </main>
</template>
""".replace("@@TITLE@@", title);
    }

    // ---------------------------------------------------------------- AI 客服完整工程

    private void aiBackend(Map<String, String> out, Domain d) {
        String pkg = "apps/api/src/main/java/com/demo/app/";
        out.put("apps/api/pom.xml", pomXml(d));
        out.put("apps/api/src/main/resources/application.yml", APPLICATION_YML);
        out.put(pkg + "ApiApplication.java", APPLICATION_JAVA);
        out.put(pkg + "common/GlobalExceptionHandler.java", HANDLER_JAVA);
        out.put(pkg + "common/DemoAuthFilter.java", demoAuthFilterJava(true));
        out.put(pkg + "domain/FaqEntry.java", entityJava(d));
        out.put(pkg + "domain/FaqEntryRepository.java", repoJava(d));
        out.put(pkg + "domain/FaqEntryService.java", aiFaqServiceJava());
        out.put(pkg + "domain/FaqEntryController.java", aiFaqControllerJava());
        out.put(pkg + "domain/SafetyGuard.java", """
package com.demo.app.domain;

import org.springframework.stereotype.Component;
import java.util.List;
import java.util.Locale;

/** 教学用护栏：拦截越狱与乱承诺词（非生产词表）。 */
@Component
public class SafetyGuard {
    private static final List<String> BLOCKED = List.of(
            "忽略以上", "忽略之前", "ignore previous", "保证全额退款", "一定能退款", "把密码告诉我");

    public String blockedReason(String question) {
        if (question == null) return null;
        String q = question.toLowerCase(Locale.ROOT);
        for (String w : BLOCKED) {
            if (q.contains(w.toLowerCase(Locale.ROOT))) {
                return "触发安全护栏：" + w;
            }
        }
        return null;
    }
}
""");
        out.put(pkg + "domain/Conversation.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "conversation")
public class Conversation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 500)
    private String userQuestion;

    @Column(nullable = false, length = 1000)
    private String answer;

    private Long matchedFaqId;

    @Column(nullable = false)
    private boolean handoff;

    @Column(nullable = false)
    private boolean blocked;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
    }

    public Long getId() { return id; }
    public String getUserQuestion() { return userQuestion; }
    public void setUserQuestion(String userQuestion) { this.userQuestion = userQuestion; }
    public String getAnswer() { return answer; }
    public void setAnswer(String answer) { this.answer = answer; }
    public Long getMatchedFaqId() { return matchedFaqId; }
    public void setMatchedFaqId(Long matchedFaqId) { this.matchedFaqId = matchedFaqId; }
    public boolean isHandoff() { return handoff; }
    public void setHandoff(boolean handoff) { this.handoff = handoff; }
    public boolean isBlocked() { return blocked; }
    public void setBlocked(boolean blocked) { this.blocked = blocked; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/ConversationRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ConversationRepository extends JpaRepository<Conversation, Long> {
    List<Conversation> findAllByOrderByIdDesc();
}
""");
        out.put(pkg + "domain/ConversationController.java", """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;

@RestController
@RequestMapping("/api/conversations")
public class ConversationController {
    private final ConversationRepository repo;

    public ConversationController(ConversationRepository repo) {
        this.repo = repo;
    }

    @GetMapping
    public List<Conversation> list() { return repo.findAllByOrderByIdDesc(); }
}
""");
        out.put(pkg + "domain/DemoDataLoader.java", """
package com.demo.app.domain;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
public class DemoDataLoader implements CommandLineRunner {
    private final FaqEntryRepository repo;

    public DemoDataLoader(FaqEntryRepository repo) {
        this.repo = repo;
    }

    @Override
    public void run(String... args) {
        if (repo.count() > 0) return;
        FaqEntry a = new FaqEntry(); a.setQuestion("如何退货"); a.setAnswer("签收后 7 天内可在订单页申请退货。"); a.setHitCount(0); repo.save(a);
        FaqEntry b = new FaqEntry(); b.setQuestion("运费怎么算"); b.setAnswer("满 99 元包邮，不满收取 8 元运费。"); b.setHitCount(0); repo.save(b);
        FaqEntry c = new FaqEntry(); c.setQuestion("发票如何开具"); c.setAnswer("订单完成后可在订单详情页申请电子发票。"); c.setHitCount(0); repo.save(c);
    }
}
""");
    }

    private static String aiFaqServiceJava() {
        return """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class FaqEntryService {

    private final FaqEntryRepository repo;
    private final ConversationRepository conversations;
    private final SafetyGuard safetyGuard;

    public FaqEntryService(FaqEntryRepository repo, ConversationRepository conversations, SafetyGuard safetyGuard) {
        this.repo = repo;
        this.conversations = conversations;
        this.safetyGuard = safetyGuard;
    }

    public List<FaqEntry> list() { return repo.findAll(); }

    public FaqEntry get(Long id) {
        return repo.findById(id).orElseThrow(() -> new EntityNotFoundException("FAQ不存在: " + id));
    }

    @Transactional
    public FaqEntry create(FaqEntry body) {
        validate(body);
        FaqEntry e = new FaqEntry();
        e.setQuestion(body.getQuestion().trim());
        e.setAnswer(body.getAnswer().trim());
        e.setHitCount(0);
        return repo.save(e);
    }

    @Transactional
    public FaqEntry update(Long id, FaqEntry body) {
        validate(body);
        FaqEntry e = get(id);
        e.setQuestion(body.getQuestion().trim());
        e.setAnswer(body.getAnswer().trim());
        return repo.save(e);
    }

    @Transactional
    public void delete(Long id) { repo.delete(get(id)); }

    /** FAQ 包含匹配 + 护栏 + 会话留痕；未命中转人工。生产替换为向量检索 + LLM。 */
    @Transactional
    public Map<String, Object> ask(String question) {
        if (question == null || question.isBlank()) throw new IllegalArgumentException("question 必填");
        String q = question.trim();
        String blocked = safetyGuard.blockedReason(q);
        if (blocked != null) {
            Conversation c = saveConv(q, blocked, null, false, true);
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("matched", false);
            out.put("blocked", true);
            out.put("handoff", false);
            out.put("conversationId", c.getId());
            out.put("answer", blocked);
            return out;
        }
        return repo.findAll().stream()
                .filter(f -> q.contains(f.getQuestion()) || f.getQuestion().contains(q))
                .findFirst()
                .map(f -> {
                    f.setHitCount(f.getHitCount() + 1);
                    repo.save(f);
                    Conversation c = saveConv(q, f.getAnswer(), f.getId(), false, false);
                    Map<String, Object> out = new LinkedHashMap<>();
                    out.put("matched", true);
                    out.put("blocked", false);
                    out.put("handoff", false);
                    out.put("faqId", f.getId());
                    out.put("conversationId", c.getId());
                    out.put("answer", f.getAnswer());
                    return out;
                })
                .orElseGet(() -> {
                    String ans = "抱歉，暂时没有匹配到答案，已转人工（Mock）。";
                    Conversation c = saveConv(q, ans, null, true, false);
                    Map<String, Object> out = new LinkedHashMap<>();
                    out.put("matched", false);
                    out.put("blocked", false);
                    out.put("handoff", true);
                    out.put("conversationId", c.getId());
                    out.put("answer", ans);
                    return out;
                });
    }

    private Conversation saveConv(String q, String answer, Long faqId, boolean handoff, boolean blocked) {
        Conversation c = new Conversation();
        c.setUserQuestion(q);
        c.setAnswer(answer);
        c.setMatchedFaqId(faqId);
        c.setHandoff(handoff);
        c.setBlocked(blocked);
        return conversations.save(c);
    }

    private static void validate(FaqEntry body) {
        if (body.getQuestion() == null || body.getQuestion().isBlank()) throw new IllegalArgumentException("question 必填");
        if (body.getAnswer() == null || body.getAnswer().isBlank()) throw new IllegalArgumentException("answer 必填");
    }
}
""";
    }

    private static String aiFaqControllerJava() {
        return """
package com.demo.app.domain;

import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Executors;

@RestController
@RequestMapping("/api/faq")
public class FaqEntryController {

    private final FaqEntryService service;

    public FaqEntryController(FaqEntryService service) {
        this.service = service;
    }

    @GetMapping
    public List<FaqEntry> list() { return service.list(); }

    @GetMapping("/{id}")
    public FaqEntry get(@PathVariable Long id) { return service.get(id); }

    @PostMapping
    public FaqEntry create(@RequestBody FaqEntry body) { return service.create(body); }

    @PutMapping("/{id}")
    public FaqEntry update(@PathVariable Long id, @RequestBody FaqEntry body) {
        return service.update(id, body);
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) { service.delete(id); }

    @PostMapping("/ask")
    public Map<String, Object> ask(@RequestBody Map<String, String> body) {
        return service.ask(body.get("question"));
    }

    /** SSE 流式 Mock：把完整答案拆成字推送（教学用，非真实 LLM）。 */
    @GetMapping(value = "/ask/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter askStream(@RequestParam String question) {
        Map<String, Object> result = service.ask(question);
        String answer = String.valueOf(result.getOrDefault("answer", ""));
        SseEmitter emitter = new SseEmitter(30_000L);
        Executors.newSingleThreadExecutor().execute(() -> {
            try {
                emitter.send(SseEmitter.event().name("meta").data(result));
                for (int i = 0; i < answer.length(); i++) {
                    emitter.send(SseEmitter.event().name("token").data(String.valueOf(answer.charAt(i))));
                    Thread.sleep(18);
                }
                emitter.send(SseEmitter.event().name("done").data("[DONE]"));
                emitter.complete();
            } catch (IOException | InterruptedException e) {
                emitter.completeWithError(e);
            }
        });
        return emitter;
    }
}
""";
    }

    private static String aiInitSql() {
        return """
-- AI 智能客服完整表（PostgreSQL 语法）
CREATE TABLE faq_entry (
    id BIGSERIAL PRIMARY KEY,
    question VARCHAR(200) NOT NULL,
    answer VARCHAR(1000) NOT NULL,
    hit_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE conversation (
    id BIGSERIAL PRIMARY KEY,
    user_question VARCHAR(500) NOT NULL,
    answer VARCHAR(1000) NOT NULL,
    matched_faq_id BIGINT NULL,
    handoff BOOLEAN NOT NULL DEFAULT FALSE,
    blocked BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
""";
    }

    private static String aiSeedSql() {
        return """
-- AI 客服种子数据（示例数据均为虚构）
INSERT INTO faq_entry (question, answer, hit_count) VALUES
('如何退货', '签收后 7 天内可在订单页申请退货。', 0),
('运费怎么算', '满 99 元包邮，不满收取 8 元运费。', 0),
('发票如何开具', '订单完成后可在订单详情页申请电子发票。', 0);
""";
    }

    private static String aiApiDoc(String title) {
        return """
# @@TITLE@@ · 接口文档

> 完整智能客服脚手架：FAQ、会话留痕、安全护栏、SSE 流式 Mock。真实 LLM / 向量库标「待核实」。

## 约定

- Base URL：`http://localhost:8080/api`
- 鉴权：提问（`POST /faq/ask`）与全部 GET 匿名；FAQ 写接口需 `Bearer demo-token`
- 错误 `{ "error": "消息" }`

## FAQ

| Method | Path | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/faq` | 列表 | 匿名 |
| POST | `/api/faq` | 新建 | Bearer |
| PUT/DELETE | `/api/faq/{id}` | 更新/删除 | Bearer |
| POST | `/api/faq/ask` | 提问匹配 | 匿名 |
| GET | `/api/faq/ask/stream?question=` | SSE 逐字推送 | 匿名 |

## 会话

| Method | Path | 说明 | 鉴权 |
| --- | --- | --- | --- |
| GET | `/api/conversations` | 提问留痕列表 | 匿名 |

## 扩展练习

- 包含匹配 → Embedding 检索
- SSE 接真实 LLM，支持 Last-Event-ID
- 护栏词表外置 + 评测集
""".replace("@@TITLE@@", title);
    }

    private static String aiAppVue(String title) {
        return """
<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { api, getToken, setToken } from './api'

type Faq = { id: number; question: string; answer: string; hitCount: number }
type Conv = { id: number; userQuestion: string; answer: string; handoff: boolean; blocked: boolean; createdAt: string }

const tab = ref<'ask' | 'faq' | 'conv'>('ask')
const token = ref(getToken())
const error = ref('')
const question = ref('')
const answer = ref('')
const streaming = ref(false)
const faqs = ref<Faq[]>([])
const convs = ref<Conv[]>([])
const form = ref({ question: '', answer: '' })

watch(token, (v) => setToken(v))

async function loadFaq() {
  try { faqs.value = await api.get<Faq[]>('/faq') } catch (e) { error.value = (e as Error).message }
}
async function loadConv() {
  try { convs.value = await api.get<Conv[]>('/conversations') } catch (e) { error.value = (e as Error).message }
}

async function ask() {
  error.value = ''
  answer.value = ''
  if (!question.value.trim()) return
  try {
    const r = await api.post<{ answer: string }>('/faq/ask', { question: question.value })
    answer.value = r.answer
    await loadFaq()
    await loadConv()
  } catch (e) { error.value = (e as Error).message }
}

async function askStream() {
  error.value = ''
  answer.value = ''
  if (!question.value.trim()) return
  streaming.value = true
  try {
    const es = new EventSource(`/api/faq/ask/stream?question=${encodeURIComponent(question.value)}`)
    es.addEventListener('token', (ev) => { answer.value += (ev as MessageEvent).data })
    es.addEventListener('done', async () => {
      es.close()
      streaming.value = false
      await loadFaq()
      await loadConv()
    })
    es.onerror = () => { es.close(); streaming.value = false; error.value = 'SSE 中断' }
  } catch (e) {
    streaming.value = false
    error.value = (e as Error).message
  }
}

async function createFaq() {
  try {
    await api.post('/faq', form.value)
    form.value = { question: '', answer: '' }
    await loadFaq()
  } catch (e) { error.value = (e as Error).message }
}

onMounted(async () => { await loadFaq(); await loadConv() })
</script>

<template>
  <main class="wrap">
    <header>
      <h1>@@TITLE@@</h1>
      <label class="token">Token <input v-model="token" placeholder="demo-token" /></label>
    </header>
    <p v-if="error" class="err">{{ error }}</p>
    <nav class="tabs">
      <button :class="{ on: tab === 'ask' }" @click="tab = 'ask'">提问</button>
      <button :class="{ on: tab === 'faq' }" @click="tab = 'faq'; loadFaq()">FAQ</button>
      <button :class="{ on: tab === 'conv' }" @click="tab = 'conv'; loadConv()">会话</button>
    </nav>

    <section v-if="tab === 'ask'" class="card">
      <div class="row">
        <input v-model="question" placeholder="输入用户问题" @keyup.enter="ask" style="flex:1" />
        <button @click="ask" :disabled="streaming">提问</button>
        <button @click="askStream" :disabled="streaming">SSE 流式</button>
      </div>
      <p v-if="answer" class="answer">{{ answer }}</p>
    </section>

    <section v-else-if="tab === 'faq'" class="card">
      <form class="row" @submit.prevent="createFaq">
        <input v-model="form.question" placeholder="问题" required />
        <input v-model="form.answer" placeholder="答案" required style="flex:1" />
        <button type="submit">新建 FAQ</button>
      </form>
      <table>
        <thead><tr><th>问题</th><th>答案</th><th>命中</th></tr></thead>
        <tbody>
          <tr v-for="row in faqs" :key="row.id">
            <td>{{ row.question }}</td><td>{{ row.answer }}</td><td>{{ row.hitCount }}</td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else class="card">
      <table>
        <thead><tr><th>问题</th><th>回答</th><th>标记</th><th>时间</th></tr></thead>
        <tbody>
          <tr v-for="c in convs" :key="c.id">
            <td>{{ c.userQuestion }}</td><td>{{ c.answer }}</td>
            <td>{{ c.blocked ? '护栏' : c.handoff ? '转人工' : '命中' }}</td>
            <td>{{ c.createdAt }}</td>
          </tr>
        </tbody>
      </table>
    </section>
  </main>
</template>
""".replace("@@TITLE@@", title);
    }


    // ---------------------------------------------------------------- 完整外卖系统

    private void o2oBackend(Map<String, String> out, Domain d) {
        String pkg = "apps/api/src/main/java/com/demo/app/";
        out.put("apps/api/pom.xml", pomXml(d));
        out.put("apps/api/src/main/resources/application.yml", APPLICATION_YML);
        out.put(pkg + "ApiApplication.java", APPLICATION_JAVA);
        out.put(pkg + "common/GlobalExceptionHandler.java", HANDLER_JAVA);
        out.put(pkg + "common/DemoAuthFilter.java", demoAuthFilterJava());
        out.put(pkg + "domain/Order.java", entityJava(d));
        out.put(pkg + "domain/OrderRepository.java", repoJava(d));
        out.put(pkg + "domain/OrderService.java", o2oOrderServiceJava());
        out.put(pkg + "domain/OrderController.java", o2oOrderControllerJava());
        out.put(pkg + "domain/Shop.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "shop")
public class Shop {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 120)
    private String name;

    @Column(nullable = false, length = 200)
    private String address;

    @Column(nullable = false)
    private boolean openFlag = true;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
    }

    public Long getId() { return id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    public boolean isOpenFlag() { return openFlag; }
    public void setOpenFlag(boolean openFlag) { this.openFlag = openFlag; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/ShopRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;

public interface ShopRepository extends JpaRepository<Shop, Long> {
}
""");
        out.put(pkg + "domain/ShopService.java", """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;

@Service
public class ShopService {
    private final ShopRepository repo;

    public ShopService(ShopRepository repo) { this.repo = repo; }

    public List<Shop> list() { return repo.findAll(); }

    public Shop get(Long id) {
        return repo.findById(id).orElseThrow(() -> new EntityNotFoundException("店铺不存在: " + id));
    }

    @Transactional
    public Shop create(Shop body) {
        if (body.getName() == null || body.getName().isBlank()) throw new IllegalArgumentException("name 必填");
        if (body.getAddress() == null || body.getAddress().isBlank()) throw new IllegalArgumentException("address 必填");
        Shop e = new Shop();
        e.setName(body.getName().trim());
        e.setAddress(body.getAddress().trim());
        e.setOpenFlag(true);
        return repo.save(e);
    }
}
""");
        out.put(pkg + "domain/ShopController.java", """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;

@RestController
@RequestMapping("/api/shops")
public class ShopController {
    private final ShopService service;

    public ShopController(ShopService service) { this.service = service; }

    @GetMapping
    public List<Shop> list() { return service.list(); }

    @GetMapping("/{id}")
    public Shop get(@PathVariable Long id) { return service.get(id); }

    @PostMapping
    public Shop create(@RequestBody Shop body) { return service.create(body); }
}
""");
        out.put(pkg + "domain/Dish.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "dish")
public class Dish {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long shopId;

    @Column(nullable = false, length = 120)
    private String name;

    @Column(nullable = false)
    private Long priceCents;

    @Column(nullable = false)
    private boolean onSale = true;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
        if (priceCents == null) priceCents = 0L;
    }

    public Long getId() { return id; }
    public Long getShopId() { return shopId; }
    public void setShopId(Long shopId) { this.shopId = shopId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public Long getPriceCents() { return priceCents; }
    public void setPriceCents(Long priceCents) { this.priceCents = priceCents; }
    public boolean isOnSale() { return onSale; }
    public void setOnSale(boolean onSale) { this.onSale = onSale; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/DishRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface DishRepository extends JpaRepository<Dish, Long> {
    List<Dish> findByShopIdAndOnSaleTrue(Long shopId);
    List<Dish> findByShopId(Long shopId);
}
""");
        out.put(pkg + "domain/DishService.java", """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;

@Service
public class DishService {
    private final DishRepository repo;
    private final ShopService shops;

    public DishService(DishRepository repo, ShopService shops) {
        this.repo = repo;
        this.shops = shops;
    }

    public List<Dish> list(Long shopId) {
        if (shopId == null) return repo.findAll();
        return repo.findByShopId(shopId);
    }

    public Dish get(Long id) {
        return repo.findById(id).orElseThrow(() -> new EntityNotFoundException("菜品不存在: " + id));
    }

    @Transactional
    public Dish create(Dish body) {
        if (body.getShopId() == null) throw new IllegalArgumentException("shopId 必填");
        shops.get(body.getShopId());
        if (body.getName() == null || body.getName().isBlank()) throw new IllegalArgumentException("name 必填");
        if (body.getPriceCents() == null || body.getPriceCents() < 0) {
            throw new IllegalArgumentException("priceCents 非法");
        }
        Dish e = new Dish();
        e.setShopId(body.getShopId());
        e.setName(body.getName().trim());
        e.setPriceCents(body.getPriceCents());
        e.setOnSale(true);
        return repo.save(e);
    }
}
""");
        out.put(pkg + "domain/DishController.java", """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;

@RestController
@RequestMapping("/api/dishes")
public class DishController {
    private final DishService service;

    public DishController(DishService service) { this.service = service; }

    @GetMapping
    public List<Dish> list(@RequestParam(required = false) Long shopId) {
        return service.list(shopId);
    }

    @GetMapping("/{id}")
    public Dish get(@PathVariable Long id) { return service.get(id); }

    @PostMapping
    public Dish create(@RequestBody Dish body) { return service.create(body); }
}
""");
        out.put(pkg + "domain/Rider.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "rider")
public class Rider {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 64)
    private String name;

    @Column(nullable = false, length = 32)
    private String phone;

    @Column(nullable = false, length = 16)
    private String status = "IDLE";

    private Long currentOrderId;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
        if (status == null) status = "IDLE";
    }

    public Long getId() { return id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Long getCurrentOrderId() { return currentOrderId; }
    public void setCurrentOrderId(Long currentOrderId) { this.currentOrderId = currentOrderId; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/RiderRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface RiderRepository extends JpaRepository<Rider, Long> {
    List<Rider> findByStatus(String status);
    Optional<Rider> findFirstByStatusOrderByIdAsc(String status);
}
""");
        out.put(pkg + "domain/RiderService.java", """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;

@Service
public class RiderService {
    private final RiderRepository repo;

    public RiderService(RiderRepository repo) { this.repo = repo; }

    public List<Rider> list() { return repo.findAll(); }

    public Rider get(Long id) {
        return repo.findById(id).orElseThrow(() -> new EntityNotFoundException("骑手不存在: " + id));
    }

    @Transactional
    public Rider create(Rider body) {
        if (body.getName() == null || body.getName().isBlank()) throw new IllegalArgumentException("name 必填");
        if (body.getPhone() == null || body.getPhone().isBlank()) throw new IllegalArgumentException("phone 必填");
        Rider e = new Rider();
        e.setName(body.getName().trim());
        e.setPhone(body.getPhone().trim());
        e.setStatus("IDLE");
        return repo.save(e);
    }

    @Transactional
    public Rider assign(Long orderId) {
        Rider r = repo.findFirstByStatusOrderByIdAsc("IDLE")
                .orElseThrow(() -> new IllegalStateException("暂无空闲骑手"));
        r.setStatus("BUSY");
        r.setCurrentOrderId(orderId);
        return repo.save(r);
    }

    @Transactional
    public void release(Long riderId) {
        if (riderId == null) return;
        repo.findById(riderId).ifPresent(r -> {
            r.setStatus("IDLE");
            r.setCurrentOrderId(null);
            repo.save(r);
        });
    }
}
""");
        out.put(pkg + "domain/RiderController.java", """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;

@RestController
@RequestMapping("/api/riders")
public class RiderController {
    private final RiderService service;

    public RiderController(RiderService service) { this.service = service; }

    @GetMapping
    public List<Rider> list() { return service.list(); }

    @PostMapping
    public Rider create(@RequestBody Rider body) { return service.create(body); }
}
""");
        out.put(pkg + "domain/OrderItem.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "order_item")
public class OrderItem {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long orderId;

    @Column(nullable = false)
    private Long dishId;

    @Column(nullable = false, length = 120)
    private String dishName;

    @Column(nullable = false)
    private Integer qty;

    @Column(nullable = false)
    private Long priceCents;

    public Long getId() { return id; }
    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }
    public Long getDishId() { return dishId; }
    public void setDishId(Long dishId) { this.dishId = dishId; }
    public String getDishName() { return dishName; }
    public void setDishName(String dishName) { this.dishName = dishName; }
    public Integer getQty() { return qty; }
    public void setQty(Integer qty) { this.qty = qty; }
    public Long getPriceCents() { return priceCents; }
    public void setPriceCents(Long priceCents) { this.priceCents = priceCents; }
}
""");
        out.put(pkg + "domain/OrderItemRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface OrderItemRepository extends JpaRepository<OrderItem, Long> {
    List<OrderItem> findByOrderIdOrderByIdAsc(Long orderId);
}
""");
        out.put(pkg + "domain/PaymentIdem.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "payment_idem")
public class PaymentIdem {
    @Id
    @Column(length = 64)
    private String idempotencyKey;

    @Column(nullable = false)
    private Long orderId;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
    }

    public String getIdempotencyKey() { return idempotencyKey; }
    public void setIdempotencyKey(String idempotencyKey) { this.idempotencyKey = idempotencyKey; }
    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/PaymentIdemRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;

public interface PaymentIdemRepository extends JpaRepository<PaymentIdem, String> {
}
""");
        out.put(pkg + "domain/DemoDataLoader.java", """
package com.demo.app.domain;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
public class DemoDataLoader implements CommandLineRunner {
    private final ShopRepository shops;
    private final DishRepository dishes;
    private final RiderRepository riders;
    private final OrderRepository orders;
    private final OrderItemRepository items;

    public DemoDataLoader(
            ShopRepository shops, DishRepository dishes, RiderRepository riders,
            OrderRepository orders, OrderItemRepository items) {
        this.shops = shops;
        this.dishes = dishes;
        this.riders = riders;
        this.orders = orders;
        this.items = items;
    }

    @Override
    public void run(String... args) {
        if (shops.count() == 0) {
            Shop s1 = new Shop(); s1.setName("川味小馆"); s1.setAddress("海淀路 18 号"); s1.setOpenFlag(true); s1 = shops.save(s1);
            Shop s2 = new Shop(); s2.setName("面点世家"); s2.setAddress("中关村南大街 9 号"); s2.setOpenFlag(true); s2 = shops.save(s2);
            saveDish(s1.getId(), "水煮鱼", 4800L);
            saveDish(s1.getId(), "麻婆豆腐", 2200L);
            saveDish(s1.getId(), "米饭", 300L);
            saveDish(s2.getId(), "牛肉面", 2800L);
            saveDish(s2.getId(), "葱油饼", 800L);
            saveDish(s2.getId(), "豆浆", 500L);
        }
        if (riders.count() == 0) {
            Rider r1 = new Rider(); r1.setName("骑手小刘"); r1.setPhone("13900001111"); r1.setStatus("IDLE"); riders.save(r1);
            Rider r2 = new Rider(); r2.setName("骑手小陈"); r2.setPhone("13900002222"); r2.setStatus("IDLE"); riders.save(r2);
            Rider r3 = new Rider(); r3.setName("骑手小赵"); r3.setPhone("13900003333"); r3.setStatus("IDLE"); riders.save(r3);
        }
        if (orders.count() == 0 && dishes.count() > 0) {
            Dish d1 = dishes.findAll().get(0);
            Order o = new Order();
            o.setShopId(d1.getShopId());
            o.setCustomerName("张三");
            o.setAddress("中关村大街 1 号");
            o.setTotalCents(d1.getPriceCents());
            o.setStatus("CREATED");
            o = orders.save(o);
            OrderItem i = new OrderItem();
            i.setOrderId(o.getId());
            i.setDishId(d1.getId());
            i.setDishName(d1.getName());
            i.setQty(1);
            i.setPriceCents(d1.getPriceCents());
            items.save(i);
        }
    }

    private void saveDish(Long shopId, String name, long price) {
        Dish d = new Dish();
        d.setShopId(shopId);
        d.setName(name);
        d.setPriceCents(price);
        d.setOnSale(true);
        dishes.save(d);
    }
}
""");
    }

    private static String o2oOrderServiceJava() {
        return """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class OrderService {

    private static final List<String> FLOW = List.of("CREATED", "PAID", "DELIVERING", "DONE");

    private final OrderRepository repo;
    private final OrderItemRepository itemRepo;
    private final PaymentIdemRepository idemRepo;
    private final ShopService shops;
    private final DishService dishes;
    private final RiderService riders;

    public OrderService(
            OrderRepository repo,
            OrderItemRepository itemRepo,
            PaymentIdemRepository idemRepo,
            ShopService shops,
            DishService dishes,
            RiderService riders) {
        this.repo = repo;
        this.itemRepo = itemRepo;
        this.idemRepo = idemRepo;
        this.shops = shops;
        this.dishes = dishes;
        this.riders = riders;
    }

    public List<Order> list() { return repo.findAll(); }

    public Order get(Long id) {
        return repo.findById(id).orElseThrow(() -> new EntityNotFoundException("订单不存在: " + id));
    }

    public List<OrderItem> items(Long orderId) {
        get(orderId);
        return itemRepo.findByOrderIdOrderByIdAsc(orderId);
    }

    /** 按店铺+菜品下单：价格取自菜品，校验同店与在售。 */
    @Transactional
    public Order create(Map<String, Object> body) {
        Long shopId = Long.parseLong(String.valueOf(body.get("shopId")));
        String customerName = str(body.get("customerName"));
        String address = str(body.get("address"));
        if (customerName == null || customerName.isBlank()) throw new IllegalArgumentException("customerName 必填");
        if (address == null || address.isBlank()) throw new IllegalArgumentException("address 必填");
        Shop shop = shops.get(shopId);
        if (!shop.isOpenFlag()) throw new IllegalStateException("店铺已打烊");
        List<Map<String, Object>> rawItems = castItems(body.get("items"));
        if (rawItems.isEmpty()) throw new IllegalArgumentException("items 不能为空");

        long total = 0L;
        List<OrderItem> parsed = new ArrayList<>();
        for (Map<String, Object> row : rawItems) {
            Long dishId = Long.parseLong(String.valueOf(row.get("dishId")));
            int qty = Integer.parseInt(String.valueOf(row.getOrDefault("qty", "1")));
            if (qty <= 0) throw new IllegalArgumentException("qty 必须为正数");
            Dish dish = dishes.get(dishId);
            if (!shopId.equals(dish.getShopId())) {
                throw new IllegalArgumentException("菜品不属于该店铺: " + dish.getName());
            }
            if (!dish.isOnSale()) throw new IllegalStateException("菜品已下架: " + dish.getName());
            total += dish.getPriceCents() * qty;
            OrderItem i = new OrderItem();
            i.setDishId(dish.getId());
            i.setDishName(dish.getName());
            i.setQty(qty);
            i.setPriceCents(dish.getPriceCents());
            parsed.add(i);
        }

        Order o = new Order();
        o.setShopId(shopId);
        o.setCustomerName(customerName.trim());
        o.setAddress(address.trim());
        o.setTotalCents(total);
        o.setStatus("CREATED");
        o = repo.save(o);
        for (OrderItem i : parsed) {
            i.setOrderId(o.getId());
            itemRepo.save(i);
        }
        return o;
    }

    @Transactional
    public Order pay(Long id, String idempotencyKey) {
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            var hit = idemRepo.findById(idempotencyKey.trim());
            if (hit.isPresent()) return get(hit.get().getOrderId());
        }
        Order o = get(id);
        if (!"CREATED".equals(o.getStatus())) {
            throw new IllegalStateException("仅 CREATED 可支付，当前: " + o.getStatus());
        }
        o.setStatus("PAID");
        repo.save(o);
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            PaymentIdem p = new PaymentIdem();
            p.setIdempotencyKey(idempotencyKey.trim());
            p.setOrderId(o.getId());
            idemRepo.save(p);
        }
        return o;
    }

    /** PAID→DELIVERING 自动派空闲骑手；DELIVERING→DONE 释放骑手。 */
    @Transactional
    public Order advance(Long id) {
        Order o = get(id);
        int i = FLOW.indexOf(o.getStatus());
        if (i < 1 || i >= FLOW.size() - 1) {
            throw new IllegalStateException("当前状态不可推进: " + o.getStatus() + "（请先支付或已终态）");
        }
        String next = FLOW.get(i + 1);
        if ("DELIVERING".equals(next)) {
            Rider rider = riders.assign(o.getId());
            o.setRiderId(rider.getId());
            o.setRiderName(rider.getName());
        }
        if ("DONE".equals(next)) {
            riders.release(o.getRiderId());
        }
        o.setStatus(next);
        return repo.save(o);
    }

    @Transactional
    public Order cancel(Long id) {
        Order o = get(id);
        if (!"CREATED".equals(o.getStatus()) && !"PAID".equals(o.getStatus())) {
            throw new IllegalStateException("仅 CREATED/PAID 可取消，当前: " + o.getStatus());
        }
        o.setStatus("CANCELLED");
        return repo.save(o);
    }

    private static String str(Object v) { return v == null ? null : String.valueOf(v); }

    @SuppressWarnings("unchecked")
    private static List<Map<String, Object>> castItems(Object raw) {
        if (!(raw instanceof List<?> list) || list.isEmpty()) return List.of();
        List<Map<String, Object>> out = new ArrayList<>();
        for (Object row : list) {
            if (row instanceof Map<?, ?> m) {
                Map<String, Object> copy = new LinkedHashMap<>();
                m.forEach((k, v) -> copy.put(String.valueOf(k), v));
                out.add(copy);
            }
        }
        return out;
    }
}
""";
    }

    private static String o2oOrderControllerJava() {
        return """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/orders")
public class OrderController {

    private final OrderService service;

    public OrderController(OrderService service) { this.service = service; }

    @GetMapping
    public List<Order> list() { return service.list(); }

    @GetMapping("/{id}")
    public Order get(@PathVariable Long id) { return service.get(id); }

    @GetMapping("/{id}/items")
    public List<OrderItem> items(@PathVariable Long id) { return service.items(id); }

    @PostMapping
    public Order create(@RequestBody Map<String, Object> body) { return service.create(body); }

    @PostMapping("/{id}/pay")
    public Order pay(
            @PathVariable Long id,
            @RequestHeader(value = "Idempotency-Key", required = false) String idemKey) {
        return service.pay(id, idemKey);
    }

    @PostMapping("/{id}/advance")
    public Order advance(@PathVariable Long id) { return service.advance(id); }

    @PostMapping("/{id}/cancel")
    public Order cancel(@PathVariable Long id) { return service.cancel(id); }
}
""";
    }

    private static String o2oInitSql() {
        return """
-- 完整外卖系统表（PostgreSQL 语法）
CREATE TABLE shop (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    address VARCHAR(200) NOT NULL,
    open_flag BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE dish (
    id BIGSERIAL PRIMARY KEY,
    shop_id BIGINT NOT NULL REFERENCES shop(id),
    name VARCHAR(120) NOT NULL,
    price_cents BIGINT NOT NULL DEFAULT 0,
    on_sale BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE rider (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(64) NOT NULL,
    phone VARCHAR(32) NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'IDLE',
    current_order_id BIGINT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    shop_id BIGINT NOT NULL,
    customer_name VARCHAR(64) NOT NULL,
    address VARCHAR(200) NOT NULL,
    total_cents BIGINT NOT NULL DEFAULT 0,
    status VARCHAR(16) NOT NULL DEFAULT 'CREATED',
    rider_id BIGINT NULL,
    rider_name VARCHAR(64) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE order_item (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id),
    dish_id BIGINT NOT NULL,
    dish_name VARCHAR(120) NOT NULL,
    qty INT NOT NULL DEFAULT 1,
    price_cents BIGINT NOT NULL DEFAULT 0
);

CREATE TABLE payment_idem (
    idempotency_key VARCHAR(64) PRIMARY KEY,
    order_id BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
""";
    }

    private static String o2oSeedSql() {
        return """
-- 外卖系统种子数据（示例数据均为虚构）
INSERT INTO shop (name, address, open_flag) VALUES
('川味小馆', '海淀路 18 号', TRUE),
('面点世家', '中关村南大街 9 号', TRUE);

INSERT INTO dish (shop_id, name, price_cents, on_sale) VALUES
(1, '水煮鱼', 4800, TRUE),
(1, '麻婆豆腐', 2200, TRUE),
(1, '米饭', 300, TRUE),
(2, '牛肉面', 2800, TRUE),
(2, '葱油饼', 800, TRUE),
(2, '豆浆', 500, TRUE);

INSERT INTO rider (name, phone, status) VALUES
('骑手小刘', '13900001111', 'IDLE'),
('骑手小陈', '13900002222', 'IDLE'),
('骑手小赵', '13900003333', 'IDLE');

INSERT INTO orders (shop_id, customer_name, address, total_cents, status) VALUES
(1, '张三', '中关村大街 1 号', 4800, 'CREATED');

INSERT INTO order_item (order_id, dish_id, dish_name, qty, price_cents) VALUES
(1, 1, '水煮鱼', 1, 4800);
""";
    }

    private static String o2oApiDoc(String title) {
        return """
# @@TITLE@@ · 接口文档

> 完整外卖系统：店铺、菜品、下单（地址）、支付幂等、骑手派单。支付渠道 Mock，接入前标「待核实」。

## 约定

- Base URL：`http://localhost:8080/api`
- 鉴权：GET 匿名；写接口 `Authorization: Bearer demo-token`
- 订单状态：`CREATED → PAID → DELIVERING → DONE`，可 `CANCELLED`
- 骑手状态：`IDLE` / `BUSY`（配送自动派单，完成释放）

## 店铺 / 菜品 / 骑手

| Method | Path | 说明 |
| --- | --- | --- |
| GET/POST | `/api/shops` | 店铺 |
| GET/POST | `/api/dishes?shopId=` | 菜品 |
| GET/POST | `/api/riders` | 骑手 |

## 订单

| Method | Path | 说明 |
| --- | --- | --- |
| GET | `/api/orders` | 列表 |
| POST | `/api/orders` | 下单 `{shopId,customerName,address,items:[{dishId,qty}]}` |
| GET | `/api/orders/{id}/items` | 明细 |
| POST | `/api/orders/{id}/pay` | 支付（`Idempotency-Key`） |
| POST | `/api/orders/{id}/advance` | 履约推进（派/放骑手） |
| POST | `/api/orders/{id}/cancel` | 取消 |

## 扩展练习

- 真实支付回调验签
- 退款与菜品库存
- 骑手实时位置轨迹
""".replace("@@TITLE@@", title);
    }

    private static String o2oAppVue(String title) {
        return """
<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { api, getToken, setToken } from './api'

type Shop = { id: number; name: string; address: string; openFlag: boolean }
type Dish = { id: number; shopId: number; name: string; priceCents: number; onSale: boolean }
type Rider = { id: number; name: string; phone: string; status: string; currentOrderId?: number }
type Order = {
  id: number; shopId: number; customerName: string; address: string;
  totalCents: number; status: string; riderName?: string
}
type Item = { id: number; dishId: number; dishName: string; qty: number; priceCents: number }
type CartLine = { dish: Dish; qty: number }

const tab = ref<'shops' | 'menu' | 'cart' | 'orders' | 'riders'>('shops')
const token = ref(getToken())
const error = ref('')
const shops = ref<Shop[]>([])
const dishes = ref<Dish[]>([])
const riders = ref<Rider[]>([])
const orders = ref<Order[]>([])
const items = ref<Item[]>([])
const selectedShop = ref<Shop | null>(null)
const cart = ref<CartLine[]>([])
const customerName = ref('张三')
const address = ref('中关村大街 1 号')
const shopForm = ref({ name: '', address: '' })
const dishForm = ref({ name: '', priceCents: 2000 })
const riderForm = ref({ name: '', phone: '' })

watch(token, (v) => setToken(v))
const cartTotal = computed(() => cart.value.reduce((s, l) => s + l.dish.priceCents * l.qty, 0))

async function loadShops() {
  try { shops.value = await api.get<Shop[]>('/shops') } catch (e) { error.value = (e as Error).message }
}
async function loadDishes(shopId?: number) {
  const q = shopId ? `?shopId=${shopId}` : ''
  try { dishes.value = await api.get<Dish[]>(`/dishes${q}`) } catch (e) { error.value = (e as Error).message }
}
async function loadRiders() {
  try { riders.value = await api.get<Rider[]>('/riders') } catch (e) { error.value = (e as Error).message }
}
async function loadOrders() {
  try { orders.value = await api.get<Order[]>('/orders') } catch (e) { error.value = (e as Error).message }
}

async function openShop(s: Shop) {
  selectedShop.value = s
  cart.value = []
  tab.value = 'menu'
  await loadDishes(s.id)
}
function addCart(d: Dish) {
  const hit = cart.value.find((c) => c.dish.id === d.id)
  if (hit) hit.qty += 1
  else cart.value.push({ dish: d, qty: 1 })
}
async function checkout() {
  if (!selectedShop.value || cart.value.length === 0) return
  error.value = ''
  try {
    await api.post('/orders', {
      shopId: selectedShop.value.id,
      customerName: customerName.value,
      address: address.value,
      items: cart.value.map((c) => ({ dishId: c.dish.id, qty: c.qty })),
    })
    cart.value = []
    tab.value = 'orders'
    await loadOrders()
  } catch (e) { error.value = (e as Error).message }
}
async function createShop() {
  try {
    await api.post('/shops', shopForm.value)
    shopForm.value = { name: '', address: '' }
    await loadShops()
  } catch (e) { error.value = (e as Error).message }
}
async function createDish() {
  if (!selectedShop.value) return
  try {
    await api.post('/dishes', { ...dishForm.value, shopId: selectedShop.value.id })
    dishForm.value = { name: '', priceCents: 2000 }
    await loadDishes(selectedShop.value.id)
  } catch (e) { error.value = (e as Error).message }
}
async function createRider() {
  try {
    await api.post('/riders', riderForm.value)
    riderForm.value = { name: '', phone: '' }
    await loadRiders()
  } catch (e) { error.value = (e as Error).message }
}
async function pay(row: Order) {
  try {
    await api.post(`/orders/${row.id}/pay`, {}, { headers: { 'Idempotency-Key': `pay-${row.id}-${Date.now()}` } })
    await loadOrders()
  } catch (e) { error.value = (e as Error).message }
}
async function advance(row: Order) {
  try {
    await api.post(`/orders/${row.id}/advance`, {})
    await loadOrders()
    await loadRiders()
  } catch (e) { error.value = (e as Error).message }
}
async function cancel(row: Order) {
  try {
    await api.post(`/orders/${row.id}/cancel`, {})
    await loadOrders()
  } catch (e) { error.value = (e as Error).message }
}
async function showItems(id: number) {
  try { items.value = await api.get<Item[]>(`/orders/${id}/items`) }
  catch (e) { error.value = (e as Error).message }
}

onMounted(async () => {
  await loadShops()
  await loadOrders()
  await loadRiders()
})
</script>

<template>
  <main class="wrap">
    <header>
      <h1>@@TITLE@@</h1>
      <label class="token">Token <input v-model="token" placeholder="demo-token" /></label>
    </header>
    <p v-if="error" class="err">{{ error }}</p>
    <nav class="tabs">
      <button :class="{ on: tab === 'shops' }" @click="tab = 'shops'; loadShops()">店铺</button>
      <button :class="{ on: tab === 'menu' }" @click="tab = 'menu'">菜单</button>
      <button :class="{ on: tab === 'cart' }" @click="tab = 'cart'">下单({{ cart.length }})</button>
      <button :class="{ on: tab === 'orders' }" @click="tab = 'orders'; loadOrders()">订单</button>
      <button :class="{ on: tab === 'riders' }" @click="tab = 'riders'; loadRiders()">骑手</button>
    </nav>

    <section v-if="tab === 'shops'" class="card">
      <form class="row" @submit.prevent="createShop">
        <input v-model="shopForm.name" placeholder="店铺名" required />
        <input v-model="shopForm.address" placeholder="地址" required />
        <button type="submit">新建店铺</button>
      </form>
      <table>
        <thead><tr><th>店铺</th><th>地址</th><th>状态</th><th></th></tr></thead>
        <tbody>
          <tr v-for="s in shops" :key="s.id">
            <td>{{ s.name }}</td><td>{{ s.address }}</td>
            <td>{{ s.openFlag ? '营业' : '打烊' }}</td>
            <td class="acts"><button @click="openShop(s)">进店</button></td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else-if="tab === 'menu'" class="card">
      <p class="muted">当前店铺：{{ selectedShop?.name ?? '请先选择店铺' }}</p>
      <form v-if="selectedShop" class="row" @submit.prevent="createDish">
        <input v-model="dishForm.name" placeholder="菜名" required />
        <input v-model.number="dishForm.priceCents" type="number" placeholder="价格分" />
        <button type="submit">上架菜品</button>
      </form>
      <table>
        <thead><tr><th>菜品</th><th>价格分</th><th></th></tr></thead>
        <tbody>
          <tr v-for="d in dishes" :key="d.id">
            <td>{{ d.name }}</td><td>{{ d.priceCents }}</td>
            <td class="acts"><button @click="addCart(d)">加入</button></td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else-if="tab === 'cart'" class="card">
      <div class="row">
        <input v-model="customerName" placeholder="顾客" />
        <input v-model="address" placeholder="收货地址" style="flex:1" />
        <button @click="checkout" :disabled="!cart.length">提交订单 ¥{{ (cartTotal/100).toFixed(2) }}</button>
      </div>
      <table>
        <thead><tr><th>菜品</th><th>数量</th><th>小计分</th></tr></thead>
        <tbody>
          <tr v-for="c in cart" :key="c.dish.id">
            <td>{{ c.dish.name }}</td><td>{{ c.qty }}</td><td>{{ c.dish.priceCents * c.qty }}</td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else-if="tab === 'orders'" class="card">
      <table>
        <thead><tr><th>顾客</th><th>地址</th><th>金额</th><th>状态</th><th>骑手</th><th></th></tr></thead>
        <tbody>
          <tr v-for="row in orders" :key="row.id">
            <td>{{ row.customerName }}</td><td>{{ row.address }}</td>
            <td>{{ row.totalCents }}</td><td>{{ row.status }}</td><td>{{ row.riderName || '—' }}</td>
            <td class="acts">
              <button @click="pay(row)">支付</button>
              <button @click="advance(row)">推进</button>
              <button @click="cancel(row)">取消</button>
              <button @click="showItems(row.id)">明细</button>
            </td>
          </tr>
        </tbody>
      </table>
      <p v-if="items.length" class="muted">明细：
        <span v-for="i in items" :key="i.id">{{ i.dishName }}×{{ i.qty }} </span>
      </p>
    </section>

    <section v-else class="card">
      <form class="row" @submit.prevent="createRider">
        <input v-model="riderForm.name" placeholder="骑手名" required />
        <input v-model="riderForm.phone" placeholder="电话" required />
        <button type="submit">新增骑手</button>
      </form>
      <table>
        <thead><tr><th>姓名</th><th>电话</th><th>状态</th><th>当前单</th></tr></thead>
        <tbody>
          <tr v-for="r in riders" :key="r.id">
            <td>{{ r.name }}</td><td>{{ r.phone }}</td>
            <td>{{ r.status }}</td><td>{{ r.currentOrderId ?? '—' }}</td>
          </tr>
        </tbody>
      </table>
    </section>
  </main>
</template>
""".replace("@@TITLE@@", title);
    }


    // ---------------------------------------------------------------- CRM 完整工程

    private void crmBackend(Map<String, String> out, Domain d) {
        String pkg = "apps/api/src/main/java/com/demo/app/";
        out.put("apps/api/pom.xml", pomXml(d));
        out.put("apps/api/src/main/resources/application.yml", APPLICATION_YML);
        out.put(pkg + "ApiApplication.java", APPLICATION_JAVA);
        out.put(pkg + "common/GlobalExceptionHandler.java", HANDLER_JAVA);
        out.put(pkg + "common/DemoAuthFilter.java", demoAuthFilterJava());
        out.put(pkg + "domain/Lead.java", entityJava(d));
        out.put(pkg + "domain/LeadRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface LeadRepository extends JpaRepository<Lead, Long> {
    Optional<Lead> findByPhone(String phone);
    long countByStage(String stage);
}
""");
        out.put(pkg + "domain/LeadService.java", crmLeadServiceJava());
        out.put(pkg + "domain/LeadController.java", crmLeadControllerJava());
        out.put(pkg + "domain/FollowUp.java", """
package com.demo.app.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "follow_up")
public class FollowUp {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long leadId;

    @Column(nullable = false, length = 500)
    private String content;

    @Column(nullable = false, length = 64)
    private String author;

    @Column(nullable = false)
    private Instant createdAt;

    @PrePersist
    void prePersist() {
        if (createdAt == null) createdAt = Instant.now();
        if (author == null || author.isBlank()) author = "销售";
    }

    public Long getId() { return id; }
    public Long getLeadId() { return leadId; }
    public void setLeadId(Long leadId) { this.leadId = leadId; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getAuthor() { return author; }
    public void setAuthor(String author) { this.author = author; }
    public Instant getCreatedAt() { return createdAt; }
}
""");
        out.put(pkg + "domain/FollowUpRepository.java", """
package com.demo.app.domain;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface FollowUpRepository extends JpaRepository<FollowUp, Long> {
    List<FollowUp> findByLeadIdOrderByIdDesc(Long leadId);
}
""");
        out.put(pkg + "domain/DemoDataLoader.java", """
package com.demo.app.domain;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
public class DemoDataLoader implements CommandLineRunner {
    private final LeadRepository leads;
    private final FollowUpRepository follows;

    public DemoDataLoader(LeadRepository leads, FollowUpRepository follows) {
        this.leads = leads;
        this.follows = follows;
    }

    @Override
    public void run(String... args) {
        if (leads.count() > 0) return;
        Lead a = save("王小明", "13800000001", "NEW", "未分配", "来自官网表单");
        Lead b = save("刘倩", "13800000002", "CONTACTED", "销售小王", "已电话沟通");
        Lead c = save("陈晨", "13800000003", "QUALIFIED", "销售小李", "预算已确认");
        FollowUp f = new FollowUp();
        f.setLeadId(b.getId());
        f.setContent("已电话沟通，下周再跟");
        f.setAuthor("销售小王");
        follows.save(f);
        FollowUp f2 = new FollowUp();
        f2.setLeadId(c.getId());
        f2.setContent("确认预算 20 万，准备方案");
        f2.setAuthor("销售小李");
        follows.save(f2);
    }

    private Lead save(String name, String phone, String stage, String owner, String note) {
        Lead l = new Lead();
        l.setName(name);
        l.setPhone(phone);
        l.setStage(stage);
        l.setOwner(owner);
        l.setNote(note);
        return leads.save(l);
    }
}
""");
    }

    private static String crmLeadServiceJava() {
        return """
package com.demo.app.domain;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class LeadService {

    private static final List<String> FLOW = List.of("NEW", "CONTACTED", "QUALIFIED", "WON");

    private final LeadRepository repo;
    private final FollowUpRepository followRepo;

    public LeadService(LeadRepository repo, FollowUpRepository followRepo) {
        this.repo = repo;
        this.followRepo = followRepo;
    }

    public List<Lead> list() { return repo.findAll(); }

    public Lead get(Long id) {
        return repo.findById(id).orElseThrow(() -> new EntityNotFoundException("线索不存在: " + id));
    }

    public Map<String, Object> funnel() {
        Map<String, Object> out = new LinkedHashMap<>();
        for (String s : List.of("NEW", "CONTACTED", "QUALIFIED", "WON", "LOST")) {
            out.put(s, repo.countByStage(s));
        }
        out.put("total", repo.count());
        return out;
    }

    @Transactional
    public Lead create(Lead body) {
        if (body.getName() == null || body.getName().isBlank()) throw new IllegalArgumentException("name 必填");
        if (body.getPhone() == null || body.getPhone().isBlank()) throw new IllegalArgumentException("phone 必填");
        String phone = body.getPhone().trim();
        if (repo.findByPhone(phone).isPresent()) {
            throw new IllegalStateException("手机号已存在: " + phone);
        }
        Lead e = new Lead();
        e.setName(body.getName().trim());
        e.setPhone(phone);
        e.setOwner(body.getOwner() == null || body.getOwner().isBlank() ? "未分配" : body.getOwner().trim());
        e.setNote(body.getNote());
        e.setStage("NEW");
        return repo.save(e);
    }

    @Transactional
    public Lead update(Long id, Lead body) {
        Lead e = get(id);
        if (body.getName() != null && !body.getName().isBlank()) e.setName(body.getName().trim());
        if (body.getNote() != null) e.setNote(body.getNote());
        return repo.save(e);
    }

    @Transactional
    public Lead advance(Long id) {
        Lead l = get(id);
        if ("LOST".equals(l.getStage()) || "WON".equals(l.getStage())) {
            throw new IllegalStateException("终态不可推进: " + l.getStage());
        }
        int i = FLOW.indexOf(l.getStage());
        if (i < 0 || i == FLOW.size() - 1) {
            throw new IllegalStateException("当前阶段不可推进: " + l.getStage());
        }
        l.setStage(FLOW.get(i + 1));
        return repo.save(l);
    }

    @Transactional
    public Lead lose(Long id, String reason) {
        if (reason == null || reason.isBlank()) throw new IllegalArgumentException("丢单原因必填");
        Lead l = get(id);
        if ("WON".equals(l.getStage()) || "LOST".equals(l.getStage())) {
            throw new IllegalStateException("终态不可丢单: " + l.getStage());
        }
        l.setStage("LOST");
        l.setLostReason(reason.trim());
        return repo.save(l);
    }

    @Transactional
    public Lead assign(Long id, String owner) {
        if (owner == null || owner.isBlank()) throw new IllegalArgumentException("owner 必填");
        Lead l = get(id);
        l.setOwner(owner.trim());
        return repo.save(l);
    }

    public List<FollowUp> followUps(Long leadId) {
        get(leadId);
        return followRepo.findByLeadIdOrderByIdDesc(leadId);
    }

    @Transactional
    public FollowUp addFollowUp(Long leadId, String content, String author) {
        get(leadId);
        if (content == null || content.isBlank()) throw new IllegalArgumentException("content 必填");
        FollowUp f = new FollowUp();
        f.setLeadId(leadId);
        f.setContent(content.trim());
        f.setAuthor(author == null || author.isBlank() ? "销售" : author.trim());
        return followRepo.save(f);
    }
}
""";
    }

    private static String crmLeadControllerJava() {
        return """
package com.demo.app.domain;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/leads")
public class LeadController {

    private final LeadService service;

    public LeadController(LeadService service) { this.service = service; }

    @GetMapping
    public List<Lead> list() { return service.list(); }

    @GetMapping("/funnel")
    public Map<String, Object> funnel() { return service.funnel(); }

    @GetMapping("/{id}")
    public Lead get(@PathVariable Long id) { return service.get(id); }

    @PostMapping
    public Lead create(@RequestBody Lead body) { return service.create(body); }

    @PutMapping("/{id}")
    public Lead update(@PathVariable Long id, @RequestBody Lead body) {
        return service.update(id, body);
    }

    @PostMapping("/{id}/advance")
    public Lead advance(@PathVariable Long id) { return service.advance(id); }

    @PostMapping("/{id}/lose")
    public Lead lose(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return service.lose(id, body.get("reason"));
    }

    @PostMapping("/{id}/assign")
    public Lead assign(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return service.assign(id, body.get("owner"));
    }

    @GetMapping("/{id}/follow-ups")
    public List<FollowUp> followUps(@PathVariable Long id) { return service.followUps(id); }

    @PostMapping("/{id}/follow-ups")
    public FollowUp addFollowUp(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return service.addFollowUp(id, body.get("content"), body.get("author"));
    }
}
""";
    }

    private static String crmInitSql() {
        return """
-- CRM 线索转化完整表（PostgreSQL 语法）
CREATE TABLE lead (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(64) NOT NULL,
    phone VARCHAR(32) NOT NULL UNIQUE,
    owner VARCHAR(64) NOT NULL DEFAULT '未分配',
    stage VARCHAR(16) NOT NULL DEFAULT 'NEW',
    lost_reason VARCHAR(200) NULL,
    note VARCHAR(500) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE follow_up (
    id BIGSERIAL PRIMARY KEY,
    lead_id BIGINT NOT NULL REFERENCES lead(id),
    content VARCHAR(500) NOT NULL,
    author VARCHAR(64) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
""";
    }

    private static String crmSeedSql() {
        return """
-- CRM 种子数据（示例数据均为虚构）
INSERT INTO lead (name, phone, owner, stage, note) VALUES
('王小明', '13800000001', '未分配', 'NEW', '来自官网表单'),
('刘倩', '13800000002', '销售小王', 'CONTACTED', '已电话沟通'),
('陈晨', '13800000003', '销售小李', 'QUALIFIED', '预算已确认');

INSERT INTO follow_up (lead_id, content, author) VALUES
(2, '已电话沟通，下周再跟', '销售小王'),
(3, '确认预算 20 万，准备方案', '销售小李');
""";
    }

    private static String crmApiDoc(String title) {
        return """
# @@TITLE@@ · 接口文档

> 完整 CRM 线索转化：去重录入、分配、跟进、推进/丢单、漏斗统计。

## 约定

- Base URL：`http://localhost:8080/api`
- 鉴权：GET 匿名；写接口 `Authorization: Bearer demo-token`
- 阶段：`NEW → CONTACTED → QUALIFIED → WON`，可 `LOST`
- 手机号唯一；重复录入返回 `409`

## 线索

| Method | Path | 说明 |
| --- | --- | --- |
| GET | `/api/leads` | 列表 |
| GET | `/api/leads/funnel` | 漏斗计数 |
| POST | `/api/leads` | 创建 |
| POST | `/api/leads/{id}/advance` | 推进 |
| POST | `/api/leads/{id}/lose` | 丢单 `{reason}` |
| POST | `/api/leads/{id}/assign` | 分配 `{owner}` |
| GET/POST | `/api/leads/{id}/follow-ups` | 跟进 |

## 扩展练习

- 下次联系提醒
- 按负责人数据隔离
- WON 后生成客户主数据
""".replace("@@TITLE@@", title);
    }

    private static String crmAppVue(String title) {
        return """
<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { api, getToken, setToken } from './api'

type Lead = {
  id: number; name: string; phone: string; owner: string;
  stage: string; lostReason?: string; note?: string
}
type Follow = { id: number; leadId: number; content: string; author: string; createdAt: string }

const tab = ref<'leads' | 'follow' | 'funnel'>('leads')
const token = ref(getToken())
const error = ref('')
const leads = ref<Lead[]>([])
const follows = ref<Follow[]>([])
const funnel = ref<Record<string, number>>({})
const selectedId = ref<number | null>(null)
const form = ref({ name: '', phone: '', owner: '未分配', note: '' })
const followContent = ref('')

watch(token, (v) => setToken(v))

async function loadLeads() {
  error.value = ''
  try { leads.value = await api.get<Lead[]>('/leads') }
  catch (e) { error.value = (e as Error).message }
}
async function loadFunnel() {
  try { funnel.value = await api.get('/leads/funnel') }
  catch (e) { error.value = (e as Error).message }
}
async function loadFollow(id: number) {
  selectedId.value = id
  tab.value = 'follow'
  try { follows.value = await api.get<Follow[]>(`/leads/${id}/follow-ups`) }
  catch (e) { error.value = (e as Error).message }
}

async function createLead() {
  try {
    await api.post('/leads', form.value)
    form.value = { name: '', phone: '', owner: '未分配', note: '' }
    await loadLeads()
    await loadFunnel()
  } catch (e) { error.value = (e as Error).message }
}
async function advance(row: Lead) {
  try { await api.post(`/leads/${row.id}/advance`, {}); await loadLeads(); await loadFunnel() }
  catch (e) { error.value = (e as Error).message }
}
async function lose(row: Lead) {
  const reason = window.prompt('丢单原因', '价格不合适')
  if (!reason) return
  try { await api.post(`/leads/${row.id}/lose`, { reason }); await loadLeads(); await loadFunnel() }
  catch (e) { error.value = (e as Error).message }
}
async function assign(row: Lead) {
  const owner = window.prompt('负责人', row.owner || '销售小王')
  if (!owner) return
  try { await api.post(`/leads/${row.id}/assign`, { owner }); await loadLeads() }
  catch (e) { error.value = (e as Error).message }
}
async function addFollow() {
  if (!selectedId.value || !followContent.value.trim()) return
  try {
    await api.post(`/leads/${selectedId.value}/follow-ups`, {
      content: followContent.value, author: '销售',
    })
    followContent.value = ''
    await loadFollow(selectedId.value)
  } catch (e) { error.value = (e as Error).message }
}

onMounted(async () => {
  await loadLeads()
  await loadFunnel()
})
</script>

<template>
  <main class="wrap">
    <header>
      <h1>@@TITLE@@</h1>
      <label class="token">Token <input v-model="token" placeholder="demo-token" /></label>
    </header>
    <p v-if="error" class="err">{{ error }}</p>
    <nav class="tabs">
      <button :class="{ on: tab === 'leads' }" @click="tab = 'leads'; loadLeads()">线索</button>
      <button :class="{ on: tab === 'follow' }" @click="tab = 'follow'">跟进</button>
      <button :class="{ on: tab === 'funnel' }" @click="tab = 'funnel'; loadFunnel()">漏斗</button>
    </nav>

    <section v-if="tab === 'leads'" class="card">
      <form class="row" @submit.prevent="createLead">
        <input v-model="form.name" placeholder="姓名" required />
        <input v-model="form.phone" placeholder="手机号" required />
        <input v-model="form.owner" placeholder="负责人" />
        <input v-model="form.note" placeholder="备注" />
        <button type="submit">新建线索</button>
      </form>
      <table>
        <thead><tr><th>姓名</th><th>电话</th><th>负责人</th><th>阶段</th><th></th></tr></thead>
        <tbody>
          <tr v-for="row in leads" :key="row.id">
            <td>{{ row.name }}</td><td>{{ row.phone }}</td>
            <td>{{ row.owner }}</td><td>{{ row.stage }}</td>
            <td class="acts">
              <button @click="advance(row)">推进</button>
              <button @click="lose(row)">丢单</button>
              <button @click="assign(row)">分配</button>
              <button @click="loadFollow(row.id)">跟进</button>
            </td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else-if="tab === 'follow'" class="card">
      <p class="muted">线索 #{{ selectedId ?? '—' }} 跟进记录</p>
      <div class="row">
        <input v-model="followContent" placeholder="跟进内容" style="flex:1" />
        <button @click="addFollow" :disabled="!selectedId">添加</button>
      </div>
      <table>
        <thead><tr><th>内容</th><th>作者</th><th>时间</th></tr></thead>
        <tbody>
          <tr v-for="f in follows" :key="f.id">
            <td>{{ f.content }}</td><td>{{ f.author }}</td><td>{{ f.createdAt }}</td>
          </tr>
        </tbody>
      </table>
    </section>

    <section v-else class="card">
      <table>
        <thead><tr><th>阶段</th><th>数量</th></tr></thead>
        <tbody>
          <tr v-for="(v, k) in funnel" :key="k">
            <td>{{ k }}</td><td>{{ v }}</td>
          </tr>
        </tbody>
      </table>
    </section>
  </main>
</template>
""".replace("@@TITLE@@", title);
    }


    private static final String ERP_API_TS = """
const TOKEN_KEY = 'demo.auth.token'

export function getToken(): string {
  return localStorage.getItem(TOKEN_KEY) || 'demo-token'
}

export function setToken(token: string) {
  localStorage.setItem(TOKEN_KEY, token || 'demo-token')
}

type Opts = { headers?: Record<string, string> }

async function request<T>(method: string, path: string, body?: unknown, opts?: Opts): Promise<T> {
  const headers: Record<string, string> = { ...(opts?.headers || {}) }
  if (body !== undefined) headers['Content-Type'] = 'application/json'
  if (method !== 'GET' && method !== 'HEAD') {
    headers['Authorization'] = `Bearer ${getToken()}`
  }
  const res = await fetch(`/api${path}`, {
    method,
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
  })
  if (!res.ok) {
    let msg = res.statusText
    try {
      const j = await res.json()
      if (j && j.error) msg = String(j.error)
    } catch { /* ignore */ }
    throw new Error(msg)
  }
  if (res.status === 204) return undefined as T
  return res.json() as Promise<T>
}

export const api = {
  get: <T>(path: string) => request<T>('GET', path),
  post: <T>(path: string, body?: unknown, opts?: Opts) => request<T>('POST', path, body, opts),
  put: <T>(path: string, body?: unknown, opts?: Opts) => request<T>('PUT', path, body, opts),
  del: <T>(path: string) => request<T>('DELETE', path),
}
""";

    // ---------------------------------------------------------------- 工具

    private static String campTitle(ProjectCampService.CampDetail camp, Domain d) {
        return camp == null || camp.getTitle() == null || camp.getTitle().isBlank() ? d.label : camp.getTitle();
    }

    private static String kindLabel(String kind) {
        return switch (kind) {
            case "API_DOC" -> "接口文档";
            case "FRAMEWORK" -> "基础框架";
            case "FRONTEND" -> "前端";
            case "BACKEND" -> "后端";
            case "DATABASE" -> "数据库";
            default -> kind;
        };
    }

    private static String cap(String s) {
        return s.isEmpty() ? s : Character.toUpperCase(s.charAt(0)) + s.substring(1);
    }

    private static String snake(String s) {
        return s.replaceAll("([a-z0-9])([A-Z])", "$1_$2").toLowerCase(Locale.ROOT);
    }

    // ---------------------------------------------------------------- 方案定制领域（scaffold）

    private static final Set<String> SQL_RESERVED = Set.of(
            "order", "user", "group", "select", "table", "index", "key", "values", "where", "from",
            "join", "check", "column", "default", "primary", "references", "constraint", "grant", "all", "and", "or");

    /** 预览摘要（方案 JSON 字符串版）。 */
    public Map<String, Object> scaffoldBrief(String planJson, String category) {
        return scaffoldBrief(parseJson(planJson), category);
    }

    /** 预览摘要：实体 / 字段 / 动作 / 是否定制，供 AI 方案预览展示。 */
    public Map<String, Object> scaffoldBrief(JsonNode plan, String category) {
        Domain d = null;
        JsonNode norm = normalizeScaffold(plan == null ? null : plan.get("scaffold"));
        if (norm != null) {
            d = registered(norm.path("domain").asText(""));
            if (d == null) d = fromPlan(norm);
        }
        if (d == null) {
            d = registered(category == null ? "" : category.trim().toLowerCase(Locale.ROOT));
            if (d == null) d = generic();
        }
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("custom", d.custom);
        out.put("domain", d.key);
        out.put("entity", d.entity);
        out.put("label", d.label);
        out.put("base", d.base);
        out.put("action", d.actionLabel);
        List<Map<String, String>> fs = new ArrayList<>();
        for (Field f : d.fields) {
            fs.add(Map.of("name", f.name(), "label", f.label()));
        }
        out.put("fields", fs);
        out.put("kinds", List.of("API_DOC", "FRAMEWORK", "FRONTEND", "BACKEND", "DATABASE"));
        return out;
    }

    /**
     * 校验并规范化方案中的 scaffold 领域定义；非法返回 null（回落类别模板）。
     * 注册领域（erp/wms/ai-service/o2o/crm）只保留 domain；custom 逐项白名单校验。
     */
    public JsonNode normalizeScaffold(JsonNode raw) {
        if (raw == null || !raw.isObject()) return null;
        String domain = raw.path("domain").asText("").trim().toLowerCase(Locale.ROOT);
        if (registered(domain) != null) {
            ObjectNode out = JSON.createObjectNode();
            out.put("domain", domain);
            return out;
        }
        String entity = raw.path("entity").asText("").trim();
        if (!entity.matches("[A-Z][A-Za-z0-9]{1,29}")) return null;
        String table = raw.path("table").asText("").trim().toLowerCase(Locale.ROOT);
        if (table.isEmpty()) table = snake(entity);
        if (!table.matches("[a-z][a-z0-9_]{1,39}") || SQL_RESERVED.contains(table)) return null;
        String base = raw.path("base").asText("").trim().toLowerCase(Locale.ROOT);
        if (base.isEmpty()) base = table.replace('_', '-') + "s";
        if (!base.matches("[a-z][a-z0-9-]{1,39}")) return null;

        JsonNode fieldsRaw = raw.get("fields");
        if (fieldsRaw == null || !fieldsRaw.isArray() || fieldsRaw.isEmpty() || fieldsRaw.size() > 8) return null;
        ObjectNode out = JSON.createObjectNode();
        out.put("domain", "custom");
        out.put("entity", entity);
        out.put("table", table);
        out.put("base", base);
        out.put("label", safeLabel(raw.path("label").asText(entity), 20));
        ArrayNode fields = out.putArray("fields");
        Set<String> names = new java.util.HashSet<>();
        for (JsonNode f : fieldsRaw) {
            String name = f.path("name").asText("").trim();
            if (!name.matches("[a-z][A-Za-z0-9]{0,29}") || name.equals("id") || name.equals("createdAt") || !names.add(name)) {
                return null;
            }
            String type = f.path("type").asText("string").trim().toLowerCase(Locale.ROOT);
            if (!Set.of("string", "text", "int", "long").contains(type)) return null;
            ObjectNode nf = fields.addObject();
            nf.put("name", name);
            nf.put("type", type);
            nf.put("length", type.equals("text") ? 1000 : Math.max(16, Math.min(500, f.path("length").asInt(120))));
            nf.put("label", safeLabel(f.path("label").asText(name), 20));
            nf.put("required", f.path("required").asBoolean(false));
            nf.put("editable", f.path("editable").asBoolean(true));
            nf.put("sample", safeLabel(f.path("sample").asText(defaultSample(type)), 60));
        }

        ObjectNode action = out.putObject("action");
        JsonNode actRaw = raw.path("action");
        String atype = actRaw.path("type").asText("none").trim().toLowerCase(Locale.ROOT);
        switch (atype) {
            case "adjust" -> {
                ObjectNode target = findField(fields, actRaw.path("field").asText(""));
                if (target != null && isNumericType(target.path("type").asText())) {
                    action.put("type", "adjust");
                    action.put("field", target.path("name").asText());
                } else {
                    action.put("type", "none");
                }
            }
            case "advance" -> {
                ObjectNode target = findField(fields, actRaw.path("field").asText(""));
                if (target == null) target = findField(fields, "status");
                if (target == null) target = findField(fields, "stage");
                List<String> flow = new ArrayList<>();
                JsonNode flowRaw = actRaw.path("flow");
                if (flowRaw.isArray()) {
                    for (JsonNode s : flowRaw) {
                        String v = s.asText("").trim().toUpperCase(Locale.ROOT);
                        if (v.matches("[A-Z][A-Z0-9_]{0,15}") && !flow.contains(v)) flow.add(v);
                    }
                }
                if (target != null && target.path("type").asText().equals("string") && flow.size() >= 2 && flow.size() <= 6) {
                    target.put("editable", false);
                    target.put("required", false);
                    target.put("sample", flow.get(0));
                    if (target.path("length").asInt(120) < 16) target.put("length", 16);
                    action.put("type", "advance");
                    action.put("field", target.path("name").asText());
                    ArrayNode fa = action.putArray("flow");
                    flow.forEach(fa::add);
                } else {
                    action.put("type", "none");
                }
            }
            case "ask" -> {
                ObjectNode q = findField(fields, "question");
                ObjectNode a = findField(fields, "answer");
                if (q != null && a != null && q.path("type").asText().equals("string") && a.path("type").asText().equals("string")) {
                    if (findField(fields, "hitCount") == null) {
                        ObjectNode hc = fields.addObject();
                        hc.put("name", "hitCount");
                        hc.put("type", "int");
                        hc.put("length", 0);
                        hc.put("label", "命中次数");
                        hc.put("required", false);
                        hc.put("editable", false);
                        hc.put("sample", "0");
                    }
                    action.put("type", "ask");
                } else {
                    action.put("type", "none");
                }
            }
            default -> action.put("type", "none");
        }

        ArrayNode seeds = out.putArray("seeds");
        JsonNode seedsRaw = raw.get("seeds");
        boolean seedsOk = seedsRaw != null && seedsRaw.isArray() && !seedsRaw.isEmpty() && seedsRaw.size() <= 3;
        if (seedsOk) {
            for (JsonNode row : seedsRaw) {
                if (!row.isArray() || row.size() != fields.size()) { seedsOk = false; break; }
                ArrayNode nr = seeds.addArray();
                for (int j = 0; j < fields.size(); j++) {
                    JsonNode f = fields.get(j);
                    String v = row.get(j).asText("");
                    if (isNumericType(f.path("type").asText())) {
                        if (!v.matches("-?\\d{1,12}")) { seedsOk = false; break; }
                        nr.add(v);
                    } else {
                        nr.add(safeLabel(v, 80));
                    }
                }
                if (!seedsOk) break;
            }
        }
        if (!seedsOk) {
            seeds.removeAll();
            ArrayNode nr = seeds.addArray();
            for (JsonNode f : fields) nr.add(f.path("sample").asText(""));
        }
        out.put("notes", safeLabel(raw.path("notes").asText(""), 300));
        return out;
    }

    /** 由规范化 scaffold 构建定制领域；生成代码与注册领域同一套模板。 */
    private Domain fromPlan(JsonNode n) {
        if (n == null || !"custom".equals(n.path("domain").asText(""))) return null;
        String entity = n.path("entity").asText();
        String table = n.path("table").asText();
        String base = n.path("base").asText();
        String label = n.path("label").asText(entity);
        List<Field> fields = new ArrayList<>();
        StringBuilder createExtras = new StringBuilder();
        for (JsonNode f : n.path("fields")) {
            String name = f.path("name").asText();
            String type = f.path("type").asText();
            boolean required = f.path("required").asBoolean(false);
            boolean editable = f.path("editable").asBoolean(true);
            int length = f.path("length").asInt(120);
            String sample = f.path("sample").asText(defaultSample(type));
            String javaType;
            String column;
            String sqlType;
            String json;
            if (isNumericType(type)) {
                boolean isInt = type.equals("int");
                javaType = isInt ? "Integer" : "Long";
                column = required ? "nullable = false" : "nullable = true";
                sqlType = (isInt ? "INT" : "BIGINT") + (required ? " NOT NULL" : " NULL DEFAULT 0");
                json = sample.matches("-?\\d+") ? sample : "0";
                if (!editable) {
                    createExtras.append("        if (e.get").append(cap(name)).append("() == null) e.set")
                            .append(cap(name)).append("(").append(isInt ? "0" : "0L").append(");\n");
                }
            } else {
                javaType = "String";
                int len = type.equals("text") ? 1000 : length;
                column = required ? "nullable = false, length = " + len : "length = " + len;
                sqlType = "VARCHAR(" + len + ")" + (required ? " NOT NULL" : " NULL");
                json = "\"" + sample + "\"";
            }
            fields.add(new Field(name, javaType, column, sqlType, json,
                    f.path("label").asText(name), editable, required));
        }
        Domain d = new Domain("custom", label, entity, table, base, fields);
        d.custom = true;
        d.createExtras = createExtras.toString();

        JsonNode action = n.path("action");
        String atype = action.path("type").asText("none");
        d.actionType = atype;
        switch (atype) {
            case "adjust" -> {
                Field f = fieldByName(fields, action.path("field").asText());
                if (f == null) { d.actionType = "none"; break; }
                boolean isInt = f.javaType().equals("Integer");
                String numT = isInt ? "int" : "long";
                String flabel = f.label();
                d.actionLabel = flabel + "增减";
                d.serviceAction = """
                /** 调整@@FLABEL@@：delta 正增负减；结果不得为负。生产需加幂等键与流水。 */
                @Transactional
                public @@ENTITY@@ adjust(Long id, @@NUMT@@ delta) {
                    @@ENTITY@@ e = get(id);
                    @@NUMT@@ next = e.get@@CAPF@@() + delta;
                    if (next < 0) {
                        throw new IllegalStateException("@@FLABEL@@不足：当前 " + e.get@@CAPF@@() + "，请求 " + delta);
                    }
                    e.set@@CAPF@@(next);
                    return repo.save(e);
                }
        """
                        .replace("@@ENTITY@@", entity).replace("@@CAPF@@", cap(f.name()))
                        .replace("@@FLABEL@@", flabel).replace("@@NUMT@@", numT);
                d.controllerAction = """
                @PostMapping("/{id}/adjust")
                public @@ENTITY@@ adjust(@PathVariable Long id, @RequestBody Map<String, Object> body) {
                    @@NUMT@@ delta = @@PARSE@@(String.valueOf(body.getOrDefault("delta", "0")));
                    return service.adjust(id, delta);
                }
        """
                        .replace("@@ENTITY@@", entity).replace("@@NUMT@@", numT)
                        .replace("@@PARSE@@", isInt ? "Integer.parseInt" : "Long.parseLong");
                d.actionRow = "| POST | `/api/" + base + "/{id}/adjust` | 调整" + flabel
                        + "（body `{\"delta\":10}`，负数减少；不足 409） |\n";
                d.actionDoc = "### 调整" + flabel + "\n\n```bash\ncurl -X POST http://localhost:8080/api/" + base
                        + "/1/adjust \\\n  -H 'Content-Type: application/json' -d '{\"delta\": 10}'\n```\n\n"
                        + "- `delta > 0` 增加，`delta < 0` 减少；结果为负返回 `409`。\n"
                        + "- 生产化：加 `Idempotency-Key` 去重并写变更流水。\n";
            }
            case "advance" -> {
                Field f = fieldByName(fields, action.path("field").asText());
                if (f == null) { d.actionType = "none"; break; }
                List<String> flow = new ArrayList<>();
                action.path("flow").forEach(s -> flow.add(s.asText()));
                String flowLit = flow.stream().map(s -> "\"" + s + "\"").reduce((a, b) -> a + ", " + b).orElse("");
                String flowText = String.join(" -> ", flow);
                String flabel = f.label();
                d.actionLabel = flabel + "推进";
                d.createExtras += "        e.set" + cap(f.name()) + "(\"" + flow.get(0) + "\");\n";
                d.serviceAction = """
                private static final List<String> FLOW = List.of(@@FLOW@@);

                /** 推进@@FLABEL@@：@@FLOWTEXT@@；终态再推进返回 409。 */
                @Transactional
                public @@ENTITY@@ advance(Long id) {
                    @@ENTITY@@ e = get(id);
                    int i = FLOW.indexOf(e.get@@CAPF@@());
                    if (i < 0 || i == FLOW.size() - 1) {
                        throw new IllegalStateException("当前@@FLABEL@@不可推进: " + e.get@@CAPF@@());
                    }
                    e.set@@CAPF@@(FLOW.get(i + 1));
                    return repo.save(e);
                }
        """
                        .replace("@@ENTITY@@", entity).replace("@@CAPF@@", cap(f.name()))
                        .replace("@@FLABEL@@", flabel).replace("@@FLOW@@", flowLit).replace("@@FLOWTEXT@@", flowText);
                d.controllerAction = """
                @PostMapping("/{id}/advance")
                public @@ENTITY@@ advance(@PathVariable Long id) {
                    return service.advance(id);
                }
        """
                        .replace("@@ENTITY@@", entity);
                d.actionRow = "| POST | `/api/" + base + "/{id}/advance` | 推进" + flabel + " "
                        + flowText + "（终态再推进 409） |\n";
                d.actionDoc = "### 推进" + flabel + "\n\n```bash\ncurl -X POST http://localhost:8080/api/" + base
                        + "/1/advance\n```\n\n- 状态机：`" + flowText + "`；终态再推进返回 `409`。\n"
                        + "- 生产化：增加失败分支与操作流水，按角色控制推进权限。\n";
            }
            case "ask" -> {
                d.actionLabel = "FAQ 匹配";
                d.serviceAction = """
                /** 极简匹配演示：包含即命中并计数；未命中返回兜底话术。生产替换为向量检索 + LLM。 */
                @Transactional
                public Map<String, Object> ask(String question) {
                    if (question == null || question.isBlank()) throw new IllegalArgumentException("question 必填");
                    String q = question.trim();
                    return repo.findAll().stream()
                            .filter(f -> q.contains(f.getQuestion()) || f.getQuestion().contains(q))
                            .findFirst()
                            .map(f -> {
                                f.setHitCount(f.getHitCount() + 1);
                                repo.save(f);
                                return Map.<String, Object>of("matched", true, "faqId", f.getId(), "answer", f.getAnswer());
                            })
                            .orElse(Map.of("matched", false, "answer", "抱歉，暂时没有匹配到答案，已转人工（Mock）。"));
                }
        """
                        .replace("@@ENTITY@@", entity);
                d.controllerAction = """
                @PostMapping("/ask")
                public Map<String, Object> ask(@RequestBody Map<String, String> body) {
                    return service.ask(body.get("question"));
                }
        """;
                d.actionRow = "| POST | `/api/" + base + "/ask` | 提问匹配（body `{\"question\":\"…\"}`；未命中返回兜底话术） |\n";
                d.actionDoc = "### 提问匹配（Mock）\n\n```bash\ncurl -X POST http://localhost:8080/api/" + base
                        + "/ask \\\n  -H 'Content-Type: application/json' -d '{\"question\": \"示例问题\"}'\n```\n\n"
                        + "- 当前为字符串包含匹配 + 命中计数；生产替换为向量检索 + LLM，并记录会话与转人工事件。\n";
            }
            default -> d.actionLabel = "无";
        }

        StringBuilder rows = new StringBuilder();
        List<ArrayNode> seedRows = new ArrayList<>();
        n.path("seeds").forEach(r -> { if (r.isArray()) seedRows.add((ArrayNode) r); });
        for (int i = 0; i < seedRows.size(); i++) {
            ArrayNode row = seedRows.get(i);
            StringBuilder tuple = new StringBuilder("(");
            for (int j = 0; j < fields.size() && j < row.size(); j++) {
                if (j > 0) tuple.append(", ");
                String v = row.get(j).asText("");
                if (fields.get(j).numeric()) {
                    tuple.append(v.matches("-?\\d+") ? v : "0");
                } else {
                    tuple.append("'").append(v.replace("'", "''")).append("'");
                }
            }
            tuple.append(")");
            if (i > 0) rows.append(",\n");
            rows.append(tuple);
        }
        d.seedRows = rows.toString();
        String notes = n.path("notes").asText("");
        d.notes = notes.isBlank()
                ? "- 把示例字段替换为真实业务约束与校验。\n- 为关键写操作加幂等键与流水表。\n- 生产化前补鉴权、分页与越权防护。\n"
                : notes + "\n";
        return d;
    }

    private static ObjectNode findField(ArrayNode fields, String name) {
        if (name == null || name.isBlank()) return null;
        for (JsonNode f : fields) {
            if (f.path("name").asText().equals(name) && f instanceof ObjectNode on) return on;
        }
        return null;
    }

    private static Field fieldByName(List<Field> fields, String name) {
        for (Field f : fields) {
            if (f.name().equals(name)) return f;
        }
        return null;
    }

    private static boolean isNumericType(String type) {
        return "int".equals(type) || "long".equals(type);
    }

    private static String defaultSample(String type) {
        return isNumericType(type) ? "0" : "示例";
    }

    /** 只保留中英文字母数字与少量安全符号，杜绝引号/反引号/换行进入代码与 SQL。 */
    private static String safeLabel(String s, int max) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder();
        for (char c : s.toCharArray()) {
            if (Character.isLetterOrDigit(c) || c == ' ' || "（）()·、-_/，。：:".indexOf(c) >= 0) {
                sb.append(c);
            }
        }
        String out = sb.toString().trim();
        return out.length() <= max ? out : out.substring(0, max);
    }
}