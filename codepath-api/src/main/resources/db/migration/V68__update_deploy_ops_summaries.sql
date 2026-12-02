-- 部署与运维四门课展开为完整课程（V64–V67）后，课程摘要仍是导学短课时期的文案。
-- 统一成「N 章 M 节：……」的格式，与其他已扩容课程保持一致。

UPDATE course SET summary = '8 章 20 节：从镜像分层与容器生命周期讲到多阶段构建、层缓存与安全基线，再到卷与网络、Compose 编排与健康检查、配置与密钥、镜像仓库与版本标签、日志排障、资源限制与滚动更新'
WHERE slug = 'docker-deploy-basics';

UPDATE course SET summary = '8 章 20 节：从提交信息与分支模型讲到变基合并、冲突解决与撤销回滚，再到 PR 评审、标签发布与钩子、流水线阶段与并行、缓存与产物、质量门禁、发布回滚与流水线安全'
WHERE slug = 'git-ci-basics';

UPDATE course SET summary = '8 章 20 节：从日志、指标、链路三件套讲到结构化日志与级别、指标类型与标签基数、span 与上下文传播、采样策略、traceId 关联、告警设计与 SLO、看板与故障排查、技术栈与成本取舍'
WHERE slug = 'observability-basics';

UPDATE course SET summary = '8 章 20 节：从削峰解耦讲到三种投递语义与消费幂等、顺序与分区键、生产确认与本地消息表、重试与死信、消费积压、队列与主题模型、主流产品选型、事务消息与最终一致性'
WHERE slug = 'mq-basics';

-- PR 描述那一块本该是纯文本示例，生成时误标了 markdown（前端不认这个语言，会退化成无高亮）。
-- 清空语言标注，与其他纯文本代码块保持一致。
UPDATE content_block SET language = NULL
WHERE block_type = 'CODE'
  AND language = 'markdown'
  AND lesson_id = (SELECT l.id FROM lesson l JOIN course c ON c.id = l.course_id
                    WHERE c.slug = 'git-ci-basics' AND l.slug = 'pr-review-flow');
