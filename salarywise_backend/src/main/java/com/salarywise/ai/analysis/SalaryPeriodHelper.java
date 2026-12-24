package com.salarywise.ai.analysis;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;

/**
 * Shared helper for computing active salary periods and days until next payday
 * from a user's configured {@code salaryPaymentDate} (1..31).
 */
public final class SalaryPeriodHelper {

    private SalaryPeriodHelper() {}

    public record SalaryPeriod(LocalDate startDate, LocalDate endDate, Instant startInstant, Instant endInstant) {
        public String periodId() {
            return startDate.toString();
        }
    }

    /**
     * Compute the active salary cycle containing {@code today} (UTC) given {@code salaryPaymentDate} (1..31).
     */
    public static SalaryPeriod activePeriod(LocalDate today, Integer salaryPaymentDate) {
        int payDay = clampPayDay(salaryPaymentDate);
        LocalDate candidateStart = LocalDate.of(today.getYear(), today.getMonth(),
                Math.min(payDay, today.lengthOfMonth()));
        LocalDate start = candidateStart.isAfter(today)
                ? LocalDate.of(today.minusMonths(1).getYear(), today.minusMonths(1).getMonth(),
                        Math.min(payDay, today.minusMonths(1).lengthOfMonth()))
                : candidateStart;

        LocalDate nextMonth = start.plusMonths(1);
        LocalDate nextPayday = LocalDate.of(nextMonth.getYear(), nextMonth.getMonth(),
                Math.min(payDay, nextMonth.lengthOfMonth()));
        LocalDate end = nextPayday.minusDays(1);

        Instant startInstant = start.atStartOfDay().toInstant(ZoneOffset.UTC);
        Instant endInstant = end.atTime(23, 59, 59).toInstant(ZoneOffset.UTC);
        return new SalaryPeriod(start, end, startInstant, endInstant);
    }

    /**
     * Days remaining from {@code today} until the next salary payment date.
     */
    public static long daysUntilNextSalary(LocalDate today, Integer salaryPaymentDate) {
        int payDay = clampPayDay(salaryPaymentDate);
        LocalDate next = LocalDate.of(today.getYear(), today.getMonth(),
                Math.min(payDay, today.lengthOfMonth()));
        if (!next.isAfter(today)) {
            LocalDate followingMonth = today.plusMonths(1);
            next = LocalDate.of(followingMonth.getYear(), followingMonth.getMonth(),
                    Math.min(payDay, followingMonth.lengthOfMonth()));
        }
        return ChronoUnit.DAYS.between(today, next);
    }

    private static int clampPayDay(Integer salaryPaymentDate) {
        if (salaryPaymentDate == null) return 1;
        return Math.max(1, Math.min(31, salaryPaymentDate));
    }
}
