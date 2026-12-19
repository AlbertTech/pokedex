import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/auth/domain/entities/auth_user.dart';
import 'package:pokedex/features/auth/domain/repositories/auth_repository.dart';

part 'auth_state.dart';

/// App-wide sign-in state. Signing in is optional: the Pokédex works
/// without an account.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  /// On app start: show the saved user at once, then check the session
  /// with the server in the background.
  Future<void> restore() async {
    final user = await _repository.savedUser();
    if (user == null || isClosed) return;

    emit(AuthState(status: AuthStatus.signedIn, user: user));
    await refreshProfile();
  }

  Future<void> refreshProfile() async {
    final result = await _repository.refreshProfile();
    if (isClosed) return;

    result.fold((failure) {
      if (failure is SessionExpiredFailure) {
        emit(AuthState(failure: failure));
      }
      // Offline or a server error: stay signed in with the saved user.
    }, (user) => emit(AuthState(status: AuthStatus.signedIn, user: user)));
  }

  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    if (state.status == AuthStatus.signingIn) return;

    emit(const AuthState(status: AuthStatus.signingIn));
    final result = await _repository.signIn(
      username: username,
      password: password,
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(AuthState(failure: failure)),
      (user) => emit(AuthState(status: AuthStatus.signedIn, user: user)),
    );
  }

  Future<void> signOut() async {
    await _repository.signOut();
    emit(const AuthState());
  }
}
