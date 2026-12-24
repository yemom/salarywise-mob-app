package com.salarywise.expense;

import com.salarywise.category.ExpenseCategory;
import com.salarywise.category.ExpenseCategoryRepository;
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
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ExpenseService {

    private final ExpenseRepository expenseRepository;
    private final ExpenseCategoryRepository categoryRepository;
    private final UserRepository userRepository;
    private final ApplicationEventPublisher eventPublisher;

    @Transactional
    public Expense create(Long userId, ExpenseRequest request, String idempotencyKey) {
        if (idempotencyKey != null && expenseRepository.findByIdempotencyKey(idempotencyKey).isPresent()) {
            throw new ApiException("Duplicate request detected", ErrorCode.IDEMPOTENCY_CONFLICT, 409);
        }

        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));

        ExpenseCategory category = null;
        if (request.categoryId() != null) {
            category = categoryRepository.findById(request.categoryId())
                .orElseThrow(() -> new ResourceNotFoundException("Category not found: " + request.categoryId()));
            if (category.getUser() != null && !category.getUser().getId().equals(userId)) {
                throw new AccessDeniedException("Category does not belong to user");
            }
        }

        Expense expense = new Expense();
        expense.setUser(user);
        expense.setTitle(request.title());
        expense.setAmount(request.amount());
        expense.setTransactionDate(request.transactionDate());
        expense.setPaymentMethod(request.paymentMethod());
        expense.setDescription(request.description());
        expense.setRecurring(request.recurring());
        expense.setExpenseType(request.expenseType());
        expense.setCategory(category);
        expense.setIdempotencyKey(idempotencyKey);
        Expense saved = expenseRepository.save(expense);
        eventPublisher.publishEvent(new FinancialEvents.ExpenseCreatedEvent(
            userId, saved.getId(), saved.getAmount(),
            category == null ? null : category.getName()));
        return saved;
    }

    public List<Expense> getByUser(Long userId) {
        return expenseRepository.findByUserIdOrderByTransactionDateDesc(userId);
    }

    public List<Expense> getByUserAndDateRange(Long userId, Instant start, Instant end) {
        return expenseRepository.findByUserIdAndTransactionDateBetweenOrderByTransactionDateDesc(userId, start, end);
    }

    public List<Expense> getByUserAndCategory(Long userId, Long categoryId) {
        return expenseRepository.findByUserIdAndCategoryIdOrderByTransactionDateDesc(userId, categoryId);
    }

    public BigDecimal totalExpenses(Long userId, Instant start, Instant end) {
        return expenseRepository.sumByUserAndDateRange(userId, start, end);
    }

    public BigDecimal totalExpensesByCategory(Long userId, Long categoryId, Instant start, Instant end) {
        return expenseRepository.sumByUserAndCategoryAndDateRange(userId, categoryId, start, end);
    }

    public Expense getById(Long id) {
        return expenseRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Expense not found: " + id));
    }

    @Transactional
    public Expense update(Long id, ExpenseRequest request) {
        Expense expense = getById(id);
        expense.setTitle(request.title());
        expense.setAmount(request.amount());
        expense.setTransactionDate(request.transactionDate());
        expense.setPaymentMethod(request.paymentMethod());
        expense.setDescription(request.description());
        expense.setRecurring(request.recurring());
        expense.setExpenseType(request.expenseType());
        if (request.categoryId() != null) {
            ExpenseCategory category = categoryRepository.findById(request.categoryId())
                .orElseThrow(() -> new ResourceNotFoundException("Category not found: " + request.categoryId()));
            if (category.getUser() != null && !category.getUser().getId().equals(expense.getUser().getId())) {
                throw new AccessDeniedException("Category does not belong to user");
            }
            expense.setCategory(category);
        } else {
            expense.setCategory(null);
        }
        Expense saved = expenseRepository.save(expense);
        eventPublisher.publishEvent(new FinancialEvents.ExpenseUpdatedEvent(
            saved.getUser().getId(), saved.getId()));
        return saved;
    }

    @Transactional
    public void delete(Long id) {
        Expense expense = getById(id);
        Long userId = expense.getUser().getId();
        expenseRepository.delete(expense);
        eventPublisher.publishEvent(new FinancialEvents.ExpenseDeletedEvent(userId, id));
    }

    public record ExpenseRequest(
            String title,
            BigDecimal amount,
            Instant transactionDate,
            String paymentMethod,
            String description,
            Boolean recurring,
            Expense.ExpenseType expenseType,
            Long categoryId) {}

    public record ExpenseResponse(
            Long id,
            String title,
            BigDecimal amount,
            Instant transactionDate,
            String paymentMethod,
            String description,
            Boolean recurring,
            String expenseType,
            Long categoryId,
            String categoryName,
            Instant createdAt) {
        public static ExpenseResponse fromEntity(Expense e) {
            return new ExpenseResponse(e.getId(), e.getTitle(), e.getAmount(),
                e.getTransactionDate(), e.getPaymentMethod(), e.getDescription(),
                e.getRecurring(), e.getExpenseType().name(),
                e.getCategory() == null ? null : e.getCategory().getId(),
                e.getCategory() == null ? null : e.getCategory().getName(),
                e.getCreatedAt());
        }
    }
}
