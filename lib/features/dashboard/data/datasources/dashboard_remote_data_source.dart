import 'package:dio/dio.dart';

abstract interface class DashboardRemoteDataSource {
  /// How many Pokemon (forms included) have [type].
  Future<int> fetchTypeSize(String type);
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  const DashboardRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<int> fetchTypeSize(String type) async {
    final response = await _dio.get<Map<String, dynamic>>('type/$type');
    return (response.data!['pokemon'] as List<dynamic>).length;
  }
}
