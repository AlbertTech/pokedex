import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

abstract final class DioClient {
  static Dio create({required String baseUrl}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    // Log requests in debug builds only; release builds stay quiet.
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(logPrint: (object) => debugPrint(object.toString())),
      );
    }
    return dio;
  }
}
