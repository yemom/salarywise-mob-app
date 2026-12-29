import 'package:drift/drift.dart';

class SmsPendingTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get providerId => text()();
  TextColumn get sender => text()();
  TextColumn get transactionReference => text().nullable()();
  TextColumn get direction => text()(); // debit/credit/unknown
  TextColumn get transactionType => text()();
  IntColumn get amountMinor => integer()();
  IntColumn get serviceFeeMinor => integer().nullable()();
  IntColumn get vatMinor => integer().nullable()();
  IntColumn get additionalFeesMinor => integer().nullable()();
  IntColumn get totalDeductedMinor => integer().nullable()();
  IntColumn get balanceMinor => integer().nullable()();
  TextColumn get currency => text().withDefault(const Constant('ETB'))();
  TextColumn get counterparty => text().nullable()();
  TextColumn get accountIdentifier => text().nullable()();
  DateTimeColumn get transactionDate => dateTime()();
  DateTimeColumn get receivedAt => dateTime().nullable()();
  TextColumn get description => text().nullable()();
  RealColumn get confidence => real().withDefault(const Constant(0.0))();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending/confirmed/rejected
  TextColumn get dedupKey => text().unique()();
  TextColumn get rawMessage => text().nullable()(); // minimized/optional
  TextColumn get validationWarnings => text().withDefault(const Constant('[]'))();
  TextColumn get confirmedLedgerType => text().nullable()(); // income/expense/own_transfer/refund/reversal
  IntColumn get confirmedLedgerId => integer().nullable()();
  TextColumn get nativeQueueKey => text().nullable()();
  TextColumn get processingStatus =>
      text().withDefault(const Constant('pending_review'))();
  TextColumn get classification =>
      text().withDefault(const Constant('unknown'))(); // salary/other_income/expense/own_transfer/refund/reversal/unknown
  TextColumn get reviewReason => text().nullable()();
  BoolColumn get needsManualReview =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get autoConfirmed =>
      boolean().withDefault(const Constant(false))();
  IntColumn get linkedTransactionId => integer().nullable()();

  // ------------------------------------------------------------------
  // Dead-letter / retry tracking
  // ------------------------------------------------------------------
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get failureReason => text().nullable()();
  DateTimeColumn get lastAttemptedAt => dateTime().nullable()();
  TextColumn get deadLetterCategory =>
      text().nullable()(); // permanentlyRejected/temporarilyFailed/parseFailed

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
