import 'package:flutter_test_api/domain/models/theme_preference.dart';

abstract interface class SettingsRepository {
  ThemePreference get theme;

  String? get selectedOrgId;

  Future<void> saveTheme(ThemePreference theme);

  Future<void> saveSelectedOrgId(String orgId);
}
