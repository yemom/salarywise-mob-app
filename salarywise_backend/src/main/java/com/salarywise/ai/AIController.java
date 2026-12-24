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
        Instant start = today.withDayOfMonth(1).atStartOfDay().toInstant(ZoneOffset.UTC);
        Instant end = today.withDayOfMonth(today.lengthOfMonth())
            .atTime(23, 59, 59).toInstant(ZoneOffset.UTC);
        Instant now = Instant.now();
        BigDecimal income = incomeService.totalIncome(user.getId(), start, now);
        BigDecimal expenses = expenseService.totalExpenses(user.getId(), start, now);
        BigDecimal savings = savingsService.totalSavings(user.getId(), start, now);
        BigDecimal balance = income.subtract(expenses).subtract(savings);
        long days = Math.max(1, ChronoUnit.DAYS.between(start, now) + 1);
        BigDecimal avgDaily = expenses.divide(BigDecimal.valueOf(days), 2, RoundingMode.HALF_UP);
        return new MonthFigures(income, expenses, balance, avgDaily, start, end);
    }

    private Long daysUntilSalary(User user) {
        LocalDate today = LocalDate.now(ZoneOffset.UTC);
        int paymentDay = user.getSalaryPaymentDate() == null ? 1 : user.getSalaryPaymentDate();
        LocalDate next = LocalDate.of(today.getYear(), today.getMonth(),
            Math.min(paymentDay, today.lengthOfMonth()));
        if (!next.isAfter(today)) {
            next = next.plusMonths(1);
        }
        return ChronoUnit.DAYS.between(today, next);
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

    public record ChatRequest(@NotBlank String question) {}
}
