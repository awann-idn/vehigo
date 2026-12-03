import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';

final documentsRepositoryProvider = Provider<DocumentsRepository>((ref) {
  return DocumentsRepository(supabase);
});

class UserDocument {
  const UserDocument({
    required this.id,
    required this.docType,
    required this.status,
    this.storagePath,
    this.createdAt,
  });

  final String id;
  final String docType;
  final String status;
  final String? storagePath;
  final String? createdAt;

  factory UserDocument.fromJson(Map<String, dynamic> json) {
    return UserDocument(
      id: json['id'] as String,
      docType: (json['doc_type'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'pending',
      storagePath: json['storage_path'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}

class DocumentsRepository {
  DocumentsRepository(this._client);

  final SupabaseClient _client;

  Future<List<UserDocument>> fetchMyDocuments(String userId) async {
    final rows = List<Map<String, dynamic>>.from(
      await _client
          .from('documents')
          .select('*')
          .eq('user_id', userId)
          .order('created_at', ascending: false),
    );
    return rows.map(UserDocument.fromJson).toList();
  }
}
