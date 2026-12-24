package com.salarywise.synchronization;

import com.fasterxml.jackson.databind.JsonNode;

/**
 * Offline synchronization contract.
 *
 * <p>The Flutter client generates a UUID per record/operation, queues changes
 * locally, and pushes them when connectivity returns. The server applies each
 * operation at most once (clientId is the idempotency key) and reports a
 * per-operation status so the client can resolve conflicts.
 */
public final class SyncDtos {
    private SyncDtos() {}

    public record SyncPushRequest(java.util.List<SyncOperation> operations) {}

    public record SyncOperation(
            String clientId,
            String entityType,
            String action,
            JsonNode payload,
            String clientUpdatedAt) {}

    public record SyncOperationResult(
            String clientId,
            String entityType,
            String status,
            String message,
            Long serverId) {}

    public record SyncPushResponse(int applied, int duplicates, int conflicts, int errors,
            java.util.List<SyncOperationResult> results) {}

    public record SyncPullResponse(
            String serverTimestamp,
            java.util.List<JsonNode> incomes,
            java.util.List<JsonNode> expenses,
            java.util.List<JsonNode> savings,
            java.util.List<JsonNode> goals,
            java.util.List<JsonNode> budgets) {}

    public static final String STATUS_APPLIED = "APPLIED";
    public static final String STATUS_DUPLICATE = "DUPLICATE";
    public static final String STATUS_CONFLICT = "CONFLICT";
    public static final String STATUS_ERROR = "ERROR";
}
