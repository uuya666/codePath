-- 集训营可选物料包：接口文档 / 基础框架 / 前端 / 后端 / 数据库（可勾选获取）
-- 语法与 V81 一致：H2 MODE=MySQL / MySQL（BIGINT AUTO_INCREMENT；种子用 $$ 美元引号，H2 全模式支持）
CREATE TABLE IF NOT EXISTS project_camp_asset (
    id              BIGINT PRIMARY KEY AUTO_INCREMENT,
    camp_id         BIGINT NOT NULL REFERENCES project_camp(id) ON DELETE CASCADE,
    code            VARCHAR(40) NOT NULL,
    kind            VARCHAR(32) NOT NULL,
    title           VARCHAR(120) NOT NULL,
    summary         VARCHAR(500) NULL,
    content_md      TEXT NOT NULL,
    filename        VARCHAR(120) NOT NULL,
    sort_order      INT NOT NULL DEFAULT 0,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT uk_camp_asset_code UNIQUE (camp_id, code)
);

CREATE INDEX IF NOT EXISTS idx_camp_asset_camp ON project_camp_asset(camp_id, sort_order);

CREATE TABLE IF NOT EXISTS user_camp_asset_claim (
    user_id         BIGINT NOT NULL,
    asset_id        BIGINT NOT NULL REFERENCES project_camp_asset(id) ON DELETE CASCADE,
    claimed_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, asset_id)
);

-- 官方业务营：按 slug 幂等插入 5 类物料
-- ERP
INSERT INTO project_camp_asset (camp_id, code, kind, title, summary, content_md, filename, sort_order)
SELECT c.id, 'api-doc', 'API_DOC', 'OpenAPI 接口草案', '商品/单据/库存只读与写接口契约（Mock）',
$$# ERP 进销存 · 接口文档（草案）

> 示例数据均为虚构；支付/短信未接入，标「待核实」。

## 鉴权
- Header: `Authorization: Bearer <token>`
- 未授权统一 `401`

## 商品
| Method | Path | 说明 |
| --- | --- | --- |
| GET | `/api/products` | 分页列表 |
| POST | `/api/products` | 创建商品 |
| GET | `/api/products/{id}` | 详情 |

## 库存事务
| Method | Path | 说明 |
| --- | --- | --- |
| POST | `/api/inventory/inbound` | 入库 |
| POST | `/api/inventory/outbound` | 出库（幂等键 `Idempotency-Key`） |
| GET | `/api/inventory/balances` | 结存查询 |
$$, 'erp-api-doc.md', 10
FROM project_camp c WHERE c.slug = 'erp-inventory-camp'
AND NOT EXISTS (SELECT 1 FROM project_camp_asset a WHERE a.camp_id = c.id AND a.code = 'api-doc');

INSERT INTO project_camp_asset (camp_id, code, kind, title, summary, content_md, filename, sort_order)
SELECT c.id, 'framework', 'FRAMEWORK', 'Spring Boot 骨架说明', '模块划分与本地启动步骤',
$$# ERP · 基础框架

## 建议结构
```
erp-demo/
  apps/api/          # Spring Boot 3 + JDK 17
  apps/web/          # Vue3 管理端
  db/migrations/     # Flyway
  docs/openapi.yaml
```

## 本地启动
1. `docker compose up -d postgres`
2. `./mvnw -pl apps/api spring-boot:run`
3. `pnpm --filter web dev`

支付/短信默认 Mock。
$$, 'erp-framework.md', 20
FROM project_camp c WHERE c.slug = 'erp-inventory-camp'
AND NOT EXISTS (SELECT 1 FROM project_camp_asset a WHERE a.camp_id = c.id AND a.code = 'framework');

INSERT INTO project_camp_asset (camp_id, code, kind, title, summary, content_md, filename, sort_order)
SELECT c.id, 'frontend', 'FRONTEND', '前端表单样例', '商品列表与入库表单 Vue 片段',
$$# ERP · 前端样例

```vue
<script setup lang="ts">
import { ref, onMounted } from 'vue'
const rows = ref<any[]>([])
async function load() {
  const r = await fetch('/api/products')
  rows.value = await r.json()
}
onMounted(load)
</script>
<template>
  <table>
    <tr v-for="p in rows" :key="p.id"><td>{{ p.sku }}</td><td>{{ p.name }}</td></tr>
  </table>
</template>
```
$$, 'erp-frontend.md', 30
FROM project_camp c WHERE c.slug = 'erp-inventory-camp'
AND NOT EXISTS (SELECT 1 FROM project_camp_asset a WHERE a.camp_id = c.id AND a.code = 'frontend');

INSERT INTO project_camp_asset (camp_id, code, kind, title, summary, content_md, filename, sort_order)
SELECT c.id, 'backend', 'BACKEND', '后端领域代码骨架', 'Product / InventoryService 示意',
$$# ERP · 后端骨架

```java
@Service
public class InventoryService {
  public void inbound(InboundCmd cmd) {
    // TODO: 校验商品存在 → 写库存流水 → 更新结存
  }
  public void outbound(OutboundCmd cmd) {
    // TODO: 幂等键去重 → 校验可用量 → 扣减
  }
}
```
$$, 'erp-backend.md', 40
FROM project_camp c WHERE c.slug = 'erp-inventory-camp'
AND NOT EXISTS (SELECT 1 FROM project_camp_asset a WHERE a.camp_id = c.id AND a.code = 'backend');

INSERT INTO project_camp_asset (camp_id, code, kind, title, summary, content_md, filename, sort_order)
SELECT c.id, 'database', 'DATABASE', '数据库 DDL', '商品与库存流水表',
$$# ERP · 数据库

```sql
CREATE TABLE product (
  id BIGSERIAL PRIMARY KEY,
  sku VARCHAR(64) UNIQUE NOT NULL,
  name VARCHAR(120) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE inventory_txn (
  id BIGSERIAL PRIMARY KEY,
  product_id BIGINT NOT NULL REFERENCES product(id),
  qty INT NOT NULL,
  txn_type VARCHAR(16) NOT NULL, -- IN / OUT
  idempotency_key VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE UNIQUE INDEX uk_inv_idem ON inventory_txn(idempotency_key) WHERE idempotency_key IS NOT NULL;
```
$$, 'erp-database.sql.md', 50
FROM project_camp c WHERE c.slug = 'erp-inventory-camp'
AND NOT EXISTS (SELECT 1 FROM project_camp_asset a WHERE a.camp_id = c.id AND a.code = 'database');

-- WMS（简版同源模板，标题按营）
INSERT INTO project_camp_asset (camp_id, code, kind, title, summary, content_md, filename, sort_order)
SELECT c.id, v.code, v.kind, v.title, v.summary, v.content_md, v.filename, v.sort_order
FROM project_camp c
CROSS JOIN (VALUES
  ('api-doc','API_DOC','WMS 接口草案','入库/上架/拣货/出库 API','# WMS · 接口\n\n| Method | Path | 说明 |\n| --- | --- | --- |\n| POST | `/api/wms/inbound` | 到货入库 |\n| POST | `/api/wms/putaway` | 上架 |\n| POST | `/api/wms/pick` | 拣货 |\n| POST | `/api/wms/ship` | 出库 |\n','wms-api-doc.md',10),
  ('framework','FRAMEWORK','WMS 框架说明','仓配模块与 MQ 通知','# WMS · 框架\n\n建议模块：`inbound` / `inventory` / `outbound` / `notify`。\n异步通知用 MQ Mock。\n','wms-framework.md',20),
  ('frontend','FRONTEND','WMS 前端样例','拣货任务看板片段','# WMS · 前端\n\n```vue\n<template><div v-for="t in tasks" :key="t.id">{{ t.bin }} · {{ t.qty }}</div></template>\n```\n','wms-frontend.md',30),
  ('backend','BACKEND','WMS 后端骨架','PutawayService 示意','# WMS · 后端\n\n```java\npublic void putaway(PutawayCmd cmd) { /* 校验库位 → 写库存 → 发通知 */ }\n```\n','wms-backend.md',40),
  ('database','DATABASE','WMS DDL','库位与库存热点表','# WMS · DDL\n\n```sql\nCREATE TABLE bin_location(id BIGSERIAL PRIMARY KEY, code VARCHAR(32) UNIQUE);\nCREATE TABLE stock_balance(bin_id BIGINT, sku VARCHAR(64), qty INT, PRIMARY KEY(bin_id, sku));\n```\n','wms-database.sql.md',50)
) AS v(code, kind, title, summary, content_md, filename, sort_order)
WHERE c.slug = 'wms-fulfillment-camp'
AND NOT EXISTS (SELECT 1 FROM project_camp_asset a WHERE a.camp_id = c.id AND a.code = v.code);

-- AI 客服
INSERT INTO project_camp_asset (camp_id, code, kind, title, summary, content_md, filename, sort_order)
SELECT c.id, v.code, v.kind, v.title, v.summary, v.content_md, v.filename, v.sort_order
FROM project_camp c
CROSS JOIN (VALUES
  ('api-doc','API_DOC','客服 API 草案','会话/检索/SSE 流式','# AI 客服 · 接口\n\n| Method | Path | 说明 |\n| --- | --- | --- |\n| POST | `/api/cs/sessions` | 开会话 |\n| POST | `/api/cs/sessions/{id}/ask` | 提问（可 SSE） |\n| GET | `/api/cs/kb/search` | RAG 检索 |\n','ai-cs-api-doc.md',10),
  ('framework','FRAMEWORK','客服框架','Prompt → RAG → SSE → 护栏','# AI 客服 · 框架\n\n链路：意图识别 → 知识检索 → 流式生成 → 安全护栏。模型密钥走环境变量。\n','ai-cs-framework.md',20),
  ('frontend','FRONTEND','SSE 前端样例','EventSource / fetch stream','# AI 客服 · 前端\n\n```ts\nconst es = new EventSource(`/api/cs/sessions/${id}/events`)\nes.onmessage = (e) => append(e.data)\n```\n','ai-cs-frontend.md',30),
  ('backend','BACKEND','客服后端骨架','AskService + 护栏','# AI 客服 · 后端\n\n```java\npublic Flux<String> ask(long sessionId, String q) { return rag.stream(q).map(guard::filter); }\n```\n','ai-cs-backend.md',40),
  ('database','DATABASE','客服 DDL','会话与知识片段','# AI 客服 · DDL\n\n```sql\nCREATE TABLE cs_session(id BIGSERIAL PRIMARY KEY, user_id BIGINT, created_at TIMESTAMP);\nCREATE TABLE kb_chunk(id BIGSERIAL PRIMARY KEY, title VARCHAR(120), body TEXT);\n```\n','ai-cs-database.sql.md',50)
) AS v(code, kind, title, summary, content_md, filename, sort_order)
WHERE c.slug = 'ai-customer-service-camp'
AND NOT EXISTS (SELECT 1 FROM project_camp_asset a WHERE a.camp_id = c.id AND a.code = v.code);

-- 外卖
INSERT INTO project_camp_asset (camp_id, code, kind, title, summary, content_md, filename, sort_order)
SELECT c.id, v.code, v.kind, v.title, v.summary, v.content_md, v.filename, v.sort_order
FROM project_camp c
CROSS JOIN (VALUES
  ('api-doc','API_DOC','外卖履约 API','下单/支付回调/骑手派单','# 外卖 · 接口\n\n| Method | Path | 说明 |\n| --- | --- | --- |\n| POST | `/api/orders` | 下单 |\n| POST | `/api/orders/{id}/pay-callback` | 支付回调（幂等） |\n| POST | `/api/dispatch` | 派单 |\n','o2o-api-doc.md',10),
  ('framework','FRAMEWORK','外卖框架','订单状态机 + MQ','# 外卖 · 框架\n\n状态：CREATED → PAID → DISPATCHED → DELIVERED。支付/短信 Mock。\n','o2o-framework.md',20),
  ('frontend','FRONTEND','C 端下单页样例','购物车与下单','# 外卖 · 前端\n\n```vue\n<button @click="placeOrder">提交订单</button>\n```\n','o2o-frontend.md',30),
  ('backend','BACKEND','订单状态机骨架','OrderFSM','# 外卖 · 后端\n\n```java\npublic void onPaid(String orderId, String idemKey) { /* 幂等 → PAID → 发派单消息 */ }\n```\n','o2o-backend.md',40),
  ('database','DATABASE','外卖 DDL','订单与派单','# 外卖 · DDL\n\n```sql\nCREATE TABLE food_order(id BIGSERIAL PRIMARY KEY, status VARCHAR(16), pay_idem VARCHAR(64) UNIQUE);\nCREATE TABLE dispatch_ticket(id BIGSERIAL PRIMARY KEY, order_id BIGINT, rider_id BIGINT);\n```\n','o2o-database.sql.md',50)
) AS v(code, kind, title, summary, content_md, filename, sort_order)
WHERE c.slug = 'food-delivery-camp'
AND NOT EXISTS (SELECT 1 FROM project_camp_asset a WHERE a.camp_id = c.id AND a.code = v.code);

-- CRM
INSERT INTO project_camp_asset (camp_id, code, kind, title, summary, content_md, filename, sort_order)
SELECT c.id, v.code, v.kind, v.title, v.summary, v.content_md, v.filename, v.sort_order
FROM project_camp c
CROSS JOIN (VALUES
  ('api-doc','API_DOC','CRM API 草案','线索/跟进/权限','# CRM · 接口\n\n| Method | Path | 说明 |\n| --- | --- | --- |\n| GET | `/api/leads` | 线索列表（按负责人隔离） |\n| POST | `/api/leads` | 录入线索 |\n| POST | `/api/leads/{id}/followups` | 跟进 |\n','crm-api-doc.md',10),
  ('framework','FRAMEWORK','CRM 框架','ToB 销售数字化模块','# CRM · 框架\n\n模块：`lead` / `followup` / `rbac`。默认拒绝越权。\n','crm-framework.md',20),
  ('frontend','FRONTEND','线索表单样例','录入与状态流转','# CRM · 前端\n\n```vue\n<form @submit.prevent="createLead">...</form>\n```\n','crm-frontend.md',30),
  ('backend','BACKEND','CRM 后端骨架','LeadService','# CRM · 后端\n\n```java\npublic Lead create(Long ownerId, CreateLeadCmd cmd) { /* 校验 → 落库 → 审计 */ }\n```\n','crm-backend.md',40),
  ('database','DATABASE','CRM DDL','线索与跟进','# CRM · DDL\n\n```sql\nCREATE TABLE crm_lead(id BIGSERIAL PRIMARY KEY, owner_user_id BIGINT NOT NULL, status VARCHAR(16));\nCREATE TABLE crm_followup(id BIGSERIAL PRIMARY KEY, lead_id BIGINT, note TEXT, created_at TIMESTAMP);\n```\n','crm-database.sql.md',50)
) AS v(code, kind, title, summary, content_md, filename, sort_order)
WHERE c.slug = 'crm-lead-camp'
AND NOT EXISTS (SELECT 1 FROM project_camp_asset a WHERE a.camp_id = c.id AND a.code = v.code);
