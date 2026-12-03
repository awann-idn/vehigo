import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/supabase/supabase_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/media_picker_service.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../auth/auth_provider.dart';
import 'owner_dashboard_screen.dart';

class OwnerAddVehicleScreen extends ConsumerStatefulWidget {
  const OwnerAddVehicleScreen({super.key});

  @override
  ConsumerState<OwnerAddVehicleScreen> createState() =>
      _OwnerAddVehicleScreenState();
}

class _OwnerAddVehicleScreenState extends ConsumerState<OwnerAddVehicleScreen> {
  final _media = MediaPickerService();
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _yearCtrl = TextEditingController(text: '2024');
  final _plateCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  static const _angles = [
    'SISI DEPAN',
    'SISI BELAKANG',
    'INTERIOR',
    'SISI KANAN',
    'SISI KIRI',
  ];
  final Map<String, Uint8List> _photos = {};

  int _seats = 5;
  String _transmission = 'Matic';
  bool _available = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _yearCtrl.dispose();
    _plateCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto(String angle) async {
    final file = await _media.pickInspectionPhoto();
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _photos[angle] = bytes);
  }

  Future<void> _save() async {
    final userId = ref.read(authProvider).user?.id;
    final price = num.tryParse(_priceCtrl.text.trim());
    if (userId == null ||
        _nameCtrl.text.trim().isEmpty ||
        _plateCtrl.text.trim().isEmpty ||
        price == null) {
      setState(() => _error = 'Nama, plat nomor, dan harga wajib diisi.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await supabase.from('vehicles').insert({
        'mitra_id': userId,
        'name': _nameCtrl.text.trim(),
        'brand': _brandCtrl.text.trim(),
        'year': int.tryParse(_yearCtrl.text.trim()) ?? 2024,
        'plate': _plateCtrl.text.trim(),
        'transmission': _transmission,
        'seats': _seats,
        'price_per_day': price,
        'description': _descCtrl.text.trim(),
        'status': _available ? 'tersedia' : 'maintenance',
      });
      ref.invalidate(ownerVehiclesProvider);
      if (mounted) context.pop();
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Tambah Kendaraan'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('FOTO KENDARAAN', style: AppTypography.label),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryButton,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${_photos.length}/5 foto terisi',
                          style: AppTypography.caption.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    height: 170,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _angles.map((angle) {
                        final bytes = _photos[angle];
                        return GestureDetector(
                          onTap: () => _capturePhoto(angle),
                          child: Container(
                            width: 140,
                            margin: const EdgeInsets.only(right: AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: bytes != null
                                ? Image.memory(bytes, fit: BoxFit.cover)
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.directions_car_outlined,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        angle,
                                        style: AppTypography.caption.copyWith(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 10,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      const CircleAvatar(
                                        radius: 14,
                                        backgroundColor: AppColors.primary,
                                        child: Icon(
                                          Icons.add,
                                          size: 16,
                                          color: AppColors.textWhite,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('INFORMASI UTAMA', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _nameCtrl,
                    label: 'Nama Kendaraan',
                    hintText: 'Contoh: Toyota Avanza 2023',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _brandCtrl,
                          label: 'Merek',
                          hintText: 'Toyota',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppTextField(
                          controller: _yearCtrl,
                          label: 'Tahun',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _plateCtrl,
                    label: 'Plat Nomor',
                    hintText: 'B 1234 ABC',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('SPESIFIKASI', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('KURSI', style: AppTypography.caption),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      if (_seats > 1) setState(() => _seats--);
                                    },
                                    icon: const Icon(Icons.remove, size: 16),
                                  ),
                                  Text('$_seats', style: AppTypography.h3),
                                  IconButton(
                                    onPressed: () => setState(() => _seats++),
                                    icon: const Icon(Icons.add, size: 16),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('TRANSMISI', style: AppTypography.caption),
                              const SizedBox(height: 8),
                              DropdownButton<String>(
                                value: _transmission,
                                isExpanded: true,
                                underline: const SizedBox.shrink(),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Matic',
                                    child: Text('Matic'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Manual',
                                    child: Text('Manual'),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _transmission = v);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HARGA & KETERSEDIAAN',
                          style: AppTypography.label.copyWith(
                            color: AppColors.textWhite,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _priceCtrl,
                          keyboardType: TextInputType.number,
                          style: AppTypography.h3.copyWith(
                            color: AppColors.textWhite,
                          ),
                          decoration: InputDecoration(
                            prefixText: 'Rp ',
                            prefixStyle: AppTypography.h3.copyWith(
                              color: AppColors.textMuted,
                            ),
                            hintText: '350000',
                            hintStyle: AppTypography.body.copyWith(
                              color: AppColors.textMuted,
                            ),
                            fillColor: Colors.white.withValues(alpha: 0.12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Status Tersedia',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textWhite,
                              ),
                            ),
                            Switch(
                              value: _available,
                              onChanged: (v) => setState(() => _available = v),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _descCtrl,
                    label: 'Deskripsi',
                    hintText: 'Tuliskan keunggulan kendaraan Anda...',
                    maxLines: 3,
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
                    label: 'SIMPAN KENDARAAN',
                    loading: _saving,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
