import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/vehicle.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/empty_state.dart';
import 'renter_home_screen.dart';

class SearchResultsScreen extends ConsumerStatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  ConsumerState<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  String _query = '';
  int _tab = 1; // 0: Semua, 1: Kendaraan, 2: Mitra
  String? _transmissionFilter;
  String _depositFilter = 'Tanpa Deposit';
  String _methodFilter = 'Lepas Kunci';
  int _minSeats = 1;
  RangeValues _priceRange = const RangeValues(100000, 5000000);
  String _ratingFilter = 'Semua';

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          Widget toggle(
            String left,
            String right,
            String selected,
            ValueChanged<String> onPick,
          ) {
            return Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [left, right].map((opt) {
                  final active = selected == opt;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() => onPick(opt)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          opt,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm.copyWith(
                            color: active
                                ? AppColors.textWhite
                                : AppColors.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Search Filter', style: AppTypography.h2),
                          Text(
                            'Temukan kendaraan impian Anda',
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.card,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('TRANSMISI', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  toggle(
                    'Automatic',
                    'Manual',
                    _transmissionFilter ?? 'Automatic',
                    (v) => _transmissionFilter = v,
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Text('KEBIJAKAN DEPOSIT', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  toggle(
                    'Deposit',
                    'Tanpa Deposit',
                    _depositFilter,
                    (v) => _depositFilter = v,
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Text('METODE SEWA', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  toggle(
                    'Lepas Kunci',
                    'Dengan Sopir',
                    _methodFilter,
                    (v) => _methodFilter = v,
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('KAPASITAS PENUMPANG', style: AppTypography.label),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => setModalState(() {
                              if (_minSeats > 1) _minSeats--;
                            }),
                            icon: const Icon(Icons.remove),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.surface,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text('$_minSeats', style: AppTypography.h3),
                          ),
                          IconButton(
                            onPressed: () => setModalState(() => _minSeats++),
                            icon: const Icon(Icons.add, color: AppColors.textWhite),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('RENTANG HARGA', style: AppTypography.label),
                      Text(
                        'Rp ${_priceRange.start ~/ 1000}k — Rp ${_priceRange.end ~/ 1000}k',
                        style: AppTypography.label.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  RangeSlider(
                    values: _priceRange,
                    min: 100000,
                    max: 5000000,
                    divisions: 49,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setModalState(() => _priceRange = v),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('RATING', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: ['Semua', '4.5+', '4.0+'].map((r) {
                      final active = _ratingFilter == r;
                      return ChoiceChip(
                        label: Text('★ $r'),
                        selected: active,
                        selectedColor: AppColors.primary,
                        labelStyle: AppTypography.caption.copyWith(
                          color: active
                              ? AppColors.textWhite
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => setModalState(() => _ratingFilter = r),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            _transmissionFilter = null;
                            _minSeats = 1;
                            _priceRange = const RangeValues(100000, 5000000);
                            _ratingFilter = 'Semua';
                          });
                          setState(() {});
                        },
                        child: Text('RESET', style: AppTypography.label),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppPrimaryButton(
                          label: 'TERAPKAN FILTER',
                          onPressed: () {
                            setState(() {});
                            Navigator.of(ctx).pop();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondaryButton,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: AppTypography.caption.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _vehicleCard(Vehicle v) {
    final available = v.status == VehicleStatus.tersedia;
    return Container(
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
            height: 165,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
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
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: available ? AppColors.success : AppColors.danger,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          available ? 'Available' : 'Not Available',
                          style: AppTypography.caption.copyWith(
                            color: available ? AppColors.textPrimary : AppColors.danger,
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
              Expanded(child: Text(v.name, style: AppTypography.h3)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondaryButton,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '★ ${v.rating > 0 ? v.rating.toStringAsFixed(1) : '-'}',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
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
          const SizedBox(height: AppSpacing.sm),
          Row(children: [_tag('LEPAS KUNCI'), _tag('TANPA DEPOSIT')]),
          const Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text.rich(
                TextSpan(
                  text: 'Rp ${v.pricePerDay}',
                  style: AppTypography.h3,
                  children: [
                    TextSpan(
                      text: ' / hari',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: available ? () => context.push('/vehicle/${v.id}') : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: available ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'PESAN',
                    style: AppTypography.label.copyWith(
                      color: available
                          ? AppColors.textWhite
                          : AppColors.textMuted,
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
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(renterVehiclesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Penelusuran'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: TextField(
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Cari kendaraan di Palembang...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    onPressed: _openFilterSheet,
                    icon: const Icon(Icons.tune_rounded, color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  _tag('12 OKT - 15 OKT'),
                  _tag('MOBIL LEPAS KUNCI'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: ['Semua', 'Kendaraan', 'Mitra'].asMap().entries.map((e) {
                final active = _tab == e.key;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = e.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: active ? AppColors.primary : AppColors.border,
                            width: active ? 2 : 1,
                          ),
                        ),
                      ),
                      child: Text(
                        e.value,
                        textAlign: TextAlign.center,
                        style: AppTypography.label.copyWith(
                          color: active
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            Expanded(
              child: vehiclesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => EmptyState(
                  title: 'Gagal memuat pencarian',
                  subtitle: err.toString(),
                ),
                data: (vehicles) {
                  final results = vehicles.where((v) {
                    if (_query.isNotEmpty &&
                        !v.name.toLowerCase().contains(_query) &&
                        !v.brand.toLowerCase().contains(_query) &&
                        !v.location.toLowerCase().contains(_query)) {
                      return false;
                    }
                    if (_transmissionFilter != null) {
                      final wantMatic = _transmissionFilter == 'Automatic';
                      if (wantMatic != (v.transmission == TransmissionType.matic)) {
                        return false;
                      }
                    }
                    if (v.seats < _minSeats) return false;
                    if (v.pricePerDay < _priceRange.start ||
                        v.pricePerDay > _priceRange.end) {
                      return false;
                    }
                    return true;
                  }).toList();

                  if (results.isEmpty) {
                    return const EmptyState(
                      title: 'Tidak ditemukan',
                      subtitle: 'Coba ubah kata kunci atau filter.',
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: results.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.base),
                    itemBuilder: (context, index) => _vehicleCard(results[index]),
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
