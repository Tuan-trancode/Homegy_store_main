import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/viewmodel/base_viewmodel.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/repositories/auth_repository.dart';
import 'package:flutter_test_api/features/auth/utils/auth_validators.dart';

class LoginViewModel extends BaseViewModel {
  final AuthRepository authRepository;
  final void Function({required String phone, required String accessToken})?
  onLoginSuccess;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _obscurePassword = true;
  String? _phoneError;
  String? _passwordError;

  LoginViewModel({required this.authRepository, this.onLoginSuccess});

  bool get obscurePassword => _obscurePassword;
  String? get phoneError => _phoneError;
  String? get passwordError => _passwordError;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void onPhoneChanged(String _) {
    _phoneError = null;
    resetMessages();
    notifyListeners();
  }

  void onPasswordChanged(String _) {
    _passwordError = null;
    resetMessages();
    notifyListeners();
  }

  void prefillPhone(String phone) {
    phoneController.text = phone;
    passwordController.clear();
    _phoneError = null;
    _passwordError = null;
    resetMessages();
    notifyListeners();
  }

  void resetAfterLogout() {
    passwordController.clear();
    _phoneError = null;
    _passwordError = null;
    resetMessages();
    notifyListeners();
  }

  Future<bool> login() async {
    final phone = phoneController.text.trim();
    final password = passwordController.text;

    _phoneError = AuthValidators.validateVietnamesePhone(phone);
    _passwordError = AuthValidators.validateRequiredPassword(password);

    if (_phoneError != null || _passwordError != null) {
      notifyListeners();
      return false;
    }

    setLoading(true);
    try {
      final token = await authRepository.login(
        phone: phone,
        password: password,
      );
      if (onLoginSuccess != null) {
        onLoginSuccess!(phone: phone, accessToken: token.accessToken);
      }
      setSuccess(AuthStrings.loginSuccessMessage);
      return true;
    } catch (e) {
      setError(e);
      return false;
    } finally {
      setLoading(false);
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
