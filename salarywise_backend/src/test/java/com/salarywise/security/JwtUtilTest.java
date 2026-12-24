package com.salarywise.security;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

class JwtUtilTest {

    private static final String SECRET =
        "dGVzdC1zZWNyZXQta2V5LWZvci1zYWxhcnl3aXNlLXRlc3RzLW9ubHktMTIzNDU2Nzg5MA==";

    private JwtUtil jwtUtil;

    @BeforeEach
    void setUp() {
        jwtUtil = new JwtUtil();
        ReflectionTestUtils.setField(jwtUtil, "configuredSecret", SECRET);
        ReflectionTestUtils.setField(jwtUtil, "expirationMs", 3_600_000L);
        ReflectionTestUtils.setField(jwtUtil, "refreshExpirationMs", 86_400_000L);
        jwtUtil.init();
    }

    @Test
    void generatesAndParsesToken() {
        String token = jwtUtil.generateToken("user@example.com", "42", "USER");
        assertThat(token).isNotBlank();
        assertThat(jwtUtil.extractEmail(token)).isEqualTo("user@example.com");
        assertThat(jwtUtil.extractUserId(token)).isEqualTo("42");
        assertThat(jwtUtil.isTokenValid(token, "user@example.com")).isTrue();
    }

    @Test
    void rejectsTokenForDifferentUser() {
        String token = jwtUtil.generateToken("user@example.com", "42", "USER");
        assertThat(jwtUtil.isTokenValid(token, "other@example.com")).isFalse();
    }

    @Test
    void refreshTokenIsDistinguished() {
        String refresh = jwtUtil.generateRefreshToken("user@example.com", "42");
        assertThat(jwtUtil.isRefreshTokenValid(refresh)).isTrue();
        String access = jwtUtil.generateToken("user@example.com", "42", "USER");
        assertThat(jwtUtil.isRefreshTokenValid(access)).isFalse();
    }

    @Test
    void tamperedTokenIsRejected() {
        String token = jwtUtil.generateToken("user@example.com", "42", "USER");
        String tampered = token.substring(0, token.length() - 4) + "abcd";
        assertThat(jwtUtil.isRefreshTokenValid(tampered)).isFalse();
    }
}
