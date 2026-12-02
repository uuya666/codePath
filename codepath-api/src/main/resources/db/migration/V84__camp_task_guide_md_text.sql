-- AI 项目方案 GUIDE 可能超过 1024 字，扩为 TEXT 避免截断
ALTER TABLE project_camp_task
    ALTER COLUMN guide_md TYPE TEXT;
