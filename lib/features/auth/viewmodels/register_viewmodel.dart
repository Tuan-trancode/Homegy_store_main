import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/repositories/auth_repository.dart';
import 'package:flutter_test_api/features/auth/utils/auth_validators.dart';
import 'package:flutter_test_api/features/auth/viewmodels/otp_view_model.dart';

class RegisterViewModel extends OtpViewModel {
  final AuthRepository authRepository;
  final ValueChanged<String>? onRegisterSuccess;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _phoneError;
  String? _fullNameError;
  String? _passwordError;
  String? _confirmPasswordError;

  RegisterViewModel({required this.authRepository, this.onRegisterSuccess});

  String get phone => phoneController.text.trim();
  bool get obscurePassword => _obscurePassword;
  bool get obscureConfirmPassword => _obscureConfirmPassword;
  String? get phoneError => _phoneError;
  String? get fullNameError => _fullNameError;
  String? get passwordError => _passwordError;
  String? get confirmPasswordError => _confirmPasswordError;
  bool get canContinueOtp => isOtpValid && !isLoading;

  String get otpSubtitleText =>
      '${AuthStrings.otpPromptPrefix}$phone${AuthStrings.otpDevSuffix}';

  String get verifiedPhoneText => 'Số điện thoại đã xác thực OTP: $phone';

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

  void onFullNameChanged(String _) {
    _fullNameError = null;
    resetMessages();
    notifyListeners();
  }

  void onPasswordChanged(String _) {
    _passwordError = null;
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
      final result = await authRepository.sendRegisterOtp(normalizedPhone);
      setSuccess(
        'Đã gửi mã OTP đến $normalizedPhone (Dev OTP: ${AuthValidators.requiredOtpCode})',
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

  bool verifyOtpStep() => validateOtpInput();

  Future<bool> submitProfile() async {
    final fullName = fullNameController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    _fullNameError = AuthValidators.validateFullName(fullName);
    _passwordError = AuthValidators.validatePassword(password);
    _confirmPasswordError = AuthValidators.validateConfirmPassword(
      confirmPassword,
      password,
    );

    if (_fullNameError != null ||
        _passwordError != null ||
        _confirmPasswordError != null) {
      notifyListeners();
      return false;
    }

    if (!validateOtpInput()) {
      setError(otpInlineError ?? AuthStrings.otpNotEightError);
      return false;
    }

    final normalizedPhone = phone;
    setLoading(true);
    try {
      await authRepository.verifyRegisterOtp(
        phone: normalizedPhone,
        code: otpCode.trim(),
        password: password,
        fullName: fullName,
      );
      stopResendCooldown();
      setSuccess(AuthStrings.registerSuccessDialogBody(normalizedPhone));
      if (onRegisterSuccess != null) {
        onRegisterSuccess!(normalizedPhone);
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
    phoneController.clear();
    fullNameController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    _obscurePassword = true;
    _obscureConfirmPassword = true;
    _phoneError = null;
    _fullNameError = null;
    _passwordError = null;
    _confirmPasswordError = null;
    resetOtp();
    resetMessages();
    notifyListeners();
  }

  @override
  void dispose() {
    phoneController.dispose();
    fullNameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
