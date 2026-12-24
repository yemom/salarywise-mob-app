package com.salarywise.category;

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
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "expense_categories", uniqueConstraints = {
    @jakarta.persistence.UniqueConstraint(columnNames = { "user_id", "name" })
})
@Getter
@Setter
public class ExpenseCategory extends BaseEntity {

    @ManyToOne(optional = false)
    @JoinColumn(name = "user_id", foreignKey = @ForeignKey(name = "fk_category_user"))
    private User user;

    @Column(nullable = false, length = 100)
    private String name;

    @Column(nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private CategoryType categoryType = CategoryType.variable;

    @Column(nullable = false)
    private boolean isDefault = false;

    public enum CategoryType {
        fixed, variable
    }
}
