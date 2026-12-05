-- 集训营工程加固：清理孤儿数据 + 补齐外键 + 补齐查询索引 + 物料版本化
-- 语法与 V81/V85 一致：H2 MODE=MySQL / MySQL 双兼容
--
-- 背景（本次修复的问题）：
--   1. project_camp_stage / project_camp_task / user_camp_progress / user_camp_task_done
--      四张表均无外键，删除营只能靠 Service 手工逐表删，存在孤儿数据风险。
--   2. 所有查询都以 status='PUBLISHED' 为条件，但 status 无索引；
--      user_camp_task_done / user_camp_progress 缺反向索引（按 task_id / camp_id 清理与统计）。
--   3. 物料正文此前由「读接口」每次请求用生成器重写覆盖（GET 有写副作用），
--      人工修改会被静默还原。这里引入 generator_version 版本号与 manual_locked 人工锁，
--      读接口改为纯读，正文只在版本落后时由显式刷新动作升级。

-- ============================================================
-- ① 清理孤儿数据（必须先于外键创建）
--    仅删除「父记录已不存在」的行，属于明确的垃圾数据，不影响任何有效业务数据。
-- ============================================================

-- 任务完成记录：任务或阶段或营已不存在
DELETE FROM user_camp_task_done
WHERE NOT EXISTS (
    SELECT 1 FROM project_camp_task t WHERE t.id = user_camp_task_done.task_id
);

-- 进度记录：营已不存在
DELETE FROM user_camp_progress
WHERE NOT EXISTS (
    SELECT 1 FROM project_camp c WHERE c.id = user_camp_progress.camp_id
);

-- 任务：阶段已不存在
DELETE FROM project_camp_task
WHERE NOT EXISTS (
    SELECT 1 FROM project_camp_stage s WHERE s.id = project_camp_task.stage_id
);

-- 阶段：营已不存在
DELETE FROM project_camp_stage
WHERE NOT EXISTS (
    SELECT 1 FROM project_camp c WHERE c.id = project_camp_stage.camp_id
);

-- 物料领取记录：物料已不存在（V85 已有 FK CASCADE，此处兜底旧库未建 FK 的情况）
DELETE FROM user_camp_asset_claim
WHERE NOT EXISTS (
    SELECT 1 FROM project_camp_asset a WHERE a.id = user_camp_asset_claim.asset_id
);

-- ============================================================
-- ② 补齐外键（ON DELETE CASCADE：删营 / 删阶段 / 删任务自动级联）
--    Service 侧仍保留显式删除逻辑作为双保险，但不再依赖它保证一致性。
-- ============================================================

ALTER TABLE project_camp_stage
    ADD CONSTRAINT fk_camp_stage_camp
        FOREIGN KEY (camp_id) REFERENCES project_camp (id) ON DELETE CASCADE;

ALTER TABLE project_camp_task
    ADD CONSTRAINT fk_camp_task_stage
        FOREIGN KEY (stage_id) REFERENCES project_camp_stage (id) ON DELETE CASCADE;

ALTER TABLE user_camp_progress
    ADD CONSTRAINT fk_camp_progress_camp
        FOREIGN KEY (camp_id) REFERENCES project_camp (id) ON DELETE CASCADE;

ALTER TABLE user_camp_task_done
    ADD CONSTRAINT fk_camp_task_done_task
        FOREIGN KEY (task_id) REFERENCES project_camp_task (id) ON DELETE CASCADE;

-- ============================================================
-- ③ 补齐索引
-- ============================================================

-- 列表主查询：WHERE status='PUBLISHED' AND (owner_user_id IS NULL OR owner_user_id=?)
CREATE INDEX idx_camp_status_owner
    ON project_camp (status, owner_user_id, sort_order);

-- 分类筛选：WHERE status='PUBLISHED' AND category=?
CREATE INDEX idx_camp_status_category
    ON project_camp (status, category);

-- 按营统计 / 清理进度（PK 为 (user_id, camp_id)，反向查询缺索引）
CREATE INDEX idx_camp_progress_camp
    ON user_camp_progress (camp_id);

-- 按任务统计 / 清理完成记录（PK 为 (user_id, task_id)，反向查询缺索引）
CREATE INDEX idx_camp_task_done_task
    ON user_camp_task_done (task_id);

-- 按物料清理领取记录（PK 为 (user_id, asset_id)，反向查询缺索引）
CREATE INDEX idx_camp_asset_claim_asset
    ON user_camp_asset_claim (asset_id);

-- ============================================================
-- ④ 物料版本化与人工锁
--    generator_version：正文由脚手架生成器产出的版本号；0 表示历史种子/未知版本。
--    manual_locked   ：人工在后台或数据库改过正文，刷新时跳过，避免静默还原。
-- ============================================================

ALTER TABLE project_camp_asset
    ADD COLUMN generator_version INT NOT NULL DEFAULT 0;

ALTER TABLE project_camp_asset
    ADD COLUMN manual_locked BOOLEAN NOT NULL DEFAULT FALSE;

-- 注：V82 的 idx_camp_owner(owner_user_id, updated_at) 虽然 updated_at 从未参与查询，
-- 但 DROP INDEX IF EXISTS 在 MySQL 下不被支持（MySQL 需 DROP INDEX ... ON tbl），
-- 为保证 H2 / MySQL 双兼容，这里保留旧索引不做删除，仅补齐新索引。
