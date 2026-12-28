import 'package:flutter_test_api/data/dtos/auth_dto.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/data/services/session_manager.dart';
import 'package:flutter_test_api/domain/models/otp_ticket.dart';
import 'package:flutter_test_api/domain/models/session_status.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/domain/repositories/auth_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._api, this._session);

  final ApiClient _api;
  final SessionManager _session;

  @override
  SessionStatus get status => _session.status;

  @override
  Stream<SessionStatus> get statusChanges => _session.statusChanges;

  @override
  Future<void> restore() => _session.restore();

  @override
  Future<Result<void>> login({
    required String phone,
    required String password,
  }) async {
    final result = await _api.post(
      'auth/login',
      (json) => AuthTokensDto(json).toTokens(),
      body: {'phone': phone, 'password': password},
      public: true,
    );
    if (result case Ok(value: final tokens)) await _session.open(tokens);
    return result;
  }

  @override
  Future<Result<OtpTicket>> requestOtp(String phone) => _api.post(
    'auth/phone/otp',
    (json) => OtpTicketDto(json).toEntity(phone),
    body: {'phone': phone},
    public: true,
  );

  @override
  Future<Result<VerifiedCode>> checkPhoneCode({
    required String phone,
    required String code,
  }) => _api.post(
    'auth/phone/check',
    (json) => CodeCheckDto(json).toEntity(phone: phone, code: code),
    body: {'phone': phone, 'code': code},
    public: true,
  );

  @override
  Future<Result<VerifiedCode>> checkActivationCode({
    required String phone,
    required String code,
  }) async {
    final result = await _api.postVoid(
      'auth/activate/check',
      body: {'phone': phone, 'code': code},
      public: true,
    );
    return switch (result) {
      Ok() => .ok(VerifiedCode(phone: phone, code: code, needsFullName: true)),
      Error(:final failure) => .error(failure),
    };
  }

  @override
  Future<Result<void>> verifyPhone({
    required String phone,
    required String code,
    required String password,
    String? fullName,
  }) => _setPassword('auth/phone/verify', phone, code, password, fullName);

  @override
  Future<Result<void>> activate({
    required String phone,
    required String code,
    required String password,
    required String fullName,
  }) => _setPassword('auth/activate', phone, code, password, fullName);

  @override
  Future<void> logout() => _session.close();

  Future<Result<void>> _setPassword(
    String path,
    String phone,
    String code,
    String password,
    String? fullName,
  ) => _api.postVoid(
    path,
    body: {
      'phone': phone,
      'code': code,
      'password': password,
      'fullName': ?fullName,
    },
    public: true,
  );
}
