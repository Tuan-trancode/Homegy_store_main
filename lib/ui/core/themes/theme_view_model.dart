import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/theme_preference.dart';
import 'package:flutter_test_api/domain/repositories/settings_repository.dart';

class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel(this._settings);

  final SettingsRepository _settings;

  ThemePreference get theme => _settings.theme;

  Future<void> select(ThemePreference theme) async {
    await _settings.saveTheme(theme);
    notifyListeners();
  }
}
