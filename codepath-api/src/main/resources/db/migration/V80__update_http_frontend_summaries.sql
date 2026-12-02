-- 接口与前端四门课展开为完整课程（V75–V78）后，课程摘要仍是导学短课时期的文案。
-- 统一成「8 章 20 节：……」的格式，与其他已扩容课程保持一致。

UPDATE course SET summary = '8 章 20 节：从方法与状态码的语义（安全/幂等/可缓存）讲到头部与连接复用、资源与路径设计、幂等键与重试、JSON 契约与分页、错误契约与 4xx/5xx 边界、缓存头与 CORS、curl 复现与链路 ID、OpenAPI 契约比对、超时退避与网关限流'
WHERE slug = 'http-rest-basics';

UPDATE course SET summary = '8 章 20 节：从威胁模型与认证/授权边界讲到会话与令牌的取舍、Bearer Token、JWT 三段结构与签名校验、claims 与过期策略、OAuth2 授权码与 PKCE、OIDC 身份层、Cookie 属性与集群会话、RBAC 与 ABAC、密钥轮换、令牌吊销、401/403 排障与上线安全清单'
WHERE slug = 'api-auth-basics';

UPDATE course SET summary = '8 章 20 节：从流式与轮询/WebSocket 的取舍讲到 SSE 事件格式与断线续传、心跳与代理超时、SseEmitter 与 WebFlux Flux、背压与慢消费者、EventSource 与 fetch 流解析、流式 UI 状态机、LLM 逐 token 输出与取消、网关缓冲、连接容量与上线清单'
WHERE slug = 'sse-stream-basics';

UPDATE course SET summary = '8 章 20 节：从 HTML/CSS/JS 三层职责讲到渲染流水线与脚本加载、DOM 与事件委托、语义化与表单、可访问性、盒模型与层叠、Flex/Grid 与响应式、DOM 操作与 fetch、SPA 状态与组件拆分、前端路由、构建与环境变量、类型与 lint、核心性能指标、加载与错误态、联调代理与部署缓存'
WHERE slug = 'frontend-web-basics';
