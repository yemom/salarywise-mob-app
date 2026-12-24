package com.salarywise.notification.fcm;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.AndroidConfig;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.Message;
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

    /**
     * Send a push notification to a device token.
     *
     * @return true if delivered to FCM, false otherwise
     */
    public boolean sendPush(String fcmToken, String title, String body, java.util.Map<String, String> data) {
        if (!initialized) {
            return false;
        }
        try {
            Message.Builder builder = Message.builder()
                .setToken(fcmToken)
                .setNotification(Notification.builder().setTitle(title).setBody(body).build())
                .setAndroidConfig(AndroidConfig.builder()
                    .setPriority(AndroidConfig.Priority.HIGH)
                    .build());
            if (data != null) {
                builder.putAllData(data);
            }
            String response = FirebaseMessaging.getInstance().send(builder.build());
            log.debug("FCM message sent: {}", response);
            return true;
        } catch (Exception e) {
            log.warn("FCM send failed for token {}...: {}", maskToken(fcmToken), e.getMessage());
            return false;
        }
    }

    private String maskToken(String token) {
        if (token == null || token.length() < 10) return "***";
        return token.substring(0, 6) + "..." + token.substring(token.length() - 4);
    }
}
