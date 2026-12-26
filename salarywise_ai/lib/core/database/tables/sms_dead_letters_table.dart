import 'package:drift/drift.dart';

class SmsDeadLetters extends Table {
  TextColumn get id => text()();
  TextColumn get nativeQueueKey => text().unique()();
  TextColumn get providerId => text().nullable()();
  TextColumn get sender => text()();
  TextColumn get processingStatus =>
      text().withDefault(const Constant('retrying'))(); // retrying, dead_letter, permanently_rejected, dismissed, resolved
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get firstReceivedAt => dateTime()();
  DateTimeColumn get lastAttemptedAt => dateTime()();
  DateTimeColumn get nextRetryAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  TextColumn get diagnosticInfo => text().nullable()();
  BoolColumn get needsManualReview =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
