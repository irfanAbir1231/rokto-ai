import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import '../../config/logger.dart';
import '../../providers/notification_provider.dart';
import '../../providers/user_provider.dart';

class BackendNotificationService {
  BackendNotificationService._();

  static Uri _endpoint(String path) {
    return Uri.parse('${AppConfig.notificationBackendUrl}$path');
  }

  static bool get _isConfigured =>
      AppConfig.notificationBackendUrl.trim().isNotEmpty;

  static Future<void> registerDeviceToken({
    required String token,
    required UserRole role,
  }) async {
    if (!_isConfigured) {
      AppLogger.info(
        'Notification backend is not configured; skipping token registration',
        tag: 'BackendNotifications',
      );
      return;
    }

    try {
      final response = await http
          .post(
            _endpoint('/api/device-tokens'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'token': token,
              'role': role.name,
              'platform': Platform.operatingSystem,
            }),
          )
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Backend returned ${response.statusCode}: ${response.body}',
          uri: _endpoint('/api/device-tokens'),
        );
      }

      AppLogger.info(
        'FCM token registered with backend for ${role.name}',
        tag: 'BackendNotifications',
      );
    } catch (e, st) {
      AppLogger.error(
        'Failed to register FCM token with backend',
        tag: 'BackendNotifications',
        error: e,
        stackTrace: st,
      );
    }
  }

  static Future<void> sendDonorNotification({
    required String requestId,
    required String title,
    required String body,
    required AppNotificationType type,
    String route = '/home/request-details',
  }) async {
    if (!_isConfigured) {
      AppLogger.info(
        'Notification backend is not configured; skipping donor notification',
        tag: 'BackendNotifications',
      );
      return;
    }

    try {
      final response = await http
          .post(
            _endpoint('/api/notifications/donor-broadcast'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'requestId': requestId,
              'title': title,
              'body': body,
              'type': type.name,
              'route': route,
            }),
          )
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Backend returned ${response.statusCode}: ${response.body}',
          uri: _endpoint('/api/notifications/donor-broadcast'),
        );
      }

      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      final sent = responseBody['sent'] as int? ?? 0;
      final failed = responseBody['failed'] as int? ?? 0;
      if (sent == 0) {
        AppLogger.warning(
          'Backend accepted donor notification, but no donor devices were targeted',
          tag: 'BackendNotifications',
        );
      }

      AppLogger.info(
        'Donor push request sent to backend for $requestId. Sent: $sent, failed: $failed',
        tag: 'BackendNotifications',
      );
    } catch (e, st) {
      AppLogger.error(
        'Failed to ask backend to send donor notification',
        tag: 'BackendNotifications',
        error: e,
        stackTrace: st,
      );
    }
  }

  static Future<void> sendWorkflowNotification({
    String? notificationId,
    required String requestId,
    required String title,
    required String body,
    required List<UserRole> audiences,
    required AppNotificationType type,
    String route = '/notifications',
  }) async {
    if (!_isConfigured) {
      AppLogger.info(
        'Notification backend is not configured; skipping workflow notification',
        tag: 'BackendNotifications',
      );
      return;
    }

    try {
      final response = await http
          .post(
            _endpoint('/api/notifications/workflow'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'notificationId': notificationId,
              'requestId': requestId,
              'title': title,
              'body': body,
              'audiences': audiences.map((role) => role.name).toList(),
              'type': type.name,
              'route': route,
            }),
          )
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Backend returned ${response.statusCode}: ${response.body}',
          uri: _endpoint('/api/notifications/workflow'),
        );
      }

      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      final sent = responseBody['sent'] as int? ?? 0;
      final failed = responseBody['failed'] as int? ?? 0;
      if (sent == 0) {
        AppLogger.warning(
          'Backend accepted workflow notification, but no audience devices were targeted',
          tag: 'BackendNotifications',
        );
      }

      AppLogger.info(
        'Workflow push request sent for $requestId to '
        '${audiences.map((role) => role.name).join(', ')}. '
        'Sent: $sent, failed: $failed',
        tag: 'BackendNotifications',
      );
    } catch (e, st) {
      AppLogger.error(
        'Failed to ask backend to send workflow notification',
        tag: 'BackendNotifications',
        error: e,
        stackTrace: st,
      );
    }
  }
}
