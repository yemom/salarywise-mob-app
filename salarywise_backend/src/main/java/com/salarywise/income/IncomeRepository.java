package com.salarywise.income;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface IncomeRepository extends JpaRepository<Income, Long> {

    List<Income> findByUserIdOrderByTransactionDateDesc(Long userId);

    List<Income> findByUserIdAndTransactionDateBetweenOrderByTransactionDateDesc(
            Long userId, Instant start, Instant end);

    @Query("SELECT COALESCE(SUM(i.amount), 0) FROM Income i WHERE i.user.id = :userId " +
           "AND i.status = 'received' AND i.transactionDate BETWEEN :start AND :end")
    BigDecimal sumByUserAndDateRange(Long userId, Instant start, Instant end);

    @Query("SELECT COALESCE(SUM(i.amount), 0) FROM Income i WHERE i.user.id = :userId " +
           "AND i.status = 'received' AND i.incomeType = 'salary' AND i.transactionDate BETWEEN :start AND :end")
    BigDecimal sumSalaryByUserAndDateRange(Long userId, Instant start, Instant end);

    boolean existsByUserIdAndIncomeTypeAndTransactionDateBetween(Long userId, Income.IncomeType incomeType,
            Instant start, Instant end);

    Optional<Income> findByIdempotencyKey(String idempotencyKey);

    Optional<Income> findByUserIdAndIdempotencyKey(Long userId, String idempotencyKey);

    List<Income> findByUserIdAndUpdatedAtAfterOrderByUpdatedAtAsc(Long userId, java.time.Instant since);
}
