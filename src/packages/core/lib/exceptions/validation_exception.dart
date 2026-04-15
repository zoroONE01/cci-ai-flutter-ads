import 'app_exception.dart';

/// Exception for validation errors
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException({
    required super.message,
    super.code,
    this.fieldErrors,
    super.originalException,
    super.stackTrace,
  });

  factory ValidationException.field({
    required String field,
    required String message,
  }) {
    return ValidationException(
      message: message,
      code: 'VALIDATION_ERROR',
      fieldErrors: {field: message},
    );
  }

  factory ValidationException.multipleFields({
    required Map<String, String> fieldErrors,
  }) {
    return ValidationException(
      message: 'Multiple validation errors occurred',
      code: 'VALIDATION_ERROR',
      fieldErrors: fieldErrors,
    );
  }

  @override
  String toString() {
    return 'ValidationException(message: $message, code: $code, fieldErrors: $fieldErrors)';
  }
}
