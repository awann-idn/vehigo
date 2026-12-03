import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/order.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../orders/data/orders_repository.dart';
import 'renter_orders_screen.dart';

final renterOrderDetailProvider =
    FutureProvider.family<Order?, String>((ref, id) async {
  return ref.watch(ordersRepositoryProvider).fetchOrderById(id);
});

class RenterOrderDetailScreen extends ConsumerWidget {
  const RenterOrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(renterOrderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Detail Pesanan'),
            Expanded(
              child: orderAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => EmptyState(
                  title: 'Gagal memuat pesanan',
                  subtitle: err.toString(),
                ),
                data: (o) {
                  if (o == null) {
                    return const EmptyState(title: 'Pesanan tidak ditemukan');
                  }
                  return ListView(
                    padding: const EdgeInsets.all(AppSpacing.base),
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(o.code, style: AppTypography.label),
                                StatusBadge(
                                  label: o.status.label,
                                  tone: StatusBadgeTone.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(o.vehicle, style: AppTypography.h2),
                            Text(
                              'Plat: ${o.plate} • ${o.mitraName ?? ''}',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Divider(height: 24),
                            Text(
                              'Periode: ${o.start} - ${o.end} (${o.days} hari)',
                              style: AppTypography.body,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pembayaran: ${o.payment}',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Total: Rp ${o.total}',
                              style: AppTypography.h3.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (o.status == OrderStatus.belumBayar)
                        AppPrimaryButton(
                          label: 'BATALKAN PESANAN',
                          variant: AppButtonVariant.secondary,
                          onPressed: () async {
                            await ref
                                .read(ordersRepositoryProvider)
                                .updateOrderStatus(o.id, 'dibatalkan');
                            ref.invalidate(renterOrderDetailProvider(o.id));
                            ref.invalidate(renterOrdersProvider);
                            if (context.mounted) context.pop();
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
