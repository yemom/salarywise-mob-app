package com.salarywise.category;

import com.salarywise.common.dto.ApiResponse;
import com.salarywise.security.CurrentUser;
import com.salarywise.user.User;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/expense-categories")
@RequiredArgsConstructor
public class ExpenseCategoryController {

    private final ExpenseCategoryService categoryService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<ExpenseCategory>>> listCategories(@CurrentUser User currentUser) {
        return ResponseEntity.ok(ApiResponse.ok(categoryService.getByUser(currentUser.getId())));
    }

    @GetMapping("/defaults")
    public ResponseEntity<ApiResponse<List<ExpenseCategory>>> defaultCategories(@CurrentUser User currentUser) {
        return ResponseEntity.ok(ApiResponse.ok(categoryService.getDefaults(currentUser.getId())));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<ExpenseCategory>> getCategory(@CurrentUser User currentUser, @PathVariable Long id) {
        ExpenseCategory category = categoryService.getById(id);
        ensureOwner(category, currentUser);
        return ResponseEntity.ok(ApiResponse.ok(category));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<ExpenseCategory>> createCategory(@CurrentUser User currentUser,
            @Valid @RequestBody CategoryRequest request) {
        ExpenseCategory category = categoryService.create(currentUser.getId(), request.name(),
            request.type(), request.isDefault());
        return ResponseEntity.ok(ApiResponse.ok("Category created", category));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<ExpenseCategory>> updateCategory(@CurrentUser User currentUser,
            @PathVariable Long id, @Valid @RequestBody CategoryRequest request) {
        ensureOwner(categoryService.getById(id), currentUser);
        ExpenseCategory category = categoryService.update(id, request.name(), request.type(), request.isDefault());
        return ResponseEntity.ok(ApiResponse.ok("Category updated", category));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteCategory(@CurrentUser User currentUser, @PathVariable Long id) {
        ensureOwner(categoryService.getById(id), currentUser);
        categoryService.delete(id);
        return ResponseEntity.ok(ApiResponse.ok("Category deleted", null));
    }

    private static void ensureOwner(ExpenseCategory category, User currentUser) {
        if (category.getUser() == null || !category.getUser().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("Access denied");
        }
    }

    public record CategoryRequest(String name, ExpenseCategory.CategoryType type, boolean isDefault) {}
}
