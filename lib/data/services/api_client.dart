import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/services/auth_interceptor.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/utils/result.dart';

class ApiClient {
  ApiClient(this._dio);

  static const _invalidData = AppFailure(
    .server,
    'Dữ liệu máy chủ không hợp lệ',
  );
  static const _unknownMessage = 'Có lỗi xảy ra, vui lòng thử lại.';

  final Dio _dio;
  final _denials = StreamController<void>.broadcast(sync: true);

  Stream<void> get denials => _denials.stream;

  Future<Result<T>> get<T>(
    String path,
    T Function(Json json) decode, {
    Json? query,
    bool public = false,
  }) => _send(
    'GET',
    path,
    (data) => decode(data as Json),
    query: query,
    public: public,
  );

  Future<Result<T>> post<T>(
    String path,
    T Function(Json json) decode, {
    Object? body,
    bool public = false,
  }) => _send(
    'POST',
    path,
    (data) => decode(data as Json),
    body: body,
    public: public,
  );

  Future<Result<void>> postVoid(
    String path, {
    Object? body,
    bool public = false,
  }) => _send('POST', path, (_) {}, body: body, public: public);

  Future<Result<void>> putVoid(String path, {Object? body}) =>
      _send('PUT', path, (_) {}, body: body);

  Future<Result<T>> _send<T>(
    String method,
    String path,
    T Function(Object? data) decode, {
    Json? query,
    Object? body,
    bool public = false,
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          extra: {AuthInterceptor.publicKey: public},
        ),
      );
      return .ok(decode(response.data));
    } on DioException catch (error) {
      final failure = _failureOf(error);
      if (failure.kind == .forbidden || failure.code == 'org-not-found') {
        _denials.add(null);
      }
      return .error(failure);
    } on FormatException {
      return const .error(_invalidData);
    } on TypeError {
      return const .error(_invalidData);
    }
  }

  static AppFailure _failureOf(DioException error) => switch (error.type) {
    .connectionTimeout ||
    .sendTimeout ||
    .receiveTimeout ||
    .connectionError => const AppFailure(
      .network,
      'Không thể kết nối đến máy chủ. Kiểm tra mạng rồi thử lại.',
    ),
    _ => _problemOf(error.response),
  };

  static AppFailure _problemOf(Response<dynamic>? response) {
    final kind = switch (response?.statusCode) {
      401 => FailureKind.unauthorized,
      403 => FailureKind.forbidden,
      404 => FailureKind.notFound,
      409 => FailureKind.conflict,
      400 || 422 => FailureKind.validation,
      _ => FailureKind.server,
    };
    final data = response?.data;
    if (data is! Json) return AppFailure(kind, _unknownMessage);
    final message = switch (data) {
      {'errors': [{'message': final String message}, ...]} => message,
      {'title': final String title, 'detail': final String detail} =>
        '$title\n$detail',
      {'title': final String title} => title,
      _ => _unknownMessage,
    };
    return AppFailure(
      kind,
      message,
      code: switch (data['code']) {
        final String code => code,
        _ => null,
      },
    );
  }
}
