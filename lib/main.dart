import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'config/app_config.dart';
import 'config/logger.dart';
import 'firebase_options.dart';
import 'providers/repository_providers.dart';
import 'services/storage/app_storage_service.dart';
import 'services/storage/local_storage_service.dart';
import 'services/notifications/push_notification_service.dart';
import 'theme/app_theme.dart';
import 'router/app_router.dart';
import 'widgets/push_notification_initializer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await MobileAds.instance.initialize();
  await MobileAds.instance.updateRequestConfiguration(
    RequestConfiguration(
      testDeviceIds: ['157356E37547D4FB770E5D0E149848A2'],
    ),
  );
  if (PushNotificationService.isSupportedPlatform) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }
  final AppStorageService storageService = LocalStorageService();

  try {
    await storageService.init();
    AppLogger.info('Local app storage initialized', tag: 'Main');
    if (AppConfig.notificationBackendUrl.trim().isEmpty) {
      AppLogger.warning(
        'Notification backend URL is not configured; push tokens will not be registered with the backend',
        tag: 'Main',
      );
    } else {
      AppLogger.info(
        'Notification backend configured; MongoDB credentials stay on the backend',
        tag: 'Main',
      );
    }
  } catch (e, st) {
    AppLogger.critical(
      'Failed to initialize app dependencies',
      tag: 'Main',
      error: e,
      stackTrace: st,
    );
    rethrow;
  }

  runApp(
    ProviderScope(
      overrides: [appStorageProvider.overrideWithValue(storageService)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Rokto AI',
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return PushNotificationInitializer(child: child ?? const SizedBox());
      },
    );
  }
}
