import 'app_exception.dart';

/// Exception for storage-related errors
class StorageException extends AppException {
  const StorageException({
    required super.message,
    super.code,
    super.originalException,
    super.stackTrace,
  });

  factory StorageException.securityError() {
    return const StorageException(
      message: 'Security error accessing secure storage',
      code: 'SECURITY_ERROR',
    );
  }

  @override
  String toString() {
    return 'StorageException(message: $message, code: $code)';
  }
}
