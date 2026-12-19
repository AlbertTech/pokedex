import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/features/auth/domain/entities/auth_user.dart';
import 'package:pokedex/features/auth/domain/repositories/auth_repository.dart';
import 'package:pokedex/features/auth/presentation/cubit/auth_cubit.dart';

class _MockRepository extends Mock implements AuthRepository {}

void main() {
  late _MockRepository repository;

  const emily = AuthUser(
    id: 1,
    username: 'emilys',
    firstName: 'Emily',
    lastName: 'Johnson',
    email: 'emily@example.com',
    imageUrl: '',
  );
  const renamed = AuthUser(
    id: 1,
    username: 'emilys',
    firstName: 'Em',
    lastName: 'Johnson',
    email: 'emily@example.com',
    imageUrl: '',
  );

  setUp(() => repository = _MockRepository());

  group('restore', () {
    blocTest<AuthCubit, AuthState>(
      'shows the saved user, then the fresh profile',
      setUp: () {
        when(() => repository.savedUser()).thenAnswer((_) async => emily);
        when(
          () => repository.refreshProfile(),
        ).thenAnswer((_) async => const Right(renamed));
      },
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.restore(),
      expect: () => const [
        AuthState(status: AuthStatus.signedIn, user: emily),
        AuthState(status: AuthStatus.signedIn, user: renamed),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'stays signed in with the saved user when offline',
      setUp: () {
        when(() => repository.savedUser()).thenAnswer((_) async => emily);
        when(
          () => repository.refreshProfile(),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.restore(),
      expect: () => const [AuthState(status: AuthStatus.signedIn, user: emily)],
    );

    blocTest<AuthCubit, AuthState>(
      'signs out when the session has ended',
      setUp: () {
        when(() => repository.savedUser()).thenAnswer((_) async => emily);
        when(
          () => repository.refreshProfile(),
        ).thenAnswer((_) async => const Left(SessionExpiredFailure()));
      },
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.restore(),
      expect: () => const [
        AuthState(status: AuthStatus.signedIn, user: emily),
        AuthState(failure: SessionExpiredFailure()),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'does nothing when nobody is signed in',
      setUp: () =>
          when(() => repository.savedUser()).thenAnswer((_) async => null),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.restore(),
      expect: () => const <AuthState>[],
      verify: (_) => verifyNever(() => repository.refreshProfile()),
    );
  });

  group('signIn', () {
    blocTest<AuthCubit, AuthState>(
      'signs in',
      setUp: () => when(
        () => repository.signIn(username: 'emilys', password: 'emilyspass'),
      ).thenAnswer((_) async => const Right(emily)),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.signIn(username: 'emilys', password: 'emilyspass'),
      expect: () => const [
        AuthState(status: AuthStatus.signingIn),
        AuthState(status: AuthStatus.signedIn, user: emily),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'reports a wrong password',
      setUp: () => when(
        () => repository.signIn(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Left(InvalidCredentialsFailure())),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.signIn(username: 'emilys', password: 'nope'),
      expect: () => const [
        AuthState(status: AuthStatus.signingIn),
        AuthState(failure: InvalidCredentialsFailure()),
      ],
    );
  });

  blocTest<AuthCubit, AuthState>(
    'signOut clears the session',
    setUp: () => when(() => repository.signOut()).thenAnswer((_) async {}),
    build: () => AuthCubit(repository),
    seed: () => const AuthState(status: AuthStatus.signedIn, user: emily),
    act: (cubit) => cubit.signOut(),
    expect: () => const [AuthState()],
  );
}
