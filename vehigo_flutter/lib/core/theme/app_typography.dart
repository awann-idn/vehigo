import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography scale mapped 1:1 from `src/theme/typography.ts`.
abstract final class AppTypography {
  static TextStyle get _base => GoogleFonts.manrope(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get h1 => _base.copyWith(
        fontWeight: FontWeight.w800,
        fontSize: 28,
        height: 36 / 28,
      );

  static TextStyle get h2 => _base.copyWith(
        fontWeight: FontWeight.w800,
        fontSize: 24,
        height: 32 / 24,
        letterSpacing: -0.6,
      );

  static TextStyle get h3 => _base.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 18,
        height: 24 / 18,
      );

  static TextStyle get body => _base.copyWith(
        fontSize: 15,
        height: 22 / 15,
      );

  static TextStyle get bodySm => _base.copyWith(
        fontSize: 13,
        height: 19 / 13,
      );

  static TextStyle get label => _base.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.4,
      );

  static TextStyle get caption => _base.copyWith(
        fontSize: 11,
        height: 15 / 11,
      );

  static TextStyle get button => _base.copyWith(
        fontWeight: FontWeight.w800,
        fontSize: 14,
        height: 18 / 14,
        letterSpacing: 1.4,
      );
}
