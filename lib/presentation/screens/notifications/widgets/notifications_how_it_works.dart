import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// Short checklist explaining when reminders are sent or removed.
class NotificationsHowItWorks extends StatelessWidget {
  const NotificationsHowItWorks({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = [
      AppLocalizations.of(context)!.reminderMoves,
      AppLocalizations.of(context)!.reminderCancelled,
      AppLocalizations.of(context)!.reminderNeedsDate,
      AppLocalizations.of(context)!.androidAlarmDelay,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.howRemindersWork,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: AppSizes.s12),
        for (final point in points)
          Padding(
            padding: EdgeInsets.only(bottom: AppSizes.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_rounded,
                  size: AppSizes.icon20,
                  color: theme.colorScheme.primary,
                ),
                SizedBox(width: AppSizes.s8),
                Expanded(child: Text(point, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}
