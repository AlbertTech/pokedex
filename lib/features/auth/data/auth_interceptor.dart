import 'package:dio/dio.dart';
import 'package:pokedex/features/auth/data/datasources/session_storage.dart';
import 'package:pokedex/features/auth/data/models/auth_tokens.dart';

typedef TokenRefresher = Future<AuthTokens> Function(String refreshToken);

/// Adds the access token to every request. On a 401 it refreshes the
/// token once and retries the request.
///
/// If several requests fail at the same time, they share one refresh call
/// instead of each starting their own (which could also invalidate each
/// other's refresh tokens).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._storage,
    required this._refresh,
    required this._retryClient,
  });

  static const _retriedKey = 'auth_retried';

  final SessionStorage _storage;
  final TokenRefresher _refresh;

  /// Sends the retried request. It has no AuthInterceptor, so a retry can
  /// never start another refresh loop.
  final Dio _retryClient;

  /// The refresh that is running right now, shared by every caller.
  Future<AuthTokens?>? _refreshInFlight;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final tokens = await _storage.readTokens();
    if (tokens != null) {
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    if (!isUnauthorized || request.extra[_retriedKey] == true) {
      handler.next(err);
      return;
    }

    final tokens = await (_refreshInFlight ??= _refreshTokens().whenComplete(
      () => _refreshInFlight = null,
    ));
    if (tokens == null) {
      // Refresh failed: the session is over. The original 401 goes back
      // to the repository, which signs the user out.
      handler.next(err);
      return;
    }

    request
      ..headers['Authorization'] = 'Bearer ${tokens.accessToken}'
      ..extra[_retriedKey] = true;
    try {
      handler.resolve(await _retryClient.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<AuthTokens?> _refreshTokens() async {
    final current = await _storage.readTokens();
    if (current == null) return null;
    try {
      final fresh = await _refresh(current.refreshToken);
      await _storage.saveTokens(fresh);
      return fresh;
    } catch (_) {
      await _storage.clear();
      return null;
    }
  }
}
