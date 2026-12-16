import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/error/dio_error_mapper.dart';
import 'package:pokedex/core/error/failures.dart';

void main() {
  final options = RequestOptions(path: '/pokemon');

  DioException error(DioExceptionType type, {int? statusCode}) => DioException(
    requestOptions: options,
    type: type,
    response: statusCode == null
        ? null
        : Response<void>(requestOptions: options, statusCode: statusCode),
  );

  group('mapDioException', () {
    test('timeouts and connection errors become NetworkFailure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(mapDioException(error(type)), isA<NetworkFailure>());
      }
    });

    test('404 becomes NotFoundFailure', () {
      expect(
        mapDioException(error(DioExceptionType.badResponse, statusCode: 404)),
        isA<NotFoundFailure>(),
      );
    });

    test('other bad responses become ServerFailure with the status code', () {
      final failure = mapDioException(
        error(DioExceptionType.badResponse, statusCode: 500),
      );
      expect(
        failure,
        const ServerFailure('Server error (500).', statusCode: 500),
      );
    });

    test('anything else becomes UnknownFailure', () {
      expect(
        mapDioException(error(DioExceptionType.cancel)),
        isA<UnknownFailure>(),
      );
    });
  });
}
