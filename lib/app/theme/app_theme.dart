import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppPalette {
  static const Color cream = Color(0xFFFFF8F3);
  static const Color peach = Color(0xFFFFE2D6);
  static const Color coral = Color(0xFFFF7A59);
  static const Color mint = Color(0xFF5EC8B6);
  static const Color sky = Color(0xFFDFF5FF);
  static const Color warmInk = Color(0xFF2F2A27);
  static const Color warmMuted = Color(0xFF7F776F);
  static const Color line = Color(0xFFF1DDD2);
  static const Color success = Color(0xFF45B37D);
  static const Color error = Color(0xFFE66B6B);
}

ThemeData buildAppTheme() {
  final baseText = GoogleFonts.nunitoTextTheme();
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppPalette.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppPalette.coral,
      primary: AppPalette.coral,
      secondary: AppPalette.mint,
      brightness: Brightness.light,
    ),
    textTheme: baseText.copyWith(
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: AppPalette.warmInk,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: AppPalette.warmInk,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: AppPalette.warmInk,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppPalette.warmInk,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(color: AppPalette.warmMuted),
      labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppPalette.warmInk,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: baseText.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: AppPalette.warmInk,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: AppPalette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: AppPalette.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: AppPalette.coral, width: 1.5),
      ),
      hintStyle: const TextStyle(color: AppPalette.warmMuted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: const BorderSide(color: AppPalette.line),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppPalette.peach,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppPalette.peach,
      side: const BorderSide(color: AppPalette.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
