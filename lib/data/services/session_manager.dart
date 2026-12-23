import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test_api/data/dtos/auth_dto.dart';
import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/services/session_storage.dart';
import 'package:flutter_test_api/domain/models/session_status.dart';

enum RefreshOutcome { refreshed, expired, unavailable }

class SessionManager {
  SessionManager(this._dio, this._storage);

  final Dio _dio;
  final SessionStorage _storage;
  final _changes = StreamController<SessionStatus>.broadcast(sync: true);

  SessionStatus _status = .unknown;
  AuthTokens? _tokens;
  int _epoch = 0;
  Future<RefreshOutcome>? _inFlight;

  SessionStatus get status => _status;

  Stream<SessionStatus> get statusChanges => _changes.stream;

  String? get accessToken => _tokens?.accessToken;

  int get epoch => _epoch;

  Future<void> restore() async {
    try {
      _tokens = await _storage.read();
    } on Object {
      await _ignoringErrors(_storage.clear);
    }
    _emit(_tokens == null ? .signedOut : .signedIn);
  }

  Future<void> open(AuthTokens tokens) async {
    _tokens = tokens;
    _epoch++;
    await _ignoringErrors(() => _storage.write(tokens));
    _emit(.signedIn);
  }

  Future<void> close() async {
    await _inFlight;
    final tokens = _tokens;
    if (tokens == null) return;
    await _end();
    unawaited(
      _ignoringErrors(
        () => _dio.post<void>(
          'auth/logout',
          data: {'refreshToken': tokens.refreshToken},
        ),
      ),
    );
  }

  Future<RefreshOutcome> refresh(String? staleToken) async {
    final tokens = _tokens;
    if (tokens == null) return .expired;
    if (staleToken != tokens.accessToken) return .refreshed;
    return _inFlight ??= _rotate(
      tokens.refreshToken,
    ).whenComplete(() => _inFlight = null);
  }

  Future<RefreshOutcome> _rotate(String refreshToken) async {
    final AuthTokens tokens;
    try {
      final response = await _dio.post<Json>(
        'auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      tokens = AuthTokensDto(response.data!).toTokens();
    } on DioException catch (error) {
      if (error.response?.statusCode != 401) return .unavailable;
      await _end();
      return .expired;
    } on TypeError {
      return .unavailable;
    }
    _tokens = tokens;
    await _ignoringErrors(() => _storage.write(tokens));
    return .refreshed;
  }

  Future<void> _end() async {
    _tokens = null;
    _epoch++;
    await _ignoringErrors(_storage.clear);
    _emit(.signedOut);
  }

  void _emit(SessionStatus status) {
    _status = status;
    _changes.add(status);
  }

  static Future<void> _ignoringErrors(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      return;
    }
  }
}
