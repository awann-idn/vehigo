import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';

final mitrasRepositoryProvider = Provider<MitrasRepository>((ref) {
  return MitrasRepository(supabase);
});

class MitraProfile {
  const MitraProfile({
    required this.userId,
    required this.businessName,
    this.city,
    this.verificationStatus = 'pending',
  });

  final String userId;
  final String businessName;
  final String? city;
  final String verificationStatus;

  factory MitraProfile.fromJson(Map<String, dynamic> json) {
    return MitraProfile(
      userId: json['user_id'] as String,
      businessName: (json['business_name'] as String?) ?? '',
      city: json['city'] as String?,
      verificationStatus:
          (json['verification_status'] as String?) ?? 'pending',
    );
  }
}

class MitrasRepository {
  MitrasRepository(this._client);

  final SupabaseClient _client;

  Future<MitraProfile?> fetchMyMitraProfile(String userId) async {
    final row = await _client
        .from('mitra_profiles')
        .select('*')
        .eq('user_id', userId)
        .maybeSingle();
    if (row == null) return null;
    return MitraProfile.fromJson(row);
  }

  Future<void> saveMitraRegistration({
    required String userId,
    required String businessName,
    required String city,
    String? address,
    String? phone,
  }) async {
    await _client.from('mitra_profiles').upsert({
      'user_id': userId,
      'business_name': businessName,
      'city': city,
      'address': ?address,
      'phone': ?phone,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
