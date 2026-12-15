import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Exact Paan Parlour Color System
  static const Color primaryPaanGreen = Color(0xFF146B3A); // #146B3A
  static const Color primaryDarkGreen = Color(0xFF0B4D2C); // #0B4D2C
  static const Color secondaryGreen = Color(0xFF2E8B57);   // #2E8B57
  static const Color premiumGold = Color(0xFFD4AF37);     // #D4AF37
  static const Color creamBackground = Color(0xFFFFFFFF);  // White Background #FFFFFF
  static const Color white = Color(0xFFFFFFFF);            // #FFFFFF
  static const Color mainText = Color(0xFF17351F);         // #17351F
  static const Color secondaryText = Color(0xFF66756B);    // #66756B
  static const Color successGreen = Color(0xFF198754);     // #198754
  static const Color offerDiscountRed = Color(0xFFB23A2B); // #B23A2B

  // Backward Compatibility Theme Constants
  static const Color primaryEmerald = primaryPaanGreen;
  static const Color primaryLight = secondaryGreen;
  static const Color accentGold = premiumGold;
  static const Color bgLight = white;
  static const Color textDark = mainText;
  static const Color buttonHover = primaryDarkGreen;
  static const Color accentCrimson = offerDiscountRed;

  // Dark Theme Surfaces & Borders
  static const Color bgDark = Color(0xFF0B1B10);         // Paan Dark Background
  static const Color surfaceDark = Color(0xFF142B1B);    // Paan Dark Surface
  static const Color surfaceLight = white;                // Light Card Surface
  static const Color cardBorder = Color(0xFFE2E8F0);     // Clean Slate Border

  // Status Colors
  static const Color statusPending = Color(0xFFD97706);
  static const Color statusAccepted = secondaryGreen;
  static const Color statusPreparing = premiumGold;
  static const Color statusOutForDelivery = primaryPaanGreen;
  static const Color statusDelivered = successGreen;
  static const Color statusCancelled = offerDiscountRed;

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: primaryPaanGreen,
      secondary: secondaryGreen,
      tertiary: premiumGold,
      surface: surfaceLight,
      error: offerDiscountRed,
      onPrimary: white,
      onSecondary: white,
      onSurface: mainText,
    ),
    scaffoldBackgroundColor: white,
    textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme).apply(
      bodyColor: mainText,
      displayColor: mainText,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: primaryPaanGreen,
      foregroundColor: white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: white,
      ),
    ),
    cardTheme: CardThemeData(
      color: surfaceLight,
      elevation: 2,
      shadowColor: primaryPaanGreen.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: cardBorder),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryPaanGreen,
        foregroundColor: white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primaryPaanGreen,
      foregroundColor: white,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: white,
      selectedItemColor: primaryPaanGreen,
      unselectedItemColor: secondaryText,
      elevation: 8,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: primaryDarkGreen,
      contentTextStyle: GoogleFonts.outfit(color: white, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryPaanGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: offerDiscountRed),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: secondaryGreen,
      secondary: premiumGold,
      tertiary: offerDiscountRed,
      surface: surfaceDark,
      error: offerDiscountRed,
      onPrimary: white,
    ),
    scaffoldBackgroundColor: bgDark,
    textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
    appBarTheme: AppBarTheme(
      backgroundColor: surfaceDark,
      foregroundColor: white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: white,
      ),
    ),
    cardTheme: CardThemeData(
      color: surfaceDark,
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: white.withOpacity(0.08)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: secondaryGreen,
        foregroundColor: white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surfaceDark,
      selectedItemColor: premiumGold,
      unselectedItemColor: secondaryText,
      elevation: 8,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF142B1B),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: white.withOpacity(0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: white.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: secondaryGreen, width: 2),
      ),
    ),
  );
}
