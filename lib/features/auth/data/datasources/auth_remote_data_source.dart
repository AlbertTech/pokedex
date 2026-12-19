import 'package:dio/dio.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/features/auth/data/models/auth_tokens.dart';

/// Asks the server for a new token pair. A top-level function so the
/// interceptor can use it without depending on the whole data source.
Future<AuthTokens> requestTokenRefresh(Dio dio, String refreshToken) async {
  final response = await dio.post<JsonMap>(
    'auth/refresh',
    data: {
      'refreshToken': refreshToken,
      'expiresInMins': ApiConstants.accessTokenMinutes,
    },
  );
  return AuthTokens.fromJson(response.data!);
}

abstract interface class AuthRemoteDataSource {
  /// The response holds the tokens and the user's profile.
  Future<JsonMap> login({required String username, required String password});

  /// The signed-in user's profile. Needs a valid access token.
  Future<JsonMap> me();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl({
    required this._publicClient,
    required this._authClient,
  });

  /// No auth interceptor: login doesn't need a token.
  final Dio _publicClient;

  /// Adds the token and refreshes it on a 401.
  final Dio _authClient;

  @override
  Future<JsonMap> login({
    required String username,
    required String password,
  }) async {
    final response = await _publicClient.post<JsonMap>(
      'auth/login',
      data: {
        'username': username,
        'password': password,
        'expiresInMins': ApiConstants.accessTokenMinutes,
      },
    );
    return response.data!;
  }

  @override
  Future<JsonMap> me() async {
    final response = await _authClient.get<JsonMap>('auth/me');
    return response.data!;
  }
}
