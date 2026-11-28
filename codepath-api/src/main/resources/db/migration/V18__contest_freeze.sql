-- 比赛封榜：结束前 N 分钟冻结公开榜（结束后解封）

ALTER TABLE contest ADD COLUMN freeze_minutes_before_end INT NOT NULL DEFAULT 0;

UPDATE contest SET freeze_minutes_before_end = 60 WHERE slug = 'demo-warmup';
