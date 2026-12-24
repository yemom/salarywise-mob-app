package com.salarywise.user;

import com.salarywise.common.exceptions.ApiException;
import com.salarywise.common.exceptions.ErrorCode;
import com.salarywise.common.exceptions.ResourceNotFoundException;
import java.math.BigDecimal;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class UserService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Transactional
    public User register(String fullName, String email, String rawPassword) {
        if (userRepository.existsByEmail(email)) {
            throw new ApiException("Email already registered", ErrorCode.EMAIL_ALREADY_EXISTS, 409);
        }
        User user = new User();
        user.setFullName(fullName);
        user.setEmail(email);
        user.setPasswordHash(passwordEncoder.encode(rawPassword));
        user.setRoles(new java.util.LinkedHashSet<>(java.util.List.of(User.Role.USER)));
        return userRepository.save(user);
    }

    public User findByEmail(String email) {
        return userRepository.findByEmail(email)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + email));
    }

    public java.util.Optional<User> findByEmailOrNull(String email) {
        return userRepository.findByEmail(email);
    }

    public User findById(Long id) {
        return userRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + id));
    }

    public boolean credentialsMatch(String rawPassword, String encodedPassword) {
        return passwordEncoder.matches(rawPassword, encodedPassword);
    }

    @Transactional
    public User updateProfile(Long userId, String fullName, String currency) {
        User user = findById(userId);
        if (fullName != null) user.setFullName(fullName);
        if (currency != null) user.setCurrency(currency);
        return userRepository.save(user);
    }

    @Transactional
    public User updateProfile(Long userId, String fullName, String email, String currency) {
        User user = findById(userId);
        if (fullName != null) user.setFullName(fullName);
        if (email != null && !email.equalsIgnoreCase(user.getEmail())) {
            if (userRepository.existsByEmail(email)) {
                throw new ApiException("Email already registered", ErrorCode.EMAIL_ALREADY_EXISTS, 409);
            }
            user.setEmail(email);
        }
        if (currency != null) user.setCurrency(currency);
        return userRepository.save(user);
    }

    @Transactional
    public User updateSalaryProfile(Long userId, BigDecimal salaryAmount, String salaryFrequency,
            Integer salaryPaymentDate, BigDecimal monthlySavingsTarget) {
        User user = findById(userId);
        if (salaryAmount != null) user.setSalaryAmount(salaryAmount);
        if (salaryFrequency != null) user.setSalaryFrequency(salaryFrequency);
        if (salaryPaymentDate != null) user.setSalaryPaymentDate(salaryPaymentDate);
        if (monthlySavingsTarget != null) user.setMonthlySavingsTarget(monthlySavingsTarget);
        return userRepository.save(user);
    }

    @Transactional
    public void changePassword(Long userId, String newRawPassword) {
        User user = findById(userId);
        user.setPasswordHash(passwordEncoder.encode(newRawPassword));
        userRepository.save(user);
    }
}
