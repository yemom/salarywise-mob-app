package com.salarywise.notification.scheduler;

import com.salarywise.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.ForeignKey;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;

/**
 * Per-user 10-day analysis schedule. {@code lastAnalysisAt} drives the real
 * rolling interval check - a calendar cron alone cannot represent an exact
 * 10-day interval per user.
 */
@Entity
@Table(name = "financial_analysis_schedule")
@Getter
@Setter
public class FinancialAnalysisSchedule {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(optional = false)
    @JoinColumn(name = "user_id", nullable = false, unique = true,
        foreignKey = @ForeignKey(name = "fk_schedule_user"))
    private User user;

    private Instant lastAnalysisAt;

    private Instant nextAnalysisAt;

    @Column(nullable = false)
    private Integer intervalDays = 10;

    @Column(nullable = false, length = 30)
    @Enumerated(EnumType.STRING)
    private ScheduleStatus status = ScheduleStatus.ACTIVE;

    @Column(nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(nullable = false)
    private Instant updatedAt = Instant.now();

    public enum ScheduleStatus {
        ACTIVE, FAILED, PAUSED
    }
}
