import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/repositories/auth_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._auth);

  final AuthRepository _auth;

  late final login = Command1<void, ({String phone, String password})>(
    (credentials) =>
        _auth.login(phone: credentials.phone, password: credentials.password),
  );

  @override
  void dispose() {
    login.dispose();
    super.dispose();
  }
}
