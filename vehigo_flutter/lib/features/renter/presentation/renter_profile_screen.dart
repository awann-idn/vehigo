import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../auth/auth_provider.dart';

class RenterProfileScreen extends ConsumerWidget {
  const RenterProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final name = auth.profile?.fullName ?? 'Pengguna Vehigo';
    final email = auth.user?.email ?? 'Mode Tamu';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profil Saya')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.base),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'V',
                    style: AppTypography.h2.copyWith(color: AppColors.textWhite),
                  ),
                ),
                const SizedBox(width: AppSpacing.base),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppTypography.h3),
                      Text(
                        email,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          _ProfileMenuItem(
            icon: Icons.person_outline,
            title: 'Edit Profil',
            onTap: () => context.push(AppRoutes.renterProfileEdit),
          ),
          _ProfileMenuItem(
            icon: Icons.verified_user_outlined,
            title: 'Verifikasi Identitas (KTP / SIM)',
            onTap: () => context.push(AppRoutes.renterVerification),
          ),
          _ProfileMenuItem(
            icon: Icons.settings_outlined,
            title: 'Pengaturan Aplikasi',
            onTap: () => context.push(AppRoutes.appSettings),
          ),
          _ProfileMenuItem(
            icon: Icons.help_outline,
            title: 'Pusat Bantuan',
            onTap: () => context.push(AppRoutes.helpCenter),
          ),
          _ProfileMenuItem(
            icon: Icons.description_outlined,
            title: 'Syarat & Ketentuan',
            onTap: () => context.push(AppRoutes.terms),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (auth.isAuthenticated)
            AppPrimaryButton(
              label: 'KELUAR',
              variant: AppButtonVariant.secondary,
              onPressed: () async {
                await ref.read(authProvider.notifier).signOut();
                if (context.mounted) context.go(AppRoutes.login);
              },
            )
          else
            AppPrimaryButton(
              label: 'MASUK / DAFTAR',
              onPressed: () => context.go(AppRoutes.login),
            ),
        ],
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: AppTypography.body),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
