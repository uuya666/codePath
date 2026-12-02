-- 项目集训营按真实业务场景重构：下线算法热身官方营，发布 ERP / WMS / AI 客服 / 外卖 / CRM 五条业务线。
-- 任务以现有课程章节为主、演示题为辅；guide_md 用业务语境解释为何做该任务。

-- ① 下线旧官方入门/算法营（个人 AI 营不动）
UPDATE project_camp
SET status = 'ARCHIVED', updated_at = CURRENT_TIMESTAMP
WHERE owner_user_id IS NULL
  AND slug IN ('intro-coding-camp', 'loop-rules-camp', 'java-backend-project-camp')
  AND status = 'PUBLISHED';

-- ========== 辅助：幂等插入营 / 阶段 / 任务 ==========
-- （下列全部用 WHERE NOT EXISTS，可重复执行）

-- ② ERP 进销存
INSERT INTO project_camp (slug, title, summary, difficulty, category, estimated_hours, sort_order, status, source)
SELECT 'erp-inventory-camp', 'ERP 进销存实战营',
       '按真实 ERP 链路拆模块：主数据 → 单据与库存事务 → 开放接口与鉴权 → 复盘可写进简历的项目表达。',
       'MEDIUM', 'erp', 14, 10, 'PUBLISHED', 'SEED'
WHERE NOT EXISTS (SELECT 1 FROM project_camp WHERE slug = 'erp-inventory-camp');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '主数据与查询', '商品/客户主数据建模与查询习惯', 1
FROM project_camp c WHERE c.slug = 'erp-inventory-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '主数据与查询');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '单据与库存事务', '入库出库单据、事务边界与并发坑', 2
FROM project_camp c WHERE c.slug = 'erp-inventory-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '单据与库存事务');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '开放接口与权限', '对上游 OMS / 下游财务暴露 REST 契约', 3
FROM project_camp c WHERE c.slug = 'erp-inventory-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '开放接口与权限');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '项目复盘', '整理模块边界与可面试讲述点', 4
FROM project_camp c WHERE c.slug = 'erp-inventory-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '项目复盘');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：SQL 条件查询', 'LESSON', 'sql-jpa-basics', 'sql-select-where',
       'ERP 主数据列表页几乎全是 WHERE + 分页；对照「物料/客户」筛选项思考索引字段。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'erp-inventory-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'sql-select-where');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：JOIN 与关联查询', 'LESSON', 'sql-jpa-basics', 'sql-join-types',
       '进销存常见「单据头 + 明细」关联；想清楚一对多何时拆查询。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'erp-inventory-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'sql-join-types');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '演算：订单行金额汇总', 'PROBLEM', 'sum-two-numbers',
       '业务映射：单价 × 数量可拆成两次读入后求和；先练输入输出闭环，再对照真实金额字段精度。', TRUE, 3
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'erp-inventory-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'sum-two-numbers');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：JPA 事务与 flush', 'LESSON', 'sql-jpa-basics', 'jpa-transaction-flush',
       '库存扣减必须进同一事务；理解 flush 时机避免「读到未提交库存」。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'erp-inventory-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'jpa-transaction-flush');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：Spring 事务坑', 'LESSON', 'java-backend-basics', 'spring-transaction-pitfalls',
       '自调用导致事务失效是进销存里最常见的线上事故来源之一。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'erp-inventory-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'spring-transaction-pitfalls');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '演算：可用库存取较大值', 'PROBLEM', 'max-of-two',
       '业务映射：比较「账面库存」与「可分配库存」取可用量；关注边界相等。', TRUE, 3
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'erp-inventory-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'max-of-two');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：HTTP 方法与状态码', 'LESSON', 'http-rest-basics', 'http-methods-status',
       '采购单创建用 POST、审核用幂等 PUT/PATCH；错误码要能被上游重试策略识别。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'erp-inventory-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'http-methods-status');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：Bearer 鉴权', 'LESSON', 'api-auth-basics', 'bearer-token-basics',
       '开放给财务/电商的 API 必须鉴权；区分服务账号与操作员令牌。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'erp-inventory-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'bearer-token-basics');

INSERT INTO project_camp_task (stage_id, title, task_type, guide_md, required_flag, sort_order)
SELECT s.id, '复盘：画一张进销存模块图', 'GUIDE',
       '画出：主数据、采购入库、销售出库、库存台账、开放 API；标注事务边界与鉴权点。勿编造上线数据。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'erp-inventory-camp' AND s.sort_order = 4
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '复盘：画一张进销存模块图');

-- ③ WMS 仓储履约
INSERT INTO project_camp (slug, title, summary, difficulty, category, estimated_hours, sort_order, status, source)
SELECT 'wms-fulfillment-camp', 'WMS 仓储履约营',
       '围绕入库上架、拣货出库、库存热点与异步通知，串起缓存、消息队列与容器部署。',
       'MEDIUM', 'wms', 16, 20, 'PUBLISHED', 'SEED'
WHERE NOT EXISTS (SELECT 1 FROM project_camp WHERE slug = 'wms-fulfillment-camp');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '库内规则与缓存', '库位/SKU 热点读与 Cache-Aside', 1
FROM project_camp c WHERE c.slug = 'wms-fulfillment-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '库内规则与缓存');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '异步履约通知', '出库完成、波次下发用消息解耦', 2
FROM project_camp c WHERE c.slug = 'wms-fulfillment-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '异步履约通知');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '部署与可观测', '仓内服务如何上容器、如何排障', 3
FROM project_camp c WHERE c.slug = 'wms-fulfillment-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '部署与可观测');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '项目复盘', '整理高峰时段的容量与幂等策略', 4
FROM project_camp c WHERE c.slug = 'wms-fulfillment-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '项目复盘');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：Redis 适用场景', 'LESSON', 'redis-cache-basics', 'redis-what-and-when',
       'WMS 的库位库存、波次任务列表哪些适合缓存，哪些必须落库。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'wms-fulfillment-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'redis-what-and-when');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：Cache-Aside', 'LESSON', 'redis-cache-basics', 'cache-aside-pattern',
       '拣货路径查询：读缓存 miss → 查库 → 回填；更新库存时如何失效。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'wms-fulfillment-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'cache-aside-pattern');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '演算：库位编码位数', 'PROBLEM', 'count-digits',
       '业务映射：统计库位编码位数做校验；真实系统里常配合正则与校验位。', TRUE, 3
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'wms-fulfillment-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'count-digits');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：为什么要异步', 'LESSON', 'mq-basics', 'mq-why-async',
       '出库完成通知 OMS、打印面单：同步 RPC 打满仓内高峰，MQ 削峰。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'wms-fulfillment-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'mq-why-async');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：幂等消费', 'LESSON', 'mq-basics', 'mq-idempotent-consume',
       '波次下发可能重复投递；消费端如何用业务单号去重。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'wms-fulfillment-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'mq-idempotent-consume');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '演算：FizzBuzz 规则引擎热身', 'PROBLEM', 'fizzbuzz-n',
       '业务映射：仓内标签规则（易碎/冷链/超重）常是一串 if-规则；用 FizzBuzz 练分支组合。', TRUE, 3
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'wms-fulfillment-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'fizzbuzz-n');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：镜像与容器', 'LESSON', 'docker-deploy-basics', 'image-and-container',
       'WMS 边缘仓常容器化部署；理解镜像分层与配置外置。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'wms-fulfillment-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'image-and-container');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：日志指标链路', 'LESSON', 'observability-basics', 'logs-metrics-traces',
       '拣货 PDA 超时：用 traceId 把网关 → WMS → 设备侧串起来。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'wms-fulfillment-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'logs-metrics-traces');

INSERT INTO project_camp_task (stage_id, title, task_type, guide_md, required_flag, sort_order)
SELECT s.id, '复盘：高峰出库容量清单', 'GUIDE',
       '列出：缓存 Key、MQ Topic、幂等键、监控指标；写清「重复消费会发生什么」。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'wms-fulfillment-camp' AND s.sort_order = 4
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '复盘：高峰出库容量清单');

-- ④ AI 智能客服
INSERT INTO project_camp (slug, title, summary, difficulty, category, estimated_hours, sort_order, status, source)
SELECT 'ai-customer-service-camp', 'AI 智能客服实战营',
       '按客服台真实链路：提示词与意图 → RAG 知识库 → SSE 流式回复 → 评测与安全护栏。',
       'MEDIUM', 'ai-service', 12, 30, 'PUBLISHED', 'SEED'
WHERE NOT EXISTS (SELECT 1 FROM project_camp WHERE slug = 'ai-customer-service-camp');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '意图与提示词', '客服话术模板与失败模式', 1
FROM project_camp c WHERE c.slug = 'ai-customer-service-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '意图与提示词');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '知识库 RAG', '工单/FAQ 检索增强生成', 2
FROM project_camp c WHERE c.slug = 'ai-customer-service-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '知识库 RAG');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '流式回复与护栏', 'SSE 推送 + 安全评测', 3
FROM project_camp c WHERE c.slug = 'ai-customer-service-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '流式回复与护栏');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '项目复盘', '整理可演示的客服 Demo 叙事', 4
FROM project_camp c WHERE c.slug = 'ai-customer-service-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '项目复盘');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：提示词结构', 'LESSON', 'llm-prompt-basics', 'prompt-structure',
       '客服系统提示里要固定：角色、禁答范围、转人工条件。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'ai-customer-service-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'prompt-structure');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：提示失败模式', 'LESSON', 'llm-prompt-basics', 'prompt-failure-modes',
       '对照「乱承诺退款」「编造物流单号」等客服事故。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'ai-customer-service-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'prompt-failure-modes');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '演算：会话摘要反转热身', 'PROBLEM', 'reverse-string',
       '业务映射：调试时经常要对用户原句做规范化/反转预览；练字符串边界。', FALSE, 3
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'ai-customer-service-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.problem_slug = 'reverse-string');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：RAG 流水线', 'LESSON', 'rag-agent-basics', 'rag-pipeline',
       'FAQ / 商品说明 / 售后政策如何切块入库再检索。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'ai-customer-service-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'rag-pipeline');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：Agent 工具回路', 'LESSON', 'rag-agent-basics', 'agent-tool-loop',
       '查物流、建工单是工具调用；想清楚鉴权与超时。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'ai-customer-service-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'agent-tool-loop');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：SSE 事件格式', 'LESSON', 'sse-stream-basics', 'sse-event-format',
       '客服气泡逐字输出靠 SSE；约定 event/id/data。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'ai-customer-service-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'sse-event-format');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：SSE 断线重连', 'LESSON', 'sse-stream-basics', 'sse-reconnect',
       '弱网用户刷新会话：Last-Event-ID 与游标续传。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'ai-customer-service-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'sse-reconnect');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：Agent 护栏', 'LESSON', 'rag-agent-basics', 'agent-guardrails',
       '敏感信息脱敏、工具白名单、强制转人工策略。', TRUE, 3
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'ai-customer-service-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'agent-guardrails');

INSERT INTO project_camp_task (stage_id, title, task_type, guide_md, required_flag, sort_order)
SELECT s.id, '复盘：客服 Demo 讲述稿', 'GUIDE',
       '用 90 秒讲清：意图识别 → 检索 FAQ → 流式回答 → 转人工；标明评测集与禁答清单。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'ai-customer-service-camp' AND s.sort_order = 4
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '复盘：客服 Demo 讲述稿');

-- ⑤ 外卖订单履约
INSERT INTO project_camp (slug, title, summary, difficulty, category, estimated_hours, sort_order, status, source)
SELECT 'food-delivery-camp', '外卖订单履约营',
       '下单状态机、支付幂等、骑手调度消息、C 端联调与可观测，贴近外卖/到家业务。',
       'HARD', 'o2o', 18, 40, 'PUBLISHED', 'SEED'
WHERE NOT EXISTS (SELECT 1 FROM project_camp WHERE slug = 'food-delivery-camp');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '订单与接口契约', '下单/取消/状态流转的 REST 语义', 1
FROM project_camp c WHERE c.slug = 'food-delivery-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '订单与接口契约');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '支付幂等与消息', '回调重复、履约异步化', 2
FROM project_camp c WHERE c.slug = 'food-delivery-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '支付幂等与消息');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, 'C 端与观测', '前端状态页与全链路排障', 3
FROM project_camp c WHERE c.slug = 'food-delivery-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = 'C 端与观测');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '项目复盘', '整理高峰大促检查单', 4
FROM project_camp c WHERE c.slug = 'food-delivery-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '项目复盘');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：REST 错误契约', 'LESSON', 'http-rest-basics', 'rest-error-contract',
       '下单失败要可机读：库存不足 / 门店打烊 / 超出配送范围。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'food-delivery-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'rest-error-contract');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：Spring Web 请求入口', 'LESSON', 'spring-web-basics', 'spring-di-basics',
       '订单服务分层：Controller 只做协议，领域服务管状态机。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'food-delivery-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'spring-di-basics');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '演算：配送费取较大策略', 'PROBLEM', 'max-of-two',
       '业务映射：比较「距离计价」与「起步价」取应付配送费。', TRUE, 3
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'food-delivery-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '演算：配送费取较大策略');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：鉴权联调清单', 'LESSON', 'api-auth-basics', 'api-debug-checklist',
       '支付回调验签、开放平台 AppKey；联调清单逐项打勾。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'food-delivery-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'api-debug-checklist');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：MQ 幂等消费', 'LESSON', 'mq-basics', 'mq-idempotent-consume',
       '支付成功消息可能重复；履约侧用 orderId 做幂等。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'food-delivery-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'mq-idempotent-consume'
    AND t.title = '读：MQ 幂等消费');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：热点 Key', 'LESSON', 'redis-cache-basics', 'cache-hot-key',
       '爆款商家/红包库存是典型热点；结合限流与本地缓存。', TRUE, 3
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'food-delivery-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'cache-hot-key');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：SPA 状态概览', 'LESSON', 'frontend-web-basics', 'spa-state-overview',
       '订单状态页：待支付/制作中/配送中如何在前端建模。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'food-delivery-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'spa-state-overview');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：可观测三件套', 'LESSON', 'observability-basics', 'logs-metrics-traces',
       '用户投诉「骑手迟到」：从订单 ID 拉齐 trace 与指标。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'food-delivery-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '读：可观测三件套');

INSERT INTO project_camp_task (stage_id, title, task_type, guide_md, required_flag, sort_order)
SELECT s.id, '复盘：大促值班检查单', 'GUIDE',
       '写出：状态机图、幂等键、降级开关、监控告警；标注不可编造的业务数字。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'food-delivery-camp' AND s.sort_order = 4
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '复盘：大促值班检查单');

-- ⑥ CRM 线索转化（轻量）
INSERT INTO project_camp (slug, title, summary, difficulty, category, estimated_hours, sort_order, status, source)
SELECT 'crm-lead-camp', 'CRM 线索转化营',
       '线索录入、跟进状态、权限隔离与前端表单，覆盖 ToB 销售数字化常见模块。',
       'EASY', 'crm', 10, 50, 'PUBLISHED', 'SEED'
WHERE NOT EXISTS (SELECT 1 FROM project_camp WHERE slug = 'crm-lead-camp');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '线索数据与权限', '字段建模与接口鉴权', 1
FROM project_camp c WHERE c.slug = 'crm-lead-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '线索数据与权限');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '跟进与前端表单', '列表筛选与表单可达性', 2
FROM project_camp c WHERE c.slug = 'crm-lead-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '跟进与前端表单');

INSERT INTO project_camp_stage (camp_id, title, summary, sort_order)
SELECT c.id, '项目复盘', '整理销售漏斗讲述点', 3
FROM project_camp c WHERE c.slug = 'crm-lead-camp'
  AND NOT EXISTS (SELECT 1 FROM project_camp_stage s WHERE s.camp_id = c.id AND s.title = '项目复盘');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：实体映射', 'LESSON', 'sql-jpa-basics', 'jpa-entity-mapping',
       '线索/商机/联系人三表如何映射；避免过度宽表。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'crm-lead-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'jpa-entity-mapping');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：Bearer 鉴权', 'LESSON', 'api-auth-basics', 'bearer-token-basics',
       '销售只能看自己的线索：令牌里的租户/用户声明如何落到查询。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'crm-lead-camp' AND s.sort_order = 1
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '读：Bearer 鉴权'
    AND t.course_slug = 'api-auth-basics');

INSERT INTO project_camp_task (stage_id, title, task_type, course_slug, lesson_slug, guide_md, required_flag, sort_order)
SELECT s.id, '读：页面基础结构', 'LESSON', 'frontend-web-basics', 'html-css-js-overview',
       '线索列表 + 详情抽屉的信息架构。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'crm-lead-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.lesson_slug = 'html-css-js-overview');

INSERT INTO project_camp_task (stage_id, title, task_type, problem_slug, guide_md, required_flag, sort_order)
SELECT s.id, '演算：跟进次数统计热身', 'PROBLEM', 'count-digits',
       '业务映射：统计跟进次数/线索编号位数；后续可换成真实聚合查询。', TRUE, 2
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'crm-lead-camp' AND s.sort_order = 2
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '演算：跟进次数统计热身');

INSERT INTO project_camp_task (stage_id, title, task_type, guide_md, required_flag, sort_order)
SELECT s.id, '复盘：销售漏斗一页纸', 'GUIDE',
       '画出 线索→商机→赢单；标出权限、必填字段与关键 SLA。', TRUE, 1
FROM project_camp_stage s JOIN project_camp c ON c.id = s.camp_id
WHERE c.slug = 'crm-lead-camp' AND s.sort_order = 3
  AND NOT EXISTS (SELECT 1 FROM project_camp_task t WHERE t.stage_id = s.id AND t.title = '复盘：销售漏斗一页纸');
