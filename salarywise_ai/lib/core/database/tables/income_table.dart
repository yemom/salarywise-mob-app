
import 'package:drift/drift.dart';

class Income extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text()();

  IntColumn get amount => integer()();

  TextColumn get category => text()();

  DateTimeColumn get date => dateTime()();

  TextColumn get description => text().nullable()();

  TextColumn get incomeType => text()();

  TextColumn get status => text().withDefault(const Constant('received'))();

  TextColumn get dedupKey => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


