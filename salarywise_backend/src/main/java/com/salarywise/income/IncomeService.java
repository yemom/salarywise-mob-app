package com.salarywise.income;

import com.salarywise.common.exceptions.ApiException;
import com.salarywise.common.exceptions.ErrorCode;
import com.salarywise.common.exceptions.ResourceNotFoundException;
import com.salarywise.event.FinancialEvents;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class IncomeService {

    private final IncomeRepository incomeRepository;
    private final UserRepository userRepository;
    private final ApplicationEventPublisher eventPublisher;

    @Transactional
    public Income create(Long userId, IncomeRequest request, String idempotencyKey) {
        // Idempotency: reject duplicate retries for the same key scoped to user
        if (idempotencyKey != null && incomeRepository.findByUserIdAndIdempotencyKey(userId, idempotencyKey).isPresent()) {
            throw new ApiException("Duplicate request detected", ErrorCode.IDEMPOTENCY_CONFLICT, 409);
        }

        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));

        // Prevent duplicate salary entries for the same payment period (month)
        if (request.incomeType() == Income.IncomeType.salary) {
            java.time.LocalDate txDate = request.transactionDate()
                .atOffset(java.time.ZoneOffset.UTC).toLocalDate();
            Instant start = txDate.withDayOfMonth(1).atStartOfDay()
                .toInstant(java.time.ZoneOffset.UTC);
            Instant end = txDate.withDayOfMonth(1).plusMonths(1).atStartOfDay()
                .toInstant(java.time.ZoneOffset.UTC).minusSeconds(1);
            if (incomeRepository.existsByUserIdAndIncomeTypeAndTransactionDateBetween(
                    userId, Income.IncomeType.salary, start, end)) {
                throw new ApiException("A salary entry already exists for this payment period",
                    ErrorCode.DUPLICATE_RESOURCE, 409);
            }
        }

        Income income = new Income();
        income.setUser(user);
        income.setTitle(request.title());
        income.setAmount(request.amount());
        income.setCategory(request.category());
        income.setTransactionDate(request.transactionDate());
        income.setIncomeType(request.incomeType());
        income.setStatus(request.status());
        income.setDescription(request.description());
        income.setIdempotencyKey(idempotencyKey);
        Income saved = incomeRepository.save(income);
        eventPublisher.publishEvent(new FinancialEvents.IncomeCreatedEvent(userId, saved.getId()));
        return saved;
    }

    public List<Income> getByUser(Long userId) {
        return incomeRepository.findByUserIdOrderByTransactionDateDesc(userId);
    }

    public List<Income> getByUserAndDateRange(Long userId, Instant start, Instant end) {
        return incomeRepository.findByUserIdAndTransactionDateBetweenOrderByTransactionDateDesc(userId, start, end);
    }

    public BigDecimal totalIncome(Long userId, Instant start, Instant end) {
        return incomeRepository.sumByUserAndDateRange(userId, start, end);
    }

    public BigDecimal totalSalary(Long userId, Instant start, Instant end) {
        return incomeRepository.sumSalaryByUserAndDateRange(userId, start, end);
    }

    public Income getById(Long id) {
        return incomeRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Income not found: " + id));
    }

    @Transactional
    public Income update(Long id, IncomeRequest request) {
        Income income = getById(id);
        income.setTitle(request.title());
        income.setAmount(request.amount());
        income.setCategory(request.category());
        income.setTransactionDate(request.transactionDate());
        income.setIncomeType(request.incomeType());
        income.setStatus(request.status());
        income.setDescription(request.description());
        Income saved = incomeRepository.save(income);
        eventPublisher.publishEvent(new FinancialEvents.IncomeUpdatedEvent(saved.getUser().getId(), saved.getId()));
        return saved;
    }

    @Transactional
    public void delete(Long id) {
        Income income = getById(id);
        Long userId = income.getUser().getId();
        incomeRepository.delete(income);
        eventPublisher.publishEvent(new FinancialEvents.IncomeDeletedEvent(userId, id));
    }

    public record IncomeRequest(
            String title,
            BigDecimal amount,
            String category,
            Instant transactionDate,
            Income.IncomeType incomeType,
            String status,
            String description) {}

    public record IncomeResponse(
            Long id,
            String title,
            BigDecimal amount,
            String category,
            Instant transactionDate,
            String incomeType,
            String status,
            String description,
            Instant createdAt) {
        public static IncomeResponse fromEntity(Income i) {
            return new IncomeResponse(i.getId(), i.getTitle(), i.getAmount(), i.getCategory(),
                i.getTransactionDate(), i.getIncomeType().name(), i.getStatus(),
                i.getDescription(), i.getCreatedAt());
        }
    }
}
