import 'package:flutter_test_api/domain/models/otp_ticket.dart';
import 'package:flutter_test_api/domain/models/session_status.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract interface class AuthRepository {
  SessionStatus get status;

  Stream<SessionStatus> get statusChanges;

  Future<void> restore();

  Future<Result<void>> login({required String phone, required String password});

  Future<Result<OtpTicket>> requestOtp(String phone);

  Future<Result<VerifiedCode>> checkPhoneCode({
    required String phone,
    required String code,
  });

  Future<Result<VerifiedCode>> checkActivationCode({
    required String phone,
    required String code,
  });

  Future<Result<void>> verifyPhone({
    required String phone,
    required String code,
    required String password,
    String? fullName,
  });

  Future<Result<void>> activate({
    required String phone,
    required String code,
    required String password,
    required String fullName,
  });

  Future<void> logout();
}
