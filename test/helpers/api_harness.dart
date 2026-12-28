import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/data/services/auth_interceptor.dart';
import 'package:flutter_test_api/data/services/session_manager.dart';
import 'package:flutter_test_api/data/services/session_storage.dart';

import 'fake_backend.dart';

class ApiHarness {
  ApiHarness() {
    FlutterSecureStorage.setMockInitialValues({});
    final dio = backend.createDio();
    dio.interceptors.add(AuthInterceptor(dio, session));
    api = ApiClient(dio);
  }

  final backend = FakeBackend();
  final storage = const SessionStorage(FlutterSecureStorage());
  late final session = SessionManager(backend.createDio(), storage);
  late final ApiClient api;

  Future<void> signIn() =>
      session.open((accessToken: 'access-1', refreshToken: 'refresh-1'));
}
