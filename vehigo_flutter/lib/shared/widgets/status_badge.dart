import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

enum StatusBadgeTone { neutral, warning, success, danger }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusBadgeTone.neutral,
  });

  final String label;
  final StatusBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      StatusBadgeTone.neutral => (AppColors.card, AppColors.textSecondary),
      StatusBadgeTone.warning => (
          AppColors.warning.withValues(alpha: 0.12),
          AppColors.warning,
        ),
      StatusBadgeTone.success => (
          AppColors.success.withValues(alpha: 0.12),
          AppColors.success,
        ),
      StatusBadgeTone.danger => (
          AppColors.danger.withValues(alpha: 0.12),
          AppColors.danger,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.caption.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
