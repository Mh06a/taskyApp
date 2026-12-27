import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_typography.dart';
import 'package:tasky/core/theme/theme_factory.dart';

abstract final class DarkTheme {
  static ThemeData build(Locale locale) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.darkPrimary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkOnPrimary,
          primaryContainer: AppColors.darkPrimaryContainer,
          onPrimaryContainer: AppColors.darkOnPrimaryContainer,
          secondary: AppColors.darkPrimary,
          onSecondary: AppColors.darkOnPrimary,
          tertiary: AppColors.darkSuccess,
          onTertiary: AppColors.darkOnPrimary,
          error: AppColors.darkError,
          onError: AppColors.darkOnError,
          errorContainer: AppColors.darkErrorContainer,
          onErrorContainer: AppColors.darkOnErrorContainer,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkText,
          surfaceDim: AppColors.darkBackground,
          surfaceBright: AppColors.darkSurfaceSecondary,
          surfaceContainerLowest: AppColors.darkBackground,
          surfaceContainerLow: AppColors.darkBackground,
          surfaceContainer: AppColors.darkSurface,
          surfaceContainerHigh: AppColors.darkSurfaceSecondary,
          surfaceContainerHighest: AppColors.darkSurfaceSecondary,
          onSurfaceVariant: AppColors.darkSecondaryText,
          outline: AppColors.darkBorder,
          outlineVariant: AppColors.darkBorderStrong,
          surfaceTint: AppColors.transparent,
        );

    return ThemeFactory.create(
      colorScheme: colorScheme,
      background: AppColors.darkBackground,
      textTheme: AppTypography.dark(locale),
      importantBackground: AppColors.darkImportantBackground,
      importantForeground: AppColors.darkImportantForeground,
    );
  }
}
