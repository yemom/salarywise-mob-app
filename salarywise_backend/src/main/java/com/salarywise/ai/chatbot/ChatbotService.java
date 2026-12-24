package com.salarywise.ai.chatbot;

import com.salarywise.budget.BudgetService;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.IncomeService;
import com.salarywise.savings.SavingsService;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Local AI financial chatbot. Answers are computed exclusively from the
 * authenticated user's real financial records - never invented.
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ChatbotService {

    private final UserRepository userRepository;
    private final IncomeService incomeService;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;
    private final BudgetService budgetService;

    public record ChatResponse(String answer, List<String> sources) {}

    public ChatResponse answer(Long userId, String question) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new IllegalArgumentException("User not found: " + userId));

        String q = question.toLowerCase().trim();
        Instant now = Instant.now();
        LocalDate today = now.atOffset(ZoneOffset.UTC).toLocalDate();
        Instant monthStart = today.withDayOfMonth(1).atStartOfDay().toInstant(ZoneOffset.UTC);
        Instant monthEnd = today.withDayOfMonth(today.lengthOfMonth())
            .atTime(23, 59, 59).toInstant(ZoneOffset.UTC);
        Instant lastMonthStart = today.minusMonths(1).withDayOfMonth(1)
            .atStartOfDay().toInstant(ZoneOffset.UTC);
        Instant lastMonthEnd = monthStart.minusSeconds(1);

        BigDecimal income = incomeService.totalIncome(userId, monthStart, now);
        BigDecimal expenses = expenseService.totalExpenses(userId, monthStart, now);
        BigDecimal savings = savingsService.totalSavings(userId, monthStart, now);
        BigDecimal balance = income.subtract(expenses).subtract(savings);
        String currency = user.getCurrency();

        String answer;
        if (matches(q, "how much money", "balance", "available money")) {
            answer = "Your available balance this month is " + fmt(balance) + " " + currency
                + " (income " + fmt(income) + ", expenses " + fmt(expenses)
                + ", savings " + fmt(savings) + ").";
        } else if (matches(q, "spent this month", "how much did i spend", "expenses this month")) {
            answer = "You have spent " + fmt(expenses) + " " + currency + " so far this month.";
        } else if (matches(q, "biggest expense", "top expense", "largest expense")) {
            answer = biggestExpense(userId, monthStart, now, currency);
        } else if (matches(q, "how much should i save", "save", "savings")) {
            BigDecimal target = income.multiply(BigDecimal.valueOf(0.20)).setScale(2, RoundingMode.HALF_UP);
            answer = "A common guideline is the 50/30/20 rule: save roughly 20% of income. "
                + "On this month's income of " + fmt(income) + " " + currency
                + " that is about " + fmt(target) + " " + currency
                + ". You have saved " + fmt(savings) + " so far this month.";
        } else if (matches(q, "can i afford", "afford")) {
            answer = "Based on your available balance of " + fmt(balance) + " " + currency
                + ", you can afford a purchase only if it leaves enough for essentials. "
                + "Your average daily spending is " + fmt(averageDaily(userId, monthStart, now)) + " "
                + currency + ".";
        } else if (matches(q, "run out", "depletion", "last", "when will my salary")) {
            answer = depletionAnswer(userId, balance, monthStart, now, today, currency);
        } else if (matches(q, "why did my expenses increase", "why expenses", "compare my spending",
                "compared with last month", "last month")) {
            BigDecimal lastMonthExpenses = expenseService.totalExpenses(userId, lastMonthStart, lastMonthEnd);
            BigDecimal diff = expenses.subtract(lastMonthExpenses);
            answer = "This month you spent " + fmt(expenses) + " " + currency + " vs "
                + fmt(lastMonthExpenses) + " " + currency + " last month ("
                + (diff.signum() >= 0 ? "+" : "") + fmt(diff) + " " + currency + ").";
        } else if (matches(q, "what should i reduce", "reduce", "recommend")) {
            answer = reduceAnswer(userId, monthStart, now, currency);
        } else if (matches(q, "how much money will remain", "end of the month", "remaining at the end")) {
            long daysLeft = ChronoUnit.DAYS.between(today, monthEnd.atOffset(ZoneOffset.UTC).toLocalDate());
            BigDecimal avgDaily = averageDaily(userId, monthStart, now);
            BigDecimal projected = balance.subtract(avgDaily.multiply(BigDecimal.valueOf(daysLeft)));
            answer = "At your current average daily spending of " + fmt(avgDaily) + " " + currency
                + ", you are projected to end the month with about " + fmt(projected) + " " + currency
                + " (projection, not exact).";
        } else {
            answer = "I can answer questions about your balance, spending, biggest expense, savings, "
                + "affordability, and when your salary may run out - all based on your actual records. "
                + "Try: 'How much money do I have?' or 'When will my salary run out?'";
        }
        return new ChatResponse(answer, List.of("local-financial-engine"));
    }

    private String biggestExpense(Long userId, Instant start, Instant end, String currency) {
        List<com.salarywise.expense.Expense> expenses = expenseService.getByUserAndDateRange(userId, start, end);
        if (expenses.isEmpty()) {
            return "You have no expenses recorded this month yet.";
        }
        Map<String, BigDecimal> grouped = expenses.stream()
            .collect(Collectors.groupingBy(
                e -> e.getCategory() == null ? "Uncategorized" : e.getCategory().getName(),
                Collectors.reducing(BigDecimal.ZERO, com.salarywise.expense.Expense::getAmount, BigDecimal::add)));
        Map.Entry<String, BigDecimal> top = grouped.entrySet().stream()
            .max(Map.Entry.comparingByValue()).orElseThrow();
        return "Your biggest expense category this month is " + top.getKey() + " at "
            + fmt(top.getValue()) + " " + currency + ".";
    }

    private String depletionAnswer(Long userId, BigDecimal balance, Instant start, Instant now,
            LocalDate today, String currency) {
        BigDecimal avgDaily = averageDaily(userId, start, now);
        if (avgDaily.compareTo(BigDecimal.ZERO) <= 0) {
            return "I don't have enough spending history to forecast depletion yet.";
        }
        long daysLeft = balance.divide(avgDaily, 0, RoundingMode.DOWN).longValue();
        LocalDate depletion = today.plusDays(daysLeft);
        return "At your current average daily spending of " + fmt(avgDaily) + " " + currency
            + " and a balance of " + fmt(balance) + " " + currency
            + ", your money may last about " + daysLeft + " days (around " + depletion + "). "
            + "This is a forecast based on past spending, not a guarantee.";
    }

    private String reduceAnswer(Long userId, Instant start, Instant end, String currency) {
        List<com.salarywise.expense.Expense> expenses = expenseService.getByUserAndDateRange(userId, start, end);
        if (expenses.isEmpty()) {
            return "No expenses yet this month, nothing to reduce.";
        }
        Map<String, BigDecimal> grouped = expenses.stream()
            .collect(Collectors.groupingBy(
                e -> e.getCategory() == null ? "Uncategorized" : e.getCategory().getName(),
                Collectors.reducing(BigDecimal.ZERO, com.salarywise.expense.Expense::getAmount, BigDecimal::add)));
        Map.Entry<String, BigDecimal> top = grouped.entrySet().stream()
            .max(Map.Entry.comparingByValue()).orElseThrow();
        return "Your highest spending category is " + top.getKey() + " (" + fmt(top.getValue())
            + " " + currency + "). Reviewing or trimming this category would have the largest impact.";
    }

    private BigDecimal averageDaily(Long userId, Instant start, Instant end) {
        BigDecimal total = expenseService.totalExpenses(userId, start, end);
        long days = Math.max(1, ChronoUnit.DAYS.between(start, end) + 1);
        return total.divide(BigDecimal.valueOf(days), 2, RoundingMode.HALF_UP);
    }

    private boolean matches(String q, String... terms) {
        for (String t : terms) {
            if (q.contains(t)) return true;
        }
        return false;
    }

    private String fmt(BigDecimal amount) {
        return amount.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }
}
