
import 'package:drift/drift.dart';

class SavingsGoals extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text()();

  IntColumn get targetAmount => integer()();

  IntColumn get currentAmount => integer().withDefault(const Constant(0))();

  DateTimeColumn get targetDate => dateTime().nullable()();

  TextColumn get status => text().withDefault(const Constant('active'))();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


