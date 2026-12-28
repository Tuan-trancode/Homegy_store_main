import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test_api/app.dart';
import 'package:flutter_test_api/config/app_config.dart';
import 'package:flutter_test_api/config/dependencies.dart';
import 'package:flutter_test_api/data/repositories/settings_repository_impl.dart';
import 'package:flutter_test_api/data/services/session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    App(
      providers: createProviders(
        apiDio: createDio(AppConfig.apiBaseUrl),
        sessionDio: createDio(AppConfig.apiBaseUrl),
        sessionStorage: const SessionStorage(FlutterSecureStorage()),
        settings: await SettingsRepositoryImpl.open(),
      ),
    ),
  );
}
