import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Elegant Minimalist Palette
  static const Color primaryColor = Color(0xFF007AFF); // iOS System Blue
  static const Color primaryLight = Color(0xFF5AC8FA);
  static const Color primaryDark = Color(0xFF0056B3);
  
  static const Color scaffoldLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF2F2F7); // iOS grouped background
  static const Color textLight = Color(0xFF1C1C1E);
  
  static const Color scaffoldDark = Color(0xFF000000); // True OLED black
  static const Color surfaceDark = Color(0xFF1C1C1E); // Elevated dark surface
  static const Color textDark = Color(0xFFF2F2F7);

  static const Color errorColor = Color(0xFFFF3B30);
  static const Color successColor = Color(0xFF34C759);

  /// Typography based on Plus Jakarta Sans (Clean, Geometric, Elegant)
  static TextTheme _buildTextTheme(TextTheme base, Color color) {
    return GoogleFonts.plusJakartaSansTextTheme(base).copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(color: color, fontWeight: FontWeight.w700, letterSpacing: -1),
      displayMedium: GoogleFonts.plusJakartaSans(color: color, fontWeight: FontWeight.w700, letterSpacing: -0.5),
      headlineLarge: GoogleFonts.plusJakartaSans(color: color, fontWeight: FontWeight.w700),
      headlineMedium: GoogleFonts.plusJakartaSans(color: color, fontWeight: FontWeight.w600),
      titleLarge: GoogleFonts.plusJakartaSans(color: color, fontWeight: FontWeight.w600, letterSpacing: 0),
      bodyLarge: GoogleFonts.plusJakartaSans(color: color, fontWeight: FontWeight.w400),
      bodyMedium: GoogleFonts.plusJakartaSans(color: color, fontWeight: FontWeight.w400),
      labelLarge: GoogleFonts.plusJakartaSans(color: color, fontWeight: FontWeight.w600, letterSpacing: 0.2),
    );
  }

  /// Light theme
  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        surface: scaffoldLight,
        onSurface: textLight,
        surfaceContainerHighest: surfaceLight,
      ),
      scaffoldBackgroundColor: scaffoldLight,
      textTheme: _buildTextTheme(base.textTheme, textLight),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldLight.withValues(alpha: 0.8), // For glassmorphism later
        foregroundColor: textLight,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0, // Keeps it flat
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
        ),
        color: surfaceLight,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: textLight,
        foregroundColor: scaffoldLight,
        elevation: 2,
        shape: StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: TextStyle(color: Colors.grey[500]),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: textLight,
          foregroundColor: scaffoldLight,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textLight,
          side: const BorderSide(color: textLight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  /// Dark theme
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        surface: scaffoldDark,
        onSurface: textDark,
        surfaceContainerHighest: surfaceDark,
      ),
      scaffoldBackgroundColor: scaffoldDark,
      textTheme: _buildTextTheme(base.textTheme, textDark),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldDark.withValues(alpha: 0.8),
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        color: surfaceDark,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: textDark,
        foregroundColor: scaffoldDark,
        elevation: 2,
        shape: StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: TextStyle(color: Colors.grey[400]),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: textDark,
          foregroundColor: scaffoldDark,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textDark,
          side: const BorderSide(color: textDark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryLight,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
