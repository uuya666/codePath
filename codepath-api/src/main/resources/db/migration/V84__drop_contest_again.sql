-- 再次移除比赛模块（V36 曾恢复）

DROP TABLE IF EXISTS contest_registration;
DROP TABLE IF EXISTS contest_problem;
DROP TABLE IF EXISTS contest;

DROP INDEX IF EXISTS idx_submission_contest;
ALTER TABLE submission DROP COLUMN IF EXISTS contest_id;
