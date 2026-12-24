package com.salarywise.ai;

import com.salarywise.ai.analysis.FinancialAnalysis;
import com.salarywise.ai.analysis.FinancialAnalysisService;
import com.salarywise.ai.chatbot.ChatbotService;
import com.salarywise.ai.forecasting.ForecastResult;
import com.salarywise.ai.forecasting.ForecastingService;
import com.salarywise.ai.recommendation.RecommendationService;
import com.salarywise.common.dto.ApiResponse;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeService;
import com.salarywise.savings.SavingsService;
import com.salarywise.security.CurrentUser;
import com.salarywise.user.User;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/ai")
@RequiredArgsConstructor
public class AIController {

    private final FinancialAnalysisService analysisService;
    private final ForecastingService forecastingService;
    private final RecommendationService recommendationService;
    private final ChatbotService chatbotService;
    private final IncomeService incomeService;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;

    /** Latest stored analysis for the authenticated user. */
    @GetMapping("/analysis/latest")
    public ResponseEntity<ApiResponse<FinancialAnalysis>> latestAnalysis(@CurrentUser User currentUser) {
        return ResponseEntity.ok(ApiResponse.ok(analysisService.getLatest(currentUser.getId())));
    }

    /** Run an on-demand analysis for the current month. */
    @PostMapping("/analysis/run")
    public ResponseEntity<ApiResponse<FinancialAnalysis>> runAnalysis(@CurrentUser User currentUser) {
        LocalDate today = LocalDate.now(ZoneOffset.UTC);
        Instant start = today.withDayOfMonth(1).atStartOfDay().toInstant(ZoneOffset.UTC);
        Instant end = Instant.now();
        FinancialAnalysis analysis = analysisService.runAnalysis(currentUser.getId(), start, end);
        return ResponseEntity.ok(ApiResponse.ok("Analysis complete", analysis));
    }

    @GetMapping("/analysis/history")
    public ResponseEntity<ApiResponse<List<FinancialAnalysis>>> analysisHistory(@CurrentUser User currentUser) {
        return ResponseEntity.ok(ApiResponse.ok(analysisService.getHistory(currentUser.getId())));
    }

    /** Personalized recommendations grounded in the user's current records. */
    @GetMapping("/recommendations")
    public ResponseEntity<ApiResponse<List<RecommendationService.Recommendation>>> recommendations(
            @CurrentUser User currentUser) {
        MonthFigures figures = currentMonthFigures(currentUser);
        List<RecommendationService.Recommendation> recs = recommendationService.generate(
            currentUser.getId(), figures.income(), figures.expenses(),
            figures.balance(), figures.avgDaily());
        return ResponseEntity.ok(ApiResponse.ok(recs));
    }

    /** Salary forecast for the current month. */
    @GetMapping("/forecast")
    public ResponseEntity<ApiResponse<ForecastResultDto>> forecast(@CurrentUser User currentUser) {
        MonthFigures figures = currentMonthFigures(currentUser);
        ForecastResult forecast = forecastingService.forecast(
            currentUser.getId(), figures.balance(), figures.avgDaily(), figures.start(), figures.end());
        Long daysUntilSalary = daysUntilSalary(currentUser);
        ForecastResultDto dto = new ForecastResultDto(
            forecast.averageDailySpending(), forecast.averageWeeklySpending(),
            forecast.predictedExpenses(), forecast.predictedEndBalance(),
            forecast.predictedDepletionDate(), daysUntilSalary, forecast.confidence());
        return ResponseEntity.ok(ApiResponse.ok(dto));
    }

    /** Financial health summary (cycle figures, remaining %, critical 10% flag, and risk score). */
    @GetMapping("/health")
    public ResponseEntity<ApiResponse<FinancialHealthDto>> financialHealth(@CurrentUser User currentUser) {
        MonthFigures figures = currentMonthFigures(currentUser);
        BigDecimal savings = savingsService.totalSavings(currentUser.getId(), figures.start(), Instant.now());
        BigDecimal remainingPct = figures.income().compareTo(BigDecimal.ZERO) > 0
            ? figures.balance().divide(figures.income(), 4, RoundingMode.HALF_UP)
                .multiply(BigDecimal.valueOf(100)).setScale(2, RoundingMode.HALF_UP)
            : BigDecimal.ZERO;
        boolean critical10 = figures.income().compareTo(BigDecimal.ZERO) > 0
            && figures.balance().multiply(BigDecimal.TEN).compareTo(figures.income()) <= 0;
        int riskScore = 0;
        if (figures.balance().compareTo(BigDecimal.ZERO) < 0) riskScore += 35;
        else if (critical10) riskScore += 30;
        ForecastResult forecast = forecastingService.forecast(
            currentUser.getId(), figures.balance(), figures.avgDaily(), figures.start(), figures.end());
        if (forecast.predictedEndBalance().compareTo(BigDecimal.ZERO) < 0) riskScore += 25;
        if (figures.income().compareTo(BigDecimal.ZERO) > 0 && savings.compareTo(BigDecimal.ZERO) <= 0) riskScore += 10;
        riskScore = Math.min(100, riskScore);
        String riskLevel = riskScore >= 60 ? "CRITICAL" : riskScore >= 35 ? "HIGH" : riskScore >= 15 ? "MODERATE" : "LOW";
        return ResponseEntity.ok(ApiResponse.ok(new FinancialHealthDto(
            riskScore, riskLevel, figures.income(), figures.expenses(), savings,
            figures.balance(), remainingPct, critical10, forecast.predictedEndBalance(),
            daysUntilSalary(currentUser))));
    }

    /** Financial chatbot using only the authenticated user's own data. */
    @PostMapping("/chat")
    public ResponseEntity<ApiResponse<ChatbotService.ChatResponse>> chat(@CurrentUser User currentUser,
            @Valid @RequestBody ChatRequest request) {
        return ResponseEntity.ok(ApiResponse.ok(
            chatbotService.answer(currentUser.getId(), request.question())));
    }

    // ------------------------------------------------------------------
    private MonthFigures currentMonthFigures(User user) {
        LocalDate today = LocalDate.now(ZoneOffset.UTC);
        var period = com.salarywise.ai.analysis.SalaryPeriodHelper.activePeriod(today, user.getSalaryPaymentDate());
        Instant start = period.startInstant();
        Instant end = period.endInstant();
        Instant now = Instant.now();
        Instant effectiveEnd = end.isBefore(now) ? end : now;
        BigDecimal income = incomeService.totalIncome(user.getId(), start, effectiveEnd);
        BigDecimal expenses = expenseService.totalExpenses(user.getId(), start, effectiveEnd);
        BigDecimal savings = savingsService.totalSavings(user.getId(), start, effectiveEnd);
        BigDecimal balance = income.subtract(expenses).subtract(savings);
        long days = Math.max(1, ChronoUnit.DAYS.between(period.startDate(), today) + 1);
        BigDecimal avgDaily = expenses.divide(BigDecimal.valueOf(days), 2, RoundingMode.HALF_UP);
        return new MonthFigures(income, expenses, balance, avgDaily, start, end);
    }

    private Long daysUntilSalary(User user) {
        LocalDate today = LocalDate.now(ZoneOffset.UTC);
        return com.salarywise.ai.analysis.SalaryPeriodHelper.daysUntilNextSalary(today, user.getSalaryPaymentDate());
    }

    private record MonthFigures(BigDecimal income, BigDecimal expenses, BigDecimal balance,
            BigDecimal avgDaily, Instant start, Instant end) {}

    public record ForecastResultDto(
            BigDecimal averageDailySpending,
            BigDecimal averageWeeklySpending,
            BigDecimal predictedExpenses,
            BigDecimal predictedEndBalance,
            LocalDate predictedDepletionDate,
            Long remainingDaysUntilSalary,
            Double confidence) {}

    public record FinancialHealthDto(
            int riskScore,
            String riskLevel,
            BigDecimal confirmedIncome,
            BigDecimal totalExpenses,
            BigDecimal netSavings,
            BigDecimal availableBalance,
            BigDecimal remainingIncomePercent,
            boolean criticalLowBalance10Percent,
            BigDecimal projectedPaydayBalance,
            Long daysUntilSalary) {}

    public record ChatRequest(@NotBlank String question) {}
}
