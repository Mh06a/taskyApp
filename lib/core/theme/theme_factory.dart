import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/tasky_theme_extension.dart';

abstract final class ThemeFactory {
  static ThemeData create({
    required ColorScheme colorScheme,
    required Color background,
    required TextTheme textTheme,
    required Color importantBackground,
    required Color importantForeground,
  }) {
    final primary = colorScheme.primary;
    final onPrimary = colorScheme.onPrimary;
    final surface = colorScheme.surface;
    final surfaceSecondary = colorScheme.surfaceContainerHighest;
    final text = colorScheme.onSurface;
    final secondaryText = colorScheme.onSurfaceVariant;
    final border = colorScheme.outline;
    final borderStrong = colorScheme.outlineVariant;

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      splashFactory: NoSplash.splashFactory,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      dividerColor: border,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: text, size: AppSizes.icon24),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        surfaceTintColor: AppColors.transparent,
        elevation: AppSizes.zero,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: text, size: AppSizes.icon24),
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: AppColors.transparent,
        elevation: AppSizes.zero,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.r20),
          side: BorderSide(color: border, width: AppSizes.stroke1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: secondaryText),
        labelStyle: textTheme.bodyMedium,
        errorStyle: textTheme.bodySmall?.copyWith(color: colorScheme.error),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.s16,
          vertical: AppSizes.s16,
        ),
        constraints: BoxConstraints(minHeight: AppSizes.inputHeight),
        border: _inputBorder(border),
        enabledBorder: _inputBorder(border),
        focusedBorder: _inputBorder(primary, width: AppSizes.stroke1_5),
        errorBorder: _inputBorder(colorScheme.error),
        focusedErrorBorder: _inputBorder(
          colorScheme.error,
          width: AppSizes.stroke1_5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: Size(double.infinity, AppSizes.buttonHeight),
          padding: EdgeInsets.symmetric(horizontal: AppSizes.s20),
          elevation: AppSizes.zero,
          textStyle: textTheme.labelLarge?.copyWith(color: onPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.r14),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: Size(double.infinity, AppSizes.buttonHeight),
          padding: EdgeInsets.symmetric(horizontal: AppSizes.s20),
          textStyle: textTheme.labelLarge?.copyWith(color: onPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.r14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          minimumSize: Size(double.infinity, AppSizes.buttonHeight),
          side: BorderSide(color: borderStrong, width: AppSizes.stroke1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.r14),
          ),
          textStyle: textTheme.labelLarge?.copyWith(color: text),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: textTheme.labelLarge?.copyWith(color: primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.r12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceSecondary,
        selectedColor: colorScheme.primaryContainer,
        disabledColor: surfaceSecondary,
        checkmarkColor: colorScheme.onPrimaryContainer,
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium,
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.s8,
          vertical: AppSizes.s4,
        ),
        side: BorderSide(color: border, width: AppSizes.stroke1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.r12),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: secondaryText,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: AppSizes.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: colorScheme.primaryContainer,
        surfaceTintColor: AppColors.transparent,
        height: AppSizes.bottomNavigationHeight,
        elevation: AppSizes.zero,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? primary : secondaryText,
            fontWeight: selected ? FontWeight.w600 : null,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primary : secondaryText,
            size: AppSizes.icon24,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: AppColors.transparent,
        elevation: AppSizes.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.r28),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: AppColors.transparent,
        modalBackgroundColor: surface,
        elevation: AppSizes.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.r28),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: AppSizes.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.r16),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: surfaceSecondary,
        circularTrackColor: surfaceSecondary,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? primary
              : AppColors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(onPrimary),
        side: BorderSide(color: borderStrong, width: AppSizes.stroke1_5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.r4),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? onPrimary
              : secondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? primary
              : surfaceSecondary;
        }),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: AppSizes.stroke1,
        space: AppSizes.s16,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(
          secondaryText.withValues(alpha: AppColors.alphaBorder),
        ),
        radius: Radius.circular(AppSizes.r8),
      ),
      extensions: [
        TaskyThemeExtension(
          surfaceSecondary: surfaceSecondary,
          importantBackground: importantBackground,
          importantForeground: importantForeground,
        ),
      ],
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double? width}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.r14),
        borderSide: BorderSide(color: color, width: width ?? AppSizes.stroke1),
      );
}
