import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(supabase);
});

class AdminOverview {
  const AdminOverview({
    required this.totalUsers,
    required this.totalVehicles,
    required this.totalOrders,
    required this.pendingMitras,
  });

  final int totalUsers;
  final int totalVehicles;
  final int totalOrders;
  final int pendingMitras;
}

class AdminRepository {
  AdminRepository(this._client);

  final SupabaseClient _client;

  Future<AdminOverview> fetchOverview() async {
    final users = await _client.from('profiles').select('id');
    final vehicles = await _client.from('vehicles').select('id');
    final orders = await _client.from('orders').select('id');
    final pending = await _client
        .from('mitra_profiles')
        .select('user_id')
        .eq('verification_status', 'pending');

    return AdminOverview(
      totalUsers: (users as List).length,
      totalVehicles: (vehicles as List).length,
      totalOrders: (orders as List).length,
      pendingMitras: (pending as List).length,
    );
  }

  Future<void> verifyMitra(String userId, String status) async {
    await _client
        .from('mitra_profiles')
        .update({'verification_status': status})
        .eq('user_id', userId);
  }
}
