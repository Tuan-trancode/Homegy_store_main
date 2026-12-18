import 'package:dio/dio.dart';
import 'package:flutter_test_api/core/constants/common_strings.dart';
import 'package:flutter_test_api/core/storage/token_storage.dart';

class DioClient {
  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: 'http://homegy-api.local:3000/api/v1/',
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            contentType: Headers.jsonContentType,
            headers: {'Accept': 'application/json'},
          ),
        )
        ..interceptors.addAll([
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              final authHeader = await TokenStorage.getAuthHeaders();
              if (authHeader != null &&
                  !options.headers.containsKey('Authorization')) {
                options.headers['Authorization'] = authHeader;
              }
              handler.next(options);
            },
          ),
          LogInterceptor(requestBody: true, responseBody: true),
        ]);

  /// Trích xuất thông báo lỗi chuẩn RFC 9457 (application/problem+json) hoặc HTTP.
  static String extractProblemMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        final firstError = errors.first;
        if (firstError is Map<String, dynamic> &&
            firstError['message'] != null) {
          return firstError['message'].toString();
        }
      }
      if (data['detail'] != null && data['detail'].toString().isNotEmpty) {
        return data['detail'].toString();
      }
      if (data['message'] != null && data['message'].toString().isNotEmpty) {
        final msg = data['message'];
        if (msg is List && msg.isNotEmpty) {
          return msg.first.toString();
        }
        return msg.toString();
      }
      if (data['title'] != null && data['title'].toString().isNotEmpty) {
        return data['title'].toString();
      }
    }

    switch (e.response?.statusCode) {
      case 429:
        return CommonStrings.errorRateLimit;
      case 401:
        return CommonStrings.errorUnauthorized;
      case 404:
        return CommonStrings.errorNotFound;
      default:
        return e.message ?? CommonStrings.errorNetwork;
    }
  }
}
