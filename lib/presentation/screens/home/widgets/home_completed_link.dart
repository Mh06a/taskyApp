import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';

/// Card-style row on Home that opens the list of completed tasks.
class HomeCompletedLink extends StatelessWidget {
  const HomeCompletedLink({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: NavRow(
        leading: const Icon(Icons.check_circle_outline_rounded),
        title: AppLocalizations.of(context)!.completedTasks,
        onTap: onTap,
      ),
    );
  }
}
