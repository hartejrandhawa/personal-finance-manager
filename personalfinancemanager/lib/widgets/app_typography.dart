import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

TextTheme buildAppTextTheme(TextTheme baseTextTheme) {
  return TextTheme(
    displayLarge: GoogleFonts.cormorantGaramond(
      textStyle: baseTextTheme.displayLarge,
      fontSize: 57,
      fontWeight: FontWeight.bold,
    ),
    displayMedium: GoogleFonts.cormorantGaramond(
      textStyle: baseTextTheme.displayMedium,
      fontSize: 45,
      fontWeight: FontWeight.bold,
    ),
    displaySmall: GoogleFonts.cormorantGaramond(
      textStyle: baseTextTheme.displaySmall,
      fontSize: 36,
      fontWeight: FontWeight.bold,
    ),
    headlineLarge: GoogleFonts.cormorantGaramond(
      textStyle: baseTextTheme.headlineLarge,
      fontSize: 28,
      fontWeight: FontWeight.bold,
    ),
    headlineMedium: GoogleFonts.cormorantGaramond(
      textStyle: baseTextTheme.headlineMedium,
      fontSize: 22,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: GoogleFonts.manrope(
      textStyle: baseTextTheme.bodyLarge,
      fontSize: 16,
    ),
    bodyMedium: GoogleFonts.manrope(
      textStyle: baseTextTheme.bodyMedium,
      fontSize: 14,
    ),
    bodySmall: GoogleFonts.manrope(
      textStyle: baseTextTheme.bodySmall,
      fontSize: 10,
    ),
    labelLarge: GoogleFonts.manrope(
      textStyle: baseTextTheme.labelLarge,
      fontSize: 12,
      fontWeight: FontWeight.bold,
    ),
  );
}

