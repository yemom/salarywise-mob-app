package com.salarywise.income;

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
@RequestMapping("/income")
@RequiredArgsConstructor
public class IncomeController {

    private final IncomeService incomeService;

    @PostMapping
    public ResponseEntity<ApiResponse<IncomeService.IncomeResponse>> createIncome(
            @CurrentUser User currentUser,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @Valid @RequestBody IncomeService.IncomeRequest request) {
        String key = idempotencyKey != null ? idempotencyKey : UUID.randomUUID().toString();
        Income income = incomeService.create(currentUser.getId(), request, key);
        return ResponseEntity.ok(ApiResponse.ok("Income recorded", IncomeService.IncomeResponse.fromEntity(income)));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<List<IncomeService.IncomeResponse>>> listIncome(
            @CurrentUser User currentUser,
            @RequestParam(required = false) Instant start,
            @RequestParam(required = false) Instant end) {
        List<Income> incomes = (start != null && end != null)
            ? incomeService.getByUserAndDateRange(currentUser.getId(), start, end)
            : incomeService.getByUser(currentUser.getId());
        List<IncomeService.IncomeResponse> responses = incomes.stream()
            .map(IncomeService.IncomeResponse::fromEntity).toList();
        return ResponseEntity.ok(ApiResponse.ok(responses));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<IncomeService.IncomeResponse>> getIncome(
            @CurrentUser User currentUser, @PathVariable Long id) {
        Income income = incomeService.getById(id);
        if (!income.getUser().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("Access denied");
        }
        return ResponseEntity.ok(ApiResponse.ok(IncomeService.IncomeResponse.fromEntity(income)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<IncomeService.IncomeResponse>> updateIncome(
            @CurrentUser User currentUser, @PathVariable Long id,
            @Valid @RequestBody IncomeService.IncomeRequest request) {
        Income income = incomeService.getById(id);
        if (!income.getUser().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("Access denied");
        }
        Income updated = incomeService.update(id, request);
        return ResponseEntity.ok(ApiResponse.ok("Income updated", IncomeService.IncomeResponse.fromEntity(updated)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteIncome(
            @CurrentUser User currentUser, @PathVariable Long id) {
        Income income = incomeService.getById(id);
        if (!income.getUser().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("Access denied");
        }
        incomeService.delete(id);
        return ResponseEntity.ok(ApiResponse.ok("Income deleted", null));
    }
}
