package com.salarywise.notification;

import com.salarywise.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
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

@Entity
@Table(name = "user_notification_preferences")
@Getter
@Setter
public class NotificationPreference {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(optional = false)
    @JoinColumn(name = "user_id", nullable = false, unique = true,
        foreignKey = @ForeignKey(name = "fk_pref_user"))
    private User user;

    @Column(nullable = false)
    private Boolean spendingAlerts = true;

    @Column(nullable = false)
    private Boolean savingsAlerts = true;

    @Column(nullable = false)
    private Boolean forecastAlerts = true;

    @Column(nullable = false)
    private Boolean dailySummary = false;

    @Column(nullable = false)
    private Boolean analysisUpdates = true;

    @Column(nullable = false)
    private Integer warningThreshold = 70;

    @Column(nullable = false)
    private Integer criticalThreshold = 95;

    @Column(nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(nullable = false)
    private Instant updatedAt = Instant.now();
}
