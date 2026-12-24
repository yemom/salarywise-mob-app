package com.salarywise.ai.forecasting;

import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeService;
import com.salarywise.savings.SavingsService;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.List;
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

    public ForecastResult forecast(Long userId, BigDecimal availableBalance,
            BigDecimal averageDailySpending, Instant periodStart, Instant periodEnd) {

        Instant now = Instant.now();
        // Next salary date: use user's salary payment date. For simplicity compute days
        // until the next occurrence of the payment date in the current month.
        Long daysUntilNextSalary = 30L; // default fallback
        try {
            daysUntilNextSalary = daysUntilNextSalary(now);
        } catch (Exception ignored) {}

        BigDecimal predictedExpenses = averageDailySpending.multiply(BigDecimal.valueOf(daysUntilNextSalary))
            .setScale(2, RoundingMode.HALF_UP);

        BigDecimal predictedEndBalance = availableBalance.subtract(predictedExpenses)
            .setScale(2, RoundingMode.HALF_UP);

        LocalDate predictedDepletionDate = null;
        if (averageDailySpending.compareTo(BigDecimal.ZERO) > 0
            && availableBalance.compareTo(BigDecimal.ZERO) > 0) {
            Long depletionDays = availableBalance.divide(averageDailySpending, 2, RoundingMode.HALF_UP)
                .longValue();
            predictedDepletionDate = now.atOffset(ZoneOffset.UTC).toLocalDate().plusDays(depletionDays);
        }

        BigDecimal averageWeeklySpending = averageDailySpending.multiply(BigDecimal.valueOf(7))
            .setScale(2, RoundingMode.HALF_UP);

        // Confidence based on historical data availability
        Double confidence = calculateConfidence(userId, now.minus(90, ChronoUnit.DAYS), now);

        return new ForecastResult(averageDailySpending, averageWeeklySpending, predictedExpenses,
            predictedEndBalance, predictedDepletionDate, BigDecimal.valueOf(daysUntilNextSalary), confidence);
    }

    private Long daysUntilNextSalary(Instant now) {
        java.time.LocalDate today = now.atOffset(ZoneOffset.UTC).toLocalDate();
        // Default payment date = 1st of month if unknown; compute next occurrence
        int paymentDay = 1;
        java.time.LocalDate next = java.time.LocalDate.of(today.getYear(), today.getMonth(), paymentDay);
        if (!next.isAfter(today)) {
            next = next.plusMonths(1);
        }
        return ChronoUnit.DAYS.between(today, next);
    }

    private Double calculateConfidence(Long userId, Instant start, Instant end) {
        int historyDays = expenseService.getByUserAndDateRange(userId, start, end).size()
            + incomeService.getByUser(userId).size();
        if (historyDays >= 30) return 0.9;
        if (historyDays >= 15) return 0.7;
        if (historyDays >= 5) return 0.5;
        return 0.2;
    }
}
