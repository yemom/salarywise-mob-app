package com.salarywise.ai.analysis;

import com.salarywise.ai.forecasting.ForecastResult;
import com.salarywise.ai.forecasting.ForecastingService;
import com.salarywise.common.exceptions.ResourceNotFoundException;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeService;
import com.salarywise.savings.SavingsService;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.Period;
import java.time.temporal.ChronoUnit;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class FinancialAnalysisService {

    private final IncomeService incomeService;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;
    private final FinancialAnalysisRepository analysisRepository;
    private final UserRepository userRepository;
    private final ForecastingService forecastingService;

    @Transactional
    public FinancialAnalysis runAnalysis(Long userId, Instant periodStart, Instant periodEnd) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));

        BigDecimal totalIncome = incomeService.totalIncome(userId, periodStart, periodEnd);
        BigDecimal totalExpenses = expenseService.totalExpenses(userId, periodStart, periodEnd);
        BigDecimal totalSavings = savingsService.totalSavings(userId, periodStart, periodEnd);
        BigDecimal availableBalance = totalIncome.subtract(totalExpenses).subtract(totalSavings);

        long days = ChronoUnit.DAYS.between(periodStart, periodEnd) + 1;
        BigDecimal averageDailySpending = days > 0
            ? totalExpenses.divide(BigDecimal.valueOf(days), 2, RoundingMode.HALF_UP)
            : BigDecimal.ZERO;

        ForecastResult forecast = forecastingService.forecast(userId, availableBalance, averageDailySpending,
            periodStart, periodEnd);

        String riskLevel = determineRiskLevel(availableBalance, totalIncome, totalExpenses, averageDailySpending);
        String summary = buildSummary(user, totalIncome, totalExpenses, availableBalance,
            averageDailySpending, forecast);

        LocalDate pStart = periodStart.atOffset(java.time.ZoneOffset.UTC).toLocalDate();
        LocalDate pEnd = periodEnd.atOffset(java.time.ZoneOffset.UTC).toLocalDate();

        FinancialAnalysis analysis = analysisRepository
            .findByUserIdAndPeriodStartAndPeriodEnd(userId, pStart, pEnd)
            .orElseGet(FinancialAnalysis::new);
        analysis.setUser(user);
        analysis.setAnalysisDate(Instant.now());
        analysis.setPeriodStart(pStart);
        analysis.setPeriodEnd(pEnd);
        analysis.setTotalIncome(totalIncome);
        analysis.setTotalExpenses(totalExpenses);
        analysis.setAvailableBalance(availableBalance);
        analysis.setAverageDailySpending(averageDailySpending);
        analysis.setPredictedExpenses(forecast.predictedExpenses());
        analysis.setPredictedEndBalance(forecast.predictedEndBalance());
        analysis.setPredictedDepletionDate(forecast.predictedDepletionDate());
        analysis.setRiskLevel(riskLevel);
        analysis.setAnalysisSummary(summary);
        return analysisRepository.save(analysis);
    }

    public List<FinancialAnalysis> getHistory(Long userId) {
        return analysisRepository.findByUserIdOrderByAnalysisDateDesc(userId);
    }

    public FinancialAnalysis getLatest(Long userId) {
        return analysisRepository.findFirstByUserIdOrderByAnalysisDateDesc(userId)
            .orElseThrow(() -> new ResourceNotFoundException("No financial analysis found for user: " + userId));
    }

    public record AnalysisSummary(
            BigDecimal totalIncome,
            BigDecimal totalExpenses,
            BigDecimal availableBalance,
            BigDecimal averageDailySpending,
            BigDecimal predictedEndBalance,
            LocalDate predictedDepletionDate,
            String riskLevel,
            String summary) {}

    private String determineRiskLevel(BigDecimal availableBalance, BigDecimal totalIncome,
            BigDecimal totalExpenses, BigDecimal averageDailySpending) {
        if (availableBalance.compareTo(BigDecimal.ZERO) < 0) {
            return "critical";
        }
        if (totalIncome.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal criticalThreshold = totalIncome.multiply(BigDecimal.valueOf(0.10));
            if (availableBalance.compareTo(criticalThreshold) <= 0) {
                return "critical";
            }
            BigDecimal ratio = totalExpenses.divide(totalIncome, 4, RoundingMode.HALF_UP);
            if (ratio.compareTo(BigDecimal.valueOf(0.95)) >= 0) return "critical";
            if (ratio.compareTo(BigDecimal.valueOf(0.85)) >= 0) return "high";
            if (ratio.compareTo(BigDecimal.valueOf(0.70)) >= 0) return "warning";
        }
        return "low";
    }

    private String buildSummary(User user, BigDecimal totalIncome, BigDecimal totalExpenses,
            BigDecimal availableBalance, BigDecimal averageDailySpending, ForecastResult forecast) {
        StringBuilder sb = new StringBuilder();
        sb.append("Financial analysis for ").append(user.getFullName()).append(". ");
        sb.append("Total income: ").append(totalIncome).append(". ");
        sb.append("Total expenses: ").append(totalExpenses).append(". ");
        sb.append("Available balance: ").append(availableBalance).append(". ");
        sb.append("Average daily spending: ").append(averageDailySpending).append(". ");
        sb.append("Predicted end balance: ").append(forecast.predictedEndBalance()).append(". ");
        if (forecast.predictedDepletionDate() != null) {
            sb.append("Estimated depletion date: ").append(forecast.predictedDepletionDate()).append(". ");
        }
        return sb.toString();
    }
}
