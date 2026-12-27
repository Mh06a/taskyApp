import 'package:flutter/material.dart';
import 'package:tasky/core/theme/dark_theme.dart';
import 'package:tasky/core/theme/light_theme.dart';

abstract final class AppTheme {
  static final Map<(Brightness, String), ThemeData> _cache = {};

  static ThemeData of(Brightness brightness, Locale locale) {
    return _cache.putIfAbsent(
      (brightness, locale.languageCode),
      () => brightness == Brightness.dark
          ? DarkTheme.build(locale)
          : LightTheme.build(locale),
    );
  }
}
