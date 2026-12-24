import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/tasky_theme_extension.dart';
import 'package:tasky/presentation/screens/notifications/models/notifications_state.dart';

/// Headline card describing whether task reminders are on.
class NotificationsStatusCard extends StatelessWidget {
  const NotificationsStatusCard({super.key, required this.state});

  final NotificationsState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDisabled = state == NotificationsState.disabled;
    final warning =
        theme.extension<TaskyThemeExtension>()?.importantForeground ??
        colorScheme.error;
    final accent = isDisabled ? warning : colorScheme.primary;

    final (title, message) = switch (state) {
      NotificationsState.notRequested => (
        AppLocalizations.of(context)!.getReminded,
        AppLocalizations.of(context)!.reminderPermissionDescription,
      ),
      NotificationsState.allowed => (
        AppLocalizations.of(context)!.taskRemindersOn,
        AppLocalizations.of(context)!.taskRemindersOnDescription,
      ),
      NotificationsState.disabled => (
        AppLocalizations.of(context)!.taskRemindersOff,
        AppLocalizations.of(context)!.taskRemindersOffDescription,
      ),
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: AppColors.alphaLight),
        borderRadius: BorderRadius.circular(AppSizes.r16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.notifications_none_rounded, color: accent),
          SizedBox(height: AppSizes.s12),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.s8),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: AppSizes.lineHeightNormal,
            ),
          ),
        ],
      ),
    );
  }
}
