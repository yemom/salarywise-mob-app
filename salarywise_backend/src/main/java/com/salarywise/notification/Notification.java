package com.salarywise.notification;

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
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import java.math.BigDecimal;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "notifications")
@Getter
@Setter
public class Notification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "user_id", foreignKey = @ForeignKey(name = "fk_notification_user"))
    private User user;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, length = 4000)
    private String message;

    @Column(nullable = false, length = 50)
    @Enumerated(EnumType.STRING)
    private NotificationType notificationType;

    @Column(nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private Priority priority = Priority.INFO;

    @Column(length = 100)
    private String relatedCategory;

    private Long relatedTransactionId;

    @Column(precision = 19, scale = 2)
    private BigDecimal actualAmount;

    @Column(precision = 19, scale = 2)
    private BigDecimal expectedAmount;

    @Column(nullable = false, length = 10)
    private String currency = "ETB";

    @Column(nullable = false, length = 200)
    private String deduplicationKey;

    @Column(nullable = false)
    private Instant detectedAt = Instant.now();

    @Column(nullable = false)
    private Boolean isRead = false;

    @Column(nullable = false, length = 30)
    @Enumerated(EnumType.STRING)
    private DeliveryStatus deliveryStatus = DeliveryStatus.PENDING;

    private Instant sentAt;

    public enum NotificationType {
        SPENDING_THRESHOLD,
        SPENDING_ANOMALY,
        CATEGORY_BUDGET,
        SALARY_DEPLETION,
        SAVINGS_PROGRESS,
        SAVINGS_TARGET_MISSED,
        INCOME_EVENT,
        RECURRING_EXPENSE,
        POSITIVE_FEEDBACK,
        ANALYSIS_COMPLETE,
        MONTHLY_SUMMARY,
        GENERAL
    }

    public enum Priority {
        INFO, SUCCESS, WARNING, HIGH, CRITICAL
    }

    public enum DeliveryStatus {
        PENDING, SENT, FAILED, NO_DEVICE, SUPPRESSED
    }
}
