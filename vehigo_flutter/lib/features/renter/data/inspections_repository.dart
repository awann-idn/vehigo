import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';

final inspectionsRepositoryProvider = Provider<InspectionsRepository>((ref) {
  return InspectionsRepository(supabase);
});

class InspectionsRepository {
  InspectionsRepository(this._client);

  final SupabaseClient _client;

  Future<void> saveInspection({
    required String orderId,
    required String type,
    required String conditionNotes,
    List<String> photoUrls = const [],
  }) async {
    await _client.from('inspections').insert({
      'order_id': orderId,
      'type': type,
      'condition_notes': conditionNotes,
      'photo_urls': photoUrls,
    });
  }
}
