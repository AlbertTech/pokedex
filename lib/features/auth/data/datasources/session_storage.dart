import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/features/auth/data/models/auth_tokens.dart';

/// Where the signed-in session lives on the device.
abstract interface class SessionStorage {
  Future<AuthTokens?> readTokens();

  Future<void> saveTokens(AuthTokens tokens);

  Future<JsonMap?> readUser();

  Future<void> saveUser(JsonMap user);

  Future<void> clear();
}

/// Tokens go in the Android Keystore / iOS Keychain, never in plain
/// storage like Hive or SharedPreferences.
class SecureSessionStorage implements SessionStorage {
  const SecureSessionStorage(this._storage);

  static const _accessKey = 'auth_access_token';
  static const _refreshKey = 'auth_refresh_token';
  static const _userKey = 'auth_user';

  final FlutterSecureStorage _storage;

  @override
  Future<AuthTokens?> readTokens() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    if (access == null || refresh == null) return null;
    return AuthTokens(accessToken: access, refreshToken: refresh);
  }

  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    await _storage.write(key: _accessKey, value: tokens.accessToken);
    await _storage.write(key: _refreshKey, value: tokens.refreshToken);
  }

  @override
  Future<JsonMap?> readUser() async {
    final raw = await _storage.read(key: _userKey);
    return raw == null ? null : jsonDecode(raw) as JsonMap;
  }

  @override
  Future<void> saveUser(JsonMap user) =>
      _storage.write(key: _userKey, value: jsonEncode(user));

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _userKey);
  }
}
