import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../providers/auth_provider.dart';
import '../providers/workflow_provider.dart';
import '../theme/app_colors.dart';
import 'app_page_app_bar.dart';
import 'notification_icon_button.dart';
import 'user_avatar.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class DonorHomeAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const DonorHomeAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donorName =
        ref.watch(workflowProvider).donorRegistration?.name ??
        ref.watch(patientProfileProvider).value?['fullName'] as String? ??
        ref.watch(userProfileProvider).value?.displayName ??
        'User';

    return AppPageAppBar.drawer(
      title: AppConfig.appName,
      backgroundColor: Colors.white.withOpacity(0.8),
      iconColor: AppColors.secondary,
      actions: [
        const NotificationIconButton(color: AppColors.secondary),
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surfaceContainerHigh),
            ),
            child: UserAvatar(name: donorName, radius: 18),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);
}
