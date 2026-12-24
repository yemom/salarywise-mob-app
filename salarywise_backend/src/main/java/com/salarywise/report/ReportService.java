package com.salarywise.report;

import com.salarywise.expense.Expense;
import com.salarywise.expense.ExpenseService;
import com.salarywise.income.Income;
import com.salarywise.income.IncomeService;
import com.salarywise.savings.Saving;
import com.salarywise.savings.SavingsService;
import com.lowagie.text.Document;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import java.io.ByteArrayOutputStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ReportService {

    private final IncomeService incomeService;
    private final ExpenseService expenseService;
    private final SavingsService savingsService;

    public record PeriodReport(
            Instant periodStart,
            Instant periodEnd,
            BigDecimal totalIncome,
            BigDecimal totalExpenses,
            BigDecimal totalSavings,
            BigDecimal netBalance,
            Map<String, BigDecimal> expensesByCategory,
            Map<String, BigDecimal> incomeByType) {}

    public PeriodReport report(Long userId, Instant start, Instant end) {
        BigDecimal income = incomeService.totalIncome(userId, start, end);
        BigDecimal expenses = expenseService.totalExpenses(userId, start, end);
        BigDecimal savings = savingsService.totalSavings(userId, start, end);
        BigDecimal net = income.subtract(expenses).subtract(savings);

        Map<String, BigDecimal> expensesByCategory = expenseService.getByUserAndDateRange(userId, start, end)
            .stream()
            .collect(Collectors.groupingBy(
                e -> e.getCategory() == null ? "Uncategorized" : e.getCategory().getName(),
                Collectors.reducing(BigDecimal.ZERO, Expense::getAmount, BigDecimal::add)));

        Map<String, BigDecimal> incomeByType = incomeService.getByUserAndDateRange(userId, start, end)
            .stream()
            .collect(Collectors.groupingBy(
                i -> i.getIncomeType().name(),
                Collectors.reducing(BigDecimal.ZERO, Income::getAmount, BigDecimal::add)));

        return new PeriodReport(start, end, income, expenses, savings, net,
            expensesByCategory, incomeByType);
    }

    public PeriodReport monthlyReport(Long userId, int year, int month) {
        LocalDate startDate = LocalDate.of(year, month, 1);
        LocalDate endDate = startDate.withDayOfMonth(startDate.lengthOfMonth());
        return report(userId, startDate.atStartOfDay().toInstant(ZoneOffset.UTC),
            endDate.atTime(23, 59, 59).toInstant(ZoneOffset.UTC));
    }

    public PeriodReport annualReport(Long userId, int year) {
        LocalDate start = LocalDate.of(year, 1, 1);
        LocalDate end = LocalDate.of(year, 12, 31);
        return report(userId, start.atStartOfDay().toInstant(ZoneOffset.UTC),
            end.atTime(23, 59, 59).toInstant(ZoneOffset.UTC));
    }

    // ------------------------------------------------------------------
    // CSV export
    // ------------------------------------------------------------------
    public String exportExpensesCsv(Long userId, Instant start, Instant end) {
        StringBuilder sb = new StringBuilder("Date,Title,Category,Amount,PaymentMethod,Recurring\n");
        for (Expense e : expenseService.getByUserAndDateRange(userId, start, end)) {
            sb.append(csv(e.getTransactionDate().toString())).append(',')
              .append(csv(e.getTitle())).append(',')
              .append(csv(e.getCategory() == null ? "Uncategorized" : e.getCategory().getName())).append(',')
              .append(e.getAmount().setScale(2, RoundingMode.HALF_UP)).append(',')
              .append(csv(e.getPaymentMethod())).append(',')
              .append(e.getRecurring()).append('\n');
        }
        return sb.toString();
    }

    public String exportSavingsCsv(Long userId, Instant start, Instant end) {
        StringBuilder sb = new StringBuilder("Date,Amount,Type,Goal,Description\n");
        for (Saving s : savingsService.getByUserAndDateRange(userId, start, end)) {
            sb.append(csv(s.getTransactionDate().toString())).append(',')
              .append(s.getAmount().setScale(2, RoundingMode.HALF_UP)).append(',')
              .append(csv(s.getSavingsType().name())).append(',')
              .append(s.getGoal() == null ? "" : csv(s.getGoal().getTitle())).append(',')
              .append(csv(s.getDescription())).append('\n');
        }
        return sb.toString();
    }

    // ------------------------------------------------------------------
    // PDF export
    // ------------------------------------------------------------------
    public byte[] exportPdf(Long userId, String title, Instant start, Instant end) {
        PeriodReport report = report(userId, start, end);
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        Document document = new Document(PageSize.A4, 36, 36, 36, 36);
        try {
            PdfWriter.getInstance(document, out);
            document.open();

            Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 20);
            Font headerFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12);
            Font bodyFont = FontFactory.getFont(FontFactory.HELVETICA, 11);

            Paragraph heading = new Paragraph("SalaryWise AI - " + title, titleFont);
            heading.setAlignment(Element.ALIGN_CENTER);
            document.add(heading);
            document.add(new Paragraph("Period: " + report.periodStart() + " to " + report.periodEnd(),
                bodyFont));
            document.add(new Paragraph(" "));

            PdfPTable summary = new PdfPTable(2);
            summary.setWidthPercentage(100);
            addRow(summary, "Total Income", money(report.totalIncome()), headerFont, bodyFont);
            addRow(summary, "Total Expenses", money(report.totalExpenses()), headerFont, bodyFont);
            addRow(summary, "Total Savings", money(report.totalSavings()), headerFont, bodyFont);
            addRow(summary, "Net Balance", money(report.netBalance()), headerFont, bodyFont);
            document.add(summary);

            document.add(new Paragraph(" "));
            document.add(new Paragraph("Expenses by Category", headerFont));
            PdfPTable categories = new PdfPTable(2);
            categories.setWidthPercentage(100);
            for (Map.Entry<String, BigDecimal> entry : report.expensesByCategory().entrySet()) {
                addRow(categories, entry.getKey(), money(entry.getValue()), headerFont, bodyFont);
            }
            if (report.expensesByCategory().isEmpty()) {
                categories.addCell(new PdfPCell(new Paragraph("No expenses in this period", bodyFont)));
            }
            document.add(categories);

            Paragraph footer = new Paragraph(
                "\nGenerated by SalaryWise AI on " + LocalDate.now(), bodyFont);
            document.add(footer);
            document.close();
        } catch (Exception e) {
            throw new IllegalStateException("Failed to generate PDF report", e);
        }
        return out.toByteArray();
    }

    private void addRow(PdfPTable table, String label, String value, Font headerFont, Font bodyFont) {
        PdfPCell labelCell = new PdfPCell(new Paragraph(label, headerFont));
        PdfPCell valueCell = new PdfPCell(new Paragraph(value, bodyFont));
        table.addCell(labelCell);
        table.addCell(valueCell);
    }

    private String money(BigDecimal amount) {
        return amount.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }

    private String csv(String value) {
        if (value == null) return "";
        if (value.contains(",") || value.contains("\"") || value.contains("\n")) {
            return "\"" + value.replace("\"", "\"\"") + "\"";
        }
        return value;
    }
}
