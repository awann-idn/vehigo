import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/notification_item.dart';
import '../../../core/supabase/supabase_client.dart';

final notificationsRepositoryProvider =
    Provider<NotificationsRepository>((ref) {
  return NotificationsRepository(supabase);
});

class NotificationsRepository {
  NotificationsRepository(this._client);

  final SupabaseClient _client;

  Future<List<NotificationItem>> fetchNotifications({String? userId}) async {
    var query = _client.from('notifications').select('*');
    if (userId != null) {
      query = query.eq('user_id', userId);
    }
    final rows = List<Map<String, dynamic>>.from(
      await query.order('created_at', ascending: false),
    );

    return rows.map((n) {
      final linkTypeStr = n['link_type'] as String?;
      final categoryStr = n['category'] as String?;
      final typeStr = n['type'] as String?;

      return NotificationItem(
        id: n['id'] as String,
        title: (n['title'] as String?) ?? '',
        body: (n['body'] as String?) ?? '',
        time: (n['created_at'] as String?) ?? '',
        tone: typeStr == 'success'
            ? NotificationTone.success
            : typeStr == 'warning'
                ? NotificationTone.warning
                : NotificationTone.info,
        read: n['read_at'] != null,
        linkType: linkTypeStr == 'chat'
            ? NotificationLinkType.chat
            : linkTypeStr == 'order'
                ? NotificationLinkType.order
                : null,
        linkId: n['link_id'] as String?,
        category: categoryStr == 'chat'
            ? NotificationCategory.chat
            : categoryStr == 'promo'
                ? NotificationCategory.promo
                : NotificationCategory.order,
        createdAt: n['created_at'] as String?,
      );
    }).toList();
  }

  Future<void> markNotificationRead(String id) async {
    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id);
  }

  Future<void> markAllNotificationsRead(String userId) async {
    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('user_id', userId)
        .isFilter('read_at', null);
  }

  Future<void> markLinkRead(String linkType, String linkId) async {
    await _client.rpc(
      'mark_link_read',
      params: {'p_link_type': linkType, 'p_link_id': linkId},
    );
  }
}
