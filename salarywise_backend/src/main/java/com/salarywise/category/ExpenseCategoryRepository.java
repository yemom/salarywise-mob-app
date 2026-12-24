package com.salarywise.category;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;

@Repository
public interface ExpenseCategoryRepository extends JpaRepository<ExpenseCategory, Long> {

    List<ExpenseCategory> findByUserIdOrderByNameAsc(Long userId);

    List<ExpenseCategory> findByUserIdAndIsDefaultTrueOrderByNameAsc(Long userId);

    Optional<ExpenseCategory> findByUserIdAndName(Long userId, String name);
}
