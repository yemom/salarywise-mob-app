package com.salarywise.ai.anomaly;

import com.salarywise.expense.ExpenseService;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AnomalyDetectionService {

    private final ExpenseService expenseService;
    private final UserRepository userRepository;

    public record Anomaly(String category, BigDecimal actualAmount, BigDecimal expectedAmount,
            Double multiplier, String message, String severity) {}

    public List<Anomaly> detect(Long userId, Instant periodStart, Instant periodEnd,
            Double sensitivityMultiplier) {
        if (sensitivityMultiplier == null) sensitivityMultiplier = 2.0;

        User user = userRepository.findById(userId)
            .orElseThrow(() -> new IllegalArgumentException("User not found: " + userId));

        List<Anomaly> anomalies = new ArrayList<>();

        // Compare current period average daily spending vs previous period
        Instant now = Instant.now();
        Long currentDays = ChronoUnit.DAYS.between(periodStart, periodEnd) + 1;
        Instant prevEnd = periodStart.minusSeconds(1);
        Instant prevStart = prevEnd.minus(currentDays, ChronoUnit.DAYS);

        BigDecimal currentTotal = expenseService.totalExpenses(userId, periodStart, periodEnd);
        BigDecimal previousTotal = expenseService.totalExpenses(userId, prevStart, prevEnd);

        BigDecimal currentDaily = currentDays > 0
            ? currentTotal.divide(BigDecimal.valueOf(currentDays), 2, RoundingMode.HALF_UP)
            : BigDecimal.ZERO;
        BigDecimal previousDaily = currentDays > 0
            ? previousTotal.divide(BigDecimal.valueOf(currentDays), 2, RoundingMode.HALF_UP)
            : BigDecimal.ZERO;

        if (previousDaily.compareTo(BigDecimal.ZERO) > 0
            && currentDaily.compareTo(previousDaily.multiply(BigDecimal.valueOf(sensitivityMultiplier.longValue()))) > 0) {
            Double multiplier = currentDaily.divide(previousDaily, 2, RoundingMode.HALF_UP).doubleValue();
            anomalies.add(new Anomaly(
                "Overall Spending", currentDaily, previousDaily, multiplier,
                "Your daily spending (" + currentDaily + ") is " + String.format("%.1f", multiplier)
                + "x your usual average (" + previousDaily + ").", "WARNING"));
        }

        return anomalies;
    }
}
