package com.salarywise.ai.forecasting;

import com.salarywise.ai.analysis.SalaryPeriodHelper;
import com.salarywise.expense.Expense;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.Income;
import com.salarywise.income.IncomeService;
import com.salarywise.savings.SavingsService;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ForecastingService {

    private final ExpenseService expenseService;
    private final IncomeService incomeService;
    private final SavingsService savingsService;
    private final UserRepository userRepository;

    public ForecastResult forecast(Long userId, BigDecimal availableBalance,
            BigDecimal averageDailySpending, Instant periodStart, Instant periodEnd) {

        Instant now = Instant.now();
        LocalDate today = now.atOffset(ZoneOffset.UTC).toLocalDate();
        Integer paymentDay = userRepository.findById(userId)
            .map(User::getSalaryPaymentDate)
            .orElse(1);

        long daysUntilNextSalary = SalaryPeriodHelper.daysUntilNextSalary(today, paymentDay);

        // Exclude future-dated transactions and separate variable vs recurring expenses
        Instant historyEnd = periodEnd.isBefore(now) ? periodEnd : now;
        List<Expense> periodExpenses = expenseService.getByUserAndDateRange(userId, periodStart, historyEnd);
        BigDecimal variableDailySpending = averageDailySpending;
        if (!periodExpenses.isEmpty()) {
            BigDecimal variableTotal = periodExpenses.stream()
                .filter(e -> !Boolean.TRUE.equals(e.getRecurring())
                    && e.getExpenseType() != Expense.ExpenseType.fixed)
                .map(Expense::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
            long observedDays = Math.max(1,
                ChronoUnit.DAYS.between(
                    periodStart.atOffset(ZoneOffset.UTC).toLocalDate(),
                    historyEnd.atOffset(ZoneOffset.UTC).toLocalDate()) + 1);
            if (variableTotal.compareTo(BigDecimal.ZERO) > 0) {
                variableDailySpending = variableTotal.divide(BigDecimal.valueOf(observedDays), 2, RoundingMode.HALF_UP);
            }
        }

        BigDecimal effectiveDaily = variableDailySpending.compareTo(BigDecimal.ZERO) > 0
            ? variableDailySpending
            : averageDailySpending;

        BigDecimal predictedExpenses = effectiveDaily.multiply(BigDecimal.valueOf(daysUntilNextSalary))
            .setScale(2, RoundingMode.HALF_UP);

        BigDecimal predictedEndBalance = availableBalance.subtract(predictedExpenses)
            .setScale(2, RoundingMode.HALF_UP);

        LocalDate predictedDepletionDate = null;
        if (effectiveDaily.compareTo(BigDecimal.ZERO) > 0
            && availableBalance.compareTo(BigDecimal.ZERO) > 0) {
            long depletionDays = availableBalance.divide(effectiveDaily, 0, RoundingMode.DOWN).longValue();
            predictedDepletionDate = today.plusDays(depletionDays);
        }

        BigDecimal averageWeeklySpending = effectiveDaily.multiply(BigDecimal.valueOf(7))
            .setScale(2, RoundingMode.HALF_UP);

        Double confidence = calculateConfidence(userId, now.minus(90, ChronoUnit.DAYS), now);

        return new ForecastResult(effectiveDaily, averageWeeklySpending, predictedExpenses,
            predictedEndBalance, predictedDepletionDate, BigDecimal.valueOf(daysUntilNextSalary), confidence);
    }

    private Double calculateConfidence(Long userId, Instant start, Instant end) {
        Set<LocalDate> observedDates = new HashSet<>();
        for (Expense e : expenseService.getByUserAndDateRange(userId, start, end)) {
            if (!e.getTransactionDate().isAfter(end)) {
                observedDates.add(e.getTransactionDate().atOffset(ZoneOffset.UTC).toLocalDate());
            }
        }
        for (Income i : incomeService.getByUserAndDateRange(userId, start, end)) {
            if (!i.getTransactionDate().isAfter(end)) {
                observedDates.add(i.getTransactionDate().atOffset(ZoneOffset.UTC).toLocalDate());
            }
        }
        int historyDays = observedDates.size();
        if (historyDays >= 21) return 0.9;
        if (historyDays >= 10) return 0.7;
        if (historyDays >= 3) return 0.5;
        return 0.2;
    }
}
