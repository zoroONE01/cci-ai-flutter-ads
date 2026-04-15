import 'package:flutter/material.dart';
import '../constants/constants.dart';

/// App theme configuration
class AppTheme {
  const AppTheme._();

  /// Light theme
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.white,
        secondary: AppColors.secondary,
        onSecondary: AppColors.white,
        error: AppColors.error,
        onError: AppColors.white,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: _appBarTheme(Brightness.light),
      textTheme: _textTheme(AppColors.textPrimary),
      elevatedButtonTheme: _elevatedButtonTheme(Brightness.light),
      outlinedButtonTheme: _outlinedButtonTheme(Brightness.light),
      textButtonTheme: _textButtonTheme(Brightness.light),
      inputDecorationTheme: _inputDecorationTheme(Brightness.light),
      cardTheme: _cardTheme(Brightness.light),
      dividerTheme: _dividerTheme(Brightness.light),
      iconTheme: const IconThemeData(
        color: AppColors.textPrimary,
        size: AppSpacing.iconMd,
      ),
    );
  }

  /// Dark theme
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.white,
        secondary: AppColors.secondary,
        onSecondary: AppColors.white,
        error: AppColors.error,
        onError: AppColors.white,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.textPrimaryDark,
      ),
      scaffoldBackgroundColor: AppColors.backgroundDark,
      appBarTheme: _appBarTheme(Brightness.dark),
      textTheme: _textTheme(AppColors.textPrimaryDark),
      elevatedButtonTheme: _elevatedButtonTheme(Brightness.dark),
      outlinedButtonTheme: _outlinedButtonTheme(Brightness.dark),
      textButtonTheme: _textButtonTheme(Brightness.dark),
      inputDecorationTheme: _inputDecorationTheme(Brightness.dark),
      cardTheme: _cardTheme(Brightness.dark),
      dividerTheme: _dividerTheme(Brightness.dark),
      iconTheme: const IconThemeData(
        color: AppColors.textPrimaryDark,
        size: AppSpacing.iconMd,
      ),
    );
  }

  static AppBarTheme _appBarTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surface,
      foregroundColor:
          isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
      iconTheme: IconThemeData(
        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
      ),
    );
  }

  static TextTheme _textTheme(Color textColor) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: AppTypography.fontSize48,
        fontWeight: AppTypography.bold,
        color: textColor,
        height: AppTypography.lineHeight1_2,
      ),
      displayMedium: TextStyle(
        fontSize: AppTypography.fontSize36,
        fontWeight: AppTypography.bold,
        color: textColor,
        height: AppTypography.lineHeight1_2,
      ),
      displaySmall: TextStyle(
        fontSize: AppTypography.fontSize32,
        fontWeight: AppTypography.bold,
        color: textColor,
        height: AppTypography.lineHeight1_2,
      ),
      headlineLarge: TextStyle(
        fontSize: AppTypography.fontSize28,
        fontWeight: AppTypography.semiBold,
        color: textColor,
        height: AppTypography.lineHeight1_2,
      ),
      headlineMedium: TextStyle(
        fontSize: AppTypography.fontSize24,
        fontWeight: AppTypography.semiBold,
        color: textColor,
        height: AppTypography.lineHeight1_2,
      ),
      headlineSmall: TextStyle(
        fontSize: AppTypography.fontSize20,
        fontWeight: AppTypography.semiBold,
        color: textColor,
        height: AppTypography.lineHeight1_2,
      ),
      titleLarge: TextStyle(
        fontSize: AppTypography.fontSize18,
        fontWeight: AppTypography.medium,
        color: textColor,
        height: AppTypography.lineHeight1_5,
      ),
      titleMedium: TextStyle(
        fontSize: AppTypography.fontSize16,
        fontWeight: AppTypography.medium,
        color: textColor,
        height: AppTypography.lineHeight1_5,
      ),
      titleSmall: TextStyle(
        fontSize: AppTypography.fontSize14,
        fontWeight: AppTypography.medium,
        color: textColor,
        height: AppTypography.lineHeight1_5,
      ),
      bodyLarge: TextStyle(
        fontSize: AppTypography.fontSize16,
        fontWeight: AppTypography.regular,
        color: textColor,
        height: AppTypography.lineHeight1_5,
      ),
      bodyMedium: TextStyle(
        fontSize: AppTypography.fontSize14,
        fontWeight: AppTypography.regular,
        color: textColor,
        height: AppTypography.lineHeight1_5,
      ),
      bodySmall: TextStyle(
        fontSize: AppTypography.fontSize12,
        fontWeight: AppTypography.regular,
        color: textColor,
        height: AppTypography.lineHeight1_5,
      ),
      labelLarge: TextStyle(
        fontSize: AppTypography.fontSize14,
        fontWeight: AppTypography.medium,
        color: textColor,
        height: AppTypography.lineHeight1,
      ),
      labelMedium: TextStyle(
        fontSize: AppTypography.fontSize12,
        fontWeight: AppTypography.medium,
        color: textColor,
        height: AppTypography.lineHeight1,
      ),
      labelSmall: TextStyle(
        fontSize: AppTypography.fontSize10,
        fontWeight: AppTypography.medium,
        color: textColor,
        height: AppTypography.lineHeight1,
      ),
    );
  }

  static ElevatedButtonThemeData _elevatedButtonTheme(Brightness brightness) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(88, AppSpacing.buttonHeightMd),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        elevation: 2,
        textStyle: const TextStyle(
          fontSize: AppTypography.fontSize14,
          fontWeight: AppTypography.medium,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButtonTheme(Brightness brightness) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(88, AppSpacing.buttonHeightMd),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        side: const BorderSide(color: AppColors.primary),
        textStyle: const TextStyle(
          fontSize: AppTypography.fontSize14,
          fontWeight: AppTypography.medium,
        ),
      ),
    );
  }

  static TextButtonThemeData _textButtonTheme(Brightness brightness) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(88, AppSpacing.buttonHeightMd),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        textStyle: const TextStyle(
          fontSize: AppTypography.fontSize14,
          fontWeight: AppTypography.medium,
        ),
      ),
    );
  }

  static InputDecorationTheme _inputDecorationTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return InputDecorationTheme(
      filled: true,
      fillColor: isDark ? AppColors.surfaceDark : AppColors.grey50,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        borderSide: const BorderSide(color: AppColors.grey300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        borderSide: const BorderSide(color: AppColors.grey300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      labelStyle: TextStyle(
        fontSize: AppTypography.fontSize14,
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
      ),
      hintStyle: TextStyle(
        fontSize: AppTypography.fontSize14,
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
      ),
    );
  }

  static CardThemeData _cardTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      color: isDark ? AppColors.surfaceDark : AppColors.surface,
    );
  }

  static DividerThemeData _dividerTheme(Brightness brightness) {
    return DividerThemeData(
      color:
          brightness == Brightness.dark ? AppColors.grey800 : AppColors.grey300,
      thickness: 1,
      space: 1,
    );
  }
}
