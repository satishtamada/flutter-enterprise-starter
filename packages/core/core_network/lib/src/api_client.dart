import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({this.statusCode, this.isCancellation = false});

  final int? statusCode;
  final bool isCancellation;
}

class ApiClient {
  ApiClient({required String baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          headers: const {'Content-Type': 'application/json'},
        ),
      );

  final Dio _dio;

  Future<Map<String, Object?>> postJson(
    String path, {
    required Map<String, Object?> body,
  }) async {
    try {
      final response = await _dio.post<Object?>(path, data: body);
      return _asJsonObject(response.data);
    } on DioException catch (error) {
      throw ApiException(
        statusCode: error.response?.statusCode,
        isCancellation: error.type == DioExceptionType.cancel,
      );
    }
  }

  Future<Map<String, Object?>> getJson(
    String path, {
    String? bearerToken,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        path,
        options: Options(
          headers: bearerToken == null
              ? null
              : {'Authorization': 'Bearer $bearerToken'},
        ),
      );
      return _asJsonObject(response.data);
    } on DioException catch (error) {
      throw ApiException(
        statusCode: error.response?.statusCode,
        isCancellation: error.type == DioExceptionType.cancel,
      );
    }
  }

  Map<String, Object?> _asJsonObject(Object? value) {
    if (value is! Map) {
      throw const ApiException();
    }
    return Map<String, Object?>.from(value);
  }
}
