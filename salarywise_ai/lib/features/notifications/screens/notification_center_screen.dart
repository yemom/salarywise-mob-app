
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';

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
        title: const Text('Notifications'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () async {
                final db = ref.read(databaseProvider);
                for (final notification in notifications.where((n) => !n.isRead)) {
                  await db.markNotificationRead(notification.id);
                }
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: SafeArea(
        child: notifications.isEmpty
            ? const EmptyState(
                icon: Icons.notifications_none,
                title: 'No notifications',
                subtitle:
                    'Financial alerts, 10-day analysis reports and savings updates appear here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: notifications.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  final icon = _iconFor(notification.notificationType);
                  return AppCard(
                    color: notification.isRead
                        ? null
                        : theme.colorScheme.secondary.withValues(alpha: 0.06),
                    onTap: () async {
                      if (!notification.isRead) {
                        await ref
                            .read(databaseProvider)
                            .markNotificationRead(notification.id);
                      }
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, color: theme.colorScheme.secondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(notification.title,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(fontSize: 14)),
                                  ),
                                  if (!notification.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.secondary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(notification.message,
                                  style: theme.textTheme.bodyMedium),
                              const SizedBox(height: 4),
                              Text(
                                Formatters.relativeDate(notification.createdAt),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  IconData _iconFor(String type) {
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
