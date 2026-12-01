-- 消息队列入门 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '异步与解耦'
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND title = '异步消息';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '异步与解耦', 1 FROM course co
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '异步与解耦');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND title = '异步与解耦' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '投递语义', 2 FROM course co
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '投递语义');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND title = '投递语义' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '可靠生产', 3 FROM course co
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '可靠生产');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND title = '可靠生产' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '可靠消费', 4 FROM course co
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '可靠消费');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND title = '可靠消费' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '消息模型', 5 FROM course co
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '消息模型');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND title = '消息模型' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '选型', 6 FROM course co
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '选型');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND title = '选型' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '运维', 7 FROM course co
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '运维');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND title = '运维' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '事务与一致性', 8 FROM course co
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '事务与一致性');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND title = '事务与一致性' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-why-async', '为什么用消息队列', 1,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步与解耦'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-why-async');
UPDATE lesson SET title = '为什么用消息队列', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步与解耦')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-why-async';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-decouple-peak', '削峰与解耦的边界', 2,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步与解耦'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-decouple-peak');
UPDATE lesson SET title = '削峰与解耦的边界', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步与解耦')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-decouple-peak';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-async-tradeoff', '异步带来的新问题', 3,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '异步与解耦'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-async-tradeoff');
UPDATE lesson SET title = '异步带来的新问题', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '异步与解耦')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-async-tradeoff';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-delivery-semantics', '三种投递语义', 1,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '投递语义'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-delivery-semantics');
UPDATE lesson SET title = '三种投递语义', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '投递语义')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-delivery-semantics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-idempotent-consume', '消费幂等', 2,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '投递语义'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-idempotent-consume');
UPDATE lesson SET title = '消费幂等', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '投递语义')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-idempotent-consume';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-message-order', '顺序与乱序', 3,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '投递语义'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-message-order');
UPDATE lesson SET title = '顺序与乱序', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '投递语义')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-message-order';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-producer-confirm', '确保消息发出去', 1,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '可靠生产'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-producer-confirm');
UPDATE lesson SET title = '确保消息发出去', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '可靠生产')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-producer-confirm';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-outbox-pattern', '本地消息表', 2,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '可靠生产'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-outbox-pattern');
UPDATE lesson SET title = '本地消息表', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '可靠生产')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-outbox-pattern';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-ack-retry', '确认与重试', 1,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '可靠消费'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-ack-retry');
UPDATE lesson SET title = '确认与重试', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '可靠消费')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-ack-retry';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-dead-letter', '死信队列', 2,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '可靠消费'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-dead-letter');
UPDATE lesson SET title = '死信队列', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '可靠消费')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-dead-letter';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-backpressure', '消费能力与背压', 3,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '可靠消费'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-backpressure');
UPDATE lesson SET title = '消费能力与背压', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '可靠消费')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-backpressure';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-queue-vs-topic', '队列与主题', 1,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '消息模型'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-queue-vs-topic');
UPDATE lesson SET title = '队列与主题', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '消息模型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-queue-vs-topic';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-partition-key', '分区与键的设计', 2,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '消息模型'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-partition-key');
UPDATE lesson SET title = '分区与键的设计', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '消息模型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-partition-key';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-broadcast', '广播与多消费方', 3,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '消息模型'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-broadcast');
UPDATE lesson SET title = '广播与多消费方', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '消息模型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-broadcast';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-product-compare', '主流消息队列对比', 1,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '选型'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-product-compare');
UPDATE lesson SET title = '主流消息队列对比', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '选型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-product-compare';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-when-not-to-use', '什么情况下不该用', 2,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '选型'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-when-not-to-use');
UPDATE lesson SET title = '什么情况下不该用', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '选型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-when-not-to-use';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-lag-monitor', '积压监控', 1,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运维'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-lag-monitor');
UPDATE lesson SET title = '积压监控', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '运维')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-lag-monitor';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-capacity', '容量与集群', 2,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '运维'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-capacity');
UPDATE lesson SET title = '容量与集群', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '运维')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-capacity';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-transaction-message', '事务消息', 1,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '事务与一致性'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-transaction-message');
UPDATE lesson SET title = '事务消息', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '事务与一致性')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-transaction-message';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'mq-eventual-consistency', '最终一致性的落地', 2,
       'https://kafka.apache.org/documentation/', '演示内容·基于公开文档重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '事务与一致性'
WHERE co.slug = 'mq-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'mq-eventual-consistency');
UPDATE lesson SET title = '最终一致性的落地', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '事务与一致性')
WHERE course_id = (SELECT id FROM course WHERE slug = 'mq-basics') AND slug = 'mq-eventual-consistency';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '消息队列解决三个问题：削峰（把瞬时洪峰摊到更长的时间里处理）、解耦（发送方不需要知道谁在消费、有几个消费者）、异步（把不必让用户等的操作挪出请求链路）。代价也很明确：数据从「一个事务内强一致」变成「最终一致」，以及多了一套必须运维的中间件。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '消息队列解决三个问题：削峰（把瞬时洪峰摊到更长的时间里处理）、解耦（发送方不需要知道谁在消费、有几个消费者）、异步（把不必让用户等的操作挪出请求链路）。代价也很明确：数据从「一个事务内强一致」变成「最终一致」，以及多了一套必须运维的中间件。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 2, NULL, NULL,
       '判断要不要引入 MQ，问三个问题：这个操作用户必须等结果吗？下游挂了是否可以让当前请求成功？同一份数据是否有多个消费方？三个里有两个答「是」，就值得引入。只是「想快一点」而引入，往往换来的是消息丢失、重复消费、顺序错乱这一堆新问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '判断要不要引入 MQ，问三个问题：这个操作用户必须等结果吗？下游挂了是否可以让当前请求成功？同一份数据是否有多个消费方？三个里有两个答「是」，就值得引入。只是「想快一点」而引入，往往换来的是消息丢失、重复消费、顺序错乱这一堆新问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '同步调用与异步消息的差别',
       '// 同步：下单要等积分、短信、推荐全部完成
public Order create(CreateReq req) {
    Order order = orderRepo.save(build(req));
    pointService.add(order);        // 200ms
    smsService.send(order);         // 300ms，还可能超时
    recommendService.update(order); // 500ms
    return order;                   // 用户等了 1 秒
}

// 异步：只做必须同步的部分，其余发消息
public Order create(CreateReq req) {
    Order order = orderRepo.save(build(req));
    // 一次本地事务内写入订单 + 待发消息（outbox）
    outboxRepo.save(Event.of("order.created", order));
    return order;                   // 用户等 50ms
}

// 消费端各自处理，互不影响，失败可重试
@KafkaListener(topics = "order.created")
public void onCreated(OrderCreatedEvent e) {
    pointService.add(e.orderId());
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '同步调用与异步消息的差别', body_md = '// 同步：下单要等积分、短信、推荐全部完成
public Order create(CreateReq req) {
    Order order = orderRepo.save(build(req));
    pointService.add(order);        // 200ms
    smsService.send(order);         // 300ms，还可能超时
    recommendService.update(order); // 500ms
    return order;                   // 用户等了 1 秒
}

// 异步：只做必须同步的部分，其余发消息
public Order create(CreateReq req) {
    Order order = orderRepo.save(build(req));
    // 一次本地事务内写入订单 + 待发消息（outbox）
    outboxRepo.save(Event.of("order.created", order));
    return order;                   // 用户等 50ms
}

// 消费端各自处理，互不影响，失败可重试
@KafkaListener(topics = "order.created")
public void onCreated(OrderCreatedEvent e) {
    pointService.add(e.orderId());
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '三类收益与代价',
       '| 目标 | 收益 | 代价 |
| --- | --- | --- |
| 削峰 | 突发流量不打死下游 | 消息积压、延迟变大 |
| 解耦 | 新增消费方不改生产方 | 链路变长、排查变难 |
| 异步 | 接口响应快 | 结果最终一致、需处理失败 |
| 广播 | 一份数据多方消费 | 重复消费与幂等 |
| 缓冲 | 下游抖动不传导 | 需要监控积压 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三类收益与代价', body_md = '| 目标 | 收益 | 代价 |
| --- | --- | --- |
| 削峰 | 突发流量不打死下游 | 消息积压、延迟变大 |
| 解耦 | 新增消费方不改生产方 | 链路变长、排查变难 |
| 异步 | 接口响应快 | 结果最终一致、需处理失败 |
| 广播 | 一份数据多方消费 | 重复消费与幂等 |
| 缓冲 | 下游抖动不传导 | 需要监控积压 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '先想清楚「消息丢了会怎样」',
       '引入 MQ 前必须回答：这条消息丢了，业务能不能接受？能接受（比如浏览记录）就可以用「发完不管」的轻量方式；不能接受（比如扣款成功通知）就必须上确认机制、本地消息表或事务消息。很多事故的根源是「按能丢的方式发了一条不能丢的消息」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '先想清楚「消息丢了会怎样」', body_md = '引入 MQ 前必须回答：这条消息丢了，业务能不能接受？能接受（比如浏览记录）就可以用「发完不管」的轻量方式；不能接受（比如扣款成功通知）就必须上确认机制、本地消息表或事务消息。很多事故的根源是「按能丢的方式发了一条不能丢的消息」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-why-async') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '削峰的本质是「用队列当缓冲区，把生产速度和处理速度解耦」。它只在「消费能力足够、只是瞬时被打爆」时有效。如果平均流量就超过消费能力，队列只会一直涨，最后变成磁盘写满、消息全部堆积——那不是削峰，是把故障延后。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '削峰的本质是「用队列当缓冲区，把生产速度和处理速度解耦」。它只在「消费能力足够、只是瞬时被打爆」时有效。如果平均流量就超过消费能力，队列只会一直涨，最后变成磁盘写满、消息全部堆积——那不是削峰，是把故障延后。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '削峰场景的容量估算',
       '# 场景：秒杀峰值 5 万 QPS，持续 10 秒
# 消费能力：单实例 500 TPS，10 个实例 = 5000 TPS

# 积压量 = 峰值 * 持续 - 消费能力 * 持续
#        = 50000*10 - 5000*10 = 450000 条

# 消化时间 = 450000 / 5000 = 90 秒
# 结论：队列能扛住，但用户要等 90 秒才看到结果

# 如果业务要求 10 秒内出结果，就需要 45 个实例，或者
# 把非核心动作（发券、推送）从主链路摘出去单独消费

# 队列容量与保留策略必须能容纳这个积压量
# kafka: retention.bytes / retention.ms 按此设置', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '削峰场景的容量估算', body_md = '# 场景：秒杀峰值 5 万 QPS，持续 10 秒
# 消费能力：单实例 500 TPS，10 个实例 = 5000 TPS

# 积压量 = 峰值 * 持续 - 消费能力 * 持续
#        = 50000*10 - 5000*10 = 450000 条

# 消化时间 = 450000 / 5000 = 90 秒
# 结论：队列能扛住，但用户要等 90 秒才看到结果

# 如果业务要求 10 秒内出结果，就需要 45 个实例，或者
# 把非核心动作（发券、推送）从主链路摘出去单独消费

# 队列容量与保留策略必须能容纳这个积压量
# kafka: retention.bytes / retention.ms 按此设置'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '上面的估算里有个容易被忽略的点：积压是「消息条数」，但队列的容量限制通常是「字节数」或「时间」。450 万条消息如果每条 2KB，就是 9GB——很多默认配置的队列保留时间只有几天，积压量大的时候会开始丢消息。上线前必须把「峰值积压量」算出来，再对照队列的容量配置。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '上面的估算里有个容易被忽略的点：积压是「消息条数」，但队列的容量限制通常是「字节数」或「时间」。450 万条消息如果每条 2KB，就是 9GB——很多默认配置的队列保留时间只有几天，积压量大的时候会开始丢消息。上线前必须把「峰值积压量」算出来，再对照队列的容量配置。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '削峰 vs 解耦的关注点',
       '| 场景 | 关键指标 | 失败表现 |
| --- | --- | --- |
| 削峰 | 积压量、消化时间 | 队列打满、消息被丢弃 |
| 解耦 | 消费方是否就绪 | 消息无消费方、静默丢失 |
| 异步通知 | 端到端延迟 | 用户迟迟收不到结果 |
| 数据同步 | 数据一致性延迟 | 报表数据滞后 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '削峰 vs 解耦的关注点', body_md = '| 场景 | 关键指标 | 失败表现 |
| --- | --- | --- |
| 削峰 | 积压量、消化时间 | 队列打满、消息被丢弃 |
| 解耦 | 消费方是否就绪 | 消息无消费方、静默丢失 |
| 异步通知 | 端到端延迟 | 用户迟迟收不到结果 |
| 数据同步 | 数据一致性延迟 | 报表数据滞后 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别用 MQ 掩盖慢查询',
       '把「写数据库」也放到消息里异步做，看起来接口快了，实际是把「写失败」变成了「用户以为成功但数据没落库」。异步的边界应该画在「业务上允许延迟」的地方，而不是「技术上想让它变快」的地方。核心写操作必须同步完成并返回真实结果。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别用 MQ 掩盖慢查询', body_md = '把「写数据库」也放到消息里异步做，看起来接口快了，实际是把「写失败」变成了「用户以为成功但数据没落库」。异步的边界应该画在「业务上允许延迟」的地方，而不是「技术上想让它变快」的地方。核心写操作必须同步完成并返回真实结果。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-decouple-peak') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '从同步改成异步，不是「把调用换成发消息」这么简单，而是把一条直线流程改成了一张网：失败要重试、重试会重复、重复要幂等、并发会乱序、乱序要补偿。这些问题的处理成本，往往比原来那个 300ms 的同步调用高得多。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '从同步改成异步，不是「把调用换成发消息」这么简单，而是把一条直线流程改成了一张网：失败要重试、重试会重复、重复要幂等、并发会乱序、乱序要补偿。这些问题的处理成本，往往比原来那个 300ms 的同步调用高得多。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '异步链路的完整考虑',
       '// 一次「下单成功」的异步链路，需要考虑的事：
// 1. 消息发出去了吗？        -> 生产确认
// 2. 消费失败怎么办？        -> 重试 + 死信
// 3. 重试会不会重复扣款？    -> 幂等键
// 4. 两条消息顺序反了怎么办？-> 分区键 + 顺序消费
// 5. 消费方一直失败？        -> 告警 + 人工补偿
// 6. 用户查不到结果？        -> 状态机 + 查询接口

// 状态机是异步链路的必备：让用户能看到「处理中」
public enum OrderStatus {
    CREATED,      // 已创建，等待下游
    POINTS_DONE,  // 积分已发
    NOTIFIED,     // 已通知
    COMPLETED,    // 全部完成
    FAILED        // 需人工介入
}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '异步链路的完整考虑', body_md = '// 一次「下单成功」的异步链路，需要考虑的事：
// 1. 消息发出去了吗？        -> 生产确认
// 2. 消费失败怎么办？        -> 重试 + 死信
// 3. 重试会不会重复扣款？    -> 幂等键
// 4. 两条消息顺序反了怎么办？-> 分区键 + 顺序消费
// 5. 消费方一直失败？        -> 告警 + 人工补偿
// 6. 用户查不到结果？        -> 状态机 + 查询接口

// 状态机是异步链路的必备：让用户能看到「处理中」
public enum OrderStatus {
    CREATED,      // 已创建，等待下游
    POINTS_DONE,  // 积分已发
    NOTIFIED,     // 已通知
    COMPLETED,    // 全部完成
    FAILED        // 需人工介入
}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '状态机是异步系统里最实用的一件东西：它把「不知道进展到哪」变成可查询的状态，也让补偿逻辑有了依据——扫描 FAILED 或长时间停在中间态的记录，就是补偿任务的输入。没有状态机，出问题时只能靠翻日志猜「那个短信到底发了没」。中间态一定要有超时判定，否则会永久卡住。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '状态机是异步系统里最实用的一件东西：它把「不知道进展到哪」变成可查询的状态，也让补偿逻辑有了依据——扫描 FAILED 或长时间停在中间态的记录，就是补偿任务的输入。没有状态机，出问题时只能靠翻日志猜「那个短信到底发了没」。中间态一定要有超时判定，否则会永久卡住。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '同步改异步的隐性成本',
       '| 问题 | 同步时 | 异步后 |
| --- | --- | --- |
| 失败处理 | 抛异常给用户 | 重试、死信、补偿 |
| 结果确认 | 返回值即结果 | 需状态查询或回调 |
| 顺序 | 天然有序 | 需分区键保证 |
| 排查 | 一条日志链路 | 跨系统追消息轨迹 |
| 测试 | 直接断言返回 | 需等待与轮询 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '同步改异步的隐性成本', body_md = '| 问题 | 同步时 | 异步后 |
| --- | --- | --- |
| 失败处理 | 抛异常给用户 | 重试、死信、补偿 |
| 结果确认 | 返回值即结果 | 需状态查询或回调 |
| 顺序 | 天然有序 | 需分区键保证 |
| 排查 | 一条日志链路 | 跨系统追消息轨迹 |
| 测试 | 直接断言返回 | 需等待与轮询 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '给异步链路加端到端超时',
       '一条消息从发出到处理完，必须有明确的超时上限（比如 30 秒）。超时没完成就标记为异常并告警，而不是无限等待。没有超时的异步系统会出现「消息在某处静默消失」，几天后用户投诉才发现，而现场早已无法还原。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '给异步链路加端到端超时', body_md = '一条消息从发出到处理完，必须有明确的超时上限（比如 30 秒）。超时没完成就标记为异常并告警，而不是无限等待。没有超时的异步系统会出现「消息在某处静默消失」，几天后用户投诉才发现，而现场早已无法还原。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-async-tradeoff') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '消息投递只有三种语义：至多一次（可能丢，绝不重复）、至少一次（绝不丢，可能重复）、恰好一次（不丢不重）。前两种是工程上能真正实现的，第三种在分布式系统里只能近似——所谓「恰好一次」通常是「至少一次投递 + 消费端幂等」的组合效果。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '消息投递只有三种语义：至多一次（可能丢，绝不重复）、至少一次（绝不丢，可能重复）、恰好一次（不丢不重）。前两种是工程上能真正实现的，第三种在分布式系统里只能近似——所谓「恰好一次」通常是「至少一次投递 + 消费端幂等」的组合效果。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, '三种语义的实现代价',
       '至多一次（at-most-once）
  发出去就不管，不重试
  优点：简单、无重复
  缺点：网络抖动、消费方重启都会丢
  适用：日志采集、埋点、可丢的监控数据

至少一次（at-least-once）
  处理成功才确认，失败或超时就重投
  优点：不丢
  缺点：确认丢失、消费超时都会导致重复
  适用：绝大多数业务消息（必须配幂等）

恰好一次（exactly-once）
  Kafka 用事务 + 幂等生产者实现「分区内」精确一次
  优点：不丢不重
  缺点：只覆盖 Kafka 内部链路，跨系统仍要幂等
  适用：流处理内部（如 Kafka Streams）', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '三种语义的实现代价', body_md = '至多一次（at-most-once）
  发出去就不管，不重试
  优点：简单、无重复
  缺点：网络抖动、消费方重启都会丢
  适用：日志采集、埋点、可丢的监控数据

至少一次（at-least-once）
  处理成功才确认，失败或超时就重投
  优点：不丢
  缺点：确认丢失、消费超时都会导致重复
  适用：绝大多数业务消息（必须配幂等）

恰好一次（exactly-once）
  Kafka 用事务 + 幂等生产者实现「分区内」精确一次
  优点：不丢不重
  缺点：只覆盖 Kafka 内部链路，跨系统仍要幂等
  适用：流处理内部（如 Kafka Streams）'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '关键认知：重复不是 bug，是「至少一次」语义下的正常现象。消费方处理完但确认消息在网络上丢了 → broker 重投 → 消费方又收到一次。这个窗口无法消除，只能靠幂等消化。所以工程上的标准答案是「至少一次 + 幂等消费」，而不是追求「恰好一次」——后者在跨系统时根本不成立。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '关键认知：重复不是 bug，是「至少一次」语义下的正常现象。消费方处理完但确认消息在网络上丢了 → broker 重投 → 消费方又收到一次。这个窗口无法消除，只能靠幂等消化。所以工程上的标准答案是「至少一次 + 幂等消费」，而不是追求「恰好一次」——后者在跨系统时根本不成立。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '语义选择',
       '| 语义 | 会丢 | 会重 | 实现成本 | 适用 |
| --- | --- | --- | --- | --- |
| 至多一次 | 会 | 不会 | 最低 | 可丢数据 |
| 至少一次 | 不会 | 会 | 中（需幂等） | 绝大多数业务 |
| 恰好一次（分区内） | 不会 | 不会 | 高 | 流处理内部 |
| 事务消息 | 不会 | 会（需幂等） | 高 | 本地事务 + 发消息 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '语义选择', body_md = '| 语义 | 会丢 | 会重 | 实现成本 | 适用 |
| --- | --- | --- | --- | --- |
| 至多一次 | 会 | 不会 | 最低 | 可丢数据 |
| 至少一次 | 不会 | 会 | 中（需幂等） | 绝大多数业务 |
| 恰好一次（分区内） | 不会 | 不会 | 高 | 流处理内部 |
| 事务消息 | 不会 | 会（需幂等） | 高 | 本地事务 + 发消息 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要在文档里写「保证不重复」',
       '很多设计文档写「本系统保证消息不重复消费」，实际上做不到。这种承诺会让下游放松幂等实现，等到真的重复了就是资损。诚实的写法是「至少一次投递，消费方需按 messageId 幂等」，把责任边界说清楚。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要在文档里写「保证不重复」', body_md = '很多设计文档写「本系统保证消息不重复消费」，实际上做不到。这种承诺会让下游放松幂等实现，等到真的重复了就是资损。诚实的写法是「至少一次投递，消费方需按 messageId 幂等」，把责任边界说清楚。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-delivery-semantics') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '至少一次投递下，消费者必须幂等：同一条消息处理一次和处理十次，结果必须一样。实现方式有两类——用业务唯一键去重（记录已处理的 id），或者把操作本身设计成可重复执行（比如「设置状态为已支付」而不是「余额加 100」）。后者更可靠，因为它不依赖额外的去重表。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '至少一次投递下，消费者必须幂等：同一条消息处理一次和处理十次，结果必须一样。实现方式有两类——用业务唯一键去重（记录已处理的 id），或者把操作本身设计成可重复执行（比如「设置状态为已支付」而不是「余额加 100」）。后者更可靠，因为它不依赖额外的去重表。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '两种幂等实现',
       '// 方式一：业务唯一键去重（需要一张去重表或 Redis 标记）
@Transactional
public void consume(PaymentEvent e) {
    // 唯一索引兜底：重复插入会抛 DuplicateKeyException
    if (dedupRepo.exists(e.messageId())) {
        log.info("重复消息，跳过 messageId={}", e.messageId());
        return;
    }
    dedupRepo.insert(e.messageId(), Instant.now());
    accountRepo.addBalance(e.accountId(), e.amount());
}

// 方式二：把操作做成幂等（推荐，无需去重表）
// 差：余额加 100，重复执行会加多次
// update account set balance = balance + 100 where id = ?
// 好：直接设置终态，重复执行结果相同
// update account set status = ''PAID'' where id = ? and status = ''UNPAID''

// 方式三：带版本号的条件更新（乐观锁）
// update orders set status=''SHIPPED'', version=version+1
//  where id=? and version=?', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '两种幂等实现', body_md = '// 方式一：业务唯一键去重（需要一张去重表或 Redis 标记）
@Transactional
public void consume(PaymentEvent e) {
    // 唯一索引兜底：重复插入会抛 DuplicateKeyException
    if (dedupRepo.exists(e.messageId())) {
        log.info("重复消息，跳过 messageId={}", e.messageId());
        return;
    }
    dedupRepo.insert(e.messageId(), Instant.now());
    accountRepo.addBalance(e.accountId(), e.amount());
}

// 方式二：把操作做成幂等（推荐，无需去重表）
// 差：余额加 100，重复执行会加多次
// update account set balance = balance + 100 where id = ?
// 好：直接设置终态，重复执行结果相同
// update account set status = ''PAID'' where id = ? and status = ''UNPAID''

// 方式三：带版本号的条件更新（乐观锁）
// update orders set status=''SHIPPED'', version=version+1
//  where id=? and version=?'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '去重表的三个细节决定成败：唯一索引必须在数据库层（不能只靠先查后插，并发下会穿透）、去重记录要和业务操作在同一个事务里（否则会出现「标记了但没执行」或反之）、去重表要定期清理（只保留业务上可能重复的窗口，比如 7 天）。用 Redis 做去重更快，但要接受「Redis 挂了可能重复」的降级。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '去重表的三个细节决定成败：唯一索引必须在数据库层（不能只靠先查后插，并发下会穿透）、去重记录要和业务操作在同一个事务里（否则会出现「标记了但没执行」或反之）、去重表要定期清理（只保留业务上可能重复的窗口，比如 7 天）。用 Redis 做去重更快，但要接受「Redis 挂了可能重复」的降级。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '幂等实现方式对比',
       '| 方式 | 可靠性 | 成本 | 适用 |
| --- | --- | --- | --- |
| 唯一索引 | 高 | 低 | 插入类操作 |
| 去重表 | 高 | 中（需清理） | 通用 |
| Redis 标记 | 中（可能丢） | 低 | 高并发、可容忍偶发 |
| 状态机条件更新 | 高 | 低 | 状态流转类 |
| 版本号乐观锁 | 高 | 低 | 并发更新 |
| 天然幂等设计 | 最高 | 需设计 | 优先考虑 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '幂等实现方式对比', body_md = '| 方式 | 可靠性 | 成本 | 适用 |
| --- | --- | --- | --- |
| 唯一索引 | 高 | 低 | 插入类操作 |
| 去重表 | 高 | 中（需清理） | 通用 |
| Redis 标记 | 中（可能丢） | 低 | 高并发、可容忍偶发 |
| 状态机条件更新 | 高 | 低 | 状态流转类 |
| 版本号乐观锁 | 高 | 低 | 并发更新 |
| 天然幂等设计 | 最高 | 需设计 | 优先考虑 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '如何区分「消息重复」与「业务重试」',
       '两者表现相似但处理不同。消息重复：同一 messageId 出现多次，时间间隔很短，业务数据完全一致——直接跳过即可。业务重试：用户主动再点一次、或上游补偿任务重发，messageId 不同但业务语义相同——这需要业务键（订单号、支付单号）去重，而不是 messageId。只按 messageId 去重，挡不住用户连点两次的重复下单。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '如何区分「消息重复」与「业务重试」', body_md = '两者表现相似但处理不同。消息重复：同一 messageId 出现多次，时间间隔很短，业务数据完全一致——直接跳过即可。业务重试：用户主动再点一次、或上游补偿任务重发，messageId 不同但业务语义相同——这需要业务键（订单号、支付单号）去重，而不是 messageId。只按 messageId 去重，挡不住用户连点两次的重复下单。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-idempotent-consume') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '消息乱序在异步系统里非常普遍：多个分区并行消费、消费者多线程、重试导致后发先至。很多业务对顺序敏感——「创建订单」必须在「支付订单」之前处理，「库存扣减」必须在「库存回补」之前。搞错顺序的结果是状态错乱，且很难复现。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '消息乱序在异步系统里非常普遍：多个分区并行消费、消费者多线程、重试导致后发先至。很多业务对顺序敏感——「创建订单」必须在「支付订单」之前处理，「库存扣减」必须在「库存回补」之前。搞错顺序的结果是状态错乱，且很难复现。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '用分区键保证局部有序',
       '// 关键：把同一业务实体的消息路由到同一个分区
// 分区内有序 + 单线程消费 => 该实体的消息严格有序
producer.send(new ProducerRecord<>(
    "order-events",
    order.getId().toString(),   // key = 订单号，同订单必进同一分区
    event));

// 消费端：一个分区一个线程，不要再用线程池并发处理
@KafkaListener(topics = "order-events", concurrency = "3")
public void onEvent(ConsumerRecord<String, Event> record) {
    // concurrency 是「每个分区一个消费者线程」，不要在里面再开线程池
    handler.handle(record.key(), record.value());
}

// 需要顺序但不能牺牲吞吐时：业务侧用状态机拒绝乱序
// if (current == CREATED && incoming == PAID) { 正常 }
// else { 记录乱序事件，等待或走补偿 }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '用分区键保证局部有序', body_md = '// 关键：把同一业务实体的消息路由到同一个分区
// 分区内有序 + 单线程消费 => 该实体的消息严格有序
producer.send(new ProducerRecord<>(
    "order-events",
    order.getId().toString(),   // key = 订单号，同订单必进同一分区
    event));

// 消费端：一个分区一个线程，不要再用线程池并发处理
@KafkaListener(topics = "order-events", concurrency = "3")
public void onEvent(ConsumerRecord<String, Event> record) {
    // concurrency 是「每个分区一个消费者线程」，不要在里面再开线程池
    handler.handle(record.key(), record.value());
}

// 需要顺序但不能牺牲吞吐时：业务侧用状态机拒绝乱序
// if (current == CREATED && incoming == PAID) { 正常 }
// else { 记录乱序事件，等待或走补偿 }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '「全局有序」在分布式队列里代价极高——等于只能单分区单线程，吞吐上不去。实际的正确做法是「局部有序」：只保证同一个业务实体（订单、账户）的消息有序，不同实体之间无所谓。这通过分区键实现，成本很低。如果有人要求「全表消息严格按时间顺序」，先问清楚业务上真的需要吗。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「全局有序」在分布式队列里代价极高——等于只能单分区单线程，吞吐上不去。实际的正确做法是「局部有序」：只保证同一个业务实体（订单、账户）的消息有序，不同实体之间无所谓。这通过分区键实现，成本很低。如果有人要求「全表消息严格按时间顺序」，先问清楚业务上真的需要吗。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '顺序保证的层级',
       '| 层级 | 实现 | 吞吐 | 适用 |
| --- | --- | --- | --- |
| 全局有序 | 单分区单消费者 | 最低 | 极少需要 |
| 分区有序 | 分区键 + 单线程消费 | 高 | 按业务实体有序 |
| 无序 | 多分区并发 | 最高 | 无顺序要求 |
| 业务侧容错 | 状态机拒绝乱序 | 高 | 无法保证时的兜底 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '顺序保证的层级', body_md = '| 层级 | 实现 | 吞吐 | 适用 |
| --- | --- | --- | --- |
| 全局有序 | 单分区单消费者 | 最低 | 极少需要 |
| 分区有序 | 分区键 + 单线程消费 | 高 | 按业务实体有序 |
| 无序 | 多分区并发 | 最高 | 无顺序要求 |
| 业务侧容错 | 状态机拒绝乱序 | 高 | 无法保证时的兜底 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '重试会破坏顺序',
       '即使分区内是有序的，消费失败重试也会打乱顺序：第 2 条失败重试时，第 3 条可能已经处理完了。要严格有序，失败必须「阻塞当前分区」而不是「跳过继续」。这就带来一个问题——一条坏消息会卡住整个分区。所以顺序消费必须配死信机制：重试 N 次仍失败就转入死信，人工处理后再放回。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '重试会破坏顺序', body_md = '即使分区内是有序的，消费失败重试也会打乱顺序：第 2 条失败重试时，第 3 条可能已经处理完了。要严格有序，失败必须「阻塞当前分区」而不是「跳过继续」。这就带来一个问题——一条坏消息会卡住整个分区。所以顺序消费必须配死信机制：重试 N 次仍失败就转入死信，人工处理后再放回。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-message-order') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「发送成功」在消息队列里是个模糊的说法。调用 send 没抛异常，只代表消息交给了客户端缓冲区，不代表到了 broker。要确认真的落盘，必须用确认机制（Kafka 的 acks、RabbitMQ 的 publisher confirm），并且处理确认失败的情况。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「发送成功」在消息队列里是个模糊的说法。调用 send 没抛异常，只代表消息交给了客户端缓冲区，不代表到了 broker。要确认真的落盘，必须用确认机制（Kafka 的 acks、RabbitMQ 的 publisher confirm），并且处理确认失败的情况。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '生产端的可靠配置',
       '// Kafka：acks=all 表示所有 ISR 副本都写入才算成功
props.put(ProducerConfig.ACKS_CONFIG, "all");
props.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);
props.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);  // 防重试导致重复
props.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);

// 同步发送：拿到结果再返回，慢但可靠
try {
    RecordMetadata md = producer.send(record).get(3, TimeUnit.SECONDS);
    log.info("sent partition={} offset={}", md.partition(), md.offset());
} catch (Exception e) {
    // 发送失败必须有兜底：落库重发、告警、或让业务失败
    log.error("send failed", e);
    throw new BizException("消息发送失败，请重试");
}

// 异步发送 + 回调：吞吐高，但回调里必须处理失败
producer.send(record, (md, ex) -> {
    if (ex != null) failureHandler.handle(record, ex);
});', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '生产端的可靠配置', body_md = '// Kafka：acks=all 表示所有 ISR 副本都写入才算成功
props.put(ProducerConfig.ACKS_CONFIG, "all");
props.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);
props.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);  // 防重试导致重复
props.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);

// 同步发送：拿到结果再返回，慢但可靠
try {
    RecordMetadata md = producer.send(record).get(3, TimeUnit.SECONDS);
    log.info("sent partition={} offset={}", md.partition(), md.offset());
} catch (Exception e) {
    // 发送失败必须有兜底：落库重发、告警、或让业务失败
    log.error("send failed", e);
    throw new BizException("消息发送失败，请重试");
}

// 异步发送 + 回调：吞吐高，但回调里必须处理失败
producer.send(record, (md, ex) -> {
    if (ex != null) failureHandler.handle(record, ex);
});'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'acks=all 的代价是延迟：要等所有副本确认，比 acks=1 慢几毫秒到几十毫秒。对下单这类核心链路，这个代价必须付；对日志类可以降到 1 甚至 0。开启幂等生产者（enable.idempotence）能解决「重试导致重复」——它会为每条消息带序列号，broker 据此去重，这是 Kafka 少有的「内建去重」能力。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'acks=all 的代价是延迟：要等所有副本确认，比 acks=1 慢几毫秒到几十毫秒。对下单这类核心链路，这个代价必须付；对日志类可以降到 1 甚至 0。开启幂等生产者（enable.idempotence）能解决「重试导致重复」——它会为每条消息带序列号，broker 据此去重，这是 Kafka 少有的「内建去重」能力。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '生产端可靠性配置',
       '| 配置 | 作用 | 代价 |
| --- | --- | --- |
| acks=all | 所有副本确认 | 延迟增加 |
| retries | 自动重试 | 可能重复（配幂等） |
| enable.idempotence | 重试去重 | 轻微开销 |
| 同步 send().get() | 确认发送结果 | 吞吐下降 |
| 回调处理失败 | 异步也能感知失败 | 需写兜底逻辑 |
| 发送超时 | 防止无限阻塞 | 需与业务超时匹配 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '生产端可靠性配置', body_md = '| 配置 | 作用 | 代价 |
| --- | --- | --- |
| acks=all | 所有副本确认 | 延迟增加 |
| retries | 自动重试 | 可能重复（配幂等） |
| enable.idempotence | 重试去重 | 轻微开销 |
| 同步 send().get() | 确认发送结果 | 吞吐下降 |
| 回调处理失败 | 异步也能感知失败 | 需写兜底逻辑 |
| 发送超时 | 防止无限阻塞 | 需与业务超时匹配 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '异步发送的回调不能是空的',
       'producer.send(record, callback) 里如果只打一行日志，等于没有处理失败：消息丢了，日志里有一行错误，但业务照常返回成功。正确做法是失败落库（本地消息表）由定时任务重发，或者直接让这次业务失败。「记录日志」不是失败处理，是失败记录。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '异步发送的回调不能是空的', body_md = 'producer.send(record, callback) 里如果只打一行日志，等于没有处理失败：消息丢了，日志里有一行错误，但业务照常返回成功。正确做法是失败落库（本地消息表）由定时任务重发，或者直接让这次业务失败。「记录日志」不是失败处理，是失败记录。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-producer-confirm') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「数据库写成功、消息发送失败」这个窗口是分布式系统的经典难题。写完订单后发消息，如果发送挂了，订单存在但下游永远收不到通知。本地消息表（outbox）的解法是：把「写业务数据」和「写待发消息」放进同一个本地事务，再用一个投递器把表里的消息发出去。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「数据库写成功、消息发送失败」这个窗口是分布式系统的经典难题。写完订单后发消息，如果发送挂了，订单存在但下游永远收不到通知。本地消息表（outbox）的解法是：把「写业务数据」和「写待发消息」放进同一个本地事务，再用一个投递器把表里的消息发出去。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '本地消息表与投递',
       '-- 1. 消息表：与业务表在同一个库，可同事务提交
CREATE TABLE outbox (
  id           BIGINT PRIMARY KEY AUTO_INCREMENT,
  topic        VARCHAR(64)  NOT NULL,
  message_key  VARCHAR(128) NOT NULL,
  payload      TEXT         NOT NULL,
  status       VARCHAR(16)  NOT NULL DEFAULT ''NEW'',
  retry_count  INT          NOT NULL DEFAULT 0,
  next_retry_at TIMESTAMP   NULL,
  created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_status_retry (status, next_retry_at)
);

-- 2. 业务事务里同时写
-- BEGIN;
-- INSERT INTO orders (...) VALUES (...);
-- INSERT INTO outbox (topic, message_key, payload)
--   VALUES (''order.created'', ''O20261201001'', ''{...}'');
-- COMMIT;

-- 3. 投递器轮询待发消息（可多实例，用选主或行锁防并发）
SELECT id, topic, message_key, payload FROM outbox
 WHERE status = ''NEW'' AND (next_retry_at IS NULL OR next_retry_at <= NOW())
 ORDER BY id LIMIT 100 FOR UPDATE SKIP LOCKED;', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '本地消息表与投递', body_md = '-- 1. 消息表：与业务表在同一个库，可同事务提交
CREATE TABLE outbox (
  id           BIGINT PRIMARY KEY AUTO_INCREMENT,
  topic        VARCHAR(64)  NOT NULL,
  message_key  VARCHAR(128) NOT NULL,
  payload      TEXT         NOT NULL,
  status       VARCHAR(16)  NOT NULL DEFAULT ''NEW'',
  retry_count  INT          NOT NULL DEFAULT 0,
  next_retry_at TIMESTAMP   NULL,
  created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_status_retry (status, next_retry_at)
);

-- 2. 业务事务里同时写
-- BEGIN;
-- INSERT INTO orders (...) VALUES (...);
-- INSERT INTO outbox (topic, message_key, payload)
--   VALUES (''order.created'', ''O20261201001'', ''{...}'');
-- COMMIT;

-- 3. 投递器轮询待发消息（可多实例，用选主或行锁防并发）
SELECT id, topic, message_key, payload FROM outbox
 WHERE status = ''NEW'' AND (next_retry_at IS NULL OR next_retry_at <= NOW())
 ORDER BY id LIMIT 100 FOR UPDATE SKIP LOCKED;'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '这个方案的关键性质是「业务数据和待发消息原子提交」：要么都成功，要么都失败，不存在「订单有了但消息没记」。投递器是「至少一次」——发送成功后再把状态改成 SENT，如果改状态前挂了，下次会重发，所以下游仍需幂等。FOR UPDATE SKIP LOCKED 让多实例可以并行消费而不互相阻塞，这是 MySQL 8 与 PostgreSQL 都支持的关键语法。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '这个方案的关键性质是「业务数据和待发消息原子提交」：要么都成功，要么都失败，不存在「订单有了但消息没记」。投递器是「至少一次」——发送成功后再把状态改成 SENT，如果改状态前挂了，下次会重发，所以下游仍需幂等。FOR UPDATE SKIP LOCKED 让多实例可以并行消费而不互相阻塞，这是 MySQL 8 与 PostgreSQL 都支持的关键语法。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '最终一致的几种发消息方案',
       '| 方案 | 一致性 | 复杂度 | 适用 |
| --- | --- | --- | --- |
| 先写库后发消息 | 可能丢消息 | 低 | 可容忍丢失 |
| 本地消息表 | 不丢（至少一次） | 中 | 大多数业务 |
| 事务消息（RocketMQ） | 不丢 | 中高 | 已有 RocketMQ |
| CDC 订阅 binlog | 不丢 | 高 | 不想侵入业务代码 |
| 定时对账补偿 | 最终一致 | 低 | 兜底手段 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '最终一致的几种发消息方案', body_md = '| 方案 | 一致性 | 复杂度 | 适用 |
| --- | --- | --- | --- |
| 先写库后发消息 | 可能丢消息 | 低 | 可容忍丢失 |
| 本地消息表 | 不丢（至少一次） | 中 | 大多数业务 |
| 事务消息（RocketMQ） | 不丢 | 中高 | 已有 RocketMQ |
| CDC 订阅 binlog | 不丢 | 高 | 不想侵入业务代码 |
| 定时对账补偿 | 最终一致 | 低 | 兜底手段 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '消息表要清理，不然会拖垮数据库',
       'outbox 表只增不减，半年后就是几千万行，查询变慢、备份变重。要按状态分区清理：SENT 超过 7 天的直接删（或归档到冷表），FAILED 的保留更久并告警。另外 payload 尽量只存必要字段和 id，让消费方拿 id 回查——存全量快照会让表膨胀得很快，而且数据一变就对不上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '消息表要清理，不然会拖垮数据库', body_md = 'outbox 表只增不减，半年后就是几千万行，查询变慢、备份变重。要按状态分区清理：SENT 超过 7 天的直接删（或归档到冷表），FAILED 的保留更久并告警。另外 payload 尽量只存必要字段和 id，让消费方拿 id 回查——存全量快照会让表膨胀得很快，而且数据一变就对不上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-outbox-pattern') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '消费确认（ack）是「我处理完了，可以下一条」的信号。确认早了（处理前就 ack），处理失败消息就丢了；确认晚了（处理超时），broker 会认为消费者挂了并重投，导致重复。所以 ack 的时机必须紧贴「业务真正完成」的那一刻。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '消费确认（ack）是「我处理完了，可以下一条」的信号。确认早了（处理前就 ack），处理失败消息就丢了；确认晚了（处理超时），broker 会认为消费者挂了并重投，导致重复。所以 ack 的时机必须紧贴「业务真正完成」的那一刻。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '重试的正确姿势',
       '// 手动 ack：业务成功后再确认
@KafkaListener(topics = "order.created")
public void onMessage(ConsumerRecord<String, String> record, Acknowledgment ack) {
    try {
        handler.handle(record.value());
        ack.acknowledge();               // 业务成功才确认
    } catch (RetryableException e) {
        // 可重试：不 ack，抛出去让容器按策略重试
        throw e;
    } catch (FatalException e) {
        // 不可重试（数据格式错、业务规则不满足）：直接进死信
        log.error("不可重试，转死信 key={}", record.key(), e);
        ack.acknowledge();               // 确认掉，避免无限重投
        deadLetterPublisher.publish(record, e);
    }
}

// 退避重试：别用固定间隔，避免重试风暴
// 1s -> 2s -> 4s -> 8s -> 16s，超过 5 次进死信', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '重试的正确姿势', body_md = '// 手动 ack：业务成功后再确认
@KafkaListener(topics = "order.created")
public void onMessage(ConsumerRecord<String, String> record, Acknowledgment ack) {
    try {
        handler.handle(record.value());
        ack.acknowledge();               // 业务成功才确认
    } catch (RetryableException e) {
        // 可重试：不 ack，抛出去让容器按策略重试
        throw e;
    } catch (FatalException e) {
        // 不可重试（数据格式错、业务规则不满足）：直接进死信
        log.error("不可重试，转死信 key={}", record.key(), e);
        ack.acknowledge();               // 确认掉，避免无限重投
        deadLetterPublisher.publish(record, e);
    }
}

// 退避重试：别用固定间隔，避免重试风暴
// 1s -> 2s -> 4s -> 8s -> 16s，超过 5 次进死信'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '最关键的设计是「区分可重试与不可重试」。数据库连接超时、下游 503 属于可重试；JSON 解析失败、必填字段缺失、业务规则明确拒绝属于不可重试——这类消息重试一万次也不会成功，只会堵住队列。识别不出来的话，用「重试 N 次仍失败」作为兜底转死信，N 取 3 到 5。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '最关键的设计是「区分可重试与不可重试」。数据库连接超时、下游 503 属于可重试；JSON 解析失败、必填字段缺失、业务规则明确拒绝属于不可重试——这类消息重试一万次也不会成功，只会堵住队列。识别不出来的话，用「重试 N 次仍失败」作为兜底转死信，N 取 3 到 5。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '重试策略设计',
       '| 场景 | 重试次数 | 间隔 | 失败后 |
| --- | --- | --- | --- |
| 网络抖动 | 3 到 5 次 | 指数退避 | 死信 |
| 下游限流 | 5 到 10 次 | 较长退避 | 死信 + 告警 |
| 数据格式错 | 0 次 | 不重试 | 直接死信 |
| 业务规则拒绝 | 0 次 | 不重试 | 直接死信 + 告警 |
| 数据库死锁 | 2 到 3 次 | 短间隔 | 死信 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '重试策略设计', body_md = '| 场景 | 重试次数 | 间隔 | 失败后 |
| --- | --- | --- | --- |
| 网络抖动 | 3 到 5 次 | 指数退避 | 死信 |
| 下游限流 | 5 到 10 次 | 较长退避 | 死信 + 告警 |
| 数据格式错 | 0 次 | 不重试 | 直接死信 |
| 业务规则拒绝 | 0 次 | 不重试 | 直接死信 + 告警 |
| 数据库死锁 | 2 到 3 次 | 短间隔 | 死信 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '重试不能无限，必须设上限',
       '无限重试看起来「保证不丢」，实际会导致一条坏消息永久占用分区，后面的消息全部积压。正确做法是「有限重试 + 死信 + 告警」：让坏消息离开主流程，进入一个可以人工审视的地方，而不是让它毒死整条队列。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '重试不能无限，必须设上限', body_md = '无限重试看起来「保证不丢」，实际会导致一条坏消息永久占用分区，后面的消息全部积压。正确做法是「有限重试 + 死信 + 告警」：让坏消息离开主流程，进入一个可以人工审视的地方，而不是让它毒死整条队列。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-ack-retry') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '死信队列（DLQ）存放「重试耗尽仍处理不了」的消息。它的价值不是「存起来」，而是「把问题隔离出来」：一条消息处理不了，不应该影响其他九万九千条，也不应该悄悄消失，而应该进入一个有人看得到、可以手动重放的地方。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '死信队列（DLQ）存放「重试耗尽仍处理不了」的消息。它的价值不是「存起来」，而是「把问题隔离出来」：一条消息处理不了，不应该影响其他九万九千条，也不应该悄悄消失，而应该进入一个有人看得到、可以手动重放的地方。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '死信配置与处理流程',
       '# RabbitMQ：队列绑定死信交换机
queues:
  order.created:
    arguments:
      x-dead-letter-exchange: dlx
      x-dead-letter-routing-key: order.created.dlq
      x-message-ttl: 60000
      x-max-delivery-count: 5

# Kafka：没有内建死信，由应用自己写一个 dlq topic
# 处理流程：
#   1. 消费失败超过阈值 -> 生产者发到 order.created.dlq
#   2. 原消息 ack 掉，避免阻塞分区
#   3. 告警通知到负责人
#   4. 人工排查后，用工具把 dlq 消息重放到原 topic

# 重放时要带上重放标记，避免又失败又进 dlq 形成死循环
# headers: {replayed: true, replayCount: 1}', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '死信配置与处理流程', body_md = '# RabbitMQ：队列绑定死信交换机
queues:
  order.created:
    arguments:
      x-dead-letter-exchange: dlx
      x-dead-letter-routing-key: order.created.dlq
      x-message-ttl: 60000
      x-max-delivery-count: 5

# Kafka：没有内建死信，由应用自己写一个 dlq topic
# 处理流程：
#   1. 消费失败超过阈值 -> 生产者发到 order.created.dlq
#   2. 原消息 ack 掉，避免阻塞分区
#   3. 告警通知到负责人
#   4. 人工排查后，用工具把 dlq 消息重放到原 topic

# 重放时要带上重放标记，避免又失败又进 dlq 形成死循环
# headers: {replayed: true, replayCount: 1}'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '死信队列必须配三样东西才有效：告警（有消息进来就通知）、查看工具（能看到消息内容和失败原因）、重放能力（修好数据后能放回去）。只有第一个的话，死信队列就是个黑洞——消息进去了，没人知道，业务数据缺了一块，等到对账才发现。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '死信队列必须配三样东西才有效：告警（有消息进来就通知）、查看工具（能看到消息内容和失败原因）、重放能力（修好数据后能放回去）。只有第一个的话，死信队列就是个黑洞——消息进去了，没人知道，业务数据缺了一块，等到对账才发现。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '死信处理的完整闭环',
       '| 环节 | 做什么 | 缺失的后果 |
| --- | --- | --- |
| 入队 | 重试耗尽自动转入 | 坏消息阻塞主队列 |
| 记录原因 | 带上异常与重试次数 | 无法判断怎么修 |
| 告警 | 有消息即通知 | 消息静默堆积 |
| 查看 | 可查内容与元数据 | 不知道坏了什么 |
| 重放 | 支持批量放回 | 只能人工补数据 |
| 清理 | 定期归档已处理 | 存储无限增长 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '死信处理的完整闭环', body_md = '| 环节 | 做什么 | 缺失的后果 |
| --- | --- | --- |
| 入队 | 重试耗尽自动转入 | 坏消息阻塞主队列 |
| 记录原因 | 带上异常与重试次数 | 无法判断怎么修 |
| 告警 | 有消息即通知 | 消息静默堆积 |
| 查看 | 可查内容与元数据 | 不知道坏了什么 |
| 重放 | 支持批量放回 | 只能人工补数据 |
| 清理 | 定期归档已处理 | 存储无限增长 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '死信重放要有次数上限',
       '重放死信时如果不带计数，一条永远失败的消息会在「主队列 → 死信 → 重放 → 主队列」之间无限循环，产生大量重复处理。给重放消息加一个 replayCount 头，超过 3 次就进「人工处理」队列，不再自动重放。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '死信重放要有次数上限', body_md = '重放死信时如果不带计数，一条永远失败的消息会在「主队列 → 死信 → 重放 → 主队列」之间无限循环，产生大量重复处理。给重放消息加一个 replayCount 头，超过 3 次就进「人工处理」队列，不再自动重放。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-dead-letter') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '消费积压（lag）是最直观的健康指标，但「积压」本身不是问题——关键是「积压在涨还是在消化」。持续上涨说明消费能力不足，原因可能是实例太少、单条处理太慢、或者某条消息卡住了整个分区。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '消费积压（lag）是最直观的健康指标，但「积压」本身不是问题——关键是「积压在涨还是在消化」。持续上涨说明消费能力不足，原因可能是实例太少、单条处理太慢、或者某条消息卡住了整个分区。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '提升消费吞吐的几个手段',
       '// 1. 增加并发：分区数 >= 消费者实例数才有意义
//    concurrency = 分区数 / 实例数
@KafkaListener(topics = "order.created", concurrency = "6")

// 2. 批量消费：一次拉一批，减少网络往返
props.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 500);

// 3. 批量写库：把逐条 insert 改成批量
@Transactional
public void consumeBatch(List<Event> events) {
    repo.saveAll(events.stream().map(this::toEntity).toList());
}

// 4. 减少同步外部调用：消费里不要串行调三个 HTTP 接口
//    能并行的并行，能缓存的缓存，能异步的再异步

// 5. 耗时统计：找出到底慢在哪
Timer.Sample sample = Timer.start(meterRegistry);
try { handle(e); } finally { sample.stop(consumeTimer); }', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '提升消费吞吐的几个手段', body_md = '// 1. 增加并发：分区数 >= 消费者实例数才有意义
//    concurrency = 分区数 / 实例数
@KafkaListener(topics = "order.created", concurrency = "6")

// 2. 批量消费：一次拉一批，减少网络往返
props.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 500);

// 3. 批量写库：把逐条 insert 改成批量
@Transactional
public void consumeBatch(List<Event> events) {
    repo.saveAll(events.stream().map(this::toEntity).toList());
}

// 4. 减少同步外部调用：消费里不要串行调三个 HTTP 接口
//    能并行的并行，能缓存的缓存，能异步的再异步

// 5. 耗时统计：找出到底慢在哪
Timer.Sample sample = Timer.start(meterRegistry);
try { handle(e); } finally { sample.stop(consumeTimer); }'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '加实例是最容易想到的办法，但有个前提：分区数要够。Kafka 一个分区只能被一个消费者消费，10 个分区最多 10 个实例有效，第 11 个实例会空转。所以扩消费能力前先看分区数，不够的话要么扩分区（会打乱 key 的顺序保证），要么提升单实例吞吐。单实例吞吐的上限通常在「每条消息的外部调用次数」上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '加实例是最容易想到的办法，但有个前提：分区数要够。Kafka 一个分区只能被一个消费者消费，10 个分区最多 10 个实例有效，第 11 个实例会空转。所以扩消费能力前先看分区数，不够的话要么扩分区（会打乱 key 的顺序保证），要么提升单实例吞吐。单实例吞吐的上限通常在「每条消息的外部调用次数」上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '积压的成因与对策',
       '| 成因 | 表现 | 对策 |
| --- | --- | --- |
| 流量超过消费能力 | 持续上涨、无尖峰 | 扩实例或提吞吐 |
| 单条处理慢 | 延迟高、CPU 不高 | 优化外部调用与批处理 |
| 卡在某条消息 | 某分区 lag 远高于其他 | 查死循环、加超时 |
| 消费者挂了 | lag 直线上升 | 看实例存活与重启记录 |
| 分区倾斜 | 个别分区堆积 | 检查 key 分布 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '积压的成因与对策', body_md = '| 成因 | 表现 | 对策 |
| --- | --- | --- |
| 流量超过消费能力 | 持续上涨、无尖峰 | 扩实例或提吞吐 |
| 单条处理慢 | 延迟高、CPU 不高 | 优化外部调用与批处理 |
| 卡在某条消息 | 某分区 lag 远高于其他 | 查死循环、加超时 |
| 消费者挂了 | lag 直线上升 | 看实例存活与重启记录 |
| 分区倾斜 | 个别分区堆积 | 检查 key 分布 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '积压时要先扩消费，再查原因',
       '积压正在快速上涨时，先扩实例止血（如果分区够），再慢慢分析根因。反过来做的话，分析期间积压可能已经顶到队列容量上限，开始丢消息。当然前提是消费逻辑本身没有 bug——如果每条消息都要重试 5 次才失败，扩实例只会加速产生死信。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '积压时要先扩消费，再查原因', body_md = '积压正在快速上涨时，先扩实例止血（如果分区够），再慢慢分析根因。反过来做的话，分析期间积压可能已经顶到队列容量上限，开始丢消息。当然前提是消费逻辑本身没有 bug——如果每条消息都要重试 5 次才失败，扩实例只会加速产生死信。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-backpressure') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '两种基本模型：队列（queue）是「一条消息只被一个消费者拿走」，用于分摊工作；主题（topic）是「一条消息被所有订阅者各收到一份」，用于广播事件。选错会导致很实际的后果：用队列做广播，只有一个服务收到通知；用主题做任务分发，同一个任务被处理多次。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '两种基本模型：队列（queue）是「一条消息只被一个消费者拿走」，用于分摊工作；主题（topic）是「一条消息被所有订阅者各收到一份」，用于广播事件。选错会导致很实际的后果：用队列做广播，只有一个服务收到通知；用主题做任务分发，同一个任务被处理多次。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, '两种模型的语义差别',
       '队列（点对点 / work queue）
  生产 100 条，3 个消费者，每个大约处理 33 条
  消费方是「竞争关系」，彼此替代
  典型场景：订单处理、图片转码、邮件发送
  扩容 = 加消费者，吞吐线性提升

主题（发布订阅 / pub-sub）
  发布 1 条，3 个订阅组各收到 1 条，共 3 次消费
  订阅方是「并列关系」，互不影响
  典型场景：订单创建后通知积分、短信、推荐
  扩容 = 每个订阅组内部再加消费者

Kafka 的模型：topic + consumer group
  同一个 group 内是队列语义（分摊）
  不同 group 之间是主题语义（各收一份）
  一套机制覆盖两种模式', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '两种模型的语义差别', body_md = '队列（点对点 / work queue）
  生产 100 条，3 个消费者，每个大约处理 33 条
  消费方是「竞争关系」，彼此替代
  典型场景：订单处理、图片转码、邮件发送
  扩容 = 加消费者，吞吐线性提升

主题（发布订阅 / pub-sub）
  发布 1 条，3 个订阅组各收到 1 条，共 3 次消费
  订阅方是「并列关系」，互不影响
  典型场景：订单创建后通知积分、短信、推荐
  扩容 = 每个订阅组内部再加消费者

Kafka 的模型：topic + consumer group
  同一个 group 内是队列语义（分摊）
  不同 group 之间是主题语义（各收一份）
  一套机制覆盖两种模式'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'Kafka 的 consumer group 是这两种模型的统一：group 内部按分区分摊（队列语义），group 之间互不影响（主题语义）。所以「加一个消费方」在 Kafka 里就是「新起一个 group」，不需要生产方改任何东西——这正是解耦的价值。RabbitMQ 则要用不同的 exchange 类型（direct / fanout / topic）来表达。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Kafka 的 consumer group 是这两种模型的统一：group 内部按分区分摊（队列语义），group 之间互不影响（主题语义）。所以「加一个消费方」在 Kafka 里就是「新起一个 group」，不需要生产方改任何东西——这正是解耦的价值。RabbitMQ 则要用不同的 exchange 类型（direct / fanout / topic）来表达。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '模型选择',
       '| 需求 | 模型 | 实现（Kafka） | 实现（RabbitMQ） |
| --- | --- | --- | --- |
| 任务分摊 | 队列 | 同 group 多消费者 | 同队列多消费者 |
| 事件广播 | 主题 | 多个 group | fanout exchange |
| 按条件路由 | 路由 | 多 topic | topic exchange + 通配 |
| 延迟消息 | 特殊 | 不支持（需变通） | 延迟插件 |
| 优先队列 | 特殊 | 不支持 | x-max-priority |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '模型选择', body_md = '| 需求 | 模型 | 实现（Kafka） | 实现（RabbitMQ） |
| --- | --- | --- | --- |
| 任务分摊 | 队列 | 同 group 多消费者 | 同队列多消费者 |
| 事件广播 | 主题 | 多个 group | fanout exchange |
| 按条件路由 | 路由 | 多 topic | topic exchange + 通配 |
| 延迟消息 | 特殊 | 不支持（需变通） | 延迟插件 |
| 优先队列 | 特殊 | 不支持 | x-max-priority |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '订阅方要用独立的 group 名',
       '两个服务用同一个 group 名订阅同一个 topic，会变成「竞争消费」——每个服务只收到一部分消息，两边数据都不全，而且极难排查。约定 group 名带服务名（order-service、point-service），不要用默认生成的随机名，也不要多个服务共用一个。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '订阅方要用独立的 group 名', body_md = '两个服务用同一个 group 名订阅同一个 topic，会变成「竞争消费」——每个服务只收到一部分消息，两边数据都不全，而且极难排查。约定 group 名带服务名（order-service、point-service），不要用默认生成的随机名，也不要多个服务共用一个。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-queue-vs-topic') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '分区键决定消息落到哪个分区，也决定了顺序保证的范围和负载是否均衡。键选得对，同一实体的消息严格有序且分布均匀；键选得不对，要么全部挤在一个分区（热点），要么顺序保证失效。这是消息队列设计里最需要想清楚的一个参数。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '分区键决定消息落到哪个分区，也决定了顺序保证的范围和负载是否均衡。键选得对，同一实体的消息严格有序且分布均匀；键选得不对，要么全部挤在一个分区（热点），要么顺序保证失效。这是消息队列设计里最需要想清楚的一个参数。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '分区键的几种选法',
       '// 1. 按业务实体（推荐）：保证同一订单/账户有序
record = new ProducerRecord<>("order-events", orderId, event);

// 2. 不设键：轮询分区，负载最均衡，但无序
record = new ProducerRecord<>("logs", event);

// 3. 显式指定分区：精确控制，但要自己保证均衡
record = new ProducerRecord<>("events", partition, key, event);

// 4. 复合键：既要顺序又要分散
//    用「租户 + 实体」做键，同一租户的同一实体有序
String key = tenantId + ":" + orderId;

// 反面案例：用低基数字段做键 -> 全部挤在一个分区
// new ProducerRecord<>("orders", order.getStatus(), event);
// status 只有几个值，99% 的消息进了同一个分区', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '分区键的几种选法', body_md = '// 1. 按业务实体（推荐）：保证同一订单/账户有序
record = new ProducerRecord<>("order-events", orderId, event);

// 2. 不设键：轮询分区，负载最均衡，但无序
record = new ProducerRecord<>("logs", event);

// 3. 显式指定分区：精确控制，但要自己保证均衡
record = new ProducerRecord<>("events", partition, key, event);

// 4. 复合键：既要顺序又要分散
//    用「租户 + 实体」做键，同一租户的同一实体有序
String key = tenantId + ":" + orderId;

// 反面案例：用低基数字段做键 -> 全部挤在一个分区
// new ProducerRecord<>("orders", order.getStatus(), event);
// status 只有几个值，99% 的消息进了同一个分区'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '热点是最常见的分区问题：用「省份」「状态」「渠道」这类低基数字段做键，消息会集中到少数分区，其他分区空闲。表现是「整体 lag 不高，但某个分区 lag 一直涨」。排查方法是看每个分区的 lag 分布，如果严重不均，基本就是键的问题或者消息量本身有倾斜。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '热点是最常见的分区问题：用「省份」「状态」「渠道」这类低基数字段做键，消息会集中到少数分区，其他分区空闲。表现是「整体 lag 不高，但某个分区 lag 一直涨」。排查方法是看每个分区的 lag 分布，如果严重不均，基本就是键的问题或者消息量本身有倾斜。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '分区键选择',
       '| 键类型 | 顺序保证 | 均衡性 | 适用 |
| --- | --- | --- | --- |
| 业务主键（订单号） | 实体级有序 | 好 | 订单、支付事件 |
| 不设键 | 无 | 最好 | 日志、埋点 |
| 低基数字段 | 全局有序 | 差（热点） | 不推荐 |
| 复合键 | 子集有序 | 中 | 多租户 |
| 随机数 | 无 | 最好 | 无顺序要求的批量任务 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '分区键选择', body_md = '| 键类型 | 顺序保证 | 均衡性 | 适用 |
| --- | --- | --- | --- |
| 业务主键（订单号） | 实体级有序 | 好 | 订单、支付事件 |
| 不设键 | 无 | 最好 | 日志、埋点 |
| 低基数字段 | 全局有序 | 差（热点） | 不推荐 |
| 复合键 | 子集有序 | 中 | 多租户 |
| 随机数 | 无 | 最好 | 无顺序要求的批量任务 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '分区数不能随便改',
       '增加分区会改变 key 到分区的映射，原来同一个订单的消息可能落到新分区，顺序保证在扩容那一刻断裂，而且消费端如果有按分区的本地状态也会错乱。所以分区数要在建 topic 时按未来一两年的量估好，真需要扩的时候选在低峰期并接受短暂的顺序风险。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '分区数不能随便改', body_md = '增加分区会改变 key 到分区的映射，原来同一个订单的消息可能落到新分区，顺序保证在扩容那一刻断裂，而且消费端如果有按分区的本地状态也会错乱。所以分区数要在建 topic 时按未来一两年的量估好，真需要扩的时候选在低峰期并接受短暂的顺序风险。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-partition-key') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '「订单创建后要通知积分、短信、推荐、风控」——四个下游各收一份，互不影响。这是广播场景，也是 MQ 解耦价值最直接的体现：以后再加一个「优惠券」服务，只要新起一个消费组，生产方一行代码都不用改。对比之前：每加一个下游就改一次下单接口，改一次就要回归一次。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「订单创建后要通知积分、短信、推荐、风控」——四个下游各收一份，互不影响。这是广播场景，也是 MQ 解耦价值最直接的体现：以后再加一个「优惠券」服务，只要新起一个消费组，生产方一行代码都不用改。对比之前：每加一个下游就改一次下单接口，改一次就要回归一次。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '一个事件、多个消费组',
       '// 生产方：只发一次，不关心谁在听
kafkaTemplate.send("order.created", orderId, event);

// 消费组 A：积分
@KafkaListener(topics = "order.created", groupId = "point-service")
public void addPoints(OrderCreatedEvent e) { ... }

// 消费组 B：短信
@KafkaListener(topics = "order.created", groupId = "sms-service")
public void sendSms(OrderCreatedEvent e) { ... }

// 消费组 C：推荐（可以慢，可以失败，不影响主流程）
@KafkaListener(topics = "order.created", groupId = "recommend-service")
public void updateProfile(OrderCreatedEvent e) { ... }

// 关键：每个组的 lag 独立监控
// 推荐组积压不该影响积分组的告警阈值', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '一个事件、多个消费组', body_md = '// 生产方：只发一次，不关心谁在听
kafkaTemplate.send("order.created", orderId, event);

// 消费组 A：积分
@KafkaListener(topics = "order.created", groupId = "point-service")
public void addPoints(OrderCreatedEvent e) { ... }

// 消费组 B：短信
@KafkaListener(topics = "order.created", groupId = "sms-service")
public void sendSms(OrderCreatedEvent e) { ... }

// 消费组 C：推荐（可以慢，可以失败，不影响主流程）
@KafkaListener(topics = "order.created", groupId = "recommend-service")
public void updateProfile(OrderCreatedEvent e) { ... }

// 关键：每个组的 lag 独立监控
// 推荐组积压不该影响积分组的告警阈值'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '广播的一个副作用是「事件格式成了契约」：一旦发布，多个消费方依赖它的字段，改字段就等于改公共 API。所以事件应该设计成「只增不改」——新增字段可以（消费方忽略未知字段），删除或改语义必须发新版本事件（order.created.v2），让消费方自己决定何时迁移。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '广播的一个副作用是「事件格式成了契约」：一旦发布，多个消费方依赖它的字段，改字段就等于改公共 API。所以事件应该设计成「只增不改」——新增字段可以（消费方忽略未知字段），删除或改语义必须发新版本事件（order.created.v2），让消费方自己决定何时迁移。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '广播场景的注意点',
       '| 事项 | 做法 | 原因 |
| --- | --- | --- |
| 组名唯一 | 带服务名前缀 | 避免竞争消费 |
| 格式演进 | 只增字段 | 兼容老消费方 |
| 独立监控 | 每组单独 lag 告警 | 互不干扰 |
| 失败隔离 | 各自重试与死信 | 一个挂了不影响其他 |
| 幂等 | 每组自己实现 | 重复投递是常态 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '广播场景的注意点', body_md = '| 事项 | 做法 | 原因 |
| --- | --- | --- |
| 组名唯一 | 带服务名前缀 | 避免竞争消费 |
| 格式演进 | 只增字段 | 兼容老消费方 |
| 独立监控 | 每组单独 lag 告警 | 互不干扰 |
| 失败隔离 | 各自重试与死信 | 一个挂了不影响其他 |
| 幂等 | 每组自己实现 | 重复投递是常态 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别让广播变成隐藏的同步调用',
       '广播之后如果有「等所有消费方完成」的需求，就退化成同步了——而且比同步更糟，因为你不知道谁在消费、什么时候完成。真需要汇总结果时，用另一种模式：各消费方完成后发一个「已完成」事件，由一个协调者聚合，或者干脆用同步接口 + 超时控制。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别让广播变成隐藏的同步调用', body_md = '广播之后如果有「等所有消费方完成」的需求，就退化成同步了——而且比同步更糟，因为你不知道谁在消费、什么时候完成。真需要汇总结果时，用另一种模式：各消费方完成后发一个「已完成」事件，由一个协调者聚合，或者干脆用同步接口 + 超时控制。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-broadcast') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Kafka、RabbitMQ、RocketMQ 是三种最常见的选择，它们的差异不在「功能多少」，而在「为哪种场景优化」。Kafka 为高吞吐日志流优化，RabbitMQ 为灵活路由与低延迟优化，RocketMQ 在两者之间并补上了事务消息与延迟消息。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Kafka、RabbitMQ、RocketMQ 是三种最常见的选择，它们的差异不在「功能多少」，而在「为哪种场景优化」。Kafka 为高吞吐日志流优化，RabbitMQ 为灵活路由与低延迟优化，RocketMQ 在两者之间并补上了事务消息与延迟消息。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, '三者的定位差异',
       'Kafka
  模型：分区日志，顺序追加，消费者按 offset 拉取
  强项：百万级吞吐、可回放、生态（Streams/Connect）
  弱项：路由能力弱、延迟消息不支持、运维偏重
  适合：日志采集、埋点、事件流、CDC

RabbitMQ
  模型：exchange 路由到 queue，push 给消费者
  强项：灵活路由（direct/topic/fanout）、低延迟、管理界面好
  弱项：单队列吞吐有上限、大量积压时性能下降明显
  适合：业务消息、任务分发、RPC 替代

RocketMQ
  模型：topic + queue，类似 Kafka 但更偏业务
  强项：事务消息、延迟消息、消息轨迹、顺序消息
  弱项：社区与生态小于 Kafka，运维需要经验
  适合：电商交易、金融场景（阿里系实践多）', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '三者的定位差异', body_md = 'Kafka
  模型：分区日志，顺序追加，消费者按 offset 拉取
  强项：百万级吞吐、可回放、生态（Streams/Connect）
  弱项：路由能力弱、延迟消息不支持、运维偏重
  适合：日志采集、埋点、事件流、CDC

RabbitMQ
  模型：exchange 路由到 queue，push 给消费者
  强项：灵活路由（direct/topic/fanout）、低延迟、管理界面好
  弱项：单队列吞吐有上限、大量积压时性能下降明显
  适合：业务消息、任务分发、RPC 替代

RocketMQ
  模型：topic + queue，类似 Kafka 但更偏业务
  强项：事务消息、延迟消息、消息轨迹、顺序消息
  弱项：社区与生态小于 Kafka，运维需要经验
  适合：电商交易、金融场景（阿里系实践多）'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '选型的实际决策顺序：先看「有没有事务消息/延迟消息的硬需求」（有就排除 Kafka），再看「峰值吞吐是否超过十万级」（是就排除 RabbitMQ），最后看团队熟悉度和运维能力。用错了典型症状：用 RabbitMQ 扛日志流，队列一积压就雪崩；用 Kafka 做延迟任务，得自己实现定时扫描，绕一大圈。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '选型的实际决策顺序：先看「有没有事务消息/延迟消息的硬需求」（有就排除 Kafka），再看「峰值吞吐是否超过十万级」（是就排除 RabbitMQ），最后看团队熟悉度和运维能力。用错了典型症状：用 RabbitMQ 扛日志流，队列一积压就雪崩；用 Kafka 做延迟任务，得自己实现定时扫描，绕一大圈。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '选型对照',
       '| 维度 | Kafka | RabbitMQ | RocketMQ |
| --- | --- | --- | --- |
| 吞吐 | 极高（十万级+） | 中（万级） | 高（十万级） |
| 延迟 | 毫秒级 | 微秒到毫秒 | 毫秒级 |
| 路由能力 | 弱 | 强 | 中 |
| 事务消息 | 有（但语义不同） | 无 | 有 |
| 延迟消息 | 不支持 | 插件支持 | 原生支持 |
| 消息回放 | 支持（按 offset） | 不支持 | 支持 |
| 运维复杂度 | 高 | 低 | 中高 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '选型对照', body_md = '| 维度 | Kafka | RabbitMQ | RocketMQ |
| --- | --- | --- | --- |
| 吞吐 | 极高（十万级+） | 中（万级） | 高（十万级） |
| 延迟 | 毫秒级 | 微秒到毫秒 | 毫秒级 |
| 路由能力 | 弱 | 强 | 中 |
| 事务消息 | 有（但语义不同） | 无 | 有 |
| 延迟消息 | 不支持 | 插件支持 | 原生支持 |
| 消息回放 | 支持（按 offset） | 不支持 | 支持 |
| 运维复杂度 | 高 | 低 | 中高 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别为了「以后可能要」上重型方案',
       '业务量只有每秒几十条，上 Kafka 集群 + ZooKeeper/KRaft + 监控，运维成本远超收益。这个阶段用 RabbitMQ 单节点甚至数据库表都够。选型的正确姿势是「按现在的量选，留出十倍余量」，而不是「按想象中的未来选」——真到那个量级，架构本来就要重做。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别为了「以后可能要」上重型方案', body_md = '业务量只有每秒几十条，上 Kafka 集群 + ZooKeeper/KRaft + 监控，运维成本远超收益。这个阶段用 RabbitMQ 单节点甚至数据库表都够。选型的正确姿势是「按现在的量选，留出十倍余量」，而不是「按想象中的未来选」——真到那个量级，架构本来就要重做。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-product-compare') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'MQ 不是架构的默认选项。有很多场景用了反而更糟：需要强一致的（转账扣款）、需要立即返回结果的（登录校验）、调用关系稳定的（内部两个服务一对一）、量很小的（每天几百条）。这些场景用同步调用，代码更简单、排查更容易。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'MQ 不是架构的默认选项。有很多场景用了反而更糟：需要强一致的（转账扣款）、需要立即返回结果的（登录校验）、调用关系稳定的（内部两个服务一对一）、量很小的（每天几百条）。这些场景用同步调用，代码更简单、排查更容易。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, '几个「看起来该用、其实不该用」的例子',
       '反例 1：用 MQ 做服务间查询
  A 发消息问 B「这个用户等级是多少」，B 回一条消息
  -> 这是 RPC，用 MQ 实现等于自己造了个没有超时和错误码的 RPC

反例 2：用 MQ 保证「必须成功」的操作
  扣款、库存扣减放进消息里异步做
  -> 用户看到「下单成功」但实际可能扣款失败，只能事后补偿

反例 3：用 MQ 解耦两个强耦合的模块
  同一个服务的两个类之间发消息
  -> 进程内调用即可，加消息只是增加了故障点

反例 4：每天几百条数据的同步
  -> 定时任务拉一次更简单，还能重跑', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '几个「看起来该用、其实不该用」的例子', body_md = '反例 1：用 MQ 做服务间查询
  A 发消息问 B「这个用户等级是多少」，B 回一条消息
  -> 这是 RPC，用 MQ 实现等于自己造了个没有超时和错误码的 RPC

反例 2：用 MQ 保证「必须成功」的操作
  扣款、库存扣减放进消息里异步做
  -> 用户看到「下单成功」但实际可能扣款失败，只能事后补偿

反例 3：用 MQ 解耦两个强耦合的模块
  同一个服务的两个类之间发消息
  -> 进程内调用即可，加消息只是增加了故障点

反例 4：每天几百条数据的同步
  -> 定时任务拉一次更简单，还能重跑'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '判断的关键是「失败能不能重来」和「用户能不能等」。能重来、能等的，适合异步；不能重来（扣款）、不能等（登录），必须同步。另外「调用关系是否真的会变」也很重要——如果两个服务注定一起演进、一起发布，那用 MQ 解耦只是给自己增加复杂度。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '判断的关键是「失败能不能重来」和「用户能不能等」。能重来、能等的，适合异步；不能重来（扣款）、不能等（登录），必须同步。另外「调用关系是否真的会变」也很重要——如果两个服务注定一起演进、一起发布，那用 MQ 解耦只是给自己增加复杂度。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '该不该用 MQ',
       '| 场景 | 建议 | 理由 |
| --- | --- | --- |
| 发送通知、短信、邮件 | 用 | 失败可重试，用户可等 |
| 数据同步到搜索/数仓 | 用 | 允许延迟，量大 |
| 削峰（秒杀） | 用 | 瞬时流量远大于处理能力 |
| 扣款、扣库存 | 不用 | 必须强一致、立即知道结果 |
| 服务间查询 | 不用 | 是 RPC，需要超时与返回值 |
| 单机内模块解耦 | 不用 | 加消息只增加故障点 |
| 每日几百条的同步 | 不用 | 定时任务更简单 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '该不该用 MQ', body_md = '| 场景 | 建议 | 理由 |
| --- | --- | --- |
| 发送通知、短信、邮件 | 用 | 失败可重试，用户可等 |
| 数据同步到搜索/数仓 | 用 | 允许延迟，量大 |
| 削峰（秒杀） | 用 | 瞬时流量远大于处理能力 |
| 扣款、扣库存 | 不用 | 必须强一致、立即知道结果 |
| 服务间查询 | 不用 | 是 RPC，需要超时与返回值 |
| 单机内模块解耦 | 不用 | 加消息只增加故障点 |
| 每日几百条的同步 | 不用 | 定时任务更简单 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '引入 MQ 前先写清楚「谁来处理失败」',
       '上线一个 MQ 链路，必然会有消息处理失败的那一天。如果回答不出「失败了谁收到通知、怎么重放、数据怎么补」，那这条链路就不该上线。很多团队是在第一次丢数据之后才补这些，代价是用户投诉和手工补数。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '引入 MQ 前先写清楚「谁来处理失败」', body_md = '上线一个 MQ 链路，必然会有消息处理失败的那一天。如果回答不出「失败了谁收到通知、怎么重放、数据怎么补」，那这条链路就不该上线。很多团队是在第一次丢数据之后才补这些，代价是用户投诉和手工补数。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-when-not-to-use') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '消息队列最核心的运维指标是消费延迟（lag）：还有多少消息没被处理、按当前速度要多久才能消化完。前者是「量」，后者是「时间」——告警应该基于时间，因为「积压 10 万条」对高频 topic 是几秒钟的事，对低频 topic 可能是十小时。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '消息队列最核心的运维指标是消费延迟（lag）：还有多少消息没被处理、按当前速度要多久才能消化完。前者是「量」，后者是「时间」——告警应该基于时间，因为「积压 10 万条」对高频 topic 是几秒钟的事，对低频 topic 可能是十小时。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'bash', '查看与告警',
       '# Kafka：查看各消费组的积压
kafka-consumer-groups.sh --bootstrap-server localhost:9092 \
  --describe --group point-service
# 关注 LAG 列与 CONSUMER-ID 是否为空（空说明没有活跃消费者）

# 按时间估算：lag / 消费速率 = 预计消化时间
# 消费速率可以从 offset 差值算出来

# Prometheus 告警：预计消化时间超过 10 分钟
# (kafka_consumergroup_lag
#   / ignoring(group) group:rate(kafka_consumergroup_current_offset[5m]))
#   > 600

# RabbitMQ：看队列深度与消费者数
rabbitmqctl list_queues name messages consumers
# consumers 为 0 且 messages 在涨 = 消费者挂了', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '查看与告警', body_md = '# Kafka：查看各消费组的积压
kafka-consumer-groups.sh --bootstrap-server localhost:9092 \
  --describe --group point-service
# 关注 LAG 列与 CONSUMER-ID 是否为空（空说明没有活跃消费者）

# 按时间估算：lag / 消费速率 = 预计消化时间
# 消费速率可以从 offset 差值算出来

# Prometheus 告警：预计消化时间超过 10 分钟
# (kafka_consumergroup_lag
#   / ignoring(group) group:rate(kafka_consumergroup_current_offset[5m]))
#   > 600

# RabbitMQ：看队列深度与消费者数
rabbitmqctl list_queues name messages consumers
# consumers 为 0 且 messages 在涨 = 消费者挂了'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '「consumers = 0」比「lag 大」更紧急：后者可能只是慢，前者是完全没人消费，积压会无限增长直到打满队列。所以监控要有两条线：消费组是否存活（有无活跃成员）、积压消化时间是否超阈值。前者是可用性问题，后者是容量问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '「consumers = 0」比「lag 大」更紧急：后者可能只是慢，前者是完全没人消费，积压会无限增长直到打满队列。所以监控要有两条线：消费组是否存活（有无活跃成员）、积压消化时间是否超阈值。前者是可用性问题，后者是容量问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '积压相关指标',
       '| 指标 | 含义 | 告警阈值建议 |
| --- | --- | --- |
| lag | 未处理消息数 | 按业务定，看趋势 |
| 预计消化时间 | lag / 速率 | 超过 10 分钟 |
| 活跃消费者数 | 是否有人在消费 | 为 0 立即告警 |
| 生产速率 | 每秒入队 | 突增 3 倍 |
| 消费速率 | 每秒处理 | 掉到 0 |
| 死信数量 | 处理失败转出 | 大于 0 即关注 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '积压相关指标', body_md = '| 指标 | 含义 | 告警阈值建议 |
| --- | --- | --- |
| lag | 未处理消息数 | 按业务定，看趋势 |
| 预计消化时间 | lag / 速率 | 超过 10 分钟 |
| 活跃消费者数 | 是否有人在消费 | 为 0 立即告警 |
| 生产速率 | 每秒入队 | 突增 3 倍 |
| 消费速率 | 每秒处理 | 掉到 0 |
| 死信数量 | 处理失败转出 | 大于 0 即关注 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '告警要看趋势，不看绝对值',
       '「lag > 10000」这种静态阈值几乎总是错的：业务高峰期正常积压就可能上万，半夜积压 100 条反而说明有问题。更好的做法是告警「预计消化时间」和「lag 持续上涨的时长」，这两个指标与业务量无关，跨服务通用。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '告警要看趋势，不看绝对值', body_md = '「lag > 10000」这种静态阈值几乎总是错的：业务高峰期正常积压就可能上万，半夜积压 100 条反而说明有问题。更好的做法是告警「预计消化时间」和「lag 持续上涨的时长」，这两个指标与业务量无关，跨服务通用。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-lag-monitor') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '消息队列的容量规划有三个数要算清楚：每天的消息量与字节数、峰值倍率、保留时长。三者相乘就是存储需求。算漏了保留时长是最常见的错误——按日均量估了磁盘，结果配了 7 天保留，实际需要 7 倍空间。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '消息队列的容量规划有三个数要算清楚：每天的消息量与字节数、峰值倍率、保留时长。三者相乘就是存储需求。算漏了保留时长是最常见的错误——按日均量估了磁盘，结果配了 7 天保留，实际需要 7 倍空间。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, '容量估算示例',
       '已知：
  日均消息 2000 万条，平均每条 1.5KB（含 key 与头）
  峰值是均值的 5 倍（大促）
  保留 7 天，3 副本

计算：
  日数据量 = 2000万 * 1.5KB = 30GB
  7 天     = 210GB
  3 副本   = 630GB
  预留 30% = 820GB

  峰值写入带宽 = 30GB/86400 * 5 ≈ 1.7MB/s（很小）
  但峰值消息速率 = 2000万/86400 * 5 ≈ 1160 条/秒

结论：磁盘不是瓶颈，消息速率和分区数才是
  分区数 >= 峰值速率 / 单分区处理能力', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '容量估算示例', body_md = '已知：
  日均消息 2000 万条，平均每条 1.5KB（含 key 与头）
  峰值是均值的 5 倍（大促）
  保留 7 天，3 副本

计算：
  日数据量 = 2000万 * 1.5KB = 30GB
  7 天     = 210GB
  3 副本   = 630GB
  预留 30% = 820GB

  峰值写入带宽 = 30GB/86400 * 5 ≈ 1.7MB/s（很小）
  但峰值消息速率 = 2000万/86400 * 5 ≈ 1160 条/秒

结论：磁盘不是瓶颈，消息速率和分区数才是
  分区数 >= 峰值速率 / 单分区处理能力'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '上面这个例子说明一个反直觉的结论：小消息高频率的场景，瓶颈往往不是磁盘而是「每秒消息数」——每条消息都有固定的处理开销（索引、确认、网络往返），消息越小，这部分开销占比越高。所以评估容量要同时算「字节/秒」和「条/秒」，取先到瓶颈的那个。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '上面这个例子说明一个反直觉的结论：小消息高频率的场景，瓶颈往往不是磁盘而是「每秒消息数」——每条消息都有固定的处理开销（索引、确认、网络往返），消息越小，这部分开销占比越高。所以评估容量要同时算「字节/秒」和「条/秒」，取先到瓶颈的那个。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '容量规划要点',
       '| 维度 | 怎么算 | 常见误区 |
| --- | --- | --- |
| 存储 | 日量 × 保留天数 × 副本数 | 忘乘副本与保留天数 |
| 写入带宽 | 峰值字节/秒 | 只看均值 |
| 消息速率 | 峰值条/秒 | 忽略小消息的固定开销 |
| 分区数 | 峰值速率 / 单分区能力 | 建少了后期难扩 |
| 网络 | 跨机架/跨机房流量 | 忽略副本同步流量 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '容量规划要点', body_md = '| 维度 | 怎么算 | 常见误区 |
| --- | --- | --- |
| 存储 | 日量 × 保留天数 × 副本数 | 忘乘副本与保留天数 |
| 写入带宽 | 峰值字节/秒 | 只看均值 |
| 消息速率 | 峰值条/秒 | 忽略小消息的固定开销 |
| 分区数 | 峰值速率 / 单分区能力 | 建少了后期难扩 |
| 网络 | 跨机架/跨机房流量 | 忽略副本同步流量 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '副本数不是越多越安全',
       '3 副本能容忍 1 台机器挂掉，5 副本能容忍 2 台，但每次写入都要等更多副本确认，延迟和网络流量都上升。大多数场景 3 副本足够，更重要的是「跨机架分布」——副本都在同一机架，机架断电就全没了。配置 broker.rack 让副本分散，比加副本数更有效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '副本数不是越多越安全', body_md = '3 副本能容忍 1 台机器挂掉，5 副本能容忍 2 台，但每次写入都要等更多副本确认，延迟和网络流量都上升。大多数场景 3 副本足够，更重要的是「跨机架分布」——副本都在同一机架，机架断电就全没了。配置 broker.rack 让副本分散，比加副本数更有效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-capacity') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '事务消息解决的是「本地事务与发消息要么都成功、要么都失败」。RocketMQ 的做法是两阶段：先发一条「半消息」（对消费者不可见），本地事务执行成功后提交，失败则回滚；如果 broker 长时间没收到确认，会反查生产者的本地事务状态。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '事务消息解决的是「本地事务与发消息要么都成功、要么都失败」。RocketMQ 的做法是两阶段：先发一条「半消息」（对消费者不可见），本地事务执行成功后提交，失败则回滚；如果 broker 长时间没收到确认，会反查生产者的本地事务状态。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'java', '事务消息的执行流程',
       '// 1. 发送半消息
TransactionMQProducer producer = new TransactionMQProducer("order-producer");
producer.setTransactionListener(new TransactionListener() {

    // 2. 半消息发送成功后，执行本地事务
    @Override
    public LocalTransactionState executeLocalTransaction(Message msg, Object arg) {
        try {
            orderService.create((OrderReq) arg);
            return LocalTransactionState.COMMIT_MESSAGE;
        } catch (Exception e) {
            return LocalTransactionState.ROLLBACK_MESSAGE;
        }
    }

    // 3. broker 反查：本地事务到底成没成
    @Override
    public LocalTransactionState checkLocalTransaction(MessageExt msg) {
        boolean exists = orderRepo.existsByOrderNo(msg.getKeys());
        return exists ? LocalTransactionState.COMMIT_MESSAGE
                       : LocalTransactionState.ROLLBACK_MESSAGE;
    }
});
producer.sendMessageInTransaction(msg, req);', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '事务消息的执行流程', body_md = '// 1. 发送半消息
TransactionMQProducer producer = new TransactionMQProducer("order-producer");
producer.setTransactionListener(new TransactionListener() {

    // 2. 半消息发送成功后，执行本地事务
    @Override
    public LocalTransactionState executeLocalTransaction(Message msg, Object arg) {
        try {
            orderService.create((OrderReq) arg);
            return LocalTransactionState.COMMIT_MESSAGE;
        } catch (Exception e) {
            return LocalTransactionState.ROLLBACK_MESSAGE;
        }
    }

    // 3. broker 反查：本地事务到底成没成
    @Override
    public LocalTransactionState checkLocalTransaction(MessageExt msg) {
        boolean exists = orderRepo.existsByOrderNo(msg.getKeys());
        return exists ? LocalTransactionState.COMMIT_MESSAGE
                       : LocalTransactionState.ROLLBACK_MESSAGE;
    }
});
producer.sendMessageInTransaction(msg, req);'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '反查接口是事务消息的关键：生产者可能在「本地事务已提交但还没来得及回复 broker」时崩溃，这时 broker 会周期性反查，通过查询本地数据（订单是否存在）来判断该提交还是回滚。所以反查逻辑必须幂等且只读，不能依赖内存状态——进程已经重启过了。这也是为什么反查通常靠「查数据库里有没有这条业务记录」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '反查接口是事务消息的关键：生产者可能在「本地事务已提交但还没来得及回复 broker」时崩溃，这时 broker 会周期性反查，通过查询本地数据（订单是否存在）来判断该提交还是回滚。所以反查逻辑必须幂等且只读，不能依赖内存状态——进程已经重启过了。这也是为什么反查通常靠「查数据库里有没有这条业务记录」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '几种一致性方案的取舍',
       '| 方案 | 一致性 | 侵入性 | 依赖 |
| --- | --- | --- | --- |
| 事务消息 | 强（不丢不重） | 中 | RocketMQ |
| 本地消息表 | 强（至少一次） | 中 | 只需数据库 |
| CDC 订阅 binlog | 强（最终一致） | 低（业务无感） | Debezium 等 |
| 先写库再发消息 | 弱（可能丢） | 低 | 无 |
| 定时对账 | 兜底 | 低 | 定时任务 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '几种一致性方案的取舍', body_md = '| 方案 | 一致性 | 侵入性 | 依赖 |
| --- | --- | --- | --- |
| 事务消息 | 强（不丢不重） | 中 | RocketMQ |
| 本地消息表 | 强（至少一次） | 中 | 只需数据库 |
| CDC 订阅 binlog | 强（最终一致） | 低（业务无感） | Debezium 等 |
| 先写库再发消息 | 弱（可能丢） | 低 | 无 |
| 定时对账 | 兜底 | 低 | 定时任务 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '事务消息也不保证消费只一次',
       '事务消息保证的是「消息会不会被发出去」这件事与本地事务一致，但消费端的重复投递依然存在（至少一次）。所以消费方仍要幂等——不要以为用了事务消息就可以不做幂等，这是两个不同层面的问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '事务消息也不保证消费只一次', body_md = '事务消息保证的是「消息会不会被发出去」这件事与本地事务一致，但消费端的重复投递依然存在（至少一次）。所以消费方仍要幂等——不要以为用了事务消息就可以不做幂等，这是两个不同层面的问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-transaction-message') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '引入 MQ 之后，「下单成功」和「积分到账」之间就有了时间差。这不是缺陷，是设计选择——但这个选择必须让用户和业务方都清楚。落地的关键是三件事：状态可见（用户知道在处理中）、失败可补偿（系统能自愈）、数据可对账（差异能被发现）。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '引入 MQ 之后，「下单成功」和「积分到账」之间就有了时间差。这不是缺陷，是设计选择——但这个选择必须让用户和业务方都清楚。落地的关键是三件事：状态可见（用户知道在处理中）、失败可补偿（系统能自愈）、数据可对账（差异能被发现）。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'sql', '对账与补偿',
       '-- 1. 中间态超时扫描：找出卡住的数据
SELECT id, order_no, status, updated_at
  FROM orders
 WHERE status IN (''CREATED'', ''POINTS_PENDING'')
   AND updated_at < NOW() - INTERVAL 5 MINUTE
 LIMIT 200;

-- 2. 每日对账：业务表与下游表比对
SELECT o.order_no, o.amount, p.points
  FROM orders o
  LEFT JOIN user_points p ON p.order_no = o.order_no
 WHERE o.created_at >= CURDATE() - INTERVAL 1 DAY
   AND o.status = ''COMPLETED''
   AND (p.order_no IS NULL OR p.points <> o.amount)
 LIMIT 100;

-- 3. 补偿动作记录，避免重复补偿
INSERT INTO compensation_log (biz_no, action, result, created_at)
VALUES (''O20261201001'', ''ADD_POINTS'', ''SUCCESS'', NOW());', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '对账与补偿', body_md = '-- 1. 中间态超时扫描：找出卡住的数据
SELECT id, order_no, status, updated_at
  FROM orders
 WHERE status IN (''CREATED'', ''POINTS_PENDING'')
   AND updated_at < NOW() - INTERVAL 5 MINUTE
 LIMIT 200;

-- 2. 每日对账：业务表与下游表比对
SELECT o.order_no, o.amount, p.points
  FROM orders o
  LEFT JOIN user_points p ON p.order_no = o.order_no
 WHERE o.created_at >= CURDATE() - INTERVAL 1 DAY
   AND o.status = ''COMPLETED''
   AND (p.order_no IS NULL OR p.points <> o.amount)
 LIMIT 100;

-- 3. 补偿动作记录，避免重复补偿
INSERT INTO compensation_log (biz_no, action, result, created_at)
VALUES (''O20261201001'', ''ADD_POINTS'', ''SUCCESS'', NOW());'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '对账是最终一致系统的最后一道防线：不管 MQ 多可靠、幂等多严密，总会有漏网的消息（人为误操作、代码 bug、极端故障）。每天跑一次对账，把差异捞出来，比等用户投诉要主动得多。对账的粒度要按业务重要性定——资金类必须逐笔对，积分类可以按汇总对，日志类根本不用对。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '对账是最终一致系统的最后一道防线：不管 MQ 多可靠、幂等多严密，总会有漏网的消息（人为误操作、代码 bug、极端故障）。每天跑一次对账，把差异捞出来，比等用户投诉要主动得多。对账的粒度要按业务重要性定——资金类必须逐笔对，积分类可以按汇总对，日志类根本不用对。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '最终一致的保障层次',
       '| 层次 | 手段 | 覆盖的问题 |
| --- | --- | --- |
| 预防 | 事务消息 / 本地消息表 | 消息丢失 |
| 消化 | 幂等消费 | 重复投递 |
| 自愈 | 失败重试 + 死信重放 | 临时故障 |
| 兜底 | 中间态扫描 + 补偿 | 卡住的数据 |
| 发现 | 定时对账 | 所有未知差异 |', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '最终一致的保障层次', body_md = '| 层次 | 手段 | 覆盖的问题 |
| --- | --- | --- |
| 预防 | 事务消息 / 本地消息表 | 消息丢失 |
| 消化 | 幂等消费 | 重复投递 |
| 自愈 | 失败重试 + 死信重放 | 临时故障 |
| 兜底 | 中间态扫描 + 补偿 | 卡住的数据 |
| 发现 | 定时对账 | 所有未知差异 |'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '对账结果要有「差异率」指标',
       '每天对出 3 条差异和 3000 条差异，处理方式完全不同。把差异数除以总量做成指标，盯住趋势：从 0.01% 涨到 0.5% 时就去查，而不是等到用户投诉。差异明细要能一键导出给业务方核对——对账系统最耗时的工作往往不是比对，而是把差异解释清楚。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '对账结果要有「差异率」指标', body_md = '每天对出 3 条差异和 3000 条差异，处理方式完全不同。把差异数除以总量做成指标，盯住趋势：从 0.01% 涨到 0.5% 时就去查，而不是等到用户投诉。差异明细要能一键导出给业务方核对——对账系统最耗时的工作往往不是比对，而是把差异解释清楚。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'mq-basics' AND l.slug = 'mq-eventual-consistency') AND sort_order > 5;

