import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor for logging HTTP requests and responses
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('┌─────────────────────────────────────────────────────');
      debugPrint('│ 📤 REQUEST');
      debugPrint('│ Method: ${options.method}');
      debugPrint('│ URL: ${options.uri}');
      debugPrint('│ Headers: ${options.headers}');
      if (options.queryParameters.isNotEmpty) {
        debugPrint('│ Query Parameters: ${options.queryParameters}');
      }
      if (options.data != null) {
        debugPrint('│ Body: ${options.data}');
      }
      debugPrint('└─────────────────────────────────────────────────────');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('┌─────────────────────────────────────────────────────');
      debugPrint('│ 📥 RESPONSE');
      debugPrint('│ Status Code: ${response.statusCode}');
      debugPrint('│ URL: ${response.requestOptions.uri}');
      debugPrint('│ Headers: ${response.headers}');
      debugPrint('│ Data: ${response.data}');
      debugPrint('└─────────────────────────────────────────────────────');
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('┌─────────────────────────────────────────────────────');
      debugPrint('│ 🚨 ERROR');
      debugPrint('│ URL: ${err.requestOptions.uri}');
      debugPrint('│ Message: ${err.message}');
      debugPrint('│ Type: ${err.type}');
      if (err.response != null) {
        debugPrint('│ Status Code: ${err.response?.statusCode}');
        debugPrint('│ Data: ${err.response?.data}');
      }
      debugPrint('└─────────────────────────────────────────────────────');
    }
    super.onError(err, handler);
  }
}
