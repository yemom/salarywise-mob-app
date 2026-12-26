import 'package:drift/drift.dart';

class TransactionAdjustments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get adjustmentType => text()(); // refund | reversal
  TextColumn get originalLedgerType => text()(); // expense | income
  IntColumn get originalLedgerId => integer()();
  IntColumn get originalAmountMinor => integer()();
  IntColumn get adjustedAmountMinor => integer()();
  IntColumn get remainingAmountMinor => integer()();
  TextColumn get reference => text().nullable()();
  DateTimeColumn get adjustmentDate => dateTime()();
  TextColumn get status => text().withDefault(const Constant('confirmed'))();
  TextColumn get dedupKey => text().unique()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
