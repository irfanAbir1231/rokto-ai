import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFonts {
  static TextTheme getTextTheme([TextTheme? base]) {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base);

    return textTheme.copyWith(
      headlineLarge: textTheme.headlineLarge?.copyWith(
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: textTheme.headlineMedium?.copyWith(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: textTheme.headlineSmall?.copyWith(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: textTheme.bodyLarge?.copyWith(
        fontSize: 18,
        height: 28 / 18,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: textTheme.bodyMedium?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: textTheme.bodySmall?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: textTheme.labelLarge?.copyWith(
        fontSize: 14,
        height: 16 / 14,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
      ),
      labelMedium: textTheme.labelMedium?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: textTheme.labelSmall?.copyWith(letterSpacing: 0),
    );
  }
}
