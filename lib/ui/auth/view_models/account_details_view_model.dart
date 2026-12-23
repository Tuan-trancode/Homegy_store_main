import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/domain/repositories/auth_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/utils/result.dart';

enum AccountPurpose { register, resetPassword, activate }

typedef AccountDetails = ({String password, String fullName});

class AccountDetailsViewModel extends ChangeNotifier {
  AccountDetailsViewModel(this._auth, this._verified, AccountPurpose requested)
    : alreadyRegistered = requested == .register && !_verified.needsFullName,
      purpose = requested == .register && !_verified.needsFullName
          ? .resetPassword
          : requested,
      _needsFullName = _verified.needsFullName;

  final AuthRepository _auth;
  final VerifiedCode _verified;
  final AccountPurpose purpose;
  final bool alreadyRegistered;
  bool _needsFullName;
  bool _disposed = false;

  late final submit = Command1(_submit);

  String get phone => _verified.phone;

  bool get needsFullName => _needsFullName;

  Future<Result<void>> _submit(AccountDetails details) async {
    final result = await switch (purpose) {
      .activate => _auth.activate(
        phone: phone,
        code: _verified.code,
        password: details.password,
        fullName: details.fullName,
      ),
      .register || .resetPassword => _auth.verifyPhone(
        phone: phone,
        code: _verified.code,
        password: details.password,
        fullName: _needsFullName ? details.fullName : null,
      ),
    };
    if (result case Error(failure: AppFailure(code: 'full-name-required'))) {
      _needsFullName = true;
      if (!_disposed) notifyListeners();
    }
    return result;
  }

  @override
  void dispose() {
    _disposed = true;
    submit.dispose();
    super.dispose();
  }
}
