import 'package:drift/drift.dart';

class OwnAccountTransfers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceAccount => text()();
  TextColumn get destinationAccount => text()();
  IntColumn get amountMinor => integer()();
  IntColumn get feeMinor => integer().withDefault(const Constant(0))();
  DateTimeColumn get transferDate => dateTime()();
  TextColumn get reference => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('confirmed'))();
  TextColumn get dedupKey => text().unique()();
  IntColumn get feeExpenseId => integer().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
