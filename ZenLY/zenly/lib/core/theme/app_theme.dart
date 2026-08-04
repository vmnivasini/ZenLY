import 'package:flutter/material.dart';

class AppTheme {
  // More vibrant brand colors from the pink/lavender reference
  static const Color primaryPink = Color(0xFFE091B5);
  static const Color deepRose = Color(0xFFD65D8C);
  static const Color lightPink = Color(0xFFFCCEDF);
  static const Color lightLavender = Color(0xFFCFC0F0);
  static const Color lavender = Color(0xFFB8A0E0);
  static const Color softPeach = Color(0xFFFDE4EC);
  static const Color vibrantLilac = Color(0xFFD8A8E0);
  static const Color sageGreen = Color(0xFFB2C9AB);
  static const Color lightSage = Color(0xFFD5E5D0);

  // Dark mode colors — navy, blue, and bluish-green
  static const Color deepNavy = Color(0xFF0D1B2A);
  static const Color darkBlue = Color(0xFF1B2838);
  static const Color midnightBlue = Color(0xFF152238);
  static const Color oceanBlue = Color(0xFF2E86AB);
  static const Color darkTeal = Color(0xFF1A535C);
  static const Color softTeal = Color(0xFF4ECDC4);
  static const Color darkSurface = Color(0xFF1B2838);

  /// Standard gradient used as background across all screens
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFCCEDF), // light pink
      Color(0xFFEDC2F0), // soft lilac
      Color(0xFFCFC0F0), // light lavender
      Color(0xFFD5E5D0), // light sage green
      Color(0xFFB2C9AB), // sage green
    ],
  );

  /// Subtle gradient for screens with content on top
  static const LinearGradient subtleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFDE4EC), // soft peach-pink
      Color(0xFFF5F0FF), // near-white lavender
      Color(0xFFE8F0E4), // hint of sage
      Color(0xFFD5E5D0), // light sage green
    ],
    stops: [0.0, 0.3, 0.65, 1.0],
  );

  /// Dark mode background gradient
  static const LinearGradient darkBackgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0D1B2A), // deep navy
      Color(0xFF152238), // midnight blue
      Color(0xFF1A535C), // dark teal
      Color(0xFF13404A), // deep teal
    ],
  );

  /// Dark mode subtle gradient
  static const LinearGradient darkSubtleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0D1B2A), // deep navy
      Color(0xFF142030), // dark blue
      Color(0xFF152D38), // blue-teal transition
      Color(0xFF1A3A45), // dark teal tint
    ],
    stops: [0.0, 0.3, 0.65, 1.0],
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPink,
        brightness: Brightness.light,
        primary: deepRose,
        secondary: lavender,
        surface: Colors.white,
      ),
      fontFamily: 'Inter',
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFF2D2D2D),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: deepRose,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.92),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white.withValues(alpha: 0.95),
        indicatorColor: lightPink,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFFD65D8C),
            );
          }
          return const TextStyle(fontSize: 12, color: Colors.grey);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFFD65D8C));
          }
          return const IconThemeData(color: Colors.grey);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.85),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: lavender.withValues(alpha: 0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: lavender.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: deepRose, width: 2),
        ),
        prefixIconColor: lavender,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFFD65D8C),
        foregroundColor: Colors.white,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: oceanBlue,
        brightness: Brightness.dark,
        primary: softTeal,
        secondary: oceanBlue,
        surface: darkSurface,
      ),
      fontFamily: 'Inter',
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: oceanBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      cardTheme: CardThemeData(
        color: darkBlue.withValues(alpha: 0.85),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: deepNavy.withValues(alpha: 0.95),
        indicatorColor: darkTeal,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4ECDC4),
            );
          }
          return TextStyle(fontSize: 12, color: Colors.grey[500]);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFF4ECDC4));
          }
          return IconThemeData(color: Colors.grey[500]);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkBlue.withValues(alpha: 0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: oceanBlue.withValues(alpha: 0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: oceanBlue.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: softTeal, width: 2),
        ),
        prefixIconColor: oceanBlue,
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: const TextStyle(color: Colors.white38),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF2E86AB),
        foregroundColor: Colors.white,
      ),
    );
  }
}
