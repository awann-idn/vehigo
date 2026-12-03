import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/media_picker_service.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/app_text_field.dart';

class RenterVerificationScreen extends StatefulWidget {
  const RenterVerificationScreen({super.key});

  @override
  State<RenterVerificationScreen> createState() =>
      _RenterVerificationScreenState();
}

class _RenterVerificationScreenState extends State<RenterVerificationScreen> {
  final _media = MediaPickerService();
  final _phoneController = TextEditingController();
  XFile? _selfie;
  XFile? _sim;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _takeSelfie() async {
    final file = await _media.pickInspectionPhoto();
    if (file != null) setState(() => _selfie = file);
  }

  Future<void> _pickSim() async {
    final file = await _media.pickProfileDocument();
    if (file != null) setState(() => _sim = file);
  }

  Widget _progress() {
    return Row(
      children: List.generate(3, (i) {
        final active = i < 2;
        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Lengkapi Profil'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('KEAMANAN AKUN', style: AppTypography.label),
                      Text(
                        'LANGKAH 2 DARI 3',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _progress(),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Keamanan Akun', style: AppTypography.h1),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Bantu kami memastikan identitas Anda aman dan terpercaya di platform Vehigo.',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('1. Verifikasi Wajah', style: AppTypography.h3),
                  const SizedBox(height: 4),
                  Text(
                    'Ambil foto selfie untuk mencocokkan dengan KTP Anda',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  GestureDetector(
                    onTap: _takeSelfie,
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border, width: 1.5),
                      ),
                      child: _selfie == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.face_retouching_natural,
                                  size: 40,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'SELFIE DENGAN KTP',
                                  style: AppTypography.caption.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  size: 40,
                                  color: AppColors.success,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Selfie terlampir (ketuk untuk ulang)',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('2. Dokumentasi Mengemudi', style: AppTypography.h3),
                  const SizedBox(height: AppSpacing.md),
                  GestureDetector(
                    onTap: _pickSim,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.base),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryButton.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _sim == null ? 'Foto SIM A/C' : 'SIM terlampir',
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.secondary,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  'Unggah foto asli yang masih berlaku',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: AppColors.secondary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.upload_rounded,
                              color: AppColors.textWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('3. Verifikasi Nomor', style: AppTypography.h3),
                  const SizedBox(height: 4),
                  Text(
                    '*Kode verifikasi akan dikirimkan melalui pesan WhatsApp ke nomor yang terdaftar.',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _phoneController,
                    hintText: '812 3456 7890',
                    prefixIcon: Icons.phone_android_rounded,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppPrimaryButton(
                    label: 'KIRIM VERIFIKASI',
                    variant: AppButtonVariant.secondary,
                    onPressed: () {},
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info, color: Color(0xFF3B82F6)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Data Anda dienkripsi dan hanya digunakan untuk keperluan verifikasi identitas sesuai standar keamanan perbankan.',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppPrimaryButton(
                    label: 'SIMPAN & LANJUTKAN  →',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Center(
                    child: Text.rich(
                      TextSpan(
                        text: 'Mengalami kesulitan? ',
                        style: AppTypography.caption,
                        children: [
                          TextSpan(
                            text: 'Hubungi Kami',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.secondary,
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
          ],
        ),
      ),
    );
  }
}
