import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, ghost }

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.disabled = false,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool disabled;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == AppButtonVariant.primary;
    final isSecondary = variant == AppButtonVariant.secondary;
    final isDisabled = disabled || loading || onPressed == null;

    final bgColor = isPrimary
        ? AppColors.primary
        : isSecondary
            ? AppColors.secondaryButton
            : Colors.transparent;
    final fgColor = isPrimary ? AppColors.textWhite : AppColors.primary;

    final button = SizedBox(
      height: 52,
      width: expand ? double.infinity : null,
      child: Material(
        color: isDisabled ? bgColor.withValues(alpha: 0.55) : bgColor,
        borderRadius: BorderRadius.circular(14),
        elevation: isPrimary && !isDisabled ? 3 : 0,
        shadowColor: AppColors.primary.withValues(alpha: 0.25),
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Center(
              child: loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: fgColor,
                      ),
                    )
                  : Text(
                      label,
                      style: AppTypography.button.copyWith(color: fgColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ),
        ),
      ),
    );

    return button;
  }
}
