import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test_api/data/dtos/auth_dto.dart';
import 'package:flutter_test_api/data/dtos/json.dart';

class SessionStorage {
  const SessionStorage(this._storage);

  static const _key = 'session';

  final FlutterSecureStorage _storage;

  Future<AuthTokens?> read() async {
    final raw = await _storage.read(key: _key);
    return raw == null
        ? null
        : AuthTokensDto(jsonDecode(raw) as Json).toTokens();
  }

  Future<void> write(AuthTokens tokens) => _storage.write(
    key: _key,
    value: jsonEncode(AuthTokensDto.fromTokens(tokens)),
  );

  Future<void> clear() => _storage.delete(key: _key);
}
