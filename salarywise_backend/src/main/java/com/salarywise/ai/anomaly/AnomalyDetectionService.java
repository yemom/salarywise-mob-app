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
            && currentDaily.compareTo(previousDaily.multiply(BigDecimal.valueOf(sensitivityMultiplier))) > 0) {
            Double multiplier = currentDaily.divide(previousDaily, 2, RoundingMode.HALF_UP).doubleValue();
            anomalies.add(new Anomaly(
                "Overall Spending", currentDaily, previousDaily, multiplier,
                "Your daily spending (" + currentDaily + " " + user.getCurrency() + ") is "
                + String.format("%.1f", multiplier) + "x your usual average ("
                + previousDaily + " " + user.getCurrency() + ").",
                multiplier >= 4.0 ? "HIGH" : "WARNING"));
        }

        // Per-category anomaly detection (compare current vs previous period by category)
        var currentExpenses = expenseService.getByUserAndDateRange(userId, periodStart, periodEnd);
        var previousExpenses = expenseService.getByUserAndDateRange(userId, prevStart, prevEnd);
        if (!currentExpenses.isEmpty() && !previousExpenses.isEmpty()) {
            var currentByCategory = currentExpenses.stream()
                .collect(java.util.stream.Collectors.groupingBy(
                    e -> e.getCategory() == null ? "Other" : e.getCategory().getName(),
                    java.util.stream.Collectors.reducing(BigDecimal.ZERO,
                        com.salarywise.expense.Expense::getAmount, BigDecimal::add)));
            var prevByCategory = previousExpenses.stream()
                .collect(java.util.stream.Collectors.groupingBy(
                    e -> e.getCategory() == null ? "Other" : e.getCategory().getName(),
                    java.util.stream.Collectors.reducing(BigDecimal.ZERO,
                        com.salarywise.expense.Expense::getAmount, BigDecimal::add)));
            for (var entry : currentByCategory.entrySet()) {
                BigDecimal prevCat = prevByCategory.getOrDefault(entry.getKey(), BigDecimal.ZERO);
                if (prevCat.compareTo(BigDecimal.ZERO) > 0
                    && entry.getValue().compareTo(prevCat.multiply(BigDecimal.valueOf(sensitivityMultiplier))) > 0) {
                    double mult = entry.getValue().divide(prevCat, 2, RoundingMode.HALF_UP).doubleValue();
                    anomalies.add(new Anomaly(
                        entry.getKey(), entry.getValue(), prevCat, mult,
                        "Your " + entry.getKey() + " spending (" + entry.getValue() + " " + user.getCurrency()
                        + ") is " + String.format("%.1f", mult) + "x your previous period ("
                        + prevCat + " " + user.getCurrency() + ").",
                        mult >= 4.0 ? "HIGH" : "WARNING"));
                }
            }
        }

        return anomalies;
    }
}
