import 'package:flutter/material.dart';

@immutable
class AppGradientColors extends ThemeExtension<AppGradientColors> {
  const AppGradientColors({
    required this.accentStart,
    required this.accentEnd,
  });

  final Color accentStart;
  final Color accentEnd;

  static const AppGradientColors light = AppGradientColors(
    accentStart: AppColors.primary,
    accentEnd: AppColors.primaryContainer,
  );

  LinearGradient get accentGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [accentStart, accentEnd],
      );

  @override
  AppGradientColors copyWith({
    Color? accentStart,
    Color? accentEnd,
  }) {
    return AppGradientColors(
      accentStart: accentStart ?? this.accentStart,
      accentEnd: accentEnd ?? this.accentEnd,
    );
  }

  @override
  AppGradientColors lerp(
    ThemeExtension<AppGradientColors>? other,
    double t,
  ) {
    if (other is! AppGradientColors) return this;
    return AppGradientColors(
      accentStart: Color.lerp(accentStart, other.accentStart, t)!,
      accentEnd: Color.lerp(accentEnd, other.accentEnd, t)!,
    );
  }
}

class AppColors {
  // Primary
  static const Color primary = Color(0xFFB7131A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFDB322F);
  static const Color onPrimaryContainer = Color(0xFFFFFBFF);
  static const Color primaryFixed = Color(0xFFFFDAD6);

  // Secondary
  static const Color secondary = Color(0xFF5D5F5F);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFDFE0E0);
  static const Color onSecondaryContainer = Color(0xFF616363);

  // Tertiary
  static const Color tertiary = Color(0xFF006578);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF008097);
  static const Color onTertiaryContainer = Color(0xFFF9FDFF);
  static const Color tertiaryFixed = Color(0xFFAFECFF);
  static const Color onTertiaryFixed = Color(0xFF001F27);

  // Error
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Background & Surface
  static const Color background = Color(0xFFFBF9F9);
  static const Color onBackground = Color(0xFF1B1C1C);
  static const Color surface = Color(0xFFFBF9F9);
  static const Color onSurface = Color(0xFF1B1C1C);
  static const Color surfaceVariant = Color(0xFFE3E2E2);
  static const Color onSurfaceVariant = Color(0xFF5B403D);
  static const Color surfaceTint = Color(0xFFBB171C);

  static const Color surfaceDim = Color(0xFFDBDAD9);

  // Outline
  static const Color outline = Color(0xFF906F6C);
  static const Color outlineVariant = Color(0xFFE4BEB9);

  // Surface Containers
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F3F3);
  static const Color surfaceContainer = Color(0xFFEFEDED);
  static const Color surfaceContainerHigh = Color(0xFFE9E8E7);
  static const Color surfaceContainerHighest = Color(0xFFE3E2E2);
}
