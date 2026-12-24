package com.salarywise.budget;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.security.CurrentUser;
import com.salarywise.user.User;
import jakarta.validation.Valid;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/budgets")
@RequiredArgsConstructor
public class BudgetController {

    private final BudgetService budgetService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<BudgetService.BudgetResponse>>> listBudgets(@CurrentUser User currentUser) {
        List<BudgetService.BudgetResponse> responses = budgetService.getByUser(currentUser.getId()).stream()
            .map(BudgetService.BudgetResponse::fromEntity).toList();
        return ResponseEntity.ok(ApiResponse.ok(responses));
    }

    @GetMapping("/summary")
    public ResponseEntity<ApiResponse<List<BudgetService.BudgetResponse>>> summary(
            @CurrentUser User currentUser,
            @RequestParam LocalDate start,
            @RequestParam LocalDate end) {
        List<BudgetService.BudgetResponse> responses = budgetService.getByPeriod(currentUser.getId(), start, end).stream()
            .map(BudgetService.BudgetResponse::fromEntity).toList();
        return ResponseEntity.ok(ApiResponse.ok(responses));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<BudgetService.BudgetResponse>> createBudget(@CurrentUser User currentUser,
            @Valid @RequestBody BudgetService.BudgetRequest request) {
        Budget budget = budgetService.create(currentUser.getId(), request.categoryName(),
            request.allocatedAmount(), request.periodStart(), request.periodEnd(), request.categoryId());
        return ResponseEntity.ok(ApiResponse.ok("Budget created", BudgetService.BudgetResponse.fromEntity(budget)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<BudgetService.BudgetResponse>> updateBudget(@CurrentUser User currentUser,
            @PathVariable Long id, @Valid @RequestBody BudgetService.BudgetRequest request) {
        Budget budget = budgetService.getById(id);
        if (!budget.getUser().getId().equals(currentUser.getId())) {
            throw new com.salarywise.common.exceptions.ApiException(
                "Access denied", com.salarywise.common.exceptions.ErrorCode.FORBIDDEN, 403);
        }
        Budget updated = budgetService.update(id, request.categoryName(), request.allocatedAmount(),
            request.periodStart(), request.periodEnd());
        return ResponseEntity.ok(ApiResponse.ok("Budget updated", BudgetService.BudgetResponse.fromEntity(updated)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteBudget(@CurrentUser User currentUser, @PathVariable Long id) {
        Budget budget = budgetService.getById(id);
        if (!budget.getUser().getId().equals(currentUser.getId())) {
            throw new com.salarywise.common.exceptions.ApiException(
                "Access denied", com.salarywise.common.exceptions.ErrorCode.FORBIDDEN, 403);
        }
        budgetService.delete(id);
        return ResponseEntity.ok(ApiResponse.ok("Budget deleted", null));
    }
}
