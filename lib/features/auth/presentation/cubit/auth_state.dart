part of 'auth_cubit.dart';

enum AuthStatus { signedOut, signingIn, signedIn }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.signedOut,
    this.user,
    this.failure,
  });

  final AuthStatus status;
  final AuthUser? user;

  /// Why the last sign-in failed, or why the session ended.
  final Failure? failure;

  @override
  List<Object?> get props => [status, user, failure];
}
