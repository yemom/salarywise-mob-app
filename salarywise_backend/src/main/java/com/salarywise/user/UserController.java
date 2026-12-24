package com.salarywise.user;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.user.dto.UserProfileDto;
import com.salarywise.user.dto.UserUpdateRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/users")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;
    private final UserRepository userRepository;

    @GetMapping("/me")
    public ResponseEntity<ApiResponse<UserProfileDto>> getMe(@AuthenticationPrincipal UserDetails userDetails) {
        User user = userService.findByEmail(userDetails.getUsername());
        UserProfileDto dto = new UserProfileDto(
            user.getId(), user.getFullName(), user.getEmail(), user.getCurrency(),
            user.getSalaryAmount(), user.getSalaryFrequency(), user.getSalaryPaymentDate(),
            user.getMonthlySavingsTarget(), user.isActive());
        return ResponseEntity.ok(ApiResponse.ok(dto));
    }

    @PutMapping("/me")
    public ResponseEntity<ApiResponse<UserProfileDto>> updateMe(@AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody UserUpdateRequest request) {
        User user = userService.findByEmail(userDetails.getUsername());
        User updated = userService.updateProfile(user.getId(), request.getFullName(),
            request.getEmail(), request.getCurrency());
        UserProfileDto dto = new UserProfileDto(
            updated.getId(), updated.getFullName(), updated.getEmail(), updated.getCurrency(),
            updated.getSalaryAmount(), updated.getSalaryFrequency(), updated.getSalaryPaymentDate(),
            updated.getMonthlySavingsTarget(), updated.isActive());
        return ResponseEntity.ok(ApiResponse.ok("Profile updated", dto));
    }

    @Transactional
    @DeleteMapping("/me")
    public ResponseEntity<ApiResponse<Void>> deleteMe(@AuthenticationPrincipal UserDetails userDetails) {
        User user = userService.findByEmail(userDetails.getUsername());
        userRepository.deleteById(user.getId());
        return ResponseEntity.ok(ApiResponse.ok("Account deleted", null));
    }
}
