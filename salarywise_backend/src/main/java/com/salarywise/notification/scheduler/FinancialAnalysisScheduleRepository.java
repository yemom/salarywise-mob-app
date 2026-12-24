package com.salarywise.notification.scheduler;

import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import java.time.Instant;
import java.util.Optional;

@Repository
public interface FinancialAnalysisScheduleRepository extends JpaRepository<FinancialAnalysisSchedule, Long> {

    Optional<FinancialAnalysisSchedule> findByUserId(Long userId);

    /**
     * Claim a schedule row for processing with a pessimistic write lock
     * (SELECT ... FOR UPDATE SKIP LOCKED semantics via the query hint) so
     * multiple application instances never process the same user twice.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT s FROM FinancialAnalysisSchedule s WHERE s.id = :id")
    Optional<FinancialAnalysisSchedule> findByIdForUpdate(Long id);

    @Query("SELECT s FROM FinancialAnalysisSchedule s WHERE s.status = 'ACTIVE' " +
           "AND (s.lastAnalysisAt IS NULL OR s.lastAnalysisAt <= :cutoff) ORDER BY s.id")
    Page<FinancialAnalysisSchedule> findEligible(Instant cutoff, Pageable pageable);
}
