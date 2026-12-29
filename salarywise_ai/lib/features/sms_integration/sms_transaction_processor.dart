import 'package:drift/drift.dart' show Value;
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/features/sms_integration/sms_parser.dart';
import 'package:salarywise_ai/features/sms_integration/sms_transaction.dart';

/// Explicit outcome of processing a parsed SMS through [SmsTransactionProcessor].
enum SmsAutoProcessResult {
  autoConfirmedExpense,
  autoConfirmedIncome,
  autoConfirmedTransfer,
  needsAttention,
  alreadyProcessed,
  duplicate,
  invalidTransaction,
  persistenceFailed,
}

class SmsProcessReport {
  final SmsAutoProcessResult result;
  final String? attentionReason;
  final String? suggestedClassification;
  final int? ledgerId;

  const SmsProcessReport({
    required this.result,
    this.attentionReason,
    this.suggestedClassification,
    this.ledgerId,
  });

  bool get isAutoConfirmed =>
      result == SmsAutoProcessResult.autoConfirmedExpense ||
      result == SmsAutoProcessResult.autoConfirmedIncome ||
      result == SmsAutoProcessResult.autoConfirmedTransfer;
}

/// Central offline transaction classification and atomic confirmation engine.
///
/// Evaluates parsed SMS transactions against reliability, ownership, and user
/// automation settings:
/// - Clear, successful outgoing expenses -> atomically registered & confirmed.
/// - Clear, successful incoming transactions -> classified as salary (only with
///   explicit evidence) or other income, and atomically confirmed.
/// - Confidently identified own-account transfers -> recorded in
///   `own_account_transfers` (excluded from income/expenses).
/// - Ambiguous, failed, pending, unlinked refund/reversal, or low-confidence
///   transactions -> routed to Attention (`sms_pending_transactions`).
class SmsTransactionProcessor {
  const SmsTransactionProcessor();

  static final RegExp _failedOrPendingPattern = RegExp(
    r'\b(failed|unsuccessful|declined|rejected|cancelled|canceled|pending|processing|not\s+completed|insufficient\s+balance)\b',
    caseSensitive: false,
  );

  static final RegExp _salaryIndicatorPattern = RegExp(
    r'\b(salary|payroll|monthly\s+pay|wage|stipend)\b',
    caseSensitive: false,
  );

  /// Process a validated [pending] SMS transaction atomically against [db].
  Future<SmsProcessReport> process({
    required SalaryWiseDatabase db,
    required ParsedSmsTransaction parsed,
    required FinancialSmsParser parser,
    required SmsTransaction pending,
    required String rawBody,
    Set<String> knownOwnAccounts = const {},
  }) async {
    if (parsed.amountMinor <= 0 ||
        parsed.direction == SmsTransactionDirection.unknown) {
      return const SmsProcessReport(
        result: SmsAutoProcessResult.invalidTransaction,
        attentionReason: 'Invalid amount or unknown direction',
      );
    }

    final settings = await db.ensureSettings();
    final evaluation = _evaluate(
      parsed: parsed,
      parser: parser,
      rawBody: rawBody,
      settings: settings,
      knownOwnAccounts: knownOwnAccounts,
    );

    try {
      return await db.transaction<SmsProcessReport>(() async {
        // 1. Deduplication across pending + confirmed income + confirmed expenses.
        final existingPending =
            await db.getSmsPendingByDedupKey(pending.dedupKey);
        if (existingPending != null) {
          return SmsProcessReport(
            result: existingPending.status == 'confirmed'
                ? SmsAutoProcessResult.alreadyProcessed
                : SmsAutoProcessResult.duplicate,
            attentionReason: 'Duplicate transaction already recorded',
          );
        }
        if (await db.incomeDedupKeyExists(pending.dedupKey) ||
            await db.expenseDedupKeyExists(pending.dedupKey)) {
          return const SmsProcessReport(
            result: SmsAutoProcessResult.duplicate,
            attentionReason: 'Transaction already exists in financial ledger',
          );
        }

        // Check reference+amount+direction duplicate in ledger.
        if (pending.transactionReference != null &&
            pending.transactionReference!.isNotEmpty) {
          final dup = await db.findConfirmedByReferenceAndAmount(
            reference: pending.transactionReference!,
            amountMinor: pending.amountMinor,
            direction: pending.direction,
          );
          if (dup != null) {
            return const SmsProcessReport(
              result: SmsAutoProcessResult.duplicate,
              attentionReason: 'Matching transaction reference already confirmed',
            );
          }
        }

        // 2. Insert into sms_pending_transactions (rawMessage minimized to null).
        await db.insertSmsPending(
          SmsPendingTransactionsCompanion.insert(
            id: pending.id,
            providerId: pending.provider,
            sender: pending.senderId ?? '',
            transactionReference: Value(pending.transactionReference),
            direction: pending.direction,
            transactionType: pending.type,
            amountMinor: pending.amountMinor,
            serviceFeeMinor: Value(pending.feeMinor),
            vatMinor: Value(pending.vatAmountMinor),
            additionalFeesMinor: Value(pending.additionalFeesMinor),
            totalDeductedMinor: Value(pending.totalDeductedMinor),
            balanceMinor: Value(pending.availableBalanceMinor),
            currency: Value(pending.currency),
            counterparty: Value(
                pending.counterpartyName ?? pending.merchant ?? pending.payer),
            accountIdentifier: Value(pending.maskedAccount ??
                pending.destinationAccount ??
                pending.sourceAccount),
            transactionDate: pending.transactionDate,
            receivedAt: Value(pending.receivedAt),
            description: Value(pending.description),
            confidence: Value(pending.confidence),
            status: const Value('pending'),
            dedupKey: pending.dedupKey,
            rawMessage: const Value(null),
            nativeQueueKey: Value(pending.nativeQueueKey),
            processingStatus: Value(
              evaluation.autoConfirm ? 'auto_confirmed' : 'pending_review',
            ),
            classification: Value(evaluation.classification),
            reviewReason: Value(evaluation.attentionReason),
            needsManualReview: Value(!evaluation.autoConfirm),
            autoConfirmed: Value(evaluation.autoConfirm),
          ),
        );

        if (!evaluation.autoConfirm) {
          return SmsProcessReport(
            result: SmsAutoProcessResult.needsAttention,
            attentionReason: evaluation.attentionReason,
            suggestedClassification: evaluation.classification,
          );
        }

        // 3. Atomically confirm into the appropriate ledger table.
        if (evaluation.target == _AutoTarget.ownTransfer) {
          final transferId = await db.into(db.ownAccountTransfers).insert(
                OwnAccountTransfersCompanion.insert(
                  sourceAccount: pending.sourceAccount ??
                      pending.maskedAccount ??
                      pending.provider,
                  destinationAccount:
                      pending.destinationAccount ?? 'Own account',
                  amountMinor: pending.amountMinor,
                  feeMinor: Value(pending.totalFeesMinor ?? 0),
                  transferDate: pending.transactionDate,
                  reference: Value(pending.transactionReference),
                  dedupKey: pending.dedupKey,
                ),
              );
          await _markAutoConfirmed(
            db: db,
            smsId: pending.id,
            classification: 'own_transfer',
            ledgerType: 'own_transfer',
            ledgerId: transferId,
          );
          return SmsProcessReport(
            result: SmsAutoProcessResult.autoConfirmedTransfer,
            suggestedClassification: 'own_transfer',
            ledgerId: transferId,
          );
        }

        if (evaluation.target == _AutoTarget.income) {
          final isSalary = evaluation.classification == 'salary';
          final incomeId = await db.into(db.income).insert(
                IncomeCompanion.insert(
                  title: _buildTitle(pending, isExpense: false),
                  amount: pending.amountMinor,
                  category: isSalary ? 'salary' : 'Transfer',
                  date: pending.transactionDate,
                  description: Value(_provenance(pending)),
                  incomeType: isSalary ? 'salary' : 'other',
                  status: const Value('received'),
                  dedupKey: Value(pending.dedupKey),
                ),
              );
          await _markAutoConfirmed(
            db: db,
            smsId: pending.id,
            classification: evaluation.classification,
            ledgerType: 'income',
            ledgerId: incomeId,
          );
          return SmsProcessReport(
            result: SmsAutoProcessResult.autoConfirmedIncome,
            suggestedClassification: evaluation.classification,
            ledgerId: incomeId,
          );
        }

        // _AutoTarget.expense
        final categories = await db.getAllExpenseCategories();
        final categoryId = _resolveExpenseCategoryId(
          categories,
          pending.suggestedCategory ?? 'Other',
        );
        final paymentMethod =
            pending.provider == 'telebirr' ? 'mobileMoney' : 'bankTransfer';

        final expenseId = await db.into(db.expenses).insert(
              ExpensesCompanion.insert(
                title: _buildTitle(pending, isExpense: true),
                amount: pending.amountMinor,
                categoryId: categoryId,
                date: pending.transactionDate,
                paymentMethod: paymentMethod,
                description: Value(_provenance(pending)),
                isRecurring: const Value(false),
                dedupKey: Value(pending.dedupKey),
              ),
            );

        // Record transaction fees & VAT separately (never added to principal).
        final totalFees = pending.totalFeesMinor ??
            ((pending.feeMinor ?? 0) +
                (pending.vatAmountMinor ?? 0) +
                (pending.additionalFeesMinor ?? 0));
        if (totalFees > 0) {
          final feeCatId = _resolveFeeCategoryId(categories, categoryId);
          final feeDedup = '${pending.dedupKey}_fee';
          if (!await db.expenseDedupKeyExists(feeDedup)) {
            await db.into(db.expenses).insert(
                  ExpensesCompanion.insert(
                    title: '${pending.provider} transaction fee',
                    amount: totalFees,
                    categoryId: feeCatId,
                    date: pending.transactionDate,
                    paymentMethod: paymentMethod,
                    description: Value(
                        'Fee & VAT for ${pending.transactionReference ?? pending.id}'),
                    isRecurring: const Value(false),
                    dedupKey: Value(feeDedup),
                  ),
                );
          }
        }

        await _markAutoConfirmed(
          db: db,
          smsId: pending.id,
          classification: 'expense',
          ledgerType: 'expense',
          ledgerId: expenseId,
        );

        return SmsProcessReport(
          result: SmsAutoProcessResult.autoConfirmedExpense,
          suggestedClassification: 'expense',
          ledgerId: expenseId,
        );
      });
    } catch (_) {
      return const SmsProcessReport(
        result: SmsAutoProcessResult.persistenceFailed,
        attentionReason: 'Database transaction failed during processing',
      );
    }
  }

  /// Pure decision function: determines whether a parsed SMS can be
  /// auto-confirmed and under what classification, or must go to Attention.
  _Evaluation _evaluate({
    required ParsedSmsTransaction parsed,
    required FinancialSmsParser parser,
    required String rawBody,
    required Setting settings,
    Set<String> knownOwnAccounts = const {},
  }) {
    if (parsed.type == SmsTransactionType.failedTransaction ||
        parsed.type == SmsTransactionType.pendingTransaction ||
        _failedOrPendingPattern.hasMatch(rawBody)) {
      return const _Evaluation(
        autoConfirm: false,
        classification: 'unknown',
        attentionReason: 'Transaction status is pending, failed, or unclear',
      );
    }

    if (!parser.validate(parsed) ||
        parsed.validationStatus != 'valid' ||
        parsed.confidence < parser.minConfidence) {
      return const _Evaluation(
        autoConfirm: false,
        classification: 'unknown',
        attentionReason: 'Low confidence or incomplete transaction details',
      );
    }

    if (parsed.totalDeductedMinor != null &&
        parsed.totalDeductedMinor! < parsed.amountMinor) {
      return const _Evaluation(
        autoConfirm: false,
        classification: 'unknown',
        attentionReason: 'Contradictory transaction and total debit amounts',
      );
    }

    if (parsed.type == SmsTransactionType.refund ||
        parsed.type == SmsTransactionType.reversal) {
      return _Evaluation(
        autoConfirm: false,
        classification:
            parsed.type == SmsTransactionType.refund ? 'refund' : 'reversal',
        attentionReason:
            'Refund or reversal must be linked to its original transaction',
      );
    }

    // Own-account transfer detection (only when ownership is confidently established).
    final src = parsed.sourceAccount?.trim();
    final dst = parsed.destinationAccount?.trim();
    final isKnownOwnTransfer = src != null &&
        dst != null &&
        knownOwnAccounts.contains(src) &&
        knownOwnAccounts.contains(dst);

    if (isKnownOwnTransfer) {
      if (settings.autoClassifyInternalTransfers) {
        return const _Evaluation(
          autoConfirm: true,
          classification: 'own_transfer',
          target: _AutoTarget.ownTransfer,
        );
      }
      return const _Evaluation(
        autoConfirm: false,
        classification: 'own_transfer',
        attentionReason: 'Own-account transfer requires confirmation',
      );
    }

    // Outgoing transaction.
    if (parsed.direction == SmsTransactionDirection.debit) {
      if (parsed.type == SmsTransactionType.other) {
        return const _Evaluation(
          autoConfirm: false,
          classification: 'unknown',
          attentionReason: 'Unclear outgoing transaction type',
        );
      }
      if (!settings.autoConfirmOutgoingExpenses) {
        return const _Evaluation(
          autoConfirm: false,
          classification: 'expense',
          attentionReason: 'Automatic expense confirmation is disabled',
        );
      }
      return const _Evaluation(
        autoConfirm: true,
        classification: 'expense',
        target: _AutoTarget.expense,
      );
    }

    // Incoming transaction.
    if (parsed.direction == SmsTransactionDirection.credit) {
      final isSalary = parsed.type == SmsTransactionType.income ||
          _salaryIndicatorPattern.hasMatch(rawBody);
      final classification = isSalary ? 'salary' : 'other_income';

      if (!settings.autoConfirmIncomingTransactions) {
        return _Evaluation(
          autoConfirm: false,
          classification: classification,
          attentionReason: 'Automatic incoming confirmation is disabled',
        );
      }
      return _Evaluation(
        autoConfirm: true,
        classification: classification,
        target: _AutoTarget.income,
      );
    }

    return const _Evaluation(
      autoConfirm: false,
      classification: 'unknown',
      attentionReason: 'Ambiguous transaction direction',
    );
  }

  Future<void> _markAutoConfirmed({
    required SalaryWiseDatabase db,
    required String smsId,
    required String classification,
    required String ledgerType,
    required int ledgerId,
  }) async {
    await (db.update(db.smsPendingTransactions)..where((t) => t.id.equals(smsId)))
        .write(
      SmsPendingTransactionsCompanion(
        status: const Value('confirmed'),
        processingStatus: const Value('auto_confirmed'),
        classification: Value(classification),
        confirmedLedgerType: Value(ledgerType),
        confirmedLedgerId: Value(ledgerId),
        needsManualReview: const Value(false),
        autoConfirmed: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  static int _resolveExpenseCategoryId(
    List<ExpenseCategory> categories,
    String suggested,
  ) {
    if (categories.isEmpty) return 1;
    final lower = suggested.toLowerCase();
    for (final c in categories) {
      if (c.name.toLowerCase() == lower ||
          c.name.toLowerCase().contains(lower)) {
        return c.id;
      }
    }
    for (final c in categories) {
      if (c.name.toLowerCase().contains('transfer') &&
          lower.contains('transfer')) {
        return c.id;
      }
      if (c.name.toLowerCase() == 'other') return c.id;
    }
    return categories.first.id;
  }

  static int _resolveFeeCategoryId(
    List<ExpenseCategory> categories,
    int fallback,
  ) {
    for (final c in categories) {
      final n = c.name.toLowerCase();
      if (n.contains('banking fee') || n.contains('fee')) return c.id;
    }
    return fallback;
  }

  static String _buildTitle(SmsTransaction t, {required bool isExpense}) {
    final cp = t.counterpartyName ?? t.merchant ?? t.payer;
    if (cp != null && cp.trim().isNotEmpty) {
      return isExpense ? 'Paid $cp' : 'Received from $cp';
    }
    return isExpense
        ? '${t.provider} payment'
        : '${t.provider} receipt';
  }

  static String _provenance(SmsTransaction t) {
    final buf = StringBuffer()
      ..writeln('Source: SMS (${t.provider})')
      ..writeln('Sender: ${t.senderId ?? 'unknown'}');
    if (t.transactionReference != null) {
      buf.writeln('Reference: ${t.transactionReference}');
    }
    buf.write('Provenance: sms_auto_confirmed');
    return buf.toString();
  }
}

enum _AutoTarget { expense, income, ownTransfer }

class _Evaluation {
  final bool autoConfirm;
  final String classification;
  final String? attentionReason;
  final _AutoTarget? target;

  const _Evaluation({
    required this.autoConfirm,
    required this.classification,
    this.attentionReason,
    this.target,
  });
}
