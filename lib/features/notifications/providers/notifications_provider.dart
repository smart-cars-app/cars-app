import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/notification_model.dart';
import '../../../data/repositories/app_repository.dart';

/// Manages dealership notifications and their read/unread state.
class NotificationsNotifier extends Notifier<List<NotificationModel>> {
  @override
  List<NotificationModel> build() {
    return ref.read(appRepositoryProvider).getNotifications();
  }

  int get unreadCount => state.where((item) => !item.isRead).length;

  void markAsRead(String id) {
    var changed = false;
    final updated = state.map((item) {
      if (item.id == id && !item.isRead) {
        changed = true;
        return item.copyWith(isRead: true);
      }
      return item;
    }).toList(growable: false);

    if (changed) {
      state = updated;
    }
  }

  void markAllAsRead() {
    if (unreadCount == 0) return;
    state = state
        .map((item) => item.isRead ? item : item.copyWith(isRead: true))
        .toList(growable: false);
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<NotificationModel>>(
  NotificationsNotifier.new,
);

/// Live unread notification counter used for the Home screen bell badge.
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.where((item) => !item.isRead).length;
});
