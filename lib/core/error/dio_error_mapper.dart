import 'package:dio/dio.dart';
import 'package:pokedex/core/error/failures.dart';

const _networkErrorTypes = {
  DioExceptionType.connectionTimeout,
  DioExceptionType.sendTimeout,
  DioExceptionType.receiveTimeout,
  DioExceptionType.connectionError,
};

/// Turns a Dio error into a Failure the UI can show.
Failure mapDioException(DioException exception) {
  if (_networkErrorTypes.contains(exception.type)) {
    return const NetworkFailure();
  }
  if (exception.type == DioExceptionType.badResponse) {
    final statusCode = exception.response?.statusCode;
    if (statusCode == 404) return const NotFoundFailure();
    return ServerFailure(
      'Server error (${statusCode ?? 'unknown'}).',
      statusCode: statusCode,
    );
  }
  return const UnknownFailure();
}
