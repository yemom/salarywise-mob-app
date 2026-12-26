import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
import '../sms_integration_providers.dart';
import '../sms_integration_service.dart';
import '../sms_transaction.dart';

/// Review screen for SMS-imported transactions pending confirmation.
///
/// Users can confirm, edit basic fields, or reject each transaction. Confirmed
/// transactions are written to the local Drift ledger (expenses/income) with
/// SMS provenance metadata.
class SmsReviewScreen extends ConsumerWidget {
  const SmsReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingSmsTransactionsFilteredProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review SMS transactions'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref
                .read(refreshPendingSmsProvider.notifier)
                .state++,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: pendingAsync.when(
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
            itemBuilder: (context, index) {
              final tx = items[index];
              return _SmsTransactionCard(transaction: tx);
            },
          );
        },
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          AmountText(
            minorUnits: isDebit
                ? -transaction.amountMinor
                : transaction.amountMinor,
            currencyCode: transaction.currency,
            signed: true,
            fontSize: 18,
          ),
          if (transaction.totalDeductedMinor != null &&
              transaction.totalDeductedMinor != transaction.amountMinor) ...[
            const SizedBox(height: 4),
            Text(
              'Total deducted: ${Formatters.money(transaction.totalDeductedMinor!, transaction.currency)} '
              '(incl. fee ${Formatters.money((transaction.feeMinor ?? 0) + (transaction.vatAmountMinor ?? 0), transaction.currency)})',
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
              if (transaction.maskedAccount != null)
                _Meta('Account', transaction.maskedAccount!),
              _Meta('Confidence', '$confidencePct%'),
              _Meta('Source', 'SMS'),
            ],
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
                  onPressed: () => _confirm(context, ref),
                  child: const Text('Confirm'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final isExpense = transaction.direction == 'debit';
    // Pick a category: for expenses use "Other" (id resolved below); for income use type.
    final categories =
        ref.read(expenseCategoriesStreamProvider).value ?? const [];
    int categoryId = categories.isNotEmpty ? categories.first.id : 1;
    // Try to find a matching category by suggested name.
    if (isExpense && transaction.suggestedCategory != null) {
      final match = categories.where((c) =>
          c.name.toLowerCase() ==
          transaction.suggestedCategory!.toLowerCase());
      if (match.isNotEmpty) categoryId = match.first.id;
    } else if (isExpense) {
      final other = categories.where((c) => c.name.toLowerCase() == 'other');
      if (other.isNotEmpty) categoryId = other.first.id;
    }

    final ok = await ref.read(smsIntegrationServiceProvider).confirm(
          transaction,
          isExpense: isExpense,
          title: transaction.merchant ?? transaction.description ?? 'SMS transaction',
          categoryId: categoryId,
          paymentMethod: transaction.provider == 'telebirr' ? 'mobileMoney' : 'bankTransfer',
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
