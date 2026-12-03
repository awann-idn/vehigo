import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';

final availabilityRepositoryProvider = Provider<AvailabilityRepository>((ref) {
  return AvailabilityRepository(supabase);
});

class AvailabilityRepository {
  AvailabilityRepository(this._client);

  final SupabaseClient _client;

  Future<List<String>> fetchUnavailableDates({
    required String vehicleId,
    required String from,
    required String to,
  }) async {
    final data = await _client.rpc(
      'get_vehicle_unavailable_dates',
      params: {'p_vehicle_id': vehicleId, 'p_from': from, 'p_to': to},
    );
    if (data is List) {
      return data.map((e) => e.toString()).toList();
    }
    return const [];
  }

  Future<void> setVehicleDateBlocked({
    required String vehicleId,
    required String date,
    required bool blocked,
    String? reason,
  }) async {
    if (blocked) {
      await _client.from('vehicle_availability').upsert({
        'vehicle_id': vehicleId,
        'blocked_date': date,
        'reason': reason,
      });
    } else {
      await _client
          .from('vehicle_availability')
          .delete()
          .eq('vehicle_id', vehicleId)
          .eq('blocked_date', date);
    }
  }
}
