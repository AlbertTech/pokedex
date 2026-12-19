import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:pokedex/features/auth/data/models/auth_tokens.dart';
import 'package:pokedex/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:pokedex/features/auth/domain/entities/auth_user.dart';

import '../../helpers/in_memory_session_storage.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource {}

DioException _status(int statusCode) => DioException(
  requestOptions: RequestOptions(path: 'auth'),
  type: DioExceptionType.badResponse,
  response: Response(
    requestOptions: RequestOptions(path: 'auth'),
    statusCode: statusCode,
  ),
);

void main() {
  late _MockRemote remote;
  late InMemorySessionStorage storage;
  late AuthRepositoryImpl repository;

  const loginJson = {
    'id': 1,
    'username': 'emilys',
    'email': 'emily.johnson@x.dummyjson.com',
    'firstName': 'Emily',
    'lastName': 'Johnson',
    'image': 'https://dummyjson.com/icon/emilys/128',
    'accessToken': 'access-1',
    'refreshToken': 'refresh-1',
  };
  const emily = AuthUser(
    id: 1,
    username: 'emilys',
    firstName: 'Emily',
    lastName: 'Johnson',
    email: 'emily.johnson@x.dummyjson.com',
    imageUrl: 'https://dummyjson.com/icon/emilys/128',
  );

  setUp(() {
    remote = _MockRemote();
    storage = InMemorySessionStorage();
    repository = AuthRepositoryImpl(remote, storage);
  });

  group('signIn', () {
    test('saves the tokens and the user', () async {
      when(
        () => remote.login(username: 'emilys', password: 'emilyspass'),
      ).thenAnswer((_) async => loginJson);

      final result = await repository.signIn(
        username: ' emilys ',
        password: 'emilyspass',
      );

      expect(result, const Right<Failure, AuthUser>(emily));
      expect(
        storage.tokens,
        const AuthTokens(accessToken: 'access-1', refreshToken: 'refresh-1'),
      );
      expect(await repository.savedUser(), emily);
    });

    test('a 400 means wrong username or password', () async {
      when(
        () => remote.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenThrow(_status(400));

      final result = await repository.signIn(
        username: 'emilys',
        password: 'wrong',
      );

      expect(
        result,
        const Left<Failure, AuthUser>(InvalidCredentialsFailure()),
      );
      expect(storage.tokens, isNull);
    });
  });

  test('savedUser is null when signed out', () async {
    expect(await repository.savedUser(), isNull);
  });

  group('refreshProfile', () {
    setUp(() {
      storage
        ..tokens = const AuthTokens(accessToken: 'a', refreshToken: 'r')
        ..user = loginJson;
    });

    test('a 401 after the refresh attempt ends the session', () async {
      when(() => remote.me()).thenThrow(_status(401));

      final result = await repository.refreshProfile();

      expect(result, const Left<Failure, AuthUser>(SessionExpiredFailure()));
      expect(storage.tokens, isNull);
      expect(await repository.savedUser(), isNull);
    });

    test('offline keeps the session', () async {
      when(() => remote.me()).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: 'auth/me'),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repository.refreshProfile();

      expect(result, const Left<Failure, AuthUser>(NetworkFailure()));
      expect(await repository.savedUser(), emily);
    });
  });
}
