import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:pokedex/core/constants/api_constants.dart';
import 'package:pokedex/core/network/dio_client.dart';
import 'package:pokedex/features/auth/data/auth_interceptor.dart';
import 'package:pokedex/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:pokedex/features/auth/data/datasources/session_storage.dart';
import 'package:pokedex/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:pokedex/features/auth/domain/repositories/auth_repository.dart';
import 'package:pokedex/features/auth/presentation/cubit/auth_cubit.dart';

void registerAuthDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<SessionStorage>(
      () => const SecureSessionStorage(FlutterSecureStorage()),
    )
    ..registerLazySingleton<AuthRemoteDataSource>(() {
      // Two clients: login, refresh and retries go through the plain one,
      // so they can never trigger the interceptor themselves.
      final publicClient = DioClient.create(baseUrl: ApiConstants.authBaseUrl);
      final authClient = DioClient.create(baseUrl: ApiConstants.authBaseUrl)
        ..interceptors.add(
          AuthInterceptor(
            storage: sl(),
            refresh: (token) => requestTokenRefresh(publicClient, token),
            retryClient: publicClient,
          ),
        );
      return AuthRemoteDataSourceImpl(
        publicClient: publicClient,
        authClient: authClient,
      );
    })
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl()),
    )
    // Factory, but the app creates it once at the root and shares it.
    ..registerFactory(() => AuthCubit(sl()));
}
