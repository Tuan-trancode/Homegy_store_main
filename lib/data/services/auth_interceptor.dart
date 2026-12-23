import 'package:dio/dio.dart';
import 'package:flutter_test_api/data/services/session_manager.dart';
import 'package:uuid/uuid.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio, this._session);

  static const publicKey = 'public';
  static const _epochKey = 'epoch';
  static const _retriedKey = 'retried';
  static const _authorizationHeader = 'Authorization';
  static const _scheme = 'Bearer ';
  static const _writeMethods = {'POST', 'PUT', 'PATCH', 'DELETE'};

  final Dio _dio;
  final SessionManager _session;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[publicKey] == true) return handler.next(options);
    final epoch = options.extra.putIfAbsent(_epochKey, () => _session.epoch);
    if (epoch != _session.epoch) {
      return handler.reject(
        DioException.requestCancelled(requestOptions: options, reason: null),
      );
    }
    if (_session.accessToken case final token?) {
      options.headers[_authorizationHeader] = '$_scheme$token';
    }
    if (_writeMethods.contains(options.method)) {
      options.headers.putIfAbsent('Idempotency-Key', const Uuid().v4);
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        options.extra[publicKey] == true ||
        options.extra[_retriedKey] == true ||
        options.extra[_epochKey] != _session.epoch) {
      return handler.next(err);
    }
    final authorization = options.headers[_authorizationHeader] as String?;
    final usedToken = authorization?.substring(_scheme.length);
    switch (await _session.refresh(usedToken)) {
      case .refreshed:
        options.extra[_retriedKey] = true;
        try {
          handler.resolve(await _dio.fetch<dynamic>(options));
        } on DioException catch (error) {
          handler.next(error);
        }
      case .expired:
        handler.next(err);
      case .unavailable:
        handler.next(
          DioException.connectionError(
            requestOptions: options,
            reason: 'refresh unavailable',
          ),
        );
    }
  }
}
