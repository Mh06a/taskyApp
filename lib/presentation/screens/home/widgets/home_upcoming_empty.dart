import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';

class HomeUpcomingEmpty extends StatelessWidget {
  const HomeUpcomingEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      AppLocalizations.of(context)!.nothingScheduled,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
