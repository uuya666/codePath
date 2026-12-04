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
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** 集训营实战物料：在线预览 / 勾选打包 ZIP / 领取联动。 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CampAssetBundleTest {

    private static final String ERP = "/api/v1/camps/erp-inventory-camp/assets";

    @Autowired
    MockMvc mockMvc;

    private final ObjectMapper om = new ObjectMapper();

    @Test
    void officialCampHasFiveAssetsAnonymously() throws Exception {
        mockMvc.perform(get(ERP))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data", hasSize(5)));
    }

    @Test
    void previewReturnsMarkdownWithoutClaim() throws Exception {
        Map<String, Long> ids = assetIdsByKind(null);
        mockMvc.perform(get(ERP + "/" + ids.get("API_DOC") + "/content"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data.contentMd").isNotEmpty())
                .andExpect(jsonPath("$.data.claimed").value(false));
    }

    @Test
    void bundleRequiresLogin() throws Exception {
        mockMvc.perform(get(ERP + "/bundle"))
                .andExpect(status().isForbidden());
    }

    @Test
    void bundleOnlySelectedKindsAndMarksClaimed() throws Exception {
        String token = login("demo", "demo123");
        Map<String, Long> ids = assetIdsByKind(token);
        String selected = ids.get("FRONTEND") + "," + ids.get("DATABASE");
        MvcResult res = mockMvc.perform(get(ERP + "/bundle").param("ids", selected)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Disposition",
                        containsString("erp-inventory-camp-scaffold.zip")))
                .andReturn();
        byte[] bytes = res.getResponse().getContentAsByteArray();
        assertEquals('P', bytes[0]);
        assertEquals('K', bytes[1]);
        Map<String, String> entries = unzip(bytes);
        assertTrue(entries.containsKey("README.md"));
        assertTrue(entries.containsKey("apps/web/src/App.vue"));
        assertTrue(entries.containsKey("db/migration/V1__init.sql"));
        assertTrue(entries.containsKey("docs/materials/frontend.md"));
        assertFalse(entries.containsKey("apps/api/pom.xml"), "未勾选后端不应生成后端工程");
        assertTrue(entries.get("db/migration/V1__init.sql").contains("CREATE TABLE product"));

        mockMvc.perform(get(ERP).header("Authorization", "Bearer " + token))
                .andExpect(jsonPath("$.data[?(@.kind=='FRONTEND')].claimed").value(hasItem(true)))
                .andExpect(jsonPath("$.data[?(@.kind=='BACKEND')].claimed").value(hasItem(false)));
    }

    @Test
    void fullBundleContainsRunnableBackendAndDocs() throws Exception {
        String token = login("demo", "demo123");
        MvcResult res = mockMvc.perform(get(ERP + "/bundle")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        Map<String, String> entries = unzip(res.getResponse().getContentAsByteArray());
        assertTrue(entries.containsKey("apps/api/pom.xml"));
        assertTrue(entries.containsKey("apps/api/src/main/resources/application.yml"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/ProductService.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/CustomerService.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/InventoryTxn.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/common/DemoAuthFilter.java"));
        assertTrue(entries.containsKey("docs/api.md"));
        assertTrue(entries.containsKey("docker-compose.yml"));
        String productSvc = entries.get("apps/api/src/main/java/com/demo/app/domain/ProductService.java");
        assertTrue(productSvc.contains("库存不足"));
        assertTrue(productSvc.contains("InventoryTxn"));
        assertTrue(entries.get("docs/api.md").contains("demo-token"));
        assertTrue(entries.get("db/migration/V1__init.sql").contains("customer"));
        assertTrue(entries.get("db/migration/V1__init.sql").contains("inventory_txn"));
        assertTrue(entries.get("apps/web/src/App.vue").contains("/products"));
        assertTrue(entries.get("apps/web/src/App.vue").contains("客户"));
        assertTrue(entries.get("apps/web/src/api.ts").contains("demo-token"));
    }

    @Test
    void crmBundleHasFollowUpAndFunnel() throws Exception {
        String token = login("demo", "demo123");
        MvcResult res = mockMvc.perform(get("/api/v1/camps/crm-lead-camp/assets/bundle")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        Map<String, String> entries = unzip(res.getResponse().getContentAsByteArray());
        String svc = entries.get("apps/api/src/main/java/com/demo/app/domain/LeadService.java");
        assertTrue(svc != null && svc.contains("followUp"));
        assertTrue(svc.contains("funnel"));
        assertTrue(svc.contains("LOST"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/FollowUp.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/common/DemoAuthFilter.java"));
        assertTrue(entries.get("db/migration/V1__init.sql").contains("follow_up"));
        assertTrue(entries.get("apps/web/src/App.vue").contains("漏斗"));
        assertTrue(entries.get("docs/api.md").contains("demo-token"));
    }

    @Test
    void foodDeliveryBundleIsFullSystem() throws Exception {
        String token = login("demo", "demo123");
        MvcResult res = mockMvc.perform(get("/api/v1/camps/food-delivery-camp/assets/bundle")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        Map<String, String> entries = unzip(res.getResponse().getContentAsByteArray());
        String svc = entries.get("apps/api/src/main/java/com/demo/app/domain/OrderService.java");
        assertTrue(svc != null && svc.contains("Idempotency"));
        assertTrue(svc.contains("OrderItem"));
        assertTrue(svc.contains("RiderService"));
        assertTrue(svc.contains("按店铺"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/Shop.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/Dish.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/Rider.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/OrderItem.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/PaymentIdem.java"));
        String sql = entries.get("db/migration/V1__init.sql");
        assertTrue(sql.contains("shop"));
        assertTrue(sql.contains("dish"));
        assertTrue(sql.contains("rider"));
        assertTrue(sql.contains("order_item"));
        assertTrue(sql.contains("payment_idem"));
        assertTrue(entries.get("apps/web/src/App.vue").contains("进店"));
        assertTrue(entries.get("apps/web/src/App.vue").contains("骑手"));
        assertTrue(entries.get("docs/api.md").contains("demo-token"));
    }

    @Test
    void aiServiceBundleHasConversationAndGuard() throws Exception {
        String token = login("demo", "demo123");
        MvcResult res = mockMvc.perform(get("/api/v1/camps/ai-customer-service-camp/assets/bundle")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        Map<String, String> entries = unzip(res.getResponse().getContentAsByteArray());
        String svc = entries.get("apps/api/src/main/java/com/demo/app/domain/FaqEntryService.java");
        assertTrue(svc != null && svc.contains("SafetyGuard"));
        assertTrue(svc.contains("Conversation"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/Conversation.java"));
        assertTrue(entries.get("apps/api/src/main/java/com/demo/app/domain/FaqEntryController.java")
                .contains("SseEmitter"));
        assertTrue(entries.get("db/migration/V1__init.sql").contains("conversation"));
        assertTrue(entries.get("apps/web/src/App.vue").contains("SSE"));
    }

    @Test
    void wmsBundleHasCompleteFulfillment() throws Exception {
        String token = login("demo", "demo123");
        MvcResult res = mockMvc.perform(get("/api/v1/camps/wms-fulfillment-camp/assets/bundle")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        Map<String, String> entries = unzip(res.getResponse().getContentAsByteArray());
        String svc = entries.get("apps/api/src/main/java/com/demo/app/domain/StockItemService.java");
        assertTrue(svc != null && svc.contains("移库"));
        assertTrue(svc.contains("NotifyService"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/LocationBinService.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/domain/StockMove.java"));
        assertTrue(entries.containsKey("apps/api/src/main/java/com/demo/app/common/DemoAuthFilter.java"));
        assertTrue(entries.get("db/migration/V1__init.sql").contains("stock_item"));
        assertTrue(entries.get("db/migration/V1__init.sql").contains("location_bin"));
        assertTrue(entries.get("docs/api.md").contains("demo-token"));
        assertTrue(entries.get("apps/web/src/App.vue").contains("通知"));
    }

    private Map<String, Long> assetIdsByKind(String token) throws Exception {
        MvcResult res = mockMvc.perform(token == null ? get(ERP)
                        : get(ERP).header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        JsonNode data = om.readTree(res.getResponse().getContentAsString()).get("data");
        Map<String, Long> out = new HashMap<>();
        data.forEach(n -> out.put(n.get("kind").asText(), n.get("id").asLong()));
        return out;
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