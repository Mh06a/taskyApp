import 'package:flutter/material.dart';
import 'package:tasky/core/extensions/context_extensions.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/tasky_theme_extension.dart';
import 'package:tasky/presentation/screens/notifications/models/notifications_state.dart';

/// "REMINDERS" caption with a small status chip on the right.
class NotificationsPermissionHeader extends StatelessWidget {
  const NotificationsPermissionHeader({super.key, required this.state});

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

    final label = switch (state) {
      NotificationsState.notRequested => AppLocalizations.of(
        context,
      )!.notRequested,
      NotificationsState.allowed => AppLocalizations.of(context)!.allowed,
      NotificationsState.disabled => AppLocalizations.of(context)!.off,
    };

    return Row(
      children: [
        Expanded(
          child: Text(
            AppLocalizations.of(context)!.reminders,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              letterSpacing: context.tracking(1),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.s12,
            vertical: AppSizes.s4,
          ),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: AppColors.alphaLight),
            borderRadius: BorderRadius.circular(AppSizes.r20),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
