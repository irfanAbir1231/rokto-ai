import '../config/logger.dart';
import '../models/exceptions/app_exceptions.dart';

abstract class BaseRepository {
  Future<T> executeCall<T>(
    Future<T> Function() call, {
    String? operationName,
  }) async {
    try {
      AppLogger.info(operationName ?? 'Executing operation', tag: 'Repository');
      return await call();
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.error(
        'Operation failed: $operationName',
        tag: 'Repository',
        err: e,
        trace: st,
      );
      if (e is AppException) rethrow;
      throw UnknownException(
        message: 'An unexpected error occurred',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  Future<T> withRetry<T>(
    Future<T> Function() call, {
    int retries = 3,
    Duration delay = const Duration(seconds: 2),
    String? operationName,
  }) async {
    int attempt = 0;
    late AppException lastException;

    while (attempt < retries) {
      try {
        return await call();
      } on AppException catch (e) {
        lastException = e;
        attempt++;
        if (attempt < retries) {
          AppLogger.warning(
            'Retry attempt $attempt/$retries for: $operationName',
            tag: 'Repository',
          );
          await Future.delayed(delay * attempt);
        }
      }
    }

    throw lastException;
  }
}
