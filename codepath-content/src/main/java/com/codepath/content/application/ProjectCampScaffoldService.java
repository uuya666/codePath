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
                    + "## src/api.ts\n\n```ts\n" + API_TS + "```\n";
            case "BACKEND" -> "# " + title + " · 后端代码\n\n"
                    + "> Spring Boot 3 + JPA + H2（文件库，无需 Docker）；`mvn spring-boot:run` 启动。完整工程请打包下载。\n\n"
                    + "## " + d.entity + "Service.java\n\n```java\n" + serviceJava(d) + "```\n\n"
                    + "## " + d.entity + "Controller.java\n\n```java\n" + controllerJava(d) + "```\n";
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
        d.serviceAction = """
                /** 入库 / 出库：delta 正入负出；出库不得把结存扣成负数。生产需加幂等键与库存流水。 */
                @Transactional
                public Product stock(Long id, int delta) {
                    Product p = get(id);
                    int next = p.getStockQty() + delta;
                    if (next < 0) {
                        throw new IllegalStateException("库存不足：当前 " + p.getStockQty() + "，请求 " + delta);
                    }
                    p.setStockQty(next);
                    return repo.save(p);
                }
        """;
        d.controllerAction = """
                @PostMapping("/{id}/stock")
                public Product stock(@PathVariable Long id, @RequestBody Map<String, Object> body) {
                    int delta = Integer.parseInt(String.valueOf(body.getOrDefault("delta", "0")));
                    return service.stock(id, delta);
                }
        """;
        d.actionRow = "| POST | `/api/products/{id}/stock` | 入库/出库（body `{\"delta\":10}`，负数出库；库存不足 409） |\n";
        d.actionDoc = """
                ### 入库 / 出库

                ```bash
                curl -X POST http://localhost:8080/api/products/1/stock \\
                  -H 'Content-Type: application/json' -d '{"delta": 10}'
                ```

                - `delta > 0` 入库，`delta < 0` 出库；结存不足返回 `409`。
                - 生产化：加 `Idempotency-Key` 请求头去重，并写 `inventory_txn` 流水（见数据库包扩展表）。
                """;
        d.extraSql = """
                -- 扩展练习：库存流水（本脚手架后端未写入，留作实战任务）
                CREATE TABLE inventory_txn (
                    id BIGSERIAL PRIMARY KEY,
                    product_id BIGINT NOT NULL REFERENCES product(id),
                    delta INT NOT NULL,
                    reason VARCHAR(120) NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT NOW()
                );
                """;
        d.seedRows = """
                ('SKU-1001', '机械键盘', 19900, 120),
                ('SKU-1002', '无线鼠标', 9900, 300),
                ('SKU-1003', '27 寸显示器', 129900, 25)
                """;
        d.notes = """
                - 出库幂等：为 `/stock` 增加 `Idempotency-Key` 去重表。
                - 写 `inventory_txn` 流水并与结存对账。
                - 列表分页 + 按 SKU / 名称搜索。
                """;
        d.actionLabel = "库存增减"; d.actionType = "stock";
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
        d.serviceAction = """
                /** 移库：把 qty 从当前库位挪到 toLocation；目标行不存在则创建。 */
                @Transactional
                public StockItem move(Long id, String toLocation, int qty) {
                    StockItem from = get(id);
                    if (qty <= 0) throw new IllegalArgumentException("qty 必须为正数");
                    if (toLocation == null || toLocation.isBlank()) throw new IllegalArgumentException("toLocation 必填");
                    if (toLocation.equals(from.getLocationCode())) throw new IllegalArgumentException("目标库位不能与当前一致");
                    if (from.getQty() < qty) throw new IllegalStateException("可用量不足：当前 " + from.getQty());
                    from.setQty(from.getQty() - qty);
                    StockItem to = repo.findBySkuAndLocationCode(from.getSku(), toLocation).orElseGet(() -> {
                        StockItem n = new StockItem();
                        n.setSku(from.getSku());
                        n.setLocationCode(toLocation);
                        n.setQty(0);
                        return n;
                    });
                    to.setQty(to.getQty() + qty);
                    repo.save(to);
                    return repo.save(from);
                }
        """;
        d.controllerAction = """
                @PostMapping("/{id}/move")
                public StockItem move(@PathVariable Long id, @RequestBody Map<String, Object> body) {
                    String toLocation = String.valueOf(body.getOrDefault("toLocation", ""));
                    int qty = Integer.parseInt(String.valueOf(body.getOrDefault("qty", "0")));
                    return service.move(id, toLocation, qty);
                }
        """;
        d.actionRow = "| POST | `/api/stock-items/{id}/move` | 移库（body `{\"toLocation\":\"B-02\",\"qty\":5}`；可用量不足 409） |\n";
        d.actionDoc = """
                ### 移库

                ```bash
                curl -X POST http://localhost:8080/api/stock-items/1/move \\
                  -H 'Content-Type: application/json' -d '{"toLocation": "B-02", "qty": 5}'
                ```

                - 目标库位无同 SKU 行时自动创建；数量不足返回 `409`。
                - 生产化：加库位容量校验、波次拣货与移库流水。
                """;
        d.seedRows = """
                ('SKU-1001', 'A-01', 80),
                ('SKU-1001', 'B-02', 40),
                ('SKU-2001', 'A-03', 15)
                """;
        d.notes = """
                - 为库位建 `location` 表并校验容量。
                - 移库流水与库存快照对账。
                - 入库单 / 出库单聚合与波次拣货。
                """;
        d.actionLabel = "移库"; d.actionType = "move";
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
        """;
        d.controllerAction = """
                @PostMapping("/ask")
                public Map<String, Object> ask(@RequestBody Map<String, String> body) {
                    return service.ask(body.get("question"));
                }
        """;
        d.actionRow = "| POST | `/api/faq/ask` | 提问匹配（body `{\"question\":\"如何退货\"}`；未命中返回兜底话术） |\n";
        d.actionDoc = """
                ### 提问匹配（Mock）

                ```bash
                curl -X POST http://localhost:8080/api/faq/ask \\
                  -H 'Content-Type: application/json' -d '{"question": "如何退货"}'
                ```

                响应 `200`：

                ```json
                { "matched": true, "faqId": 1, "answer": "签收后 7 天内可在订单页申请退货。" }
                ```

                - 当前为字符串包含匹配 + 命中计数；生产替换为向量检索 + LLM 生成，并记录会话与转人工事件。
                """;
        d.extraSql = """
                -- 扩展练习：会话与消息（本脚手架后端未写入，留作实战任务）
                CREATE TABLE conversation (
                    id BIGSERIAL PRIMARY KEY,
                    user_question VARCHAR(500) NOT NULL,
                    matched_faq_id BIGINT NULL REFERENCES faq_entry(id),
                    handoff BOOLEAN NOT NULL DEFAULT FALSE,
                    created_at TIMESTAMP NOT NULL DEFAULT NOW()
                );
                """;
        d.seedRows = """
                ('如何退货', '签收后 7 天内可在订单页申请退货。', 0),
                ('运费怎么算', '满 99 元包邮，不满收取 8 元运费。', 0),
                ('发票如何开具', '订单完成后可在订单详情页申请电子发票。', 0)
                """;
        d.notes = """
                - 把包含匹配替换为向量检索（Embedding + 相似度阈值）。
                - 记录 `conversation`，未命中自动转人工。
                - 答案引用 FAQ 来源，避免幻觉。
                """;
        d.actionLabel = "FAQ 匹配"; d.actionType = "ask";
        return d;
    }

    private static Domain o2o() {
        Domain d = new Domain("o2o", "外卖订单履约", "Order", "orders", "orders", List.of(
                new Field("customerName", "String", "nullable = false, length = 64",
                        "VARCHAR(64) NOT NULL", "\"张三\"", "顾客", true, true),
                new Field("totalCents", "Long", "nullable = false",
                        "BIGINT NOT NULL DEFAULT 0", "3500", "金额（分）", true, false),
                new Field("status", "String", "nullable = false, length = 16",
                        "VARCHAR(16) NOT NULL DEFAULT 'CREATED'", "\"CREATED\"", "状态", false, false)));
        d.createExtras = """
                if (e.getTotalCents() == null) e.setTotalCents(0L);
                e.setStatus("CREATED");
        """;
        d.serviceAction = """
                private static final List<String> FLOW = List.of("CREATED", "PAID", "DELIVERING", "DONE");

                /** 推进订单状态：CREATED -> PAID -> DELIVERING -> DONE；支付为 Mock。 */
                @Transactional
                public Order advance(Long id) {
                    Order o = get(id);
                    int i = FLOW.indexOf(o.getStatus());
                    if (i < 0 || i == FLOW.size() - 1) {
                        throw new IllegalStateException("当前状态不可推进: " + o.getStatus());
                    }
                    o.setStatus(FLOW.get(i + 1));
                    return repo.save(o);
                }
        """;
        d.controllerAction = """
                @PostMapping("/{id}/advance")
                public Order advance(@PathVariable Long id) {
                    return service.advance(id);
                }
        """;
        d.actionRow = "| POST | `/api/orders/{id}/advance` | 推进状态 CREATED→PAID→DELIVERING→DONE（终态再推进 409） |\n";
        d.actionDoc = """
                ### 推进订单状态（支付 Mock）

                ```bash
                curl -X POST http://localhost:8080/api/orders/1/advance
                ```

                - 状态机：`CREATED -> PAID -> DELIVERING -> DONE`；终态再推进返回 `409`。
                - 支付 / 骑手调度均为 Mock；生产接入前须标「待核实」并加回调验签与状态幂等。
                """;
        d.extraSql = """
                -- 扩展练习：订单明细（本脚手架后端未写入，留作实战任务）
                CREATE TABLE order_item (
                    id BIGSERIAL PRIMARY KEY,
                    order_id BIGINT NOT NULL REFERENCES orders(id),
                    dish_name VARCHAR(120) NOT NULL,
                    qty INT NOT NULL DEFAULT 1,
                    price_cents BIGINT NOT NULL DEFAULT 0
                );
                """;
        d.seedRows = """
                ('张三', 3500, 'CREATED'),
                ('李四', 5800, 'PAID'),
                ('王五', 2200, 'DELIVERING')
                """;
        d.notes = """
                - 增加 `order_item` 明细并校验总额一致。
                - 取消 / 退款分支与状态机幂等。
                - 支付回调验签（当前为 Mock，接入前标「待核实」）。
                """;
        d.actionLabel = "订单状态推进"; d.actionType = "advance";
        return d;
    }

    private static Domain crm() {
        Domain d = new Domain("crm", "CRM 线索转化", "Lead", "lead", "leads", List.of(
                new Field("name", "String", "nullable = false, length = 64",
                        "VARCHAR(64) NOT NULL", "\"王小明\"", "姓名", true, true),
                new Field("phone", "String", "nullable = false, length = 32",
                        "VARCHAR(32) NOT NULL", "\"13800000001\"", "电话", true, true),
                new Field("stage", "String", "nullable = false, length = 16",
                        "VARCHAR(16) NOT NULL DEFAULT 'NEW'", "\"NEW\"", "阶段", false, false),
                new Field("note", "String", "length = 500",
                        "VARCHAR(500) NULL", "\"来自官网表单\"", "备注", true, false)));
        d.createExtras = """
                e.setStage("NEW");
        """;
        d.serviceAction = """
                private static final List<String> FLOW = List.of("NEW", "CONTACTED", "QUALIFIED", "WON");

                /** 推进线索阶段：NEW -> CONTACTED -> QUALIFIED -> WON。 */
                @Transactional
                public Lead advance(Long id) {
                    Lead l = get(id);
                    int i = FLOW.indexOf(l.getStage());
                    if (i < 0 || i == FLOW.size() - 1) {
                        throw new IllegalStateException("当前阶段不可推进: " + l.getStage());
                    }
                    l.setStage(FLOW.get(i + 1));
                    return repo.save(l);
                }
        """;
        d.controllerAction = """
                @PostMapping("/{id}/advance")
                public Lead advance(@PathVariable Long id) {
                    return service.advance(id);
                }
        """;
        d.actionRow = "| POST | `/api/leads/{id}/advance` | 推进阶段 NEW→CONTACTED→QUALIFIED→WON（终态再推进 409） |\n";
        d.actionDoc = """
                ### 推进线索阶段

                ```bash
                curl -X POST http://localhost:8080/api/leads/1/advance
                ```

                - 阶段机：`NEW -> CONTACTED -> QUALIFIED -> WON`；终态再推进返回 `409`。
                - 生产化：增加 `LOST` 分支与跟进记录表，按角色控制推进权限。
                """;
        d.extraSql = """
                -- 扩展练习：跟进记录（本脚手架后端未写入，留作实战任务）
                CREATE TABLE follow_up (
                    id BIGSERIAL PRIMARY KEY,
                    lead_id BIGINT NOT NULL REFERENCES lead(id),
                    content VARCHAR(500) NOT NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT NOW()
                );
                """;
        d.seedRows = """
                ('王小明', '13800000001', 'NEW', '来自官网表单'),
                ('刘倩', '13800000002', 'CONTACTED', '已电话沟通'),
                ('陈晨', '13800000003', 'QUALIFIED', '预算已确认')
                """;
        d.notes = """
                - 增加 `LOST` 分支与丢单原因。
                - `follow_up` 跟进记录与下次联系提醒。
                - 线索去重（手机号唯一）与分配规则。
                """;
        d.actionLabel = "线索阶段推进"; d.actionType = "advance";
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

    private void backend(Map<String, String> out, Domain d) {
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
        out.put("apps/web/src/api.ts", API_TS);
        out.put("apps/web/src/App.vue", appVue(camp, d));
    }

    private static String appVue(ProjectCampService.CampDetail camp, Domain d) {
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
""";
    // ---------------------------------------------------------------- 数据库 / 文档生成

    private static String initSql(Domain d) {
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

                - 本脚手架为教学草稿：无鉴权、无分页；生产化清单见接口文档「扩展练习」
                - 支付 / 短信 / 三方物流 / LLM 等外部依赖均为 Mock，接入前标「待核实」
                - `docs/materials/` 内为营内物料原稿，可对照阅读
                """
                .replace("@@TITLE@@", campTitle(camp, d))
                .replace("@@SELECTION@@", sel.toString())
                .replace("@@STEPS@@", steps.toString());
    }

    private static String structure(ProjectCampService.CampDetail camp, Domain d, Set<String> kinds) {
        return "# " + campTitle(camp, d) + " · 工程结构\n\n" + structureBody(camp, d, kinds);
    }

    private static String structureBody(ProjectCampService.CampDetail camp, Domain d, Set<String> kinds) {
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