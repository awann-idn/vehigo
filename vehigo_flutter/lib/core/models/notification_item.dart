enum NotificationTone {
  success,
  info,
  warning;

  static NotificationTone fromString(String? value) {
    for (final t in NotificationTone.values) {
      if (t.name == value) return t;
    }
    return NotificationTone.info;
  }
}

enum NotificationLinkType { chat, order }

enum NotificationCategory { order, chat, promo }

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.tone,
    this.read,
    this.linkType,
    this.linkId,
    this.category,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final NotificationTone tone;
  final bool? read;
  final NotificationLinkType? linkType;
  final String? linkId;
  final NotificationCategory? category;
  final String? createdAt;

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final linkTypeStr = (json['linkType'] ?? json['link_type']) as String?;
    final categoryStr = json['category'] as String?;

    return NotificationItem(
      id: json['id'] as String,
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      time: (json['time'] as String?) ?? '',
      tone: NotificationTone.fromString(json['tone'] as String?),
      read: json['read'] as bool?,
      linkType: linkTypeStr == 'chat'
          ? NotificationLinkType.chat
          : linkTypeStr == 'order'
              ? NotificationLinkType.order
              : null,
      linkId: (json['linkId'] ?? json['link_id']) as String?,
      category: categoryStr == 'order'
          ? NotificationCategory.order
          : categoryStr == 'chat'
              ? NotificationCategory.chat
              : categoryStr == 'promo'
                  ? NotificationCategory.promo
                  : null,
      createdAt: (json['createdAt'] ?? json['created_at']) as String?,
    );
  }
}
