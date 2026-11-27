-- 补充可选学习路线，支撑 MVP-01「选择一条学习路线」

INSERT INTO learning_path (id, name, target_role, prepare_weeks, description)
SELECT 2, '前端校招基础路线', '前端', 10, '覆盖前端、接口与面试宝典的基础闭环'
WHERE NOT EXISTS (SELECT 1 FROM learning_path WHERE id = 2);

INSERT INTO learning_path (id, name, target_role, prepare_weeks, description)
SELECT 3, '测试与质量保障路线', '测试', 8, '覆盖测试、接口与运维相关基础内容'
WHERE NOT EXISTS (SELECT 1 FROM learning_path WHERE id = 3);
