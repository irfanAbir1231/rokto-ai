import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_colors.dart';

/// Standard page AppBar used across the app.
///
/// Two leading modes:
/// - [AppPageAppBar.drawer]: hamburger icon that opens the root drawer.
/// - [AppPageAppBar.back]: BackButton (or custom onBack).
class AppPageAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const AppPageAppBar.drawer({
    super.key,
    required this.title,
    this.actions,
    this.titleColor,
    this.iconColor,
    this.backgroundColor,
    this.showHairline = true,
    this.bottom,
  }) : _useDrawer = true,
       onBack = null;

  const AppPageAppBar.back({
    super.key,
    required this.title,
    this.actions,
    this.titleColor,
    this.iconColor,
    this.backgroundColor,
    this.showHairline = true,
    this.onBack,
    this.bottom,
  }) : _useDrawer = false;

  final String title;
  final List<Widget>? actions;
  final Color? titleColor;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool showHairline;
  final VoidCallback? onBack;
  final PreferredSizeWidget? bottom;
  final bool _useDrawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fgIcon = iconColor ?? AppColors.primary;
    final fgTitle = titleColor ?? AppColors.primary;

    return AppBar(
      backgroundColor: backgroundColor ?? Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: _useDrawer
          ? Builder(
              builder: (buttonContext) => IconButton(
                icon: Icon(Icons.menu, color: fgIcon),
                onPressed: () {
                  final localScaffold = Scaffold.maybeOf(buttonContext);
                  if (localScaffold?.hasDrawer == true) {
                    localScaffold?.openDrawer();
                    return;
                  }

                  ref.read(rootScaffoldKeyProvider).currentState?.openDrawer();
                },
              ),
            )
          : IconButton(
              icon: Icon(Icons.arrow_back, color: fgIcon),
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: fgTitle,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
      actions: actions,
      bottom:
          bottom ??
          (showHairline
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(1.0),
                  child: Container(color: Colors.black12, height: 1.0),
                )
              : null),
    );
  }

  @override
  Size get preferredSize {
    final extra = bottom?.preferredSize.height ?? (showHairline ? 1.0 : 0.0);
    return Size.fromHeight(kToolbarHeight + extra);
  }
}
