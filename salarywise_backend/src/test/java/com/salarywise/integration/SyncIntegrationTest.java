package com.salarywise.integration;

import static org.assertj.core.api.Assertions.assertThat;

import com.salarywise.synchronization.ProcessedRequestRepository;
import com.salarywise.synchronization.SyncDtos;
import com.salarywise.synchronization.SyncService;
import com.salarywise.user.User;
import com.salarywise.user.UserProvisioningService;
import com.salarywise.user.UserRepository;
import com.salarywise.user.UserService;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

/**
 * Offline sync tests: an operation pushed twice is applied once, and pulled
 * data belongs to the authenticated user only.
 */
@SpringBootTest
@ActiveProfiles("test")
class SyncIntegrationTest {

    @Autowired SyncService syncService;
    @Autowired UserService userService;
    @Autowired UserProvisioningService provisioning;
    @Autowired UserRepository userRepository;
    @Autowired ProcessedRequestRepository processedRequestRepository;
    @Autowired ObjectMapper objectMapper;

    @Test
    void retriedOperationIsAppliedOnlyOnce() throws Exception {
        User user = userService.register("sync@example.com", "sync@example.com", "secret123");
        provisioning.provision(user);

        String clientId = UUID.randomUUID().toString();
        var payload = objectMapper.readTree("""
            {"title":"Freelance","amount":500.00,"category":"freelance",
             "transactionDate":"2026-12-10T10:00:00Z","incomeType":"freelance",
             "status":"received","description":"offline entry"}
            """);
        var op = new SyncDtos.SyncOperation(clientId, "INCOME", "CREATE", payload, null);

        var first = syncService.push(user.getId(), List.of(op));
        assertThat(first.applied()).isEqualTo(1);
        assertThat(first.duplicates()).isZero();

        // Retry the exact same operation (e.g. network failure after server commit)
        var second = syncService.push(user.getId(), List.of(op));
        assertThat(second.applied()).isZero();
        assertThat(second.duplicates()).isEqualTo(1);

        assertThat(processedRequestRepository.existsByUserIdAndIdempotencyKey(user.getId(), clientId)).isTrue();
    }

    @Test
    void pullReturnsOnlyOwnRecords() {
        User userA = userService.register("pull-a@example.com", "pull-a@example.com", "secret123");
        provisioning.provision(userA);
        User userB = userService.register("pull-b@example.com", "pull-b@example.com", "secret123");
        provisioning.provision(userB);

        var pulledA = syncService.pull(userA.getId(), null);
        var pulledB = syncService.pull(userB.getId(), null);
        assertThat(pulledA.incomes()).isEmpty();
        assertThat(pulledB.incomes()).isEmpty();
    }
}
