import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/vehicle.dart';
import '../../../core/supabase/supabase_client.dart';

final vehiclesRepositoryProvider = Provider<VehiclesRepository>((ref) {
  return VehiclesRepository(supabase);
});

class VehiclesRepository {
  VehiclesRepository(this._client);

  final SupabaseClient _client;

  Vehicle _mapRow(Map<String, dynamic> row, {String mitraName = '', double rating = 0}) {
    final statusRaw = (row['status'] as String?) ?? 'tersedia';
    final mappedStatus = switch (statusRaw) {
      'disewa' => VehicleStatus.disewa,
      'maintenance' => VehicleStatus.maintenance,
      _ => VehicleStatus.tersedia,
    };

    return Vehicle(
      id: row['id'] as String,
      name: (row['name'] as String?) ?? '',
      brand: (row['brand'] as String?) ?? 'Umum',
      year: (row['year'] as num?)?.toInt() ?? 2023,
      plate: (row['plate'] as String?) ?? '',
      pricePerDay: (row['price_per_day'] as num?) ?? 0,
      status: mappedStatus,
      transmission: TransmissionType.fromLabel(row['transmission'] as String?),
      seats: (row['seats'] as num?)?.toInt() ?? 5,
      rating: rating,
      mitra: mitraName,
      location: (row['location'] as String?) ?? '',
      tint: '#DFE7F5',
      mitraId: row['mitra_id'] as String?,
    );
  }

  Future<List<Vehicle>> fetchVehicles({String? mitraId}) async {
    var query = _client.from('vehicles').select('*');
    if (mitraId != null) {
      query = query.eq('mitra_id', mitraId);
    } else {
      query = query.eq('status', 'tersedia');
    }

    final rows = List<Map<String, dynamic>>.from(
      await query.order('created_at', ascending: false),
    );
    if (rows.isEmpty) return const [];

    final mitraIds = rows
        .map((r) => r['mitra_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();
    final vehicleIds = rows.map((r) => r['id'] as String).toList();

    final mitraRows = mitraIds.isEmpty
        ? <Map<String, dynamic>>[]
        : List<Map<String, dynamic>>.from(
            await _client
                .from('mitra_profiles')
                .select('user_id, business_name')
                .inFilter('user_id', mitraIds),
          );
    final mitraNames = {
      for (final m in mitraRows)
        m['user_id'] as String: (m['business_name'] as String?) ?? '',
    };

    final reviewRows = List<Map<String, dynamic>>.from(
      await _client
          .from('reviews')
          .select('target_id, rating')
          .eq('target_type', 'vehicle')
          .inFilter('target_id', vehicleIds),
    );

    final ratingTotals = <String, ({int sum, int count})>{};
    for (final r in reviewRows) {
      final targetId = r['target_id'] as String;
      final score = (r['rating'] as num?)?.toInt() ?? 0;
      final prev = ratingTotals[targetId] ?? (sum: 0, count: 0);
      ratingTotals[targetId] = (sum: prev.sum + score, count: prev.count + 1);
    }

    return rows.map((row) {
      final id = row['id'] as String;
      final agg = ratingTotals[id];
      final avg = agg != null && agg.count > 0 ? agg.sum / agg.count : 0.0;
      return _mapRow(
        row,
        mitraName: mitraNames[row['mitra_id']] ?? '',
        rating: avg,
      );
    }).toList();
  }

  Future<Vehicle?> fetchVehicleById(String id) async {
    final row = await _client
        .from('vehicles')
        .select('*')
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;

    final mitraRow = await _client
        .from('mitra_profiles')
        .select('business_name')
        .eq('user_id', row['mitra_id'] as String)
        .maybeSingle();

    final reviewRows = List<Map<String, dynamic>>.from(
      await _client
          .from('reviews')
          .select('rating')
          .eq('target_type', 'vehicle')
          .eq('target_id', id),
    );
    final avg = reviewRows.isEmpty
        ? 0.0
        : reviewRows
                .map((r) => (r['rating'] as num?)?.toDouble() ?? 0.0)
                .reduce((a, b) => a + b) /
            reviewRows.length;

    return _mapRow(
      row,
      mitraName: (mitraRow?['business_name'] as String?) ?? '',
      rating: avg,
    );
  }

  Future<void> updateVehicleStatus(String id, String status) async {
    await _client.from('vehicles').update({'status': status}).eq('id', id);
  }

  Future<List<({String id, String angle, String? url})>> fetchVehiclePhotos(
    String vehicleId,
  ) async {
    final rows = List<Map<String, dynamic>>.from(
      await _client
          .from('vehicle_photos')
          .select('id, angle, storage_path')
          .eq('vehicle_id', vehicleId)
          .order('created_at', ascending: true),
    );
    return Future.wait(rows.map((row) async {
      final path = row['storage_path'] as String?;
      String? signedUrl;
      if (path != null && path.isNotEmpty) {
        signedUrl = await _client.storage
            .from('vehicle-photos')
            .createSignedUrl(path, 3600);
      }
      return (
        id: row['id'] as String,
        angle: (row['angle'] as String?) ?? '',
        url: signedUrl,
      );
    }));
  }
}
