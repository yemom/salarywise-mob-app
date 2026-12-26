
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

  @override
  Set<Column> get primaryKey => {id};
}


