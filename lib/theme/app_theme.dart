import 'package:flutter/material.dart';

/// Central place for all Net Rider brand colors & theming.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF16327D);
  static const Color primaryDark = Color(0xFF0E2359);
  static const Color primaryLight = Color(0xFF2E4FA3);
  static const Color scaffold = Color(0xFFF4F6FB);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1A1F36);
  static const Color textGrey = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);

  // Feature tile colors
  static const Color trainingBg = Color(0xFFE1F6E8);
  static const Color trainingFg = Color(0xFF1AA260);
  static const Color jobsBg = Color(0xFFDCE7FF);
  static const Color jobsFg = Color(0xFF2A56E8);
  static const Color internshipsBg = Color(0xFFFFF1D6);
  static const Color internshipsFg = Color(0xFFE8A100);
  static const Color certificateBg = Color(0xFFFCE1EE);
  static const Color certificateFg = Color(0xFFE23A87);

  // Status colors
  static const Color applied = Color(0xFF2A56E8);
  static const Color interview = Color(0xFFE8A100);
  static const Color offer = Color(0xFF1AA260);
  static const Color rejected = Color(0xFFE0393E);
  static const Color valid = Color(0xFF1AA260);
  static const Color invalid = Color(0xFFE0393E);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.scaffold,
      primaryColor: AppColors.primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        background: AppColors.scaffold,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.scaffold,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
        bodyMedium: TextStyle(color: AppColors.textGrey),
      ),
    );
  }
}
