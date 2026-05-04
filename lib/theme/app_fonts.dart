import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFonts {
  static TextTheme getTextTheme() {
    return TextTheme(
      // Headlines - Plus Jakarta Sans
      headlineLarge: GoogleFonts.plusJakartaSans(
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
      ),

      // Body - Lexend
      bodyLarge: GoogleFonts.lexend(
        fontSize: 18,
        height: 28 / 18,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: GoogleFonts.lexend(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: GoogleFonts.lexend(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
      ),

      // Labels - Lexend
      labelLarge: GoogleFonts.lexend(
        fontSize: 14,
        height: 16 / 14,
        letterSpacing: 0.02 * 14,
        fontWeight: FontWeight.w500,
      ),
      labelMedium: GoogleFonts.lexend(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
