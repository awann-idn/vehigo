import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  return ReviewsRepository(supabase);
});

class ReviewItem {
  const ReviewItem({
    required this.id,
    required this.rating,
    required this.comment,
    required this.authorName,
    this.createdAt,
  });

  final String id;
  final int rating;
  final String comment;
  final String authorName;
  final String? createdAt;
}

class ReviewsRepository {
  ReviewsRepository(this._client);

  final SupabaseClient _client;

  Future<List<ReviewItem>> fetchReviews({
    String? targetType,
    String? targetId,
  }) async {
    var query = _client.from('reviews').select('*');
    if (targetType != null) query = query.eq('target_type', targetType);
    if (targetId != null) query = query.eq('target_id', targetId);

    final rows = List<Map<String, dynamic>>.from(
      await query.order('created_at', ascending: false),
    );

    return rows
        .map(
          (r) => ReviewItem(
            id: r['id'] as String,
            rating: (r['rating'] as num?)?.toInt() ?? 5,
            comment: (r['comment'] as String?) ?? '',
            authorName: (r['author_name'] as String?) ?? 'Penyewa',
            createdAt: r['created_at'] as String?,
          ),
        )
        .toList();
  }

  Future<void> createReview({
    required String orderId,
    required String targetType,
    required String targetId,
    required int rating,
    required String comment,
  }) async {
    await _client.from('reviews').upsert({
      'order_id': orderId,
      'target_type': targetType,
      'target_id': targetId,
      'rating': rating,
      'comment': comment,
    });
  }
}
