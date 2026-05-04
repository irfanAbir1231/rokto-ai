import 'package:flutter/foundation.dart';
import 'app_config.dart';

enum LogLevel { debug, info, warning, error, critical }

class AppLogger {
  static void log(
    String message, {
    LogLevel level = LogLevel.info,
    String? tag,
    dynamic err,
    StackTrace? trace,
  }) {
    if (!AppConfig.enableLogging && level != LogLevel.critical) {
      return;
    }

    final timestamp = DateTime.now().toIso8601String();
    final prefix = tag != null ? '[$tag]' : '';
    final logMessage = '$timestamp $prefix: $message';

    if (kDebugMode) {
      switch (level) {
        case LogLevel.debug:
          debugPrint('🔍 DEBUG: $logMessage');
          break;
        case LogLevel.info:
          debugPrint('ℹ️ INFO: $logMessage');
          break;
        case LogLevel.warning:
          debugPrint('⚠️ WARNING: $logMessage');
          break;
        case LogLevel.error:
          debugPrint('❌ ERROR: $logMessage');
          if (err != null) debugPrint('Error: $err');
          if (trace != null) debugPrint('StackTrace: $trace');
          break;
        case LogLevel.critical:
          debugPrint('🔴 CRITICAL: $logMessage');
          if (err != null) debugPrint('Error: $err');
          if (trace != null) debugPrint('StackTrace: $trace');
          break;
      }
    }

    // TODO: Add remote logging here (Firebase, Sentry, etc.)
  }

  static void debug(String message, {String? tag}) =>
      log(message, level: LogLevel.debug, tag: tag);

  static void info(String message, {String? tag}) =>
      log(message, level: LogLevel.info, tag: tag);

  static void warning(
    String message, {
    String? tag,
    dynamic err,
    dynamic error,
    StackTrace? trace,
    StackTrace? stackTrace,
  }) => log(
    message,
    level: LogLevel.warning,
    tag: tag,
    err: err ?? error,
    trace: trace ?? stackTrace,
  );

  static void error(
    String message, {
    String? tag,
    dynamic err,
    dynamic error,
    StackTrace? trace,
    StackTrace? stackTrace,
  }) => log(
    message,
    level: LogLevel.error,
    tag: tag,
    err: err ?? error,
    trace: trace ?? stackTrace,
  );

  static void critical(
    String message, {
    String? tag,
    dynamic err,
    dynamic error,
    StackTrace? trace,
    StackTrace? stackTrace,
  }) =>
      log(
        message,
        level: LogLevel.critical,
        tag: tag,
        err: err ?? error,
        trace: trace ?? stackTrace,
      );
}
