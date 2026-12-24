package com.salarywise.expense;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface ExpenseRepository extends JpaRepository<Expense, Long> {

    List<Expense> findByUserIdOrderByTransactionDateDesc(Long userId);

    List<Expense> findByUserIdAndTransactionDateBetweenOrderByTransactionDateDesc(
            Long userId, Instant start, Instant end);

    List<Expense> findByUserIdAndCategoryIdOrderByTransactionDateDesc(Long userId, Long categoryId);

    @Query("SELECT COALESCE(SUM(e.amount), 0) FROM Expense e WHERE e.user.id = :userId " +
           "AND e.transactionDate BETWEEN :start AND :end")
    BigDecimal sumByUserAndDateRange(Long userId, Instant start, Instant end);

    @Query("SELECT COALESCE(SUM(e.amount), 0) FROM Expense e WHERE e.user.id = :userId " +
           "AND e.category.id = :categoryId AND e.transactionDate BETWEEN :start AND :end")
    BigDecimal sumByUserAndCategoryAndDateRange(Long userId, Long categoryId, Instant start, Instant end);

    Optional<Expense> findByIdempotencyKey(String idempotencyKey);

    List<Expense> findByUserIdAndUpdatedAtAfterOrderByUpdatedAtAsc(Long userId, java.time.Instant since);
}
