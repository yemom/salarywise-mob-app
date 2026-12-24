package com.salarywise.dashboard;

import com.salarywise.expense.Expense;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeService;
import com.salarywise.savings.SavingsService;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class DashboardService {

    private final IncomeService incomeService;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;

    public record MonthlyOverview(BigDecimal totalIncome, BigDecimal totalExpenses,
            BigDecimal availableBalance, BigDecimal averageDailySpending,
            List<DailySpending> dailySpending) {}

    public record DailySpending(Instant date, BigDecimal amount) {}

    public record CategorySpending(String category, BigDecimal amount, BigDecimal percentageOfTotal) {}

    public MonthlyOverview monthlyOverview(Long userId, Instant start, Instant end) {
        BigDecimal totalIncome = incomeService.totalIncome(userId, start, end);
        BigDecimal totalExpenses = expenseService.totalExpenses(userId, start, end);
        BigDecimal totalSavings = savingsService.totalSavings(userId, start, end);
        BigDecimal availableBalance = totalIncome.subtract(totalExpenses).subtract(totalSavings);

        long days = ChronoUnit.DAYS.between(start, end) + 1;
        BigDecimal averageDailySpending = days > 0
            ? totalExpenses.divide(BigDecimal.valueOf(days), 2, RoundingMode.HALF_UP)
            : BigDecimal.ZERO;

        List<DailySpending> dailySpending = buildDailySpending(userId, start, end);

        return new MonthlyOverview(totalIncome, totalExpenses, availableBalance, averageDailySpending, dailySpending);
    }

    public List<CategorySpending> spendingByCategory(Long userId, Instant start, Instant end) {
        // Fallback: use all expenses grouped by category name when categoryId is null.
        List<com.salarywise.expense.Expense> expenses = expenseService.getByUserAndDateRange(userId, start, end);
        Map<String, BigDecimal> grouped = expenses.stream()
            .collect(Collectors.groupingBy(
                e -> e.getCategory() == null ? "Uncategorized" : e.getCategory().getName(),
                Collectors.reducing(BigDecimal.ZERO, Expense::getAmount, BigDecimal::add)));
        BigDecimal total = grouped.values().stream().reduce(BigDecimal.ZERO, BigDecimal::add);
        return grouped.entrySet().stream()
            .sorted(Map.Entry.<String, BigDecimal>comparingByValue().reversed())
            .map(entry -> {
                BigDecimal amount = entry.getValue();
                BigDecimal pct = total.compareTo(BigDecimal.ZERO) > 0
                    ? amount.divide(total, 4, RoundingMode.HALF_UP).multiply(BigDecimal.valueOf(100))
                    : BigDecimal.ZERO;
                return new CategorySpending(entry.getKey(), amount, pct);
            }).collect(Collectors.toList());
    }

    private List<DailySpending> buildDailySpending(Long userId, Instant start, Instant end) {
        List<com.salarywise.expense.Expense> expenses = expenseService.getByUserAndDateRange(userId, start, end);
        Map<LocalDate, BigDecimal> grouped = expenses.stream()
            .collect(Collectors.groupingBy(
                e -> e.getTransactionDate().atOffset(ZoneOffset.UTC).toLocalDate(),
                Collectors.reducing(BigDecimal.ZERO, Expense::getAmount, BigDecimal::add)));
        List<DailySpending> result = new ArrayList<>();
        grouped.entrySet().stream()
            .sorted(Map.Entry.comparingByKey())
            .forEach(entry -> result.add(
                new DailySpending(entry.getKey().atStartOfDay().toInstant(ZoneOffset.UTC), entry.getValue())));
        return result;
    }
}
