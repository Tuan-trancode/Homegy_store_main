import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/otp_ticket.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/domain/repositories/auth_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/utils/result.dart';

class OtpViewModel extends ChangeNotifier {
  OtpViewModel(this._auth, OtpTicket ticket) : phone = ticket.phone {
    _startCountdown(ticket.resendAfter.inSeconds);
  }

  final AuthRepository _auth;
  final String phone;

  late final check = Command1<VerifiedCode, String>(
    (code) => _auth.checkPhoneCode(phone: phone, code: code),
  );
  late final resend = Command0(_resend);

  bool _disposed = false;
  int _secondsUntilResend = 0;
  Timer? _timer;

  int get secondsUntilResend => _secondsUntilResend;

  Future<Result<OtpTicket>> _resend() async {
    final result = await _auth.requestOtp(phone);
    if (_disposed) return result;
    if (result case Ok(value: final ticket)) {
      _startCountdown(ticket.resendAfter.inSeconds);
    }
    return result;
  }

  void _startCountdown(int seconds) {
    _timer?.cancel();
    _secondsUntilResend = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsUntilResend = max(0, seconds - timer.tick);
      if (_secondsUntilResend == 0) timer.cancel();
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    check.dispose();
    resend.dispose();
    super.dispose();
  }
}
