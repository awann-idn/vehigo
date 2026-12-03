import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/chat.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/auth_provider.dart';
import '../../chat/data/chat_repository.dart';

final renterChatsProvider = FutureProvider<List<ChatThread>>((ref) async {
  final userId = ref.watch(authProvider).user?.id;
  if (userId == null) return const [];
  return ref.watch(chatRepositoryProvider).fetchChatThreads(userId: userId);
});

class RenterChatListScreen extends ConsumerWidget {
  const RenterChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsAsync = ref.watch(renterChatsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pesan')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(renterChatsProvider.future),
        child: chatsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => EmptyState(
            title: 'Gagal memuat chat',
            subtitle: err.toString(),
            icon: Icons.error_outline,
            actionLabel: 'Coba Lagi',
            onAction: () => ref.invalidate(renterChatsProvider),
          ),
          data: (threads) {
            if (threads.isEmpty) {
              return const EmptyState(
                title: 'Belum ada percakapan',
                subtitle: 'Chat dengan mitra akan muncul setelah kamu membuat pesanan.',
                icon: Icons.chat_bubble_outline_rounded,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.base),
              itemCount: threads.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final t = threads[index];
                return AppCard(
                  onTap: () => context.push('/chat/${t.id}'),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.card,
                        child: Text(
                          t.name.isNotEmpty ? t.name[0].toUpperCase() : 'M',
                          style: AppTypography.h3,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.name, style: AppTypography.h3),
                            const SizedBox(height: 2),
                            Text(
                              t.lastMessage,
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (t.unread > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${t.unread}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textWhite,
                              fontWeight: FontWeight.w700,
                            ),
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
