import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/empty_state.dart';

/// Shown when the Tasks list has nothing to display: either the user has no
/// tasks yet, or the search and filters match none of them.
class TasksEmptyView extends StatelessWidget {
  const TasksEmptyView({
    super.key,
    required this.hasActiveFilters,
    required this.onClear,
  });

  final bool hasActiveFilters;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSizes.screenHorizontalPadding,
        AppSizes.s8,
        AppSizes.screenHorizontalPadding,
        AppSizes.bottomContentPadding,
      ),
      children: [
        if (hasActiveFilters) ...[
          EmptyState(
            title: AppLocalizations.of(context)!.noMatchingTasks,
            description: AppLocalizations.of(context)!.noTasksFilterHint,
          ),
          SizedBox(height: AppSizes.s12),
          AppOutlinedButton(
            text: AppLocalizations.of(context)!.clearSearch,
            onPressed: onClear,
          ),
        ] else
          EmptyState(
            title: AppLocalizations.of(context)!.noTasks,
            description: AppLocalizations.of(context)!.tasksFirstOneHint,
          ),
      ],
    );
  }
}
