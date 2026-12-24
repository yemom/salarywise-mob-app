import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/core/background/background_service.dart';

void main() {
  group('10-day analysis eligibility', () {
    final now = DateTime(2026, 12, 23);

    test('first run is always due', () {
      expect(BackgroundTasks.isAnalysisDue(null, now), isTrue);
    });

    test('not due before 10 days have elapsed', () {
      expect(
        BackgroundTasks.isAnalysisDue(now.subtract(const Duration(days: 9)), now),
        isFalse,
      );
    });

    test('due exactly at the 10-day boundary', () {
      expect(
        BackgroundTasks.isAnalysisDue(now.subtract(const Duration(days: 10)), now),
        isTrue,
      );
    });

    test('due again after a long gap', () {
      expect(
        BackgroundTasks.isAnalysisDue(now.subtract(const Duration(days: 45)), now),
        isTrue,
      );
    });

    test('supports a custom interval', () {
      final last = now.subtract(const Duration(days: 7));
      expect(BackgroundTasks.isAnalysisDue(last, now, intervalDays: 7), isTrue);
      expect(BackgroundTasks.isAnalysisDue(last, now, intervalDays: 14), isFalse);
    });
  });
}
