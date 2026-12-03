import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/order.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/auth_provider.dart';
import '../../orders/data/orders_repository.dart';

final renterOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final userId = ref.watch(authProvider).user?.id;
  if (userId == null) return const [];
  return ref
      .watch(ordersRepositoryProvider)
      .fetchOrders(role: 'renter', userId: userId);
});

class RenterOrdersScreen extends ConsumerStatefulWidget {
  const RenterOrdersScreen({super.key});

  @override
  ConsumerState<RenterOrdersScreen> createState() => _RenterOrdersScreenState();
}

class _RenterOrdersScreenState extends ConsumerState<RenterOrdersScreen> {
  int _tab = 0;
  static const _tabs = [
    'Semua',
    'Belum Bayar',
    'Berlangsung',
    'Denda',
    'Selesai',
  ];

  bool _matchesTab(Order o) {
    return switch (_tab) {
      1 => o.status == OrderStatus.belumBayar ||
          o.status == OrderStatus.menungguKonfirmasi,
      2 => o.status == OrderStatus.berlangsung,
      3 => o.status == OrderStatus.denda,
      4 => o.status == OrderStatus.selesai,
      _ => true,
    };
  }

  Widget _orderCard(Order o) {
    return GestureDetector(
      onTap: () => context.push('/renter/order/${o.id}'),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BOOKING ID',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                    Text(o.code, style: AppTypography.label.copyWith(fontSize: 14)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryButton,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    o.status.label,
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Container(
                  width: 96,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.directions_car_filled_rounded,
                    color: AppColors.textWhite,
                    size: 32,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.mitraName?.isNotEmpty == true
                            ? o.mitraName!
                            : 'Mitra Vehigo',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        o.vehicle.isNotEmpty ? o.vehicle : 'Kendaraan',
                        style: AppTypography.h3.copyWith(fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Total: Rp ${o.total}',
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (o.status == OrderStatus.belumBayar) ...[
              Row(
                children: [
                  Text(
                    'BAYAR DALAM  ',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    '11:59:59',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                label: 'BAYAR SEKARANG  →',
                onPressed: () => context.push(
                  '${AppRoutes.bookingPayment}?orderId=${o.id}&total=${o.total}&code=${Uri.encodeComponent(o.code)}',
                ),
              ),
            ] else if (o.status == OrderStatus.berlangsung) ...[
              Row(
                children: [
                  Text(
                    'SISA WAKTU PEMAKAIAN  ',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    '${o.days * 24}:00:00',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                label: 'AKHIRI PEMAKAIAN  →',
                onPressed: () => context.push('/inspection/${o.id}'),
              ),
            ] else if (o.status == OrderStatus.denda) ...[
              Row(
                children: [
                  Expanded(
                    child: AppPrimaryButton(
                      label: 'BAYAR  →',
                      onPressed: () => context.push(
                        '${AppRoutes.bookingPayment}?orderId=${o.id}&total=${o.total}&code=${Uri.encodeComponent(o.code)}',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    onPressed: () => context.go(AppRoutes.renterChat),
                    icon: const Icon(Icons.chat_bubble_outline),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.background,
                      padding: const EdgeInsets.all(14),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: List.generate(
                  5,
                  (_) => const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: Icon(
                      Icons.star_border_rounded,
                      size: 22,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                label: 'BERI RATING  →',
                onPressed: () => context.push('/renter/order/${o.id}'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(renterOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Image.asset('assets/images/vehigo_mark.png', height: 24),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Palembang, ID',
                      style: AppTypography.h3.copyWith(fontSize: 18),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.renterProfile),
                    child: const CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.person, color: AppColors.textWhite),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
                itemCount: _tabs.length,
                itemBuilder: (context, i) {
                  final active = _tab == i;
                  return GestureDetector(
                    onTap: () => setState(() => _tab = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: active ? AppColors.primary : AppColors.border,
                            width: active ? 2 : 1,
                          ),
                        ),
                      ),
                      child: Text(
                        _tabs[i],
                        style: AppTypography.label.copyWith(
                          color: active
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(renterOrdersProvider.future),
                child: ordersAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => EmptyState(
                    title: 'Gagal memuat pesanan',
                    subtitle: err.toString(),
                    icon: Icons.error_outline,
                    actionLabel: 'Coba Lagi',
                    onAction: () => ref.invalidate(renterOrdersProvider),
                  ),
                  data: (orders) {
                    final filtered = orders.where(_matchesTab).toList();
                    if (filtered.isEmpty) {
                      return const EmptyState(
                        title: 'Belum ada pesanan',
                        subtitle:
                            'Pesanan kendaraan yang kamu buat akan muncul di sini.',
                        icon: Icons.receipt_long_outlined,
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.base),
                      itemBuilder: (context, i) => _orderCard(filtered[i]),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
