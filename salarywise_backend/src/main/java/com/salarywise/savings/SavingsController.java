package com.salarywise.savings;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.security.CurrentUser;
import com.salarywise.user.User;
import jakarta.validation.Valid;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/savings")
@RequiredArgsConstructor
public class SavingsController {

    private final SavingsService savingsService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<SavingsService.SavingResponse>>> listSavings(@CurrentUser User currentUser) {
        List<SavingsService.SavingResponse> responses = savingsService.getByUser(currentUser.getId()).stream()
            .map(SavingsService.SavingResponse::fromEntity).toList();
        return ResponseEntity.ok(ApiResponse.ok(responses));
    }

    @GetMapping("/summary")
    public ResponseEntity<ApiResponse<BigDecimal>> summary(
            @CurrentUser User currentUser,
            @RequestParam Instant start,
            @RequestParam Instant end) {
        BigDecimal total = savingsService.totalSavings(currentUser.getId(), start, end);
        return ResponseEntity.ok(ApiResponse.ok(total));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<SavingsService.SavingResponse>> createSaving(@CurrentUser User currentUser,
            @Valid @RequestBody SavingsService.SavingRequest request) {
        com.salarywise.savings.Saving saving = savingsService.create(currentUser.getId(), request.amount(),
            request.savingsType(), request.goalId(), request.transactionDate(), request.description());
        return ResponseEntity.ok(ApiResponse.ok("Saving recorded",
            SavingsService.SavingResponse.fromEntity(saving)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteSaving(@CurrentUser User currentUser, @PathVariable Long id) {
        Saving saving = savingsService.getById(id);
        if (!saving.getUser().getId().equals(currentUser.getId())) {
            throw new com.salarywise.common.exceptions.ApiException(
                "Access denied", com.salarywise.common.exceptions.ErrorCode.FORBIDDEN, 403);
        }
        savingsService.delete(id);
        return ResponseEntity.ok(ApiResponse.ok("Saving deleted", null));
    }

    // ---- Goals ----

    @GetMapping("/goals")
    public ResponseEntity<ApiResponse<List<SavingsService.SavingsGoalResponse>>> listGoals(@CurrentUser User currentUser) {
        List<SavingsService.SavingsGoalResponse> responses = savingsService.getGoals(currentUser.getId()).stream()
            .map(SavingsService.SavingsGoalResponse::fromEntity).toList();
        return ResponseEntity.ok(ApiResponse.ok(responses));
    }

    @PostMapping("/goals")
    public ResponseEntity<ApiResponse<SavingsService.SavingsGoalResponse>> createGoal(@CurrentUser User currentUser,
            @Valid @RequestBody GoalRequest request) {
        SavingsGoal goal = savingsService.createGoal(currentUser.getId(), request.title(),
            request.targetAmount(), request.targetDate());
        return ResponseEntity.ok(ApiResponse.ok("Goal created",
            SavingsService.SavingsGoalResponse.fromEntity(goal)));
    }

    @PutMapping("/goals/{id}")
    public ResponseEntity<ApiResponse<SavingsService.SavingsGoalResponse>> updateGoal(@CurrentUser User currentUser,
            @PathVariable Long id, @Valid @RequestBody GoalRequest request) {
        SavingsGoal goal = savingsService.getGoal(id);
        if (!goal.getUser().getId().equals(currentUser.getId())) {
            throw new com.salarywise.common.exceptions.ApiException(
                "Access denied", com.salarywise.common.exceptions.ErrorCode.FORBIDDEN, 403);
        }
        SavingsGoal updated = savingsService.updateGoal(id, request.title(), request.targetAmount(),
            request.targetDate(), goal.getStatus());
        return ResponseEntity.ok(ApiResponse.ok("Goal updated",
            SavingsService.SavingsGoalResponse.fromEntity(updated)));
    }

    @DeleteMapping("/goals/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteGoal(@CurrentUser User currentUser, @PathVariable Long id) {
        SavingsGoal goal = savingsService.getGoal(id);
        if (!goal.getUser().getId().equals(currentUser.getId())) {
            throw new com.salarywise.common.exceptions.ApiException(
                "Access denied", com.salarywise.common.exceptions.ErrorCode.FORBIDDEN, 403);
        }
        savingsService.deleteGoal(id);
        return ResponseEntity.ok(ApiResponse.ok("Goal deleted", null));
    }

    public record GoalRequest(String title, BigDecimal targetAmount, LocalDate targetDate) {}
}
