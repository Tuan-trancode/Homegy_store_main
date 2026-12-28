import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/repositories/auth_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

class RequestOtpViewModel extends ChangeNotifier {
  RequestOtpViewModel(this._auth);

  final AuthRepository _auth;

  late final request = Command1(_auth.requestOtp);

  @override
  void dispose() {
    request.dispose();
    super.dispose();
  }
}
