
import 'package:drift/drift.dart';
import 'expense_categories_table.dart';

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text()();

  IntColumn get amount => integer()();

  IntColumn get categoryId => integer().references(ExpenseCategories, #id)();

  DateTimeColumn get date => dateTime()();

  TextColumn get paymentMethod => text()();

  TextColumn get description => text().nullable()();

  BoolColumn get isRecurring => boolean().withDefault(const Constant(false))();

  TextColumn get dedupKey => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


