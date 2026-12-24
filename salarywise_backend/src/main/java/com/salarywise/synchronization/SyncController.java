package com.salarywise.synchronization;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.security.CurrentUser;
import com.salarywise.user.User;
import jakarta.validation.Valid;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/sync")
@RequiredArgsConstructor
public class SyncController {

    private final SyncService syncService;

    @PostMapping("/push")
    public ResponseEntity<ApiResponse<SyncDtos.SyncPushResponse>> push(@CurrentUser User currentUser,
            @Valid @RequestBody SyncDtos.SyncPushRequest request) {
        return ResponseEntity.ok(ApiResponse.ok(
            syncService.push(currentUser.getId(), request.operations())));
    }

    @GetMapping("/pull")
    public ResponseEntity<ApiResponse<SyncDtos.SyncPullResponse>> pull(@CurrentUser User currentUser,
            @RequestParam(required = false) Instant since) {
        return ResponseEntity.ok(ApiResponse.ok(syncService.pull(currentUser.getId(), since)));
    }
}
