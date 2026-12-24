
import 'package:drift/drift.dart';
import 'savings_goals_table.dart';

class Savings extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get amount => integer()();

  DateTimeColumn get date => dateTime()();

  TextColumn get savingsType => text().withDefault(const Constant('manual'))();

  IntColumn get goalId => integer().nullable().references(SavingsGoals, #id)();

  TextColumn get description => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


