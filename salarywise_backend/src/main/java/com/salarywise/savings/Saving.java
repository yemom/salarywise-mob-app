package com.salarywise.savings;

import com.salarywise.common.BaseEntity;
import com.salarywise.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.ForeignKey;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import java.math.BigDecimal;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "savings")
@Getter
@Setter
public class Saving extends BaseEntity {

    @ManyToOne(optional = false)
    @JoinColumn(name = "user_id", foreignKey = @ForeignKey(name = "fk_saving_user"))
    private User user;

    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal amount;

    @Column(nullable = false, length = 30)
    @Enumerated(EnumType.STRING)
    private SavingsType savingsType = SavingsType.manual;

    @ManyToOne(optional = true)
    @JoinColumn(name = "goal_id", foreignKey = @ForeignKey(name = "fk_saving_goal"))
    private SavingsGoal goal;

    @Column(nullable = false)
    private Instant transactionDate;

    @Column(length = 1000)
    private String description;

    public enum SavingsType {
        manual, goal, automatic, emergency
    }
}
