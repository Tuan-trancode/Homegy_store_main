import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/core/viewmodel/base_viewmodel.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/utils/auth_validators.dart';
import 'package:flutter_test_api/features/auth/utils/otp_field_controller.dart';

/// ViewModel cơ sở cho các màn hình có nhập OTP 6 số và đếm ngược gửi lại mã.
abstract class OtpViewModel extends BaseViewModel {
  late final OtpFieldController otpController = OtpFieldController(
    onCodeChanged: onOtpChanged,
  );

  String _otpCode = '';
  bool _otpSubmitted = false;
  int _resendCountdown = 0;
  Timer? _countdownTimer;

  String get otpCode => _otpCode;
  int get resendCountdown => _resendCountdown;
  bool get isOtpValid => _otpCode == AuthValidators.requiredOtpCode;
  bool get canResendOtp => _resendCountdown == 0 && !isLoading;

  String get resendButtonText {
    if (_resendCountdown > 0) {
      return AuthStrings.otpResendCountdown(_resendCountdown);
    }
    return AuthStrings.otpResendAction;
  }

  String? get otpInlineError {
    if (_otpCode.length == 6 && !isOtpValid) {
      return AuthStrings.otpNotEightError;
    }
    if (_otpSubmitted && _otpCode.length < 6) {
      return AuthStrings.otpIncompleteError;
    }
    return null;
  }

  void onOtpChanged(String code) {
    _otpCode = code;
    resetMessages();
    notifyListeners();
  }

  @protected
  bool validateOtpInput() {
    _otpSubmitted = true;
    final error = AuthValidators.validateOtp(_otpCode);
    notifyListeners();
    return error == null;
  }

  @protected
  void startResendCooldown(int seconds) {
    _countdownTimer?.cancel();
    _resendCountdown = seconds > 0 ? seconds : 60;
    notifyListeners();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown <= 1) {
        _resendCountdown = 0;
        timer.cancel();
      } else {
        _resendCountdown--;
      }
      notifyListeners();
    });
  }

  @protected
  void stopResendCooldown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _resendCountdown = 0;
  }

  @protected
  void resetOtp() {
    stopResendCooldown();
    _otpCode = '';
    _otpSubmitted = false;
    otpController.clearBoxes();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    otpController.dispose();
    super.dispose();
  }
}
