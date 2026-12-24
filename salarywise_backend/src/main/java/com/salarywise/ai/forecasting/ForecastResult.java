package com.salarywise.ai.forecasting;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Result of a salary forecast. {@code confidence} reflects how much historical
 * data was available (0..1).
 */
public record ForecastResult(
        BigDecimal averageDailySpending,
        BigDecimal averageWeeklySpending,
        BigDecimal predictedExpenses,
        BigDecimal predictedEndBalance,
        LocalDate predictedDepletionDate,
        BigDecimal remainingDays,
        Double confidence) {}
