import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_config.dart';
import '../providers/workflow_provider.dart';
import '../theme/app_colors.dart';
import 'notification_icon_button.dart';
import 'user_avatar.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/navigation_provider.dart';

class DonorHomeAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const DonorHomeAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donorName =
        ref.watch(workflowProvider).donorRegistration?.name ?? 'Guest';

    return AppBar(
      backgroundColor: Colors.white.withOpacity(0.8),
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: AppColors.secondary),
        onPressed: () {
          ref.read(rootScaffoldKeyProvider).currentState?.openDrawer();
        },
      ),
      title: Text(
        AppConfig.appName,
        style: GoogleFonts.plusJakartaSans(
          color: AppColors.primary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      centerTitle: true,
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
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: Colors.black12, height: 1.0),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);
}
