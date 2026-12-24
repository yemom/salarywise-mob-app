package com.salarywise.user;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.security.JwtUtil;
import com.salarywise.user.dto.AuthResponse;
import com.salarywise.user.dto.UserLoginRequest;
import com.salarywise.user.dto.UserRegisterRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthController {

    private final UserService userService;
    private final UserProvisioningService provisioningService;
    private final JwtUtil jwtUtil;

    @PostMapping("/register")
    public ResponseEntity<ApiResponse<AuthResponse>> register(@Valid @RequestBody UserRegisterRequest request) {
        User user = userService.register(request.getFullName(), request.getEmail(), request.getPassword());
        provisioningService.provision(user);
        String token = jwtUtil.generateToken(user.getEmail(), user.getId().toString(), user.getRoles().iterator().next().name());
        String refreshToken = jwtUtil.generateRefreshToken(user.getEmail(), user.getId().toString());
        AuthResponse response = new AuthResponse(token, refreshToken, user.getId(), user.getEmail(),
            user.getFullName(), user.getCurrency());
        return ResponseEntity.ok(ApiResponse.ok("Registration successful", response));
    }

    @PostMapping("/login")
    public ResponseEntity<ApiResponse<AuthResponse>> login(@Valid @RequestBody UserLoginRequest request) {
        User user = userService.findByEmail(request.getEmail());
        if (!user.isActive()) {
            throw new IllegalArgumentException("Account is disabled");
        }
        if (!userService.credentialsMatch(request.getPassword(), user.getPasswordHash())) {
            throw new IllegalArgumentException("Invalid email or password");
        }
        String token = jwtUtil.generateToken(user.getEmail(), user.getId().toString(), user.getRoles().iterator().next().name());
        String refreshToken = jwtUtil.generateRefreshToken(user.getEmail(), user.getId().toString());
        AuthResponse response = new AuthResponse(token, refreshToken, user.getId(), user.getEmail(),
            user.getFullName(), user.getCurrency());
        return ResponseEntity.ok(ApiResponse.ok("Login successful", response));
    }

    @PostMapping("/refresh")
    public ResponseEntity<ApiResponse<AuthResponse>> refresh(@RequestParam String refreshToken) {
        if (!jwtUtil.isRefreshTokenValid(refreshToken)) {
            throw new IllegalArgumentException("Invalid or expired refresh token");
        }
        String email = jwtUtil.extractEmail(refreshToken);
        String userId = jwtUtil.extractUserId(refreshToken);
        User user = userService.findByEmail(email);
        String token = jwtUtil.generateToken(user.getEmail(), user.getId().toString(), user.getRoles().iterator().next().name());
        AuthResponse response = new AuthResponse(token, refreshToken, user.getId(), user.getEmail(),
            user.getFullName(), user.getCurrency());
        return ResponseEntity.ok(ApiResponse.ok("Token refreshed", response));
    }

    @PostMapping("/logout")
    public ResponseEntity<ApiResponse<Void>> logout() {
        // Stateless JWT: client discards tokens. Server-side revocation could use a blocklist.
        return ResponseEntity.ok(ApiResponse.ok("Logged out", null));
    }

    @PostMapping("/forgot-password")
    public ResponseEntity<ApiResponse<Void>> forgotPassword(@RequestParam String email) {
        // Always acknowledge generically to avoid user enumeration. In production
        // a reset email with a time-limited token is sent when the account exists.
        userService.findByEmailOrNull(email);
        return ResponseEntity.ok(ApiResponse.ok("If an account exists, a reset link has been sent", null));
    }
}
