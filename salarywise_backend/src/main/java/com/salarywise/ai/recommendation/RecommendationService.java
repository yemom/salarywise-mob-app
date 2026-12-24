package com.salarywise.ai.recommendation;

import com.salarywise.ai.analysis.SalaryPeriodHelper;
import com.salarywise.expense.Expense;
import com.salarywise.expense.ExpenseService;
import com.salarywise.savings.SavingsService;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class RecommendationService {

    private final UserRepository userRepository;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;

    public record Recommendation(String type, String title, String message,
            BigDecimal amount, String priority) {}

    public List<Recommendation> generate(Long userId, BigDecimal totalIncome,
            BigDecimal totalExpenses, BigDecimal availableBalance, BigDecimal averageDailySpending) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new IllegalArgumentException("User not found: " + userId));

        List<Recommendation> recommendations = new ArrayList<>();
        String currency = user.getCurrency() == null ? "ETB" : user.getCurrency();
        LocalDate today = LocalDate.now(ZoneOffset.UTC);
        var period = SalaryPeriodHelper.activePeriod(today, user.getSalaryPaymentDate());
        Instant now = Instant.now();
        long daysUntilPayday = Math.max(1, SalaryPeriodHelper.daysUntilNextSalary(today, user.getSalaryPaymentDate()));

        // 1. Critical 10% remaining balance or negative balance
        if (availableBalance.compareTo(BigDecimal.ZERO) < 0) {
            recommendations.add(new Recommendation(
                "CRITICAL_BALANCE", "Balance is negative",
                "Your expenses (" + totalExpenses + " " + currency + ") exceed your confirmed income ("
                + totalIncome + " " + currency + "). Stop non-essential purchases immediately.",
                totalExpenses.subtract(totalIncome), "CRITICAL"));
        } else if (totalIncome.compareTo(BigDecimal.ZERO) > 0
                && availableBalance.compareTo(totalIncome.multiply(BigDecimal.valueOf(0.10))) <= 0) {
            BigDecimal pct = availableBalance.divide(totalIncome, 4, RoundingMode.HALF_UP)
                .multiply(BigDecimal.valueOf(100)).setScale(2, RoundingMode.HALF_UP);
            recommendations.add(new Recommendation(
                "CRITICAL_10_PERCENT", "Reserve remaining funds for essentials",
                "Only " + availableBalance + " " + currency + " (" + pct + "%) of your "
                + totalIncome + " " + currency + " confirmed income remains. "
                + "Pause discretionary spending for the next " + daysUntilPayday + " days.",
                availableBalance, "CRITICAL"));
        }

        // 2. Category-level spending comparison & reduction
        List<Expense> currentExpenses = expenseService.getByUserAndDateRange(userId, period.startInstant(), now);
        List<Expense> prevExpenses = expenseService.getByUserAndDateRange(
            userId, period.startInstant().minusSeconds(30L * 86400L), period.startInstant().minusSeconds(1));

        if (!currentExpenses.isEmpty()) {
            Map<String, BigDecimal> currByCat = groupByCategory(currentExpenses);
            Map<String, BigDecimal> prevByCat = groupByCategory(prevExpenses);
            var topCat = currByCat.entrySet().stream().max(Map.Entry.comparingByValue()).orElse(null);
            if (topCat != null && totalExpenses.compareTo(BigDecimal.ZERO) > 0) {
                BigDecimal prevAmt = prevByCat.getOrDefault(topCat.getKey(), BigDecimal.ZERO);
                if (prevAmt.compareTo(BigDecimal.ZERO) > 0
                        && topCat.getValue().compareTo(prevAmt.multiply(BigDecimal.valueOf(1.20))) >= 0) {
                    BigDecimal increasePct = topCat.getValue().subtract(prevAmt)
                        .divide(prevAmt, 4, RoundingMode.HALF_UP).multiply(BigDecimal.valueOf(100))
                        .setScale(0, RoundingMode.HALF_UP);
                    BigDecimal weeklyCap = topCat.getValue().multiply(BigDecimal.valueOf(0.85))
                        .divide(BigDecimal.valueOf(4), 2, RoundingMode.HALF_UP);
                    recommendations.add(new Recommendation(
                        "EXPENSE_REDUCTION", "Reduce " + topCat.getKey() + " spending",
                        "You spent " + topCat.getValue() + " " + currency + " on " + topCat.getKey()
                        + " this cycle vs " + prevAmt + " " + currency + " previously (+" + increasePct
                        + "%). Set a weekly cap of " + weeklyCap + " " + currency + ".",
                        topCat.getValue().subtract(prevAmt), "WARNING"));
                }
            }
        }

        // 3. 50/30/20 rule & realistic savings target
        if (totalIncome.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal savingsTarget = totalIncome.multiply(BigDecimal.valueOf(0.20))
                .setScale(2, RoundingMode.HALF_UP);
            BigDecimal needsTarget = totalIncome.multiply(BigDecimal.valueOf(0.50))
                .setScale(2, RoundingMode.HALF_UP);
            BigDecimal wantsTarget = totalIncome.multiply(BigDecimal.valueOf(0.30))
                .setScale(2, RoundingMode.HALF_UP);

            recommendations.add(new Recommendation(
                "50_30_20", "50/30/20 Budget Plan",
                "On confirmed income of " + totalIncome + " " + currency + ": allocate "
                + needsTarget + " to needs (50%), " + wantsTarget + " to wants (30%), and "
                + savingsTarget + " to savings (20%).",
                savingsTarget, "INFO"));

            BigDecimal savedThisCycle = savingsService.totalSavings(userId, period.startInstant(), now);
            if (availableBalance.compareTo(totalIncome.multiply(BigDecimal.valueOf(0.10))) > 0
                    && savedThisCycle.compareTo(savingsTarget) < 0) {
                BigDecimal realisticStep = availableBalance.multiply(BigDecimal.valueOf(0.25))
                    .min(savingsTarget.subtract(savedThisCycle))
                    .setScale(2, RoundingMode.HALF_UP);
                if (realisticStep.compareTo(BigDecimal.ZERO) > 0) {
                    recommendations.add(new Recommendation(
                        "SAVINGS_GAP", "Boost monthly savings",
                        "You have saved " + savedThisCycle + " " + currency + " on income of "
                        + totalIncome + " " + currency + ". Consider setting aside " + realisticStep
                        + " " + currency + " now since your essential balance is covered.",
                        realisticStep, "INFO"));
                }
            }
        }

        // 4. Positive behavior -> Emergency fund opportunity
        BigDecimal prevTotal = prevExpenses.stream().map(Expense::getAmount).reduce(BigDecimal.ZERO, BigDecimal::add);
        if (prevTotal.compareTo(BigDecimal.ZERO) > 0 && totalExpenses.compareTo(prevTotal) < 0) {
            BigDecimal savedDiff = prevTotal.subtract(totalExpenses);
            BigDecimal pctDown = savedDiff.divide(prevTotal, 4, RoundingMode.HALF_UP)
                .multiply(BigDecimal.valueOf(100)).setScale(0, RoundingMode.HALF_UP);
            if (pctDown.compareTo(BigDecimal.valueOf(10)) >= 0 && availableBalance.compareTo(BigDecimal.ZERO) > 0) {
                recommendations.add(new Recommendation(
                    "EMERGENCY_SAVINGS", "Grow your emergency fund",
                    "Your expenses decreased by " + pctDown + "% compared with the previous cycle ("
                    + savedDiff + " " + currency + " less). Transfer part of this surplus to emergency savings.",
                    savedDiff, "SUCCESS"));
            }
        }

        // 5. Safe daily spending limit (only when balance > 0)
        if (availableBalance.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal dailyLimit = availableBalance.divide(BigDecimal.valueOf(daysUntilPayday), 2, RoundingMode.HALF_UP);
            recommendations.add(new Recommendation(
                "DAILY_LIMIT", "Daily spending limit",
                "To last " + daysUntilPayday + " days until payday, keep daily spending under "
                + dailyLimit + " " + currency + " per day.",
                dailyLimit, "INFO"));
        }

        return recommendations;
    }

    public List<Recommendation> savingsStrategies(BigDecimal availableBalance, BigDecimal monthlyIncome) {
        List<Recommendation> strategies = new ArrayList<>();
        if (monthlyIncome.compareTo(BigDecimal.ZERO) > 0) {
            strategies.add(new Recommendation(
                "FIXED_MONTHLY", "Fixed monthly savings",
                "Save 10% (" + monthlyIncome.multiply(BigDecimal.valueOf(0.10)).setScale(2, RoundingMode.HALF_UP)
                + ") automatically right after salary arrives.",
                monthlyIncome.multiply(BigDecimal.valueOf(0.10)).setScale(2, RoundingMode.HALF_UP), "INFO"));
            if (availableBalance.compareTo(BigDecimal.ZERO) > 0) {
                BigDecimal weekly = availableBalance.divide(BigDecimal.valueOf(4), 2, RoundingMode.HALF_UP);
                strategies.add(new Recommendation(
                    "WEEKLY", "Weekly savings",
                    "Set aside " + weekly + " per week from your remaining balance.",
                    weekly, "INFO"));
                BigDecimal daily = availableBalance.divide(BigDecimal.valueOf(30), 2, RoundingMode.HALF_UP);
                strategies.add(new Recommendation(
                    "DAILY", "Daily savings",
                    "Set aside " + daily + " daily toward your emergency fund.",
                    daily, "INFO"));
            }
        }
        return strategies;
    }

    private Map<String, BigDecimal> groupByCategory(List<Expense> expenses) {
        return expenses.stream().collect(Collectors.groupingBy(
            e -> e.getCategory() == null ? "Other" : e.getCategory().getName(),
            Collectors.reducing(BigDecimal.ZERO, Expense::getAmount, BigDecimal::add)));
    }
}
