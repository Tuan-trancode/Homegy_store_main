import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const String _tokenTypeKey = 'tokenType';
  static const String _accessTokenKey = 'accessToken';
  static const String _expiresInKey = 'expiresIn';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _savedPhoneKey = 'saved_phone';

  static Future<void> saveToken({
    required String accessToken,
    required String refreshToken,
    required int expiresIn,
    required String tokenType,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_tokenTypeKey, tokenType);
    await prefs.setInt(_expiresInKey, expiresIn);
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  static Future<void> savePhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_savedPhoneKey, phone);
  }

  static Future<String?> getSavedPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_savedPhoneKey);
  }

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  static Future<String?> getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString(_accessTokenKey);
    final tokenType = prefs.getString(_tokenTypeKey) ?? 'Bearer';
    if (accessToken == null || accessToken.isEmpty) {
      return null;
    }
    return '$tokenType $accessToken';
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_tokenTypeKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_expiresInKey);
  }
}
