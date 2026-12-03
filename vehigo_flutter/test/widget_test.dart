import 'package:flutter_test/flutter_test.dart';
import 'package:vehigo/core/models/order.dart';
import 'package:vehigo/core/models/user_profile.dart';
import 'package:vehigo/core/models/vehicle.dart';

void main() {
  group('Domain models serialization', () {
    test('UserProfile parses role correctly', () {
      final profile = UserProfile.fromJson({
        'id': 'u-1',
        'role': 'penyewa',
        'full_name': 'Budi',
      });
      expect(profile.id, 'u-1');
      expect(profile.role, UserRole.penyewa);
      expect(profile.fullName, 'Budi');
    });

    test('Vehicle parses camelCase and snake_case fields', () {
      final vehicle = Vehicle.fromJson({
        'id': 'v-1',
        'name': 'Avanza G',
        'brand': 'Toyota',
        'year': 2023,
        'plate': 'B 1234 CD',
        'price_per_day': 350000,
        'status': 'Tersedia',
        'transmission': 'Matic',
        'seats': 7,
        'rating': 4.8,
        'mitra': 'Mitra Jaya',
        'location': 'Jakarta',
        'tint': '#30364F',
      });
      expect(vehicle.pricePerDay, 350000);
      expect(vehicle.status, VehicleStatus.tersedia);
      expect(vehicle.transmission, TransmissionType.matic);
    });

    test('Order parses OrderStatus label', () {
      final order = Order.fromJson({
        'id': 'o-1',
        'code': 'ORD-001',
        'renter': 'Budi',
        'vehicle': 'Avanza G',
        'plate': 'B 1234 CD',
        'start': '2026-12-01',
        'end': '2026-12-03',
        'days': 2,
        'total': 700000,
        'status': 'Menunggu Konfirmasi',
        'payment': 'QRIS',
        'phone': '08123456789',
      });
      expect(order.status, OrderStatus.menungguKonfirmasi);
      expect(order.days, 2);
      expect(order.total, 700000);
    });
  });
}
