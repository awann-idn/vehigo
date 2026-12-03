import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/vehicle.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/empty_state.dart';
import 'owner_dashboard_screen.dart';

class OwnerFleetScreen extends ConsumerStatefulWidget {
  const OwnerFleetScreen({super.key});

  @override
  ConsumerState<OwnerFleetScreen> createState() => _OwnerFleetScreenState();
}

class _OwnerFleetScreenState extends ConsumerState<OwnerFleetScreen> {
  String _query = '';
  int _tab = 0;
  static const _tabs = ['Semua', 'Tersedia', 'Disewa', 'Maintenance'];

  bool _matchesTab(Vehicle v) {
    return switch (_tab) {
      1 => v.status == VehicleStatus.tersedia,
      2 => v.status == VehicleStatus.disewa,
      3 => v.status == VehicleStatus.maintenance,
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(ownerVehiclesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  const Icon(Icons.location_on_outlined, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Palembang',
                      style: AppTypography.h3.copyWith(fontSize: 18),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.ownerAddVehicle),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '+ Tambah Kendaraan',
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Armada Saya', style: AppTypography.h1),
                  Text(
                    'Kelola kendaraan rental Anda dengan mudah',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    onChanged: (v) =>
                        setState(() => _query = v.trim().toLowerCase()),
                    decoration: const InputDecoration(
                      hintText: 'Cari kendaraan...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'STATUS KETERSEDIAAN',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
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
                onRefresh: () => ref.refresh(ownerVehiclesProvider.future),
                child: vehiclesAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => EmptyState(
                    title: 'Gagal memuat armada',
                    subtitle: err.toString(),
                  ),
                  data: (vehicles) {
                    final filtered = vehicles.where((v) {
                      if (!_matchesTab(v)) return false;
                      if (_query.isNotEmpty &&
                          !v.name.toLowerCase().contains(_query) &&
                          !v.plate.toLowerCase().contains(_query)) {
                        return false;
                      }
                      return true;
                    }).toList();

                    if (filtered.isEmpty) {
                      return EmptyState(
                        title: 'Belum ada kendaraan',
                        subtitle: 'Tambahkan kendaraan untuk mulai disewakan.',
                        actionLabel: 'Tambah Kendaraan',
                        onAction: () => context.push(AppRoutes.ownerAddVehicle),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.base),
                      itemBuilder: (context, i) {
                        final v = filtered[i];
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              Container(
                                height: 170,
                                color: AppColors.primary,
                                child: Stack(
                                  children: [
                                    const Center(
                                      child: Icon(
                                        Icons.directions_car_filled_rounded,
                                        size: 68,
                                        color: AppColors.textWhite,
                                      ),
                                    ),
                                    Positioned(
                                      top: 12,
                                      left: 12,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE6F4EA),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          v.status.label.toUpperCase(),
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.success,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(AppSpacing.base),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(v.name, style: AppTypography.h3),
                                          Text(
                                            '${v.plate} • Rp ${v.pricePerDay}/hari',
                                            style: AppTypography.bodySm.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {},
                                      icon: const Icon(Icons.edit_outlined),
                                      style: IconButton.styleFrom(
                                        backgroundColor: AppColors.card,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    IconButton(
                                      onPressed: () {},
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: AppColors.danger,
                                      ),
                                      style: IconButton.styleFrom(
                                        backgroundColor:
                                            AppColors.danger.withValues(alpha: 0.1),
                                      ),
                                    ),
                                  ],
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
            ),
          ],
        ),
      ),
    );
  }
}
