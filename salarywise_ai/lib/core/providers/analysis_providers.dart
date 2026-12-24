
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../analysis/analysis_runner_core.dart';
import '../analysis/financial_context_assembler.dart';
import 'core_providers.dart';

/// Runs the rolling 10-day financial analysis from the app.
class AnalysisRunner {
  AnalysisRunner(this._ref);

  final Ref _ref;

  /// Runs an analysis if 10 days elapsed (or [force] is true).
  /// Returns the summary when an analysis ran, null otherwise.
  Future<String?> run({bool force = false}) async {
    final settings = _ref.read(currentSettingsProvider);
    return AnalysisRunnerCore.runIfDue(
      db: _ref.read(databaseProvider),
      engine: _ref.read(localEngineProvider),
      notificationEngine: _ref.read(localNotificationEngineProvider),
      force: force,
      warningThreshold: settings?.warningThreshold ?? 70,
      criticalThreshold: settings?.criticalThreshold ?? 95,
      notificationsEnabled: settings?.notificationEnabled ?? true,
    );
  }
}

final analysisRunnerProvider =
    Provider<AnalysisRunner>((ref) => AnalysisRunner(ref));

/// Immediate, event-driven analysis: evaluates notifications right after a
/// financial event, without waiting for the 10-day cadence. It does not store
/// a periodic analysis row (that belongs to the 10-day runner).
class ImmediateAnalysisService {
  ImmediateAnalysisService(this._ref);

  final Ref _ref;

  Future<void> run() async {
    final db = _ref.read(databaseProvider);
    final context = await FinancialContextAssembler.fromDatabase(db);
    final engine = _ref.read(localEngineProvider);
    final analysis = engine.analyze(context);
    final settings = _ref.read(currentSettingsProvider);
    await _ref.read(localNotificationEngineProvider).evaluate(
          analysis: analysis,
          context: context,
          warningThreshold: settings?.warningThreshold ?? 70,
          criticalThreshold: settings?.criticalThreshold ?? 95,
          notificationsEnabled: settings?.notificationEnabled ?? true,
        );
  }
}

final immediateAnalysisProvider =
    Provider<ImmediateAnalysisService>((ref) => ImmediateAnalysisService(ref));
