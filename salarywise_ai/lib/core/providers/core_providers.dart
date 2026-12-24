
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/local_financial_engine.dart';
import '../database/salarywise_database.dart';
import '../notifications/local_notification_engine.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../sync/sync_service.dart';

/// Local database (offline source of truth).
final databaseProvider = Provider<SalaryWiseDatabase>((ref) {
  return DatabaseService().database;
});

/// Local AI financial engine (pure, offline).
final localEngineProvider = Provider<LocalFinancialEngine>((ref) {
  return const LocalFinancialEngine();
});

/// Device notification service.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Local notification decision engine.
final localNotificationEngineProvider = Provider<LocalNotificationEngine>((ref) {
  return LocalNotificationEngine(
    ref.watch(databaseProvider),
    ref.watch(notificationServiceProvider),
  );
});

/// Offline synchronization service.
final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(ref.watch(databaseProvider));
  ref.onDispose(service.dispose);
  return service;
});

/// Application settings stream.
final settingsStreamProvider = StreamProvider<List<Setting>>((ref) {
  return ref.watch(databaseProvider).watchAllSettings();
});

/// Current settings (or defaults when none have been stored yet).
final currentSettingsProvider = Provider<Setting?>((ref) {
  final async = ref.watch(settingsStreamProvider);
  return async.maybeWhen(
    data: (rows) => rows.isEmpty ? null : rows.first,
    orElse: () => null,
  );
});

/// Active currency code (ETB is the suggested default, never hardcoded as the
/// only currency).
final currencyCodeProvider = Provider<String>((ref) {
  return ref.watch(currentSettingsProvider)?.currency ?? 'ETB';
});

/// Theme mode derived from settings.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode = ref.watch(currentSettingsProvider)?.themeMode ?? 'system';
  return switch (mode) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});
