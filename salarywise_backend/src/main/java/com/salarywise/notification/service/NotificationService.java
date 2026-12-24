package com.salarywise.notification.service;

import com.salarywise.notification.DeviceToken;
import com.salarywise.notification.DeviceTokenRepository;
import com.salarywise.notification.Notification;
import com.salarywise.notification.NotificationRepository;
import com.salarywise.notification.fcm.FcmService;
import com.salarywise.user.User;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Persists notifications, enforces deduplication/cooldown and delivers push
 * messages. A notification is always saved before delivery is attempted.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class NotificationService {

    private final NotificationRepository notificationRepository;
    private final DeviceTokenRepository deviceTokenRepository;
    private final FcmService fcmService;

    @Value("${notification.dedup-window-minutes:120}")
    private long dedupWindowMinutes;

    /**
     * Create a notification unless an identical one was recently sent.
     *
     * @return the saved notification, or empty if suppressed by deduplication
     */
    @Transactional
    public Optional<Notification> createIfNotDuplicate(User user, Notification.NotificationType type,
            Notification.Priority priority, String title, String message, String dedupKey,
            String relatedCategory, Long relatedTransactionId, BigDecimal actualAmount,
            BigDecimal expectedAmount, String currency) {

        Instant dedupWindowStart = Instant.now().minusSeconds(dedupWindowMinutes * 60);
        if (notificationRepository.existsByUserIdAndDeduplicationKeyAndDetectedAtAfter(
                user.getId(), dedupKey, dedupWindowStart)) {
            log.debug("Notification suppressed by deduplication: {}", dedupKey);
            return Optional.empty();
        }

        Notification notification = new Notification();
        notification.setUser(user);
        notification.setTitle(title);
        notification.setMessage(message);
        notification.setNotificationType(type);
        notification.setPriority(priority);
        notification.setRelatedCategory(relatedCategory);
        notification.setRelatedTransactionId(relatedTransactionId);
        notification.setActualAmount(actualAmount);
        notification.setExpectedAmount(expectedAmount);
        notification.setCurrency(currency == null ? "ETB" : currency);
        notification.setDeduplicationKey(dedupKey);
        notification.setDetectedAt(Instant.now());
        notification.setIsRead(false);
        notification.setDeliveryStatus(Notification.DeliveryStatus.PENDING);

        Notification saved = notificationRepository.save(notification);

        // Deliver AFTER persisting
        deliver(saved);
        return Optional.of(notificationRepository.save(saved));
    }

    /**
     * Deliver a notification through FCM to all active devices of the owner.
     * Invalid tokens are deactivated.
     */
    @Transactional
    public void deliver(Notification notification) {
        List<DeviceToken> tokens = deviceTokenRepository
            .findByUserIdAndActiveTrue(notification.getUser().getId());
        if (tokens.isEmpty()) {
            notification.setDeliveryStatus(Notification.DeliveryStatus.NO_DEVICE);
            return;
        }
        if (!fcmService.isAvailable()) {
            notification.setDeliveryStatus(Notification.DeliveryStatus.FAILED);
            return;
        }
        boolean anySent = false;
        String channelId = notification.getPriority() == Notification.Priority.CRITICAL
            ? "salarywise_critical_alerts"
            : (notification.getPriority() == Notification.Priority.HIGH
                || notification.getPriority() == Notification.Priority.WARNING
                ? "salarywise_alerts"
                : "salarywise_general");
        Map<String, String> data = Map.of(
            "notificationId", notification.getId().toString(),
            "type", notification.getNotificationType().name(),
            "priority", notification.getPriority().name(),
            "channelId", channelId);
        for (DeviceToken token : tokens) {
            FcmService.PushOutcome outcome = fcmService.sendPushWithResult(
                token.getFcmToken(), notification.getTitle(), notification.getMessage(), data, channelId);
            if (outcome == FcmService.PushOutcome.SENT) {
                anySent = true;
            } else if (outcome == FcmService.PushOutcome.INVALID_TOKEN) {
                token.setActive(false);
                token.setUpdatedAt(Instant.now());
                deviceTokenRepository.save(token);
            }
        }
        notification.setDeliveryStatus(anySent
            ? Notification.DeliveryStatus.SENT
            : Notification.DeliveryStatus.FAILED);
        notification.setSentAt(anySent ? Instant.now() : null);
    }

    @Transactional
    public void registerDevice(User user, String fcmToken, String deviceType) {
        Optional<DeviceToken> existing = deviceTokenRepository.findByFcmToken(fcmToken);
        DeviceToken token = existing.orElseGet(DeviceToken::new);
        token.setUser(user);
        token.setFcmToken(fcmToken);
        token.setDeviceType(deviceType == null ? "android" : deviceType);
        token.setActive(true);
        token.setUpdatedAt(Instant.now());
        deviceTokenRepository.save(token);
    }

    @Transactional
    public void unregisterDevice(Long userId, String fcmToken) {
        deviceTokenRepository.findByFcmToken(fcmToken).ifPresent(t -> {
            if (t.getUser().getId().equals(userId)) {
                t.setActive(false);
                t.setUpdatedAt(Instant.now());
                deviceTokenRepository.save(t);
            }
        });
    }
}
