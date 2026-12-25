import 'package:material_ui/material_ui.dart';

/// Centralized color tokens for UniMart (light and dark modes).
class AppColors {
  AppColors._();

  // Brand Palette
  static const Color primary = Color(0xFF6246EA);
  static const Color primaryLight = Color(0xFF8065F5);
  static const Color primaryDark = Color(0xFF3925A8);
  static const Color primarySoft = Color(0xFFEFECFD);

  // Dark Mode Accent (tuned for contrast on dark surfaces)
  static const Color darkPrimary = Color(0xFF826BFF);
  static const Color darkPrimarySoft = Color(0xFF26204A);

  // Light Mode Neutrals
  static const Color lightBackground = Color(0xFFF7F7FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F0F8);
  static const Color lightTextPrimary = Color(0xFF202033);
  static const Color lightTextSecondary = Color(0xFF77778B);
  static const Color lightBorder = Color(0xFFE9E8F2);

  // Dark Mode Neutrals
  static const Color darkBackground = Color(0xFF10101A);
  static const Color darkSurface = Color(0xFF1A1A28);
  static const Color darkSurfaceVariant = Color(0xFF232336);
  static const Color darkTextPrimary = Color(0xFFF3F3FA);
  static const Color darkTextSecondary = Color(0xFFA2A2B8);
  static const Color darkBorder = Color(0xFF2E2E45);

  // Semantic Colors
  static const Color success = Color(0xFF24A46B);
  static const Color successSoft = Color(0xFFE6F6EE);
  static const Color darkSuccessSoft = Color(0xFF163529);

  static const Color warning = Color(0xFFF2A93B);
  static const Color warningSoft = Color(0xFFFEF5E7);
  static const Color darkWarningSoft = Color(0xFF3A2C16);

  static const Color error = Color(0xFFE05252);
  static const Color errorSoft = Color(0xFFFCECEC);
  static const Color darkErrorSoft = Color(0xFF3B1E1E);

  static const Color info = Color(0xFF3B82F6);
  static const Color infoSoft = Color(0xFFEBF3FE);
  static const Color darkInfoSoft = Color(0xFF182A44);

  // Context-aware helpers
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color background(BuildContext context) =>
      isDark(context) ? darkBackground : lightBackground;

  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color surfaceVariant(BuildContext context) =>
      isDark(context) ? darkSurfaceVariant : lightSurfaceVariant;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? darkTextPrimary : lightTextPrimary;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? darkTextSecondary : lightTextSecondary;

  static Color border(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  static Color accent(BuildContext context) =>
      isDark(context) ? darkPrimary : primary;

  static Color accentSoft(BuildContext context) =>
      isDark(context) ? darkPrimarySoft : primarySoft;

  static Color successBg(BuildContext context) =>
      isDark(context) ? darkSuccessSoft : successSoft;

  static Color warningBg(BuildContext context) =>
      isDark(context) ? darkWarningSoft : warningSoft;

  static Color errorBg(BuildContext context) =>
      isDark(context) ? darkErrorSoft : errorSoft;

  static Color infoBg(BuildContext context) =>
      isDark(context) ? darkInfoSoft : infoSoft;
}
