class OtpResponseModel {
  final int expiresInSeconds;
  final int resendAfterSeconds;

  const OtpResponseModel({
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
  });

  factory OtpResponseModel.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final expires = (payload['expiresInSeconds'] as num?)?.toInt() ?? 300;
    final resend = (payload['resendAfterSeconds'] as num?)?.toInt() ?? 60;

    return OtpResponseModel(
      expiresInSeconds: expires,
      resendAfterSeconds: resend > 0 ? resend : 60,
    );
  }
}
