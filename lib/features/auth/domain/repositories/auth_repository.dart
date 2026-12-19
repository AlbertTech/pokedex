import 'package:fpdart/fpdart.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/auth/domain/entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, AuthUser>> signIn({
    required String username,
    required String password,
  });

  /// The user saved on the device, without a network call. Null when
  /// signed out.
  Future<AuthUser?> savedUser();

  /// Loads the profile from the server, refreshing the token if needed.
  /// [SessionExpiredFailure] means the user was signed out.
  Future<Either<Failure, AuthUser>> refreshProfile();

  Future<void> signOut();
}
