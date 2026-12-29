import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class AddTaskFab extends StatelessWidget {
  const AddTaskFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FloatingActionButton.extended(
      onPressed: onPressed,
      backgroundColor: theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
      elevation: AppSizes.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.r28),
      ),
      icon: Icon(Icons.add_rounded, size: AppSizes.icon20),
      label: Text(
        AppLocalizations.of(context)!.addTask,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
