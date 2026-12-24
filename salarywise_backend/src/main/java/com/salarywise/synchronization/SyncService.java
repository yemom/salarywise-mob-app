package com.salarywise.synchronization;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.salarywise.budget.BudgetRepository;
import com.salarywise.budget.BudgetService;
import com.salarywise.expense.ExpenseRepository;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeRepository;
import com.salarywise.income.IncomeService;
import com.salarywise.savings.SavingRepository;
import com.salarywise.savings.SavingsGoalRepository;
import com.salarywise.savings.SavingsService;
import com.salarywise.synchronization.SyncDtos.SyncOperation;
import com.salarywise.synchronization.SyncDtos.SyncOperationResult;
import com.salarywise.synchronization.SyncDtos.SyncPullResponse;
import com.salarywise.synchronization.SyncDtos.SyncPushResponse;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Offline-first synchronization. Each operation is applied in its own
 * transaction and recorded by clientId so retries are idempotent.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class SyncService {

    private final UserRepository userRepository;
    private final ProcessedRequestRepository processedRequestRepository;
    private final IncomeService incomeService;
    private final IncomeRepository incomeRepository;
    private final ExpenseService expenseService;
    private final ExpenseRepository expenseRepository;
    private final SavingsService savingsService;
    private final SavingRepository savingRepository;
    private final SavingsGoalRepository goalRepository;
    private final BudgetService budgetService;
    private final BudgetRepository budgetRepository;
    private final ObjectMapper objectMapper;
    private final PlatformTransactionManager transactionManager;

    // ------------------------------------------------------------------
    // Push: apply queued client operations
    // ------------------------------------------------------------------
    public SyncPushResponse push(Long userId, List<SyncOperation> operations) {
        TransactionTemplate template = new TransactionTemplate(transactionManager);
        template.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);

        int applied = 0, duplicates = 0, conflicts = 0, errors = 0;
        List<SyncOperationResult> results = new ArrayList<>();

        for (SyncOperation op : operations) {
            if (processedRequestRepository.existsByUserIdAndIdempotencyKey(userId, op.clientId())) {
                duplicates++;
                results.add(new SyncOperationResult(op.clientId(), op.entityType(),
                    SyncDtos.STATUS_DUPLICATE, "Operation already applied", null));
                continue;
            }
            try {
                Long serverId = template.execute(status -> applyOperation(userId, op));
                applied++;
                results.add(new SyncOperationResult(op.clientId(), op.entityType(),
                    SyncDtos.STATUS_APPLIED, "Applied", serverId));
            } catch (SyncConflictException e) {
                conflicts++;
                results.add(new SyncOperationResult(op.clientId(), op.entityType(),
                    SyncDtos.STATUS_CONFLICT, e.getMessage(), null));
            } catch (Exception e) {
                log.warn("Sync operation {} failed: {}", op.clientId(), e.getMessage());
                errors++;
                results.add(new SyncOperationResult(op.clientId(), op.entityType(),
                    SyncDtos.STATUS_ERROR, e.getMessage(), null));
            }
        }
        return new SyncPushResponse(applied, duplicates, conflicts, errors, results);
    }

    private Long applyOperation(Long userId, SyncOperation op) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new IllegalStateException("User not found"));
        JsonNode p = op.payload() == null ? objectMapper.createObjectNode() : op.payload();
        Long serverId = null;

        switch (op.entityType().toUpperCase()) {
            case "INCOME" -> {
                switch (op.action().toUpperCase()) {
                    case "CREATE" -> {
                        IncomeService.IncomeRequest req = objectMapper.convertValue(p,
                            IncomeService.IncomeRequest.class);
                        var saved = incomeService.create(userId, req, op.clientId());
                        serverId = saved.getId();
                    }
                    case "UPDATE" -> {
                        Long id = requireServerId(p);
                        var existing = incomeService.getById(id);
                        ensureOwner(existing.getUser().getId(), userId);
                        IncomeService.IncomeRequest req = objectMapper.convertValue(p,
                            IncomeService.IncomeRequest.class);
                        serverId = incomeService.update(id, req).getId();
                    }
                    case "DELETE" -> {
                        Long id = requireServerId(p);
                        var existing = incomeService.getById(id);
                        ensureOwner(existing.getUser().getId(), userId);
                        incomeService.delete(id);
                        serverId = id;
                    }
                    default -> throw new IllegalArgumentException("Unsupported action: " + op.action());
                }
            }
            case "EXPENSE" -> {
                switch (op.action().toUpperCase()) {
                    case "CREATE" -> {
                        ExpenseService.ExpenseRequest req = objectMapper.convertValue(p,
                            ExpenseService.ExpenseRequest.class);
                        var saved = expenseService.create(userId, req, op.clientId());
                        serverId = saved.getId();
                    }
                    case "UPDATE" -> {
                        Long id = requireServerId(p);
                        var existing = expenseService.getById(id);
                        ensureOwner(existing.getUser().getId(), userId);
                        ExpenseService.ExpenseRequest req = objectMapper.convertValue(p,
                            ExpenseService.ExpenseRequest.class);
                        serverId = expenseService.update(id, req).getId();
                    }
                    case "DELETE" -> {
                        Long id = requireServerId(p);
                        var existing = expenseService.getById(id);
                        ensureOwner(existing.getUser().getId(), userId);
                        expenseService.delete(id);
                        serverId = id;
                    }
                    default -> throw new IllegalArgumentException("Unsupported action: " + op.action());
                }
            }
            case "SAVING" -> {
                switch (op.action().toUpperCase()) {
                    case "CREATE" -> {
                        SavingsService.SavingRequest req = objectMapper.convertValue(p,
                            SavingsService.SavingRequest.class);
                        var saved = savingsService.create(userId, req.amount(), req.savingsType(),
                            req.goalId(), req.transactionDate(), req.description());
                        serverId = saved.getId();
                    }
                    case "DELETE" -> {
                        Long id = requireServerId(p);
                        var existing = savingsService.getById(id);
                        ensureOwner(existing.getUser().getId(), userId);
                        savingsService.delete(id);
                        serverId = id;
                    }
                    default -> throw new IllegalArgumentException("Unsupported action: " + op.action());
                }
            }
            case "SAVINGS_GOAL" -> {
                switch (op.action().toUpperCase()) {
                    case "CREATE" -> {
                        var saved = savingsService.createGoal(userId, p.path("title").asText(),
                            p.path("targetAmount").decimalValue(),
                            p.hasNonNull("targetDate") ? java.time.LocalDate.parse(p.path("targetDate").asText()) : null);
                        serverId = saved.getId();
                    }
                    case "UPDATE" -> {
                        Long id = requireServerId(p);
                        var goal = savingsService.getGoal(id);
                        ensureOwner(goal.getUser().getId(), userId);
                        var saved = savingsService.updateGoal(id, p.path("title").asText(goal.getTitle()),
                            p.hasNonNull("targetAmount") ? p.path("targetAmount").decimalValue()
                                : goal.getTargetAmount(),
                            p.hasNonNull("targetDate") ? java.time.LocalDate.parse(p.path("targetDate").asText())
                                : goal.getTargetDate(),
                            goal.getStatus());
                        serverId = saved.getId();
                    }
                    case "DELETE" -> {
                        Long id = requireServerId(p);
                        var goal = savingsService.getGoal(id);
                        ensureOwner(goal.getUser().getId(), userId);
                        savingsService.deleteGoal(id);
                        serverId = id;
                    }
                    default -> throw new IllegalArgumentException("Unsupported action: " + op.action());
                }
            }
            case "BUDGET" -> {
                switch (op.action().toUpperCase()) {
                    case "CREATE" -> {
                        BudgetService.BudgetRequest req = objectMapper.convertValue(p,
                            BudgetService.BudgetRequest.class);
                        var saved = budgetService.create(userId, req.categoryName(),
                            req.allocatedAmount(), req.periodStart(), req.periodEnd(), req.categoryId());
                        serverId = saved.getId();
                    }
                    case "UPDATE" -> {
                        Long id = requireServerId(p);
                        var existing = budgetService.getById(id);
                        ensureOwner(existing.getUser().getId(), userId);
                        BudgetService.BudgetRequest req = objectMapper.convertValue(p,
                            BudgetService.BudgetRequest.class);
                        serverId = budgetService.update(id, req.categoryName(), req.allocatedAmount(),
                            req.periodStart(), req.periodEnd()).getId();
                    }
                    case "DELETE" -> {
                        Long id = requireServerId(p);
                        var existing = budgetService.getById(id);
                        ensureOwner(existing.getUser().getId(), userId);
                        budgetService.delete(id);
                        serverId = id;
                    }
                    default -> throw new IllegalArgumentException("Unsupported action: " + op.action());
                }
            }
            default -> throw new IllegalArgumentException("Unsupported entity: " + op.entityType());
        }

        ProcessedRequest processed = new ProcessedRequest();
        processed.setUser(user);
        processed.setIdempotencyKey(op.clientId());
        processed.setRequestPath("sync/" + op.entityType() + "/" + op.action());
        processed.setResponseStatus(200);
        processedRequestRepository.save(processed);

        return serverId;
    }

    private void ensureOwner(Long ownerId, Long userId) {
        if (!ownerId.equals(userId)) {
            throw new com.salarywise.common.exceptions.ApiException(
                "Access denied", com.salarywise.common.exceptions.ErrorCode.FORBIDDEN, 403);
        }
    }

    private Long requireServerId(JsonNode payload) {
        if (payload.hasNonNull("serverId")) {
            return payload.path("serverId").asLong();
        }
        throw new SyncConflictException(
            "Record has no server id yet - sync the creation first or resolve on the client");
    }

    // ------------------------------------------------------------------
    // Pull: server changes since a timestamp
    // ------------------------------------------------------------------
    public SyncPullResponse pull(Long userId, Instant since) {
        Instant effectiveSince = since == null ? Instant.EPOCH : since;
        List<JsonNode> incomes = incomeRepository
            .findByUserIdAndUpdatedAtAfterOrderByUpdatedAtAsc(userId, effectiveSince).stream()
            .map(i -> objectMapper.<JsonNode>valueToTree(IncomeService.IncomeResponse.fromEntity(i))).toList();
        List<JsonNode> expenses = expenseRepository
            .findByUserIdAndUpdatedAtAfterOrderByUpdatedAtAsc(userId, effectiveSince).stream()
            .map(e -> objectMapper.<JsonNode>valueToTree(ExpenseService.ExpenseResponse.fromEntity(e))).toList();
        List<JsonNode> savings = savingRepository
            .findByUserIdAndUpdatedAtAfterOrderByUpdatedAtAsc(userId, effectiveSince).stream()
            .map(s -> objectMapper.<JsonNode>valueToTree(SavingsService.SavingResponse.fromEntity(s))).toList();
        List<JsonNode> goals = goalRepository
            .findByUserIdAndUpdatedAtAfterOrderByUpdatedAtAsc(userId, effectiveSince).stream()
            .map(g -> objectMapper.<JsonNode>valueToTree(SavingsService.SavingsGoalResponse.fromEntity(g))).toList();
        List<JsonNode> budgets = budgetRepository
            .findByUserIdAndUpdatedAtAfterOrderByUpdatedAtAsc(userId, effectiveSince).stream()
            .map(b -> objectMapper.<JsonNode>valueToTree(BudgetService.BudgetResponse.fromEntity(b))).toList();

        return new SyncPullResponse(Instant.now().toString(), incomes, expenses, savings, goals, budgets);
    }

    /** Raised when a client operation cannot be applied due to a version conflict. */
    public static class SyncConflictException extends RuntimeException {
        public SyncConflictException(String message) {
            super(message);
        }
    }
}
