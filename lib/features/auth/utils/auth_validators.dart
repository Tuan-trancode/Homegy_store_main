import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';

class AuthValidators {
  const AuthValidators._();

  static const String requiredOtpCode = '888888';

  static String? validateVietnamesePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) {
      return AuthStrings.phoneEmptyError;
    }
    if (!RegExp(r'^(0|\+84)[0-9]{9}$').hasMatch(phone)) {
      return AuthStrings.phoneInvalidError;
    }
    return null;
  }

  static String? validateOtp(String? value) {
    final code = value?.trim() ?? '';
    if (code.length != 6) {
      return AuthStrings.otpIncompleteError;
    }
    if (code != requiredOtpCode) {
      return AuthStrings.otpNotEightError;
    }
    return null;
  }

  static String? validateFullName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return AuthStrings.fullNameEmptyError;
    }
    if (name.length < 2) {
      return AuthStrings.fullNameShortError;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return AuthStrings.passwordEmptyError;
    }
    if (password.length < 8 || password.length > 128) {
      return AuthStrings.passwordLengthError;
    }
    return null;
  }

  static String? validateRequiredPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AuthStrings.passwordEmptyError;
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? value,
    String expectedPassword, {
    String emptyMessage = AuthStrings.confirmPasswordEmptyError,
  }) {
    if (value == null || value.isEmpty) {
      return emptyMessage;
    }
    if (value != expectedPassword) {
      return AuthStrings.passwordMismatchError;
    }
    return null;
  }
}
