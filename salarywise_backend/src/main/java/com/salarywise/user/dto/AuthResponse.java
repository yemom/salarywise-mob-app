package com.salarywise.user.dto;

import lombok.Getter;
import lombok.Setter;

public class AuthResponse {

    @Getter @Setter
    private String token;
    @Getter @Setter
    private String refreshToken;
    @Getter @Setter
    private String tokenType = "Bearer";
    @Getter @Setter
    private Long userId;
    @Getter @Setter
    private String email;
    @Getter @Setter
    private String fullName;
    @Getter @Setter
    private String currency;

    public AuthResponse(String token, String refreshToken, Long userId, String email,
            String fullName, String currency) {
        this.token = token;
        this.refreshToken = refreshToken;
        this.userId = userId;
        this.email = email;
        this.fullName = fullName;
        this.currency = currency;
    }
}
