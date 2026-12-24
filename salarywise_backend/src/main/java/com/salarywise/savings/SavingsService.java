package com.salarywise.savings;

import com.salarywise.common.exceptions.ResourceNotFoundException;
import com.salarywise.event.FinancialEvents;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SavingsService {

    private final SavingRepository savingRepository;
    private final SavingsGoalRepository goalRepository;
    private final UserRepository userRepository;
    private final ApplicationEventPublisher eventPublisher;

    public List<Saving> getByUser(Long userId) {
        return savingRepository.findByUserIdOrderByTransactionDateDesc(userId);
    }

    public List<Saving> getByUserAndDateRange(Long userId, Instant start, Instant end) {
        return savingRepository.findByUserIdAndTransactionDateBetweenOrderByTransactionDateDesc(userId, start, end);
    }

    public BigDecimal totalSavings(Long userId, Instant start, Instant end) {
        return savingRepository.sumByUserAndDateRange(userId, start, end);
    }

    public Saving getById(Long id) {
        return savingRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Saving record not found: " + id));
    }

    @Transactional
    public Saving create(Long userId, BigDecimal amount, Saving.SavingsType savingsType, Long goalId,
            Instant transactionDate, String description) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));
        Saving saving = new Saving();
        saving.setUser(user);
        saving.setAmount(amount);
        saving.setSavingsType(savingsType);
        if (goalId != null) {
            SavingsGoal goal = goalRepository.findById(goalId)
                .orElseThrow(() -> new ResourceNotFoundException("Goal not found: " + goalId));
            if (!goal.getUser().getId().equals(userId)) {
                throw new com.salarywise.common.exceptions.ApiException(
                    "Access denied", com.salarywise.common.exceptions.ErrorCode.FORBIDDEN, 403);
            }
            saving.setGoal(goal);
            goal.setCurrentAmount(goal.getCurrentAmount().add(amount));
            goalRepository.save(goal);
        }
        saving.setTransactionDate(transactionDate);
        saving.setDescription(description);
        Saving saved = savingRepository.save(saving);
        eventPublisher.publishEvent(new FinancialEvents.SavingsCreatedEvent(userId, saved.getId()));
        return saved;
    }

    @Transactional
    public void delete(Long id) {
        Saving saving = getById(id);
        if (saving.getGoal() != null) {
            SavingsGoal goal = saving.getGoal();
            goal.setCurrentAmount(goal.getCurrentAmount().subtract(saving.getAmount()).max(BigDecimal.ZERO));
            goalRepository.save(goal);
        }
        savingRepository.delete(saving);
    }

    public List<SavingsGoal> getGoals(Long userId) {
        return goalRepository.findByUserIdOrderByCreatedAtDesc(userId);
    }

    public SavingsGoal getGoal(Long id) {
        return goalRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Savings goal not found: " + id));
    }

    @Transactional
    public SavingsGoal createGoal(Long userId, String title, BigDecimal targetAmount, LocalDate targetDate) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));
        SavingsGoal goal = new SavingsGoal();
        goal.setUser(user);
        goal.setTitle(title);
        goal.setTargetAmount(targetAmount);
        goal.setCurrentAmount(BigDecimal.ZERO);
        goal.setTargetDate(targetDate);
        goal.setStatus(SavingsGoal.GoalStatus.active);
        return goalRepository.save(goal);
    }

    @Transactional
    public SavingsGoal updateGoal(Long id, String title, BigDecimal targetAmount, LocalDate targetDate,
            SavingsGoal.GoalStatus status) {
        SavingsGoal goal = getGoal(id);
        goal.setTitle(title);
        goal.setTargetAmount(targetAmount);
        goal.setTargetDate(targetDate);
        goal.setStatus(status);
        return goalRepository.save(goal);
    }

    @Transactional
    public void deleteGoal(Long id) {
        goalRepository.deleteById(id);
    }

    public record SavingRequest(
            BigDecimal amount,
            Saving.SavingsType savingsType,
            Long goalId,
            Instant transactionDate,
            String description) {}

    public record SavingResponse(
            Long id,
            BigDecimal amount,
            String savingsType,
            Long goalId,
            Instant transactionDate,
            String description,
            Instant createdAt) {
        public static SavingResponse fromEntity(Saving s) {
            return new SavingResponse(s.getId(), s.getAmount(), s.getSavingsType().name(),
                s.getGoal() == null ? null : s.getGoal().getId(),
                s.getTransactionDate(), s.getDescription(), s.getCreatedAt());
        }
    }

    public record SavingsGoalResponse(
            Long id,
            String title,
            BigDecimal targetAmount,
            BigDecimal currentAmount,
            LocalDate targetDate,
            String status,
            Double completionPercentage,
            Instant createdAt) {
        public static SavingsGoalResponse fromEntity(SavingsGoal g) {
            Double pct = null;
            if (g.getTargetAmount().compareTo(BigDecimal.ZERO) > 0) {
                pct = g.getCurrentAmount().divide(g.getTargetAmount(), 4, java.math.RoundingMode.HALF_UP)
                    .doubleValue() * 100;
            }
            return new SavingsGoalResponse(g.getId(), g.getTitle(), g.getTargetAmount(),
                g.getCurrentAmount(), g.getTargetDate(), g.getStatus().name(), pct, g.getCreatedAt());
        }
    }
}
