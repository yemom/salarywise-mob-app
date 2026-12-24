package com.salarywise.expense;

import com.salarywise.category.ExpenseCategory;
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
@Table(name = "expenses")
@Getter
@Setter
public class Expense extends BaseEntity {

    @ManyToOne(optional = false)
    @JoinColumn(name = "user_id", foreignKey = @ForeignKey(name = "fk_expense_user"))
    private User user;

    @ManyToOne(optional = true)
    @JoinColumn(name = "category_id", foreignKey = @ForeignKey(name = "fk_expense_category"))
    private ExpenseCategory category;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal amount;

    @Column(nullable = false)
    private Instant transactionDate;

    @Column(nullable = false, length = 50)
    private String paymentMethod = "cash";

    @Column(length = 1000)
    private String description;

    @Column(nullable = false)
    private Boolean recurring = false;

    @Column(nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private ExpenseType expenseType = ExpenseType.variable;

    @Column(length = 200)
    private String idempotencyKey;

    public enum ExpenseType {
        fixed, variable
    }
}
