import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import 'app_exception.dart';

/// Singleton network client wrapper using Dio to manage HTTP requests.
class DioClient {
  DioClient._();
  static final DioClient instance = DioClient._();

  late final Dio _v3 = _build(AppConstants.baseUrlV3);
  late final Dio _v2 = _build(AppConstants.baseUrlV2);

  Dio get v3 => _v3;
  Dio get v2 => _v2;

  Dio _build(String baseUrl) {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout:
          const Duration(milliseconds: AppConstants.connectTimeoutMs),
      receiveTimeout:
          const Duration(milliseconds: AppConstants.receiveTimeoutMs),
      headers: const {'Accept': 'application/json'},
    ));

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(responseBody: false, requestBody: false,
            logPrint: (o) => debugPrint('[DIO] $o')),
      );
    }
    return dio;
  }

  AppException handleError(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const AppException('Request timed out. Please try again.');
        case DioExceptionType.badResponse:
          final code = error.response?.statusCode ?? 0;
          if (code == 404) return AppException('Not found.', statusCode: 404);
          return AppException('Server error ($code).', statusCode: code);
        case DioExceptionType.connectionError:
          return const AppException('No internet connection.');
        default:
          return AppException(error.message ?? 'Unknown error.');
      }
    }
    return AppException(error.toString());
  }
}
