package com.salarywise.expense;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.security.CurrentUser;
import com.salarywise.user.User;
import jakarta.validation.Valid;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/expenses")
@RequiredArgsConstructor
public class ExpenseController {

    private final ExpenseService expenseService;

    @PostMapping
    public ResponseEntity<ApiResponse<ExpenseService.ExpenseResponse>> createExpense(
            @CurrentUser User currentUser,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @Valid @RequestBody ExpenseService.ExpenseRequest request) {
        String key = idempotencyKey != null ? idempotencyKey : UUID.randomUUID().toString();
        Expense expense = expenseService.create(currentUser.getId(), request, key);
        return ResponseEntity.ok(ApiResponse.ok("Expense recorded", ExpenseService.ExpenseResponse.fromEntity(expense)));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<List<ExpenseService.ExpenseResponse>>> listExpenses(
            @CurrentUser User currentUser,
            @RequestParam(required = false) Instant start,
            @RequestParam(required = false) Instant end,
            @RequestParam(required = false) Long categoryId) {
        List<Expense> expenses;
        if (start != null && end != null) {
            expenses = expenseService.getByUserAndDateRange(currentUser.getId(), start, end);
            if (categoryId != null) {
                expenses = expenses.stream()
                    .filter(e -> e.getCategory() != null && categoryId.equals(e.getCategory().getId()))
                    .toList();
            }
        } else if (categoryId != null) {
            expenses = expenseService.getByUserAndCategory(currentUser.getId(), categoryId);
        } else {
            expenses = expenseService.getByUser(currentUser.getId());
        }
        List<ExpenseService.ExpenseResponse> responses = expenses.stream()
            .map(ExpenseService.ExpenseResponse::fromEntity).toList();
        return ResponseEntity.ok(ApiResponse.ok(responses));
    }

    @GetMapping("/summary")
    public ResponseEntity<ApiResponse<ExpenseSummary>> summary(
            @CurrentUser User currentUser,
            @RequestParam Instant start,
            @RequestParam Instant end) {
        BigDecimal total = expenseService.totalExpenses(currentUser.getId(), start, end);
        ExpenseSummary summary = new ExpenseSummary(total, start, end);
        return ResponseEntity.ok(ApiResponse.ok(summary));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<ExpenseService.ExpenseResponse>> getExpense(
            @CurrentUser User currentUser, @PathVariable Long id) {
        Expense expense = expenseService.getById(id);
        if (!expense.getUser().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("Access denied");
        }
        return ResponseEntity.ok(ApiResponse.ok(ExpenseService.ExpenseResponse.fromEntity(expense)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<ExpenseService.ExpenseResponse>> updateExpense(
            @CurrentUser User currentUser, @PathVariable Long id,
            @Valid @RequestBody ExpenseService.ExpenseRequest request) {
        Expense expense = expenseService.getById(id);
        if (!expense.getUser().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("Access denied");
        }
        Expense updated = expenseService.update(id, request);
        return ResponseEntity.ok(ApiResponse.ok("Expense updated", ExpenseService.ExpenseResponse.fromEntity(updated)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteExpense(
            @CurrentUser User currentUser, @PathVariable Long id) {
        Expense expense = expenseService.getById(id);
        if (!expense.getUser().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("Access denied");
        }
        expenseService.delete(id);
        return ResponseEntity.ok(ApiResponse.ok("Expense deleted", null));
    }

    public record ExpenseSummary(BigDecimal totalExpenses, Instant periodStart, Instant periodEnd) {}
}
