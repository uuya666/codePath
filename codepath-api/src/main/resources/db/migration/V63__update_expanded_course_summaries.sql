-- 三门展开为完整课程后，课程摘要仍是导学短课时期的文案，与新结构不符。
-- 摘要统一成「N 章 M 节：……」的格式，和其他已扩容课程保持一致。

UPDATE course SET summary = '8 章 20 节：从 IoC 容器与依赖注入讲到请求链路、参数绑定与校验、统一响应与全局异常，再到过滤器与拦截器、事务边界、配置隔离、MockMvc 测试与优雅停机'
WHERE slug = 'spring-web-basics';

UPDATE course SET summary = '8 章 20 节：从 SELECT 与 JOIN 讲到建表约束、索引取舍、实体映射与 N+1，再到分页与投影、flush 时机与锁、批量写入、版本化迁移与慢查询定位'
WHERE slug = 'sql-jpa-basics';

UPDATE course SET summary = '8 章 20 节：从数据结构与 key 设计讲到 Cache-Aside 读写、穿透击穿雪崩、TTL 与双写一致性，再到分布式锁、限流与会话、持久化与集群、慢日志与内存淘汰'
WHERE slug = 'redis-cache-basics';
