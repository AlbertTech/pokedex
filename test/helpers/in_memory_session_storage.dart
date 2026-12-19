import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/features/auth/data/datasources/session_storage.dart';
import 'package:pokedex/features/auth/data/models/auth_tokens.dart';

/// SessionStorage for tests: the secure storage plugin isn't available
/// in unit tests.
class InMemorySessionStorage implements SessionStorage {
  AuthTokens? tokens;
  JsonMap? user;

  @override
  Future<AuthTokens?> readTokens() async => tokens;

  @override
  Future<void> saveTokens(AuthTokens value) async {
    tokens = value;
  }

  @override
  Future<JsonMap?> readUser() async => user;

  @override
  Future<void> saveUser(JsonMap value) async {
    user = value;
  }

  @override
  Future<void> clear() async {
    tokens = null;
    user = null;
  }
}
