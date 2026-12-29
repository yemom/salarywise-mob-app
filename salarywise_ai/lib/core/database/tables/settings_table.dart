
import 'package:drift/drift.dart';

class Settings extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get currency => text().withDefault(const Constant('ETB'))();

  TextColumn get themeMode => text().withDefault(const Constant('system'))();

  BoolColumn get notificationEnabled => boolean().withDefault(const Constant(true))();

  IntColumn get warningThreshold => integer().withDefault(const Constant(70))();

  IntColumn get criticalThreshold => integer().withDefault(const Constant(95))();

  BoolColumn get biometricEnabled => boolean().withDefault(const Constant(false))();

  BoolColumn get cloudAIEnabled => boolean().withDefault(const Constant(false))();

  /// Monthly savings target in minor units (e.g. cents).
  IntColumn get monthlySavingsTarget => integer().withDefault(const Constant(0))();

  IntColumn get quietHoursStart => integer().nullable()();

  IntColumn get quietHoursEnd => integer().nullable()();

  TextColumn get disabledNotificationCategories =>
      text().withDefault(const Constant('[]'))();

  /// Epoch ms of the latest SMS message successfully processed during inbox sync.
  IntColumn get smsSyncCheckpointMs => integer().withDefault(const Constant(0))();

  DateTimeColumn get lastSmsSyncAt => dateTime().nullable()();

  IntColumn get lastSmsImportedCount => integer().withDefault(const Constant(0))();

  IntColumn get lastSmsSkippedCount => integer().withDefault(const Constant(0))();

  IntColumn get lastSmsReviewCount => integer().withDefault(const Constant(0))();

  /// Whether local notifications may include exact monetary amounts (off by default for lock-screen privacy).
  BoolColumn get showAmountsInNotifications => boolean().withDefault(const Constant(false))();

  IntColumn get smsLookbackDays => integer().withDefault(const Constant(90))();

  BoolColumn get smsPermissionPromptDismissed => boolean().withDefault(const Constant(false))();

  // SMS automation settings (v6)
  BoolColumn get autoConfirmOutgoingExpenses => boolean().withDefault(const Constant(true))();
  BoolColumn get autoConfirmIncomingTransactions => boolean().withDefault(const Constant(true))();
  BoolColumn get autoClassifyInternalTransfers => boolean().withDefault(const Constant(true))();
  BoolColumn get sendUncertainToAttention => boolean().withDefault(const Constant(true))();
  BoolColumn get notifyOnAutoConfirm => boolean().withDefault(const Constant(false))();
  BoolColumn get notifyOnAttention => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}


