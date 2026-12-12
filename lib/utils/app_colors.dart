import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette
  static const Color primaryDark = Color(0xFF0F172A); // Slate 900
  static const Color primary = Color(0xFF1E3A8A); // Blue 900
  static const Color primaryBlue = Color(0xFF2563EB); // Royal Blue
  static const Color primaryLight = Color(0xFF3B82F6); // Bright Blue

  // Accents
  static const Color accentTeal = Color(0xFF0D9488);
  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentAmber = Color(0xFFF59E0B);

  // Status & Feedback
  static const Color success = Color(0xFF10B981); // Emerald Green (Pass)
  static const Color successBg = Color(0xFFECFDF5);
  static const Color successBgDark = Color(0xFF064E3B);
  static const Color error = Color(0xFFEF4444); // Crimson Red (Fail)
  static const Color errorBg = Color(0xFFFEF2F2);
  static const Color errorBgDark = Color(0xFF450A0A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color warningBgDark = Color(0xFF451A03);
  static const Color info = Color(0xFF0284C7);
  static const Color infoBg = Color(0xFFF0F9FF);
  static const Color infoBgDark = Color(0xFF082F49);

  // Background & Surfaces (Light)
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFEEF2F6);

  // Text colors (Light)
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  // Dark Palette
  static const Color darkBackground = Color(0xFF0B0F19);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceElevated = Color(0xFF26334D);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkDivider = Color(0xFF1E293B);
  static const Color darkChipBg = Color(0xFF26334D);

  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);
}

extension AppThemeContextExtension on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get surfaceColor => isDarkMode ? AppColors.darkSurface : AppColors.surface;
  Color get surfaceElevatedColor => isDarkMode ? AppColors.darkSurfaceElevated : AppColors.surfaceElevated;
  Color get scaffoldBg => isDarkMode ? AppColors.darkBackground : AppColors.background;
  Color get borderColor => isDarkMode ? AppColors.darkBorder : AppColors.border;
  Color get dividerColor => isDarkMode ? AppColors.darkDivider : AppColors.divider;
  Color get chipBg => isDarkMode ? AppColors.darkChipBg : const Color(0xFFF1F5F9);

  Color get textPrimary => isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get textSecondary => isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get textMuted => isDarkMode ? AppColors.darkTextMuted : AppColors.textMuted;

  Color get successBgColor => isDarkMode ? AppColors.successBgDark.withValues(alpha: 0.4) : AppColors.successBg;
  Color get errorBgColor => isDarkMode ? AppColors.errorBgDark.withValues(alpha: 0.4) : AppColors.errorBg;
  Color get warningBgColor => isDarkMode ? AppColors.warningBgDark.withValues(alpha: 0.4) : AppColors.warningBg;
  Color get infoBgColor => isDarkMode ? AppColors.infoBgDark.withValues(alpha: 0.4) : AppColors.infoBg;
}
