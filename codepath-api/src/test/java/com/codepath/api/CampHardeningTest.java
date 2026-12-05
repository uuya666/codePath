package com.codepath.api;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 集训营工程加固回归：进度口径、越权访问、事务一致性、读接口无写副作用、列表过滤分页。
 *
 * <p>覆盖此前完全没有测试的部分：进度计算、他人私有营隔离、删除级联、读接口副作用。
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CampHardeningTest {

    private static final String CAMPS = "/api/v1/camps";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    JdbcTemplate jdbcTemplate;

    private final ObjectMapper om = new ObjectMapper();

    // ============================================================
    // 读接口无写副作用
    // ============================================================

    /**
     * 物料列表 / 预览是 GET，此前每次请求都会用生成器重写 5 条正文（写副作用 + 静默覆盖人工修改）。
     * 现在必须纯读：连续请求不得改变任何物料行。
     */
    @Test
    void assetReadEndpointsDoNotMutateRows() throws Exception {
        String slug = "erp-inventory-camp";
        String before = snapshotAssets(slug);

        // 匿名列表 + 预览 + 登录后列表，全部不应写库
        mockMvc.perform(get(CAMPS + "/" + slug + "/assets")).andExpect(status().isOk());
        Long firstAssetId = firstAssetId(slug);
        mockMvc.perform(get(CAMPS + "/" + slug + "/assets/" + firstAssetId + "/content"))
                .andExpect(status().isOk());
        String token = login("demo", "demo123");
        mockMvc.perform(get(CAMPS + "/" + slug + "/assets")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());

        assertEquals(before, snapshotAssets(slug),
                "GET 物料接口不得修改任何物料行（标题/正文/版本/人工锁）");
    }

    /** 人工加锁的物料在刷新时必须被跳过，避免人工内容被生成器静默还原。 */
    @Test
    void manualLockedAssetSurvivesRefresh() throws Exception {
        String token = login("demo", "demo123");
        String slug = createOwnedCamp(token, "人工锁回归营");

        Long assetId = firstAssetId(slug);
        String marker = "# 人工改写正文\n\n这段内容不应被刷新覆盖。\n";
        jdbcTemplate.update(
                "UPDATE project_camp_asset SET content_md = ?, manual_locked = TRUE WHERE id = ?",
                marker, assetId);

        mockMvc.perform(post(CAMPS + "/" + slug + "/assets/refresh")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());

        String after = jdbcTemplate.queryForObject(
                "SELECT content_md FROM project_camp_asset WHERE id = ?", String.class, assetId);
        assertEquals(marker, after, "人工加锁的正文不得被刷新覆盖");
    }

    /** 刷新接口仅营所有者可调用。 */
    @Test
    void refreshRejectsNonOwner() throws Exception {
        String ownerToken = login("demo", "demo123");
        String slug = createOwnedCamp(ownerToken, "刷新越权营");

        String otherToken = login("admin", "admin123");
        // 业务异常统一 HTTP 200 + 业务码（见 GlobalExceptionHandler）
        mockMvc.perform(post(CAMPS + "/" + slug + "/assets/refresh")
                        .header("Authorization", "Bearer " + otherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(40400));
    }

    // ============================================================
    // 进度与权限
    // ============================================================

    /** GUIDE / LESSON 可手动完成与撤销；编程题禁止手动标记。 */
    @Test
    void guideTaskCompleteAndUncomplete() throws Exception {
        String token = login("demo", "demo123");
        String slug = "crm-lead-camp";
        Long guideTaskId = firstTaskIdOfType(slug, "GUIDE");

        mockMvc.perform(post(CAMPS + "/" + slug + "/tasks/" + guideTaskId + "/complete")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.taskDone").value(1));

        Integer doneRows = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM user_camp_task_done WHERE task_id = ?", Integer.class, guideTaskId);
        assertNotNull(doneRows);
        assertTrue(doneRows > 0, "完成标记应落库");

        mockMvc.perform(post(CAMPS + "/" + slug + "/tasks/" + guideTaskId + "/uncomplete")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.taskDone").value(0));
    }

    /** 编程题进度只能由 AC 决定，手动完成/撤销都应被拒绝。 */
    @Test
    void problemTaskCannotBeCompletedManually() throws Exception {
        String token = login("demo", "demo123");
        String slug = "crm-lead-camp";
        Long problemTaskId = firstTaskIdOfType(slug, "PROBLEM");

        mockMvc.perform(post(CAMPS + "/" + slug + "/tasks/" + problemTaskId + "/complete")
                        .header("Authorization", "Bearer " + token))
                .andExpect(jsonPath("$.code").value(40000));
        mockMvc.perform(post(CAMPS + "/" + slug + "/tasks/" + problemTaskId + "/uncomplete")
                        .header("Authorization", "Bearer " + token))
                .andExpect(jsonPath("$.code").value(40000));
    }

    /** 任务不属于该营时应返回 404，防止跨营操作他人任务。 */
    @Test
    void completingForeignTaskIsNotFound() throws Exception {
        String token = login("demo", "demo123");
        Long otherCampTaskId = firstTaskIdOfType("erp-inventory-camp", "GUIDE");
        mockMvc.perform(post(CAMPS + "/crm-lead-camp/tasks/" + otherCampTaskId + "/complete")
                        .header("Authorization", "Bearer " + token))
                .andExpect(jsonPath("$.code").value(40400));
    }

    /** 他人私有营一律按「不存在」处理，不泄露 slug 是否有效。 */
    @Test
    void privateCampInvisibleToOthers() throws Exception {
        String ownerToken = login("demo", "demo123");
        String slug = createOwnedCamp(ownerToken, "私有可见性营");

        mockMvc.perform(get(CAMPS + "/" + slug).header("Authorization", "Bearer " + ownerToken))
                .andExpect(status().isOk());

        String otherToken = login("admin", "admin123");
        mockMvc.perform(get(CAMPS + "/" + slug).header("Authorization", "Bearer " + otherToken))
                .andExpect(jsonPath("$.code").value(40400));
        // 匿名同样不可见
        mockMvc.perform(get(CAMPS + "/" + slug))
                .andExpect(jsonPath("$.code").value(40400));
    }

    /** 官方营不允许修改或删除。 */
    @Test
    void officialCampCannotBeModifiedOrDeleted() throws Exception {
        String token = login("demo", "demo123");
        mockMvc.perform(put(CAMPS + "/erp-inventory-camp")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"篡改官方营\"}"))
                .andExpect(jsonPath("$.code").value(40300));
        mockMvc.perform(delete(CAMPS + "/erp-inventory-camp")
                        .header("Authorization", "Bearer " + token))
                .andExpect(jsonPath("$.code").value(40300));
    }

    // ============================================================
    // 事务与级联
    // ============================================================

    /** 删除自有营后不得残留阶段 / 任务 / 进度 / 完成记录。 */
    @Test
    void deleteOwnedCampLeavesNoOrphans() throws Exception {
        String token = login("demo", "demo123");
        String slug = createOwnedCamp(token, "删除级联营");
        Long campId = campIdOf(slug);
        Long guideTaskId = firstTaskIdOfType(slug, "GUIDE");
        mockMvc.perform(post(CAMPS + "/" + slug + "/tasks/" + guideTaskId + "/complete")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());

        mockMvc.perform(delete(CAMPS + "/" + slug).header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());

        assertEquals(0, count("SELECT COUNT(*) FROM project_camp_stage WHERE camp_id = ?", campId),
                "阶段应被清理");
        assertEquals(0, count("SELECT COUNT(*) FROM user_camp_progress WHERE camp_id = ?", campId),
                "进度应被清理");
        assertEquals(0, count("SELECT COUNT(*) FROM user_camp_task_done WHERE task_id = ?", guideTaskId),
                "任务完成记录应被清理");
        assertEquals(0, count("SELECT COUNT(*) FROM project_camp_asset WHERE camp_id = ?", campId),
                "物料应被清理");
        assertEquals(0, count("SELECT COUNT(*) FROM project_camp WHERE id = ?", campId),
                "营本身应被删除");
    }

    // ============================================================
    // 列表过滤与分页
    // ============================================================

    /** 不传分页参数时保持数组响应（兼容旧客户端）。 */
    @Test
    void listWithoutPagingReturnsArray() throws Exception {
        mockMvc.perform(get(CAMPS))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data[0].slug").isNotEmpty());
    }

    /** 传分页参数时返回分页对象。 */
    @Test
    void listWithPagingReturnsPage() throws Exception {
        mockMvc.perform(get(CAMPS).param("page", "1").param("size", "2"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.items").isArray())
                .andExpect(jsonPath("$.data.total").isNumber())
                .andExpect(jsonPath("$.data.page").value(1))
                .andExpect(jsonPath("$.data.size").value(2));
    }

    /** 分类过滤只返回该分类的营。 */
    @Test
    void listFiltersByCategory() throws Exception {
        MvcResult res = mockMvc.perform(get(CAMPS).param("category", "erp"))
                .andExpect(status().isOk())
                .andReturn();
        JsonNode data = om.readTree(res.getResponse().getContentAsString()).get("data");
        assertTrue(data.isArray() && data.size() > 0, "应至少有一个 ERP 营");
        data.forEach(n -> assertEquals("erp", n.get("category").asText()));
    }

    /** 匿名列表只返回官方营。 */
    @Test
    void anonymousListOnlyShowsOfficialCamps() throws Exception {
        MvcResult res = mockMvc.perform(get(CAMPS)).andExpect(status().isOk()).andReturn();
        JsonNode data = om.readTree(res.getResponse().getContentAsString()).get("data");
        data.forEach(n -> assertTrue(n.get("ownerUserId").isNull(), "匿名不应看到私有营"));
    }

    // ============================================================
    // 参数校验
    // ============================================================

    /** assetIds 非法（空数组 / 非数字）应返回 400，而非此前的 500。 */
    @Test
    void claimWithInvalidIdsReturnsBadRequest() throws Exception {
        String token = login("demo", "demo123");
        mockMvc.perform(post(CAMPS + "/erp-inventory-camp/assets/claim")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"assetIds\":[]}"))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post(CAMPS + "/erp-inventory-camp/assets/claim")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"assetIds\":[\"abc\"]}"))
                .andExpect(status().isBadRequest());
    }

    /** 领取不存在的物料返回 404。 */
    @Test
    void claimUnknownAssetIsNotFound() throws Exception {
        String token = login("demo", "demo123");
        mockMvc.perform(post(CAMPS + "/erp-inventory-camp/assets/claim")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"assetIds\":[99999999]}"))
                .andExpect(jsonPath("$.code").value(40400));
    }

    /** 写操作未登录应被拒绝。 */
    @Test
    void writeOperationsRequireLogin() throws Exception {
        mockMvc.perform(post(CAMPS + "/erp-inventory-camp/start")).andExpect(status().isForbidden());
        mockMvc.perform(delete(CAMPS + "/erp-inventory-camp")).andExpect(status().isForbidden());
    }

    // ============================================================
    // 辅助
    // ============================================================

    /**
     * 直接插入一个带阶段与任务的自有营（避免依赖 AI 生成，聚焦加固逻辑）。
     *
     * @return 营 slug
     */
    private String createOwnedCamp(String token, String title) throws Exception {
        String slug = "test-" + Math.abs(title.hashCode()) + "-" + System.nanoTime() % 100000;
        Long userId = userIdOf(token);

        jdbcTemplate.update(
                """
                INSERT INTO project_camp(slug, title, summary, difficulty, category, estimated_hours,
                  sort_order, status, owner_user_id, source, template_result)
                VALUES (?,?,?,?,?,?,?,?,?,?,?)
                """,
                slug, title, "加固测试营", "EASY", "crm", 6, 0, "PUBLISHED", userId, "AI", false);
        Long campId = campIdOf(slug);

        jdbcTemplate.update(
                "INSERT INTO project_camp_stage(camp_id, title, summary, sort_order) VALUES (?,?,?,?)",
                campId, "阶段一", "加固测试阶段", 1);
        Long stageId = jdbcTemplate.queryForObject(
                "SELECT id FROM project_camp_stage WHERE camp_id = ?", Long.class, campId);

        // 一个 GUIDE（可手动完成）与一个 PROBLEM（禁止手动完成）
        jdbcTemplate.update(
                """
                INSERT INTO project_camp_task(stage_id, title, task_type, guide_md, required_flag, sort_order)
                VALUES (?,?,?,?,?,?)
                """,
                stageId, "说明任务", "GUIDE", "阅读本阶段说明。", true, 1);
        jdbcTemplate.update(
                """
                INSERT INTO project_camp_task(stage_id, title, task_type, problem_slug, guide_md,
                  required_flag, sort_order)
                VALUES (?,?,?,?,?,?,?)
                """,
                stageId, "编程任务", "PROBLEM", "sum-two-numbers", "完成一次 AC。", true, 2);

        jdbcTemplate.update(
                "INSERT INTO user_camp_progress(user_id, camp_id) VALUES (?,?)", userId, campId);

        // 触发物料补齐（自有营可刷新）
        mockMvc.perform(post(CAMPS + "/" + slug + "/assets/refresh")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());
        return slug;
    }

    private Long userIdOf(String token) throws Exception {
        MvcResult res = mockMvc.perform(get("/api/v1/auth/me")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        return om.readTree(res.getResponse().getContentAsString())
                .path("data").path("userId").asLong();
    }

    private Long campIdOf(String slug) {
        return jdbcTemplate.queryForObject(
                "SELECT id FROM project_camp WHERE slug = ?", Long.class, slug);
    }

    private Long firstAssetId(String slug) {
        return jdbcTemplate.queryForObject(
                "SELECT id FROM project_camp_asset WHERE camp_id = "
                        + "(SELECT id FROM project_camp WHERE slug = ?) ORDER BY sort_order, id LIMIT 1",
                Long.class, slug);
    }

    private Long firstTaskIdOfType(String slug, String type) {
        return jdbcTemplate.queryForObject(
                """
                SELECT t.id FROM project_camp_task t
                JOIN project_camp_stage s ON s.id = t.stage_id
                JOIN project_camp c ON c.id = s.camp_id
                WHERE c.slug = ? AND t.task_type = ?
                ORDER BY s.sort_order, t.sort_order, t.id
                LIMIT 1
                """,
                Long.class, slug, type);
    }

    private int count(String sql, Object... args) {
        Integer n = jdbcTemplate.queryForObject(sql, Integer.class, args);
        return n == null ? 0 : n;
    }

    /** 物料行的完整快照：用于断言读接口没有写副作用。 */
    private String snapshotAssets(String slug) {
        StringBuilder sb = new StringBuilder();
        jdbcTemplate.query(
                """
                SELECT a.id, a.code, a.title, a.summary, a.filename, a.content_md,
                       a.generator_version, a.manual_locked
                FROM project_camp_asset a
                JOIN project_camp c ON c.id = a.camp_id
                WHERE c.slug = ?
                ORDER BY a.sort_order, a.id
                """,
                rs -> {
                    sb.append(rs.getLong("id")).append('|')
                            .append(rs.getString("code")).append('|')
                            .append(rs.getString("title")).append('|')
                            .append(rs.getString("summary")).append('|')
                            .append(rs.getString("filename")).append('|')
                            .append(rs.getString("content_md")).append('|')
                            .append(rs.getInt("generator_version")).append('|')
                            .append(rs.getBoolean("manual_locked")).append('\n');
                },
                slug);
        return sb.toString();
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
}
