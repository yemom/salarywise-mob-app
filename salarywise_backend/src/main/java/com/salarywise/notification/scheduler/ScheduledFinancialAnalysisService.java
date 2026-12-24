package com.salarywise.notification.scheduler;

import com.salarywise.ai.anomaly.AnomalyDetectionService;
import com.salarywise.ai.forecasting.ForecastResult;
import com.salarywise.ai.forecasting.ForecastingService;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeService;
import com.salarywise.notification.engine.FinancialNotificationEngine;
import com.salarywise.notification.scheduler.FinancialAnalysisSchedule.ScheduleStatus;
import com.salarywise.savings.SavingsService;
import com.salarywise.user.User;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.List;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Automatic per-user financial analysis every rolling 10 days.
 *
 * <p>The cron merely triggers a sweep; actual eligibility is decided per user
 * from {@code lastAnalysisAt}. Each user's work runs in its own transaction
 * with a pessimistic row lock, so multiple instances cannot double-process a
 * user. Failures are logged, the schedule is marked FAILED, and the user is
 * retried on the next sweep (lastAnalysisAt is not advanced on failure).
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ScheduledFinancialAnalysisService {

    private static final int BATCH_SIZE = 50;
    private static final int MAX_RETRIES = 3;

    private final FinancialAnalysisScheduleRepository scheduleRepository;
    private final FinancialNotificationEngine notificationEngine;
    private final IncomeService incomeService;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;
    private final ForecastingService forecastingService;
    private final AnomalyDetectionService anomalyDetectionService;
    private final com.salarywise.ai.analysis.FinancialAnalysisRepository analysisRepository;
    private final com.salarywise.ai.analysis.FinancialAnalysisService financialAnalysisService;
    private final PlatformTransactionManager transactionManager;

    /** Runs at 08:00 every 10 calendar days - eligibility is re-checked per user. */
    @Scheduled(cron = "0 0 8 */10 * *", zone = "Africa/Addis_Ababa")
    public void sweep() {
        log.info("Scheduled 10-day financial analysis sweep started");
        processEligibleUsers();
    }

    /** Entry point also used by tests and the manual admin trigger. */
    public int processEligibleUsers() {
        Instant cutoff = Instant.now().minus(10, ChronoUnit.DAYS);
        int processed = 0;
        int page = 0;
        Page<FinancialAnalysisSchedule> batch;
        do {
            batch = scheduleRepository.findEligible(cutoff, PageRequest.of(page, BATCH_SIZE));
            for (FinancialAnalysisSchedule schedule : batch.getContent()) {
                if (processOne(schedule.getId())) {
                    processed++;
                }
            }
            page++;
        } while (batch.hasNext());
        log.info("10-day analysis sweep complete: {} users processed", processed);
        return processed;
    }

    /**
     * Process a single user with a pessimistic lock in its own transaction.
     *
     * @return true if analyzed, false if skipped/failed
     */
    public boolean processOne(Long scheduleId) {
        TransactionTemplate template = new TransactionTemplate(transactionManager);
        template.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
        for (int attempt = 1; attempt <= MAX_RETRIES; attempt++) {
            try {
                Boolean result = template.execute(status -> analyzeLocked(scheduleId));
                if (Boolean.TRUE.equals(result)) {
                    return true;
                }
                if (Boolean.FALSE.equals(result)) {
                    return false; // Already analyzed within interval or schedule not found
                }
            } catch (Exception e) {
                log.error("10-day analysis failed for schedule {} (attempt {}/{}): {}",
                    scheduleId, attempt, MAX_RETRIES, e.getMessage());
            }
        }
        // Mark failed so it's visible, but keep lastAnalysisAt so it retries.
        try {
            template.execute(status -> {
                scheduleRepository.findById(scheduleId).ifPresent(s -> {
                    s.setStatus(ScheduleStatus.FAILED);
                    s.setUpdatedAt(Instant.now());
                    scheduleRepository.save(s);
                });
                return null;
            });
        } catch (Exception ignored) {}
        return false;
    }

    private Boolean analyzeLocked(Long scheduleId) {
        FinancialAnalysisSchedule schedule = scheduleRepository.findByIdForUpdate(scheduleId)
            .orElse(null);
        if (schedule == null) return false;

        Instant cutoff = Instant.now().minus(schedule.getIntervalDays(), ChronoUnit.DAYS);
        if (schedule.getLastAnalysisAt() != null && schedule.getLastAnalysisAt().isAfter(cutoff)) {
            return false; // another instance already processed this user
        }

        User user = schedule.getUser();
        LocalDate periodEnd = LocalDate.now(ZoneOffset.UTC);
        LocalDate periodStart = periodEnd.minusDays(schedule.getIntervalDays() - 1);
        Instant start = periodStart.atStartOfDay().toInstant(ZoneOffset.UTC);
        Instant end = periodEnd.atTime(23, 59, 59).toInstant(ZoneOffset.UTC);

        // ---- Read real records ----
        BigDecimal totalIncome = incomeService.totalIncome(user.getId(), start, end);
        BigDecimal totalExpenses = expenseService.totalExpenses(user.getId(), start, end);
        BigDecimal totalSavings = savingsService.totalSavings(user.getId(), start, end);
        BigDecimal availableBalance = totalIncome.subtract(totalExpenses).subtract(totalSavings);

        // ---- Compare with the preceding 10-day period ----
        Instant prevEnd = start.minusSeconds(1);
        Instant prevStart = start.minus(schedule.getIntervalDays(), ChronoUnit.DAYS);
        BigDecimal previousExpenses = expenseService.totalExpenses(user.getId(), prevStart, prevEnd);

        long observedDays = Math.max(1, ChronoUnit.DAYS.between(start, end) + 1);
        BigDecimal avgDaily = totalExpenses.divide(BigDecimal.valueOf(observedDays), 2, RoundingMode.HALF_UP);

        // ---- Detect anomalies ----
        List<AnomalyDetectionService.Anomaly> anomalies =
            anomalyDetectionService.detect(user.getId(), start, end, 2.0);

        // ---- Update forecast ----
        ForecastResult forecast = forecastingService.forecast(user.getId(), availableBalance,
            avgDaily, start, end);

        // ---- Generate notifications first (they read the current records) ----
        int generated = notificationEngine.evaluateAll(user);
        notificationEngine.evaluatePositiveFeedback(user, start, end, previousExpenses, totalExpenses);

        // ---- Build the 10-day report ----
        String summary = buildReport(user, totalIncome, totalExpenses, previousExpenses,
            avgDaily, forecast, anomalies);

        // ---- Save analysis ----
        financialAnalysisService.runAnalysis(user.getId(), start, end);

        // ---- Notify that analysis is ready ----
        notificationEngine.notifyAnalysisComplete(user, summary);

        // ---- Update schedule ----
        schedule.setLastAnalysisAt(Instant.now());
        schedule.setNextAnalysisAt(Instant.now().plus(schedule.getIntervalDays(), ChronoUnit.DAYS));
        schedule.setStatus(ScheduleStatus.ACTIVE);
        schedule.setUpdatedAt(Instant.now());
        scheduleRepository.save(schedule);

        log.info("10-day analysis complete for user {}: {} notifications", user.getId(), generated);
        return true;
    }

    private String buildReport(User user, BigDecimal income, BigDecimal expenses,
            BigDecimal previousExpenses, BigDecimal avgDaily, ForecastResult forecast,
            List<AnomalyDetectionService.Anomaly> anomalies) {
        StringBuilder sb = new StringBuilder();
        sb.append("Income: ").append(income).append(" ").append(user.getCurrency()).append(". ");
        sb.append("Expenses during the last 10 days: ").append(expenses).append(". ");
        sb.append("Previous 10-day expenses: ").append(previousExpenses).append(". ");
        if (previousExpenses.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal change = expenses.subtract(previousExpenses)
                .divide(previousExpenses, 4, RoundingMode.HALF_UP)
                .multiply(BigDecimal.valueOf(100));
            sb.append("Spending ").append(change.signum() >= 0 ? "increased" : "decreased")
                .append(" by ").append(change.abs().setScale(0, RoundingMode.HALF_UP)).append("%. ");
        }
        sb.append("Average daily spending: ").append(avgDaily).append(". ");
        sb.append("Predicted end balance: ").append(forecast.predictedEndBalance()).append(". ");
        if (forecast.predictedDepletionDate() != null) {
            sb.append("Estimated salary depletion date: ").append(forecast.predictedDepletionDate()).append(". ");
        }
        if (!anomalies.isEmpty()) {
            sb.append("Unusual spending detected in: ")
                .append(anomalies.stream().map(AnomalyDetectionService.Anomaly::category)
                    .distinct().reduce((a, b) -> a + ", " + b).orElse(""))
                .append(". ");
        }
        return sb.toString();
    }

    /** Creates a schedule row for a new user (called on registration). */
    @Transactional
    public FinancialAnalysisSchedule createForUser(User user) {
        return scheduleRepository.findByUserId(user.getId()).orElseGet(() -> {
            FinancialAnalysisSchedule schedule = new FinancialAnalysisSchedule();
            schedule.setUser(user);
            schedule.setIntervalDays(10);
            schedule.setStatus(ScheduleStatus.ACTIVE);
            schedule.setNextAnalysisAt(Instant.now().plus(10, ChronoUnit.DAYS));
            return scheduleRepository.save(schedule);
        });
    }
}
