import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/logger.dart';
import '../providers/user_provider.dart';
import '../services/notifications/push_notification_service.dart';

class PushNotificationInitializer extends ConsumerStatefulWidget {
  const PushNotificationInitializer({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PushNotificationInitializer> createState() =>
      _PushNotificationInitializerState();
}

class _PushNotificationInitializerState
    extends ConsumerState<PushNotificationInitializer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 300), () async {
          if (!mounted) return;
          await _initialize();
        }),
      );
    });
  }

  Future<void> _initialize() async {
    try {
      await PushNotificationService.initialize(ref);
    } catch (e, st) {
      AppLogger.error(
        'Failed to initialize push notifications',
        tag: 'PushNotifications',
        error: e,
        stackTrace: st,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<UserRole>(userRoleProvider, (_, next) {
      unawaited(PushNotificationService.syncRoleTopic(next));
    });

    return widget.child;
  }
}
