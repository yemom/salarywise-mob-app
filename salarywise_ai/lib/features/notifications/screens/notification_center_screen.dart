
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';

/// In-app notification center backed by the local database.
class NotificationCenterScreen extends ConsumerWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final notifications = ref.watch(notificationsStreamProvider).value ?? const [];
    final unread = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Alerts'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () async {
                final db = ref.read(databaseProvider);
                for (final notification in notifications.where((n) => !n.isRead)) {
                  await db.markNotificationRead(notification.id);
                }
              },
              child: const Text('Mark read'),
            ),
        ],
      ),
      body: SafeArea(
        child: notifications.isEmpty
            ? const EmptyState(
                icon: Icons.notifications_none,
                title: 'No alerts yet',
                subtitle:
                    'Critical 10% balance alerts, 10-day analysis reports and savings updates appear here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(18),
                itemCount: notifications.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  final accent = _accentFor(notification.notificationType);
                  final icon = _iconFor(notification.notificationType);
                  return FinanceCard(
                    padding: EdgeInsets.zero,
                    borderColor: notification.isRead
                        ? null
                        : accent.withValues(alpha: 0.45),
                    onTap: () async {
                      if (!notification.isRead) {
                        await ref
                            .read(databaseProvider)
                            .markNotificationRead(notification.id);
                      }
                    },
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            width: 4,
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(18),
                                bottomLeft: Radius.circular(18),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(icon, color: accent, size: 18),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                notification.title,
                                                style: theme.textTheme.titleSmall
                                                    ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700),
                                              ),
                                            ),
                                            if (!notification.isRead)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  color: accent,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          notification.message,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(height: 1.35),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          Formatters.relativeDate(
                                              notification.createdAt),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Color _accentFor(String type) {
    if (type.startsWith('LOW_BALANCE_10_PERCENT') ||
        type == 'CRITICAL_LOW_BALANCE_10') {
      return AppColors.lightCritical;
    }
    return switch (type) {
      'SPENDING_THRESHOLD' ||
      'SALARY_DEPLETION' ||
      'SPENDING_ANOMALY' =>
        AppColors.lightWarning,
      'SAVINGS_PROGRESS' || 'POSITIVE_FEEDBACK' => AppColors.lightSuccess,
      _ => AppColors.stitchBlue,
    };
  }

  IconData _iconFor(String type) {
    if (type.startsWith('LOW_BALANCE_10_PERCENT') ||
        type == 'CRITICAL_LOW_BALANCE_10') {
      return Icons.warning_rounded;
    }
    return switch (type) {
      'SPENDING_THRESHOLD' => Icons.speed,
      'SALARY_DEPLETION' => Icons.hourglass_bottom,
      'SPENDING_ANOMALY' => Icons.warning_amber,
      'SAVINGS_PROGRESS' => Icons.savings,
      'POSITIVE_FEEDBACK' => Icons.thumb_up_alt_outlined,
      'ANALYSIS_COMPLETE' => Icons.auto_awesome,
      _ => Icons.notifications_none,
    };
  }
}
