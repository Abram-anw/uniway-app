import 'package:flutter/material.dart';

/// لوحة الألوان الموحّدة لـ UNIWAY مع دعم الوضعين الفاتح والداكن.
class AppColors {
  AppColors._();

  static bool isDarkMode = false;

  static const Color blue = Color(0xFF1F5C8B);
  static const Color blueDark = Color(0xFF174A72);
  static const Color blueMid = Color(0xFF2E72A8);
  static const Color blueLight = Color(0xFFEBF4FF);
  static const Color splashNavy = Color(0xFF031243);
  static const Color splashRoyal = Color(0xFF0B3FBF);
  static const Color splashBright = Color(0xFF2D7BFF);
  static const Color splashSky = Color(0xFF54B8FF);
  static const Color splashLogoNavy = Color(0xFF001A65);

  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFDCFCE7);

  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEE2E2);

  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleLight = Color(0xFFF3E8FF);

  static Color get bg =>
      isDarkMode ? const Color(0xFF101820) : const Color(0xFFF4F7FA);
  static Color get card =>
      isDarkMode ? const Color(0xFF1B2935) : const Color(0xFFFFFFFF);
  static Color get border =>
      isDarkMode ? const Color(0xFF344554) : const Color(0xFFDDE3EC);

  static Color get text =>
      isDarkMode ? const Color(0xFFE7EEF5) : const Color(0xFF0D1B2A);
  static Color get textSub =>
      isDarkMode ? const Color(0xFFB7C7D6) : const Color(0xFF4A6278);
  static Color get textMuted =>
      isDarkMode ? const Color(0xFF8DA0B2) : const Color(0xFF8FA3B8);

  static Color get white =>
      isDarkMode ? const Color(0xFF1B2935) : const Color(0xFFFFFFFF);

  // ألوان خلفية ناعمة متكيفة مع الوضع الداكن
  static Color get softBlue =>
      isDarkMode ? const Color(0xFF1B344B) : blueLight;
  static Color get softWarning =>
      isDarkMode ? const Color(0xFF3B2E16) : const Color(0xFFFFFDF5);
  static Color get softSuccess =>
      isDarkMode ? const Color(0xFF153226) : const Color(0xFFF5FFFA);
  static Color get softDanger =>
      isDarkMode ? const Color(0xFF3A1E24) : dangerLight;
  static Color get softPurple =>
      isDarkMode ? const Color(0xFF2B2145) : purpleLight;

  static Color urgencyColor(String urgency) {
    switch (urgency) {
      case 'danger':
        return danger;
      case 'warning':
        return warning;
      default:
        return success;
    }
  }

  static Color urgencyBg(String urgency) {
    switch (urgency) {
      case 'danger':
        return isDarkMode ? softDanger : dangerLight;
      case 'warning':
        return isDarkMode ? softWarning : warningLight;
      default:
        return isDarkMode ? softSuccess : successLight;
    }
  }
}
