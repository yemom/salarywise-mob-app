package com.salarywise.report;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.security.CurrentUser;
import com.salarywise.user.User;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/reports")
@RequiredArgsConstructor
public class ReportController {

    private final ReportService reportService;

    @GetMapping("/monthly")
    public ResponseEntity<ApiResponse<ReportService.PeriodReport>> monthly(
            @CurrentUser User currentUser,
            @RequestParam int year, @RequestParam int month) {
        return ResponseEntity.ok(ApiResponse.ok(reportService.monthlyReport(currentUser.getId(), year, month)));
    }

    @GetMapping("/annual")
    public ResponseEntity<ApiResponse<ReportService.PeriodReport>> annual(
            @CurrentUser User currentUser, @RequestParam int year) {
        return ResponseEntity.ok(ApiResponse.ok(reportService.annualReport(currentUser.getId(), year)));
    }

    @GetMapping("/expenses")
    public ResponseEntity<ApiResponse<ReportService.PeriodReport>> expenses(
            @CurrentUser User currentUser, @RequestParam Instant start, @RequestParam Instant end) {
        return ResponseEntity.ok(ApiResponse.ok(reportService.report(currentUser.getId(), start, end)));
    }

    @GetMapping("/savings")
    public ResponseEntity<ApiResponse<ReportService.PeriodReport>> savings(
            @CurrentUser User currentUser, @RequestParam Instant start, @RequestParam Instant end) {
        return ResponseEntity.ok(ApiResponse.ok(reportService.report(currentUser.getId(), start, end)));
    }

    @GetMapping("/export/expenses.csv")
    public ResponseEntity<byte[]> exportExpensesCsv(@CurrentUser User currentUser,
            @RequestParam Instant start, @RequestParam Instant end) {
        String csv = reportService.exportExpensesCsv(currentUser.getId(), start, end);
        return ResponseEntity.ok()
            .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"expenses.csv\"")
            .contentType(MediaType.parseMediaType("text/csv"))
            .body(csv.getBytes(java.nio.charset.StandardCharsets.UTF_8));
    }

    @GetMapping("/export/savings.csv")
    public ResponseEntity<byte[]> exportSavingsCsv(@CurrentUser User currentUser,
            @RequestParam Instant start, @RequestParam Instant end) {
        String csv = reportService.exportSavingsCsv(currentUser.getId(), start, end);
        return ResponseEntity.ok()
            .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"savings.csv\"")
            .contentType(MediaType.parseMediaType("text/csv"))
            .body(csv.getBytes(java.nio.charset.StandardCharsets.UTF_8));
    }

    @GetMapping("/export/report.pdf")
    public ResponseEntity<byte[]> exportPdf(@CurrentUser User currentUser,
            @RequestParam(defaultValue = "Financial Report") String title,
            @RequestParam Instant start, @RequestParam Instant end) {
        byte[] pdf = reportService.exportPdf(currentUser.getId(), title, start, end);
        return ResponseEntity.ok()
            .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"salarywise-report.pdf\"")
            .contentType(MediaType.APPLICATION_PDF)
            .body(pdf);
    }
}
