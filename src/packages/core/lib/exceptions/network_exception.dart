import 'app_exception.dart';

/// Exception for network-related errors
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.originalException,
    super.stackTrace,
  });

  factory NetworkException.noConnection() {
    return const NetworkException(
      message: 'No internet connection',
      code: 'NO_CONNECTION',
    );
  }

  factory NetworkException.timeout() {
    return const NetworkException(
      message: 'Request timeout',
      code: 'TIMEOUT',
    );
  }

  factory NetworkException.serverError({
    String? message,
    int? statusCode,
  }) {
    return NetworkException(
      message: message ?? 'Server error occurred',
      code: 'SERVER_ERROR_${statusCode ?? 500}',
    );
  }

  factory NetworkException.unauthorized() {
    return const NetworkException(
      message: 'Unauthorized access',
      code: 'UNAUTHORIZED',
    );
  }

  factory NetworkException.forbidden() {
    return const NetworkException(
      message: 'Access forbidden',
      code: 'FORBIDDEN',
    );
  }

  factory NetworkException.notFound() {
    return const NetworkException(
      message: 'Resource not found',
      code: 'NOT_FOUND',
    );
  }

  factory NetworkException.badRequest({String? message}) {
    return NetworkException(
      message: message ?? 'Bad request',
      code: 'BAD_REQUEST',
    );
  }

  @override
  String toString() {
    return 'NetworkException(message: $message, code: $code)';
  }
}
