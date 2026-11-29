-- 移除比赛模块：表与 submission.contest_id（保留历史 V17/V18 迁移记录）

DROP TABLE IF EXISTS contest_registration;
DROP TABLE IF EXISTS contest_problem;
DROP TABLE IF EXISTS contest;

DROP INDEX IF EXISTS idx_submission_contest;
ALTER TABLE submission DROP COLUMN IF EXISTS contest_id;
