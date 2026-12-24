package com.salarywise.notification;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface NotificationRepository extends JpaRepository<Notification, Long> {

    Page<Notification> findByUserIdOrderByDetectedAtDesc(Long userId, Pageable pageable);

    List<Notification> findByUserIdAndIsReadFalseOrderByDetectedAtDesc(Long userId);

    long countByUserIdAndIsReadFalse(Long userId);

    Optional<Notification> findByIdAndUserId(Long id, Long userId);

    boolean existsByUserIdAndDeduplicationKeyAndDetectedAtAfter(
            Long userId, String deduplicationKey, Instant after);

    List<Notification> findByUserIdAndDeduplicationKey(Long userId, String deduplicationKey);

    List<Notification> findByUserIdAndDetectedAtAfterOrderByDetectedAtDesc(Long userId, Instant after);
}
