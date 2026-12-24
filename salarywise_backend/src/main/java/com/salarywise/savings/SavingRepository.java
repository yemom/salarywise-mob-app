package com.salarywise.savings;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface SavingRepository extends JpaRepository<Saving, Long> {

    List<Saving> findByUserIdOrderByTransactionDateDesc(Long userId);

    List<Saving> findByUserIdAndTransactionDateBetweenOrderByTransactionDateDesc(
            Long userId, Instant start, Instant end);

    List<Saving> findByUserIdAndGoalIdOrderByTransactionDateDesc(Long userId, Long goalId);

    @Query("SELECT COALESCE(SUM(s.amount), 0) FROM Saving s WHERE s.user.id = :userId " +
           "AND s.transactionDate BETWEEN :start AND :end")
    BigDecimal sumByUserAndDateRange(Long userId, Instant start, Instant end);

    List<Saving> findByUserIdAndUpdatedAtAfterOrderByUpdatedAtAsc(Long userId, Instant since);
}
