
import 'package:drift/drift.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  TextColumn get currency => text().withDefault(const Constant('ETB'))();

  IntColumn get salaryAmount => integer().nullable()();

  TextColumn get salaryFrequency => text().withDefault(const Constant('monthly'))();

  IntColumn get salaryPaymentDate => integer().withDefault(const Constant(1))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}


