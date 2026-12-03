import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/chat.dart';
import '../../../core/supabase/supabase_client.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(supabase);
});

class ChatRepository {
  ChatRepository(this._client);

  final SupabaseClient _client;

  Future<List<ChatThread>> fetchChatThreads({String? userId}) async {
    var query = _client.from('chats').select('*');
    if (userId != null) {
      query = query.or('renter_id.eq.$userId,mitra_id.eq.$userId');
    }
    final rows = List<Map<String, dynamic>>.from(
      await query.order('created_at', ascending: false),
    );
    if (rows.isEmpty) return const [];

    final chatIds = rows.map((r) => r['id'] as String).toList();
    final counterpartIds = rows
        .map((r) =>
            (r['renter_id'] == userId ? r['mitra_id'] : r['renter_id'])
                as String?)
        .whereType<String>()
        .toSet()
        .toList();

    final profileRows = counterpartIds.isEmpty
        ? <Map<String, dynamic>>[]
        : List<Map<String, dynamic>>.from(
            await _client
                .from('profile_directory')
                .select('id, full_name')
                .inFilter('id', counterpartIds),
          );
    final nameMap = {
      for (final p in profileRows)
        p['id'] as String: (p['full_name'] as String?) ?? '',
    };

    final messageRows = List<Map<String, dynamic>>.from(
      await _client
          .from('messages')
          .select('id, chat_id, sender_id, body, read_at, created_at')
          .inFilter('chat_id', chatIds)
          .order('created_at', ascending: false),
    );

    return rows.map((row) {
      final chatId = row['id'] as String;
      final counterpartId =
          (row['renter_id'] == userId ? row['mitra_id'] : row['renter_id'])
              as String;
      final threadMsgs =
          messageRows.where((m) => m['chat_id'] == chatId).toList();
      final last = threadMsgs.isNotEmpty ? threadMsgs.first : null;
      final unread = threadMsgs
          .where((m) => m['sender_id'] != userId && m['read_at'] == null)
          .length;

      return ChatThread(
        id: chatId,
        name: nameMap[counterpartId]?.isNotEmpty == true
            ? nameMap[counterpartId]!
            : (row['renter_id'] == userId ? 'Mitra rental' : 'Penyewa rental'),
        lastMessage: (last?['body'] as String?) ?? 'Buka percakapan',
        time: (last?['created_at'] ?? row['created_at'] ?? '') as String,
        unread: unread,
        online: false,
        counterpartId: counterpartId,
        orderId: row['order_id'] as String?,
      );
    }).toList();
  }

  Future<List<ChatMessage>> fetchChatMessages(
    String chatId, {
    String? userId,
  }) async {
    final rows = List<Map<String, dynamic>>.from(
      await _client
          .from('messages')
          .select('*')
          .eq('chat_id', chatId)
          .order('created_at', ascending: true),
    );

    return rows
        .map(
          (m) => ChatMessage(
            id: m['id'] as String,
            fromMe: userId != null && m['sender_id'] == userId,
            text: (m['body'] as String?) ?? '',
            time: (m['created_at'] as String?) ?? '',
            read: m['read_at'] != null,
            kind: ChatMessageKind.fromString(m['kind'] as String?),
          ),
        )
        .toList();
  }

  Future<void> markChatRead(String chatId) async {
    await _client.rpc('mark_chat_read', params: {'p_chat_id': chatId});
  }

  Future<void> sendChatMessage({
    required String chatId,
    required String senderId,
    required String body,
    ChatMessageKind kind = ChatMessageKind.text,
  }) async {
    await _client.from('messages').insert({
      'chat_id': chatId,
      'sender_id': senderId,
      'body': body,
      'kind': kind.name,
    });
  }
}
