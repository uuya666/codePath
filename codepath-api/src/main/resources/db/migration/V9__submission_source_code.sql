-- MVP：持久化提交源码，错题本可展示最近一次代码（重启不丢）
ALTER TABLE submission ADD COLUMN source_code LONGTEXT NULL;
