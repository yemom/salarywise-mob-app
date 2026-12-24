package com.salarywise.notification.engine;

import com.salarywise.ai.analysis.SalaryPeriodHelper;
import com.salarywise.ai.anomaly.AnomalyDetectionService;
import com.salarywise.budget.Budget;
import com.salarywise.budget.BudgetRepository;
import com.salarywise.expense.Expense;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeService;
import com.salarywise.notification.Notification;
import com.salarywise.notification.NotificationPreference;
import com.salarywise.notification.NotificationPreferenceRepository;
import com.salarywise.notification.NotificationRepository;
import com.salarywise.notification.service.NotificationService;
import com.salarywise.savings.SavingsService;
import com.salarywise.user.User;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The intelligent notification decision engine.
 *
 * <p>Evaluates real financial records against a set of rules, then asks
 * {@link NotificationService} to persist and deliver a notification only when a
 * rule fires AND deduplication/cooldown allows it. No notification is produced
 * from insufficient data.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class FinancialNotificationEngine {

    private final NotificationService notificationService;
    private final NotificationPreferenceRepository preferenceRepository;
    private final NotificationRepository notificationRepository;
    private final IncomeService incomeService;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;
    private final BudgetRepository budgetRepository;
    private final AnomalyDetectionService anomalyDetectionService;

    // ------------------------------------------------------------------
    // Entry point: evaluate all rules for a user
    // ------------------------------------------------------------------
    @Transactional
    public int evaluateAll(User user) {
        NotificationPreference prefs = getOrCreatePreferences(user);
        Instant now = Instant.now();
        LocalDate today = now.atOffset(ZoneOffset.UTC).toLocalDate();
        SalaryPeriodHelper.SalaryPeriod period =
            SalaryPeriodHelper.activePeriod(today, user.getSalaryPaymentDate());
        Instant cycleStart = period.startInstant();
        Instant cycleEnd = period.endInstant().isBefore(now) ? period.endInstant() : now;

        int count = 0;
        // Critical 10% remaining income alert is always evaluated by default
        count += evaluateCriticalLowBalance10Percent(user, period, cycleStart, cycleEnd);

        if (Boolean.TRUE.equals(prefs.getSpendingAlerts())) {
            count += evaluateSpendingThresholds(user, prefs, period, cycleStart, cycleEnd, today);
            count += evaluateCategoryBudgets(user, period.startDate(), today, cycleStart, cycleEnd);
            count += evaluateAnomalies(user, cycleStart, cycleEnd, today);
        }
        if (Boolean.TRUE.equals(prefs.getForecastAlerts())) {
            count += evaluateSalaryDepletion(user, period, cycleStart, cycleEnd, today);
        }
        if (Boolean.TRUE.equals(prefs.getSavingsAlerts())) {
            count += evaluateSavings(user, cycleStart, cycleEnd, period.startDate());
        }
        return count;
    }

    // ------------------------------------------------------------------
    // Mandatory Rule: Critical 10% Remaining Income Alert + Recovery
    // ------------------------------------------------------------------
    private int evaluateCriticalLowBalance10Percent(User user, SalaryPeriodHelper.SalaryPeriod period,
            Instant cycleStart, Instant cycleEnd) {
        BigDecimal confirmedIncome = incomeService.totalIncome(user.getId(), cycleStart, cycleEnd);
        if (confirmedIncome.compareTo(BigDecimal.ZERO) <= 0) {
            return 0; // Never divide by zero or warn with zero confirmed income
        }

        BigDecimal expenses = expenseService.totalExpenses(user.getId(), cycleStart, cycleEnd);
        BigDecimal netSavings = savingsService.totalSavings(user.getId(), cycleStart, cycleEnd);
        BigDecimal spendableBalance = confirmedIncome.subtract(expenses).subtract(netSavings);
        BigDecimal criticalThreshold = confirmedIncome.multiply(BigDecimal.valueOf(0.10))
            .setScale(2, RoundingMode.HALF_UP);

        String dedupKey = "LOW_BALANCE_10_PERCENT_" + user.getId() + "_" + period.periodId();

        if (spendableBalance.compareTo(criticalThreshold) <= 0) {
            // Suppress duplicate alerts while the same critical condition remains active
            if (!notificationRepository.findByUserIdAndDeduplicationKey(user.getId(), dedupKey).isEmpty()) {
                return 0;
            }
            BigDecimal remainingPct = spendableBalance.max(BigDecimal.ZERO)
                .divide(confirmedIncome, 4, RoundingMode.HALF_UP)
                .multiply(BigDecimal.valueOf(100))
                .setScale(2, RoundingMode.HALF_UP);
            String currency = user.getCurrency() == null ? "ETB" : user.getCurrency();
            String message = "You have only " + spendableBalance + " " + currency
                + " remaining (" + remainingPct + "% of your " + confirmedIncome + " " + currency
                + " confirmed income; critical threshold is " + criticalThreshold + " " + currency
                + "). Stop unnecessary purchases and reserve your remaining money for essential expenses "
                + "until your next salary payment.";

            return notify(user, Notification.NotificationType.SPENDING_THRESHOLD,
                Notification.Priority.CRITICAL,
                "CRITICAL: Your Salary Is Almost Finished!",
                message,
                dedupKey, null, null, spendableBalance, criticalThreshold, currency);
        } else {
            // Recovery condition: balance rose above the 10% threshold.
            // Mark any active unrecovered key as recovered so future crossings can alert again.
            List<Notification> active = notificationRepository
                .findByUserIdAndDeduplicationKey(user.getId(), dedupKey);
            if (!active.isEmpty()) {
                String recoveredSuffix = ":RECOVERED:" + Instant.now().toEpochMilli();
                for (Notification n : active) {
                    n.setDeduplicationKey(dedupKey + recoveredSuffix);
                }
                notificationRepository.saveAll(active);
            }
            return 0;
        }
    }

    // ------------------------------------------------------------------
    // Rule 1: Spending thresholds (70/85/95% of confirmed income / budget base)
    // ------------------------------------------------------------------
    private int evaluateSpendingThresholds(User user, NotificationPreference prefs,
            SalaryPeriodHelper.SalaryPeriod period, Instant cycleStart, Instant cycleEnd, LocalDate today) {
        BigDecimal income = incomeService.totalIncome(user.getId(), cycleStart, cycleEnd);
        BigDecimal expenses = expenseService.totalExpenses(user.getId(), cycleStart, cycleEnd);
        BigDecimal netSavings = savingsService.totalSavings(user.getId(), cycleStart, cycleEnd);

        BigDecimal budgetBase = income.compareTo(BigDecimal.ZERO) > 0 ? income : user.getSalaryAmount();
        if (budgetBase == null || budgetBase.compareTo(BigDecimal.ZERO) <= 0
                || expenses.compareTo(BigDecimal.ZERO) <= 0) {
            return 0;
        }

        BigDecimal utilization = expenses.divide(budgetBase, 4, RoundingMode.HALF_UP)
            .multiply(BigDecimal.valueOf(100));
        BigDecimal remaining = budgetBase.subtract(expenses).subtract(netSavings).max(BigDecimal.ZERO);

        int warning = prefs.getWarningThreshold() == null ? 70 : prefs.getWarningThreshold();
        int critical = prefs.getCriticalThreshold() == null ? 95 : prefs.getCriticalThreshold();
        String currency = user.getCurrency() == null ? "ETB" : user.getCurrency();

        int count = 0;
        if (utilization.compareTo(BigDecimal.valueOf(critical)) >= 0) {
            count += notify(user, Notification.NotificationType.SPENDING_THRESHOLD,
                Notification.Priority.CRITICAL,
                "Critical: budget almost exhausted",
                "You have spent " + utilization.setScale(0, RoundingMode.HALF_UP) + "% ("
                    + expenses + " of " + budgetBase + " " + currency + ") of your cycle budget. "
                    + "Remaining spendable balance: " + remaining + " " + currency
                    + ". Avoid non-essential spending.",
                "SPENDING_THRESHOLD:" + critical + ":" + period.periodId(),
                null, null, expenses, budgetBase, currency);
        } else if (utilization.compareTo(BigDecimal.valueOf(85)) >= 0 && warning < 85) {
            count += notify(user, Notification.NotificationType.SPENDING_THRESHOLD,
                Notification.Priority.HIGH,
                "High spending: " + utilization.setScale(0, RoundingMode.HALF_UP) + "% used",
                "Your spending has reached " + utilization.setScale(0, RoundingMode.HALF_UP)
                    + "% (" + expenses + " of " + budgetBase + " " + currency
                    + "). Consider reducing non-essential expenses. Remaining: "
                    + remaining + " " + currency + ".",
                "SPENDING_THRESHOLD:85:" + period.periodId(),
                null, null, expenses, budgetBase, currency);
        } else if (utilization.compareTo(BigDecimal.valueOf(warning)) >= 0) {
            count += notify(user, Notification.NotificationType.SPENDING_THRESHOLD,
                Notification.Priority.WARNING,
                "Spending at " + utilization.setScale(0, RoundingMode.HALF_UP) + "%",
                "You have spent " + utilization.setScale(0, RoundingMode.HALF_UP)
                    + "% of your cycle budget (" + expenses + " of " + budgetBase + " " + currency
                    + "). Remaining: " + remaining + " " + currency + ".",
                "SPENDING_THRESHOLD:" + warning + ":" + period.periodId(),
                null, null, expenses, budgetBase, currency);
        }
        return count;
    }

    // ------------------------------------------------------------------
    // Rule 2: Category budgets
    // ------------------------------------------------------------------
    private int evaluateCategoryBudgets(User user, LocalDate cycleStartDate, LocalDate today,
            Instant cycleStart, Instant cycleEnd) {
        List<Budget> budgets = budgetRepository
            .findByUserIdAndPeriodStartLessThanEqualAndPeriodEndGreaterThanEqualOrderByPeriodStartAsc(
                user.getId(), today, cycleStartDate);
        int count = 0;
        String currency = user.getCurrency() == null ? "ETB" : user.getCurrency();
        for (Budget budget : budgets) {
            if (budget.getAllocatedAmount().compareTo(BigDecimal.ZERO) <= 0) continue;
            Instant bStart = budget.getPeriodStart().atStartOfDay().toInstant(ZoneOffset.UTC);
            Instant bEnd = budget.getPeriodEnd().atTime(23, 59, 59).toInstant(ZoneOffset.UTC);
            if (bEnd.isAfter(cycleEnd)) bEnd = cycleEnd;

            BigDecimal spent;
            if (budget.getCategory() != null) {
                spent = expenseService.totalExpensesByCategory(user.getId(),
                    budget.getCategory().getId(), bStart, bEnd);
            } else {
                spent = expenseService.getByUserAndDateRange(user.getId(), bStart, bEnd).stream()
                    .filter(e -> e.getCategory() != null
                        && e.getCategory().getName().equalsIgnoreCase(budget.getCategoryName()))
                    .map(Expense::getAmount)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
            }
            BigDecimal utilization = spent.divide(budget.getAllocatedAmount(), 4, RoundingMode.HALF_UP)
                .multiply(BigDecimal.valueOf(100));
            if (utilization.compareTo(BigDecimal.valueOf(90)) >= 0) {
                count += notify(user, Notification.NotificationType.CATEGORY_BUDGET,
                    utilization.compareTo(BigDecimal.valueOf(100)) >= 0
                        ? Notification.Priority.HIGH : Notification.Priority.WARNING,
                    "Category budget: " + budget.getCategoryName(),
                    "You have used " + utilization.setScale(0, RoundingMode.HALF_UP) + "% of your "
                        + budget.getCategoryName() + " budget (" + spent + " of "
                        + budget.getAllocatedAmount() + " " + currency
                        + "). Consider controlling additional expenses until your next salary.",
                    "CATEGORY_BUDGET:" + budget.getCategoryName() + ":" + budget.getPeriodStart(),
                    budget.getCategoryName(), null, spent, budget.getAllocatedAmount(),
                    currency);
            }
        }
        return count;
    }

    // ------------------------------------------------------------------
    // Rule 3: Unusual spending (anomaly detection)
    // ------------------------------------------------------------------
    private int evaluateAnomalies(User user, Instant cycleStart, Instant cycleEnd, LocalDate today) {
        Double sensitivity = 2.0;
        List<AnomalyDetectionService.Anomaly> anomalies =
            anomalyDetectionService.detect(user.getId(), cycleStart, cycleEnd, sensitivity);
        int count = 0;
        for (AnomalyDetectionService.Anomaly anomaly : anomalies) {
            count += notify(user, Notification.NotificationType.SPENDING_ANOMALY,
                "HIGH".equals(anomaly.severity()) ? Notification.Priority.HIGH : Notification.Priority.WARNING,
                "Unusual spending detected",
                anomaly.message(),
                "ANOMALY:" + anomaly.category() + ":" + today,
                anomaly.category(), null, anomaly.actualAmount(), anomaly.expectedAmount(),
                user.getCurrency());
        }
        return count;
    }

    // ------------------------------------------------------------------
    // Rule 4: Salary depletion forecast
    // ------------------------------------------------------------------
    private int evaluateSalaryDepletion(User user, SalaryPeriodHelper.SalaryPeriod period,
            Instant cycleStart, Instant cycleEnd, LocalDate today) {
        BigDecimal income = incomeService.totalIncome(user.getId(), cycleStart, cycleEnd);
        BigDecimal expenses = expenseService.totalExpenses(user.getId(), cycleStart, cycleEnd);
        BigDecimal savings = savingsService.totalSavings(user.getId(), cycleStart, cycleEnd);
        BigDecimal balance = income.subtract(expenses).subtract(savings);

        if (income.compareTo(BigDecimal.ZERO) == 0 && expenses.compareTo(BigDecimal.ZERO) == 0) {
            return 0;
        }
        String currency = user.getCurrency() == null ? "ETB" : user.getCurrency();
        if (balance.compareTo(BigDecimal.ZERO) <= 0) {
            return notify(user, Notification.NotificationType.SALARY_DEPLETION,
                Notification.Priority.CRITICAL,
                "Your balance is exhausted",
                "Your available balance is " + balance + " " + currency
                    + ". Your next salary is expected on day " + user.getSalaryPaymentDate()
                    + ". Avoid further non-essential spending.",
                "DEPLETION:ZERO:" + period.periodId(), null, null,
                balance, BigDecimal.ZERO, currency);
        }
        long observedDays = Math.max(1, ChronoUnit.DAYS.between(period.startDate(), today) + 1);
        BigDecimal avgDaily = expenses.divide(BigDecimal.valueOf(observedDays), 2, RoundingMode.HALF_UP);
        long daysUntilSalary = SalaryPeriodHelper.daysUntilNextSalary(today, user.getSalaryPaymentDate());

        if (avgDaily.compareTo(BigDecimal.ZERO) <= 0) {
            return 0;
        }
        long lastsDays = balance.divide(avgDaily, 0, RoundingMode.DOWN).longValue();
        if (lastsDays < daysUntilSalary - 1) {
            return notify(user, Notification.NotificationType.SALARY_DEPLETION,
                Notification.Priority.CRITICAL,
                "Your salary may run out early",
                "At your current spending rate (" + avgDaily + " " + currency
                    + "/day), your remaining " + balance + " " + currency
                    + " may last only " + lastsDays + " days, but your next salary is expected in "
                    + daysUntilSalary + " days. You may experience a shortage. Review upcoming expenses.",
                "DEPLETION:EARLY:" + today, null, null, balance,
                avgDaily.multiply(BigDecimal.valueOf(daysUntilSalary)), currency);
        }
        return 0;
    }

    // ------------------------------------------------------------------
    // Rule 5: Savings progress
    // ------------------------------------------------------------------
    private int evaluateSavings(User user, Instant cycleStart, Instant cycleEnd, LocalDate cycleStartDate) {
        int count = 0;
        String currency = user.getCurrency() == null ? "ETB" : user.getCurrency();
        for (com.salarywise.savings.SavingsGoal goal : savingsService.getGoals(user.getId())) {
            if (goal.getTargetAmount().compareTo(BigDecimal.ZERO) <= 0) continue;
            BigDecimal pct = goal.getCurrentAmount().divide(goal.getTargetAmount(), 4, RoundingMode.HALF_UP)
                .multiply(BigDecimal.valueOf(100));
            if (pct.compareTo(BigDecimal.valueOf(100)) >= 0) {
                count += notify(user, Notification.NotificationType.SAVINGS_PROGRESS,
                    Notification.Priority.SUCCESS,
                    "Savings goal reached!",
                    "Congratulations! You reached your goal '" + goal.getTitle() + "' ("
                        + goal.getTargetAmount() + " " + currency + ").",
                    "SAVINGS_GOAL_REACHED:" + goal.getId(), null, null,
                    goal.getCurrentAmount(), goal.getTargetAmount(), currency);
            } else if (pct.compareTo(BigDecimal.valueOf(50)) >= 0) {
                count += notify(user, Notification.NotificationType.SAVINGS_PROGRESS,
                    Notification.Priority.SUCCESS,
                    "Halfway to your savings goal",
                    "You have saved " + goal.getCurrentAmount() + " of "
                        + goal.getTargetAmount() + " " + currency
                        + " toward '" + goal.getTitle() + "'.",
                    "SAVINGS_GOAL_50:" + goal.getId(), null, null,
                    goal.getCurrentAmount(), goal.getTargetAmount(), currency);
            }
        }

        BigDecimal monthlySaved = savingsService.totalSavings(user.getId(), cycleStart, cycleEnd);
        BigDecimal target = user.getMonthlySavingsTarget();
        if (target != null && target.compareTo(BigDecimal.ZERO) > 0
            && monthlySaved.compareTo(target) < 0) {
            count += notify(user, Notification.NotificationType.SAVINGS_TARGET_MISSED,
                Notification.Priority.INFO,
                "Monthly savings target not reached",
                "You have saved " + monthlySaved + " of your " + target + " "
                    + currency + " monthly savings target.",
                "SAVINGS_TARGET_GAP:" + cycleStartDate, null, null,
                monthlySaved, target, currency);
        }
        return count;
    }

    // ------------------------------------------------------------------
    // Rule 6: Positive financial feedback
    // ------------------------------------------------------------------
    @Transactional
    public int evaluatePositiveFeedback(User user, Instant periodStart, Instant periodEnd,
            BigDecimal previousPeriodExpenses, BigDecimal currentPeriodExpenses) {
        if (previousPeriodExpenses.compareTo(BigDecimal.ZERO) <= 0
            || currentPeriodExpenses.compareTo(previousPeriodExpenses) >= 0) {
            return 0;
        }
        BigDecimal reduction = previousPeriodExpenses.subtract(currentPeriodExpenses);
        BigDecimal pct = reduction.divide(previousPeriodExpenses, 4, RoundingMode.HALF_UP)
            .multiply(BigDecimal.valueOf(100));
        return notify(user, Notification.NotificationType.POSITIVE_FEEDBACK,
            Notification.Priority.SUCCESS,
            "Great job: spending down " + pct.intValue() + "%",
            "Your spending dropped from " + previousPeriodExpenses + " to "
                + currentPeriodExpenses + " " + user.getCurrency() + " ("
                + pct.intValue() + "% less). Keep it up!",
            "POSITIVE:" + periodStart + ":" + periodEnd, null, null,
            currentPeriodExpenses, previousPeriodExpenses, user.getCurrency());
    }

    // ------------------------------------------------------------------
    // Rule 7: Analysis completed notification (only when analysis succeeds)
    // ------------------------------------------------------------------
    @Transactional
    public int notifyAnalysisComplete(User user, String summary) {
        NotificationPreference prefs = getOrCreatePreferences(user);
        if (!Boolean.TRUE.equals(prefs.getAnalysisUpdates())) {
            return 0;
        }
        LocalDate today = LocalDate.now(ZoneOffset.UTC);
        return notify(user, Notification.NotificationType.ANALYSIS_COMPLETE,
            Notification.Priority.INFO,
            "Your 10-day AI financial report is ready",
            summary,
            "ANALYSIS_COMPLETE:" + today, null, null,
            null, null, user.getCurrency());
    }

    // ------------------------------------------------------------------
    // Preferences
    // ------------------------------------------------------------------
    @Transactional
    public NotificationPreference getOrCreatePreferences(User user) {
        return preferenceRepository.findByUserId(user.getId())
            .orElseGet(() -> {
                NotificationPreference p = new NotificationPreference();
                p.setUser(user);
                return preferenceRepository.save(p);
            });
    }

    @Transactional
    public NotificationPreference updatePreferences(User user, NotificationPreference updates) {
        NotificationPreference existing = getOrCreatePreferences(user);
        if (updates.getSpendingAlerts() != null) existing.setSpendingAlerts(updates.getSpendingAlerts());
        if (updates.getSavingsAlerts() != null) existing.setSavingsAlerts(updates.getSavingsAlerts());
        if (updates.getForecastAlerts() != null) existing.setForecastAlerts(updates.getForecastAlerts());
        if (updates.getDailySummary() != null) existing.setDailySummary(updates.getDailySummary());
        if (updates.getAnalysisUpdates() != null) existing.setAnalysisUpdates(updates.getAnalysisUpdates());
        if (updates.getWarningThreshold() != null) existing.setWarningThreshold(updates.getWarningThreshold());
        if (updates.getCriticalThreshold() != null) existing.setCriticalThreshold(updates.getCriticalThreshold());
        existing.setUpdatedAt(Instant.now());
        return preferenceRepository.save(existing);
    }

    private int notify(User user, Notification.NotificationType type, Notification.Priority priority,
            String title, String message, String dedupKey, String category, Long transactionId,
            BigDecimal actual, BigDecimal expected, String currency) {
        Optional<Notification> result = notificationService.createIfNotDuplicate(
            user, type, priority, title, message, dedupKey, category, transactionId,
            actual, expected, currency);
        return result.isPresent() ? 1 : 0;
    }
}
