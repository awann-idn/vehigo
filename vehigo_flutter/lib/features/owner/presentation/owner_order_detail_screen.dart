import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../../renter/presentation/renter_order_detail_screen.dart';
import 'owner_dashboard_screen.dart';

class OwnerOrderDetailScreen extends ConsumerWidget {
  const OwnerOrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(renterOrderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Detail Pesanan Mitra'),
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
                              'Penyewa: ${o.renter}',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Divider(height: 24),
                            Text(
                              'Periode: ${o.start} - ${o.end} (${o.days} hari)',
                              style: AppTypography.body,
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
                      if (o.status == OrderStatus.menungguKonfirmasi)
                        AppPrimaryButton(
                          label: 'KONFIRMASI & MULAI SEWA',
                          onPressed: () async {
                            await ref
                                .read(ordersRepositoryProvider)
                                .updateOrderStatus(o.id, 'berlangsung');
                            ref.invalidate(renterOrderDetailProvider(o.id));
                            ref.invalidate(ownerOrdersProvider);
                          },
                        ),
                      if (o.status == OrderStatus.berlangsung)
                        AppPrimaryButton(
                          label: 'SELESAIKAN PESANAN',
                          onPressed: () async {
                            await ref
                                .read(ordersRepositoryProvider)
                                .updateOrderStatus(o.id, 'selesai');
                            ref.invalidate(renterOrderDetailProvider(o.id));
                            ref.invalidate(ownerOrdersProvider);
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
