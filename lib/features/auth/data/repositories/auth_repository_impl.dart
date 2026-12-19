import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/error/dio_error_mapper.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:pokedex/features/auth/data/datasources/session_storage.dart';
import 'package:pokedex/features/auth/data/models/auth_tokens.dart';
import 'package:pokedex/features/auth/data/models/auth_user_model.dart';
import 'package:pokedex/features/auth/domain/entities/auth_user.dart';
import 'package:pokedex/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._storage);

  final AuthRemoteDataSource _remote;
  final SessionStorage _storage;

  @override
  Future<Either<Failure, AuthUser>> signIn({
    required String username,
    required String password,
  }) async {
    try {
      final json = await _remote.login(
        username: username.trim(),
        password: password,
      );
      await _storage.saveTokens(AuthTokens.fromJson(json));
      await _storage.saveUser(json);
      return Right(AuthUserModel.fromJson(json));
    } on DioException catch (exception) {
      final status = exception.response?.statusCode;
      if (status == 400 || status == 401) {
        return const Left(InvalidCredentialsFailure());
      }
      return Left(mapDioException(exception));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<AuthUser?> savedUser() async {
    try {
      final tokens = await _storage.readTokens();
      final json = await _storage.readUser();
      if (tokens == null || json == null) return null;
      return AuthUserModel.fromJson(json);
    } catch (_) {
      // Unreadable storage (for example after restoring a backup on a new
      // phone, where the Keystore keys don't exist): start signed out.
      await signOut();
      return null;
    }
  }

  @override
  Future<Either<Failure, AuthUser>> refreshProfile() async {
    try {
      final json = await _remote.me();
      await _storage.saveUser(json);
      return Right(AuthUserModel.fromJson(json));
    } on DioException catch (exception) {
      // Still 401 after the interceptor tried to refresh: signed out.
      if (exception.response?.statusCode == 401) {
        await _storage.clear();
        return const Left(SessionExpiredFailure());
      }
      return Left(mapDioException(exception));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<void> signOut() => _storage.clear();
}
