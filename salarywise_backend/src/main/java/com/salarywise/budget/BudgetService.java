package com.salarywise.budget;

import com.salarywise.category.ExpenseCategory;
import com.salarywise.category.ExpenseCategoryRepository;
import com.salarywise.common.exceptions.ResourceNotFoundException;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class BudgetService {

    private final BudgetRepository budgetRepository;
    private final UserRepository userRepository;
    private final ExpenseCategoryRepository categoryRepository;

    public List<Budget> getByUser(Long userId) {
        return budgetRepository.findByUserIdOrderByPeriodStartDesc(userId);
    }

    public List<Budget> getByPeriod(Long userId, LocalDate start, LocalDate end) {
        return budgetRepository.findByUserIdAndPeriodStartBetweenOrderByPeriodStartAsc(userId, start, end);
    }

    public Budget getById(Long id) {
        return budgetRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Budget not found: " + id));
    }

    @Transactional
    public Budget create(Long userId, String categoryName, BigDecimal allocatedAmount,
            LocalDate periodStart, LocalDate periodEnd, Long categoryId) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));
        ExpenseCategory category = null;
        if (categoryId != null) {
            category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new ResourceNotFoundException("Category not found: " + categoryId));
            if (category.getUser() != null && !category.getUser().getId().equals(userId)) {
                throw new AccessDeniedException("Category does not belong to user");
            }
        }
        Budget budget = new Budget();
        budget.setUser(user);
        budget.setCategory(category);
        budget.setCategoryName(categoryName);
        budget.setAllocatedAmount(allocatedAmount);
        budget.setPeriodStart(periodStart);
        budget.setPeriodEnd(periodEnd);
        return budgetRepository.save(budget);
    }

    @Transactional
    public Budget update(Long id, String categoryName, BigDecimal allocatedAmount,
            LocalDate periodStart, LocalDate periodEnd) {
        Budget budget = getById(id);
        budget.setCategoryName(categoryName);
        budget.setAllocatedAmount(allocatedAmount);
        budget.setPeriodStart(periodStart);
        budget.setPeriodEnd(periodEnd);
        return budgetRepository.save(budget);
    }

    @Transactional
    public void delete(Long id) {
        budgetRepository.deleteById(id);
    }

    public record BudgetRequest(
            String categoryName,
            BigDecimal allocatedAmount,
            LocalDate periodStart,
            LocalDate periodEnd,
            Long categoryId) {}

    public record BudgetResponse(
            Long id,
            String categoryName,
            BigDecimal allocatedAmount,
            LocalDate periodStart,
            LocalDate periodEnd,
            Long categoryId) {
        public static BudgetResponse fromEntity(Budget b) {
            return new BudgetResponse(b.getId(), b.getCategoryName(), b.getAllocatedAmount(),
                b.getPeriodStart(), b.getPeriodEnd(),
                b.getCategory() == null ? null : b.getCategory().getId());
        }
    }
}
