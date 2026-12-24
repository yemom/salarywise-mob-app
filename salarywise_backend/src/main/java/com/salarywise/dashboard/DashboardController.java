package com.salarywise.dashboard;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeService;
import com.salarywise.security.CurrentUser;
import com.salarywise.savings.SavingsService;
import com.salarywise.user.User;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/dashboard")
@RequiredArgsConstructor
public class DashboardController {

    private final IncomeService incomeService;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;
    private final DashboardService dashboardService;

    @GetMapping("/summary")
    public ResponseEntity<ApiResponse<DashboardSummary>> summary(@CurrentUser User currentUser,
            @RequestParam Instant start, @RequestParam Instant end) {
        BigDecimal totalIncome = incomeService.totalIncome(currentUser.getId(), start, end);
        BigDecimal totalExpenses = expenseService.totalExpenses(currentUser.getId(), start, end);
        BigDecimal totalSavings = savingsService.totalSavings(currentUser.getId(), start, end);
        BigDecimal availableBalance = totalIncome.subtract(totalExpenses).subtract(totalSavings);

        DashboardSummary summary = new DashboardSummary(totalIncome, totalExpenses, totalSavings, availableBalance);
        return ResponseEntity.ok(ApiResponse.ok(summary));
    }

    @GetMapping("/monthly-overview")
    public ResponseEntity<ApiResponse<DashboardService.MonthlyOverview>> monthlyOverview(
            @CurrentUser User currentUser, @RequestParam Instant start, @RequestParam Instant end) {
        DashboardService.MonthlyOverview overview = dashboardService.monthlyOverview(currentUser.getId(), start, end);
        return ResponseEntity.ok(ApiResponse.ok(overview));
    }

    @GetMapping("/spending-categories")
    public ResponseEntity<ApiResponse<List<DashboardService.CategorySpending>>> spendingCategories(
            @CurrentUser User currentUser, @RequestParam Instant start, @RequestParam Instant end) {
        List<DashboardService.CategorySpending> categories =
            dashboardService.spendingByCategory(currentUser.getId(), start, end);
        return ResponseEntity.ok(ApiResponse.ok(categories));
    }

    public record DashboardSummary(BigDecimal totalIncome, BigDecimal totalExpenses,
            BigDecimal totalSavings, BigDecimal availableBalance) {}
}
