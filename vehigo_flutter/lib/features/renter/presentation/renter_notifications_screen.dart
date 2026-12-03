import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/notification_item.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/auth_provider.dart';
import '../../notifications/data/notifications_repository.dart';

final renterNotificationsProvider =
    FutureProvider<List<NotificationItem>>((ref) async {
  final userId = ref.watch(authProvider).user?.id;
  if (userId == null) return const [];
  return ref
      .watch(notificationsRepositoryProvider)
      .fetchNotifications(userId: userId);
});

class RenterNotificationsScreen extends ConsumerWidget {
  const RenterNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(renterNotificationsProvider);
    final userId = ref.watch(authProvider).user?.id;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (userId != null)
            TextButton(
              onPressed: () async {
                await ref
                    .read(notificationsRepositoryProvider)
                    .markAllNotificationsRead(userId);
                ref.invalidate(renterNotificationsProvider);
              },
              child: const Text('Tandai Dibaca'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(renterNotificationsProvider.future),
        child: notifsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => EmptyState(
            title: 'Gagal memuat notifikasi',
            subtitle: err.toString(),
            icon: Icons.error_outline,
            actionLabel: 'Coba Lagi',
            onAction: () => ref.invalidate(renterNotificationsProvider),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const EmptyState(
                title: 'Belum ada notifikasi',
                subtitle: 'Pembaruan pesanan dan chat akan muncul di sini.',
                icon: Icons.notifications_none_rounded,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.base),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final n = items[index];
                final isUnread = n.read != true;
                return AppCard(
                  color: isUnread
                      ? AppColors.primary.withValues(alpha: 0.04)
                      : AppColors.background,
                  onTap: () async {
                    await ref
                        .read(notificationsRepositoryProvider)
                        .markNotificationRead(n.id);
                    ref.invalidate(renterNotificationsProvider);
                    if (!context.mounted) return;
                    if (n.linkType == NotificationLinkType.order &&
                        n.linkId != null) {
                      context.push('/renter/order/${n.linkId}');
                    } else if (n.linkType == NotificationLinkType.chat &&
                        n.linkId != null) {
                      context.push('/chat/${n.linkId}');
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.title, style: AppTypography.h3),
                      const SizedBox(height: 4),
                      Text(
                        n.body,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textSecondary,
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
    );
  }
}
