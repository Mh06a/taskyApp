import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';

enum AppSnackBarType { success, error, info }

/// The one way the app shows a short message at the bottom of the screen.
abstract final class AppSnackBar {
  /// Takes the messenger rather than a context, so a screen can still report
  /// the result of an action after it has been closed.
  static void show(
    ScaffoldMessengerState messenger, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.transparent,
          elevation: AppSizes.zero,
          padding: EdgeInsets.zero,
          duration: Duration(seconds: onAction == null ? 3 : 5),
          content: _SnackBarCard(
            message: message,
            type: type,
            actionLabel: actionLabel,
            onAction: onAction == null
                ? null
                : () {
                    messenger.hideCurrentSnackBar();
                    onAction();
                  },
          ),
        ),
      );
  }
}

class _SnackBarCard extends StatelessWidget {
  const _SnackBarCard({
    required this.message,
    required this.type,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final AppSnackBarType type;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (icon, accent) = switch (type) {
      AppSnackBarType.success => (
        Icons.check_circle_rounded,
        colorScheme.primary,
      ),
      AppSnackBarType.error => (Icons.error_rounded, colorScheme.error),
      AppSnackBarType.info => (Icons.info_rounded, colorScheme.primary),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.w16,
        vertical: AppSizes.s12,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: accent, width: AppSizes.stroke1_5),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: AppColors.alphaMedium),
            blurRadius: AppSizes.r16,
            offset: Offset(0, AppSizes.s4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: AppSizes.icon22),
          SizedBox(width: AppSizes.w12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(width: AppSizes.w8),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
