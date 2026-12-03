import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/order.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_badge.dart';
import 'owner_dashboard_screen.dart';

class OwnerOrdersScreen extends ConsumerWidget {
  const OwnerOrdersScreen({super.key});

  StatusBadgeTone _toneFor(OrderStatus status) {
    return switch (status) {
      OrderStatus.selesai || OrderStatus.berlangsung => StatusBadgeTone.success,
      OrderStatus.denda || OrderStatus.dibatalkan => StatusBadgeTone.danger,
      OrderStatus.menungguKonfirmasi ||
      OrderStatus.belumBayar =>
        StatusBadgeTone.warning,
      OrderStatus.draftWhatsApp => StatusBadgeTone.neutral,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ownerOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pesanan Masuk')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(ownerOrdersProvider.future),
        child: ordersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => EmptyState(
            title: 'Gagal memuat pesanan',
            subtitle: err.toString(),
          ),
          data: (orders) {
            if (orders.isEmpty) {
              return const EmptyState(
                title: 'Belum ada pesanan',
                subtitle: 'Pesanan dari penyewa akan muncul di sini.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.base),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final o = orders[index];
                return AppCard(
                  onTap: () => context.push('/owner/order/${o.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(o.code, style: AppTypography.label),
                          StatusBadge(
                            label: o.status.label,
                            tone: _toneFor(o.status),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(o.vehicle, style: AppTypography.h3),
                      Text(
                        '${o.renter} • ${o.start} - ${o.end}',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
