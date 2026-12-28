import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/domain/repositories/auth_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

class ActivationCodeViewModel extends ChangeNotifier {
  ActivationCodeViewModel(this._auth);

  final AuthRepository _auth;

  late final check = Command1<VerifiedCode, ({String phone, String code})>(
    (form) => _auth.checkActivationCode(phone: form.phone, code: form.code),
  );

  @override
  void dispose() {
    check.dispose();
    super.dispose();
  }
}
