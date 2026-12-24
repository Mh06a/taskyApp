import 'package:flutter/material.dart';

class TaskyThemeExtension extends ThemeExtension<TaskyThemeExtension> {
  const TaskyThemeExtension({
    required this.surfaceSecondary,
    required this.importantBackground,
    required this.importantForeground,
  });

  final Color surfaceSecondary;
  final Color importantBackground;
  final Color importantForeground;

  @override
  TaskyThemeExtension copyWith({
    Color? surfaceSecondary,
    Color? importantBackground,
    Color? importantForeground,
  }) {
    return TaskyThemeExtension(
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      importantBackground: importantBackground ?? this.importantBackground,
      importantForeground: importantForeground ?? this.importantForeground,
    );
  }

  @override
  TaskyThemeExtension lerp(covariant TaskyThemeExtension? other, double t) {
    if (other == null) return this;

    return TaskyThemeExtension(
      surfaceSecondary:
          Color.lerp(surfaceSecondary, other.surfaceSecondary, t) ??
          surfaceSecondary,
      importantBackground:
          Color.lerp(importantBackground, other.importantBackground, t) ??
          importantBackground,
      importantForeground:
          Color.lerp(importantForeground, other.importantForeground, t) ??
          importantForeground,
    );
  }
}
