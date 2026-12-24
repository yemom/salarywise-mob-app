package com.salarywise.notification;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.notification.engine.FinancialNotificationEngine;
import com.salarywise.notification.service.NotificationService;
import com.salarywise.security.CurrentUser;
import com.salarywise.user.User;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/notifications")
@RequiredArgsConstructor
public class NotificationController {

    private final NotificationRepository notificationRepository;
    private final NotificationService notificationService;
    private final FinancialNotificationEngine notificationEngine;

    @GetMapping
    public ResponseEntity<ApiResponse<Page<NotificationDto>>> list(@CurrentUser User currentUser,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Pageable pageable = PageRequest.of(page, Math.min(size, 100));
        Page<NotificationDto> result = notificationRepository
            .findByUserIdOrderByDetectedAtDesc(currentUser.getId(), pageable)
            .map(NotificationDto::fromEntity);
        return ResponseEntity.ok(ApiResponse.ok(result));
    }

    @GetMapping("/unread")
    public ResponseEntity<ApiResponse<List<NotificationDto>>> unread(@CurrentUser User currentUser) {
        List<NotificationDto> unread = notificationRepository
            .findByUserIdAndIsReadFalseOrderByDetectedAtDesc(currentUser.getId())
            .stream().map(NotificationDto::fromEntity).toList();
        return ResponseEntity.ok(ApiResponse.ok(unread));
    }

    @PutMapping("/{id}/read")
    @Transactional
    public ResponseEntity<ApiResponse<Void>> markRead(@CurrentUser User currentUser, @PathVariable Long id) {
        notificationRepository.findByIdAndUserId(id, currentUser.getId()).ifPresent(n -> {
            n.setIsRead(true);
            notificationRepository.save(n);
        });
        return ResponseEntity.ok(ApiResponse.ok("Notification marked read", null));
    }

    @PutMapping("/read-all")
    @Transactional
    public ResponseEntity<ApiResponse<Void>> markAllRead(@CurrentUser User currentUser) {
        List<Notification> unread = notificationRepository
            .findByUserIdAndIsReadFalseOrderByDetectedAtDesc(currentUser.getId());
        unread.forEach(n -> n.setIsRead(true));
        notificationRepository.saveAll(unread);
        return ResponseEntity.ok(ApiResponse.ok("All notifications marked read", null));
    }

    @GetMapping("/preferences")
    public ResponseEntity<ApiResponse<NotificationPreference>> getPreferences(@CurrentUser User currentUser) {
        return ResponseEntity.ok(ApiResponse.ok(notificationEngine.getOrCreatePreferences(currentUser)));
    }

    @PutMapping("/preferences")
    public ResponseEntity<ApiResponse<NotificationPreference>> updatePreferences(
            @CurrentUser User currentUser, @RequestBody NotificationPreference updates) {
        NotificationPreference saved = notificationEngine.updatePreferences(currentUser, updates);
        return ResponseEntity.ok(ApiResponse.ok("Preferences updated", saved));
    }

    @PostMapping("/register-device")
    public ResponseEntity<ApiResponse<Void>> registerDevice(@CurrentUser User currentUser,
            @RequestBody DeviceRegistration request) {
        notificationService.registerDevice(currentUser, request.fcmToken(), request.deviceType());
        return ResponseEntity.ok(ApiResponse.ok("Device registered", null));
    }

    @DeleteMapping("/unregister-device")
    public ResponseEntity<ApiResponse<Void>> unregisterDevice(@CurrentUser User currentUser,
            @RequestBody DeviceRegistration request) {
        notificationService.unregisterDevice(currentUser.getId(), request.fcmToken());
        return ResponseEntity.ok(ApiResponse.ok("Device unregistered", null));
    }

    public record DeviceRegistration(String fcmToken, String deviceType) {}

    public record NotificationDto(
            Long id, String title, String message, String notificationType, String priority,
            String relatedCategory, Long relatedTransactionId, java.math.BigDecimal actualAmount,
            java.math.BigDecimal expectedAmount, String currency, boolean isRead,
            String deliveryStatus, String detectedAt) {
        public static NotificationDto fromEntity(Notification n) {
            return new NotificationDto(n.getId(), n.getTitle(), n.getMessage(),
                n.getNotificationType().name(), n.getPriority().name(), n.getRelatedCategory(),
                n.getRelatedTransactionId(), n.getActualAmount(), n.getExpectedAmount(),
                n.getCurrency(), Boolean.TRUE.equals(n.getIsRead()), n.getDeliveryStatus().name(),
                n.getDetectedAt().toString());
        }
    }
}
