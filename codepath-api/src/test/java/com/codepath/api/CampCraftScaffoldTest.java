package com.codepath.api;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.io.ByteArrayInputStream;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** AI 生成项目：方案 scaffold → 定制实战物料（预览摘要 / 落营 / ZIP）。 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CampCraftScaffoldTest {

    @Autowired
    MockMvc mockMvc;

    private final ObjectMapper om = new ObjectMapper();

    private static final String CUSTOM_PLAN = """
            {
              "title": "博客系统实战营",
              "summary": "博客文章 CRUD 与发布状态机",
              "category": "backend",
              "difficulty": "MEDIUM",
              "estimatedHours": 12,
              "stages": [
                { "title": "核心切片", "summary": "", "tasks": [
                  { "title": "按方案搭目录", "taskType": "GUIDE", "guideMd": "先搭目录", "required": true }
                ] }
              ],
              "scaffold": {
                "domain": "custom",
                "entity": "BlogPost",
                "table": "blog_post",
                "base": "posts",
                "label": "博客文章",
                "fields": [
                  { "name": "title", "type": "string", "label": "标题", "required": true, "editable": true, "sample": "示例文章" },
                  { "name": "content", "type": "text", "label": "正文", "required": false, "editable": true, "sample": "示例正文" },
                  { "name": "status", "type": "string", "label": "状态", "required": false, "editable": false, "sample": "DRAFT" }
                ],
                "action": { "type": "advance", "field": "status", "flow": ["DRAFT", "PUBLISHED", "ARCHIVED"] },
                "seeds": [["示例文章", "示例正文", "DRAFT"]]
              }
            }
            """;

    @Test
    void customScaffoldFlowsIntoAssetsAndBundle() throws Exception {
        String token = login();
        JsonNode created = createWithPlan(token, CUSTOM_PLAN);
        String slug = created.path("camp").path("slug").asText();
        assertFalse(slug.isBlank());
        // 预览摘要：定制实体
        assertEquals(true, created.path("preview").path("scaffold").path("custom").asBoolean());
        assertEquals("BlogPost", created.path("preview").path("scaffold").path("entity").asText());
        assertEquals("状态推进", created.path("preview").path("scaffold").path("action").asText());

        // 物料内容按方案定制
        MvcResult assets = mockMvc.perform(get("/api/v1/camps/" + slug + "/assets")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(5))
                .andReturn();
        String body = assets.getResponse().getContentAsString();
        assertTrue(body.contains("BlogPost"), "物料标题/摘要应含定制实体");

        // ZIP：定制后端 / 前端 / SQL
        MvcResult bundle = mockMvc.perform(get("/api/v1/camps/" + slug + "/assets/bundle")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        Map<String, String> entries = unzip(bundle.getResponse().getContentAsByteArray());
        String svc = entries.get("apps/api/src/main/java/com/demo/app/domain/BlogPostService.java");
        assertTrue(svc != null && svc.contains("advance") && svc.contains("DRAFT"));
        assertTrue(entries.get("db/migration/V1__init.sql").contains("blog_post"));
        assertTrue(entries.get("apps/web/src/App.vue").contains("/posts"));
        assertTrue(entries.get("docs/api.md").contains("BlogPost") || entries.get("docs/api.md").contains("posts"));
        cleanup(token, slug);
    }

    @Test
    void invalidScaffoldFallsBackToCategoryTemplate() throws Exception {
        String token = login();
        String bad = CUSTOM_PLAN.replace("\"entity\": \"BlogPost\"", "\"entity\": \"blogPost\"");
        JsonNode created = createWithPlan(token, bad);
        String slug = created.path("camp").path("slug").asText();
        assertEquals("Resource", created.path("preview").path("scaffold").path("entity").asText());
        assertFalse(created.path("preview").path("scaffold").path("custom").asBoolean());
        cleanup(token, slug);
    }

    @Test
    void registeredDomainScaffoldReusesOfficialPack() throws Exception {
        String token = login();
        String plan = CUSTOM_PLAN.replace("\"category\": \"backend\"", "\"category\": \"general\"")
                .replaceAll("(?s)\"scaffold\": \\{.*\\}\\s*\\}", "\"scaffold\": { \"domain\": \"erp\" } }");
        JsonNode created = createWithPlan(token, plan);
        String slug = created.path("camp").path("slug").asText();
        assertEquals("Product", created.path("preview").path("scaffold").path("entity").asText());
        assertFalse(created.path("preview").path("scaffold").path("custom").asBoolean());
        MvcResult bundle = mockMvc.perform(get("/api/v1/camps/" + slug + "/assets/bundle")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        Map<String, String> entries = unzip(bundle.getResponse().getContentAsByteArray());
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/ProductService.java"));
        cleanup(token, slug);
    }

    private JsonNode createWithPlan(String token, String planJson) throws Exception {
        String req = om.writeValueAsString(Map.of(
                "action", "CREATE",
                "skipClarification", true,
                "goal", "博客系统：文章创作与发布管理",
                "coreFeatures", "文章 CRUD 与发布",
                "estimatedHours", 12,
                "difficulty", "MEDIUM",
                "confirmedPlanJson", planJson));
        MvcResult res = mockMvc.perform(post("/api/v1/camps/generate")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(req))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data.status").value("CREATED"))
                .andReturn();
        return om.readTree(res.getResponse().getContentAsString(StandardCharsets.UTF_8)).path("data");
    }

    private void cleanup(String token, String slug) throws Exception {
        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .delete("/api/v1/camps/" + slug)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());
    }

    private static Map<String, String> unzip(byte[] bytes) throws Exception {
        Map<String, String> out = new HashMap<>();
        try (ZipInputStream zis = new ZipInputStream(new ByteArrayInputStream(bytes), StandardCharsets.UTF_8)) {
            ZipEntry e;
            while ((e = zis.getNextEntry()) != null) {
                out.put(e.getName(), new String(zis.readAllBytes(), StandardCharsets.UTF_8));
            }
        }
        return out;
    }

    private String login() throws Exception {
        MvcResult login = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"username\":\"demo\",\"password\":\"demo123\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.token").isNotEmpty())
                .andReturn();
        return login.getResponse().getContentAsString()
                .replaceAll("(?s).*\"token\"\\s*:\\s*\"([^\"]+)\".*", "$1");
    }
}