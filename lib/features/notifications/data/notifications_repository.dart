import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/app_notification.dart';

/// The signed-in person's inbox (`/api/app/notifications*`).
class NotificationsRepository {
  NotificationsRepository(this._api);

  final ApiClient _api;

  /// Newest first; [before] is the last page's `nextCursor`.
  Future<NotificationPage> list({String? before}) async =>
      NotificationPage.fromJson(
        await _api.get(
          '/api/app/notifications',
          query: before == null ? null : {'before': before},
          auth: true,
        ),
      );

  Future<int> unread() async {
    final data = await _api.get('/api/app/notifications/count', auth: true);
    final count = data is Map ? data['count'] : null;
    return count is num ? count.toInt() : 0;
  }

  /// Marks [ids] read, or everything when left out.
  Future<void> markRead([List<String>? ids]) =>
      _api.post('/api/app/notifications/read', body: {'ids': ?ids});
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  return NotificationsRepository(ref.watch(apiClientProvider));
});

/// Unread notifications, for the Account badges; 0 signed out or offline.
/// Checked again every two minutes.
final unreadCountProvider = FutureProvider<int>((ref) async {
  if (ref.watch(currentUserProvider) == null) return 0;
  final timer = Timer(const Duration(minutes: 2), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  try {
    return await ref.read(notificationsRepositoryProvider).unread();
  } catch (_) {
    return 0;
  }
});
