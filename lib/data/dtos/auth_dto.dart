import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/domain/models/otp_ticket.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';

typedef AuthTokens = ({String accessToken, String refreshToken});

extension type AuthTokensDto(Json json) {
  AuthTokensDto.fromTokens(AuthTokens tokens)
    : json = {
        'accessToken': tokens.accessToken,
        'refreshToken': tokens.refreshToken,
      };

  AuthTokens toTokens() => (
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
  );
}

extension type OtpTicketDto(Json json) {
  OtpTicket toEntity(String phone) => OtpTicket(
    phone: phone,
    resendAfter: Duration(seconds: json['resendAfterSeconds'] as int),
  );
}

extension type CodeCheckDto(Json json) {
  VerifiedCode toEntity({required String phone, required String code}) =>
      VerifiedCode(
        phone: phone,
        code: code,
        needsFullName: json['needsFullName'] as bool,
      );
}
