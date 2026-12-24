package com.salarywise.ai.recommendation;

import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class RecommendationService {

    private final UserRepository userRepository;

    public record Recommendation(String type, String title, String message,
            BigDecimal amount, String priority) {}

    public List<Recommendation> generate(Long userId, BigDecimal totalIncome,
            BigDecimal totalExpenses, BigDecimal availableBalance, BigDecimal averageDailySpending) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new IllegalArgumentException("User not found: " + userId));

        List<Recommendation> recommendations = new ArrayList<>();

        // 50/30/20 rule
        if (totalIncome.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal savingsTarget = totalIncome.multiply(BigDecimal.valueOf(20))
                .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
            BigDecimal needsTarget = totalIncome.multiply(BigDecimal.valueOf(50))
                .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
            BigDecimal wantsTarget = totalIncome.multiply(BigDecimal.valueOf(30))
                .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);

            recommendations.add(new Recommendation(
                "50_30_20", "50/30/20 Budget Plan",
                "Based on your income of " + totalIncome + ", allocate " + needsTarget
                + " to needs, " + wantsTarget + " to wants, and " + savingsTarget
                + " to savings/debt repayment.",
                savingsTarget, "INFO"));

            if (availableBalance.compareTo(BigDecimal.ZERO) < 0) {
                recommendations.add(new Recommendation(
                    "CRITICAL_BALANCE", "Balance is negative",
                    "Your expenses exceed your income. Reduce spending immediately to avoid debt.",
                    totalExpenses.subtract(totalIncome), "CRITICAL"));
            } else if (availableBalance.compareTo(savingsTarget) < 0) {
                recommendations.add(new Recommendation(
                    "SAVINGS_GAP", "Increase savings",
                    "Consider saving " + savingsTarget.subtract(availableBalance).max(BigDecimal.ZERO)
                    + " more to reach your 20% savings target.",
                    savingsTarget.subtract(availableBalance).max(BigDecimal.ZERO), "WARNING"));
            }
        }

        if (averageDailySpending.compareTo(BigDecimal.ZERO) > 0) {
            recommendations.add(new Recommendation(
                "DAILY_LIMIT", "Daily spending limit",
                "To make your money last, keep daily spending under "
                + availableBalance.divide(BigDecimal.valueOf(30), 2, RoundingMode.HALF_UP)
                + " per day.",
                availableBalance.divide(BigDecimal.valueOf(30), 2, RoundingMode.HALF_UP), "INFO"));
        }

        return recommendations;
    }

    public List<Recommendation> savingsStrategies(BigDecimal availableBalance, BigDecimal monthlyIncome) {
        List<Recommendation> strategies = new ArrayList<>();
        if (monthlyIncome.compareTo(BigDecimal.ZERO) > 0) {
            strategies.add(new Recommendation(
                "FIXED_MONTHLY", "Fixed monthly savings",
                "Save a fixed amount every month after salary arrives.",
                monthlyIncome.multiply(BigDecimal.valueOf(10))
                    .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP), "INFO"));
            strategies.add(new Recommendation(
                "DAILY", "Daily savings",
                "Set aside a small daily amount toward your emergency fund.",
                availableBalance.divide(BigDecimal.valueOf(30), 2, RoundingMode.HALF_UP), "INFO"));
        }
        return strategies;
    }
}
