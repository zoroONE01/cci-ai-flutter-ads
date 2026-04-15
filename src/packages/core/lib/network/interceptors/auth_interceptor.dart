import 'package:dio/dio.dart';

/// Interceptor for adding authentication headers
class AuthInterceptor extends Interceptor {
  String? _token;

  /// Set authentication token
  void setToken(String? token) {
    _token = token;
  }

  /// Clear authentication token
  void clearToken() {
    _token = null;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_token != null && _token!.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $_token';
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle token expiration or unauthorized access
    if (err.response?.statusCode == 401) {
      // Token might be expired, clear it
      clearToken();
    }
    super.onError(err, handler);
  }
}
