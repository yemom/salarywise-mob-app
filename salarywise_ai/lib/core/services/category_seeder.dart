import 'package:drift/drift.dart' show Value;
import 'package:salarywise_ai/core/database/salarywise_database.dart';

/// Seeds the database with the default expense categories on first launch.
class CategorySeeder {
  CategorySeeder._();

  /// Default categories with color + icon metadata.
  static const List<({String name, String color, String icon})> defaults = [
    (name: 'Food and groceries', color: '#F59E0B', icon: 'shopping_basket'),
    (name: 'Transportation', color: '#3B82F6', icon: 'directions_bus'),
    (name: 'House rent', color: '#8B5CF6', icon: 'home'),
    (name: 'Electricity', color: '#F97316', icon: 'bolt'),
    (name: 'Water', color: '#06B6D4', icon: 'water_drop'),
    (name: 'Internet', color: '#6366F1', icon: 'wifi'),
    (name: 'Mobile data', color: '#EC4899', icon: 'smartphone'),
    (name: 'Education', color: '#10B981', icon: 'school'),
    (name: 'Healthcare', color: '#EF4444', icon: 'local_hospital'),
    (name: 'Clothing', color: '#A855F7', icon: 'checkroom'),
    (name: 'Entertainment', color: '#F43F5E', icon: 'movie'),
    (name: 'Family support', color: '#14B8A6', icon: 'family_restroom'),
    (name: 'Debt payments', color: '#DC2626', icon: 'credit_card'),
    (name: 'Shopping', color: '#EAB308', icon: 'shopping_bag'),
    (name: 'Emergency expenses', color: '#B91C1C', icon: 'emergency'),
    (name: 'Personal expenses', color: '#64748B', icon: 'person'),
    (name: 'Transfers', color: '#0EA5E9', icon: 'swap_horiz'),
    (name: 'Banking fees', color: '#64748B', icon: 'account_balance'),
    (name: 'Other', color: '#94A3B8', icon: 'receipt'),
  ];

  /// Insert the default categories if none exist.
  static Future<void> seedIfEmpty(SalaryWiseDatabase db) async {
    final existing = await db.getAllExpenseCategories();
    if (existing.isNotEmpty) return;
    for (final category in defaults) {
      await db.insertExpenseCategory(ExpenseCategoriesCompanion(
        name: Value(category.name),
        color: Value(category.color),
        icon: Value(category.icon),
        isDefault: const Value(true),
      ));
    }
  }
}
