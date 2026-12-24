
import 'package:drift/drift.dart';

/// Queue of offline operations waiting to be synchronized with the backend.
///
/// Each operation carries a client-generated UUID (used as the server-side
/// idempotency key) so retries never create duplicate financial records.
class PendingOperations extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Client-generated UUID - server idempotency key.
  TextColumn get clientId => text().unique()();

  /// INCOME, EXPENSE, SAVING, SAVINGS_GOAL, BUDGET.
  TextColumn get entityType => text()();

  /// CREATE, UPDATE, DELETE.
  TextColumn get action => text()();

  /// JSON payload mirroring the backend request DTO.
  TextColumn get payload => text()();

  /// Local row id of the affected record (Drift id).
  IntColumn get localId => integer().nullable()();

  /// Server id once the record has been synchronized.
  IntColumn get serverId => integer().nullable()();

  /// pending, inFlight, applied, conflict, error.
  TextColumn get status => text().withDefault(const Constant('pending'))();

  TextColumn get errorMessage => text().nullable()();

  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
