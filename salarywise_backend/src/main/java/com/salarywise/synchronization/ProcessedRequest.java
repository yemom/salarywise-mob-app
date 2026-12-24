package com.salarywise.synchronization;

import com.salarywise.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.ForeignKey;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;

/**
 * Tracks client-generated operation ids that have already been applied, so
 * retried offline operations are never applied twice.
 */
@Entity
@Table(name = "processed_requests", uniqueConstraints = {
    @UniqueConstraint(columnNames = { "user_id", "idempotency_key" })
})
@Getter
@Setter
public class ProcessedRequest {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "user_id", foreignKey = @ForeignKey(name = "fk_processed_user"))
    private User user;

    @Column(nullable = false, length = 200)
    private String idempotencyKey;

    @Column(nullable = false, length = 500)
    private String requestPath;

    @Column(nullable = false)
    private Integer responseStatus;

    @Column(nullable = false, updatable = false)
    private Instant createdAt = Instant.now();
}
