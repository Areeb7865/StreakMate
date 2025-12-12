import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DiaryTheme {
  // Color Palette
  static const Color pageBackground = Color(0xFFFFF9F3); // Warm off-white
  static const Color cardBackground = Color(0xFFFFFDF6); // Paper
  static const Color primaryAccent = Color(0xFF1F6FEB); // Interactive
  static const Color secondaryAccent = Color(0xFFF59E0B); // Badges/Highlights
  static const Color textMain = Color(0xFF2B2B2B);
  static const Color textMuted = Color(0xFF6B6B6B);
  static const Color handwrittenText = Color(0xFF2B2B2B); // Dark ink color

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: pageBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryAccent,
        background: pageBackground,
        surface: cardBackground,
        primary: primaryAccent,
        secondary: secondaryAccent,
        onSurface: textMain,
      ),
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: TextTheme(
        // Headings - Handwriting style
        displayLarge: GoogleFonts.patrickHand(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textMain,
        ),
        displayMedium: GoogleFonts.patrickHand(
          fontSize: 28, // H1 equivalent
          fontWeight: FontWeight.bold,
          color: textMain,
        ),
        displaySmall: GoogleFonts.patrickHand(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textMain,
        ),
        headlineMedium: GoogleFonts.patrickHand(
          fontSize: 20, // H2 equivalent
          fontWeight: FontWeight.bold,
          color: textMain,
        ),
        // Body - Readable sans-serif
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          color: textMain,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: textMain,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12, // Caption
          color: textMuted,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      /*
      cardTheme: CardTheme(
        color: cardBackground,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      */
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryAccent,
          foregroundColor: Colors.white,
          elevation: 3,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24), // Pill shape
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      // Clean App Bar
      appBarTheme: AppBarTheme(
        backgroundColor: pageBackground,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.patrickHand(
          fontSize: 24,
          color: textMain,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: textMain),
      ),
    );
  }
}
