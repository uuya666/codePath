-- 成长值运营配置 + 面试语音附件

CREATE TABLE IF NOT EXISTS growth_action_config (
    action_code       VARCHAR(64)  PRIMARY KEY,
    label             VARCHAR(64)  NOT NULL,
    points            INT          NOT NULL,
    ability_dimension VARCHAR(32)  NULL,
    enabled           BOOLEAN      NOT NULL DEFAULT TRUE,
    updated_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO growth_action_config(action_code, label, points, ability_dimension, enabled, updated_at)
SELECT 'CHECKIN', '每日打卡', 5, 'consistency', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM growth_action_config WHERE action_code = 'CHECKIN');

INSERT INTO growth_action_config(action_code, label, points, ability_dimension, enabled, updated_at)
SELECT 'LESSON_COMPLETE', '完成章节', 10, 'knowledge', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM growth_action_config WHERE action_code = 'LESSON_COMPLETE');

INSERT INTO growth_action_config(action_code, label, points, ability_dimension, enabled, updated_at)
SELECT 'JUDGE_AC', '判题 AC', 15, 'coding', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM growth_action_config WHERE action_code = 'JUDGE_AC');

INSERT INTO growth_action_config(action_code, label, points, ability_dimension, enabled, updated_at)
SELECT 'INTERVIEW_COMPLETE', '完成面试', 25, 'interview', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM growth_action_config WHERE action_code = 'INTERVIEW_COMPLETE');

INSERT INTO growth_action_config(action_code, label, points, ability_dimension, enabled, updated_at)
SELECT 'COMMUNITY_POST', '社区发帖', 8, 'community', TRUE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM growth_action_config WHERE action_code = 'COMMUNITY_POST');

ALTER TABLE interview_message ADD COLUMN audio_uri VARCHAR(512) NULL;
