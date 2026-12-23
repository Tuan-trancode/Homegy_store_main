import 'package:flutter_test_api/domain/models/theme_preference.dart';
import 'package:flutter_test_api/domain/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._preferences);

  static const _themeKey = 'themeMode';
  static const _selectedOrgKey = 'selectedOrgId';

  final SharedPreferencesWithCache _preferences;

  static Future<SettingsRepositoryImpl> open() async => SettingsRepositoryImpl(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_themeKey, _selectedOrgKey},
      ),
    ),
  );

  @override
  ThemePreference get theme =>
      ThemePreference.values.asNameMap()[_preferences.getString(_themeKey)] ??
      .system;

  @override
  String? get selectedOrgId => _preferences.getString(_selectedOrgKey);

  @override
  Future<void> saveTheme(ThemePreference theme) =>
      _preferences.setString(_themeKey, theme.name);

  @override
  Future<void> saveSelectedOrgId(String orgId) =>
      _preferences.setString(_selectedOrgKey, orgId);
}
