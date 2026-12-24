package com.salarywise.integration;

import static org.assertj.core.api.Assertions.assertThat;

import com.salarywise.category.ExpenseCategory;
import com.salarywise.category.ExpenseCategoryRepository;
import com.salarywise.expense.Expense;
import com.salarywise.expense.ExpenseRepository;
import com.salarywise.income.Income;
import com.salarywise.income.IncomeRepository;
import com.salarywise.notification.Notification;
import com.salarywise.notification.NotificationRepository;
import com.salarywise.notification.engine.FinancialNotificationEngine;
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
import org.springframework.transaction.annotation.Transactional;

/**
 * End-to-end notification engine tests with a real database:
 * threshold rules fire, duplicates are suppressed, and escalation is allowed.
 */
@SpringBootTest
@ActiveProfiles("test")
@Transactional
class NotificationEngineIntegrationTest {

    @Autowired FinancialNotificationEngine engine;
    @Autowired UserService userService;
    @Autowired UserProvisioningService provisioning;
    @Autowired UserRepository userRepository;
    @Autowired IncomeRepository incomeRepository;
    @Autowired ExpenseRepository expenseRepository;
    @Autowired ExpenseCategoryRepository categoryRepository;
    @Autowired NotificationRepository notificationRepository;

    private User newUserWithSalary(String email, String salary) {
        User user = userService.register("Engine Test", email, "secret123");
        provisioning.provision(user);
        user.setSalaryAmount(new BigDecimal(salary));
        user.setSalaryPaymentDate(1);
        return userRepository.save(user);
    }

    private void addSalary(User user, String amount) {
        Income income = new Income();
        income.setUser(user);
        income.setTitle("Salary");
        income.setAmount(new BigDecimal(amount));
        income.setCategory("salary");
        income.setTransactionDate(Instant.now().minusSeconds(3600));
        income.setIncomeType(Income.IncomeType.salary);
        income.setStatus("received");
        incomeRepository.save(income);
    }

    private void addExpense(User user, String amount, String categoryName) {
        ExpenseCategory category = categoryRepository.findByUserIdAndName(user.getId(), categoryName)
            .orElseGet(() -> {
                ExpenseCategory c = new ExpenseCategory();
                c.setUser(user);
                c.setName(categoryName);
                return categoryRepository.save(c);
            });
        Expense expense = new Expense();
        expense.setUser(user);
        expense.setTitle("Expense " + categoryName);
        expense.setAmount(new BigDecimal(amount));
        expense.setTransactionDate(Instant.now().minusSeconds(600));
        expense.setCategory(category);
        expenseRepository.save(expense);
    }

    @Test
    void spendingThresholdFiresAndDoesNotDuplicate() {
        User user = newUserWithSalary("threshold@example.com", "10000");
        addSalary(user, "10000");
        addExpense(user, "7500", "Shopping"); // 75% -> warning at 70

        int first = engine.evaluateAll(user);
        assertThat(first).isGreaterThanOrEqualTo(1);

        long warnings = notificationRepository.findByUserIdAndIsReadFalseOrderByDetectedAtDesc(user.getId())
            .stream()
            .filter(n -> n.getNotificationType() == Notification.NotificationType.SPENDING_THRESHOLD)
            .count();
        assertThat(warnings).isEqualTo(1);

        // Second evaluation must not duplicate the same threshold notification
        engine.evaluateAll(user);
        long afterSecond = notificationRepository.findByUserIdAndIsReadFalseOrderByDetectedAtDesc(user.getId())
            .stream()
            .filter(n -> n.getNotificationType() == Notification.NotificationType.SPENDING_THRESHOLD)
            .count();
        assertThat(afterSecond).isEqualTo(1);
    }

    @Test
    void criticalThresholdEscalates() {
        User user = newUserWithSalary("critical@example.com", "10000");
        addSalary(user, "10000");
        addExpense(user, "9700", "Shopping"); // 97% -> critical

        engine.evaluateAll(user);
        boolean hasCritical = notificationRepository
            .findByUserIdAndIsReadFalseOrderByDetectedAtDesc(user.getId())
            .stream()
            .anyMatch(n -> n.getNotificationType() == Notification.NotificationType.SPENDING_THRESHOLD
                && n.getPriority() == Notification.Priority.CRITICAL);
        assertThat(hasCritical).isTrue();
    }

    @Test
    void noNotificationsFromInsufficientData() {
        User user = newUserWithSalary("empty@example.com", "10000");
        int generated = engine.evaluateAll(user);
        assertThat(generated).isZero();
    }

    @Test
    void depletionWarningWhenBalanceCannotLastUntilSalary() {
        User user = newUserWithSalary("depletion@example.com", "10000");
        addSalary(user, "10000");
        // Spend almost everything early in the month -> high daily burn
        addExpense(user, "9500", "Rent");

        engine.evaluateAll(user);
        boolean hasDepletion = notificationRepository
            .findByUserIdAndIsReadFalseOrderByDetectedAtDesc(user.getId())
            .stream()
            .anyMatch(n -> n.getNotificationType() == Notification.NotificationType.SALARY_DEPLETION);
        assertThat(hasDepletion).isTrue();
    }
}
