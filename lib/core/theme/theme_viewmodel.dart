import 'package:flutter/material.dart';

/// Quản lý chế độ giao diện Sáng / Tối / Theo hệ thống cho toàn ứng dụng.
class ThemeViewModel extends ChangeNotifier {
  ThemeMode _themeMode;

  ThemeViewModel({ThemeMode initialMode = ThemeMode.system})
    : _themeMode = initialMode;

  ThemeMode get themeMode => _themeMode;

  bool isDarkEffective(BuildContext context) {
    if (_themeMode == ThemeMode.system) {
      return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void toggleDarkMode(bool enabled) {
    setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }
}
