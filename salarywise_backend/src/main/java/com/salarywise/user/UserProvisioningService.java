package com.salarywise.user;

import com.salarywise.category.ExpenseCategory;
import com.salarywise.category.ExpenseCategoryRepository;
import com.salarywise.notification.NotificationPreference;
import com.salarywise.notification.NotificationPreferenceRepository;
import com.salarywise.notification.scheduler.FinancialAnalysisSchedule;
import com.salarywise.notification.scheduler.FinancialAnalysisScheduleRepository;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Sets up a newly registered user with default expense categories,
 * notification preferences and the 10-day analysis schedule.
 */
@Service
@RequiredArgsConstructor
public class UserProvisioningService {

    private final ExpenseCategoryRepository categoryRepository;
    private final NotificationPreferenceRepository preferenceRepository;
    private final FinancialAnalysisScheduleRepository scheduleRepository;

    public static final List<String> DEFAULT_CATEGORIES = List.of(
        "Food and groceries", "Transportation", "Rent", "Electricity", "Water",
        "Internet", "Mobile data", "Education", "Healthcare", "Entertainment",
        "Clothing", "Family support", "Debt", "Shopping", "Emergency expenses", "Other"
    );

    @Transactional
    public void provision(User user) {
        // Default categories (fixed for rent/utilities, variable for the rest)
        if (categoryRepository.findByUserIdOrderByNameAsc(user.getId()).isEmpty()) {
            for (String name : DEFAULT_CATEGORIES) {
                ExpenseCategory category = new ExpenseCategory();
                category.setUser(user);
                category.setName(name);
                category.setDefault(true);
                category.setCategoryType(isFixed(name)
                    ? ExpenseCategory.CategoryType.fixed
                    : ExpenseCategory.CategoryType.variable);
                categoryRepository.save(category);
            }
        }

        // Notification preferences
        if (preferenceRepository.findByUserId(user.getId()).isEmpty()) {
            NotificationPreference prefs = new NotificationPreference();
            prefs.setUser(user);
            preferenceRepository.save(prefs);
        }

        // 10-day analysis schedule
        if (scheduleRepository.findByUserId(user.getId()).isEmpty()) {
            FinancialAnalysisSchedule schedule = new FinancialAnalysisSchedule();
            schedule.setUser(user);
            schedule.setIntervalDays(10);
            schedule.setStatus(FinancialAnalysisSchedule.ScheduleStatus.ACTIVE);
            schedule.setNextAnalysisAt(Instant.now().plus(10, ChronoUnit.DAYS));
            scheduleRepository.save(schedule);
        }
    }

    private boolean isFixed(String name) {
        return switch (name) {
            case "Rent", "Electricity", "Water", "Internet", "Debt" -> true;
            default -> false;
        };
    }
}
