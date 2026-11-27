-- mvp-defaults：interview_token_budget_per_session ≈ 8000

ALTER TABLE interview_session ADD COLUMN token_used INT NOT NULL DEFAULT 0;
ALTER TABLE interview_session ADD COLUMN token_budget INT NOT NULL DEFAULT 8000;
