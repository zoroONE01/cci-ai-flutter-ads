import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor for handling errors
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('🚨 Error: ${err.message}');
      debugPrint('🚨 Status Code: ${err.response?.statusCode}');
      debugPrint('🚨 Error Type: ${err.type}');
      if (err.response?.data != null) {
        debugPrint('🚨 Error Data: ${err.response?.data}');
      }
    }
    super.onError(err, handler);
  }
}
