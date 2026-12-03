import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/vehicle.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../vehicles/data/vehicles_repository.dart';

final vehicleDetailProvider =
    FutureProvider.family<Vehicle?, String>((ref, id) async {
  return ref.watch(vehiclesRepositoryProvider).fetchVehicleById(id);
});

class VehicleDetailScreen extends ConsumerStatefulWidget {
  const VehicleDetailScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  ConsumerState<VehicleDetailScreen> createState() =>
      _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends ConsumerState<VehicleDetailScreen> {
  int _infoTab = 0; // 0: DESKRIPSI, 1: S&K
  int _reviewTab = 0; // 0: REVIEW PRODUK, 1: REVIEW MITRA
  bool _favorite = false;

  Widget _specTile(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textMuted,
                fontSize: 10,
              ),
            ),
            Text(value, style: AppTypography.label.copyWith(fontSize: 13)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicleAsync = ref.watch(vehicleDetailProvider(widget.vehicleId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: vehicleAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => EmptyState(
            title: 'Gagal memuat detail kendaraan',
            subtitle: err.toString(),
          ),
          data: (v) {
            if (v == null) {
              return const EmptyState(title: 'Kendaraan tidak ditemukan');
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.base,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.card,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.share_outlined),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.card,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () =>
                                setState(() => _favorite = !_favorite),
                            icon: Icon(
                              _favorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: _favorite
                                  ? AppColors.danger
                                  : AppColors.primary,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.card,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    children: [
                      Container(
                        height: 210,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Stack(
                          children: [
                            const Center(
                              child: Icon(
                                Icons.directions_car_filled_rounded,
                                size: 80,
                                color: AppColors.textWhite,
                              ),
                            ),
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: AppColors.success,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Available',
                                      style: AppTypography.caption.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '360° VIEW',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textWhite,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: List.generate(
                          5,
                          (i) => Expanded(
                            child: Container(
                              height: 54,
                              margin: EdgeInsets.only(right: i < 4 ? 8 : 0),
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: i == 0
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: i == 0 ? 1.5 : 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.directions_car_outlined,
                                size: 20,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(v.name, style: AppTypography.h2),
                                Text(
                                  '${v.brand} • ${v.year}',
                                  style: AppTypography.bodySm.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Rp ${v.pricePerDay}',
                                style: AppTypography.h3,
                              ),
                              Text(
                                '/ HARI',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.base),
                      Row(
                        children: [
                          _specTile(Icons.settings, v.transmission.label),
                          const SizedBox(width: 8),
                          _specTile(Icons.people_alt, '${v.seats} Kursi'),
                          const SizedBox(width: 8),
                          _specTile(Icons.vpn_key_outlined, 'Lepas Kunci'),
                          const SizedBox(width: 8),
                          _specTile(Icons.payments_outlined, 'No Deposit'),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.base),
                      Row(
                        children: [
                          _dateBox('MULAI', '12 Okt 2026'),
                          const SizedBox(width: AppSpacing.sm),
                          _dateBox('SELESAI', '15 Okt 2026'),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.base),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.base),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary,
                              child: Icon(
                                Icons.storefront,
                                color: AppColors.textWhite,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.mitra.isNotEmpty
                                        ? v.mitra
                                        : 'Mitra Vehigo',
                                    style: AppTypography.h3.copyWith(fontSize: 15),
                                  ),
                                  Text(
                                    '★ ${v.rating > 0 ? v.rating.toStringAsFixed(1) : 'Baru'}',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chat_bubble_outline,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: ['DESKRIPSI', 'S&K'].asMap().entries.map((e) {
                          final active = _infoTab == e.key;
                          return GestureDetector(
                            onTap: () => setState(() => _infoTab = e.key),
                            child: Container(
                              margin: const EdgeInsets.only(right: 24),
                              padding: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: active
                                        ? AppColors.primary
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: Text(
                                e.value,
                                style: AppTypography.label.copyWith(
                                  color: active
                                      ? AppColors.primary
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        _infoTab == 0
                            ? 'Nikmati kenyamanan berkendara dengan ${v.name}. Kendaraan dalam kondisi prima, servis rutin berkala, dan kebersihan interior yang terjamin.'
                            : 'Penyewa wajib menunjukkan KTP dan SIM A/C asli yang masih berlaku saat pengambilan kendaraan.',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Ulasan & Rating', style: AppTypography.h3),
                          Text('Lihat Semua', style: AppTypography.caption),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: ['REVIEW PRODUK', 'REVIEW MITRA']
                            .asMap()
                            .entries
                            .map((e) {
                          final active = _reviewTab == e.key;
                          return GestureDetector(
                            onTap: () => setState(() => _reviewTab = e.key),
                            child: Container(
                              margin: const EdgeInsets.only(right: 20),
                              padding: const EdgeInsets.only(bottom: 6),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: active
                                        ? AppColors.primary
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: Text(
                                e.value,
                                style: AppTypography.caption.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? AppColors.primary
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.base),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ESTIMASI',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            'Rp ${v.pricePerDay}',
                            style: AppTypography.h3,
                          ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.md),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.chat_bubble_outline),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.card,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppPrimaryButton(
                          label: 'PESAN SEKARANG',
                          onPressed: () => context.push(
                            '${AppRoutes.bookingCheckout}?vehicleId=${v.id}',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
