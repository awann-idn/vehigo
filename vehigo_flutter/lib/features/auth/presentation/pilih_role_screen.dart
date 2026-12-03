import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../auth_provider.dart';

class PilihRoleScreen extends ConsumerStatefulWidget {
  const PilihRoleScreen({super.key});

  @override
  ConsumerState<PilihRoleScreen> createState() => _PilihRoleScreenState();
}

class _PilihRoleScreenState extends ConsumerState<PilihRoleScreen> {
  UserRole? _selected;
  bool _loading = false;

  Future<void> _submit() async {
    final role = _selected;
    if (role == null) return;
    setState(() => _loading = true);
    try {
      await ref.read(authProvider.notifier).updateRole(role);
      if (!mounted) return;
      if (role == UserRole.penyewa) {
        context.go(AppRoutes.renterHome);
      } else {
        context.go(AppRoutes.ownerDashboard);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Pilih Peran', showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selamat datang di\nVehigo', style: AppTypography.h1),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Tentukan bagaimana Anda ingin memulai perjalanan bersama kami hari ini.',
                      style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _RoleOptionCard(
                      icon: Icons.directions_car_rounded,
                      title: 'Penyewa',
                      subtitle:
                          'Cari kendaraan terbaik dan pesan dengan proses yang aman dan instan.',
                      selected: _selected == UserRole.penyewa,
                      onTap: () => setState(() => _selected = UserRole.penyewa),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    _RoleOptionCard(
                      icon: Icons.vpn_key_rounded,
                      title: 'Mitra',
                      subtitle:
                          'Daftarkan kendaraan Anda dan mulailah menghasilkan pendapatan pasif.',
                      selected: _selected == UserRole.mitra,
                      onTap: () => setState(() => _selected = UserRole.mitra),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      color: AppColors.success.withValues(alpha: 0.08),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: AppColors.success),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'KEAMANAN TERJAMIN',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Setiap peran memerlukan verifikasi identitas resmi (KTP/SIM) untuk menjaga ekosistem tetap aman.',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppPrimaryButton(
                      label: 'LANJUTKAN  →',
                      loading: _loading,
                      disabled: _selected == null,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Center(
                      child: Text(
                        'Anda dapat mengganti peran nanti melalui pengaturan profil.',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.05) : AppColors.background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 32, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTypography.h3),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
