abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  AppException({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException({
    String message = 'Network error occurred',
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message: message,
         code: code ?? 'NETWORK_ERROR',
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class TimeoutException extends AppException {
  TimeoutException({
    String message = 'Request timed out',
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message: message,
         code: code ?? 'TIMEOUT_ERROR',
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class ServerException extends AppException {
  ServerException({
    String message = 'Server error occurred',
    String? code,
    int? statusCode,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message: message,
         code: code ?? 'SERVER_ERROR_${statusCode ?? 'UNKNOWN'}',
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class ValidationException extends AppException {
  ValidationException({
    String message = 'Validation failed',
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message: message,
         code: code ?? 'VALIDATION_ERROR',
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class CacheException extends AppException {
  CacheException({
    String message = 'Cache error occurred',
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message: message,
         code: code ?? 'CACHE_ERROR',
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class AuthException extends AppException {
  AuthException({
    String message = 'Authentication failed',
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message: message,
         code: code ?? 'AUTH_ERROR',
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class NotFoundException extends AppException {
  NotFoundException({
    String message = 'Resource not found',
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message: message,
         code: code ?? 'NOT_FOUND',
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class UnknownException extends AppException {
  UnknownException({
    String message = 'An unknown error occurred',
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message: message,
         code: code ?? 'UNKNOWN_ERROR',
         originalError: originalError,
         stackTrace: stackTrace,
       );
}
