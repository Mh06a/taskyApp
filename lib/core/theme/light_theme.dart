import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_typography.dart';
import 'package:tasky/core/theme/theme_factory.dart';

abstract final class LightTheme {
  static ThemeData build(Locale locale) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.lightPrimary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.lightPrimary,
          onPrimary: AppColors.lightOnPrimary,
          primaryContainer: AppColors.lightPrimaryContainer,
          onPrimaryContainer: AppColors.lightOnPrimaryContainer,
          secondary: AppColors.lightPrimary,
          onSecondary: AppColors.lightOnPrimary,
          tertiary: AppColors.lightSuccess,
          onTertiary: AppColors.lightOnPrimary,
          error: AppColors.lightError,
          onError: AppColors.lightOnError,
          errorContainer: AppColors.lightErrorContainer,
          onErrorContainer: AppColors.lightOnErrorContainer,
          surface: AppColors.lightSurface,
          onSurface: AppColors.lightText,
          surfaceDim: AppColors.lightBackground,
          surfaceBright: AppColors.lightSurface,
          surfaceContainerLowest: AppColors.lightSurface,
          surfaceContainerLow: AppColors.lightSurface,
          surfaceContainer: AppColors.lightBackground,
          surfaceContainerHigh: AppColors.lightSurfaceSecondary,
          surfaceContainerHighest: AppColors.lightSurfaceSecondary,
          onSurfaceVariant: AppColors.lightSecondaryText,
          outline: AppColors.lightBorder,
          outlineVariant: AppColors.lightBorderStrong,
          surfaceTint: AppColors.transparent,
        );

    return ThemeFactory.create(
      colorScheme: colorScheme,
      background: AppColors.lightBackground,
      textTheme: AppTypography.light(locale),
      importantBackground: AppColors.lightImportantBackground,
      importantForeground: AppColors.lightImportantForeground,
    );
  }
}
