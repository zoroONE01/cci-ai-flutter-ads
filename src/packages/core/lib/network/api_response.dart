/// Generic API response wrapper
class ApiResponse<T> {
  final T? data;
  final String? message;
  final int? statusCode;
  final bool success;
  final Map<String, dynamic>? metadata;

  const ApiResponse({
    this.data,
    this.message,
    this.statusCode,
    required this.success,
    this.metadata,
  });

  factory ApiResponse.success({
    T? data,
    String? message,
    int? statusCode,
    Map<String, dynamic>? metadata,
  }) {
    return ApiResponse(
      data: data,
      message: message,
      statusCode: statusCode ?? 200,
      success: true,
      metadata: metadata,
    );
  }

  factory ApiResponse.error({
    String? message,
    int? statusCode,
    Map<String, dynamic>? metadata,
  }) {
    return ApiResponse(
      message: message ?? 'An error occurred',
      statusCode: statusCode ?? 500,
      success: false,
      metadata: metadata,
    );
  }

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse(
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      message: json['message'] as String?,
      statusCode: json['statusCode'] as int? ?? json['status'] as int?,
      success: json['success'] as bool? ?? true,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson({
    Map<String, dynamic> Function(T)? toJsonT,
  }) {
    return {
      'data': data != null && toJsonT != null ? toJsonT(data as T) : data,
      'message': message,
      'statusCode': statusCode,
      'success': success,
      if (metadata != null) 'metadata': metadata,
    };
  }

  @override
  String toString() {
    return 'ApiResponse(success: $success, statusCode: $statusCode, message: $message, data: $data)';
  }
}
