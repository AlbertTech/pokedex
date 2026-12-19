import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/features/auth/data/auth_interceptor.dart';
import 'package:pokedex/features/auth/data/models/auth_tokens.dart';

import '../../helpers/in_memory_session_storage.dart';

/// A fake server: only 'Bearer new-access' is accepted, anything else
/// gets a 401.
class _FakeServer implements HttpClientAdapter {
  final authorizations = <String?>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final authorization = options.headers['Authorization'] as String?;
    authorizations.add(authorization);
    final ok = authorization == 'Bearer new-access';
    return ResponseBody.fromString(
      jsonEncode(ok ? {'ok': true} : {'message': 'Token Expired!'}),
      ok ? 200 : 401,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const oldTokens = AuthTokens(accessToken: 'old-access', refreshToken: 'r1');
  const newTokens = AuthTokens(accessToken: 'new-access', refreshToken: 'r2');

  late _FakeServer server;
  late InMemorySessionStorage storage;
  late int refreshCalls;

  Dio clientWith(TokenRefresher refresh) {
    Dio create() =>
        Dio(BaseOptions(baseUrl: 'https://example.com/'))
          ..httpClientAdapter = server;

    return create()
      ..interceptors.add(
        AuthInterceptor(
          storage: storage,
          refresh: refresh,
          retryClient: create(),
        ),
      );
  }

  Future<AuthTokens> slowRefresh(String token) async {
    refreshCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return newTokens;
  }

  setUp(() {
    server = _FakeServer();
    storage = InMemorySessionStorage()..tokens = oldTokens;
    refreshCalls = 0;
  });

  test('adds the access token to requests', () async {
    storage.tokens = newTokens;

    final response = await clientWith(slowRefresh).get<JsonMap>('me');

    expect(response.statusCode, 200);
    expect(server.authorizations, ['Bearer new-access']);
    expect(refreshCalls, 0);
  });

  test('on a 401, refreshes once, saves the tokens and retries', () async {
    final response = await clientWith(slowRefresh).get<JsonMap>('me');

    expect(response.statusCode, 200);
    expect(refreshCalls, 1);
    expect(storage.tokens, newTokens);
    expect(server.authorizations, ['Bearer old-access', 'Bearer new-access']);
  });

  test('requests that fail together share one refresh', () async {
    final client = clientWith(slowRefresh);

    final responses = await Future.wait([
      client.get<JsonMap>('me'),
      client.get<JsonMap>('carts'),
      client.get<JsonMap>('posts'),
    ]);

    expect(responses.map((response) => response.statusCode), [200, 200, 200]);
    expect(refreshCalls, 1);
  });

  test(
    'when the refresh fails, clears the session and keeps the 401',
    () async {
      final client = clientWith((_) async {
        refreshCalls++;
        throw DioException(
          requestOptions: RequestOptions(path: 'auth/refresh'),
        );
      });

      await expectLater(
        client.get<JsonMap>('me'),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'status',
            401,
          ),
        ),
      );
      expect(refreshCalls, 1);
      expect(storage.tokens, isNull);
    },
  );
}
