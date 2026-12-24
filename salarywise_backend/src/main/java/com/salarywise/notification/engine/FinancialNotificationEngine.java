package com.salarywise.notification.engine;

import com.salarywise.ai.anomaly.AnomalyDetectionService;
import com.salarywise.ai.forecasting.ForecastingService;
import com.salarywise.budget.BudgetRepository;
import com.salarywise.category.ExpenseCategoryRepository;
import com.salarywise.expense.Expense;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeService;
import com.salarywise.notification.Notification;
import com.salarywise.notification.NotificationPreference;
import com.salarywise.notification.NotificationPreferenceRepository;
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
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;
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
    private final IncomeService incomeService;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;
    private final BudgetRepository budgetRepository;
    private final ExpenseCategoryRepository categoryRepository;
    private final ForecastingService forecastingService;
    private final AnomalyDetectionService anomalyDetectionService;

    // ------------------------------------------------------------------
    // Entry point: evaluate all rules for a user
    // ------------------------------------------------------------------
    @Transactional
    public int evaluateAll(User user) {
        NotificationPreference prefs = getOrCreatePreferences(user);
        Instant now = Instant.now();
        LocalDate today = now.atOffset(ZoneOffset.UTC).toLocalDate();
        Instant monthStart = today.withDayOfMonth(1).atStartOfDay().toInstant(ZoneOffset.UTC);
        Instant monthEnd = today.withDayOfMonth(today.lengthOfMonth())
            .atTime(23, 59, 59).toInstant(ZoneOffset.UTC);

        int count = 0;
        if (Boolean.TRUE.equals(prefs.getSpendingAlerts())) {
            count += evaluateSpendingThresholds(user, prefs, monthStart, now, today);
            count += evaluateCategoryBudgets(user, monthStart, now);
            count += evaluateAnomalies(user, monthStart, now);
        }
        if (Boolean.TRUE.equals(prefs.getForecastAlerts())) {
            count += evaluateSalaryDepletion(user, monthStart, now, today);
        }
        if (Boolean.TRUE.equals(prefs.getSavingsAlerts())) {
            count += evaluateSavings(user, monthStart, now);
        }
        return count;
    }

    // ------------------------------------------------------------------
    // Rule 1: Spending thresholds (70/85/95% of available budget)
    // ------------------------------------------------------------------
    private int evaluateSpendingThresholds(User user, NotificationPreference prefs,
            Instant monthStart, Instant now, LocalDate today) {
        BigDecimal income = incomeService.totalIncome(user.getId(), monthStart, now);
        BigDecimal expenses = expenseService.totalExpenses(user.getId(), monthStart, now);
        BigDecimal savings = savingsService.totalSavings(user.getId(), monthStart, now);
        // Budget base: income (if any), else user's configured salary
        BigDecimal budgetBase = income.compareTo(BigDecimal.ZERO) > 0 ? income : user.getSalaryAmount();
        if (budgetBase.compareTo(BigDecimal.ZERO) <= 0 || expenses.compareTo(BigDecimal.ZERO) <= 0) {
            return 0;
        }
        BigDecimal consumed = expenses.add(savings);
        BigDecimal utilization = consumed.divide(budgetBase, 4, RoundingMode.HALF_UP)
            .multiply(BigDecimal.valueOf(100));
        BigDecimal remaining = budgetBase.subtract(consumed).max(BigDecimal.ZERO);

        int warning = prefs.getWarningThreshold();
        int critical = prefs.getCriticalThreshold();

        int count = 0;
        if (utilization.compareTo(BigDecimal.valueOf(critical)) >= 0) {
            count += notify(user, Notification.NotificationType.SPENDING_THRESHOLD,
                Notification.Priority.CRITICAL,
                "Critical: budget almost exhausted",
                "Critical warning! Only " + percent(100 - utilization.intValue())
                    + "% of your monthly budget remains (" + remaining + " " + user.getCurrency()
                    + "). Avoid non-essential spending.",
                "SPENDING_THRESHOLD:" + critical + ":" + today.getYear() + "-" + today.getMonthValue(),
                null, null, consumed, budgetBase, user.getCurrency());
        } else if (utilization.compareTo(BigDecimal.valueOf(85)) >= 0) {
            count += notify(user, Notification.NotificationType.SPENDING_THRESHOLD,
                Notification.Priority.HIGH,
                "High spending: 85% used",
                "Your monthly spending has reached 85%. Consider reducing non-essential expenses. Remaining: "
                    + remaining + " " + user.getCurrency() + ".",
                "SPENDING_THRESHOLD:85:" + today.getYear() + "-" + today.getMonthValue(),
                null, null, consumed, budgetBase, user.getCurrency());
        } else if (utilization.compareTo(BigDecimal.valueOf(warning)) >= 0) {
            count += notify(user, Notification.NotificationType.SPENDING_THRESHOLD,
                Notification.Priority.WARNING,
                "Spending at " + warning + "%",
                "You have spent " + warning + "% of your monthly budget. Your remaining budget is "
                    + remaining + " " + user.getCurrency() + ".",
                "SPENDING_THRESHOLD:" + warning + ":" + today.getYear() + "-" + today.getMonthValue(),
                null, null, consumed, budgetBase, user.getCurrency());
        }
        return count;
    }

    // ------------------------------------------------------------------
    // Rule 2: Category budgets
    // ------------------------------------------------------------------
    private int evaluateCategoryBudgets(User user, Instant monthStart, Instant now) {
        List<com.salarywise.budget.Budget> budgets = budgetRepository
            .findByUserIdAndPeriodStartBetweenOrderByPeriodStartAsc(user.getId(),
                monthStart.atOffset(ZoneOffset.UTC).toLocalDate(),
                now.atOffset(ZoneOffset.UTC).toLocalDate());
        int count = 0;
        for (com.salarywise.budget.Budget budget : budgets) {
            if (budget.getAllocatedAmount().compareTo(BigDecimal.ZERO) <= 0) continue;
            BigDecimal spent;
            if (budget.getCategory() != null) {
                spent = expenseService.totalExpensesByCategory(user.getId(),
                    budget.getCategory().getId(), monthStart, now);
            } else {
                // Budget without a category link: match by category name
                spent = expenseService.getByUserAndDateRange(user.getId(), monthStart, now).stream()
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
                    "You have used " + utilization.intValue() + "% of your "
                        + budget.getCategoryName() + " budget (" + spent + " of "
                        + budget.getAllocatedAmount() + " " + user.getCurrency()
                        + "). Consider controlling additional expenses until your next salary.",
                    "CATEGORY_BUDGET:" + budget.getCategoryName() + ":" + budget.getPeriodStart(),
                    budget.getCategoryName(), null, spent, budget.getAllocatedAmount(),
                    user.getCurrency());
            }
        }
        return count;
    }

    // ------------------------------------------------------------------
    // Rule 3: Unusual spending (anomaly detection)
    // ------------------------------------------------------------------
    private int evaluateAnomalies(User user, Instant monthStart, Instant now) {
        Double sensitivity = 2.0;
        List<AnomalyDetectionService.Anomaly> anomalies =
            anomalyDetectionService.detect(user.getId(), monthStart, now, sensitivity);
        int count = 0;
        for (AnomalyDetectionService.Anomaly anomaly : anomalies) {
            count += notify(user, Notification.NotificationType.SPENDING_ANOMALY,
                Notification.Priority.WARNING,
                "Unusual spending detected",
                anomaly.message(),
                "ANOMALY:" + anomaly.category() + ":" + LocalDate.now(),
                anomaly.category(), null, anomaly.actualAmount(), anomaly.expectedAmount(),
                user.getCurrency());
        }
        return count;
    }

    // ------------------------------------------------------------------
    // Rule 4: Salary depletion forecast
    // ------------------------------------------------------------------
    private int evaluateSalaryDepletion(User user, Instant monthStart, Instant now, LocalDate today) {
        BigDecimal income = incomeService.totalIncome(user.getId(), monthStart, now);
        BigDecimal expenses = expenseService.totalExpenses(user.getId(), monthStart, now);
        BigDecimal savings = savingsService.totalSavings(user.getId(), monthStart, now);
        BigDecimal balance = income.subtract(expenses).subtract(savings);
        // Insufficient data: never warn a user who has no financial activity yet.
        if (income.compareTo(BigDecimal.ZERO) == 0 && expenses.compareTo(BigDecimal.ZERO) == 0) {
            return 0;
        }
        if (balance.compareTo(BigDecimal.ZERO) <= 0) {
            return notify(user, Notification.NotificationType.SALARY_DEPLETION,
                Notification.Priority.CRITICAL,
                "Your balance is exhausted",
                "Your available balance is " + balance + " " + user.getCurrency()
                    + ". Your next salary is expected on day " + user.getSalaryPaymentDate()
                    + ". Avoid further non-essential spending.",
                "DEPLETION:ZERO:" + today.getYear() + "-" + today.getMonthValue(), null, null,
                balance, BigDecimal.ZERO, user.getCurrency());
        }
        long observedDays = Math.max(1, ChronoUnit.DAYS.between(monthStart, now) + 1);
        BigDecimal avgDaily = expenses.divide(BigDecimal.valueOf(observedDays), 2, RoundingMode.HALF_UP);

        // Days until next salary payment
        LocalDate nextSalary = LocalDate.of(today.getYear(), today.getMonth(),
            Math.min(user.getSalaryPaymentDate(), today.lengthOfMonth()));
        if (!nextSalary.isAfter(today)) {
            nextSalary = nextSalary.plusMonths(1);
        }
        long daysUntilSalary = ChronoUnit.DAYS.between(today, nextSalary);

        if (avgDaily.compareTo(BigDecimal.ZERO) <= 0) {
            return 0;
        }
        long lastsDays = balance.divide(avgDaily, 0, RoundingMode.DOWN).longValue();
        if (lastsDays < daysUntilSalary - 1) {
            return notify(user, Notification.NotificationType.SALARY_DEPLETION,
                Notification.Priority.CRITICAL,
                "Your salary may run out early",
                "At your current spending rate (" + avgDaily + " " + user.getCurrency()
                    + "/day), your remaining " + balance + " " + user.getCurrency()
                    + " may last only " + lastsDays + " days, but your next salary is expected in "
                    + daysUntilSalary + " days. You may experience a shortage. Review upcoming expenses.",
                "DEPLETION:EARLY:" + today, null, null, balance,
                avgDaily.multiply(BigDecimal.valueOf(daysUntilSalary)), user.getCurrency());
        }
        return 0;
    }

    // ------------------------------------------------------------------
    // Rule 5: Savings progress
    // ------------------------------------------------------------------
    private int evaluateSavings(User user, Instant monthStart, Instant now) {
        int count = 0;
        for (com.salarywise.savings.SavingsGoal goal : savingsService.getGoals(user.getId())) {
            if (goal.getTargetAmount().compareTo(BigDecimal.ZERO) <= 0) continue;
            BigDecimal pct = goal.getCurrentAmount().divide(goal.getTargetAmount(), 4, RoundingMode.HALF_UP)
                .multiply(BigDecimal.valueOf(100));
            if (pct.compareTo(BigDecimal.valueOf(100)) >= 0) {
                count += notify(user, Notification.NotificationType.SAVINGS_PROGRESS,
                    Notification.Priority.SUCCESS,
                    "Savings goal reached!",
                    "Congratulations! You reached your goal '" + goal.getTitle() + "' ("
                        + goal.getTargetAmount() + " " + user.getCurrency() + ").",
                    "SAVINGS_GOAL_REACHED:" + goal.getId(), null, null,
                    goal.getCurrentAmount(), goal.getTargetAmount(), user.getCurrency());
            } else if (pct.compareTo(BigDecimal.valueOf(50)) >= 0) {
                count += notify(user, Notification.NotificationType.SAVINGS_PROGRESS,
                    Notification.Priority.SUCCESS,
                    "Halfway to your savings goal",
                    "You have saved " + goal.getCurrentAmount() + " of "
                        + goal.getTargetAmount() + " " + user.getCurrency()
                        + " toward '" + goal.getTitle() + "'.",
                    "SAVINGS_GOAL_50:" + goal.getId(), null, null,
                    goal.getCurrentAmount(), goal.getTargetAmount(), user.getCurrency());
            }
        }

        BigDecimal monthlySaved = savingsService.totalSavings(user.getId(), monthStart, now);
        BigDecimal target = user.getMonthlySavingsTarget();
        if (target != null && target.compareTo(BigDecimal.ZERO) > 0
            && monthlySaved.compareTo(target) < 0) {
            count += notify(user, Notification.NotificationType.SAVINGS_TARGET_MISSED,
                Notification.Priority.INFO,
                "Monthly savings target not reached",
                "You have saved " + monthlySaved + " of your " + target + " "
                    + user.getCurrency() + " monthly savings target.",
                "SAVINGS_TARGET_GAP:" + monthStart, null, null,
                monthlySaved, target, user.getCurrency());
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
        return notify(user, Notification.NotificationType.ANALYSIS_COMPLETE,
            Notification.Priority.INFO,
            "Your financial analysis is ready",
            summary,
            "ANALYSIS_COMPLETE:" + LocalDate.now(), null, null,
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
        existing.setSpendingAlerts(updates.getSpendingAlerts());
        existing.setSavingsAlerts(updates.getSavingsAlerts());
        existing.setForecastAlerts(updates.getForecastAlerts());
        existing.setDailySummary(updates.getDailySummary());
        existing.setAnalysisUpdates(updates.getAnalysisUpdates());
        existing.setWarningThreshold(updates.getWarningThreshold());
        existing.setCriticalThreshold(updates.getCriticalThreshold());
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

    private String percent(int value) {
        return String.valueOf(Math.max(0, value));
    }
}
