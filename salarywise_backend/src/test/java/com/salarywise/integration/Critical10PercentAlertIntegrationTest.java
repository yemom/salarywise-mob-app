package com.salarywise.integration;

import static org.assertj.core.api.Assertions.assertThat;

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
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

/**
 * Verifies the mandatory Critical 10% Remaining Income Alert rules (Scenarios A-F).
 */
@SpringBootTest
@ActiveProfiles("test")
@Transactional
class Critical10PercentAlertIntegrationTest {

    @Autowired FinancialNotificationEngine engine;
    @Autowired UserService userService;
    @Autowired UserProvisioningService provisioning;
    @Autowired UserRepository userRepository;
    @Autowired IncomeRepository incomeRepository;
    @Autowired ExpenseRepository expenseRepository;
    @Autowired NotificationRepository notificationRepository;

    private User newUser(String email) {
        User user = userService.register("Alert Test", email, "secret123");
        provisioning.provision(user);
        user.setSalaryAmount(new BigDecimal("25000"));
        user.setSalaryPaymentDate(1);
        return userRepository.save(user);
    }

    private void addIncome(User user, String amount, String status) {
        Income income = new Income();
        income.setUser(user);
        income.setTitle("Income");
        income.setAmount(new BigDecimal(amount));
        income.setCategory("salary");
        income.setTransactionDate(Instant.now().minusSeconds(1200));
        income.setIncomeType(Income.IncomeType.salary);
        income.setStatus(status);
        incomeRepository.save(income);
    }

    private void addExpense(User user, String amount) {
        Expense expense = new Expense();
        expense.setUser(user);
        expense.setTitle("Expense");
        expense.setAmount(new BigDecimal(amount));
        expense.setTransactionDate(Instant.now().minusSeconds(600));
        expenseRepository.save(expense);
    }

    private List<Notification> critical10PercentAlerts(Long userId) {
        return notificationRepository.findByUserIdAndIsReadFalseOrderByDetectedAtDesc(userId)
            .stream()
            .filter(n -> n.getTitle().contains("Salary Is Almost Finished"))
            .toList();
    }

    @Test
    void scenarioA_aboveTenPercent_noCritical10PercentAlert() {
        User user = newUser("scenarioA@example.com");
        addIncome(user, "25000", "received");
        addExpense(user, "20000"); // 5,000 remaining = 20%

        engine.evaluateAll(user);
        assertThat(critical10PercentAlerts(user.getId())).isEmpty();
    }

    @Test
    void scenarioB_exactlyTenPercent_triggersCriticalAlert() {
        User user = newUser("scenarioB@example.com");
        addIncome(user, "25000", "received");
        addExpense(user, "22500"); // 2,500 remaining = 10%

        engine.evaluateAll(user);
        List<Notification> alerts = critical10PercentAlerts(user.getId());
        assertThat(alerts).hasSize(1);
        assertThat(alerts.get(0).getPriority()).isEqualTo(Notification.Priority.CRITICAL);
        assertThat(alerts.get(0).getMessage()).contains("2500").contains("10.00%");
    }

    @Test
    void scenarioC_remainsBelowTenPercent_noDuplicateSpam() {
        User user = newUser("scenarioC@example.com");
        addIncome(user, "25000", "received");
        addExpense(user, "22500"); // 2,500 remaining
        engine.evaluateAll(user);

        addExpense(user, "500"); // 2,000 remaining
        engine.evaluateAll(user);

        assertThat(critical10PercentAlerts(user.getId())).hasSize(1);
    }

    @Test
    void scenarioD_zeroRemainingBalance_triggersCriticalAlert() {
        User user = newUser("scenarioD@example.com");
        addIncome(user, "25000", "received");
        addExpense(user, "25000"); // 0 remaining

        engine.evaluateAll(user);
        assertThat(critical10PercentAlerts(user.getId())).hasSize(1);
    }

    @Test
    void scenarioE_zeroConfirmedIncome_noDivisionByZeroOrAlert() {
        User user = newUser("scenarioE@example.com");
        addIncome(user, "25000", "expected"); // expected income must NOT count
        addExpense(user, "1000");

        engine.evaluateAll(user);
        assertThat(critical10PercentAlerts(user.getId())).isEmpty();
    }

    @Test
    void scenarioF_recoveryWithNewIncome_allowsNewAlertIfDroppedAgain() {
        User user = newUser("scenarioF@example.com");
        addIncome(user, "25000", "received");
        addExpense(user, "23000"); // 2,000 remaining = 8%
        engine.evaluateAll(user);
        assertThat(critical10PercentAlerts(user.getId())).hasSize(1);

        // New confirmed income arrives -> 12,000 / 35,000 = 34.3% -> recovers
        addIncome(user, "10000", "received");
        engine.evaluateAll(user);

        // Drop below 10% again (threshold 3,500): spend 9,000 -> 3,000 remaining = 8.57%
        addExpense(user, "9000");
        engine.evaluateAll(user);
        assertThat(critical10PercentAlerts(user.getId())).hasSize(2);
    }
}
