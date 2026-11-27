package com.codepath.api;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@TestPropertySource(properties = {
        "codepath.anonymous.rate-limit-enabled=true",
        "codepath.anonymous.rate-limit-per-minute=2"
})
class AnonymousRateLimitTest {

    @Autowired
    MockMvc mockMvc;

    @Test
    void anonymousExceedsLimitGets429() throws Exception {
        mockMvc.perform(get("/api/v1/categories").with(req -> {
            req.setRemoteAddr("203.0.113.9");
            return req;
        })).andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/learning-paths").with(req -> {
            req.setRemoteAddr("203.0.113.9");
            return req;
        })).andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/categories").with(req -> {
            req.setRemoteAddr("203.0.113.9");
            return req;
        }))
                .andExpect(status().isTooManyRequests())
                .andExpect(jsonPath("$.code").value(42900))
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.header()
                        .string("X-RateLimit-Limit", "2"))
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.header()
                        .string("Retry-After", "60"));
    }
}
