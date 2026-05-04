import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'config/logger.dart';
import 'providers/repository_providers.dart';
import 'services/storage/app_storage_service.dart';
import 'services/storage/local_storage_service.dart';
import 'services/storage/mongo_storage_service.dart';
import 'services/notifications/push_notification_service.dart';
import 'theme/app_theme.dart';
import 'router/app_router.dart';
import 'widgets/push_notification_initializer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (PushNotificationService.isSupportedPlatform) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }
  AppStorageService storageService = MongoStorageService();

  try {
    await storageService.init();
    AppLogger.info('MongoDB storage initialized', tag: 'Main');
  } catch (e, st) {
    AppLogger.critical(
      'Failed to initialize app dependencies',
      tag: 'Main',
      error: e,
      stackTrace: st,
    );
    storageService = LocalStorageService();
    await storageService.init();
    AppLogger.warning(
      'Using local storage fallback because MongoDB could not initialize',
      tag: 'Main',
      error: e,
      stackTrace: st,
    );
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
