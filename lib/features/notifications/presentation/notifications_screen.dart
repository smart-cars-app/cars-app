import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/notification_model.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 60 && diff.inMinutes >= 0) {
      final mins = diff.inMinutes <= 1 ? 1 : diff.inMinutes;
      return 'منذ $mins دقيقة';
    }
    if (diff.inHours < 24 && diff.inHours >= 0) {
      return 'منذ ${diff.inHours} ساعة';
    }
    if (diff.inDays == 1) {
      return 'أمس';
    }
    if (diff.inDays > 1 && diff.inDays < 7) {
      return 'منذ ${diff.inDays} أيام';
    }
    return DateFormat('yyyy/MM/dd', 'en_US').format(timestamp);
  }

  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.newArrival:
        return Icons.directions_car_filled_rounded;
      case NotificationType.financingOffer:
        return Icons.account_balance_wallet_rounded;
      case NotificationType.priceDrop:
        return Icons.local_offer_rounded;
      case NotificationType.orderUpdate:
        return Icons.assignment_turned_in_rounded;
    }
  }

  Color _colorForType(NotificationType type, AppColorPalette colors) {
    switch (type) {
      case NotificationType.newArrival:
        return colors.primary;
      case NotificationType.financingOffer:
        return AppColors.warmAmber;
      case NotificationType.priceDrop:
        return AppColors.success;
      case NotificationType.orderUpdate:
        return colors.primaryLight;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          TextButton(
            onPressed: unreadCount > 0
                ? () =>
                    ref.read(notificationsProvider.notifier).markAllAsRead()
                : null,
            child: const Text('تحديد الكل كمقروء'),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: colors.primarySoft,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        size: 40,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'لا توجد إشعارات حالياً',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'سنُعلمك فور وصول سيارات جديدة أو توفر عروض تمويل حصرية.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = notifications[index];
                final accent = _colorForType(item.type, colors);
                final isUnread = !item.isRead;

                return Container(
                  decoration: BoxDecoration(
                    color: isUnread ? colors.primarySoft : colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isUnread
                          ? colors.primary.withValues(alpha: 0.45)
                          : colors.border,
                      width: isUnread ? 1.2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.cardShadow,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        ref
                            .read(notificationsProvider.notifier)
                            .markAsRead(item.id);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                _iconForType(item.type),
                                color: accent,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          item.type.label,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: accent,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        _formatTimestamp(item.timestamp),
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colors.textMuted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (isUnread) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          width: 9,
                                          height: 9,
                                          decoration: BoxDecoration(
                                            color: colors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: isUnread
                                          ? FontWeight.w800
                                          : FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.body,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.textSecondary,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
