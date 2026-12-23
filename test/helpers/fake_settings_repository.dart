import 'package:flutter_test_api/domain/models/theme_preference.dart';
import 'package:flutter_test_api/domain/repositories/settings_repository.dart';

class FakeSettingsRepository implements SettingsRepository {
  @override
  ThemePreference theme = .system;

  @override
  String? selectedOrgId;

  @override
  Future<void> saveTheme(ThemePreference theme) async => this.theme = theme;

  @override
  Future<void> saveSelectedOrgId(String orgId) async => selectedOrgId = orgId;
}
