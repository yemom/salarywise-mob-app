import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/salarywise_database.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
import '../sms_integration_providers.dart';
import '../sms_integration_service.dart';
import '../sms_transaction.dart';

/// Review screen for SMS-imported transactions pending confirmation and
/// dead-lettered / failed messages requiring manual attention.
class SmsReviewScreen extends ConsumerWidget {
  const SmsReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingSmsTransactionsFilteredProvider);
    final deadLettersAsync = ref.watch(deadLetterSmsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Review SMS transactions'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: () =>
                  ref.read(refreshPendingSmsProvider.notifier).state++,
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(
                text:
                    'Pending (${pendingAsync.valueOrNull?.length ?? 0})',
              ),
              Tab(
                text:
                    'Needs Attention (${deadLettersAsync.valueOrNull?.length ?? 0})',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            pendingAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load: $e')),
              data: (items) {
                if (items.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No pending SMS transactions.\n\nWhen a supported financial SMS arrives, it will appear here for review.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _SmsTransactionCard(transaction: items[index]),
                );
              },
            ),
            deadLettersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load: $e')),
              data: (items) {
                if (items.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No failed SMS messages.\n\nMessages that repeatedly fail parsing will appear here for manual review.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _DeadLetterCard(item: items[index]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DeadLetterCard extends ConsumerWidget {
  final SmsDeadLetter item;
  const _DeadLetterCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightWarning.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lightWarning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  (item.providerId ?? 'UNKNOWN').toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightWarning,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Status: ${item.processingStatus} • Retries: ${item.retryCount}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Sender: ${item.sender}',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (item.lastError != null) ...[
            const SizedBox(height: 4),
            Text(
              'Reason: ${item.lastError}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ],
          if (item.diagnosticInfo != null && item.diagnosticInfo!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Masked preview: ${item.diagnosticInfo}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    await ref
                        .read(smsIntegrationServiceProvider)
                        .dismissDeadLetter(item.id);
                    ref.read(refreshPendingSmsProvider.notifier).state++;
                  },
                  child: const Text('Dismiss'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () async {
                    await ref
                        .read(smsIntegrationServiceProvider)
                        .retryDeadLetter(item.id);
                    ref.read(refreshPendingSmsProvider.notifier).state++;
                  },
                  child: const Text('Retry'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmsTransactionCard extends ConsumerWidget {
  final SmsTransaction transaction;
  const _SmsTransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDebit = transaction.direction == 'debit';
    final confidencePct = (transaction.confidence * 100).round();
    final classification = SmsClassification.fromDb(transaction.classification);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.stitchBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.stitchBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  transaction.provider.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.stitchBlue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _ConfidenceBadge(confidence: transaction.confidence),
              const Spacer(),
              Text(
                isDebit ? 'Debit' : 'Credit',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDebit
                      ? AppColors.lightCritical
                      : AppColors.lightSuccess,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            transaction.merchant ?? transaction.description ?? 'Transaction',
            style:
                theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          AmountText(
            minorUnits:
                isDebit ? -transaction.amountMinor : transaction.amountMinor,
            currencyCode: transaction.currency,
            signed: true,
            fontSize: 18,
          ),
          if (transaction.totalDeductedMinor != null &&
              transaction.totalDeductedMinor != transaction.amountMinor) ...[
            const SizedBox(height: 4),
            Text(
              'Total deducted: ${Formatters.money(transaction.totalDeductedMinor!, transaction.currency)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _Meta('Date', Formatters.date(transaction.transactionDate)),
              if (transaction.transactionReference != null)
                _Meta('Ref', transaction.transactionReference!),
              if (transaction.feeMinor != null && transaction.feeMinor! > 0)
                _Meta('Fee', Formatters.money(transaction.feeMinor!, transaction.currency)),
              if (transaction.vatAmountMinor != null && transaction.vatAmountMinor! > 0)
                _Meta('VAT', Formatters.money(transaction.vatAmountMinor!, transaction.currency)),
              if (transaction.additionalFeesMinor != null && transaction.additionalFeesMinor! > 0)
                _Meta('Other fees', Formatters.money(transaction.additionalFeesMinor!, transaction.currency)),
              if (transaction.maskedAccount != null)
                _Meta('Account', transaction.maskedAccount!),
              if (transaction.destinationBank != null)
                _Meta('Bank', transaction.destinationBank!),
              if (transaction.channel != null)
                _Meta('Channel', transaction.channel!),
              _Meta('Status', transaction.processingStatus),
              _Meta('Confidence', '$confidencePct%'),
            ],
          ),
          if (transaction.reviewReason != null &&
              transaction.reviewReason!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.lightWarning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Review reason: ${transaction.reviewReason}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.lightWarning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          DropdownButtonFormField<SmsClassification>(
            initialValue: classification,
            decoration: const InputDecoration(
              labelText: 'Classification',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            items: SmsClassification.values
                .map((c) => DropdownMenuItem(
                      value: c,
                      child: Text(c.label),
                    ))
                .toList(),
            onChanged: (value) async {
              if (value == null) return;
              await ref
                  .read(smsIntegrationServiceProvider)
                  .updateClassification(transaction, value);
              ref.read(refreshPendingSmsProvider.notifier).state++;
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _reject(context, ref),
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => _confirm(context, ref, classification),
                  child: const Text('Confirm'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref,
      SmsClassification classification) async {
    var effective = classification;
    if (effective == SmsClassification.unknown) {
      final picked = await showDialog<SmsClassification>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Select classification'),
          children: [
            for (final c in SmsClassification.values
                .where((c) => c != SmsClassification.unknown))
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, c),
                child: Text(c.label),
              ),
          ],
        ),
      );
      if (picked == null || !context.mounted) return;
      effective = picked;
      await ref
          .read(smsIntegrationServiceProvider)
          .updateClassification(transaction, effective);
      if (!context.mounted) return;
    }

    if (effective == SmsClassification.ownTransfer) {
      final categories =
          ref.read(expenseCategoriesStreamProvider).value ?? const [];
      final feeCatId = categories.isNotEmpty ? categories.first.id : null;
      final res = await ref
          .read(smsIntegrationServiceProvider)
          .confirmAsOwnTransfer(
            transaction,
            sourceAccount: transaction.sourceAccount ??
                transaction.maskedAccount ??
                transaction.provider,
            destinationAccount:
                transaction.destinationAccount ?? 'Own account',
            feeMinor: transaction.totalFeesMinor ?? 0,
            feeCategoryId: feeCatId,
          );
      if (!context.mounted) return;
      ref.read(refreshPendingSmsProvider.notifier).state++;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res == SmsConfirmResult.confirmed ||
                res == SmsConfirmResult.alreadyConfirmed
            ? 'Recorded as own-account transfer (excluded from income/expenses).'
            : 'Could not save own-account transfer.'),
      ));
      return;
    }

    if (effective == SmsClassification.refund ||
        effective == SmsClassification.reversal) {
      await _confirmAdjustment(context, ref, effective);
      return;
    }

    final isExpense = effective == SmsClassification.expense;
    await _confirmAsLedgerEntry(
      context,
      ref,
      isExpense: isExpense,
      classification: effective,
    );
  }

  Future<void> _confirmAdjustment(BuildContext context, WidgetRef ref,
      SmsClassification effective) async {
    final db = ref.read(databaseProvider);
    final isRefund = effective == SmsClassification.refund;
    final expenses = await db.getAllExpenses();
    final incomes = await db.getAllIncome();
    if (!context.mounted) return;

    final candidates = isRefund
        ? expenses
            .map((e) => (
                  type: 'expense',
                  id: e.id,
                  label: '${e.title} (${Formatters.money(e.amount, transaction.currency)})',
                ))
            .toList()
        : [
            ...expenses.map((e) => (
                  type: 'expense',
                  id: e.id,
                  label:
                      'Expense: ${e.title} (${Formatters.money(e.amount, transaction.currency)})',
                )),
            ...incomes.map((i) => (
                  type: 'income',
                  id: i.id,
                  label:
                      'Income: ${i.title} (${Formatters.money(i.amount, transaction.currency)})',
                )),
          ];

    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
          'No original transaction found to link. Kept in review.',
        ),
      ));
      return;
    }

    final picked = await showDialog<({String type, int id, String label})>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          isRefund
              ? 'Select original expense for refund'
              : 'Select original transaction for reversal',
        ),
        children: [
          for (final c in candidates.take(20))
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, c),
              child: Text(c.label),
            ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;

    final res = await ref.read(smsIntegrationServiceProvider).confirmAsAdjustment(
          transaction,
          adjustmentType: effective.dbValue,
          originalLedgerType: picked.type,
          originalLedgerId: picked.id,
        );
    if (!context.mounted) return;
    ref.read(refreshPendingSmsProvider.notifier).state++;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(res == SmsConfirmResult.confirmed
          ? '${effective.label} linked and confirmed.'
          : res == SmsConfirmResult.validationFailed
              ? 'Amount exceeds remaining refundable amount.'
              : 'Could not confirm adjustment.'),
    ));
  }

  Future<void> _confirmAsLedgerEntry(
    BuildContext context,
    WidgetRef ref, {
    required bool isExpense,
    required SmsClassification classification,
  }) async {
    final categories =
        ref.read(expenseCategoriesStreamProvider).value ?? const [];
    int categoryId = categories.isNotEmpty ? categories.first.id : 1;

    if (isExpense && transaction.suggestedCategory != null) {
      final match = categories.where((c) =>
          c.name.toLowerCase() ==
          transaction.suggestedCategory!.toLowerCase());
      if (match.isNotEmpty) categoryId = match.first.id;
    } else if (isExpense) {
      final other = categories.where((c) => c.name.toLowerCase() == 'other');
      if (other.isNotEmpty) categoryId = other.first.id;
    }

    final updatedTx = SmsTransaction(
      id: transaction.id,
      provider: transaction.provider,
      notificationFormat: transaction.notificationFormat,
      senderId: transaction.senderId,
      transactionReference: transaction.transactionReference,
      amountMinor: transaction.amountMinor,
      currency: transaction.currency,
      direction: transaction.direction,
      type: transaction.type,
      transactionDate: transaction.transactionDate,
      accountOwner: transaction.accountOwner,
      sourceAccount: transaction.sourceAccount,
      destinationAccount: transaction.destinationAccount,
      counterpartyName: transaction.counterpartyName,
      counterpartyAccount: transaction.counterpartyAccount,
      merchant: transaction.merchant,
      payer: transaction.payer,
      maskedAccount: transaction.maskedAccount,
      description: transaction.description,
      feeMinor: transaction.feeMinor,
      vatAmountMinor: transaction.vatAmountMinor,
      vatPercent: transaction.vatPercent,
      additionalFeesMinor: transaction.additionalFeesMinor,
      totalDeductedMinor: transaction.totalDeductedMinor,
      totalCreditedMinor: transaction.totalCreditedMinor,
      availableBalanceMinor: transaction.availableBalanceMinor,
      receiptUrl: transaction.receiptUrl,
      destinationBank: transaction.destinationBank,
      channel: transaction.channel,
      totalFeesMinor: transaction.totalFeesMinor,
      validationStatus: transaction.validationStatus,
      rawMessage: transaction.rawMessage,
      confidence: transaction.confidence,
      suggestedCategory: transaction.suggestedCategory,
      classification: classification.dbValue,
      processingStatus: transaction.processingStatus,
      reviewReason: transaction.reviewReason,
      needsManualReview: transaction.needsManualReview,
      nativeQueueKey: transaction.nativeQueueKey,
      linkedTransactionId: transaction.linkedTransactionId,
      receivedAt: transaction.receivedAt,
      createdAt: transaction.createdAt,
    );

    final title =
        transaction.merchant ?? transaction.description ?? 'SMS transaction';

    final ok = await ref.read(smsIntegrationServiceProvider).confirm(
          updatedTx,
          isExpense: isExpense,
          title: title,
          categoryId: categoryId,
          paymentMethod:
              transaction.provider == 'telebirr' ? 'mobileMoney' : 'bankTransfer',
          description: transaction.description,
          transactionDate: transaction.transactionDate,
        );

    if (!context.mounted) return;
    ref.read(refreshPendingSmsProvider.notifier).state++;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Transaction confirmed' : 'Could not save transaction'),
    ));
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    await ref.read(smsIntegrationServiceProvider).reject(transaction);
    if (!context.mounted) return;
    ref.read(refreshPendingSmsProvider.notifier).state++;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaction rejected')),
    );
  }
}

class _ConfidenceBadge extends StatelessWidget {
  final double confidence;
  const _ConfidenceBadge({required this.confidence});

  @override
  Widget build(BuildContext context) {
    final pct = (confidence * 100).round();
    final color = confidence >= 0.85
        ? AppColors.lightSuccess
        : confidence >= 0.6
            ? AppColors.lightWarning
            : AppColors.lightCritical;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$pct% confidence',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final String label;
  final String value;
  const _Meta(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RichText(
      text: TextSpan(
        style: theme.textTheme.bodySmall
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        children: [
          TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          TextSpan(text: value),
        ],
      ),
    );
  }
}
