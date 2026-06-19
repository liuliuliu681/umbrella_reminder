import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ========== 雨天 (深蓝) ==========
  static const Color background = Color(0xFF021024);
  static const Color cardDark = Color(0xFF052659);
  static const Color accent = Color(0xFF5483B3);
  static const Color secondary = Color(0xFF7DA0CA);
  static const Color highlight = Color(0xFFC1E8FF);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF7DA0CA);
  static const Color cardGradientStart = Color(0xFF052659);
  static const Color cardGradientEnd = Color(0xFF0A3270);

  // 雨滴装饰色
  static const Color rainDrop = Color(0x30C1E8FF);
  static const Color rainDropBright = Color(0x50C1E8FF);

  // ========== 晴天 (浅蓝) ==========
  static const Color sunnyBgStart = Color(0xFFDCE8F5);
  static const Color sunnyBgEnd = Color(0xFFEAF3FB);
  static const Color sunnyCard = Color(0xFFFFFFFF);
  static const Color sunnyCardShadow = Color(0x1A5483B3);
  static const Color sunnyAccent = Color(0xFF5483B3);
  static const Color sunnyHighlight = Color(0xFF3A6D9E);
  static const Color sunnyTextPrimary = Color(0xFF1A2A3A);
  static const Color sunnyTextSecondary = Color(0xFF6B8AAA);
  static const Color sunGlow = Color(0x30FFB74D);

  // ========== 共用导航栏 ==========
  static const Color navBarBg = Color(0xFF052659);
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.background,
        primary: AppColors.accent,
        secondary: AppColors.secondary,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: 0,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
        bodyMedium: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.accent),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navBarBg,
        indicatorColor: AppColors.accent.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.highlight,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.secondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.highlight);
          }
          return const IconThemeData(color: AppColors.secondary);
        }),
      ),
    );
  }
}
