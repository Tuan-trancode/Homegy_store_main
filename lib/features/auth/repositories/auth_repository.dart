import 'package:flutter_test_api/core/storage/token_storage.dart';
import 'package:flutter_test_api/features/auth/models/auth_token_model.dart';
import 'package:flutter_test_api/features/auth/models/otp_response_model.dart';
import 'package:flutter_test_api/features/auth/services/auth_service.dart';

class AuthRepository {
  final AuthService authService;

  AuthRepository({required this.authService});

  Future<OtpResponseModel> sendRegisterOtp(String phone) {
    return authService.sendRegisterOtp(phone);
  }

  Future<void> verifyRegisterOtp({
    required String phone,
    required String code,
    required String password,
    required String fullName,
  }) {
    return authService.verifyRegisterOtp(
      phone: phone,
      code: code,
      password: password,
      fullName: fullName,
    );
  }

  Future<AuthTokenModel> login({
    required String phone,
    required String password,
  }) async {
    final token = await authService.login(phone: phone, password: password);
    await TokenStorage.saveToken(
      accessToken: token.accessToken,
      refreshToken: token.refreshToken,
      expiresIn: token.expiresIn,
      tokenType: token.tokenType,
    );
    await TokenStorage.savePhone(phone);
    return token;
  }

  Future<OtpResponseModel> sendForgotPasswordOtp(String phone) {
    return authService.sendForgotPasswordOtp(phone);
  }

  Future<void> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) {
    return authService.resetPassword(
      phone: phone,
      code: code,
      newPassword: newPassword,
    );
  }

  Future<String?> getAccessToken() => TokenStorage.getAccessToken();

  Future<String?> getSavedPhone() => TokenStorage.getSavedPhone();

  Future<void> logout() => TokenStorage.clearToken();
}
