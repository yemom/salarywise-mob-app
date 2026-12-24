package com.salarywise.user.dto;

import java.math.BigDecimal;

public class UserProfileDto {

    private Long id;
    private String fullName;
    private String email;
    private String currency;
    private BigDecimal salaryAmount;
    private String salaryFrequency;
    private Integer salaryPaymentDate;
    private BigDecimal monthlySavingsTarget;
    private boolean active;

    public UserProfileDto() {}

    public UserProfileDto(Long id, String fullName, String email, String currency,
            BigDecimal salaryAmount, String salaryFrequency, Integer salaryPaymentDate,
            BigDecimal monthlySavingsTarget, boolean active) {
        this.id = id;
        this.fullName = fullName;
        this.email = email;
        this.currency = currency;
        this.salaryAmount = salaryAmount;
        this.salaryFrequency = salaryFrequency;
        this.salaryPaymentDate = salaryPaymentDate;
        this.monthlySavingsTarget = monthlySavingsTarget;
        this.active = active;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }
    public BigDecimal getSalaryAmount() { return salaryAmount; }
    public void setSalaryAmount(BigDecimal salaryAmount) { this.salaryAmount = salaryAmount; }
    public String getSalaryFrequency() { return salaryFrequency; }
    public void setSalaryFrequency(String salaryFrequency) { this.salaryFrequency = salaryFrequency; }
    public Integer getSalaryPaymentDate() { return salaryPaymentDate; }
    public void setSalaryPaymentDate(Integer salaryPaymentDate) { this.salaryPaymentDate = salaryPaymentDate; }
    public BigDecimal getMonthlySavingsTarget() { return monthlySavingsTarget; }
    public void setMonthlySavingsTarget(BigDecimal monthlySavingsTarget) {
        this.monthlySavingsTarget = monthlySavingsTarget;
    }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
}
