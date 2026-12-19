import 'package:equatable/equatable.dart';

/// What repositories return on the Left side of `Either<Failure, T>`.
/// The UI only ever sees these, never a raw DioException.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Not found.']);
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Sign-in was refused: wrong username or password.
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure([
    super.message = 'Wrong username or password.',
  ]);
}

/// The session ended and could not be refreshed; the user must sign in again.
final class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure([
    super.message = 'Your session ended. Please sign in again.',
  ]);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong.']);
}
