import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../providers/notification_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';

class NotificationCenterScreen extends ConsumerWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider);
    final notifications = ref.watch(roleNotificationsProvider(role));
    final unreadCount = ref.watch(unreadNotificationCountProvider(role));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () =>
                  ref.read(notificationProvider.notifier).markAllRead(role),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? _EmptyNotifications(role: role)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _NotificationTile(
                  notification: notification,
                  role: role,
                  onTap: () {
                    ref
                        .read(notificationProvider.notifier)
                        .markRead(notification.id, role);
                    _openNotification(context, ref, role, notification);
                  },
                );
              },
            ),
    );
  }

  void _openNotification(
    BuildContext context,
    WidgetRef ref,
    UserRole role,
    AppNotification notification,
  ) {
    final requestId = notification.requestId;
    if (requestId != null && requestId.isNotEmpty) {
      ref.read(workflowProvider.notifier).selectRequest(requestId);
    }

    final route = _routeFor(role, notification);
    if (route == null) return;
    context.go(route);
  }

  String? _routeFor(UserRole role, AppNotification notification) {
    final requestId = notification.requestId;

    if (role == UserRole.hospital) {
      if (requestId == null || requestId.isEmpty) return notification.route;
      if (notification.type == AppNotificationType.donorArrived ||
          notification.type == AppNotificationType.screeningPassed ||
          notification.type == AppNotificationType.screeningFailed) {
        return '/hospital/update-request?id=$requestId';
      }
      return '/hospital/request-detail?id=$requestId';
    }

    if (role == UserRole.patient) {
      if (notification.type == AppNotificationType.requestFulfilled) {
        return '/patient/complete-request';
      }
      return '/patient/active-request';
    }

    if (notification.type == AppNotificationType.screeningPassed ||
        notification.type == AppNotificationType.screeningFailed) {
      return '/donor/completion';
    }
    if (notification.type == AppNotificationType.unitCollected ||
        notification.type == AppNotificationType.requestClosed) {
      return '/donor/history-detail';
    }
    return '/home/request-details';
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.role,
    required this.onTap,
  });

  final AppNotification notification;
  final UserRole role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isRead = notification.isReadFor(role);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isRead
                ? AppColors.surfaceContainerLowest
                : AppColors.primaryFixed.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isRead
                  ? AppColors.surfaceVariant
                  : AppColors.primaryContainer.withValues(alpha: 0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(notification.icon, color: AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.body,
                      style: GoogleFonts.lexend(
                        fontSize: 13,
                        height: 1.35,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _relativeTime(notification.createdAt),
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }

  String _relativeTime(DateTime createdAt) {
    final difference = DateTime.now().difference(createdAt);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes} min ago';
    if (difference.inDays < 1) return '${difference.inHours} hr ago';
    return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none,
                color: AppColors.primary,
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No notifications',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _emptyMessage,
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                color: AppColors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _emptyMessage {
    switch (role) {
      case UserRole.donor:
        return 'Urgent requests and donation status updates will appear here.';
      case UserRole.patient:
        return 'Donor responses and request progress updates will appear here.';
      case UserRole.hospital:
        return 'Request, donor, staff, and inventory updates will appear here.';
    }
  }
}
