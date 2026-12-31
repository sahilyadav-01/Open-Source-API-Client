import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Nord Dark Palette (Polar Night & Frost & Aurora)
  static const Color nord0 = Color(0xFF2E3440); // Background
  static const Color nord1 = Color(0xFF3B4252); // Surface
  static const Color nord2 = Color(0xFF434C5E); // Elevated surface
  static const Color nord3 = Color(0xFF4C566A); // Border / outline
  static const Color nord4 = Color(0xFFD8DEE9); // Secondary text
  static const Color nord6 = Color(0xFFECEFF4); // Primary text
  static const Color nord8 = Color(0xFF88C0D0); // Primary Frost Cyan
  static const Color nord9 = Color(0xFF81A1C1); // Secondary Frost Blue
  static const Color nord11 = Color(0xFFBF616A); // Error Red
  static const Color nord14 = Color(0xFFA3BE8C); // Success Green
  static const Color nord15 = Color(0xFFB48EAD); // Accent Purple

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF5E81AC),
      brightness: Brightness.light,
      primary: const Color(0xFF5E81AC),
      secondary: const Color(0xFF81A1C1),
      error: nord11,
    );
    final baseTextTheme = ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF4F6FA),
      textTheme: GoogleFonts.interTextTheme(baseTextTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF4F6FA),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
        titleTextStyle: GoogleFonts.inter(
          color: colorScheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      dividerTheme: DividerThemeData(color: colorScheme.outlineVariant, thickness: 1),
      tabBarTheme: TabBarThemeData(
        indicatorColor: colorScheme.primary,
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        elevation: 0,
      ),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: nord8,
      onPrimary: nord0,
      secondary: nord9,
      onSecondary: nord0,
      error: nord11,
      onError: nord6,
      surface: nord1,
      onSurface: nord6,
      onSurfaceVariant: nord4,
      outline: nord3,
      surfaceContainerHighest: nord2,
    );
    final baseTextTheme = ThemeData.dark().textTheme;

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: nord0,
      colorScheme: colorScheme,
      textTheme: GoogleFonts.interTextTheme(baseTextTheme).apply(
        bodyColor: nord6,
        displayColor: nord6,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: nord0,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: nord6),
        titleTextStyle: GoogleFonts.inter(
          color: nord6,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: nord1,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: nord3),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: nord8,
          foregroundColor: nord0,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: nord1,
        hintStyle: const TextStyle(color: nord4),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: nord3),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: nord3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: nord8, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: nord1,
        selectedColor: nord8.withValues(alpha: 0.2),
        labelStyle: const TextStyle(color: nord6, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: nord3),
      ),
      dividerTheme: const DividerThemeData(color: nord3, thickness: 1),
      tabBarTheme: const TabBarThemeData(
        indicatorColor: nord8,
        labelColor: nord8,
        unselectedLabelColor: nord4,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: nord8,
        foregroundColor: nord0,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: nord2,
        contentTextStyle: const TextStyle(color: nord6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: nord1,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: nord3),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: nord8,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: nord1,
        selectedItemColor: nord8,
        unselectedItemColor: nord4,
        elevation: 0,
      ),
    );
  }
}
