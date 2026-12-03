import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/vehicle.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../vehicles/data/vehicles_repository.dart';

final renterVehiclesProvider = FutureProvider<List<Vehicle>>((ref) async {
  return ref.watch(vehiclesRepositoryProvider).fetchVehicles();
});

class RenterHomeScreen extends ConsumerWidget {
  const RenterHomeScreen({super.key});

  Widget _datePill(String label, String value) {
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

  Widget _sectionHeader(String title, {String? action}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTypography.h3.copyWith(fontSize: 20)),
          if (action != null)
            Text(action, style: AppTypography.label.copyWith(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _categoryCard(IconData icon, String label) {
    return Expanded(
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: AppColors.primary),
            const SizedBox(height: 14),
            Text(label, style: AppTypography.h3),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondaryButton,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: AppTypography.caption.copyWith(
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _mitraCard(String name, String rating, String distance) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 6,
      ),
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              'assets/images/mitra_showroom.jpg',
              width: 64,
              height: 64,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name, style: AppTypography.label.copyWith(fontSize: 14)),
                    Text(
                      distance,
                      style: AppTypography.caption.copyWith(fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Color(0xFFF5B301)),
                    const SizedBox(width: 4),
                    Text(
                      '$rating / (842 Reviews)',
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(children: [_pill('VERIFIED'), _pill('TRUSTED')]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vehicleCard(BuildContext context, Vehicle v) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/images/car_default_mpv.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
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
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  v.name,
                  style: AppTypography.h3.copyWith(fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '★ ${v.rating > 0 ? v.rating.toStringAsFixed(1) : '-'}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Text(
            'Model ${v.year} • ${v.brand}',
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.settings, size: 16, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                v.transmission.label.toUpperCase(),
                style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: AppSpacing.base),
              const Icon(Icons.people_alt, size: 16, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                '${v.seats} SEATS',
                style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text.rich(
                TextSpan(
                  text: 'Rp${v.pricePerDay}',
                  style: AppTypography.h3.copyWith(fontSize: 17),
                  children: [
                    TextSpan(
                      text: ' /hari',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => context.push('/vehicle/${v.id}'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'PESAN',
                    style: AppTypography.label.copyWith(
                      color: AppColors.textWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(renterVehiclesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(renterVehiclesProvider.future),
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: InkWell(
                  onTap: () => context.push(AppRoutes.searchResults),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.base,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, color: AppColors.textMuted),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'Cari mobil atau motor...',
                            style: AppTypography.body.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        const Icon(Icons.tune_rounded, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  0,
                ),
                child: Row(
                  children: [
                    _datePill('MULAI', '12 Okt 2026'),
                    const SizedBox(width: AppSpacing.sm),
                    _datePill('SELESAI', '15 Okt 2026'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Container(
                  height: 150,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: const DecorationImage(
                      image: AssetImage('assets/images/promo_ampera_banner.jpg'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Jelajahi Ampera\ndengan Gaya Baru',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.textWhite,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Diskon 20% untuk penyewaan akhir pekan',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textWhite.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _sectionHeader('Kategori Kendaraan'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    _categoryCard(Icons.directions_car_rounded, 'Mobil'),
                    const SizedBox(width: AppSpacing.md),
                    _categoryCard(Icons.two_wheeler_rounded, 'Motor'),
                  ],
                ),
              ),
              _sectionHeader('Top Mitra', action: 'Lihat Semua'),
              _mitraCard('Sriwijaya Rent Car', '4.7', '2.4 km'),
              _mitraCard('Musiraya Motors', '4.8', '3.7 km'),
              _sectionHeader('Pilihan Terpopuler', action: 'Lihat Semua'),
              SizedBox(
                height: 360,
                child: vehiclesAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => EmptyState(
                    title: 'Gagal memuat kendaraan',
                    subtitle: err.toString(),
                    icon: Icons.error_outline,
                    actionLabel: 'Coba Lagi',
                    onAction: () => ref.invalidate(renterVehiclesProvider),
                  ),
                  data: (vehicles) {
                    if (vehicles.isEmpty) {
                      return const EmptyState(
                        title: 'Belum ada kendaraan tersedia',
                      );
                    }
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      itemCount: vehicles.length,
                      itemBuilder: (context, i) =>
                          _vehicleCard(context, vehicles[i]),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
