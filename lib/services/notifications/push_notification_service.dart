import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/logger.dart';
import '../../providers/notification_provider.dart';
import '../../providers/repository_providers.dart';
import '../../providers/user_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../router/app_router.dart';
import '../../firebase_options.dart';
import 'backend_notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  AppLogger.info(
    'Received background push notification: ${message.messageId}',
    tag: 'PushNotifications',
  );
}

class PushNotificationService {
  PushNotificationService._();

  static const _tokenStorageKey = 'fcm_token_v1';
  static const _channel = AndroidNotificationChannel(
    'rokto_ai_alerts',
    'Rokto AI Alerts',
    description: 'Blood request and donation status notifications.',
    importance: Importance.high,
  );

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static UserRole? _subscribedRole;
  static String? _registrationTokenInFlight;
  static UserRole? _registrationRoleInFlight;
  static Future<void>? _registrationInFlight;

  static bool get isSupportedPlatform {
    if (kIsWeb) return false;

    return switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.macOS => true,
      TargetPlatform.fuchsia ||
      TargetPlatform.linux ||
      TargetPlatform.windows => false,
    };
  }

  static Future<void> initialize(WidgetRef ref) async {
    if (!isSupportedPlatform) {
      AppLogger.info(
        'Push notifications are not enabled on this platform',
        tag: 'PushNotifications',
      );
      return;
    }
    if (_initialized) return;

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    _initialized = true;

    await _requestPermission();
    await _configureLocalNotifications(ref);
    await _saveToken(ref);

    _messaging.onTokenRefresh.listen((token) {
      unawaited(_persistToken(ref, token));
      unawaited(
        _registerTokenForRole(token: token, role: ref.read(userRoleProvider)),
      );
    });

    FirebaseMessaging.onMessage.listen((message) {
      _addRemoteNotification(ref, message);
      unawaited(_showForegroundNotification(message));
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _openMessage(ref, message);
    });

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _openMessage(ref, initialMessage);
    }

    await syncRoleTopic(ref.read(userRoleProvider));
  }

  static Future<void> syncRoleTopic(UserRole role) async {
    if (!_initialized) return;
    if (_subscribedRole == role) return;

    final previousRole = _subscribedRole;
    _subscribedRole = role;

    try {
      if (previousRole != null) {
        await _messaging.unsubscribeFromTopic(_topicFor(previousRole));
      }
      await _messaging.subscribeToTopic(_topicFor(role));
      await _messaging.subscribeToTopic('all_users');

      AppLogger.info(
        'Subscribed to FCM topic ${_topicFor(role)}',
        tag: 'PushNotifications',
      );
      unawaited(registerCurrentToken(role));
    } catch (e, st) {
      _subscribedRole = previousRole;
      AppLogger.error(
        'Failed to sync FCM topic subscriptions',
        tag: 'PushNotifications',
        error: e,
        stackTrace: st,
      );
    }
  }

  static Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    AppLogger.info(
      'Push notification permission: ${settings.authorizationStatus.name}',
      tag: 'PushNotifications',
    );
  }

  static Future<void> _configureLocalNotifications(WidgetRef ref) async {
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        final route = response.payload;
        if (route != null && route.isNotEmpty) {
          appRouter.go(route);
        } else {
          appRouter.go('/notifications');
        }
      },
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
  }

  static Future<void> _saveToken(WidgetRef ref) async {
    if (kIsWeb) return;

    String? token;
    try {
      token = await _messaging.getToken();
    } catch (e, st) {
      AppLogger.error(
        'Failed to get FCM token. Push setup will retry on next app start.',
        tag: 'PushNotifications',
        error: e,
        stackTrace: st,
      );
      return;
    }

    if (token == null) {
      AppLogger.warning(
        'Firebase returned an empty FCM token',
        tag: 'PushNotifications',
      );
      return;
    }

    await _persistToken(ref, token);
  }

  static Future<void> _persistToken(WidgetRef ref, String token) async {
    await ref.read(appStorageProvider).saveString(_tokenStorageKey, token);
    AppLogger.info('FCM token saved locally', tag: 'PushNotifications');
  }

  static Future<void> registerCurrentToken(UserRole role) async {
    if (!isSupportedPlatform || !_initialized) return;

    try {
      final token = await _messaging.getToken();
      if (token == null) return;
      await _registerTokenForRole(token: token, role: role);
    } catch (e, st) {
      AppLogger.error(
        'Failed to register current FCM token with backend',
        tag: 'PushNotifications',
        error: e,
        stackTrace: st,
      );
    }
  }

  static Future<void> _registerTokenForRole({
    required String token,
    required UserRole role,
  }) {
    final inFlight = _registrationInFlight;
    if (inFlight != null &&
        _registrationTokenInFlight == token &&
        _registrationRoleInFlight == role) {
      return inFlight;
    }

    final registration = BackendNotificationService.registerDeviceToken(
      token: token,
      role: role,
    );
    _registrationTokenInFlight = token;
    _registrationRoleInFlight = role;
    _registrationInFlight = registration;

    registration.whenComplete(() {
      if (identical(_registrationInFlight, registration)) {
        _registrationTokenInFlight = null;
        _registrationRoleInFlight = null;
        _registrationInFlight = null;
      }
    });

    return registration;
  }

  static void _addRemoteNotification(WidgetRef ref, RemoteMessage message) {
    final notification = message.notification;
    final data = message.data;
    final title = data['title'] ?? notification?.title;
    final body = data['body'] ?? notification?.body;

    if (title == null || body == null) return;

    ref
        .read(notificationProvider.notifier)
        .add(
          id: data['notificationId'],
          title: title,
          body: body,
          audiences: _audiencesFromData(data),
          type: _typeFromData(data),
          requestId: data['requestId'],
          route: data['route'],
        );
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;
    final title = data['title'] ?? notification?.title;
    final body = data['body'] ?? notification?.body;

    if (title == null || body == null) return;

    await _localNotifications.show(
      message.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
      ),
      payload: data['route'] ?? '/notifications',
    );
  }

  static void _openMessage(WidgetRef ref, RemoteMessage message) {
    _addRemoteNotification(ref, message);

    final requestId = message.data['requestId'];
    if (requestId != null && requestId.isNotEmpty) {
      ref.read(workflowProvider.notifier).selectRequest(requestId);
    }

    final route = message.data['route'];
    appRouter.go(route == null || route.isEmpty ? '/notifications' : route);
  }

  static List<UserRole> _audiencesFromData(Map<String, dynamic> data) {
    final audiences = data['audiences'];
    if (audiences == null || audiences.toString().trim().isEmpty) {
      return UserRole.values;
    }

    final parsedAudiences = <UserRole>[];
    for (final roleName in audiences.toString().split(',')) {
      try {
        parsedAudiences.add(UserRole.values.byName(roleName.trim()));
      } on ArgumentError {
        AppLogger.warning(
          'Ignoring unknown notification audience: $roleName',
          tag: 'PushNotifications',
        );
      }
    }
    return parsedAudiences.isEmpty ? UserRole.values : parsedAudiences;
  }

  static AppNotificationType _typeFromData(Map<String, dynamic> data) {
    final type = data['type'];
    if (type == null || type.isEmpty) {
      return AppNotificationType.donorBroadcast;
    }
    try {
      return AppNotificationType.values.byName(type);
    } on ArgumentError {
      AppLogger.warning(
        'Unknown notification type: $type',
        tag: 'PushNotifications',
      );
      return AppNotificationType.donorBroadcast;
    }
  }

  static String _topicFor(UserRole role) {
    return 'role_${role.name}';
  }
}
