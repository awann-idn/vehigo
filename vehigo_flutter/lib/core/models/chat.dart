enum ChatMessageKind {
  text,
  emergency,
  image,
  order;

  static ChatMessageKind fromString(String? value) {
    for (final k in ChatMessageKind.values) {
      if (k.name == value) return k;
    }
    return ChatMessageKind.text;
  }
}

class ChatThread {
  const ChatThread({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unread,
    required this.online,
    this.phone,
    this.counterpartId,
    this.orderId,
  });

  final String id;
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  final bool online;
  final String? phone;
  final String? counterpartId;
  final String? orderId;

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    return ChatThread(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      lastMessage: (json['lastMessage'] ?? json['last_message'] ?? '') as String,
      time: (json['time'] as String?) ?? '',
      unread: (json['unread'] as num?)?.toInt() ?? 0,
      online: (json['online'] as bool?) ?? false,
      phone: json['phone'] as String?,
      counterpartId: (json['counterpartId'] ?? json['counterpart_id']) as String?,
      orderId: (json['orderId'] ?? json['order_id']) as String?,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.fromMe,
    required this.text,
    required this.time,
    this.read,
    this.kind = ChatMessageKind.text,
  });

  final String id;
  final bool fromMe;
  final String text;
  final String time;
  final bool? read;
  final ChatMessageKind kind;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      fromMe: (json['fromMe'] ?? json['from_me'] ?? false) as bool,
      text: (json['text'] as String?) ?? '',
      time: (json['time'] as String?) ?? '',
      read: json['read'] as bool?,
      kind: ChatMessageKind.fromString(json['kind'] as String?),
    );
  }
}
