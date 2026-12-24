package com.salarywise.category;

import com.salarywise.category.ExpenseCategory.CategoryType;
import com.salarywise.common.exceptions.ResourceNotFoundException;
import com.salarywise.user.User;
import com.salarywise.user.UserRepository;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ExpenseCategoryService {

    private final ExpenseCategoryRepository categoryRepository;
    private final UserRepository userRepository;

    public List<ExpenseCategory> getByUser(Long userId) {
        return categoryRepository.findByUserIdOrderByNameAsc(userId);
    }

    public List<ExpenseCategory> getDefaults(Long userId) {
        return categoryRepository.findByUserIdAndIsDefaultTrueOrderByNameAsc(userId);
    }

    public ExpenseCategory getById(Long id) {
        return categoryRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Category not found: " + id));
    }

    @Transactional
    public ExpenseCategory create(Long userId, String name, CategoryType type, boolean isDefault) {
        if (categoryRepository.findByUserIdAndName(userId, name).isPresent()) {
            throw new IllegalArgumentException("Category already exists: " + name);
        }
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));
        ExpenseCategory category = new ExpenseCategory();
        category.setUser(user);
        category.setName(name);
        category.setCategoryType(type);
        category.setDefault(isDefault);
        return categoryRepository.save(category);
    }

    @Transactional
    public ExpenseCategory update(Long id, String name, CategoryType type, boolean isDefault) {
        ExpenseCategory category = getById(id);
        category.setName(name);
        category.setCategoryType(type);
        category.setDefault(isDefault);
        return categoryRepository.save(category);
    }

    @Transactional
    public void delete(Long id) {
        categoryRepository.deleteById(id);
    }
}
