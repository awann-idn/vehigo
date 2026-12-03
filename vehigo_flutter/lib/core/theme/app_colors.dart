import 'package:material_ui/material_ui.dart';

/// Design tokens mapped 1:1 from `src/theme/colors.ts`.
abstract final class AppColors {
  static const Color primary = Color(0xFF30364F);
  static const Color secondary = Color(0xFF6D5D36);
  static const Color accent = Color(0xFF1A2138);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF8F9FA);
  static const Color card = Color(0xFFF6F3F5);
  static const Color stroke = Color(0x4DC7C6CE); // rgba(199, 198, 206, 0.30)

  static const Color textPrimary = Color(0xFF1A2138);
  static const Color textSecondary = Color(0xFF46464D);
  static const Color textMuted = Color(0xFF9397A6);
  static const Color textWhite = Color(0xFFFFFFFF);

  static const Color border = Color(0xFFE2E4E9);
  static const Color buttonPrimary = Color(0xFF30364F);
  static const Color buttonText = Color(0xFFFFFFFF);
  static const Color secondaryButton = Color(0xFFE3E4D2);

  static const Color success = Color(0xFF1F7A4D);
  static const Color warning = Color(0xFFB07A1E);
  static const Color danger = Color(0xFFB42318);
}
