import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/auth_provider.dart';
import '../data/admin_repository.dart';

final adminOverviewProvider = FutureProvider<AdminOverview>((ref) async {
  return ref.watch(adminRepositoryProvider).fetchOverview();
});

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(adminOverviewProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(adminOverviewProvider.future),
        child: overviewAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => EmptyState(
            title: 'Gagal memuat data admin',
            subtitle: err.toString(),
          ),
          data: (data) => ListView(
            padding: const EdgeInsets.all(AppSpacing.base),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Pengguna: ${data.totalUsers}',
                        style: AppTypography.h3),
                    const SizedBox(height: 6),
                    Text('Total Kendaraan: ${data.totalVehicles}',
                        style: AppTypography.body),
                    Text('Total Pesanan: ${data.totalOrders}',
                        style: AppTypography.body),
                    Text('Mitra Menunggu Verifikasi: ${data.pendingMitras}',
                        style: AppTypography.body),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'KELUAR',
                variant: AppButtonVariant.secondary,
                onPressed: () async {
                  await ref.read(authProvider.notifier).signOut();
                  if (context.mounted) context.go(AppRoutes.login);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
