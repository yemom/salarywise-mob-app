package com.salarywise.event;

import com.salarywise.notification.engine.FinancialNotificationEngine;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

/**
 * Reacts to financial events by re-evaluating the notification engine.
 * Runs asynchronously AFTER the originating transaction commits, so a recorded
 * expense is never blocked by expensive AI work.
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class FinancialEventListener {

    private final UserRepository userRepository;
    private final FinancialNotificationEngine notificationEngine;

    @Async("financialEventExecutor")
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onExpenseCreated(FinancialEvents.ExpenseCreatedEvent event) {
        handle(event.userId(), "ExpenseCreated");
    }

    @Async("financialEventExecutor")
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onExpenseUpdated(FinancialEvents.ExpenseUpdatedEvent event) {
        handle(event.userId(), "ExpenseUpdated");
    }

    @Async("financialEventExecutor")
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onExpenseDeleted(FinancialEvents.ExpenseDeletedEvent event) {
        handle(event.userId(), "ExpenseDeleted");
    }

    @Async("financialEventExecutor")
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onIncomeCreated(FinancialEvents.IncomeCreatedEvent event) {
        handle(event.userId(), "IncomeCreated");
    }

    @Async("financialEventExecutor")
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onIncomeUpdated(FinancialEvents.IncomeUpdatedEvent event) {
        handle(event.userId(), "IncomeUpdated");
    }

    @Async("financialEventExecutor")
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onIncomeDeleted(FinancialEvents.IncomeDeletedEvent event) {
        handle(event.userId(), "IncomeDeleted");
    }

    @Async("financialEventExecutor")
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onSavingsCreated(FinancialEvents.SavingsCreatedEvent event) {
        handle(event.userId(), "SavingsCreated");
    }

    @Async("financialEventExecutor")
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onBudgetExceeded(FinancialEvents.BudgetExceededEvent event) {
        handle(event.userId(), "BudgetExceeded");
    }

    @Async("financialEventExecutor")
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onRiskDetected(FinancialEvents.FinancialRiskDetectedEvent event) {
        handle(event.userId(), "FinancialRiskDetected");
    }

    private void handle(Long userId, String eventType) {
        try {
            User user = userRepository.findById(userId).orElse(null);
            if (user == null) {
                log.debug("{}: user {} no longer exists", eventType, userId);
                return;
            }
            int generated = notificationEngine.evaluateAll(user);
            log.debug("{} for user {}: {} notification(s) generated", eventType, userId, generated);
        } catch (Exception e) {
            // Never let async analysis failures break the application
            log.error("{}: notification evaluation failed for user {}: {}",
                eventType, userId, e.getMessage());
        }
    }
}
