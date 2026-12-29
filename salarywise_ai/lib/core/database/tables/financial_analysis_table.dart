
import 'package:drift/drift.dart';

class FinancialAnalysis extends Table {
  IntColumn get id => integer().autoIncrement()();

  DateTimeColumn get analysisDate => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get periodStart => dateTime()();

  DateTimeColumn get periodEnd => dateTime()();

  IntColumn get totalIncome => integer()();

  IntColumn get totalExpenses => integer()();

  IntColumn get availableBalance => integer()();

  IntColumn get averageDailySpending => integer()();

  IntColumn get predictedExpenses => integer()();

  IntColumn get predictedEndBalance => integer()();

  DateTimeColumn get predictedDepletionDate => dateTime().nullable()();

  TextColumn get savingsRecommendation => text().nullable()();

  TextColumn get financialRiskLevel => text()();

  TextColumn get analysisSummary => text().nullable()();

  DateTimeColumn get lastAnalyzedTransactionAt => dateTime().nullable()();

  IntColumn get analysisVersion => integer().withDefault(const Constant(1))();

  DateTimeColumn get nextScheduledAnalysisAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}


