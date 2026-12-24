package com.salarywise.integration;

import static org.assertj.core.api.Assertions.assertThat;

import com.salarywise.ai.forecasting.ForecastResult;
import com.salarywise.ai.forecasting.ForecastingService;
import com.salarywise.notification.scheduler.FinancialAnalysisScheduleRepository;
import com.salarywise.notification.scheduler.ScheduledFinancialAnalysisService;
import com.salarywise.user.User;
import com.salarywise.user.UserProvisioningService;
import com.salarywise.user.UserRepository;
import com.salarywise.user.UserService;
import java.math.BigDecimal;
import java.time.Instant;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

/**
 * Verifies the rolling 10-day eligibility logic: a user analyzed recently must
 * not be processed again, and lastAnalysisAt is advanced after a successful run.
 */
@SpringBootTest
@ActiveProfiles("test")
class TenDayAnalysisIntegrationTest {

    @Autowired ScheduledFinancialAnalysisService scheduledService;
    @Autowired FinancialAnalysisScheduleRepository scheduleRepository;
    @Autowired UserService userService;
    @Autowired UserProvisioningService provisioning;
    @Autowired UserRepository userRepository;
    @Autowired ForecastingService forecastingService;

    @Test
    void userIsNotReanalyzedWithinTenDays() {
        User user = userService.register("schedule@example.com", "schedule@example.com", "secret123");
        provisioning.provision(user);

        var schedule = scheduleRepository.findByUserId(user.getId()).orElseThrow();
        // First run processes the user
        boolean first = scheduledService.processOne(schedule.getId());
        assertThat(first).isTrue();

        var afterFirst = scheduleRepository.findByUserId(user.getId()).orElseThrow();
        assertThat(afterFirst.getLastAnalysisAt()).isNotNull();

        // Immediate second run must be skipped (rolling 10-day window)
        boolean second = scheduledService.processOne(schedule.getId());
        assertThat(second).isFalse();
    }

    @Test
    void forecastComputesPredictedBalanceWithBigDecimals() {
        User user = userService.register("forecast@example.com", "forecast@example.com", "secret123");
        provisioning.provision(user);

        Instant start = Instant.now().minusSeconds(5 * 86400);
        Instant end = Instant.now();
        ForecastResult result = forecastingService.forecast(user.getId(),
            new BigDecimal("1000.00"), new BigDecimal("50.00"), start, end);

        assertThat(result.averageWeeklySpending()).isEqualByComparingTo(new BigDecimal("350.00"));
        assertThat(result.predictedExpenses()).isNotNull();
        assertThat(result.confidence()).isBetween(0.0, 1.0);
        // No floating point artifacts: scale is fixed at 2
        assertThat(result.predictedEndBalance().scale()).isLessThanOrEqualTo(2);
    }
}
