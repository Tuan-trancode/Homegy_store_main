import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/repositories/auth_repository.dart';
import 'package:flutter_test_api/features/auth/utils/auth_validators.dart';
import 'package:flutter_test_api/features/auth/viewmodels/otp_view_model.dart';

class ForgotPasswordViewModel extends OtpViewModel {
  final AuthRepository authRepository;
  final ValueChanged<String>? onResetSuccess;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool _isOtpSent = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _phoneError;
  String? _newPasswordError;
  String? _confirmPasswordError;

  ForgotPasswordViewModel({required this.authRepository, this.onResetSuccess});

  bool get isOtpSent => _isOtpSent;
  String get phone => phoneController.text.trim();
  bool get obscurePassword => _obscurePassword;
  bool get obscureConfirmPassword => _obscureConfirmPassword;
  String? get phoneError => _phoneError;
  String? get newPasswordError => _newPasswordError;
  String? get confirmPasswordError => _confirmPasswordError;
  bool get canSubmitReset => isOtpValid && !isLoading;
  String get resetSubtitleText => AuthStrings.forgotResetSubtitle(phone);

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    notifyListeners();
  }

  void onPhoneChanged(String _) {
    _phoneError = null;
    resetMessages();
    notifyListeners();
  }

  void onNewPasswordChanged(String _) {
    _newPasswordError = null;
    resetMessages();
    notifyListeners();
  }

  void onConfirmPasswordChanged(String _) {
    _confirmPasswordError = null;
    resetMessages();
    notifyListeners();
  }

  Future<bool> sendOtp() async {
    final normalizedPhone = phone;
    _phoneError = AuthValidators.validateVietnamesePhone(normalizedPhone);
    if (_phoneError != null) {
      notifyListeners();
      return false;
    }

    setLoading(true);
    try {
      final result = await authRepository.sendForgotPasswordOtp(
        normalizedPhone,
      );
      _isOtpSent = true;
      setSuccess(
        'Đã gửi mã OTP khôi phục mật khẩu đến $normalizedPhone (Dev OTP: ${AuthValidators.requiredOtpCode})',
      );
      startResendCooldown(result.resendAfterSeconds);
      return true;
    } catch (e) {
      setError(e);
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> resendOtp() => sendOtp();

  void backToPhoneStep() {
    _isOtpSent = false;
    newPasswordController.clear();
    confirmPasswordController.clear();
    _newPasswordError = null;
    _confirmPasswordError = null;
    resetOtp();
    resetMessages();
    notifyListeners();
  }

  Future<bool> resetPassword() async {
    final newPassword = newPasswordController.text;
    final confirmPassword = confirmPasswordController.text;

    final otpValid = validateOtpInput();
    _newPasswordError = AuthValidators.validatePassword(newPassword);
    _confirmPasswordError = AuthValidators.validateConfirmPassword(
      confirmPassword,
      newPassword,
      emptyMessage: AuthStrings.confirmNewPasswordEmptyError,
    );

    if (!otpValid ||
        _newPasswordError != null ||
        _confirmPasswordError != null) {
      notifyListeners();
      return false;
    }

    final normalizedPhone = phone;
    setLoading(true);
    try {
      await authRepository.resetPassword(
        phone: normalizedPhone,
        code: otpCode.trim(),
        newPassword: newPassword,
      );
      stopResendCooldown();
      setSuccess(AuthStrings.forgotSuccessDialogBody(normalizedPhone));
      if (onResetSuccess != null) {
        onResetSuccess!(normalizedPhone);
      }
      return true;
    } catch (e) {
      setError(e);
      return false;
    } finally {
      setLoading(false);
    }
  }

  void reset() {
    _isOtpSent = false;
    phoneController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
    _obscurePassword = true;
    _obscureConfirmPassword = true;
    _phoneError = null;
    _newPasswordError = null;
    _confirmPasswordError = null;
    resetOtp();
    resetMessages();
    notifyListeners();
  }

  @override
  void dispose() {
    phoneController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
