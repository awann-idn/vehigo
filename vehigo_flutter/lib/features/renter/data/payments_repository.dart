import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';

final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) {
  return PaymentsRepository(supabase);
});

class PaymentsRepository {
  PaymentsRepository(this._client);

  final SupabaseClient _client;

  Future<void> createPendingPayment({
    required String orderId,
    required num amount,
    String method = 'qris',
  }) async {
    await _client.from('payments').insert({
      'order_id': orderId,
      'amount': amount,
      'method': method,
      'status': 'pending',
    });
  }

  Future<void> recordSuccessfulPayment({
    required String orderId,
    required num amount,
    String method = 'qris',
  }) async {
    await _client.rpc(
      'record_successful_payment',
      params: {
        'p_order_id': orderId,
        'p_amount': amount,
        'p_method': method,
      },
    );
  }
}
