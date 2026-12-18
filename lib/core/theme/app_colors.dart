import 'package:flutter/material.dart';

/// Bảng màu dùng chung cho toàn ứng dụng (hỗ trợ Light & Dark Mode).
class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFFF3951E);
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF2E7D32);

  static const Color lightBackground = Color(0xFFF4F5F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1F2937);
  static const Color lightSubText = Color(0xFF6B7280);
  static const Color lightBorder = Color(0xFFE5E7EB);

  static const Color darkBackground = Color(0xFF121212);
  static const Color darkCard = Color(0xFF1E1E1E);
  static const Color darkText = Color(0xFFF3F4F6);
  static const Color darkSubText = Color(0xFF9CA3AF);
  static const Color darkBorder = Color(0xFF333333);

  static const Color errorLightBg = Color(0xFFFFEBEE);
  static const Color errorDarkBg = Color(0xFF3B1518);
  static const Color successLightBg = Color(0xFFE8F5E9);
  static const Color successDarkBg = Color(0xFF15321A);
  static const Color infoLightBg = Color(0xFFFFF4E5);
  static const Color infoDarkBg = Color(0xFF3A2812);

  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color background(BuildContext context) {
    return isDark(context) ? darkBackground : lightBackground;
  }

  static Color card(BuildContext context) {
    return isDark(context) ? darkCard : lightCard;
  }

  static Color text(BuildContext context) {
    return isDark(context) ? darkText : lightText;
  }

  static Color subText(BuildContext context) {
    return isDark(context) ? darkSubText : lightSubText;
  }

  static Color border(BuildContext context) {
    return isDark(context) ? darkBorder : lightBorder;
  }

  static Color errorBackground(BuildContext context) {
    return isDark(context) ? errorDarkBg : errorLightBg;
  }

  static Color successBackground(BuildContext context) {
    return isDark(context) ? successDarkBg : successLightBg;
  }

  static Color infoBackground(BuildContext context) {
    return isDark(context) ? infoDarkBg : infoLightBg;
  }
}
