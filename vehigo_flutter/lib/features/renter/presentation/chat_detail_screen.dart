import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/chat.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/auth_provider.dart';
import '../../chat/data/chat_repository.dart';

final chatMessagesProvider =
    FutureProvider.family<List<ChatMessage>, String>((ref, chatId) async {
  final userId = ref.watch(authProvider).user?.id;
  await ref.read(chatRepositoryProvider).markChatRead(chatId);
  return ref
      .watch(chatRepositoryProvider)
      .fetchChatMessages(chatId, userId: userId);
});

class ChatDetailScreen extends ConsumerStatefulWidget {
  const ChatDetailScreen({super.key, required this.chatId});

  final String chatId;

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _msgController = TextEditingController();
  bool _sending = false;
  bool _emergencyMode = false;

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msgController.text.trim();
    final userId = ref.read(authProvider).user?.id;
    if (text.isEmpty || userId == null) return;

    setState(() => _sending = true);
    try {
      await ref.read(chatRepositoryProvider).sendChatMessage(
            chatId: widget.chatId,
            senderId: userId,
            body: text,
            kind: _emergencyMode
                ? ChatMessageKind.emergency
                : ChatMessageKind.text,
          );
      _msgController.clear();
      ref.invalidate(chatMessagesProvider(widget.chatId));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(chatMessagesProvider(widget.chatId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    style: IconButton.styleFrom(backgroundColor: AppColors.card),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.storefront, color: AppColors.textWhite),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mitra Vehigo', style: AppTypography.label),
                        Text(
                          'Online',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        setState(() => _emergencyMode = !_emergencyMode),
                    icon: Icon(
                      Icons.warning_amber_rounded,
                      color: _emergencyMode
                          ? AppColors.textWhite
                          : AppColors.danger,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: _emergencyMode
                          ? AppColors.danger
                          : AppColors.danger.withValues(alpha: 0.12),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.chat, color: AppColors.textWhite),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                    ),
                  ),
                ],
              ),
            ),
            if (_emergencyMode)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                color: AppColors.danger.withValues(alpha: 0.12),
                child: Text(
                  '✱  MODE CHAT DARURAT AKTIF',
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            Expanded(
              child: messagesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => EmptyState(
                  title: 'Gagal memuat pesan',
                  subtitle: err.toString(),
                ),
                data: (messages) {
                  if (messages.isEmpty) {
                    return const EmptyState(
                      title: 'Belum ada pesan',
                      subtitle: 'Mulai percakapan dengan mengirim pesan.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.base),
                    itemCount: messages.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final m = messages[index];
                      final isEmergency = m.kind == ChatMessageKind.emergency;
                      return Align(
                        alignment: m.fromMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 280),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: m.fromMe ? AppColors.primary : AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: isEmergency
                                ? Border.all(color: AppColors.danger, width: 1.5)
                                : null,
                          ),
                          child: Text(
                            m.text,
                            style: AppTypography.body.copyWith(
                              color: m.fromMe
                                  ? AppColors.textWhite
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _emergencyMode = !_emergencyMode),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  _emergencyMode
                      ? 'KETUK UNTUK MENONAKTIFKAN PESAN DARURAT'
                      : 'KETUK UNTUK MENGAKTIFKAN PESAN DARURAT  ^',
                  style: AppTypography.caption.copyWith(
                    color: _emergencyMode ? AppColors.danger : AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                0,
                AppSpacing.base,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: const InputDecoration(
                        hintText: 'Ketik pesan...',
                        prefixIcon: Icon(Icons.sentiment_satisfied_alt_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor:
                          _emergencyMode ? AppColors.danger : AppColors.primary,
                      padding: const EdgeInsets.all(14),
                    ),
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send_rounded),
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
