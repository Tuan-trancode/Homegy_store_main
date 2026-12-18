import 'package:dio/dio.dart';
import 'package:flutter_test_api/core/network/dio_client.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/models/auth_token_model.dart';
import 'package:flutter_test_api/features/auth/models/otp_response_model.dart';

class AuthService {
  AuthService({Dio? dio}) : _dio = dio ?? DioClient.dio;

  final Dio _dio;

  /// Bước 1 Đăng ký: Gửi OTP đến số điện thoại Việt Nam (`POST /auth/phone/otp`).
  /// Giới hạn: tối đa 1 mã mỗi 60 giây và 5 mã mỗi 24 giờ.
  Future<OtpResponseModel> sendRegisterOtp(String phone) async {
    try {
      final response = await _dio.post(
        'auth/phone/otp',
        data: {'phone': phone},
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return OtpResponseModel.fromJson(data);
      }
      return const OtpResponseModel(
        expiresInSeconds: 300,
        resendAfterSeconds: 60,
      );
    } on DioException catch (e) {
      throw Exception(DioClient.extractProblemMessage(e));
    }
  }

  /// Bước 2 Đăng ký: Xác thực OTP (`888888` ở dev), họ tên và mật khẩu (`POST /auth/phone/verify`).
  Future<void> verifyRegisterOtp({
    required String phone,
    required String code,
    required String password,
    required String fullName,
  }) async {
    try {
      await _dio.post(
        'auth/phone/verify',
        data: {
          'phone': phone,
          'code': code,
          'password': password,
          'fullName': fullName,
        },
      );
    } on DioException catch (e) {
      throw Exception(DioClient.extractProblemMessage(e));
    }
  }

  /// Đăng nhập bằng số điện thoại và mật khẩu (`POST /auth/login`).
  Future<AuthTokenModel> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        'auth/login',
        data: {'phone': phone, 'password': password},
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final token = AuthTokenModel.fromJson(data);
        if (token.accessToken.isEmpty) {
          throw Exception(AuthStrings.loginMissingTokenError);
        }
        return token;
      }
      throw Exception(AuthStrings.loginInvalidFormatError);
    } on DioException catch (e) {
      throw Exception(DioClient.extractProblemMessage(e));
    }
  }

  /// Quên mật khẩu - Bước 1: Gửi OTP đặt lại mật khẩu.
  /// Cập nhật path nếu backend Swagger dùng endpoint khác (vd: `auth/password/forgot`).
  Future<OtpResponseModel> sendForgotPasswordOtp(String phone) async {
    try {
      final response = await _dio.post(
        'auth/password/forgot',
        data: {'phone': phone},
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return OtpResponseModel.fromJson(data);
      }
      return const OtpResponseModel(
        expiresInSeconds: 300,
        resendAfterSeconds: 60,
      );
    } on DioException catch (e) {
      throw Exception(DioClient.extractProblemMessage(e));
    }
  }

  /// Quên mật khẩu - Bước 2: Xác thực OTP và đặt mật khẩu mới.
  /// Cập nhật path nếu backend Swagger dùng endpoint khác (vd: `auth/password/reset`).
  Future<void> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        'auth/password/reset',
        data: {'phone': phone, 'code': code, 'password': newPassword},
      );
    } on DioException catch (e) {
      throw Exception(DioClient.extractProblemMessage(e));
    }
  }
}
