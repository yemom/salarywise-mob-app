package com.salarywise.event;

import java.math.BigDecimal;

/**
 * Domain events published after financial records change. Listeners run
 * asynchronously AFTER the originating transaction commits, so expensive AI
 * work never blocks a financial write.
 */
public final class FinancialEvents {
    private FinancialEvents() {}

    public record IncomeCreatedEvent(Long userId, Long incomeId) {}
    public record IncomeUpdatedEvent(Long userId, Long incomeId) {}
    public record IncomeDeletedEvent(Long userId, Long incomeId) {}
    public record ExpenseCreatedEvent(Long userId, Long expenseId, BigDecimal amount, String category) {}
    public record ExpenseUpdatedEvent(Long userId, Long expenseId) {}
    public record ExpenseDeletedEvent(Long userId, Long expenseId) {}
    public record SavingsCreatedEvent(Long userId, Long savingId) {}
    public record BudgetExceededEvent(Long userId, String categoryName, BigDecimal spent, BigDecimal allocated) {}
    public record FinancialRiskDetectedEvent(Long userId, String riskLevel, String description) {}
}
