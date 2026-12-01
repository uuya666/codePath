-- 测试与质量三门课展开为完整课程（V70–V72）后，课程摘要仍是导学短课时期的文案。
-- 统一成「N 章 M 节：……」的格式，与其他已扩容课程保持一致。

UPDATE course SET summary = '8 章 20 节：从测试金字塔讲到 JUnit 5 断言与参数化、边界与等价类、生命周期与隔离、可测性改造（时钟与随机注入）、命名与嵌套组织、覆盖率与 flaky 治理、标签分组与报告定位'
WHERE slug = 'junit-basics';

UPDATE course SET summary = '8 章 20 节：从替身谱系（Dummy/Stub/Spy/Mock/Fake）讲到 Mockito 打桩与验证、参数匹配器陷阱、HTTP 与数据库替身、过度 mock 与重构成本、内存仓储、契约测试与消费者驱动契约'
WHERE slug = 'test-doubles-basics';

UPDATE course SET summary = '8 章 20 节：从集成与单元的分界讲到切片测试、@SpringBootTest 上下文成本、Testcontainers 与迁移验证、事务回滚与隔离级别、MockMvc 契约断言、E2E 关键路径与稳定性、异步与消息测试、分层流水线'
WHERE slug = 'integration-e2e-basics';
