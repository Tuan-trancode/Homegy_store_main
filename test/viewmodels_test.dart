import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/models/auth_token_model.dart';
import 'package:flutter_test_api/features/auth/models/otp_response_model.dart';
import 'package:flutter_test_api/features/auth/repositories/auth_repository.dart';
import 'package:flutter_test_api/features/auth/services/auth_service.dart';
import 'package:flutter_test_api/features/auth/viewmodels/forgot_password_viewmodel.dart';
import 'package:flutter_test_api/features/auth/viewmodels/login_viewmodel.dart';
import 'package:flutter_test_api/features/auth/viewmodels/register_viewmodel.dart';
import 'package:flutter_test_api/features/home/constants/home_strings.dart';
import 'package:flutter_test_api/features/home/viewmodels/home_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthService extends AuthService {
  bool shouldFailLogin = false;

  @override
  Future<OtpResponseModel> sendRegisterOtp(String phone) async {
    return const OtpResponseModel(
      expiresInSeconds: 300,
      resendAfterSeconds: 60,
    );
  }

  @override
  Future<void> verifyRegisterOtp({
    required String phone,
    required String code,
    required String password,
    required String fullName,
  }) async {}

  @override
  Future<AuthTokenModel> login({
    required String phone,
    required String password,
  }) async {
    if (shouldFailLogin) {
      throw Exception('Sai thông tin đăng nhập');
    }
    return const AuthTokenModel(
      tokenType: 'Bearer',
      accessToken: '1234567890abcdefghij123456',
      expiresIn: 3600,
      refreshToken: 'refresh_token_test',
    );
  }

  @override
  Future<OtpResponseModel> sendForgotPasswordOtp(String phone) async {
    return const OtpResponseModel(
      expiresInSeconds: 300,
      resendAfterSeconds: 60,
    );
  }

  @override
  Future<void> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) async {}
}

void main() {
  late _MockAuthService service;
  late AuthRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = _MockAuthService();
    repository = AuthRepository(authService: service);
  });

  group('LoginViewModel', () {
    test('validates empty phone and password without calling API', () async {
      final vm = LoginViewModel(authRepository: repository);
      addTearDown(vm.dispose);

      final result = await vm.login();

      expect(result, isFalse);
      expect(vm.phoneError, AuthStrings.phoneEmptyError);
      expect(vm.passwordError, AuthStrings.passwordEmptyError);
    });

    test('toggles password visibility', () {
      final vm = LoginViewModel(authRepository: repository);
      addTearDown(vm.dispose);

      expect(vm.obscurePassword, isTrue);
      vm.togglePasswordVisibility();
      expect(vm.obscurePassword, isFalse);
    });

    test('logs in successfully and forwards session callback', () async {
      String? loggedPhone;
      String? loggedToken;
      final vm = LoginViewModel(
        authRepository: repository,
        onLoginSuccess: ({required phone, required accessToken}) {
          loggedPhone = phone;
          loggedToken = accessToken;
        },
      );
      addTearDown(vm.dispose);

      vm.phoneController.text = '0912345678';
      vm.passwordController.text = 'Secret123';

      final result = await vm.login();

      expect(result, isTrue);
      expect(loggedPhone, '0912345678');
      expect(loggedToken, '1234567890abcdefghij123456');
      expect(vm.successMessage, AuthStrings.loginSuccessMessage);
      expect(vm.errorMessage, isNull);
    });

    test('sets errorMessage when login fails', () async {
      service.shouldFailLogin = true;
      final vm = LoginViewModel(authRepository: repository);
      addTearDown(vm.dispose);

      vm.phoneController.text = '0912345678';
      vm.passwordController.text = 'Secret123';

      final result = await vm.login();

      expect(result, isFalse);
      expect(vm.errorMessage, 'Sai thông tin đăng nhập');
    });
  });

  group('RegisterViewModel', () {
    test('validates phone, OTP 888888, and profile fields', () async {
      String? registeredPhone;
      final vm = RegisterViewModel(
        authRepository: repository,
        onRegisterSuccess: (phone) => registeredPhone = phone,
      );
      addTearDown(vm.dispose);

      // Phone validation
      expect(await vm.sendOtp(), isFalse);
      expect(vm.phoneError, AuthStrings.phoneEmptyError);

      vm.phoneController.text = '0912345678';
      expect(await vm.sendOtp(), isTrue);
      expect(vm.resendCountdown, 60);

      // OTP validation
      vm.onOtpChanged('123456');
      expect(vm.isOtpValid, isFalse);
      expect(vm.otpInlineError, AuthStrings.otpNotEightError);
      expect(vm.verifyOtpStep(), isFalse);

      vm.onOtpChanged('888888');
      expect(vm.isOtpValid, isTrue);
      expect(vm.otpInlineError, isNull);
      expect(vm.verifyOtpStep(), isTrue);

      // Profile validation
      vm.fullNameController.text = 'Nguyen Van A';
      vm.passwordController.text = 'Secret123';
      vm.confirmPasswordController.text = 'Mismatch1';
      expect(await vm.submitProfile(), isFalse);
      expect(vm.confirmPasswordError, AuthStrings.passwordMismatchError);

      vm.confirmPasswordController.text = 'Secret123';
      expect(await vm.submitProfile(), isTrue);
      expect(registeredPhone, '0912345678');
      expect(vm.resendCountdown, 0);
    });
  });

  group('ForgotPasswordViewModel', () {
    test('transitions steps and resets password cleanly', () async {
      String? resetPhone;
      final vm = ForgotPasswordViewModel(
        authRepository: repository,
        onResetSuccess: (phone) => resetPhone = phone,
      );
      addTearDown(vm.dispose);

      expect(vm.isOtpSent, isFalse);

      vm.phoneController.text = '0912345678';
      expect(await vm.sendOtp(), isTrue);
      expect(vm.isOtpSent, isTrue);

      vm.onOtpChanged('888888');
      vm.newPasswordController.text = 'NewPass123';
      vm.confirmPasswordController.text = 'NewPass123';

      expect(await vm.resetPassword(), isTrue);
      expect(resetPhone, '0912345678');

      vm.backToPhoneStep();
      expect(vm.isOtpSent, isFalse);
      expect(vm.otpCode, isEmpty);
    });
  });

  group('HomeViewModel', () {
    test('formats masked token and clears session on logout', () async {
      final vm = HomeViewModel(authRepository: repository);
      addTearDown(vm.dispose);

      expect(vm.hasToken, isFalse);
      expect(vm.sessionStatusText, HomeStrings.unauthenticatedValue);
      expect(vm.maskedAccessToken, HomeStrings.emptyTokenValue);

      vm.setSession(
        phone: '0912345678',
        accessToken: '1234567890abcdefghij123456',
      );

      expect(vm.hasToken, isTrue);
      expect(vm.displayPhone, '0912345678');
      expect(vm.sessionStatusText, HomeStrings.tokenSavedValue);
      expect(vm.maskedAccessToken, '1234567890...123456');

      await vm.logout();

      expect(vm.hasToken, isFalse);
      expect(vm.displayPhone, HomeStrings.defaultAccountLabel);
      expect(vm.maskedAccessToken, HomeStrings.emptyTokenValue);
    });
  });
}
