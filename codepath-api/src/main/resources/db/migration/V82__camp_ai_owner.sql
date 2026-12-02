-- AI 生成的个人集训营：归属用户 + 来源标记

ALTER TABLE project_camp ADD COLUMN owner_user_id BIGINT NULL;
ALTER TABLE project_camp ADD COLUMN source VARCHAR(16) NOT NULL DEFAULT 'SEED';
ALTER TABLE project_camp ADD COLUMN template_result BOOLEAN NOT NULL DEFAULT FALSE;

CREATE INDEX idx_camp_owner ON project_camp(owner_user_id, updated_at);
