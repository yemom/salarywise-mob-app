
import 'package:drift/drift.dart';

class ExpenseCategories extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  TextColumn get categoryType => text().withDefault(const Constant('expense'))();

  TextColumn get color => text().withDefault(const Constant('#3B82F6'))();

  TextColumn get icon => text().withDefault(const Constant('receipt'))();

  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}


