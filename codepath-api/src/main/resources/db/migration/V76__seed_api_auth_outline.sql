-- 接口鉴权与联调 课时大纲补全：8 章 20 节
-- 全部幂等：章节按标题判重、课时按 slug 判重、内容块按 (lesson, sort_order) 判重
-- 已有课时的 id 与 slug 全部复用，只调整所属章节与排序

-- —— 1. 复用既有章节：改名 ——
UPDATE chapter SET title = '鉴权的目标与边界'
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND title = '鉴权与契约';

-- —— 2. 章节：补齐并固定排序 ——
INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '鉴权的目标与边界', 1 FROM course co
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '鉴权的目标与边界');
UPDATE chapter SET sort_order = 1
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND title = '鉴权的目标与边界' AND sort_order <> 1;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'JWT 拆开看', 2 FROM course co
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'JWT 拆开看');
UPDATE chapter SET sort_order = 2
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND title = 'JWT 拆开看' AND sort_order <> 2;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, 'OAuth2 与 OIDC', 3 FROM course co
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = 'OAuth2 与 OIDC');
UPDATE chapter SET sort_order = 3
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND title = 'OAuth2 与 OIDC' AND sort_order <> 3;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '会话与 Cookie', 4 FROM course co
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '会话与 Cookie');
UPDATE chapter SET sort_order = 4
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND title = '会话与 Cookie' AND sort_order <> 4;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '权限模型', 5 FROM course co
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '权限模型');
UPDATE chapter SET sort_order = 5
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND title = '权限模型' AND sort_order <> 5;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '密钥与生命周期', 6 FROM course co
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '密钥与生命周期');
UPDATE chapter SET sort_order = 6
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND title = '密钥与生命周期' AND sort_order <> 6;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '鉴权联调', 7 FROM course co
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '鉴权联调');
UPDATE chapter SET sort_order = 7
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND title = '鉴权联调' AND sort_order <> 7;

INSERT INTO chapter (course_id, title, sort_order)
SELECT co.id, '安全上线', 8 FROM course co
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM chapter ch WHERE ch.course_id = co.id AND ch.title = '安全上线');
UPDATE chapter SET sort_order = 8
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND title = '安全上线' AND sort_order <> 8;

-- —— 3. 课时：按 slug 补齐并重新挂章节 ——
INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'auth-threat-model', '接口面临的威胁', 1,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '鉴权的目标与边界'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'auth-threat-model');
UPDATE lesson SET title = '接口面临的威胁', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '鉴权的目标与边界')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'auth-threat-model';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'auth-session-vs-token', '会话与令牌', 2,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '鉴权的目标与边界'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'auth-session-vs-token');
UPDATE lesson SET title = '会话与令牌', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '鉴权的目标与边界')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'auth-session-vs-token';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'bearer-token-basics', 'Bearer Token 基础', 3,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '鉴权的目标与边界'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'bearer-token-basics');
UPDATE lesson SET title = 'Bearer Token 基础', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '鉴权的目标与边界')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'bearer-token-basics';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jwt-structure', 'JWT 的三段结构', 1,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JWT 拆开看'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jwt-structure');
UPDATE lesson SET title = 'JWT 的三段结构', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JWT 拆开看')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'jwt-structure';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jwt-sign-verify', '签名与校验', 2,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JWT 拆开看'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jwt-sign-verify');
UPDATE lesson SET title = '签名与校验', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JWT 拆开看')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'jwt-sign-verify';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'jwt-claims', 'claims 设计与过期', 3,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'JWT 拆开看'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'jwt-claims');
UPDATE lesson SET title = 'claims 设计与过期', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'JWT 拆开看')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'jwt-claims';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'oauth2-flows', '授权流程', 1,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'OAuth2 与 OIDC'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'oauth2-flows');
UPDATE lesson SET title = '授权流程', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'OAuth2 与 OIDC')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'oauth2-flows';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'oauth2-pkce', 'PKCE 与公有客户端', 2,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'OAuth2 与 OIDC'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'oauth2-pkce');
UPDATE lesson SET title = 'PKCE 与公有客户端', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'OAuth2 与 OIDC')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'oauth2-pkce';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'oidc-identity', 'OIDC 与身份层', 3,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'OAuth2 与 OIDC'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'oidc-identity');
UPDATE lesson SET title = 'OIDC 与身份层', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = 'OAuth2 与 OIDC')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'oidc-identity';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'cookie-attributes', 'Cookie 属性与 SameSite', 1,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '会话与 Cookie'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'cookie-attributes');
UPDATE lesson SET title = 'Cookie 属性与 SameSite', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '会话与 Cookie')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'cookie-attributes';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'session-store', '会话存储与集群', 2,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '会话与 Cookie'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'session-store');
UPDATE lesson SET title = '会话存储与集群', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '会话与 Cookie')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'session-store';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'rbac-model', 'RBAC 模型', 1,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '权限模型'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'rbac-model');
UPDATE lesson SET title = 'RBAC 模型', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '权限模型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'rbac-model';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'abac-policy', '策略与属性', 2,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '权限模型'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'abac-policy');
UPDATE lesson SET title = '策略与属性', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '权限模型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'abac-policy';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'authz-enforcement', '校验放在哪一层', 3,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '权限模型'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'authz-enforcement');
UPDATE lesson SET title = '校验放在哪一层', sort_order = 3,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '权限模型')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'authz-enforcement';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'token-rotation', '密钥轮换与 kid', 1,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '密钥与生命周期'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'token-rotation');
UPDATE lesson SET title = '密钥轮换与 kid', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '密钥与生命周期')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'token-rotation';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'token-revoke', '吊销与黑名单', 2,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '密钥与生命周期'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'token-revoke');
UPDATE lesson SET title = '吊销与黑名单', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '密钥与生命周期')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'token-revoke';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'api-debug-checklist', '联调检查清单', 1,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '鉴权联调'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'api-debug-checklist');
UPDATE lesson SET title = '联调检查清单', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '鉴权联调')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'api-debug-checklist';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'auth-failure-debug', '401 与 403 排障', 2,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '鉴权联调'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'auth-failure-debug');
UPDATE lesson SET title = '401 与 403 排障', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '鉴权联调')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'auth-failure-debug';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'auth-logging', '审计日志与脱敏', 1,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '安全上线'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'auth-logging');
UPDATE lesson SET title = '审计日志与脱敏', sort_order = 1,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '安全上线')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'auth-logging';

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, 'auth-hardening', '上线前安全清单', 2,
       'https://www.rfc-editor.org/rfc/rfc6750', '演示内容·基于 RFC 6750/7519 与 OWASP 指南重写的示例·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM course co JOIN chapter ch ON ch.course_id = co.id AND ch.title = '安全上线'
WHERE co.slug = 'api-auth-basics'
  AND NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = 'auth-hardening');
UPDATE lesson SET title = '上线前安全清单', sort_order = 2,
       chapter_id = (SELECT ch.id FROM chapter ch WHERE ch.course_id = lesson.course_id AND ch.title = '安全上线')
WHERE course_id = (SELECT id FROM course WHERE slug = 'api-auth-basics') AND slug = 'auth-hardening';

-- —— 4. 内容块：按 (lesson, sort_order) 补齐 ——
INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '设计鉴权前先要回答「防谁」。是防未登录的匿名用户、防已登录但越权的普通用户，还是防拿到数据库的 insider？三类威胁对应完全不同的机制：认证解决「你是谁」，授权解决「你能做什么」，审计解决「你做过什么」。三者缺一，另外两个都能被绕过。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '设计鉴权前先要回答「防谁」。是防未登录的匿名用户、防已登录但越权的普通用户，还是防拿到数据库的 insider？三类威胁对应完全不同的机制：认证解决「你是谁」，授权解决「你能做什么」，审计解决「你做过什么」。三者缺一，另外两个都能被绕过。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '威胁与对策',
       '| 威胁 | 表现 | 对策 |
| --- | --- | --- |
| 凭据泄露 | token 被日志/前端存储捞走 | 短有效期、绑定设备、可吊销 |
| 越权（IDOR） | 改 id 就能看别人的单 | 对象级权限校验 |
| 重放 | 抓包后原样重发 | 时间窗 + nonce + 幂等键 |
| CSRF | 借用户 Cookie 发请求 | SameSite + CSRF token |
| 暴力破解 | 撞库、猜密码 | 限流、锁定、MFA |
| 令牌伪造 | 猜密钥、算法混淆 | 强算法 + 严格校验 alg |

越权（IDOR）是业务系统里最常见、也最容易被漏测的一类：接口做了登录校验，却没校验「这条数据是不是你的」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '威胁与对策', body_md = '| 威胁 | 表现 | 对策 |
| --- | --- | --- |
| 凭据泄露 | token 被日志/前端存储捞走 | 短有效期、绑定设备、可吊销 |
| 越权（IDOR） | 改 id 就能看别人的单 | 对象级权限校验 |
| 重放 | 抓包后原样重发 | 时间窗 + nonce + 幂等键 |
| CSRF | 借用户 Cookie 发请求 | SameSite + CSRF token |
| 暴力破解 | 撞库、猜密码 | 限流、锁定、MFA |
| 令牌伪造 | 猜密钥、算法混淆 | 强算法 + 严格校验 alg |

越权（IDOR）是业务系统里最常见、也最容易被漏测的一类：接口做了登录校验，却没校验「这条数据是不是你的」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '很多团队把鉴权等同于「登录拦截器」，结果所有接口都过了认证，但 `GET /orders/9` 里 9 换成别人的 id 照样返回。认证是一次性的，授权是每个资源、每个操作都要做的。写接口时的自检问题是：如果调用者换成一个合法但无权的用户，这个接口会返回什么？', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '很多团队把鉴权等同于「登录拦截器」，结果所有接口都过了认证，但 `GET /orders/9` 里 9 换成别人的 id 照样返回。认证是一次性的，授权是每个资源、每个操作都要做的。写接口时的自检问题是：如果调用者换成一个合法但无权的用户，这个接口会返回什么？'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, 'java', '认证与授权是两道不同的门',
       '// 第一道：认证——你是谁（在过滤器里做一次）
if (token == null || !verifier.verify(token)) {
    throw new UnauthorizedException("未登录或令牌已过期");
}

// 第二道：授权——这条数据是不是你的（每个资源都要做）
Order order = repo.findById(id).orElseThrow(NotFound::new);
if (!order.ownerId().equals(currentUser.id())) {
    throw new ForbiddenException();   // 或者返回 404，避免泄露存在性
}

// 常见错误：只在 controller 上加了 @PreAuthorize("isAuthenticated()")
// 它保证「登录了」，不保证「是你的」', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '认证与授权是两道不同的门', body_md = '// 第一道：认证——你是谁（在过滤器里做一次）
if (token == null || !verifier.verify(token)) {
    throw new UnauthorizedException("未登录或令牌已过期");
}

// 第二道：授权——这条数据是不是你的（每个资源都要做）
Order order = repo.findById(id).orElseThrow(NotFound::new);
if (!order.ownerId().equals(currentUser.id())) {
    throw new ForbiddenException();   // 或者返回 404，避免泄露存在性
}

// 常见错误：只在 controller 上加了 @PreAuthorize("isAuthenticated()")
// 它保证「登录了」，不保证「是你的」'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别把「前端没显示按钮」当权限',
       '前端隐藏按钮只是体验优化，攻击者直接调接口就行。所有权限判断必须在服务端做，并且是「默认拒绝」：新加接口如果忘了配权限，应该是拒绝访问，而不是所有人可访问。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别把「前端没显示按钮」当权限', body_md = '前端隐藏按钮只是体验优化，攻击者直接调接口就行。所有权限判断必须在服务端做，并且是「默认拒绝」：新加接口如果忘了配权限，应该是拒绝访问，而不是所有人可访问。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-threat-model') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '两种主流方案的本质区别是「状态存哪」。会话（session）把状态存服务端，客户端只拿一个不透明的 sessionId；令牌（token）把状态编码进字符串本身，服务端不存。前者吊销容易、扩展难；后者扩展容易、吊销难。选哪个取决于你更怕哪种问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '两种主流方案的本质区别是「状态存哪」。会话（session）把状态存服务端，客户端只拿一个不透明的 sessionId；令牌（token）把状态编码进字符串本身，服务端不存。前者吊销容易、扩展难；后者扩展容易、吊销难。选哪个取决于你更怕哪种问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '会话与令牌',
       '| 维度 | 服务端会话 | 自包含令牌（JWT） |
| --- | --- | --- |
| 状态位置 | 服务端存储 | 令牌内部 |
| 横向扩展 | 需要共享存储 | 天然无状态 |
| 吊销 | 立即生效 | 需要额外机制 |
| 体积 | 几十字节 | 几百字节到 1KB |
| 跨域/跨端 | Cookie 受同源限制 | 头部传递，天然跨端 |
| 信息泄露风险 | 低（不透明） | 高（base64 可解） |

「可解」不等于「可改」：JWT 的 payload 是明文 base64url，任何人都能读，所以绝不能放手机号、身份证、内部权限字段。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '会话与令牌', body_md = '| 维度 | 服务端会话 | 自包含令牌（JWT） |
| --- | --- | --- |
| 状态位置 | 服务端存储 | 令牌内部 |
| 横向扩展 | 需要共享存储 | 天然无状态 |
| 吊销 | 立即生效 | 需要额外机制 |
| 体积 | 几十字节 | 几百字节到 1KB |
| 跨域/跨端 | Cookie 受同源限制 | 头部传递，天然跨端 |
| 信息泄露风险 | 低（不透明） | 高（base64 可解） |

「可解」不等于「可改」：JWT 的 payload 是明文 base64url，任何人都能读，所以绝不能放手机号、身份证、内部权限字段。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, NULL, '两种方案的请求长什么样',
       '# 会话：浏览器自动带 Cookie
GET /api/v1/orders HTTP/1.1
Cookie: SESSION=8f2a1c9e-...; HttpOnly; Secure; SameSite=Lax

# 令牌：显式放 Authorization 头
GET /api/v1/orders HTTP/1.1
Authorization: Bearer eyJhbGciOiJSUzI1NiIsImtpZCI6...

# 混用的常见后果：
# token 存在 localStorage -> XSS 可直接读走
# session 存在 Cookie 但没设 SameSite -> CSRF 可借道', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '两种方案的请求长什么样', body_md = '# 会话：浏览器自动带 Cookie
GET /api/v1/orders HTTP/1.1
Cookie: SESSION=8f2a1c9e-...; HttpOnly; Secure; SameSite=Lax

# 令牌：显式放 Authorization 头
GET /api/v1/orders HTTP/1.1
Authorization: Bearer eyJhbGciOiJSUzI1NiIsImtpZCI6...

# 混用的常见后果：
# token 存在 localStorage -> XSS 可直接读走
# session 存在 Cookie 但没设 SameSite -> CSRF 可借道'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '实际系统常常两者混用：对浏览器用 `HttpOnly` Cookie 承载令牌（防 XSS 读取），同时用 `SameSite=Lax` 与 CSRF token 防跨站；对移动端与第三方用 `Authorization` 头承载短期令牌 + refresh token。关键是不要在两套之间共享同一个密钥与同一份权限判断逻辑。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '实际系统常常两者混用：对浏览器用 `HttpOnly` Cookie 承载令牌（防 XSS 读取），同时用 `SameSite=Lax` 与 CSRF token 防跨站；对移动端与第三方用 `Authorization` 头承载短期令牌 + refresh token。关键是不要在两套之间共享同一个密钥与同一份权限判断逻辑。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'JWT 不是「更现代」，是「有取舍」',
       '很多团队上 JWT 的理由是「无状态好扩展」，但真正需要跨服务鉴权时才值得。单体应用用 JWT，等于放弃了「改权限立刻生效」这个能力，换来的扩展性在单机上一点用不上。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'JWT 不是「更现代」，是「有取舍」', body_md = '很多团队上 JWT 的理由是「无状态好扩展」，但真正需要跨服务鉴权时才值得。单体应用用 JWT，等于放弃了「改权限立刻生效」这个能力，换来的扩展性在单机上一点用不上。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-session-vs-token') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '`Authorization: Bearer <token>` 出自 RFC 6750，语义是「持有者即有权」——不看你是谁，只看你有没有这张票。这意味着 token 一旦泄露，攻击者不需要任何额外信息就能冒充你，所以它的保护重点不是「怎么传」，而是「怎么让它短命、可吊销、不可猜」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`Authorization: Bearer <token>` 出自 RFC 6750，语义是「持有者即有权」——不看你是谁，只看你有没有这张票。这意味着 token 一旦泄露，攻击者不需要任何额外信息就能冒充你，所以它的保护重点不是「怎么传」，而是「怎么让它短命、可吊销、不可猜」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, NULL, '一个合规的携带方式',
       'GET /api/v1/me HTTP/1.1
Host: api.example.com
Authorization: Bearer eyJhbGciOiJSUzI1NiJ9.eyJzdWIiOiI0MiJ9.sig

HTTP/1.1 401 Unauthorized
WWW-Authenticate: Bearer realm="api", error="invalid_token",
                  error_description="token expired"

# 401 必须带 WWW-Authenticate，这是规范要求，
# 也是客户端判断「该刷新还是该跳登录」的依据

# 错误示范：/api/v1/me?access_token=...
# URL 会进访问日志、Referer、浏览器历史', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '一个合规的携带方式', body_md = 'GET /api/v1/me HTTP/1.1
Host: api.example.com
Authorization: Bearer eyJhbGciOiJSUzI1NiJ9.eyJzdWIiOiI0MiJ9.sig

HTTP/1.1 401 Unauthorized
WWW-Authenticate: Bearer realm="api", error="invalid_token",
                  error_description="token expired"

# 401 必须带 WWW-Authenticate，这是规范要求，
# 也是客户端判断「该刷新还是该跳登录」的依据

# 错误示范：/api/v1/me?access_token=...
# URL 会进访问日志、Referer、浏览器历史'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'token 的有效期设计是安全与体验的平衡：access token 短（5~15 分钟），泄露窗口小；refresh token 长（7~30 天），但只能用于换新，且要能单独吊销。两者都存在同一个地方、同样长命，等于把短有效期的意义抹掉。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'token 的有效期设计是安全与体验的平衡：access token 短（5~15 分钟），泄露窗口小；refresh token 长（7~30 天），但只能用于换新，且要能单独吊销。两者都存在同一个地方、同样长命，等于把短有效期的意义抹掉。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '令牌类型与寿命',
       '| 类型 | 寿命 | 存放位置 | 能否吊销 |
| --- | --- | --- | --- |
| access token | 5~15 分钟 | 内存或 HttpOnly Cookie | 靠短命 |
| refresh token | 7~30 天 | HttpOnly Cookie，单设备一条 | 必须支持 |
| 一次性票据 | 分钟级 | URL 参数 | 用完即废 |

refresh token 要做「轮换 + 复用检测」：每次刷新发新的、旧的立即失效；如果旧的被再次使用，说明已泄露，直接吊销该设备的整条会话链。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '令牌类型与寿命', body_md = '| 类型 | 寿命 | 存放位置 | 能否吊销 |
| --- | --- | --- | --- |
| access token | 5~15 分钟 | 内存或 HttpOnly Cookie | 靠短命 |
| refresh token | 7~30 天 | HttpOnly Cookie，单设备一条 | 必须支持 |
| 一次性票据 | 分钟级 | URL 参数 | 用完即废 |

refresh token 要做「轮换 + 复用检测」：每次刷新发新的、旧的立即失效；如果旧的被再次使用，说明已泄露，直接吊销该设备的整条会话链。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要把 token 写进日志',
       '访问日志默认会记录完整 URL 与部分头部。只要 token 出现在 query 或 `Authorization` 里被打印，一次日志检索权限泄露就等于全部账号沦陷。日志组件里对 `authorization`、`cookie`、`access_token` 做统一脱敏，比事后审计有效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要把 token 写进日志', body_md = '访问日志默认会记录完整 URL 与部分头部。只要 token 出现在 query 或 `Authorization` 里被打印，一次日志检索权限泄露就等于全部账号沦陷。日志组件里对 `authorization`、`cookie`、`access_token` 做统一脱敏，比事后审计有效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'bearer-token-basics') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'JWT 是三个 base64url 段用点连接：头部（算法与密钥 id）、载荷（claims）、签名。前两段是明文可解的，只有第三段是密码学产物。很多人以为 JWT 是「加密的」，于是在 payload 里放手机号、内部角色，实际任何人都能解码看到。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'JWT 是三个 base64url 段用点连接：头部（算法与密钥 id）、载荷（claims）、签名。前两段是明文可解的，只有第三段是密码学产物。很多人以为 JWT 是「加密的」，于是在 payload 里放手机号、内部角色，实际任何人都能解码看到。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'FIGURE', 2, NULL, '图 1 · JWT 的三段结构与校验顺序',
       'jwt-structure', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'FIGURE', language = NULL, title = '图 1 · JWT 的三段结构与校验顺序', body_md = 'jwt-structure'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '签名保护的是前两段的完整性，不保护机密性。「能读」不可怕，「能改」才可怕——签名保证了改一个字节就会校验失败。需要机密性时用 JWE（加密的 JWT），但绝大多数场景的正确做法是：payload 里只放不敏感的标识（sub、jti、exp、scope），敏感信息放服务端查。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '签名保护的是前两段的完整性，不保护机密性。「能读」不可怕，「能改」才可怕——签名保证了改一个字节就会校验失败。需要机密性时用 JWE（加密的 JWT），但绝大多数场景的正确做法是：payload 里只放不敏感的标识（sub、jti、exp、scope），敏感信息放服务端查。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 4, NULL, '解开一个 token 看三段',
       '# 第一段：{"alg":"RS256","kid":"2026-11","typ":"JWT"}
# 第二段：{"sub":"42","scope":"order:read","exp":1733025600,"jti":"a1b2"}
# 第三段：签名字节（不可 base64 解码成文本）

eyJhbGciOiJSUzI1NiIsImtpZCI6IjIwMjYtMTEifQ.
eyJzdWIiOiI0MiIsInNjb3BlIjoib3JkZXI6cmVhZCIsImV4cCI6MTczMzAyNTYwMH0.
Q7m2n0d...（约 342 字符）

# 解码（只看不验签，调试用）
echo "$PAYLOAD" | base64 -d | jq .

# 头部里的 kid 决定用哪把公钥验签，
# 这是「多密钥轮换」能工作的关键', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '解开一个 token 看三段', body_md = '# 第一段：{"alg":"RS256","kid":"2026-11","typ":"JWT"}
# 第二段：{"sub":"42","scope":"order:read","exp":1733025600,"jti":"a1b2"}
# 第三段：签名字节（不可 base64 解码成文本）

eyJhbGciOiJSUzI1NiIsImtpZCI6IjIwMjYtMTEifQ.
eyJzdWIiOiI0MiIsInNjb3BlIjoib3JkZXI6cmVhZCIsImV4cCI6MTczMzAyNTYwMH0.
Q7m2n0d...（约 342 字符）

# 解码（只看不验签，调试用）
echo "$PAYLOAD" | base64 -d | jq .

# 头部里的 kid 决定用哪把公钥验签，
# 这是「多密钥轮换」能工作的关键'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '必需校验 exp，而且校验时钟偏移',
       '很多库默认不校验 `exp`，要显式开启。同时允许 30~60 秒的时钟偏移：服务端与签发机的时间差会导致「刚签发的 token 立刻过期」，表现为一个只在跨机器部署时出现的偶发 401。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '必需校验 exp，而且校验时钟偏移', body_md = '很多库默认不校验 `exp`，要显式开启。同时允许 30~60 秒的时钟偏移：服务端与签发机的时间差会导致「刚签发的 token 立刻过期」，表现为一个只在跨机器部署时出现的偶发 401。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-structure') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'HS256 用同一把密钥签名与验签，RS256/ES256 用私钥签、公钥验。单体服务用 HS256 够用，但只要出现「多个服务需要验签」或「第三方要验签」，就必须换成非对称——否则每个验签方都拿到了签发权。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'HS256 用同一把密钥签名与验签，RS256/ES256 用私钥签、公钥验。单体服务用 HS256 够用，但只要出现「多个服务需要验签」或「第三方要验签」，就必须换成非对称——否则每个验签方都拿到了签发权。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '算法的取舍',
       '| 算法 | 密钥 | 适用 | 注意 |
| --- | --- | --- | --- |
| HS256 | 共享密钥 | 单体、内部 | 验签方都能签发 |
| RS256 | 私钥签/公钥验 | 多服务、第三方 | 签名长，验签慢 |
| ES256 | 私钥签/公钥验 | 移动端、IoT | 签名短，兼容性略差 |
| none | 无 | 禁止 | 经典漏洞入口 |

`alg: none` 必须在服务端被显式拒绝。老版本库会「按头部声称的算法验签」，攻击者把 alg 改成 none 就能伪造任意 token。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '算法的取舍', body_md = '| 算法 | 密钥 | 适用 | 注意 |
| --- | --- | --- | --- |
| HS256 | 共享密钥 | 单体、内部 | 验签方都能签发 |
| RS256 | 私钥签/公钥验 | 多服务、第三方 | 签名长，验签慢 |
| ES256 | 私钥签/公钥验 | 移动端、IoT | 签名短，兼容性略差 |
| none | 无 | 禁止 | 经典漏洞入口 |

`alg: none` 必须在服务端被显式拒绝。老版本库会「按头部声称的算法验签」，攻击者把 alg 改成 none 就能伪造任意 token。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '校验要比「验签」多做四件事',
       'var jwt = Jwts.parser()
    .verifyWith(publicKey)                 // 1. 只信本地公钥，不信头部 kid 给的地址
    .requireIssuer("https://auth.example.com")   // 2. iss
    .requireAudience("order-api")                // 3. aud
    .clockSkewSeconds(30)                        // 4. 允许时钟偏移
    .build()
    .parseSignedClaims(raw);

// 验签通过 ≠ 可用：还要检查 exp、nbf、jti 是否已被吊销
// 以及这个 token 是不是给「这个服务」用的（aud）
// 漏掉 aud，A 服务的 token 就能拿去调 B 服务', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '校验要比「验签」多做四件事', body_md = 'var jwt = Jwts.parser()
    .verifyWith(publicKey)                 // 1. 只信本地公钥，不信头部 kid 给的地址
    .requireIssuer("https://auth.example.com")   // 2. iss
    .requireAudience("order-api")                // 3. aud
    .clockSkewSeconds(30)                        // 4. 允许时钟偏移
    .build()
    .parseSignedClaims(raw);

// 验签通过 ≠ 可用：还要检查 exp、nbf、jti 是否已被吊销
// 以及这个 token 是不是给「这个服务」用的（aud）
// 漏掉 aud，A 服务的 token 就能拿去调 B 服务'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '校验里最常漏的是 `aud`。没有它，同一个认证中心签发的 token 在所有服务通用，一个边缘服务的 token 泄露就能调核心服务。其次是 `iss`：多租户系统里不校验签发方，等于接受任何人的 token。四个字段（iss、aud、exp、签名）缺一，都不算合格的校验。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '校验里最常漏的是 `aud`。没有它，同一个认证中心签发的 token 在所有服务通用，一个边缘服务的 token 泄露就能调核心服务。其次是 `iss`：多租户系统里不校验签发方，等于接受任何人的 token。四个字段（iss、aud、exp、签名）缺一，都不算合格的校验。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '不要从 jwks_uri 动态取公钥而不缓存',
       '每次请求都去拉 JWKS，认证中心一慢，全站鉴权跟着慢；而且给了攻击者一个放大入口。正确做法是按 `kid` 缓存公钥，设一个较长的过期时间，轮换时靠新 `kid` 自然切换。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '不要从 jwks_uri 动态取公钥而不缓存', body_md = '每次请求都去拉 JWKS，认证中心一慢，全站鉴权跟着慢；而且给了攻击者一个放大入口。正确做法是按 `kid` 缓存公钥，设一个较长的过期时间，轮换时靠新 `kid` 自然切换。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-sign-verify') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'claims 是 token 里的键值对，分三类：注册声明（iss、sub、aud、exp、nbf、iat、jti）、公共声明（自定义但需避免冲突）、私有声明（业务自用）。设计原则只有一条：只放「鉴权时立刻要用、且不敏感」的信息。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'claims 是 token 里的键值对，分三类：注册声明（iss、sub、aud、exp、nbf、iat、jti）、公共声明（自定义但需避免冲突）、私有声明（业务自用）。设计原则只有一条：只放「鉴权时立刻要用、且不敏感」的信息。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '常用 claim',
       '| claim | 含义 | 用法 |
| --- | --- | --- |
| sub | 主体标识 | 用户 id，不放用户名 |
| exp | 过期时间 | 必填，短 |
| iat | 签发时间 | 判断「改密码前签发」 |
| jti | 令牌唯一 id | 吊销与防重放 |
| scope | 授权范围 | 空格分隔的字符串 |
| aud | 接收方 | 防止跨服务复用 |

`scope` 用空格分隔的字符串而不是数组，是为了兼容 OAuth2 规范；自己设计的系统用数组更直观，但要注意别两套并存。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '常用 claim', body_md = '| claim | 含义 | 用法 |
| --- | --- | --- |
| sub | 主体标识 | 用户 id，不放用户名 |
| exp | 过期时间 | 必填，短 |
| iat | 签发时间 | 判断「改密码前签发」 |
| jti | 令牌唯一 id | 吊销与防重放 |
| scope | 授权范围 | 空格分隔的字符串 |
| aud | 接收方 | 防止跨服务复用 |

`scope` 用空格分隔的字符串而不是数组，是为了兼容 OAuth2 规范；自己设计的系统用数组更直观，但要注意别两套并存。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'json', '一份克制的 payload',
       '{
  "iss": "https://auth.example.com",
  "sub": "42",
  "aud": "order-api",
  "scope": "order:read order:write",
  "iat": 1733022000,
  "exp": 1733022900,
  "jti": "a1b2c3d4",
  "ver": 3
}

// ver 是用户令牌版本号：改密码/踢下线时 +1，
// 服务端比对 ver 与当前值，不一致就拒绝——
// 这样不用维护黑名单也能让旧 token 立刻失效', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '一份克制的 payload', body_md = '{
  "iss": "https://auth.example.com",
  "sub": "42",
  "aud": "order-api",
  "scope": "order:read order:write",
  "iat": 1733022000,
  "exp": 1733022900,
  "jti": "a1b2c3d4",
  "ver": 3
}

// ver 是用户令牌版本号：改密码/踢下线时 +1，
// 服务端比对 ver 与当前值，不一致就拒绝——
// 这样不用维护黑名单也能让旧 token 立刻失效'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       'payload 越大，每个请求的头部越大。把角色列表、菜单权限、部门路径全塞进去，token 能到几 KB，在 HTTP/2 里还会影响头部压缩效率。正确做法是 token 里只放 `sub` 与少量 scope，具体权限在服务端按 `sub` 查缓存——多一次内存查询，换 token 小一个数量级。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'payload 越大，每个请求的头部越大。把角色列表、菜单权限、部门路径全塞进去，token 能到几 KB，在 HTTP/2 里还会影响头部压缩效率。正确做法是 token 里只放 `sub` 与少量 scope，具体权限在服务端按 `sub` 查缓存——多一次内存查询，换 token 小一个数量级。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别用 JWT 存「随时会变」的状态',
       '余额、会员等级、是否实名，这类一改就要立刻生效的字段不适合放进 token。token 的有效期内它不会变，用户改完资料发现「还是老样子」，只能等过期——这类 bug 的根因都是「把可变状态放进了不可变载体」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别用 JWT 存「随时会变」的状态', body_md = '余额、会员等级、是否实名，这类一改就要立刻生效的字段不适合放进 token。token 的有效期内它不会变，用户改完资料发现「还是老样子」，只能等过期——这类 bug 的根因都是「把可变状态放进了不可变载体」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'jwt-claims') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'OAuth2 解决的是「让第三方在不知道密码的前提下，拿到有限的访问权」。它把角色拆成四个：资源所有者（用户）、客户端（应用）、授权服务器、资源服务器。理解这套角色划分，比记住流程图更重要——大多数误用都是把「客户端」和「资源服务器」混成了一台机器。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'OAuth2 解决的是「让第三方在不知道密码的前提下，拿到有限的访问权」。它把角色拆成四个：资源所有者（用户）、客户端（应用）、授权服务器、资源服务器。理解这套角色划分，比记住流程图更重要——大多数误用都是把「客户端」和「资源服务器」混成了一台机器。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '四种流程',
       '| 流程 | 适用 | 是否需密钥 | 现状 |
| --- | --- | --- | --- |
| 授权码 + PKCE | 有用户的 Web/App | 否 | 推荐 |
| 客户端凭证 | 服务间调用 | 是 | 推荐 |
| 设备码 | 电视、CLI | 否 | 特定场景 |
| 隐式 | 老 SPA | 否 | 已废弃 |
| 密码模式 | 自家 App | 是 | 已废弃 |

「密码模式」把用户密码交给客户端，等于把 OAuth 的意义取消了。新系统不要再用，老系统迁移到授权码 + PKCE。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '四种流程', body_md = '| 流程 | 适用 | 是否需密钥 | 现状 |
| --- | --- | --- | --- |
| 授权码 + PKCE | 有用户的 Web/App | 否 | 推荐 |
| 客户端凭证 | 服务间调用 | 是 | 推荐 |
| 设备码 | 电视、CLI | 否 | 特定场景 |
| 隐式 | 老 SPA | 否 | 已废弃 |
| 密码模式 | 自家 App | 是 | 已废弃 |

「密码模式」把用户密码交给客户端，等于把 OAuth 的意义取消了。新系统不要再用，老系统迁移到授权码 + PKCE。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, NULL, '授权码流程的四步',
       '# 1. 前端跳转授权页（带 PKCE 的 code_challenge）
GET https://auth.example.com/authorize
    ?response_type=code
    &client_id=web-app
    &redirect_uri=https://app.example.com/callback
    &scope=order:read
    &state=xyz123
    &code_challenge=BASE64URL(SHA256(verifier))
    &code_challenge_method=S256

# 2. 回调拿到 code（一次有效，几十秒过期）
GET https://app.example.com/callback?code=abc&state=xyz123

# 3. 后端用 code + verifier 换 token
POST https://auth.example.com/token
grant_type=authorization_code&code=abc&code_verifier=...

# 4. 用 access_token 调资源服务器
GET /api/v1/orders  Authorization: Bearer ...', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '授权码流程的四步', body_md = '# 1. 前端跳转授权页（带 PKCE 的 code_challenge）
GET https://auth.example.com/authorize
    ?response_type=code
    &client_id=web-app
    &redirect_uri=https://app.example.com/callback
    &scope=order:read
    &state=xyz123
    &code_challenge=BASE64URL(SHA256(verifier))
    &code_challenge_method=S256

# 2. 回调拿到 code（一次有效，几十秒过期）
GET https://app.example.com/callback?code=abc&state=xyz123

# 3. 后端用 code + verifier 换 token
POST https://auth.example.com/token
grant_type=authorization_code&code=abc&code_verifier=...

# 4. 用 access_token 调资源服务器
GET /api/v1/orders  Authorization: Bearer ...'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '`state` 是防 CSRF 的：回调时必须与发起时存的值一致，否则说明这个回调不是你的用户发起的。`redirect_uri` 必须白名单精确匹配，用前缀匹配会被 `https://app.example.com.evil.com` 绕过。这两条是授权码流程里最常被省略、也最常被利用的两个参数。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '`state` 是防 CSRF 的：回调时必须与发起时存的值一致，否则说明这个回调不是你的用户发起的。`redirect_uri` 必须白名单精确匹配，用前缀匹配会被 `https://app.example.com.evil.com` 绕过。这两条是授权码流程里最常被省略、也最常被利用的两个参数。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'client_secret 不能放在前端',
       'SPA 与移动 App 里的任何「密钥」都能被逆向出来。公有客户端就该用 PKCE 而不是 secret；需要 secret 的场景（服务间调用）必须在后端发起请求。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'client_secret 不能放在前端', body_md = 'SPA 与移动 App 里的任何「密钥」都能被逆向出来。公有客户端就该用 PKCE 而不是 secret；需要 secret 的场景（服务间调用）必须在后端发起请求。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-flows') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'PKCE（Proof Key for Code Exchange）解决的问题是「授权码被截获」。移动端与 SPA 无法安全保存 client_secret，授权码一旦在跳转过程中被别的 App 抢走，就能直接换到 token。PKCE 让换 token 时必须再出示一个只有发起方知道的随机串。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'PKCE（Proof Key for Code Exchange）解决的问题是「授权码被截获」。移动端与 SPA 无法安全保存 client_secret，授权码一旦在跳转过程中被别的 App 抢走，就能直接换到 token。PKCE 让换 token 时必须再出示一个只有发起方知道的随机串。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'js', '生成 verifier 与 challenge',
       '// 1. 生成 43~128 字符的随机串，只存在当前会话
const verifier = base64url(crypto.getRandomValues(new Uint8Array(32)));

// 2. challenge = SHA256(verifier) 的 base64url
const digest = await crypto.subtle.digest(
  "SHA-256", new TextEncoder().encode(verifier));
const challenge = base64url(new Uint8Array(digest));

// 3. 授权请求带 challenge，换 token 时带 verifier
sessionStorage.setItem("pkce_verifier", verifier);

// 关键：verifier 不能写进 URL、不能进日志、不能跨标签页共享
// 换完 token 立刻删除', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'js', title = '生成 verifier 与 challenge', body_md = '// 1. 生成 43~128 字符的随机串，只存在当前会话
const verifier = base64url(crypto.getRandomValues(new Uint8Array(32)));

// 2. challenge = SHA256(verifier) 的 base64url
const digest = await crypto.subtle.digest(
  "SHA-256", new TextEncoder().encode(verifier));
const challenge = base64url(new Uint8Array(digest));

// 3. 授权请求带 challenge，换 token 时带 verifier
sessionStorage.setItem("pkce_verifier", verifier);

// 关键：verifier 不能写进 URL、不能进日志、不能跨标签页共享
// 换完 token 立刻删除'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       'PKCE 只保护「授权码换 token」这一步，不保护 token 本身。所以它常被误解为「加了 PKCE 就安全了」——如果 token 存在 localStorage 且站点有 XSS，照样被读走。PKCE 与「token 存哪、怎么传」是两个独立的问题。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'PKCE 只保护「授权码换 token」这一步，不保护 token 本身。所以它常被误解为「加了 PKCE 就安全了」——如果 token 存在 localStorage 且站点有 XSS，照样被读走。PKCE 与「token 存哪、怎么传」是两个独立的问题。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '公有客户端的完整防护',
       '| 风险 | 手段 |
| --- | --- |
| 授权码截获 | PKCE |
| 回调伪造 | state 校验 + redirect_uri 白名单 |
| token 被读 | HttpOnly Cookie 或内存存储 |
| 跨站请求 | SameSite + CSRF token |
| 重放 | 短有效期 + refresh 轮换 |

五条里少任何一条，整体强度由最弱的那条决定。常见组合是「PKCE 做得很规范，token 却存在 localStorage 里七年」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '公有客户端的完整防护', body_md = '| 风险 | 手段 |
| --- | --- |
| 授权码截获 | PKCE |
| 回调伪造 | state 校验 + redirect_uri 白名单 |
| token 被读 | HttpOnly Cookie 或内存存储 |
| 跨站请求 | SameSite + CSRF token |
| 重放 | 短有效期 + refresh 轮换 |

五条里少任何一条，整体强度由最弱的那条决定。常见组合是「PKCE 做得很规范，token 却存在 localStorage 里七年」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '移动端还要绑 redirect_uri',
       '自定义 scheme（`myapp://callback`）可以被任意 App 注册抢占。Android 用 App Links、iOS 用 Universal Links 绑定域名，并在授权服务器侧限制 `redirect_uri` 只能是你自己的域名。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '移动端还要绑 redirect_uri', body_md = '自定义 scheme（`myapp://callback`）可以被任意 App 注册抢占。Android 用 App Links、iOS 用 Universal Links 绑定域名，并在授权服务器侧限制 `redirect_uri` 只能是你自己的域名。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oauth2-pkce') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'OAuth2 只解决「授权」，没有规定「用户是谁」。于是每家都在 userinfo 接口上自定义字段，接入第二个认证源就要重写一遍。OIDC 在 OAuth2 之上加了一层标准身份：`id_token`（一个 JWT）+ 标准 claims + 发现文档。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'OAuth2 只解决「授权」，没有规定「用户是谁」。于是每家都在 userinfo 接口上自定义字段，接入第二个认证源就要重写一遍。OIDC 在 OAuth2 之上加了一层标准身份：`id_token`（一个 JWT）+ 标准 claims + 发现文档。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, 'OIDC 加了三样东西',
       '| 组成 | 作用 |
| --- | --- |
| id_token（JWT） | 直接携带身份信息，免一次 userinfo 调用 |
| 标准 claims | sub、name、email、picture 等固定语义 |
| discovery | `/.well-known/openid-configuration` 自动发现端点与公钥 |

`sub` 是唯一稳定的用户标识，`email` 可能变、可能不唯一。用 email 当主键接入第三方登录，用户改邮箱就会变成另一个人。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'OIDC 加了三样东西', body_md = '| 组成 | 作用 |
| --- | --- |
| id_token（JWT） | 直接携带身份信息，免一次 userinfo 调用 |
| 标准 claims | sub、name、email、picture 等固定语义 |
| discovery | `/.well-known/openid-configuration` 自动发现端点与公钥 |

`sub` 是唯一稳定的用户标识，`email` 可能变、可能不唯一。用 email 当主键接入第三方登录，用户改邮箱就会变成另一个人。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'json', '一个 id_token 的 payload',
       '{
  "iss": "https://auth.example.com",
  "sub": "auth0|5f2a...",
  "aud": "web-app",
  "exp": 1733022900,
  "iat": 1733022000,
  "nonce": "n-0S6_WzA2Mj",
  "name": "张三",
  "email": "z@example.com",
  "email_verified": true
}

// nonce 用来防重放：发起时生成，回调时比对
// aud 必须等于自己的 client_id，否则是给别的应用签的
// email_verified=false 时不要拿 email 做账号绑定', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = '一个 id_token 的 payload', body_md = '{
  "iss": "https://auth.example.com",
  "sub": "auth0|5f2a...",
  "aud": "web-app",
  "exp": 1733022900,
  "iat": 1733022000,
  "nonce": "n-0S6_WzA2Mj",
  "name": "张三",
  "email": "z@example.com",
  "email_verified": true
}

// nonce 用来防重放：发起时生成，回调时比对
// aud 必须等于自己的 client_id，否则是给别的应用签的
// email_verified=false 时不要拿 email 做账号绑定'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '接入第三方登录最常见的两个坑：一是拿 `email` 当唯一键，二是没校验 `aud`，把别人应用的 id_token 收下了。前者在用户换邮箱或企业域重名时会串号，后者等于允许任意应用冒充登录。正确做法是用 `(iss, sub)` 组合作为外部身份的唯一键。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '接入第三方登录最常见的两个坑：一是拿 `email` 当唯一键，二是没校验 `aud`，把别人应用的 id_token 收下了。前者在用户换邮箱或企业域重名时会串号，后者等于允许任意应用冒充登录。正确做法是用 `(iss, sub)` 组合作为外部身份的唯一键。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别自己实现 OIDC 校验',
       '校验 id_token 要处理签名、iss、aud、exp、nonce、时钟偏移、密钥轮换。手写一遍几乎必漏一项。用官方或成熟库，并把「允许的 issuer 列表」写成配置而不是代码里的常量。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别自己实现 OIDC 校验', body_md = '校验 id_token 要处理签名、iss、aud、exp、nonce、时钟偏移、密钥轮换。手写一遍几乎必漏一项。用官方或成熟库，并把「允许的 issuer 列表」写成配置而不是代码里的常量。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'oidc-identity') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'Cookie 的三个安全属性决定它有多难被滥用：`HttpOnly` 让 JS 读不到（挡 XSS 窃取）、`Secure` 只在 HTTPS 上发送（挡明文嗅探）、`SameSite` 限制跨站携带（挡 CSRF）。三个都设上，才算一个「默认安全」的会话 Cookie。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'Cookie 的三个安全属性决定它有多难被滥用：`HttpOnly` 让 JS 读不到（挡 XSS 窃取）、`Secure` 只在 HTTPS 上发送（挡明文嗅探）、`SameSite` 限制跨站携带（挡 CSRF）。三个都设上，才算一个「默认安全」的会话 Cookie。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, 'SameSite 三档',
       '| 值 | 跨站请求是否带 Cookie | 典型用途 |
| --- | --- | --- |
| Strict | 不带 | 高敏感操作、银行 |
| Lax | 顶层导航 GET 带，其余不带 | 默认值，多数站点 |
| None | 都带（必须配 Secure） | 跨站嵌入、第三方支付回调 |

`Lax` 能挡住「表单 POST 跨站提交」这类 CSRF，所以现代浏览器把它设为默认。但 `Lax` 挡不住顶层导航的 GET——所以「GET 不改数据」依然是必须遵守的规则。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'SameSite 三档', body_md = '| 值 | 跨站请求是否带 Cookie | 典型用途 |
| --- | --- | --- |
| Strict | 不带 | 高敏感操作、银行 |
| Lax | 顶层导航 GET 带，其余不带 | 默认值，多数站点 |
| None | 都带（必须配 Secure） | 跨站嵌入、第三方支付回调 |

`Lax` 能挡住「表单 POST 跨站提交」这类 CSRF，所以现代浏览器把它设为默认。但 `Lax` 挡不住顶层导航的 GET——所以「GET 不改数据」依然是必须遵守的规则。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, NULL, '一个完整的 Set-Cookie',
       'Set-Cookie: SESSION=8f2a1c9e; Path=/; Domain=example.com;
            Max-Age=604800; HttpOnly; Secure; SameSite=Lax

# 前缀约定（浏览器强制，比人靠谱）：
# __Host-SESSION=...  必须 Secure、Path=/、无 Domain
# __Secure-SESSION=... 必须 Secure

# 不要设 Domain=.example.com：
# 子域被攻破时，Cookie 会被一起带走', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = NULL, title = '一个完整的 Set-Cookie', body_md = 'Set-Cookie: SESSION=8f2a1c9e; Path=/; Domain=example.com;
            Max-Age=604800; HttpOnly; Secure; SameSite=Lax

# 前缀约定（浏览器强制，比人靠谱）：
# __Host-SESSION=...  必须 Secure、Path=/、无 Domain
# __Secure-SESSION=... 必须 Secure

# 不要设 Domain=.example.com：
# 子域被攻破时，Cookie 会被一起带走'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '登录态 Cookie 建议设 `Max-Age`（持久化）而不是会话级，并配合服务端过期时间。只靠浏览器会话，用户关掉标签页就掉线；只靠服务端，浏览器会一直带着一个已失效的 Cookie 发请求。两边都要有，且服务端的过期时间应略长于客户端。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '登录态 Cookie 建议设 `Max-Age`（持久化）而不是会话级，并配合服务端过期时间。只靠浏览器会话，用户关掉标签页就掉线；只靠服务端，浏览器会一直带着一个已失效的 Cookie 发请求。两边都要有，且服务端的过期时间应略长于客户端。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '删除 Cookie 要三个属性一致',
       '`Set-Cookie: SESSION=; Max-Age=0` 只有在 `Path`、`Domain` 与原 Cookie 一致时才生效。漏了 `Path` 会删不掉，表现为「退出登录后刷新又登上了」——这类问题在本地开发很难复现，因为本地往往没有设 Domain。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '删除 Cookie 要三个属性一致', body_md = '`Set-Cookie: SESSION=; Max-Age=0` 只有在 `Path`、`Domain` 与原 Cookie 一致时才生效。漏了 `Path` 会删不掉，表现为「退出登录后刷新又登上了」——这类问题在本地开发很难复现，因为本地往往没有设 Domain。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'cookie-attributes') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '会话默认存在单个进程的内存里，一旦部署两台机器，用户就会被随机踢下线——因为第二次请求可能打到另一台。三种解法：粘性会话、集中存储、无状态令牌。粘性会话最省事但扩容与发布时会掉线；集中存储（Redis）是多数系统的默认选择。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '会话默认存在单个进程的内存里，一旦部署两台机器，用户就会被随机踢下线——因为第二次请求可能打到另一台。三种解法：粘性会话、集中存储、无状态令牌。粘性会话最省事但扩容与发布时会掉线；集中存储（Redis）是多数系统的默认选择。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三种方案',
       '| 方案 | 优点 | 代价 |
| --- | --- | --- |
| 粘性会话 | 零改造 | 发布掉线、负载不均 |
| Redis 集中存储 | 一致、可运维 | 多一个依赖 |
| 无状态令牌 | 无存储、易扩展 | 吊销难 |

粘性会话在滚动发布时必然掉线，因为旧实例被销毁。如果产品能接受「发版时部分用户重新登录」，它是最低成本方案；否则一开始就上 Redis。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种方案', body_md = '| 方案 | 优点 | 代价 |
| --- | --- | --- |
| 粘性会话 | 零改造 | 发布掉线、负载不均 |
| Redis 集中存储 | 一致、可运维 | 多一个依赖 |
| 无状态令牌 | 无存储、易扩展 | 吊销难 |

粘性会话在滚动发布时必然掉线，因为旧实例被销毁。如果产品能接受「发版时部分用户重新登录」，它是最低成本方案；否则一开始就上 Redis。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', 'Spring Session + Redis 的最小配置',
       '// 依赖：spring-session-data-redis
@Configuration
@EnableRedisHttpSession(maxInactiveIntervalInSeconds = 1800)
class SessionConfig {
    // 序列化用 JSON，别用 JDK 序列化：
    // 后者对类名敏感，改包名就读不出旧会话
}

// application.yml
// spring:
//   session:
//     redis:
//       namespace: "sess:prod"
//       flush-mode: on_save

// 注意 namespace：多环境共用一个 Redis 时，
// 不隔离会让测试环境的会话串到生产', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = 'Spring Session + Redis 的最小配置', body_md = '// 依赖：spring-session-data-redis
@Configuration
@EnableRedisHttpSession(maxInactiveIntervalInSeconds = 1800)
class SessionConfig {
    // 序列化用 JSON，别用 JDK 序列化：
    // 后者对类名敏感，改包名就读不出旧会话
}

// application.yml
// spring:
//   session:
//     redis:
//       namespace: "sess:prod"
//       flush-mode: on_save

// 注意 namespace：多环境共用一个 Redis 时，
// 不隔离会让测试环境的会话串到生产'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '会话数据要「薄」：只放 userId、租户、登录时间这类小字段。把整个用户对象（含权限列表、菜单树）塞进 session，每次请求都要反序列化几十 KB，Redis 带宽和延迟都会被吃掉。需要更多信息就按 userId 查缓存，缓存可以独立失效。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '会话数据要「薄」：只放 userId、租户、登录时间这类小字段。把整个用户对象（含权限列表、菜单树）塞进 session，每次请求都要反序列化几十 KB，Redis 带宽和延迟都会被吃掉。需要更多信息就按 userId 查缓存，缓存可以独立失效。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '登录成功后要换 session id',
       '用户登录前拿到的 session id 在登录后继续用，就是「会话固定攻击」——攻击者先给受害者一个他知道的 id，等对方登录后就能共用这个会话。登录成功时调用 `request.changeSessionId()`，一条语句堵住这个洞。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '登录成功后要换 session id', body_md = '用户登录前拿到的 session id 在登录后继续用，就是「会话固定攻击」——攻击者先给受害者一个他知道的 id，等对方登录后就能共用这个会话。登录成功时调用 `request.changeSessionId()`，一条语句堵住这个洞。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'session-store') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'RBAC 把权限挂在角色上，用户再挂角色：用户 → 角色 → 权限。好处是「给十个人开通编辑权限」变成「把他们加进编辑角色」，不用逐条配。但它有个天花板：一旦出现「只能编辑自己部门的单据」这类带条件的规则，角色就会爆炸。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'RBAC 把权限挂在角色上，用户再挂角色：用户 → 角色 → 权限。好处是「给十个人开通编辑权限」变成「把他们加进编辑角色」，不用逐条配。但它有个天花板：一旦出现「只能编辑自己部门的单据」这类带条件的规则，角色就会爆炸。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, 'RBAC 的三张表',
       '| 表 | 内容 | 说明 |
| --- | --- | --- |
| user_role | 用户与角色 | 多对多 |
| role_permission | 角色与权限 | 权限用「资源:动作」表达 |
| permission | 权限字典 | 稳定标识，不随菜单变 |

权限标识用 `order:read`、`order:refund` 这种「资源:动作」形式，不要用菜单 id 或 URL。菜单会改版、URL 会重构，权限标识必须稳定。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'RBAC 的三张表', body_md = '| 表 | 内容 | 说明 |
| --- | --- | --- |
| user_role | 用户与角色 | 多对多 |
| role_permission | 角色与权限 | 权限用「资源:动作」表达 |
| permission | 权限字典 | 稳定标识，不随菜单变 |

权限标识用 `order:read`、`order:refund` 这种「资源:动作」形式，不要用菜单 id 或 URL。菜单会改版、URL 会重构，权限标识必须稳定。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'sql', '角色爆炸长什么样',
       '-- 一开始只有三个角色
-- admin / editor / viewer

-- 加了部门维度后
-- editor_dept_a / editor_dept_b / editor_dept_c ...

-- 又加了「只能看自己创建的」
-- editor_dept_a_own / editor_dept_b_own ...

-- 角色数量 = 角色 x 部门 x 数据范围
-- 这时候该换模型，而不是继续加角色
SELECT COUNT(*) FROM role;  -- 187', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'sql', title = '角色爆炸长什么样', body_md = '-- 一开始只有三个角色
-- admin / editor / viewer

-- 加了部门维度后
-- editor_dept_a / editor_dept_b / editor_dept_c ...

-- 又加了「只能看自己创建的」
-- editor_dept_a_own / editor_dept_b_own ...

-- 角色数量 = 角色 x 部门 x 数据范围
-- 这时候该换模型，而不是继续加角色
SELECT COUNT(*) FROM role;  -- 187'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       'RBAC 适合「岗位决定权限」的场景：后台管理、运营中台。不适合「数据归属决定权限」的场景：订单、工单、文档。后者需要「对象级权限」——判断当前用户与这条数据的关系，而这正是 RBAC 表达不了的部分，得靠 ABAC 或在服务层显式判断。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'RBAC 适合「岗位决定权限」的场景：后台管理、运营中台。不适合「数据归属决定权限」的场景：订单、工单、文档。后者需要「对象级权限」——判断当前用户与这条数据的关系，而这正是 RBAC 表达不了的部分，得靠 ABAC 或在服务层显式判断。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '角色要能继承，但别超过两层',
       '「运营主管 ⊃ 运营专员」这种继承很实用。但三层以上继承后，「这个人为什么有这个权限」就没人算得清了。权限系统的可解释性和它的灵活性一样重要——审计时要能一句话回答「他为什么能删」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '角色要能继承，但别超过两层', body_md = '「运营主管 ⊃ 运营专员」这种继承很实用。但三层以上继承后，「这个人为什么有这个权限」就没人算得清了。权限系统的可解释性和它的灵活性一样重要——审计时要能一句话回答「他为什么能删」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'rbac-model') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       'ABAC 不看角色，看属性：主体属性（部门、职级）、资源属性（归属人、密级）、环境属性（时间、IP）、动作。规则写成策略：`允许 当 主体.department == 资源.department 且 动作 == read`。这样「本部门可读」一条规则覆盖所有部门，不用为每个部门建角色。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = 'ABAC 不看角色，看属性：主体属性（部门、职级）、资源属性（归属人、密级）、环境属性（时间、IP）、动作。规则写成策略：`允许 当 主体.department == 资源.department 且 动作 == read`。这样「本部门可读」一条规则覆盖所有部门，不用为每个部门建角色。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'yaml', '一条可读的策略',
       'policy: order-read
effect: allow
action: order:read
condition:
  any:
    - subject.role == "admin"
    - subject.id == resource.ownerId
    - all:
        - subject.department == resource.department
        - subject.level >= 3

# 策略是数据，不是代码：改规则不用发版
# 但也正因如此，策略仓库要像代码一样评审与版本化', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '一条可读的策略', body_md = 'policy: order-read
effect: allow
action: order:read
condition:
  any:
    - subject.role == "admin"
    - subject.id == resource.ownerId
    - all:
        - subject.department == resource.department
        - subject.level >= 3

# 策略是数据，不是代码：改规则不用发版
# 但也正因如此，策略仓库要像代码一样评审与版本化'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '策略引擎（OPA、Cedar、Casbin）的价值在于「把权限逻辑从业务代码里抽出来」，让规则可测试、可审计、可热更新。代价是多一次决策调用（通常几毫秒）和一套新的表达语言。如果权限规则只有三五条，写在服务里更划算；超过二十条、且经常变，就值得引入。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '策略引擎（OPA、Cedar、Casbin）的价值在于「把权限逻辑从业务代码里抽出来」，让规则可测试、可审计、可热更新。代价是多一次决策调用（通常几毫秒）和一套新的表达语言。如果权限规则只有三五条，写在服务里更划算；超过二十条、且经常变，就值得引入。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, 'RBAC 与 ABAC',
       '| 维度 | RBAC | ABAC |
| --- | --- | --- |
| 表达力 | 岗位级 | 任意属性组合 |
| 维护成本 | 角色多了会爆炸 | 规则少但需要属性 |
| 可解释性 | 高（看角色） | 中（要看命中哪条） |
| 典型场景 | 后台菜单权限 | 数据行级权限 |

实务上多数系统是混合：功能权限用 RBAC，数据权限用 ABAC。两者共用同一份「当前用户」上下文，避免各查一遍。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = 'RBAC 与 ABAC', body_md = '| 维度 | RBAC | ABAC |
| --- | --- | --- |
| 表达力 | 岗位级 | 任意属性组合 |
| 维护成本 | 角色多了会爆炸 | 规则少但需要属性 |
| 可解释性 | 高（看角色） | 中（要看命中哪条） |
| 典型场景 | 后台菜单权限 | 数据行级权限 |

实务上多数系统是混合：功能权限用 RBAC，数据权限用 ABAC。两者共用同一份「当前用户」上下文，避免各查一遍。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '属性来源要可信',
       '策略里的 `subject.department` 如果来自请求参数，整个模型就失效了——用户改一个字段就能越权。主体属性必须来自服务端会话或令牌，资源属性必须来自数据库，只有环境属性（IP、时间）可以来自请求。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '属性来源要可信', body_md = '策略里的 `subject.department` 如果来自请求参数，整个模型就失效了——用户改一个字段就能越权。主体属性必须来自服务端会话或令牌，资源属性必须来自数据库，只有环境属性（IP、时间）可以来自请求。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'abac-policy') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '权限校验有三个位置：过滤器/网关（粗粒度）、方法注解（接口级）、服务层（对象级）。只做前两个，就会出现「接口有权限、数据没权限」的越权；只做第三个，每个方法都要重复写，漏一个就是洞。合理组合是：网关挡住未登录，注解挡住无功能权限，服务层挡住越权访问。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '权限校验有三个位置：过滤器/网关（粗粒度）、方法注解（接口级）、服务层（对象级）。只做前两个，就会出现「接口有权限、数据没权限」的越权；只做第三个，每个方法都要重复写，漏一个就是洞。合理组合是：网关挡住未登录，注解挡住无功能权限，服务层挡住越权访问。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三层各管什么',
       '| 层 | 判断依据 | 例子 |
| --- | --- | --- |
| 网关/过滤器 | token 有效性、路径白名单 | 未登录直接 401 |
| 方法注解 | 功能权限 | `@PreAuthorize("hasAuthority(''order:read'')")` |
| 服务层 | 数据归属 | 订单 ownerId 是否等于当前用户 |

第三层无法用注解表达，因为它依赖「查出来的这条数据」。这也解释了为什么「加了权限框架还是越权」——框架只能覆盖前两层。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三层各管什么', body_md = '| 层 | 判断依据 | 例子 |
| --- | --- | --- |
| 网关/过滤器 | token 有效性、路径白名单 | 未登录直接 401 |
| 方法注解 | 功能权限 | `@PreAuthorize("hasAuthority(''order:read'')")` |
| 服务层 | 数据归属 | 订单 ownerId 是否等于当前用户 |

第三层无法用注解表达，因为它依赖「查出来的这条数据」。这也解释了为什么「加了权限框架还是越权」——框架只能覆盖前两层。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '对象级校验写在取数的地方',
       '@Service
class OrderService {
    Order getForUser(String id, UserContext ctx) {
        Order o = repo.findById(id).orElseThrow(NotFound::new);
        // 归属校验与取数放在一起，避免调用方忘记
        if (!o.ownerId().equals(ctx.userId()) && !ctx.hasRole("admin")) {
            throw new NotFoundException();   // 不暴露存在性
        }
        return o;
    }
}

// 更好：仓储层直接带条件，从 SQL 就查不到别人的数据
// repo.findByIdAndOwnerId(id, ctx.userId())
// 「查不到」比「查到了再判断」更难绕过', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '对象级校验写在取数的地方', body_md = '@Service
class OrderService {
    Order getForUser(String id, UserContext ctx) {
        Order o = repo.findById(id).orElseThrow(NotFound::new);
        // 归属校验与取数放在一起，避免调用方忘记
        if (!o.ownerId().equals(ctx.userId()) && !ctx.hasRole("admin")) {
            throw new NotFoundException();   // 不暴露存在性
        }
        return o;
    }
}

// 更好：仓储层直接带条件，从 SQL 就查不到别人的数据
// repo.findByIdAndOwnerId(id, ctx.userId())
// 「查不到」比「查到了再判断」更难绕过'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '最稳的模式是「按权限查数据」，而不是「查完再判断」。前者在 SQL 层就带上 `owner_id = ?`，即使忘记判断也拿不到别人的数据；后者一旦某个分支提前 return，校验就被跳过。这也是多租户系统里 `tenant_id` 必须出现在每条查询条件里的原因。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '最稳的模式是「按权限查数据」，而不是「查完再判断」。前者在 SQL 层就带上 `owner_id = ?`，即使忘记判断也拿不到别人的数据；后者一旦某个分支提前 return，校验就被跳过。这也是多租户系统里 `tenant_id` 必须出现在每条查询条件里的原因。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '权限失败返回什么要统一',
       '「无权访问」返回 403 会暴露资源存在；返回 404 更安全但不利于排障。对外接口用 404，内部管理端用 403，并在日志里记录真实原因。最差的做法是两种混用——同一个接口有时 403 有时 404，前端没法处理。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '权限失败返回什么要统一', body_md = '「无权访问」返回 403 会暴露资源存在；返回 404 更安全但不利于排障。对外接口用 404，内部管理端用 403，并在日志里记录真实原因。最差的做法是两种混用——同一个接口有时 403 有时 404，前端没法处理。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'authz-enforcement') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '签名密钥不能永远用一把。泄露、员工离职、合规要求都会逼你换。但直接换会让所有已签发的 token 立刻失效，用户集体掉线。正确做法是「双密钥并行」：新 key 开始签发，旧 key 继续验签，等旧 token 全部过期后再下线旧 key。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '签名密钥不能永远用一把。泄露、员工离职、合规要求都会逼你换。但直接换会让所有已签发的 token 立刻失效，用户集体掉线。正确做法是「双密钥并行」：新 key 开始签发，旧 key 继续验签，等旧 token 全部过期后再下线旧 key。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 2, 'json', 'JWKS 里同时存在两把公钥',
       '{
  "keys": [
    {"kty":"RSA","kid":"2026-12","use":"sig","alg":"RS256","n":"...","e":"AQAB"},
    {"kty":"RSA","kid":"2026-11","use":"sig","alg":"RS256","n":"...","e":"AQAB"}
  ]
}

// 头部 kid 决定用哪把：新签发的用 2026-12
// 旧 token 的 kid 是 2026-11，仍能验过
// 一个 token 的最长寿命过后，才能删除旧 key', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'CODE', language = 'json', title = 'JWKS 里同时存在两把公钥', body_md = '{
  "keys": [
    {"kty":"RSA","kid":"2026-12","use":"sig","alg":"RS256","n":"...","e":"AQAB"},
    {"kty":"RSA","kid":"2026-11","use":"sig","alg":"RS256","n":"...","e":"AQAB"}
  ]
}

// 头部 kid 决定用哪把：新签发的用 2026-12
// 旧 token 的 kid 是 2026-11，仍能验过
// 一个 token 的最长寿命过后，才能删除旧 key'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 3, NULL, NULL,
       '轮换的时间线要按「token 最大寿命」来排，不是按发版节奏。access token 15 分钟、refresh token 30 天，那么旧 key 至少要保留 30 天，否则用旧 refresh token 的用户会在半夜被登出。把这条写进运维手册，比记住「大概一个月」靠谱。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '轮换的时间线要按「token 最大寿命」来排，不是按发版节奏。access token 15 分钟、refresh token 30 天，那么旧 key 至少要保留 30 天，否则用旧 refresh token 的用户会在半夜被登出。把这条写进运维手册，比记住「大概一个月」靠谱。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 4, NULL, '轮换步骤',
       '| 步骤 | 动作 | 观察点 |
| --- | --- | --- |
| 1 | 新 key 加入 JWKS | 验签方能否拉到 |
| 2 | 切换签发用新 key | 新 token 的 kid 变了 |
| 3 | 旧 key 保留验签 | 无 401 上升 |
| 4 | 等最长 token 过期 | 按 refresh 寿命算 |
| 5 | 移除旧 key | 监控 401 是否抬头 |

第 1 步和第 2 步之间要留出缓存刷新时间：验签方通常缓存 JWKS 几十分钟，切太急会有窗口期验不过。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '轮换步骤', body_md = '| 步骤 | 动作 | 观察点 |
| --- | --- | --- |
| 1 | 新 key 加入 JWKS | 验签方能否拉到 |
| 2 | 切换签发用新 key | 新 token 的 kid 变了 |
| 3 | 旧 key 保留验签 | 无 401 上升 |
| 4 | 等最长 token 过期 | 按 refresh 寿命算 |
| 5 | 移除旧 key | 监控 401 是否抬头 |

第 1 步和第 2 步之间要留出缓存刷新时间：验签方通常缓存 JWKS 几十分钟，切太急会有窗口期验不过。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别把密钥写进代码或镜像',
       '`private static final String SECRET = "..."` 一旦进过 git，就等于永久泄露——历史记录里删不干净。密钥放密钥管理服务或环境变量，并在启动时校验「不是默认值」，防止测试配置被打包进生产镜像。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别把密钥写进代码或镜像', body_md = '`private static final String SECRET = "..."` 一旦进过 git，就等于永久泄露——历史记录里删不干净。密钥放密钥管理服务或环境变量，并在启动时校验「不是默认值」，防止测试配置被打包进生产镜像。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-rotation') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '无状态令牌的代价就是「签出去就收不回」。用户改密码、账号被盗、员工离职，都需要让已发出的 token 立刻失效。三种做法：短有效期 + 版本号、黑名单、令牌内省。选哪种取决于你能接受多长的失效延迟。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '无状态令牌的代价就是「签出去就收不回」。用户改密码、账号被盗、员工离职，都需要让已发出的 token 立刻失效。三种做法：短有效期 + 版本号、黑名单、令牌内省。选哪种取决于你能接受多长的失效延迟。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '三种吊销方式',
       '| 方式 | 失效延迟 | 成本 |
| --- | --- | --- |
| 短有效期 | 最长一个 access 寿命 | 无 |
| 令牌版本号 | 立即 | 每次请求查一次版本 |
| 黑名单（jti） | 立即 | 存到 token 过期为止 |
| 内省接口 | 立即 | 每请求一次远程调用 |

版本号方案最实用：用户表加一列 `token_version`，token 里带 `ver`，不一致就拒绝。改密码时 `+1`，一条 UPDATE 让所有设备下线。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '三种吊销方式', body_md = '| 方式 | 失效延迟 | 成本 |
| --- | --- | --- |
| 短有效期 | 最长一个 access 寿命 | 无 |
| 令牌版本号 | 立即 | 每次请求查一次版本 |
| 黑名单（jti） | 立即 | 存到 token 过期为止 |
| 内省接口 | 立即 | 每请求一次远程调用 |

版本号方案最实用：用户表加一列 `token_version`，token 里带 `ver`，不一致就拒绝。改密码时 `+1`，一条 UPDATE 让所有设备下线。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '版本号校验放在过滤器里',
       '// 过滤器只做一次轻量查询，结果进本地缓存（30 秒）
int ver = userCache.getTokenVersion(sub);
if (claims.get("ver", Integer.class) != ver) {
    throw new UnauthorizedException("会话已失效，请重新登录");
}

// 改密码 / 踢下线 / 发现异常登录时
userRepo.bumpTokenVersion(userId);   // UPDATE user SET token_version = token_version + 1

// 缓存 30 秒意味着最坏延迟 30 秒，
// 对「踢下线」场景通常可接受，对「紧急封号」要清缓存', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '版本号校验放在过滤器里', body_md = '// 过滤器只做一次轻量查询，结果进本地缓存（30 秒）
int ver = userCache.getTokenVersion(sub);
if (claims.get("ver", Integer.class) != ver) {
    throw new UnauthorizedException("会话已失效，请重新登录");
}

// 改密码 / 踢下线 / 发现异常登录时
userRepo.bumpTokenVersion(userId);   // UPDATE user SET token_version = token_version + 1

// 缓存 30 秒意味着最坏延迟 30 秒，
// 对「踢下线」场景通常可接受，对「紧急封号」要清缓存'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '黑名单只适合「少量、短期」的场景，比如单个 jti 被举报泄露。把所有已签发 token 都塞进黑名单，等于把无状态又变回有状态，还多了一次 Redis 查询。需要「全部失效」时用版本号，需要「精确作废一个」时才用黑名单。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '黑名单只适合「少量、短期」的场景，比如单个 jti 被举报泄露。把所有已签发 token 都塞进黑名单，等于把无状态又变回有状态，还多了一次 Redis 查询。需要「全部失效」时用版本号，需要「精确作废一个」时才用黑名单。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, 'refresh token 要能按设备吊销',
       '「退出所有设备」和「退出当前设备」是两个功能。refresh token 按设备存一条记录（设备 id、签发时间、最后使用时间），才能支持「只踢掉那台旧手机」。只存一个 refresh token，用户换机后旧设备永远在线。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = 'refresh token 要能按设备吊销', body_md = '「退出所有设备」和「退出当前设备」是两个功能。refresh token 按设备存一条记录（设备 id、签发时间、最后使用时间），才能支持「只踢掉那台旧手机」。只存一个 refresh token，用户换机后旧设备永远在线。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'token-revoke') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '前后端联调卡住时，八成的问题集中在五个地方：方法不对、路径不对、鉴权没带、请求体格式不对、跨域没过。按固定顺序排查，比随机改代码快得多——每次只排除一个变量，才能知道是哪一步坏的。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '前后端联调卡住时，八成的问题集中在五个地方：方法不对、路径不对、鉴权没带、请求体格式不对、跨域没过。按固定顺序排查，比随机改代码快得多——每次只排除一个变量，才能知道是哪一步坏的。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '五步排查法',
       '| 顺序 | 检查项 | 现象 |
| --- | --- | --- |
| 1 | 方法与路径 | 404 或 405 |
| 2 | 鉴权头 | 401 |
| 3 | 权限 | 403 |
| 4 | Content-Type 与 body | 400 或 415 |
| 5 | 跨域 | 浏览器报 CORS，服务端有日志 |

第 5 步的特征很明确：`curl` 通、浏览器不通。看到这个组合直接查响应头，不要在业务代码里找。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '五步排查法', body_md = '| 顺序 | 检查项 | 现象 |
| --- | --- | --- |
| 1 | 方法与路径 | 404 或 405 |
| 2 | 鉴权头 | 401 |
| 3 | 权限 | 403 |
| 4 | Content-Type 与 body | 400 或 415 |
| 5 | 跨域 | 浏览器报 CORS，服务端有日志 |

第 5 步的特征很明确：`curl` 通、浏览器不通。看到这个组合直接查响应头，不要在业务代码里找。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'bash', '用一条命令定位到层',
       '# 先绕过前端与浏览器，直接打服务
curl -i -X POST http://localhost:8080/api/v1/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d ''{"sku":"A-1001","qty":2}''

# 405 -> 方法或路径不对
# 401 -> token 没带/过期/签名不对
# 403 -> 有身份但无权限
# 415 -> Content-Type 不对
# 400 -> body 结构与契约不一致
# 200 但浏览器报错 -> 跨域', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '用一条命令定位到层', body_md = '# 先绕过前端与浏览器，直接打服务
curl -i -X POST http://localhost:8080/api/v1/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d ''{"sku":"A-1001","qty":2}''

# 405 -> 方法或路径不对
# 401 -> token 没带/过期/签名不对
# 403 -> 有身份但无权限
# 415 -> Content-Type 不对
# 400 -> body 结构与契约不一致
# 200 但浏览器报错 -> 跨域'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '还有一个高频问题：本地能跑、部署后 401。原因通常有三个：网关剥掉了 `Authorization` 头、Nginx 默认下划线头被丢弃（`underscores_in_headers`）、或者前后端时钟差太大导致 token 被判过期。先在部署环境用同样的 curl 复现，再逐层加代理，就能定位到哪一跳丢的头。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '还有一个高频问题：本地能跑、部署后 401。原因通常有三个：网关剥掉了 `Authorization` 头、Nginx 默认下划线头被丢弃（`underscores_in_headers`）、或者前后端时钟差太大导致 token 被判过期。先在部署环境用同样的 curl 复现，再逐层加代理，就能定位到哪一跳丢的头。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '把 token 的 exp 打印出来',
       '401 时先看 token 有没有过期，比读代码快。`jq -R "split(''.'')[1] | @base64d | fromjson"` 一行就能解出 payload，看一眼 `exp` 与当前时间的差距，能立刻排除一半的猜测。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '把 token 的 exp 打印出来', body_md = '401 时先看 token 有没有过期，比读代码快。`jq -R "split(''.'')[1] | @base64d | fromjson"` 一行就能解出 payload，看一眼 `exp` 与当前时间的差距，能立刻排除一半的猜测。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'api-debug-checklist') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '401 与 403 的排查路径完全不同，混在一起会把时间浪费在错误的方向。401 是「身份没通过」：token 缺失、格式不对、过期、签名错、iss/aud 不匹配。403 是「身份通过但权限不够」：角色缺失、数据不归属、策略拒绝。先看状态码，再看日志里的原因码。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '401 与 403 的排查路径完全不同，混在一起会把时间浪费在错误的方向。401 是「身份没通过」：token 缺失、格式不对、过期、签名错、iss/aud 不匹配。403 是「身份通过但权限不够」：角色缺失、数据不归属、策略拒绝。先看状态码，再看日志里的原因码。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '401 的六种原因',
       '| 原因 | 日志特征 | 排查 |
| --- | --- | --- |
| 缺头 | 无 Authorization | 前端拦截器是否生效 |
| 格式错 | 不以 Bearer 开头 | 是否拼了双空格 |
| 过期 | exp < now | 时钟偏移、token 寿命 |
| 签名错 | signature mismatch | 密钥/kid 是否正确 |
| iss/aud 不符 | claim 校验失败 | 是否跨环境用了 token |
| 已吊销 | ver 不匹配 | 是否刚改过密码 |

「跨环境用 token」很常见：把测试环境的 token 粘到生产调试，签名能过（如果共用一个密钥）但 aud 不对，或者干脆密钥不同直接报签名错。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '401 的六种原因', body_md = '| 原因 | 日志特征 | 排查 |
| --- | --- | --- |
| 缺头 | 无 Authorization | 前端拦截器是否生效 |
| 格式错 | 不以 Bearer 开头 | 是否拼了双空格 |
| 过期 | exp < now | 时钟偏移、token 寿命 |
| 签名错 | signature mismatch | 密钥/kid 是否正确 |
| iss/aud 不符 | claim 校验失败 | 是否跨环境用了 token |
| 已吊销 | ver 不匹配 | 是否刚改过密码 |

「跨环境用 token」很常见：把测试环境的 token 粘到生产调试，签名能过（如果共用一个密钥）但 aud 不对，或者干脆密钥不同直接报签名错。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'bash', '三分钟定位 401',
       '# 1. 解出 payload 看 exp / iss / aud
TOKEN=$(echo $RAW | cut -d. -f2 | tr "_-" "/+" | base64 -d 2>/dev/null)
echo $TOKEN | jq "{sub,iss,aud,exp,ver}"

# 2. 对比当前时间（注意 exp 是秒）
date +%s

# 3. 确认公钥与 kid 对得上
curl -s https://auth.example.com/.well-known/jwks.json | jq ''.keys[].kid''

# 4. 服务端日志按 traceId 找具体拒绝原因
# 不要只看状态码，要看 error_description', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'bash', title = '三分钟定位 401', body_md = '# 1. 解出 payload 看 exp / iss / aud
TOKEN=$(echo $RAW | cut -d. -f2 | tr "_-" "/+" | base64 -d 2>/dev/null)
echo $TOKEN | jq "{sub,iss,aud,exp,ver}"

# 2. 对比当前时间（注意 exp 是秒）
date +%s

# 3. 确认公钥与 kid 对得上
curl -s https://auth.example.com/.well-known/jwks.json | jq ''.keys[].kid''

# 4. 服务端日志按 traceId 找具体拒绝原因
# 不要只看状态码，要看 error_description'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '403 的排查更依赖「策略可解释」。如果权限框架只返回「拒绝」，你就只能猜是角色没配、还是数据不归属。好的实现会在日志里记下「命中/未命中哪条规则、主体属性是什么、资源属性是什么」，把排障从「猜」变成「读」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '403 的排查更依赖「策略可解释」。如果权限框架只返回「拒绝」，你就只能猜是角色没配、还是数据不归属。好的实现会在日志里记下「命中/未命中哪条规则、主体属性是什么、资源属性是什么」，把排障从「猜」变成「读」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别在响应里区分「用户不存在」和「密码错误」',
       '登录失败统一返回「账号或密码错误」，否则接口就成了账号枚举工具。同理，401 的 `error_description` 对外要模糊，对内日志要详细——这两份信息不该是同一份。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在响应里区分「用户不存在」和「密码错误」', body_md = '登录失败统一返回「账号或密码错误」，否则接口就成了账号枚举工具。同理，401 的 `error_description` 对外要模糊，对内日志要详细——这两份信息不该是同一份。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-failure-debug') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '鉴权相关的日志有两个用途：排障和审计。排障要「谁在什么时候被拒、为什么」，审计要「谁在什么时候做了什么敏感操作」。两者的共同要求是：能定位到人、能回溯到请求、且不泄露凭据。把 token 原样打进日志，等于把审计系统变成泄露源。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '鉴权相关的日志有两个用途：排障和审计。排障要「谁在什么时候被拒、为什么」，审计要「谁在什么时候做了什么敏感操作」。两者的共同要求是：能定位到人、能回溯到请求、且不泄露凭据。把 token 原样打进日志，等于把审计系统变成泄露源。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '该记与不该记',
       '| 字段 | 记 | 说明 |
| --- | --- | --- |
| sub / userId | 是 | 定位到人 |
| jti | 是 | 定位到具体令牌 |
| traceId | 是 | 串联调用链 |
| 结果与原因码 | 是 | 区分 401/403 |
| token 全文 | 否 | 拿到即可冒充 |
| 密码/验证码 | 否 | 任何形式都不行 |
| 身份证/手机号 | 脱敏 | 保留后四位 |

`jti` 值得记：它能回答「这个 token 是不是被重复使用了」，而这正是令牌泄露检测的基础。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '该记与不该记', body_md = '| 字段 | 记 | 说明 |
| --- | --- | --- |
| sub / userId | 是 | 定位到人 |
| jti | 是 | 定位到具体令牌 |
| traceId | 是 | 串联调用链 |
| 结果与原因码 | 是 | 区分 401/403 |
| token 全文 | 否 | 拿到即可冒充 |
| 密码/验证码 | 否 | 任何形式都不行 |
| 身份证/手机号 | 脱敏 | 保留后四位 |

`jti` 值得记：它能回答「这个 token 是不是被重复使用了」，而这正是令牌泄露检测的基础。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'java', '脱敏要写在日志出口，不是调用点',
       '// 统一在 appender 层做，避免有人忘了脱敏
public String mask(String line) {
    return line
        .replaceAll("(?i)(authorization:\s*bearer\s+)[\\w-\\.]+", "$1***")
        .replaceAll("(?i)(access_token=)[^&\\s]+", "$1***")
        .replaceAll("(?<!\d)(1[3-9]\d{2})\d{4}(\d{4})(?!\d)", "$1****$2");
}

// 结构化日志更好：字段级脱敏，不靠正则兜底
// log.info("auth failed sub={} jti={} reason={}", sub, jti, reason);
// 永远不要把整个请求头 map 直接打印出来', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'java', title = '脱敏要写在日志出口，不是调用点', body_md = '// 统一在 appender 层做，避免有人忘了脱敏
public String mask(String line) {
    return line
        .replaceAll("(?i)(authorization:\s*bearer\s+)[\\w-\\.]+", "$1***")
        .replaceAll("(?i)(access_token=)[^&\\s]+", "$1***")
        .replaceAll("(?<!\d)(1[3-9]\d{2})\d{4}(\d{4})(?!\d)", "$1****$2");
}

// 结构化日志更好：字段级脱敏，不靠正则兜底
// log.info("auth failed sub={} jti={} reason={}", sub, jti, reason);
// 永远不要把整个请求头 map 直接打印出来'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '审计日志要单独存、单独授权、保留更久。和业务日志混在一起的结果是：业务日志按天清理，审计记录跟着一起没了。合规场景（金融、医疗）通常要求审计日志保留 6 个月到 3 年，并且写入后不可修改——这决定了它得单独一张表或一个日志库。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '审计日志要单独存、单独授权、保留更久。和业务日志混在一起的结果是：业务日志按天清理，审计记录跟着一起没了。合规场景（金融、医疗）通常要求审计日志保留 6 个月到 3 年，并且写入后不可修改——这决定了它得单独一张表或一个日志库。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '日志注入也是漏洞',
       '把用户可控的字符串直接拼进日志，攻击者可以插入换行伪造日志行，让审计记录看起来像是别人做的。结构化日志（JSON 字段）天然免疫，字符串拼接则必须转义换行与控制字符。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '日志注入也是漏洞', body_md = '把用户可控的字符串直接拼进日志，攻击者可以插入换行伪造日志行，让审计记录看起来像是别人做的。结构化日志（JSON 字段）天然免疫，字符串拼接则必须转义换行与控制字符。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-logging') AND sort_order > 5;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 1, NULL, NULL,
       '鉴权类问题有个特点：功能测试全过，安全问题全在边界上。上线前按清单逐条过一遍，比在代码里反复 review 更有效——因为清单能覆盖「忘了做」的情况，而 review 只能发现「写错了」。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 1);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '鉴权类问题有个特点：功能测试全过，安全问题全在边界上。上线前按清单逐条过一遍，比在代码里反复 review 更有效——因为清单能覆盖「忘了做」的情况，而 review 只能发现「写错了」。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening') AND sort_order = 1;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TABLE', 2, NULL, '上线清单',
       '| 项 | 检查点 |
| --- | --- |
| 传输 | 全站 HTTPS，HSTS 已开 |
| 令牌 | access 短、refresh 可吊销 |
| 存储 | 前端不用 localStorage 存令牌 |
| Cookie | HttpOnly + Secure + SameSite |
| 越权 | 每个详情接口都校验归属 |
| 枚举 | 登录失败信息不区分账号是否存在 |
| 限流 | 登录、验证码、找回密码有频次限制 |
| 密钥 | 不在代码与镜像里，启动校验非默认值 |
| 日志 | token 与密码不落盘 |
| 默认 | 新增接口默认拒绝 |

最后一条最难做到，但收益最大：权限框架配成「白名单放行」而不是「黑名单拦截」，新接口忘了配权限时是 403，不是裸奔。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 2);
UPDATE content_block SET block_type = 'TABLE', language = NULL, title = '上线清单', body_md = '| 项 | 检查点 |
| --- | --- |
| 传输 | 全站 HTTPS，HSTS 已开 |
| 令牌 | access 短、refresh 可吊销 |
| 存储 | 前端不用 localStorage 存令牌 |
| Cookie | HttpOnly + Secure + SameSite |
| 越权 | 每个详情接口都校验归属 |
| 枚举 | 登录失败信息不区分账号是否存在 |
| 限流 | 登录、验证码、找回密码有频次限制 |
| 密钥 | 不在代码与镜像里，启动校验非默认值 |
| 日志 | token 与密码不落盘 |
| 默认 | 新增接口默认拒绝 |

最后一条最难做到，但收益最大：权限框架配成「白名单放行」而不是「黑名单拦截」，新接口忘了配权限时是 403，不是裸奔。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening') AND sort_order = 2;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'CODE', 3, 'yaml', '安全响应头与默认拒绝',
       '# 安全头（网关统一加）
Strict-Transport-Security: max-age=31536000; includeSubDomains
X-Content-Type-Options: nosniff
Referrer-Policy: strict-origin-when-cross-origin
Content-Security-Policy: default-src ''self''

# Spring Security：默认拒绝，只放行显式声明的
spring:
  security:
    # 所有请求默认需要认证
    # 白名单只有 /actuator/health、/api/v1/auth/login

# 别用 permitAll() 图省事：
# 一个 permitAll 就可能让内部接口暴露到公网', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 3);
UPDATE content_block SET block_type = 'CODE', language = 'yaml', title = '安全响应头与默认拒绝', body_md = '# 安全头（网关统一加）
Strict-Transport-Security: max-age=31536000; includeSubDomains
X-Content-Type-Options: nosniff
Referrer-Policy: strict-origin-when-cross-origin
Content-Security-Policy: default-src ''self''

# Spring Security：默认拒绝，只放行显式声明的
spring:
  security:
    # 所有请求默认需要认证
    # 白名单只有 /actuator/health、/api/v1/auth/login

# 别用 permitAll() 图省事：
# 一个 permitAll 就可能让内部接口暴露到公网'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening') AND sort_order = 3;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'PARAGRAPH', 4, NULL, NULL,
       '还有两件容易被忽略的事：一是「上线后要能快速失效」，也就是有版本号或黑名单的开关，出事时能一键踢掉所有会话；二是「要有告警」，401/403 的突增通常意味着扫描或配置错误，没有告警就只能等用户投诉。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 4);
UPDATE content_block SET block_type = 'PARAGRAPH', language = NULL, title = NULL, body_md = '还有两件容易被忽略的事：一是「上线后要能快速失效」，也就是有版本号或黑名单的开关，出事时能一键踢掉所有会话；二是「要有告警」，401/403 的突增通常意味着扫描或配置错误，没有告警就只能等用户投诉。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening') AND sort_order = 4;

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, 'TIP', 5, NULL, '别在错误信息里暴露实现',
       '「用户不存在」「密码错误」「token 签名不匹配」「用户已被锁定」这些差异对外都是攻击者的信号。对外统一措辞，对内日志保留细节——安全性与可维护性并不冲突，只是要分两个出口。', NULL
FROM lesson l JOIN course co ON co.id = l.course_id
WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening'
  AND NOT EXISTS (SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = 5);
UPDATE content_block SET block_type = 'TIP', language = NULL, title = '别在错误信息里暴露实现', body_md = '「用户不存在」「密码错误」「token 签名不匹配」「用户已被锁定」这些差异对外都是攻击者的信号。对外统一措辞，对内日志保留细节——安全性与可维护性并不冲突，只是要分两个出口。'
WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening') AND sort_order = 5;

DELETE FROM content_block WHERE lesson_id = (SELECT l.id FROM lesson l JOIN course co ON co.id = l.course_id WHERE co.slug = 'api-auth-basics' AND l.slug = 'auth-hardening') AND sort_order > 5;

