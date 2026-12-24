package com.salarywise.notification.fcm;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.AndroidConfig;
import com.google.firebase.messaging.AndroidNotification;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.MessagingErrorCode;
import com.google.firebase.messaging.Notification;
import jakarta.annotation.PostConstruct;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

/**
 * Firebase Cloud Messaging wrapper. Degrades gracefully: if Firebase
 * credentials are not configured the application still works and push
 * delivery is reported as unavailable (notifications remain stored for
 * in-app delivery).
 */
@Slf4j
@Service
public class FcmService {

    public enum PushOutcome {
        SENT, FAILED, INVALID_TOKEN, UNAVAILABLE
    }

    @Value("${firebase.credentials.path:}")
    private String credentialsPath;

    @Value("${firebase.credentials.project-id:}")
    private String projectId;

    private boolean initialized = false;

    @PostConstruct
    public void init() {
        if (credentialsPath == null || credentialsPath.isBlank()) {
            log.warn("Firebase credentials not configured; FCM push disabled (in-app notifications still work)");
            return;
        }
        try (InputStream serviceAccount = new FileInputStream(credentialsPath)) {
            FirebaseOptions options = FirebaseOptions.builder()
                .setCredentials(GoogleCredentials.fromStream(serviceAccount))
                .setProjectId(projectId == null || projectId.isBlank() ? null : projectId)
                .build();
            if (FirebaseApp.getApps().isEmpty()) {
                FirebaseApp.initializeApp(options);
            }
            initialized = true;
            log.info("Firebase Admin SDK initialized");
        } catch (IOException e) {
            log.error("Failed to initialize Firebase Admin SDK: {}", e.getMessage());
        }
    }

    public boolean isAvailable() {
        return initialized;
    }

    public boolean sendPush(String fcmToken, String title, String body, java.util.Map<String, String> data) {
        return sendPushWithResult(fcmToken, title, body, data, "salarywise_alerts") == PushOutcome.SENT;
    }

    /**
     * Send a push notification to a device token with explicit Android channel and priority.
     */
    public PushOutcome sendPushWithResult(String fcmToken, String title, String body,
            java.util.Map<String, String> data, String androidChannelId) {
        if (!initialized) {
            return PushOutcome.UNAVAILABLE;
        }
        try {
            AndroidConfig.Builder androidBuilder = AndroidConfig.builder()
                .setPriority(AndroidConfig.Priority.HIGH)
                .setNotification(AndroidNotification.builder()
                    .setChannelId(androidChannelId)
                    .setSound("default")
                    .build());

            Message.Builder builder = Message.builder()
                .setToken(fcmToken)
                .setNotification(Notification.builder().setTitle(title).setBody(body).build())
                .setAndroidConfig(androidBuilder.build());
            if (data != null) {
                builder.putAllData(data);
            }
            String response = FirebaseMessaging.getInstance().send(builder.build());
            log.debug("FCM message sent: {}", response);
            return PushOutcome.SENT;
        } catch (FirebaseMessagingException e) {
            MessagingErrorCode code = e.getMessagingErrorCode();
            log.warn("FCM send failed ({}) for token {}...: {}", code, maskToken(fcmToken), e.getMessage());
            if (code == MessagingErrorCode.UNREGISTERED || code == MessagingErrorCode.INVALID_ARGUMENT) {
                return PushOutcome.INVALID_TOKEN;
            }
            return PushOutcome.FAILED;
        } catch (Exception e) {
            log.warn("FCM send failed for token {}...: {}", maskToken(fcmToken), e.getMessage());
            return PushOutcome.FAILED;
        }
    }

    private String maskToken(String token) {
        if (token == null || token.length() < 10) return "***";
        return token.substring(0, 6) + "..." + token.substring(token.length() - 4);
    }
}
