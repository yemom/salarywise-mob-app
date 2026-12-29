import 'package:drift/drift.dart';

import 'connection/connection.dart';

import 'tables/users_table.dart';
import 'tables/income_table.dart';
import 'tables/expenses_table.dart';
import 'tables/expense_categories_table.dart';
import 'tables/savings_table.dart';
import 'tables/savings_goals_table.dart';
import 'tables/budgets_table.dart';
import 'tables/financial_analysis_table.dart';
import 'tables/notifications_table.dart';
import 'tables/settings_table.dart';
import 'tables/pending_operations_table.dart';
import 'tables/sms_pending_transactions_table.dart';
import 'tables/sms_dead_letters_table.dart';
import 'tables/own_account_transfers_table.dart';
import 'tables/transaction_adjustments_table.dart';

part 'salarywise_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Income,
    Expenses,
    ExpenseCategories,
    Savings,
    SavingsGoals,
    Budgets,
    FinancialAnalysis,
    AppNotifications,
    Settings,
    PendingOperations,
    SmsPendingTransactions,
    SmsDeadLetters,
    OwnAccountTransfers,
    TransactionAdjustments,
  ],
)
class SalaryWiseDatabase extends _$SalaryWiseDatabase {
  SalaryWiseDatabase(super.e);

  /// Open the database, creating the directory if necessary.
  static Future<SalaryWiseDatabase> open() async {
    return SalaryWiseDatabase(await openDatabaseConnection());
  }

  /// Open an in-memory database (used for tests).
  SalaryWiseDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_income_dedup_key ON income(dedup_key) WHERE dedup_key IS NOT NULL',
          );
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_expenses_dedup_key ON expenses(dedup_key) WHERE dedup_key IS NOT NULL',
          );
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(pendingOperations);
            await m.addColumn(settings, settings.monthlySavingsTarget);
          }
          if (from < 3) {
            await m.createTable(smsPendingTransactions);
          }
          if (from < 4) {
            final pendingCols = await _tableColumnNames('sms_pending_transactions');
            final incomeCols = await _tableColumnNames('income');
            final expenseCols = await _tableColumnNames('expenses');
            final settingsCols = await _tableColumnNames('settings');

            await m.createTable(smsDeadLetters);
            await m.createTable(ownAccountTransfers);
            await m.createTable(transactionAdjustments);

            if (!pendingCols.contains('native_queue_key')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.nativeQueueKey);
            }
            if (!pendingCols.contains('processing_status')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.processingStatus);
            }
            if (!pendingCols.contains('classification')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.classification);
            }
            if (!pendingCols.contains('review_reason')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.reviewReason);
            }
            if (!pendingCols.contains('needs_manual_review')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.needsManualReview);
            }
            if (!pendingCols.contains('linked_transaction_id')) {
              await m.addColumn(smsPendingTransactions,
                  smsPendingTransactions.linkedTransactionId);
            }
            if (!pendingCols.contains('retry_count')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.retryCount);
            }
            if (!pendingCols.contains('failure_reason')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.failureReason);
            }
            if (!pendingCols.contains('last_attempted_at')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.lastAttemptedAt);
            }
            if (!pendingCols.contains('dead_letter_category')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.deadLetterCategory);
            }
            if (!incomeCols.contains('dedup_key')) {
              await m.addColumn(income, income.dedupKey);
            }
            if (!expenseCols.contains('dedup_key')) {
              await m.addColumn(expenses, expenses.dedupKey);
            }
            if (!settingsCols.contains('quiet_hours_start')) {
              await m.addColumn(settings, settings.quietHoursStart);
            }
            if (!settingsCols.contains('quiet_hours_end')) {
              await m.addColumn(settings, settings.quietHoursEnd);
            }
            if (!settingsCols.contains('disabled_notification_categories')) {
              await m.addColumn(
                  settings, settings.disabledNotificationCategories);
            }
            await customStatement(
              'CREATE UNIQUE INDEX IF NOT EXISTS idx_income_dedup_key ON income(dedup_key) WHERE dedup_key IS NOT NULL',
            );
            await customStatement(
              'CREATE UNIQUE INDEX IF NOT EXISTS idx_expenses_dedup_key ON expenses(dedup_key) WHERE dedup_key IS NOT NULL',
            );
          }
          if (from < 5) {
            final settingsCols = await _tableColumnNames('settings');
            final analysisCols = await _tableColumnNames('financial_analysis');

            if (!settingsCols.contains('sms_sync_checkpoint_ms')) {
              await m.addColumn(settings, settings.smsSyncCheckpointMs);
            }
            if (!settingsCols.contains('last_sms_sync_at')) {
              await m.addColumn(settings, settings.lastSmsSyncAt);
            }
            if (!settingsCols.contains('last_sms_imported_count')) {
              await m.addColumn(settings, settings.lastSmsImportedCount);
            }
            if (!settingsCols.contains('last_sms_skipped_count')) {
              await m.addColumn(settings, settings.lastSmsSkippedCount);
            }
            if (!settingsCols.contains('last_sms_review_count')) {
              await m.addColumn(settings, settings.lastSmsReviewCount);
            }
            if (!settingsCols.contains('show_amounts_in_notifications')) {
              await m.addColumn(settings, settings.showAmountsInNotifications);
            }
            if (!settingsCols.contains('sms_lookback_days')) {
              await m.addColumn(settings, settings.smsLookbackDays);
            }
            if (!settingsCols.contains('sms_permission_prompt_dismissed')) {
              await m.addColumn(settings, settings.smsPermissionPromptDismissed);
            }
            if (!analysisCols.contains('last_analyzed_transaction_at')) {
              await m.addColumn(
                  financialAnalysis, financialAnalysis.lastAnalyzedTransactionAt);
            }
            if (!analysisCols.contains('analysis_version')) {
              await m.addColumn(
                  financialAnalysis, financialAnalysis.analysisVersion);
            }
            if (!analysisCols.contains('next_scheduled_analysis_at')) {
              await m.addColumn(
                  financialAnalysis, financialAnalysis.nextScheduledAnalysisAt);
            }
          }
          if (from < 6) {
            final settingsCols = await _tableColumnNames('settings');
            final pendingCols =
                await _tableColumnNames('sms_pending_transactions');

            if (!settingsCols.contains('auto_confirm_outgoing_expenses')) {
              await m.addColumn(settings, settings.autoConfirmOutgoingExpenses);
            }
            if (!settingsCols.contains('auto_confirm_incoming_transactions')) {
              await m.addColumn(
                  settings, settings.autoConfirmIncomingTransactions);
            }
            if (!settingsCols.contains('auto_classify_internal_transfers')) {
              await m.addColumn(
                  settings, settings.autoClassifyInternalTransfers);
            }
            if (!settingsCols.contains('send_uncertain_to_attention')) {
              await m.addColumn(settings, settings.sendUncertainToAttention);
            }
            if (!settingsCols.contains('notify_on_auto_confirm')) {
              await m.addColumn(settings, settings.notifyOnAutoConfirm);
            }
            if (!settingsCols.contains('notify_on_attention')) {
              await m.addColumn(settings, settings.notifyOnAttention);
            }
            if (!pendingCols.contains('auto_confirmed')) {
              await m.addColumn(
                  smsPendingTransactions, smsPendingTransactions.autoConfirmed);
            }
          }
        },
      );

  Future<Set<String>> _tableColumnNames(String tableName) async {
    final rows = await customSelect('PRAGMA table_info($tableName)').get();
    return rows.map((r) => r.read<String>('name')).toSet();
  }

  // -------------------------------------------------------------------------
  // Users
  // -------------------------------------------------------------------------
  Future<int> insertUser(UsersCompanion user) => into(users).insert(user);

  Future<List<User>> getAllUsers() => select(users).get();

  Stream<List<User>> watchAllUsers() => select(users).watch();

  Future<User?> getUser(int id) =>
      (select(users)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<bool> updateUser(UsersCompanion user) => update(users).replace(user);
  Future<int> deleteUser(int id) =>
      (delete(users)..where((t) => t.id.equals(id))).go();

  Future<bool> hasAnyUser() async => (await select(users).get()).isNotEmpty;

  // -------------------------------------------------------------------------
  // Income
  // -------------------------------------------------------------------------
  Future<int> insertIncome(IncomeCompanion incomeEntry) =>
      into(income).insert(incomeEntry);

  Future<List<IncomeData>> getAllIncome() => select(income).get();

  Stream<List<IncomeData>> watchAllIncome() => select(income).watch();

  Future<List<IncomeData>> getIncomeByDateRange(DateTime start, DateTime end) =>
      (select(income)
        ..where((t) => t.date.isBetweenValues(start, end)))
      .get();

  Future<IncomeData?> getIncome(int id) =>
      (select(income)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> updateIncome(IncomeCompanion incomeEntry) =>
      (update(income)..where((t) => t.id.equals(incomeEntry.id.value))).write(incomeEntry);

  Future<int> deleteIncome(int id) =>
      (delete(income)..where((t) => t.id.equals(id))).go();

  /// Check whether a salary record already exists for the same payment period
  /// (same month/year) to prevent duplicates.
  Future<bool> hasSalaryForPeriod(int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    final result = await (select(income)
          ..where((t) =>
              t.incomeType.equals('salary') &
              t.date.isBetweenValues(start, end)))
        .get();
    return result.isNotEmpty;
  }

  // -------------------------------------------------------------------------
  // Expenses
  // -------------------------------------------------------------------------
  Future<int> insertExpense(ExpensesCompanion expense) =>
      into(expenses).insert(expense);

  Future<List<Expense>> getAllExpenses() => select(expenses).get();

  Stream<List<Expense>> watchAllExpenses() => select(expenses).watch();

  Future<List<Expense>> getExpensesByDateRange(DateTime start, DateTime end) =>
      (select(expenses)
        ..where((t) => t.date.isBetweenValues(start, end)))
      .get();

  Future<List<Expense>> getExpensesByCategory(int categoryId) =>
      (select(expenses)..where((t) => t.categoryId.equals(categoryId))).get();

  Future<Expense?> getExpense(int id) =>
      (select(expenses)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> updateExpense(ExpensesCompanion expense) =>
      (update(expenses)..where((t) => t.id.equals(expense.id.value))).write(expense);

  Future<int> deleteExpense(int id) =>
      (delete(expenses)..where((t) => t.id.equals(id))).go();

  /// Whether a recurring expense with the same title was already recorded in
  /// the given billing period (prevents double-recording).
  Future<bool> hasRecurringExpenseInPeriod(
          String title, DateTime start, DateTime end) async {
    final result = await (select(expenses)
          ..where((t) =>
              t.title.equals(title) &
              t.isRecurring.equals(true) &
              t.date.isBetweenValues(start, end)))
        .get();
    return result.isNotEmpty;
  }

  // -------------------------------------------------------------------------
  // Expense Categories
  // -------------------------------------------------------------------------
  Future<int> insertExpenseCategory(ExpenseCategoriesCompanion category) =>
      into(expenseCategories).insert(category);

  Future<List<ExpenseCategory>> getAllExpenseCategories() =>
      select(expenseCategories).get();

  Stream<List<ExpenseCategory>> watchAllExpenseCategories() =>
      select(expenseCategories).watch();

  Future<List<ExpenseCategory>> getDefaultExpenseCategories() =>
      (select(expenseCategories)..where((t) => t.isDefault.equals(true))).get();

  Future<int> updateExpenseCategory(ExpenseCategoriesCompanion category) =>
      (update(expenseCategories)..where((t) => t.id.equals(category.id.value)))
          .write(category);

  Future<int> deleteExpenseCategory(int id) =>
      (delete(expenseCategories)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------------------
  // Savings
  // -------------------------------------------------------------------------
  Future<int> insertSaving(SavingsCompanion saving) => into(savings).insert(saving);

  Future<List<Saving>> getAllSavings() => select(savings).get();

  Stream<List<Saving>> watchAllSavings() => select(savings).watch();

  Future<List<Saving>> getSavingsByDateRange(DateTime start, DateTime end) =>
      (select(savings)..where((t) => t.date.isBetweenValues(start, end)))
      .get();

  Future<int> deleteSaving(int id) =>
      (delete(savings)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------------------
  // Savings Goals
  // -------------------------------------------------------------------------
  Future<int> insertSavingsGoal(SavingsGoalsCompanion goal) =>
      into(savingsGoals).insert(goal);

  Future<List<SavingsGoal>> getAllSavingsGoals() => select(savingsGoals).get();

  Stream<List<SavingsGoal>> watchAllSavingsGoals() => select(savingsGoals).watch();

  Future<SavingsGoal?> getSavingsGoal(int id) =>
      (select(savingsGoals)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> updateSavingsGoal(SavingsGoalsCompanion goal) =>
      (update(savingsGoals)..where((t) => t.id.equals(goal.id.value)))
          .write(goal);

  Future<int> deleteSavingsGoal(int id) =>
      (delete(savingsGoals)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------------------
  // Budgets
  // -------------------------------------------------------------------------
  Future<int> insertBudget(BudgetsCompanion budget) => into(budgets).insert(budget);

  Future<List<Budget>> getAllBudgets() => select(budgets).get();

  Stream<List<Budget>> watchAllBudgets() => select(budgets).watch();

  Future<List<Budget>> getBudgetsByPeriod(DateTime start, DateTime end) =>
      (select(budgets)
        ..where((t) => t.periodStart.isBetweenValues(start, end)))
      .get();

  Future<int> deleteBudget(int id) =>
      (delete(budgets)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------------------
  // Financial Analysis
  // -------------------------------------------------------------------------
  Future<int> insertFinancialAnalysis(FinancialAnalysisCompanion analysis) =>
      into(financialAnalysis).insert(analysis);

  Future<List<FinancialAnalysi>> getAllFinancialAnalysis() =>
      select(financialAnalysis).get();

  Stream<List<FinancialAnalysi>> watchAllFinancialAnalysis() =>
      select(financialAnalysis).watch();

  Future<FinancialAnalysi?> getLatestFinancialAnalysis() =>
      (select(financialAnalysis)
            ..orderBy([(t) => OrderingTerm.desc(t.analysisDate)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<FinancialAnalysi>> getFinancialAnalysisByDateRange(
          DateTime start, DateTime end) =>
      (select(financialAnalysis)
            ..where((t) => t.analysisDate.isBetweenValues(start, end)))
          .get();

  Future<int> deleteFinancialAnalysis(int id) =>
      (delete(financialAnalysis)..where((t) => t.id.equals(id))).go();

  /// Prevent duplicate analysis records for the same period.
  Future<bool> hasAnalysisForPeriod(
          DateTime periodStart, DateTime periodEnd) async {
    final result = await (select(financialAnalysis)
          ..where((t) =>
              t.periodStart.equals(periodStart) &
              t.periodEnd.equals(periodEnd)))
        .get();
    return result.isNotEmpty;
  }

  // -------------------------------------------------------------------------
  // Notifications
  // -------------------------------------------------------------------------
  Future<int> insertAppNotification(AppNotificationsCompanion notification) =>
      into(appNotifications).insert(notification);

  Future<List<AppNotification>> getAllNotifications() =>
      select(appNotifications).get();

  Stream<List<AppNotification>> watchAllNotifications() =>
      select(appNotifications).watch();

  Future<List<AppNotification>> getUnreadNotifications() =>
      (select(appNotifications)..where((t) => t.isRead.equals(false))).get();

  Future<int> markNotificationRead(int id) {
    return (update(appNotifications)..where((t) => t.id.equals(id)))
        .write(const AppNotificationsCompanion(isRead: Value(true)));
  }

  Future<int> deleteNotification(int id) =>
      (delete(appNotifications)..where((t) => t.id.equals(id))).go();

  /// Whether an identical notification (same title + message) already exists
  /// within the last hour (prevents duplicate alerts).
  Future<bool> hasRecentDuplicateNotification(
          String title, String message, int withinMinutes) async {
    final start = DateTime.now().subtract(Duration(minutes: withinMinutes));
    final result = await (select(appNotifications)
          ..where((t) =>
              t.title.equals(title) &
              t.message.equals(message) &
              t.createdAt.isBetweenValues(start, DateTime.now())))
        .get();
    return result.isNotEmpty;
  }

  /// Whether an active (unrecovered) notification with [notificationTypeKey] exists.
  Future<bool> hasActiveNotificationType(String notificationTypeKey) async {
    final result = await (select(appNotifications)
          ..where((t) => t.notificationType.equals(notificationTypeKey)))
        .get();
    return result.isNotEmpty;
  }

  /// Marks any active notification with [notificationTypeKey] as recovered so
  /// a future threshold crossing can trigger a fresh alert.
  Future<void> markNotificationTypeRecovered(String notificationTypeKey) async {
    await (update(appNotifications)
          ..where((t) => t.notificationType.equals(notificationTypeKey)))
        .write(AppNotificationsCompanion(
      notificationType: Value('$notificationTypeKey:RECOVERED'),
    ));
  }

  // -------------------------------------------------------------------------
  // Settings
  // -------------------------------------------------------------------------
  Future<List<Setting>> getAllSettings() => select(settings).get();

  Stream<List<Setting>> watchAllSettings() => select(settings).watch();

  Future<Setting?> getSetting(int id) =>
      (select(settings)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertSetting(SettingsCompanion setting) =>
      into(settings).insert(setting);

  Future<int> updateSetting(SettingsCompanion setting) =>
      (update(settings)..where((t) => t.id.equals(setting.id.value))).write(setting);

  /// Upsert a single settings row (id = 1).
  Future<bool> upsertSettings(SettingsCompanion setting) async {
    final existing = await getAllSettings();
    if (existing.isEmpty) {
      await insertSetting(setting.copyWith(id: const Value(1)));
      return true;
    }
    await updateSetting(setting.copyWith(id: Value(existing.first.id)));
    return true;
  }

  // -------------------------------------------------------------------------
  // Pending synchronization operations
  // -------------------------------------------------------------------------
  Future<int> enqueueOperation(PendingOperationsCompanion operation) =>
      into(pendingOperations).insert(operation);

  Future<List<PendingOperation>> getPendingOperations() =>
      (select(pendingOperations)
            ..where((t) => t.status.isIn(['pending', 'error']))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Stream<List<PendingOperation>> watchPendingOperations() =>
      (select(pendingOperations)
            ..where((t) => t.status.isIn(['pending', 'error'])))
          .watch();

  Future<int> countPendingOperations() async {
    final rows = await getPendingOperations();
    return rows.length;
  }

  Future<void> updateOperationStatus(int id, String status,
      {String? errorMessage, int? serverId, int? retryCount}) async {
    await (update(pendingOperations)..where((t) => t.id.equals(id))).write(
      PendingOperationsCompanion(
        status: Value(status),
        errorMessage: Value(errorMessage),
        serverId: serverId == null ? const Value.absent() : Value(serverId),
        retryCount: retryCount == null ? const Value.absent() : Value(retryCount),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteAppliedOperations() =>
      (delete(pendingOperations)..where((t) => t.status.equals('applied'))).go();

  Future<void> clearPendingOperations() => delete(pendingOperations).go();

  // -------------------------------------------------------------------------
  // SMS pending transactions
  // -------------------------------------------------------------------------
  Future<void> insertSmsPending(SmsPendingTransactionsCompanion row) async {
    await into(smsPendingTransactions).insert(row, mode: InsertMode.insertOrIgnore);
  }

  Future<SmsPendingTransaction?> getSmsPendingById(String id) =>
      (select(smsPendingTransactions)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<SmsPendingTransaction?> getSmsPendingByDedupKey(String dedupKey) =>
      (select(smsPendingTransactions)..where((t) => t.dedupKey.equals(dedupKey))).getSingleOrNull();

  Future<List<SmsPendingTransaction>> getPendingSmsTransactions() =>
      (select(smsPendingTransactions)
            ..where((t) => t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]))
          .get();

  Future<int> countPendingSmsTransactions() async {
    final rows = await getPendingSmsTransactions();
    return rows.length;
  }

  Future<int> markSmsPendingRejected(String id) =>
      (update(smsPendingTransactions)..where((t) => t.id.equals(id))).write(
        SmsPendingTransactionsCompanion(
          status: const Value('rejected'),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> markSmsPendingConfirmed(String id, {required String ledgerType, required int ledgerId}) =>
      (update(smsPendingTransactions)..where((t) => t.id.equals(id) & t.status.equals('pending'))).write(
        SmsPendingTransactionsCompanion(
          status: const Value('confirmed'),
          confirmedLedgerType: Value(ledgerType),
          confirmedLedgerId: Value(ledgerId),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<SmsConfirmDbResult> confirmSmsPendingAsTransferNoImpact(String smsId) async {
    return transaction<SmsConfirmDbResult>(() async {
      final existing = await getSmsPendingById(smsId);
      if (existing == null) return const SmsConfirmDbResult.notFound();
      if (existing.status == 'confirmed') {
        return SmsConfirmDbResult.alreadyConfirmed(existing.confirmedLedgerType, existing.confirmedLedgerId);
      }
      if (existing.status == 'rejected') return const SmsConfirmDbResult.rejected();
      await (update(smsPendingTransactions)..where((t) => t.id.equals(smsId) & t.status.equals('pending'))).write(
        SmsPendingTransactionsCompanion(
          status: const Value('confirmed'),
          confirmedLedgerType: const Value('transfer_no_impact'),
          confirmedLedgerId: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return const SmsConfirmDbResult.confirmed('transfer_no_impact', -1);
    });
  }

  Future<int> deleteSmsPendingById(String id) =>
      (delete(smsPendingTransactions)..where((t) => t.id.equals(id))).go();

  Future<void> clearSmsPendingTransactions() => delete(smsPendingTransactions).go();

  Future<bool> smsDedupKeyExists(String dedupKey) async {
    final row = await getSmsPendingByDedupKey(dedupKey);
    return row != null;
  }

  /// Get all SMS pending transactions in dead-letter status.
  Future<List<SmsPendingTransaction>> getDeadLetterSmsTransactions() =>
      (select(smsPendingTransactions)
            ..where((t) => t.processingStatus.equals('dead_letter')))
          .get();

  /// Atomic confirm: inserts ledger row and marks SMS pending confirmed in one transaction.
  Future<SmsConfirmDbResult> confirmSmsPendingAtomically({
    required String smsId,
    required bool isExpense,
    required IncomeCompanion? incomeCompanion,
    required ExpensesCompanion? expenseCompanion,
  }) async {
    return transaction<SmsConfirmDbResult>(() async {
      final existing = await getSmsPendingById(smsId);
      if (existing == null) return const SmsConfirmDbResult.notFound();
      if (existing.status == 'confirmed') {
        return SmsConfirmDbResult.alreadyConfirmed(existing.confirmedLedgerType, existing.confirmedLedgerId);
      }
      if (existing.status == 'rejected') {
        return const SmsConfirmDbResult.rejected();
      }

      // Ledger-level idempotency: if another SMS row with same dedupKey was already confirmed, do not insert again.
      final sameDedup = await (select(smsPendingTransactions)
            ..where((t) => t.dedupKey.equals(existing.dedupKey) & t.status.equals('confirmed')))
          .getSingleOrNull();
      if (sameDedup != null) {
        await markSmsPendingConfirmed(smsId, ledgerType: sameDedup.confirmedLedgerType ?? (isExpense ? 'expense' : 'income'), ledgerId: sameDedup.confirmedLedgerId ?? -1);
        return SmsConfirmDbResult.alreadyConfirmed(sameDedup.confirmedLedgerType, sameDedup.confirmedLedgerId);
      }

      // Reference-based guard when provider+reference exists.
      final ref = existing.transactionReference;
      if (ref != null && ref.trim().isNotEmpty) {
        final sameRef = await (select(smsPendingTransactions)
              ..where((t) => t.providerId.equals(existing.providerId) & t.transactionReference.equals(ref) & t.status.equals('confirmed')))
            .get();
        // If any confirmed row has same reference and same amount+direction, treat as duplicate.
        final dup = sameRef.where((r) => r.amountMinor == existing.amountMinor && r.direction == existing.direction).toList();
        if (dup.isNotEmpty) {
          final d = dup.first;
          await markSmsPendingConfirmed(smsId, ledgerType: d.confirmedLedgerType ?? (isExpense ? 'expense' : 'income'), ledgerId: d.confirmedLedgerId ?? -1);
          return SmsConfirmDbResult.alreadyConfirmed(d.confirmedLedgerType, d.confirmedLedgerId);
        }
      }

      // Cross-source dedupKey guard on ledger tables.
      final existingLedgerDup = isExpense
          ? await (select(expenses)
                ..where((t) => t.dedupKey.equals(existing.dedupKey)))
              .getSingleOrNull()
          : await (select(income)
                ..where((t) => t.dedupKey.equals(existing.dedupKey)))
              .getSingleOrNull();
      if (existingLedgerDup != null) {
        final dupId = isExpense
            ? (existingLedgerDup as Expense).id
            : (existingLedgerDup as IncomeData).id;
        await markSmsPendingConfirmed(smsId,
            ledgerType: isExpense ? 'expense' : 'income', ledgerId: dupId);
        return SmsConfirmDbResult.alreadyConfirmed(
            isExpense ? 'expense' : 'income', dupId);
      }

      int ledgerId;
      if (isExpense) {
        ledgerId = await into(expenses).insert(
          expenseCompanion!.copyWith(dedupKey: Value(existing.dedupKey)),
        );
      } else {
        ledgerId = await into(income).insert(
          incomeCompanion!.copyWith(dedupKey: Value(existing.dedupKey)),
        );
      }
      await markSmsPendingConfirmed(smsId, ledgerType: isExpense ? 'expense' : 'income', ledgerId: ledgerId);
      return SmsConfirmDbResult.confirmed(isExpense ? 'expense' : 'income', ledgerId);
    });
  }

  // -------------------------------------------------------------------------
  // Cross-source deduplication helpers for Income & Expenses
  // -------------------------------------------------------------------------
  Future<bool> incomeDedupKeyExists(String dedupKey) async {
    final row = await (select(income)..where((t) => t.dedupKey.equals(dedupKey)))
        .getSingleOrNull();
    return row != null;
  }

  Future<bool> expenseDedupKeyExists(String dedupKey) async {
    final row =
        await (select(expenses)..where((t) => t.dedupKey.equals(dedupKey)))
            .getSingleOrNull();
    return row != null;
  }

  Future<int?> insertIncomeIdempotent(IncomeCompanion entry) async {
    return transaction<int?>(() async {
      final key = entry.dedupKey.present ? entry.dedupKey.value : null;
      if (key != null && key.isNotEmpty) {
        final existing = await (select(income)
              ..where((t) => t.dedupKey.equals(key)))
            .getSingleOrNull();
        if (existing != null) return null;
      }
      return into(income).insert(entry);
    });
  }

  Future<int?> insertExpenseIdempotent(ExpensesCompanion entry) async {
    return transaction<int?>(() async {
      final key = entry.dedupKey.present ? entry.dedupKey.value : null;
      if (key != null && key.isNotEmpty) {
        final existing = await (select(expenses)
              ..where((t) => t.dedupKey.equals(key)))
            .getSingleOrNull();
        if (existing != null) return null;
      }
      return into(expenses).insert(entry);
    });
  }

  // -------------------------------------------------------------------------
  // SMS Dead-Letter & Retry Queue
  // -------------------------------------------------------------------------
  Future<void> upsertSmsDeadLetter(SmsDeadLettersCompanion row) async {
    await into(smsDeadLetters).insertOnConflictUpdate(row);
  }

  Future<SmsDeadLetter?> getSmsDeadLetterByKey(String nativeQueueKey) =>
      (select(smsDeadLetters)
            ..where((t) => t.nativeQueueKey.equals(nativeQueueKey)))
          .getSingleOrNull();

  Future<SmsDeadLetter?> getSmsDeadLetterById(String id) =>
      (select(smsDeadLetters)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<SmsDeadLetter>> getManualReviewDeadLetters() =>
      (select(smsDeadLetters)
            ..where((t) =>
                t.needsManualReview.equals(true) &
                t.processingStatus.isIn(['dead_letter', 'permanently_rejected']))
            ..orderBy([(t) => OrderingTerm.desc(t.lastAttemptedAt)]))
          .get();

  Future<List<SmsDeadLetter>> getAllSmsDeadLetters() =>
      (select(smsDeadLetters)
            ..orderBy([(t) => OrderingTerm.desc(t.lastAttemptedAt)]))
          .get();

  Future<int> markDeadLetterDismissed(String id) =>
      (update(smsDeadLetters)..where((t) => t.id.equals(id))).write(
        SmsDeadLettersCompanion(
          processingStatus: const Value('dismissed'),
          needsManualReview: const Value(false),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> markDeadLetterResolved(String id) =>
      (update(smsDeadLetters)..where((t) => t.id.equals(id))).write(
        SmsDeadLettersCompanion(
          processingStatus: const Value('resolved'),
          needsManualReview: const Value(false),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> deleteSmsDeadLetterById(String id) =>
      (delete(smsDeadLetters)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------------------
  // Own-Account Transfers (excluded from income & expenses)
  // -------------------------------------------------------------------------
  Future<List<OwnAccountTransfer>> getAllOwnAccountTransfers() =>
      (select(ownAccountTransfers)
            ..orderBy([(t) => OrderingTerm.desc(t.transferDate)]))
          .get();

  Stream<List<OwnAccountTransfer>> watchAllOwnAccountTransfers() =>
      (select(ownAccountTransfers)
            ..orderBy([(t) => OrderingTerm.desc(t.transferDate)]))
          .watch();

  Future<List<OwnAccountTransfer>> getOwnAccountTransfersByDateRange(
          DateTime start, DateTime end) =>
      (select(ownAccountTransfers)
            ..where((t) => t.transferDate.isBetweenValues(start, end)))
          .get();

  Future<SmsConfirmDbResult> confirmSmsPendingAsOwnTransferAtomically({
    required String smsId,
    required String sourceAccount,
    required String destinationAccount,
    required int amountMinor,
    required int feeMinor,
    required DateTime transferDate,
    String? reference,
    int? feeCategoryId,
    String? paymentMethod,
  }) async {
    return transaction<SmsConfirmDbResult>(() async {
      final existing = await getSmsPendingById(smsId);
      if (existing == null) return const SmsConfirmDbResult.notFound();
      if (existing.status == 'confirmed') {
        return SmsConfirmDbResult.alreadyConfirmed(
            existing.confirmedLedgerType, existing.confirmedLedgerId);
      }
      if (existing.status == 'rejected') {
        return const SmsConfirmDbResult.rejected();
      }

      final existingTransfer = await (select(ownAccountTransfers)
            ..where((t) => t.dedupKey.equals(existing.dedupKey)))
          .getSingleOrNull();
      if (existingTransfer != null) {
        await (update(smsPendingTransactions)
              ..where((t) => t.id.equals(smsId) & t.status.equals('pending')))
            .write(SmsPendingTransactionsCompanion(
          status: const Value('confirmed'),
          classification: const Value('own_transfer'),
          confirmedLedgerType: const Value('own_transfer'),
          confirmedLedgerId: Value(existingTransfer.id),
          updatedAt: Value(DateTime.now()),
        ));
        return SmsConfirmDbResult.alreadyConfirmed(
            'own_transfer', existingTransfer.id);
      }

      int? feeExpenseId;
      if (feeMinor > 0 && feeCategoryId != null) {
        feeExpenseId = await into(expenses).insert(ExpensesCompanion.insert(
          title: 'Transfer fee (${reference ?? existing.providerId})',
          amount: feeMinor,
          categoryId: feeCategoryId,
          date: transferDate,
          paymentMethod: paymentMethod ?? 'bankTransfer',
          description: Value('Fee for own-account transfer ${reference ?? ''}'),
          isRecurring: const Value(false),
          dedupKey: Value('${existing.dedupKey}|fee'),
        ));
      }

      final transferId = await into(ownAccountTransfers).insert(
        OwnAccountTransfersCompanion.insert(
          sourceAccount: sourceAccount,
          destinationAccount: destinationAccount,
          amountMinor: amountMinor,
          feeMinor: Value(feeMinor),
          transferDate: transferDate,
          reference: Value(reference),
          status: const Value('confirmed'),
          dedupKey: existing.dedupKey,
          feeExpenseId: Value(feeExpenseId),
        ),
      );

      await (update(smsPendingTransactions)
            ..where((t) => t.id.equals(smsId) & t.status.equals('pending')))
          .write(SmsPendingTransactionsCompanion(
        status: const Value('confirmed'),
        classification: const Value('own_transfer'),
        confirmedLedgerType: const Value('own_transfer'),
        confirmedLedgerId: Value(transferId),
        updatedAt: Value(DateTime.now()),
      ));

      return SmsConfirmDbResult.confirmed('own_transfer', transferId);
    });
  }

  // -------------------------------------------------------------------------
  // Refunds & Reversals (TransactionAdjustments)
  // -------------------------------------------------------------------------
  Future<List<TransactionAdjustment>> getAllTransactionAdjustments() =>
      (select(transactionAdjustments)
            ..orderBy([(t) => OrderingTerm.desc(t.adjustmentDate)]))
          .get();

  Future<List<TransactionAdjustment>> getAdjustmentsForOriginal(
          String ledgerType, int ledgerId) =>
      (select(transactionAdjustments)
            ..where((t) =>
                t.originalLedgerType.equals(ledgerType) &
                t.originalLedgerId.equals(ledgerId)))
          .get();

  Future<SmsConfirmDbResult> confirmSmsPendingAsAdjustmentAtomically({
    required String smsId,
    required String adjustmentType, // 'refund' | 'reversal'
    required String originalLedgerType, // 'expense' | 'income'
    required int originalLedgerId,
    required int adjustedAmountMinor,
    required DateTime adjustmentDate,
    String? reference,
  }) async {
    return transaction<SmsConfirmDbResult>(() async {
      final existing = await getSmsPendingById(smsId);
      if (existing == null) return const SmsConfirmDbResult.notFound();
      if (existing.status == 'confirmed') {
        return SmsConfirmDbResult.alreadyConfirmed(
            existing.confirmedLedgerType, existing.confirmedLedgerId);
      }
      if (existing.status == 'rejected') {
        return const SmsConfirmDbResult.rejected();
      }

      if (adjustedAmountMinor <= 0) {
        return const SmsConfirmDbResult.validationFailed(
            'Adjustment amount must be positive');
      }

      final dup = await (select(transactionAdjustments)
            ..where((t) => t.dedupKey.equals(existing.dedupKey)))
          .getSingleOrNull();
      if (dup != null) {
        await (update(smsPendingTransactions)
              ..where((t) => t.id.equals(smsId) & t.status.equals('pending')))
            .write(SmsPendingTransactionsCompanion(
          status: const Value('confirmed'),
          classification: Value(adjustmentType),
          confirmedLedgerType: Value(adjustmentType),
          confirmedLedgerId: Value(dup.id),
          linkedTransactionId: Value(dup.originalLedgerId),
          updatedAt: Value(DateTime.now()),
        ));
        return SmsConfirmDbResult.alreadyConfirmed(adjustmentType, dup.id);
      }

      int originalAmountMinor;
      if (originalLedgerType == 'expense') {
        final orig = await getExpense(originalLedgerId);
        if (orig == null) {
          return const SmsConfirmDbResult.validationFailed(
              'Original expense not found');
        }
        originalAmountMinor = orig.amount;
      } else {
        final orig = await getIncome(originalLedgerId);
        if (orig == null) {
          return const SmsConfirmDbResult.validationFailed(
              'Original income not found');
        }
        originalAmountMinor = orig.amount;
      }

      final priorAdjustments =
          await getAdjustmentsForOriginal(originalLedgerType, originalLedgerId);
      final alreadyAdjusted = priorAdjustments.fold<int>(
          0, (sum, a) => sum + a.adjustedAmountMinor);
      final remainingBefore = originalAmountMinor - alreadyAdjusted;
      if (adjustedAmountMinor > remainingBefore) {
        return const SmsConfirmDbResult.validationFailed(
            'Adjustment exceeds remaining original amount');
      }
      final remainingAfter = remainingBefore - adjustedAmountMinor;

      final adjId = await into(transactionAdjustments).insert(
        TransactionAdjustmentsCompanion.insert(
          adjustmentType: adjustmentType,
          originalLedgerType: originalLedgerType,
          originalLedgerId: originalLedgerId,
          originalAmountMinor: originalAmountMinor,
          adjustedAmountMinor: adjustedAmountMinor,
          remainingAmountMinor: remainingAfter,
          reference: Value(reference),
          adjustmentDate: adjustmentDate,
          status: const Value('confirmed'),
          dedupKey: existing.dedupKey,
        ),
      );

      await (update(smsPendingTransactions)
            ..where((t) => t.id.equals(smsId) & t.status.equals('pending')))
          .write(SmsPendingTransactionsCompanion(
        status: const Value('confirmed'),
        classification: Value(adjustmentType),
        confirmedLedgerType: Value(adjustmentType),
        confirmedLedgerId: Value(adjId),
        linkedTransactionId: Value(originalLedgerId),
        updatedAt: Value(DateTime.now()),
      ));

      return SmsConfirmDbResult.confirmed(adjustmentType, adjId);
    });
  }

  /// Ensures a single Settings row exists and returns it.
  Future<Setting> ensureSettings() async {
    final rows = await select(settings).get();
    if (rows.isNotEmpty) return rows.first;
    final id = await into(settings).insert(SettingsCompanion.insert());
    return (select(settings)..where((t) => t.id.equals(id))).getSingle();
  }

  /// Persists the incremental SMS inbox synchronization checkpoint.
  Future<void> updateSmsSyncCheckpoint({
    required int checkpointMs,
    required DateTime syncTime,
    required int importedCount,
    required int skippedCount,
    required int reviewCount,
  }) async {
    final row = await ensureSettings();
    await (update(settings)..where((t) => t.id.equals(row.id))).write(
      SettingsCompanion(
        smsSyncCheckpointMs: Value(checkpointMs),
        lastSmsSyncAt: Value(syncTime),
        lastSmsImportedCount: Value(importedCount),
        lastSmsSkippedCount: Value(skippedCount),
        lastSmsReviewCount: Value(reviewCount),
      ),
    );
  }

  /// Returns the latest timestamp across confirmed income, expense, and saving records.
  Future<DateTime?> getLatestTransactionTimestamp() async {
    final latestIncome = await (select(income)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
    final latestExpense = await (select(expenses)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
    final latestSaving = await (select(savings)
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .getSingleOrNull();
    final candidates = <DateTime>[
      if (latestIncome != null) latestIncome.createdAt,
      if (latestExpense != null) latestExpense.createdAt,
      if (latestSaving != null) latestSaving.date,
    ];
    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => b.compareTo(a));
    return candidates.first;
  }

  /// Checks whether a confirmed SMS transaction already exists with the same
  /// transaction reference, amount, and direction.
  Future<SmsPendingTransaction?> findConfirmedByReferenceAndAmount({
    required String reference,
    required int amountMinor,
    required String direction,
  }) {
    return (select(smsPendingTransactions)
          ..where((t) =>
              t.status.equals('confirmed') &
              t.transactionReference.equals(reference) &
              t.amountMinor.equals(amountMinor) &
              t.direction.equals(direction))
          ..limit(1))
        .getSingleOrNull();
  }
}

class SmsConfirmDbResult {
  final String status; // confirmed, alreadyConfirmed, notFound, rejected, validationFailed
  final String? ledgerType;
  final int? ledgerId;
  final String? errorMessage;
  const SmsConfirmDbResult._(
      this.status, this.ledgerType, this.ledgerId, [this.errorMessage]);
  const SmsConfirmDbResult.notFound() : this._('notFound', null, null);
  const SmsConfirmDbResult.rejected() : this._('rejected', null, null);
  const SmsConfirmDbResult.validationFailed(String message)
      : this._('validationFailed', null, null, message);
  const SmsConfirmDbResult.confirmed(String ledgerType, int ledgerId)
      : this._('confirmed', ledgerType, ledgerId);
  const SmsConfirmDbResult.alreadyConfirmed(String? ledgerType, int? ledgerId)
      : this._('alreadyConfirmed', ledgerType, ledgerId);
  bool get isConfirmed => status == 'confirmed';
  bool get isAlreadyConfirmed => status == 'alreadyConfirmed';
}

/// Convenience getters on generated data classes.
extension SavingsGoalX on SavingsGoal {
  /// Whether the goal has reached its target amount.
  bool get isCompleted => status == 'completed';

  /// Progress toward the target, 0..1.
  double get progress =>
      targetAmount <= 0 ? 0 : (currentAmount / targetAmount).clamp(0.0, 1.0);
}

extension FinancialAnalysiX on FinancialAnalysi {
  /// Parsed depletion date, if predicted.
  DateTime? get depletionDateOrNull => predictedDepletionDate;
}
