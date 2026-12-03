import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/order.dart';
import '../../../core/supabase/supabase_client.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepository(supabase);
});

class OrdersRepository {
  OrdersRepository(this._client);

  final SupabaseClient _client;

  static OrderStatus _mapStatus(String? raw) {
    return switch (raw) {
      'menunggu_konfirmasi' => OrderStatus.menungguKonfirmasi,
      'berlangsung' => OrderStatus.berlangsung,
      'selesai' => OrderStatus.selesai,
      'denda' => OrderStatus.denda,
      'dibatalkan' => OrderStatus.dibatalkan,
      'draft_whatsapp' => OrderStatus.draftWhatsApp,
      _ => OrderStatus.belumBayar,
    };
  }

  Order _mapRow(
    Map<String, dynamic> row, {
    String renterName = '',
    String vehicleName = '',
    String plate = '',
    String mitraName = '',
  }) {
    return Order(
      id: row['id'] as String,
      code: (row['code'] as String?) ?? '',
      renter: renterName,
      vehicle: vehicleName,
      plate: plate,
      start: (row['start_date'] as String?) ?? '',
      end: (row['end_date'] as String?) ?? '',
      days: (row['days'] as num?)?.toInt() ?? 1,
      total: (row['total'] as num?) ?? 0,
      status: _mapStatus(row['status'] as String?),
      payment: (row['payment_method'] as String?) ?? 'Belum dipilih',
      phone: '',
      renterId: row['renter_id'] as String?,
      vehicleId: row['vehicle_id'] as String?,
      mitraId: row['mitra_id'] as String?,
      mitraName: mitraName,
    );
  }

  Future<List<Order>> fetchOrders({String? role, String? userId}) async {
    var query = _client.from('orders').select('*');
    if (userId != null) {
      if (role == 'renter') {
        query = query.eq('renter_id', userId);
      } else if (role == 'mitra') {
        query = query.eq('mitra_id', userId);
      }
    }
    final rows = List<Map<String, dynamic>>.from(
      await query.order('created_at', ascending: false),
    );
    if (rows.isEmpty) return const [];

    final vehicleIds = rows
        .map((r) => r['vehicle_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();
    final mitraIds = rows
        .map((r) => r['mitra_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();
    final renterIds = rows
        .map((r) => r['renter_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();

    final vehicleRows = vehicleIds.isEmpty
        ? <Map<String, dynamic>>[]
        : List<Map<String, dynamic>>.from(
            await _client
                .from('vehicles')
                .select('id, name, plate')
                .inFilter('id', vehicleIds),
          );
    final mitraRows = mitraIds.isEmpty
        ? <Map<String, dynamic>>[]
        : List<Map<String, dynamic>>.from(
            await _client
                .from('mitra_profiles')
                .select('user_id, business_name')
                .inFilter('user_id', mitraIds),
          );
    final profileRows = renterIds.isEmpty
        ? <Map<String, dynamic>>[]
        : List<Map<String, dynamic>>.from(
            await _client
                .from('profile_directory')
                .select('id, full_name')
                .inFilter('id', renterIds),
          );

    final vehicleMap = {for (final v in vehicleRows) v['id'] as String: v};
    final mitraMap = {
      for (final m in mitraRows)
        m['user_id'] as String: (m['business_name'] as String?) ?? '',
    };
    final renterMap = {
      for (final p in profileRows)
        p['id'] as String: (p['full_name'] as String?) ?? '',
    };

    return rows.map((row) {
      final v = vehicleMap[row['vehicle_id']];
      return _mapRow(
        row,
        renterName: renterMap[row['renter_id']] ?? '',
        vehicleName: (v?['name'] as String?) ?? '',
        plate: (v?['plate'] as String?) ?? '',
        mitraName: mitraMap[row['mitra_id']] ?? '',
      );
    }).toList();
  }

  Future<Order?> fetchOrderById(String id) async {
    final row = await _client
        .from('orders')
        .select('*')
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;

    final vehicleRow = row['vehicle_id'] != null
        ? await _client
            .from('vehicles')
            .select('name, plate')
            .eq('id', row['vehicle_id'] as String)
            .maybeSingle()
        : null;
    final mitraRow = row['mitra_id'] != null
        ? await _client
            .from('mitra_profiles')
            .select('business_name')
            .eq('user_id', row['mitra_id'] as String)
            .maybeSingle()
        : null;
    final renterRow = row['renter_id'] != null
        ? await _client
            .from('profile_directory')
            .select('full_name')
            .eq('id', row['renter_id'] as String)
            .maybeSingle()
        : null;

    return _mapRow(
      row,
      renterName: (renterRow?['full_name'] as String?) ?? '',
      vehicleName: (vehicleRow?['name'] as String?) ?? '',
      plate: (vehicleRow?['plate'] as String?) ?? '',
      mitraName: (mitraRow?['business_name'] as String?) ?? '',
    );
  }

  Future<Order> createOrderAtomic({
    required String vehicleId,
    required String startDate,
    required String endDate,
    String? paymentMethod,
    String? notes,
    num extraFee = 0,
  }) async {
    final data = await _client.rpc(
      'create_order_atomic',
      params: {
        'p_vehicle_id': vehicleId,
        'p_start_date': startDate,
        'p_end_date': endDate,
        'p_payment_method': paymentMethod,
        'p_notes': notes,
        'p_extra_fee': extraFee,
      },
    );
    return _mapRow(Map<String, dynamic>.from(data as Map));
  }

  Future<void> updateOrderStatus(String id, String status) async {
    try {
      await _client.rpc(
        'transition_order_status',
        params: {'p_order_id': id, 'p_status': status},
      );
    } catch (_) {
      await _client
          .from('orders')
          .update({
            'status': status,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', id);
    }
  }
}
