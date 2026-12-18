class AuthTokenModel {
  final String tokenType;
  final String accessToken;
  final int expiresIn;
  final String refreshToken;

  const AuthTokenModel({
    required this.tokenType,
    required this.accessToken,
    required this.expiresIn,
    required this.refreshToken,
  });

  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawExpiresIn = payload['expiresIn'] ?? payload['expires_in'];
    int parsedExpiresIn = 0;
    if (rawExpiresIn is int) {
      parsedExpiresIn = rawExpiresIn;
    } else if (rawExpiresIn is num) {
      parsedExpiresIn = rawExpiresIn.toInt();
    } else if (rawExpiresIn is String) {
      parsedExpiresIn = int.tryParse(rawExpiresIn) ?? 0;
    }

    return AuthTokenModel(
      tokenType: (payload['tokenType'] ?? payload['token_type'] ?? 'Bearer')
          .toString(),
      accessToken: (payload['accessToken'] ?? payload['access_token'] ?? '')
          .toString(),
      expiresIn: parsedExpiresIn,
      refreshToken: (payload['refreshToken'] ?? payload['refresh_token'] ?? '')
          .toString(),
    );
  }
}
