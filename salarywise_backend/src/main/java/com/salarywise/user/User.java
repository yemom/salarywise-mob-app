package com.salarywise.user;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.salarywise.common.BaseEntity;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Table;
import java.math.BigDecimal;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "users")
@Getter
@Setter
public class User extends BaseEntity {

    @Column(nullable = false)
    private String fullName;

    @Column(nullable = false, unique = true, length = 200)
    private String email;

    @JsonIgnore
    @Column(nullable = false, length = 255)
    private String passwordHash;

    @Column(nullable = false, length = 10)
    private String currency = "ETB";

    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal salaryAmount = BigDecimal.ZERO;

    @Column(nullable = false, length = 20)
    private String salaryFrequency = "monthly";

    @Column(nullable = false)
    private Integer salaryPaymentDate = 1;

    @Column(precision = 19, scale = 2)
    private BigDecimal monthlySavingsTarget = BigDecimal.ZERO;

    @Column(nullable = false)
    private boolean active = true;

    @ElementCollection(fetch = jakarta.persistence.FetchType.EAGER)
    @Enumerated(EnumType.STRING)
    @Column(name = "role", length = 20)
    @jakarta.persistence.CollectionTable(name = "user_roles",
        joinColumns = @jakarta.persistence.JoinColumn(name = "user_id"))
    private java.util.Set<Role> roles = new java.util.LinkedHashSet<>(java.util.List.of(Role.USER));

    public enum Role {
        USER, ADMIN
    }
}
