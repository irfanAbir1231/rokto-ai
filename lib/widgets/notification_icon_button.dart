import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/notification_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_colors.dart';

class NotificationIconButton extends ConsumerWidget {
  const NotificationIconButton({super.key, this.color = AppColors.primary});

  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider(role));

    return IconButton(
      tooltip: 'Notifications',
      onPressed: () => context.push('/notifications'),
      icon: Badge.count(
        count: unreadCount,
        isLabelVisible: unreadCount > 0,
        backgroundColor: AppColors.error,
        child: Icon(Icons.notifications_outlined, color: color),
      ),
    );
  }
}
