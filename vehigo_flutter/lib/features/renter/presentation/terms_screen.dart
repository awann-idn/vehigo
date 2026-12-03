import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_primary_button.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static const _sections = [
    ('1. KETENTUAN PENYEWA:', '(Jelaskan usia minimal, SIM, dan identitas yang diperlukan)'),
    ('2. DURASI & KETERLAMBATAN:', '(Jelaskan sistem durasi sewa dan denda keterlambatan)'),
    ('3. PENGGUNAAN KENDARAAN', '(Jelaskan aturan penggunaan kendaraan)'),
    ('4. BAHAN BAKAR & KEBERSIHAN', '(Jelaskan ketentuan bahan bakar dan kebersihan)'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Syarat & Ketentuan', style: AppTypography.h2),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Lengkapi syarat dan ketentuan rental Anda agar penyewa memahami aturan sebelum melakukan pemesanan.',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.close_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.card,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final (label, hint) in _sections) ...[
                    Text(label, style: AppTypography.label),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      maxLines: 3,
                      decoration: InputDecoration(hintText: hint),
                    ),
                    const SizedBox(height: AppSpacing.base),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppPrimaryButton(
                label: 'SIMPAN',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
