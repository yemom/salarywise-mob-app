
import 'package:drift/drift.dart';
import 'expense_categories_table.dart';

class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get categoryId =>
      integer().nullable().references(ExpenseCategories, #id)();

  /// Denormalized category name for display and sync payloads.
  TextColumn get categoryName => text().withDefault(const Constant(''))();

  IntColumn get allocatedAmount => integer()();

  DateTimeColumn get periodStart => dateTime()();

  DateTimeColumn get periodEnd => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}


