import 'package:flutter/material.dart';

class BookSwapColors {
  static const Color primary = Color(0xFFFF4D8D);
  static const Color primaryDark = Color(0xFFD81B60);
  static const Color secondary = Color(0xFFFF94C2);
  static const Color secondaryLight = Color(0xFFFFCFE1);
  static const Color background = Color(0xFFFFF7FB);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF2B1332);
  static const Color textSecondary = Color(0xFF7A4A63);
  static const Color muted = Color(0xFFB68AA1);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFB74D);
  static const Color danger = Color(0xFFE57373);
  static const Color badge = Color(0xFFFF6FA2);
  static const Color bubbleOther = Color(0xFFFFE6F0);
}

class BookSwapTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: BookSwapColors.primary,
      primary: BookSwapColors.primary,
      secondary: BookSwapColors.secondary,
      surface: BookSwapColors.surface,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: BookSwapColors.background,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: BookSwapColors.textPrimary,
        displayColor: BookSwapColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: BookSwapColors.surface,
        foregroundColor: BookSwapColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: BookSwapColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: BookSwapColors.surface,
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(bottom: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BookSwapColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: BookSwapColors.primary,
        foregroundColor: Colors.white,
        elevation: 6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: BookSwapColors.textSecondary),
        hintStyle: const TextStyle(color: BookSwapColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: BookSwapColors.secondaryLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: BookSwapColors.secondaryLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: BookSwapColors.primary),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: BookSwapColors.primary,
        secondarySelectedColor: BookSwapColors.primaryDark,
        backgroundColor: BookSwapColors.secondaryLight,
        labelStyle: const TextStyle(
          color: BookSwapColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: BookSwapColors.textPrimary,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: BookSwapColors.surface,
        selectedItemColor: BookSwapColors.primary,
        unselectedItemColor: BookSwapColors.muted,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

