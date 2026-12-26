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

    @Test
    void batchSyncHandlesInvalidRecordsAndRepeatedPushIdempotently() throws Exception {
        User user = userService.register("batch@example.com", "batch@example.com", "secret123");
        provisioning.provision(user);

        String validId = UUID.randomUUID().toString();
        String invalidId = UUID.randomUUID().toString();
        var validPayload = objectMapper.readTree("""
            {"title":"Salary","amount":12000.00,"category":"salary",
             "transactionDate":"2026-12-10T10:00:00Z","incomeType":"salary",
             "status":"received","description":"monthly salary"}
            """);
        var invalidPayload = objectMapper.readTree("""
            {"title":"","amount":-50.00,"category":"salary"}
            """);

        var res1 = syncService.push(user.getId(), List.of(
            new SyncDtos.SyncOperation(validId, "INCOME", "CREATE", validPayload, null),
            new SyncDtos.SyncOperation(invalidId, "INCOME", "CREATE", invalidPayload, null)
        ));
        assertThat(res1.applied()).isEqualTo(1);
        assertThat(res1.errors()).isEqualTo(1);

        // Repeat valid operation: must be reported as DUPLICATE, not APPLIED
        var res2 = syncService.push(user.getId(), List.of(
            new SyncDtos.SyncOperation(validId, "INCOME", "CREATE", validPayload, null)
        ));
        assertThat(res2.applied()).isZero();
        assertThat(res2.duplicates()).isEqualTo(1);
        assertThat(syncService.pull(user.getId(), null).incomes()).hasSize(1);
    }

    @Test
    void crossUserUpdateIsBlocked() throws Exception {
        User owner = userService.register("owner@example.com", "owner@example.com", "secret123");
        provisioning.provision(owner);
        User attacker = userService.register("attacker@example.com", "attacker@example.com", "secret123");
        provisioning.provision(attacker);

        String id = UUID.randomUUID().toString();
        var createPayload = objectMapper.readTree("""
            {"title":"Bonus","amount":1000.00,"category":"other",
             "transactionDate":"2026-12-10T10:00:00Z","incomeType":"other",
             "status":"received"}
            """);
        var created = syncService.push(owner.getId(), List.of(
            new SyncDtos.SyncOperation(id, "INCOME", "CREATE", createPayload, null)
        ));
        Long serverId = created.results().get(0).serverId();
        assertThat(serverId).isNotNull();

        var tamperPayload = objectMapper.readTree(
            "{\"id\":" + serverId + ",\"title\":\"Hacked\",\"amount\":1.00}"
        );
        var tamperRes = syncService.push(attacker.getId(), List.of(
            new SyncDtos.SyncOperation(UUID.randomUUID().toString(), "INCOME", "UPDATE", tamperPayload, null)
        ));
        assertThat(tamperRes.applied()).isZero();
        assertThat(tamperRes.conflicts() + tamperRes.errors()).isEqualTo(1);
    }
}
