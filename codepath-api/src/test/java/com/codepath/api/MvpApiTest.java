package com.codepath.api;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.hamcrest.Matchers.greaterThanOrEqualTo;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class MvpApiTest {

    @Autowired
    MockMvc mockMvc;

    @Autowired
    org.springframework.jdbc.core.JdbcTemplate jdbcTemplate;

    @Test
    void categoriesIncludeInterviewGuide() throws Exception {
        mockMvc.perform(get("/api/v1/categories"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(7))))
                .andExpect(jsonPath("$.data[?(@.code=='interview')].name").value(org.hamcrest.Matchers.hasItem("面试宝典")));
    }

    @Test
    void learningPathsAvailable() throws Exception {
        mockMvc.perform(get("/api/v1/learning-paths"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))));
    }

    @Test
    void metaLanguagesMatchMvpDefaults() throws Exception {
        mockMvc.perform(get("/api/v1/meta/languages"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(8)))
                .andExpect(jsonPath("$.data[?(@.id=='java')].runtime").value(org.hamcrest.Matchers.hasItem("OpenJDK 17")))
                .andExpect(jsonPath("$.data[?(@.id=='kotlin')].runtime").value(org.hamcrest.Matchers.hasItem("Kotlin 1.9 + JVM")));
    }

    @Test
    void loginAndFetchCourses() throws Exception {
        String token = login("demo", "demo123");
        mockMvc.perform(get("/api/v1/courses").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.total").value(greaterThanOrEqualTo(1)));
    }

    @Test
    void authMeAndUpdateProfile() throws Exception {
        String token = login("demo", "demo123");
        mockMvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.username").value("demo"))
                .andExpect(jsonPath("$.data.displayName").isNotEmpty());

        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .put("/api/v1/auth/profile")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"displayName\":\"演示用户\",\"targetRole\":\"Java后端\",\"prepareWeeks\":6}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.displayName").value("演示用户"))
                .andExpect(jsonPath("$.data.targetRole").value("Java后端"))
                .andExpect(jsonPath("$.data.token").isNotEmpty());

        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .put("/api/v1/auth/password")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"currentPassword\":\"demo123\",\"newPassword\":\"demo1234\"}"))
                .andExpect(status().isOk());
        // 改回原密码，避免干扰其它用例
        String token2 = login("demo", "demo1234");
        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .put("/api/v1/auth/password")
                        .header("Authorization", "Bearer " + token2)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"currentPassword\":\"demo1234\",\"newPassword\":\"demo123\"}"))
                .andExpect(status().isOk());
    }

    @Test
    void dailyProblemRotatesByDate() throws Exception {
        mockMvc.perform(get("/api/v1/problems/daily"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.slug").isNotEmpty())
                .andExpect(jsonPath("$.data.date").isNotEmpty())
                .andExpect(jsonPath("$.data.title").isNotEmpty());
    }

    @Test
    void problemProgressReflectsAttempts() throws Exception {
        String token = login("demo", "demo123");
        mockMvc.perform(get("/api/v1/problems/progress").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data").isArray());

        MvcResult submit = mockMvc.perform(post("/api/v1/submissions")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"problemId\":1,\"language\":\"java\",\"code\":\"public class Main { public static void main(String[] args) { } }\"}"))
                .andExpect(status().isOk())
                .andReturn();
        long submissionId = extractLong(submit.getResponse().getContentAsString(), "submissionId");
        awaitVerdict(token, submissionId, "WA");

        mockMvc.perform(get("/api/v1/problems/progress").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))))
                .andExpect(jsonPath("$.data[0].slug").isNotEmpty())
                .andExpect(jsonPath("$.data[0].attempts").value(greaterThanOrEqualTo(1)));
    }

    @Test
    void courseFavoritesCloudSync() throws Exception {
        String token = login("demo", "demo123");
        mockMvc.perform(post("/api/v1/favorites/courses/java-backend-basics")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/favorites/courses").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))))
                .andExpect(jsonPath("$.data[0]").value("java-backend-basics"));

        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .put("/api/v1/favorites/courses")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"slugs\":[\"java-backend-basics\",\"http-rest-basics\"]}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(2)));

        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .delete("/api/v1/favorites/courses/http-rest-basics")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/favorites/courses").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0]").value("java-backend-basics"));
    }

    @Test
    void judgeSubmitAndTrainingDashboard() throws Exception {
        String token = login("demo", "demo123");

        mockMvc.perform(get("/api/v1/problems"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(5))));

        mockMvc.perform(get("/api/v1/problems/sum-two-numbers"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.slug").value("sum-two-numbers"));

        // 模拟判题：代码不含期望输出 → WA，并沉淀错题
        MvcResult submit = mockMvc.perform(post("/api/v1/submissions")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"problemId\":1,\"language\":\"java\",\"code\":\"public class Main { public static void main(String[] args) { } }\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.submissionId").isNumber())
                .andReturn();
        long submissionId = extractLong(submit.getResponse().getContentAsString(), "submissionId");

        awaitVerdict(token, submissionId, "WA");

        mockMvc.perform(get("/api/v1/submissions").header("Authorization", "Bearer " + token)
                        .param("problemId", "1")
                        .param("limit", "10"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))))
                .andExpect(jsonPath("$.data[0].submissionId").isNumber());

        MvcResult mistakes = mockMvc.perform(get("/api/v1/mistakes").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))))
                .andExpect(jsonPath("$.data[0].lastCode").isNotEmpty())
                .andExpect(jsonPath("$.data[0].knowledgePoints").isArray())
                .andReturn();
        long mistakeId = extractLong(mistakes.getResponse().getContentAsString(), "id");
        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .delete("/api/v1/mistakes/" + mistakeId)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/knowledge-points/java.oop/related"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.knowledgeCode").value("java.oop"))
                .andExpect(jsonPath("$.data.problems", hasSize(greaterThanOrEqualTo(1))));

        mockMvc.perform(get("/api/v1/training/dashboard").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data").isMap());
    }

    @Test
    void interviewSessionExposesTokenBudget() throws Exception {
        String token = login("demo", "demo123");
        MvcResult created = mockMvc.perform(post("/api/v1/interviews")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"targetRole\":\"Java后端\",\"difficulty\":\"EASY\",\"topic\":\"基础\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.sessionId").isNumber())
                .andExpect(jsonPath("$.data.tokenBudget").value(8000))
                .andExpect(jsonPath("$.data.tokenUsed").isNumber())
                .andReturn();
        long sessionId = extractLong(created.getResponse().getContentAsString(), "sessionId");

        mockMvc.perform(get("/api/v1/interviews").header("Authorization", "Bearer " + token)
                        .param("limit", "10"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))))
                .andExpect(jsonPath("$.data[0].sessionId").isNumber());

        mockMvc.perform(get("/api/v1/interviews/" + sessionId).header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.sessionId").value((int) sessionId))
                .andExpect(jsonPath("$.data.status").value("ACTIVE"));

        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .delete("/api/v1/interviews/" + sessionId)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));

        mockMvc.perform(get("/api/v1/interviews/" + sessionId).header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(40400));
    }

    @Test
    void siteSearchReturnsHits() throws Exception {
        mockMvc.perform(get("/api/v1/search").param("q", "两数"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data.problems", hasSize(greaterThanOrEqualTo(1))));
    }

    /** 登录 → 学/练/面旁路：赛、社区、成长、简历/JD、检索 */
    @Test
    void platformJourneySmoke() throws Exception {
        String token = login("demo", "demo123");

        mockMvc.perform(get("/api/v1/courses").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.total").value(greaterThanOrEqualTo(1)));

        mockMvc.perform(get("/api/v1/problems"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))));

        mockMvc.perform(get("/api/v1/search").param("q", "Java"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));

        mockMvc.perform(get("/api/v1/community/posts").param("limit", "10"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))));

        MvcResult post = mockMvc.perform(post("/api/v1/community/posts")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"冒烟帖\",\"body\":\"journey smoke\",\"categoryCode\":\"backend\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.id").isNumber())
                .andReturn();
        long postId = extractLong(post.getResponse().getContentAsString(), "id");

        mockMvc.perform(get("/api/v1/community/posts/" + postId))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.title").value("冒烟帖"));

        mockMvc.perform(post("/api/v1/community/posts/" + postId + "/comments")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"body\":\"冒烟评论\"}"))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/community/posts").param("category", "backend").param("limit", "20"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))));

        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .delete("/api/v1/community/posts/" + postId)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/community/posts/" + postId))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(40400));

        mockMvc.perform(get("/api/v1/growth/me").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));

        mockMvc.perform(get("/api/v1/growth/leaderboard").param("type", "points").param("limit", "10"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data").isArray());

        MvcResult checkin = mockMvc.perform(post("/api/v1/growth/checkin")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        String checkinBody = checkin.getResponse().getContentAsString();
        if (!(checkinBody.contains("\"code\":0") || checkinBody.contains("今日已打卡"))) {
            throw new AssertionError("unexpected checkin response: " + checkinBody);
        }

        mockMvc.perform(post("/api/v1/resumes")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"冒烟简历\",\"content\":\"Java Spring Boot\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));

        mockMvc.perform(get("/api/v1/resumes").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))));

        mockMvc.perform(post("/api/v1/jds")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"冒烟 JD\",\"content\":\"需要 Java 与 Spring\"}"))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/jds").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))));

        mockMvc.perform(get("/api/v1/training/dashboard").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data").isMap());
    }

    @Test
    void adminDashboardOverview() throws Exception {
        String adminToken = login("admin", "admin123");
        mockMvc.perform(get("/api/v1/admin/dashboard").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.userCount").value(greaterThanOrEqualTo(1)))
                .andExpect(jsonPath("$.data.publishedProblems").value(greaterThanOrEqualTo(1)))
                .andExpect(jsonPath("$.data.submissionCount").value(greaterThanOrEqualTo(0)));
    }

    @Test
    void adminCanListFeedbackAndNormalUserCannot() throws Exception {
        String userToken = login("demo", "demo123");
        mockMvc.perform(post("/api/v1/feedback")
                        .header("Authorization", "Bearer " + userToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"category\":\"BUG\",\"title\":\"冒烟反馈：后台列表\",\"body\":\"管理员应该能在后台看到这一条\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));

        String adminToken = login("admin", "admin123");
        mockMvc.perform(get("/api/v1/admin/feedback").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.items", hasSize(greaterThanOrEqualTo(1))))
                .andExpect(jsonPath("$.data.items[0].title").isNotEmpty())
                .andExpect(jsonPath("$.data.counts.all").value(greaterThanOrEqualTo(1)));

        // 状态筛选只回 OPEN
        mockMvc.perform(get("/api/v1/admin/feedback")
                        .header("Authorization", "Bearer " + adminToken)
                        .param("status", "OPEN"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.items[*].status",
                        org.hamcrest.Matchers.everyItem(org.hamcrest.Matchers.is("OPEN"))));

        // 关键词命中标题
        mockMvc.perform(get("/api/v1/admin/feedback")
                        .header("Authorization", "Bearer " + adminToken)
                        .param("q", "冒烟反馈"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.items", hasSize(greaterThanOrEqualTo(1))));

        // 非法状态给 40000，不静默当成「不筛」
        mockMvc.perform(get("/api/v1/admin/feedback")
                        .header("Authorization", "Bearer " + adminToken)
                        .param("status", "WHATEVER"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(40000));

        // 普通用户拿不到后台列表
        mockMvc.perform(get("/api/v1/admin/feedback").header("Authorization", "Bearer " + userToken))
                .andExpect(status().isForbidden());
    }

    /**
     * 8080 根路径的引导页除了前端地址，也要给出运营后台入口（与启动日志同一份配置）；
     * 后台仍受 /api/v1/admin/** 的 ADMIN 限制，这里只断言「有提示」，不是「能访问」。
     */
    @Test
    void rootGuidePageMentionsAdminConsole() throws Exception {
        MvcResult page = mockMvc.perform(get("/").accept(MediaType.TEXT_HTML))
                .andExpect(status().isOk())
                .andReturn();
        // 未显式声明 charset 时 MockHttpServletResponse 默认按 ISO-8859-1 取，中文会乱码，必须指定 UTF-8
        String html = page.getResponse().getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
        org.junit.jupiter.api.Assertions.assertTrue(html.contains("http://localhost:5174"),
                "引导页缺少运营后台地址");
        org.junit.jupiter.api.Assertions.assertTrue(html.contains("运营后台"),
                "引导页缺少运营后台说明");

        mockMvc.perform(get("/").accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.admin").value("http://localhost:5174"));
    }

    @Test
    void sandboxStatusSeparatesSummaryFromRawProbeDetail() throws Exception {
        String adminToken = login("admin", "admin123");
        MvcResult res = mockMvc.perform(get("/api/v1/admin/system-status")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.sandbox.summary").isNotEmpty())
                .andExpect(jsonPath("$.data.sandbox.note").isNotEmpty())
                // note 只讲模式含义，不能再把 docker 的探测原文（CreateProcess 那种）重复拼进来
                .andExpect(jsonPath("$.data.sandbox.note",
                        org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString("CreateProcess"))))
                .andExpect(jsonPath("$.data.sandbox.note",
                        org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString("无法执行 docker"))))
                .andReturn();
        String body = res.getResponse().getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
        String summary = com.jayway.jsonpath.JsonPath.read(body, "$.data.sandbox.summary");
        org.junit.jupiter.api.Assertions.assertFalse(summary.contains("CreateProcess"),
                "summary 里不该出现原始异常文本：" + summary);
    }

    @Test
    void lessonBlocksReplaceAndPublishedProblems() throws Exception {
        String adminToken = login("admin", "admin123");

        mockMvc.perform(get("/api/v1/problems/max-of-two"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.slug").value("max-of-two"));

        // 编辑草稿章节内容块（ready-to-publish）
        MvcResult drafts = mockMvc.perform(get("/api/v1/admin/lessons")
                        .header("Authorization", "Bearer " + adminToken)
                        .param("status", "DRAFT"))
                .andExpect(status().isOk())
                .andReturn();
        long lessonId = extractLessonIdBySlug(drafts.getResponse().getContentAsString(), "ready-to-publish");

        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .put("/api/v1/admin/lessons/" + lessonId)
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "title":"待审核：Maven 基础",
                                  "blocks":[
                                    {"blockType":"PARAGRAPH","bodyMd":"坐标与生命周期。"},
                                    {"blockType":"TIP","title":"提示","bodyMd":"先读官方指南"},
                                    {"blockType":"CODE","language":"xml","title":"pom 片段","bodyMd":"<dependency/>"},
                                    {"blockType":"LINK","title":"Maven 指南","bodyMd":"官方","externalUrl":"https://maven.apache.org/guides/"}
                                  ]
                                }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));

        MvcResult detail = mockMvc.perform(get("/api/v1/admin/lessons/" + lessonId)
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.blocks", hasSize(4)))
                .andReturn();
        String body = detail.getResponse().getContentAsString();
        if (!body.contains("CODE") || !body.contains("TIP")) {
            throw new AssertionError("expected CODE/TIP blocks in " + body);
        }
    }

    @Test
    void adminRetentionCleanupEndpoint() throws Exception {
        String adminToken = login("admin", "admin123");
        mockMvc.perform(get("/api/v1/admin/retention/status").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));
        mockMvc.perform(post("/api/v1/admin/retention/cleanup").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.interviewMessagesDeleted").isNumber());
        mockMvc.perform(get("/api/v1/admin/ai-status").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.preferredProvider").isNotEmpty())
                .andExpect(jsonPath("$.data.usingTemplateFallback").value(true));

        mockMvc.perform(get("/api/v1/admin/system-status").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.judgeQueue.mode").value(org.hamcrest.Matchers.anyOf(
                        org.hamcrest.Matchers.is("in_memory_queue"),
                        org.hamcrest.Matchers.is("rocketmq"))))
                .andExpect(jsonPath("$.data.database.status").value("up"));
    }

    @Test
    void adminProblemReviewAndAiLogs() throws Exception {
        String adminToken = login("admin", "admin123");

        mockMvc.perform(get("/api/v1/admin/problems").header("Authorization", "Bearer " + adminToken)
                        .param("status", "DRAFT"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(greaterThanOrEqualTo(1))));

        // 种子草稿 draft-max-of-two：提交审核 → 发布
        MvcResult list = mockMvc.perform(get("/api/v1/admin/problems")
                        .header("Authorization", "Bearer " + adminToken)
                        .param("status", "DRAFT"))
                .andExpect(status().isOk())
                .andReturn();
        long problemId = extractDraftProblemId(list.getResponse().getContentAsString());

        mockMvc.perform(post("/api/v1/admin/problems/" + problemId + "/submit-review")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));

        mockMvc.perform(post("/api/v1/admin/problems/" + problemId + "/publish")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"reviewer\":\"admin\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));

        mockMvc.perform(get("/api/v1/admin/ai-call-logs").header("Authorization", "Bearer " + adminToken)
                        .param("limit", "20"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data").isArray());
    }

    @Test
    void deleteOwnSubmissionRemovesRecord() throws Exception {
        String token = login("demo", "demo123");
        Long demoId = jdbcTemplate.queryForObject(
                "SELECT id FROM cp_user WHERE username = 'demo'", Long.class);
        /* 直接落一条已判完的记录：判题是否跑通不是这条用例的验证点，避免依赖异步 worker */
        jdbcTemplate.update(
                "INSERT INTO submission (user_id, problem_id, language, code_object_key, code_hash, status, source_code)"
                        + " VALUES (?, 1, 'java', 'test/delete-me', 'hash-delete-me', 'COMPLETED', '// to be deleted')",
                demoId);
        Long submissionId = jdbcTemplate.queryForObject(
                "SELECT MAX(id) FROM submission WHERE user_id = ?", Long.class, demoId);

        mockMvc.perform(delete("/api/v1/submissions/" + submissionId)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0));

        // 删干净的证据：再查这条提交应当是 404，同时列表里不再出现
        mockMvc.perform(get("/api/v1/submissions/" + submissionId)
                        .header("Authorization", "Bearer " + token))
                .andExpect(jsonPath("$.code").value(40400));
        mockMvc.perform(get("/api/v1/submissions").header("Authorization", "Bearer " + token)
                        .param("problemId", "1")
                        .param("limit", "100"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[?(@.submissionId==" + submissionId + ")]", hasSize(0)));

        // 别人的提交不能删：留着原记录并返回 404，不泄露存在性
        jdbcTemplate.update(
                "INSERT INTO submission (user_id, problem_id, language, code_object_key, code_hash, status)"
                        + " VALUES (?, 1, 'java', 'test/other-user', 'hash-other', 'COMPLETED')",
                demoId + 999_999);
        Long foreignId = jdbcTemplate.queryForObject(
                "SELECT MAX(id) FROM submission WHERE user_id = ?", Long.class, demoId + 999_999);
        mockMvc.perform(delete("/api/v1/submissions/" + foreignId)
                        .header("Authorization", "Bearer " + token))
                .andExpect(jsonPath("$.code").value(40400));
        Integer still = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM submission WHERE id = ?", Integer.class, foreignId);
        org.junit.jupiter.api.Assertions.assertEquals(1, still);
        jdbcTemplate.update("DELETE FROM submission WHERE id = ?", foreignId);
    }

    @Test
    void batchDeleteSkipsPendingAndForeign() throws Exception {
        String token = login("demo", "demo123");
        Long demoId = jdbcTemplate.queryForObject(
                "SELECT id FROM cp_user WHERE username = 'demo'", Long.class);
        Long otherId = demoId + 999_999;
        /* 三条本人已判完 + 一条本人判题中 + 一条别人的，验证「删该删的、跳过该跳过的」 */
        jdbcTemplate.update(
                "INSERT INTO submission (user_id, problem_id, language, code_object_key, code_hash, status)"
                        + " VALUES (?, 1, 'java', 'test/batch-a', 'hash-batch-a', 'COMPLETED')", demoId);
        Long a = jdbcTemplate.queryForObject(
                "SELECT MAX(id) FROM submission WHERE user_id = ?", Long.class, demoId);
        jdbcTemplate.update(
                "INSERT INTO submission (user_id, problem_id, language, code_object_key, code_hash, status)"
                        + " VALUES (?, 1, 'java', 'test/batch-b', 'hash-batch-b', 'COMPLETED')", demoId);
        Long b = jdbcTemplate.queryForObject(
                "SELECT MAX(id) FROM submission WHERE user_id = ?", Long.class, demoId);
        jdbcTemplate.update(
                "INSERT INTO submission (user_id, problem_id, language, code_object_key, code_hash, status)"
                        + " VALUES (?, 1, 'java', 'test/batch-pending', 'hash-batch-pending', 'PENDING')", demoId);
        Long pending = jdbcTemplate.queryForObject(
                "SELECT MAX(id) FROM submission WHERE user_id = ?", Long.class, demoId);
        jdbcTemplate.update(
                "INSERT INTO submission (user_id, problem_id, language, code_object_key, code_hash, status)"
                        + " VALUES (?, 1, 'java', 'test/batch-other', 'hash-batch-other', 'COMPLETED')", otherId);
        Long foreign = jdbcTemplate.queryForObject(
                "SELECT MAX(id) FROM submission WHERE user_id = ?", Long.class, otherId);

        mockMvc.perform(post("/api/v1/submissions/batch-delete")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"ids\":[" + a + "," + b + "," + pending + "," + foreign + "]}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data.deleted").value(2))
                .andExpect(jsonPath("$.data.skipped.length()").value(2));

        org.junit.jupiter.api.Assertions.assertEquals(0, jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM submission WHERE id IN (?, ?)", Integer.class, a, b));
        org.junit.jupiter.api.Assertions.assertEquals(1, jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM submission WHERE id = ?", Integer.class, pending));
        org.junit.jupiter.api.Assertions.assertEquals(1, jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM submission WHERE id = ?", Integer.class, foreign));

        // 空 ids 直接拒绝，不能变成「删掉全部」
        mockMvc.perform(post("/api/v1/submissions/batch-delete")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"ids\":[]}"))
                .andExpect(jsonPath("$.code").value(40000));

        jdbcTemplate.update("DELETE FROM submission WHERE id IN (?, ?)", pending, foreign);
    }

    private String login(String username, String password) throws Exception {
        MvcResult login = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"username\":\"" + username + "\",\"password\":\"" + password + "\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.token").isNotEmpty())
                .andReturn();
        return login.getResponse().getContentAsString()
                .replaceAll("(?s).*\"token\"\\s*:\\s*\"([^\"]+)\".*", "$1");
    }

    private void awaitVerdict(String token, long submissionId, String expected) throws Exception {
        for (int i = 0; i < 40; i++) {
            MvcResult r = mockMvc.perform(get("/api/v1/submissions/" + submissionId)
                            .header("Authorization", "Bearer " + token))
                    .andExpect(status().isOk())
                    .andReturn();
            String body = r.getResponse().getContentAsString();
            if (body.contains("\"status\":\"COMPLETED\"") && body.contains("\"verdictSummary\":\"" + expected + "\"")) {
                return;
            }
            Thread.sleep(150);
        }
        throw new AssertionError("submission " + submissionId + " did not reach COMPLETED/" + expected);
    }

    private static long extractLong(String json, String field) {
        java.util.regex.Matcher m = java.util.regex.Pattern
                .compile("\"" + field + "\"\\s*:\\s*(\\d+)")
                .matcher(json);
        if (!m.find()) {
            throw new IllegalStateException("field not found: " + field + " in " + json);
        }
        return Long.parseLong(m.group(1));
    }

    private static long extractLessonIdBySlug(String json, String slug) {
        java.util.regex.Matcher m = java.util.regex.Pattern
                .compile("\"id\"\\s*:\\s*(\\d+)[^\\{]*\"slug\"\\s*:\\s*\"" + java.util.regex.Pattern.quote(slug) + "\"")
                .matcher(json);
        if (m.find()) {
            return Long.parseLong(m.group(1));
        }
        java.util.regex.Matcher alt = java.util.regex.Pattern
                .compile("\"slug\"\\s*:\\s*\"" + java.util.regex.Pattern.quote(slug) + "\"[^\\}]*\"id\"\\s*:\\s*(\\d+)")
                .matcher(json);
        if (alt.find()) {
            return Long.parseLong(alt.group(1));
        }
        throw new IllegalStateException("lesson slug not found: " + slug + " in " + json);
    }

    /** 优先取 draft-max-of-two；否则取第一条草稿 id */
    private static long extractDraftProblemId(String json) {
        java.util.regex.Matcher slug = java.util.regex.Pattern
                .compile("\"id\"\\s*:\\s*(\\d+)[^}]*\"slug\"\\s*:\\s*\"draft-max-of-two\"")
                .matcher(json);
        if (slug.find()) {
            return Long.parseLong(slug.group(1));
        }
        // H2/Jackson 字段顺序可能不同
        java.util.regex.Matcher alt = java.util.regex.Pattern
                .compile("\"slug\"\\s*:\\s*\"draft-max-of-two\"[^}]*\"id\"\\s*:\\s*(\\d+)")
                .matcher(json);
        if (alt.find()) {
            return Long.parseLong(alt.group(1));
        }
        return extractLong(json, "id");
    }
}
