package com.salarywise.ai.analysis;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface FinancialAnalysisRepository extends JpaRepository<FinancialAnalysis, Long> {

    List<FinancialAnalysis> findByUserIdOrderByAnalysisDateDesc(Long userId);

    List<FinancialAnalysis> findByUserIdAndAnalysisDateBetweenOrderByAnalysisDateDesc(
            Long userId, Instant start, Instant end);

    Optional<FinancialAnalysis> findFirstByUserIdOrderByAnalysisDateDesc(Long userId);

    boolean existsByUserIdAndPeriodStartAndPeriodEnd(Long userId, LocalDate periodStart, LocalDate periodEnd);

    Optional<FinancialAnalysis> findByUserIdAndPeriodStartAndPeriodEnd(Long userId, LocalDate periodStart, LocalDate periodEnd);
}
