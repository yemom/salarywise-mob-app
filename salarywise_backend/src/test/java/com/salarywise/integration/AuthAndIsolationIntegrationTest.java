package com.salarywise.integration;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

/**
 * End-to-end authentication and user-isolation tests. Verifies that:
 * - protected endpoints reject unauthenticated requests,
 * - registration + login return usable JWTs,
 * - a user can never read another user's financial data.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AuthAndIsolationIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    private String registerAndGetToken(String email) throws Exception {
        String body = """
            {"fullName":"Test User","email":"%s","password":"secret123"}
            """.formatted(email);
        MvcResult result = mockMvc.perform(post("/auth/register")
                .contentType(MediaType.APPLICATION_JSON).content(body))
            .andExpect(status().isOk())
            .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString())
            .path("data").path("token").asText();
    }

    @Test
    void protectedEndpointRequiresAuthentication() throws Exception {
        mockMvc.perform(get("/income"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void registerLoginAndAccessProtectedEndpoint() throws Exception {
        String token = registerAndGetToken("alice@example.com");
        mockMvc.perform(get("/users/me").header("Authorization", "Bearer " + token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data.email").value("alice@example.com"));

        // Login with the same credentials
        String loginBody = """
            {"email":"alice@example.com","password":"secret123"}
            """;
        mockMvc.perform(post("/auth/login")
                .contentType(MediaType.APPLICATION_JSON).content(loginBody))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data.token").isNotEmpty());
    }

    @Test
    void duplicateRegistrationRejected() throws Exception {
        registerAndGetToken("bob@example.com");
        String body = """
            {"fullName":"Bob Again","email":"bob@example.com","password":"secret123"}
            """;
        mockMvc.perform(post("/auth/register")
                .contentType(MediaType.APPLICATION_JSON).content(body))
            .andExpect(status().isConflict());
    }

    @Test
    void usersCannotAccessEachOthersData() throws Exception {
        String tokenA = registerAndGetToken("user-a@example.com");
        String tokenB = registerAndGetToken("user-b@example.com");

        // User A creates an income record
        String incomeBody = """
            {"title":"Salary","amount":25000.00,"category":"salary",
             "transactionDate":"2026-12-01T08:00:00Z","incomeType":"salary",
             "status":"received","description":"December salary"}
            """;
        MvcResult created = mockMvc.perform(post("/income")
                .header("Authorization", "Bearer " + tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(incomeBody))
            .andExpect(status().isOk())
            .andReturn();
        long incomeId = objectMapper.readTree(created.getResponse().getContentAsString())
            .path("data").path("id").asLong();

        // User B cannot read it
        mockMvc.perform(get("/income/" + incomeId)
                .header("Authorization", "Bearer " + tokenB))
            .andExpect(status().isBadRequest());

        // User B sees an empty list, not user A's records
        mockMvc.perform(get("/income")
                .header("Authorization", "Bearer " + tokenB))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data.length()").value(0));

        // User A sees exactly one
        mockMvc.perform(get("/income")
                .header("Authorization", "Bearer " + tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data.length()").value(1));
    }

    @Test
    void duplicateSalaryForSamePeriodRejected() throws Exception {
        String token = registerAndGetToken("salary-dup@example.com");
        String incomeBody = """
            {"title":"Salary","amount":25000.00,"category":"salary",
             "transactionDate":"2026-12-01T08:00:00Z","incomeType":"salary",
             "status":"received","description":"December salary"}
            """;
        mockMvc.perform(post("/income")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON).content(incomeBody))
            .andExpect(status().isOk());

        mockMvc.perform(post("/income")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON).content(incomeBody))
            .andExpect(status().isConflict());
    }

    @Test
    void invalidTokenRejected() throws Exception {
        mockMvc.perform(get("/income").header("Authorization", "Bearer not-a-jwt"))
            .andExpect(status().isUnauthorized());
    }
}
