import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../orders/data/orders_repository.dart';
import 'renter_orders_screen.dart';
import 'vehicle_detail_screen.dart';

class BookingCheckoutScreen extends ConsumerStatefulWidget {
  const BookingCheckoutScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  ConsumerState<BookingCheckoutScreen> createState() =>
      _BookingCheckoutScreenState();
}

class _BookingCheckoutScreenState extends ConsumerState<BookingCheckoutScreen> {
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 2));
  String _paymentMethod = 'QRIS';
  final _notesController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  int get _days {
    final diff = _endDate.difference(_startDate).inDays;
    return diff < 1 ? 1 : diff;
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  Future<void> _submitBooking() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final order = await ref.read(ordersRepositoryProvider).createOrderAtomic(
            vehicleId: widget.vehicleId,
            startDate: _fmtDate(_startDate),
            endDate: _fmtDate(_endDate),
            paymentMethod: _paymentMethod,
            notes: _notesController.text.trim().isEmpty
                ? null
                : _notesController.text.trim(),
          );
      ref.invalidate(renterOrdersProvider);
      if (!mounted) return;
      context.go('/renter/order/${order.id}');
    } catch (err) {
      if (mounted) {
        setState(() => _error = err.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicleAsync = ref.watch(vehicleDetailProvider(widget.vehicleId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Checkout Pesanan'),
            Expanded(
              child: vehicleAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text(err.toString())),
                data: (v) {
                  if (v == null) {
                    return const Center(child: Text('Kendaraan tidak ditemukan'));
                  }
                  final total = v.pricePerDay * _days;
                  return ListView(
                    padding: const EdgeInsets.all(AppSpacing.base),
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(v.name, style: AppTypography.h3),
                            Text(
                              'Rp ${v.pricePerDay}/hari • ${v.mitra}',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      AppCard(
                        onTap: _pickRange,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Tanggal Sewa', style: AppTypography.label),
                                const SizedBox(height: 4),
                                Text(
                                  '${_fmtDate(_startDate)} → ${_fmtDate(_endDate)} ($_days hari)',
                                  style: AppTypography.body,
                                ),
                              ],
                            ),
                            const Icon(Icons.calendar_today_outlined),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      Text('Metode Pembayaran', style: AppTypography.label),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: ['QRIS', 'Transfer Bank', 'Cash'].map((m) {
                          return ChoiceChip(
                            label: Text(m),
                            selected: _paymentMethod == m,
                            onSelected: (_) =>
                                setState(() => _paymentMethod = m),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      AppTextField(
                        controller: _notesController,
                        label: 'Catatan (Opsional)',
                        hintText: 'Contoh: ambil jam 9 pagi',
                        maxLines: 2,
                      ),
                      const SizedBox(height: AppSpacing.base),
                      AppCard(
                        color: AppColors.card,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Estimasi', style: AppTypography.h3),
                            Text(
                              'Rp $total',
                              style: AppTypography.h2.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _error!,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      AppPrimaryButton(
                        label: 'BUAT PESANAN',
                        loading: _submitting,
                        onPressed: _submitBooking,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.terms),
                        child: const Text('Lihat Syarat & Ketentuan'),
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
