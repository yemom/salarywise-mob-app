package com.salarywise.income;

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
@Table(name = "incomes")
@Getter
@Setter
public class Income extends BaseEntity {

    @ManyToOne(optional = false)
    @JoinColumn(name = "user_id", foreignKey = @ForeignKey(name = "fk_income_user"))
    private User user;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal amount;

    @Column(nullable = false, length = 100)
    private String category;

    @Column(nullable = false)
    private Instant transactionDate;

    @Column(nullable = false, length = 50)
    @Enumerated(EnumType.STRING)
    private IncomeType incomeType = IncomeType.salary;

    @Column(nullable = false, length = 50)
    private String status = "received";

    @Column(length = 1000)
    private String description;

    @Column(length = 200)
    private String idempotencyKey;

    public enum IncomeType {
        salary, freelance, business, bonus, rental, other
    }
}
