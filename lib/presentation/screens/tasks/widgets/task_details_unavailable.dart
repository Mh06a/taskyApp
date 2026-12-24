import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// Shown while a task is loading or after it has been removed.
class TaskDetailsUnavailable extends StatelessWidget {
  const TaskDetailsUnavailable({super.key, required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        child: isLoading
            ? const CircularProgressIndicator()
            : Text(
                AppLocalizations.of(context)!.taskNotAvailable,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}
