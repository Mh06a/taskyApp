import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/enums/due_group.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/formatters/due_group_label.dart';
import 'package:tasky/presentation/screens/tasks/widgets/task_group_section.dart';

/// The scrolling list of the Tasks screen: open groups first, then completed.
class TasksListView extends StatelessWidget {
  const TasksListView({
    super.key,
    required this.groups,
    required this.completed,
    required this.now,
    required this.isBusy,
    required this.onTap,
    required this.onToggle,
  });

  final Map<DueGroup, List<TaskInstance>> groups;
  final List<TaskInstance> completed;
  final DateTime now;
  final bool Function(TaskInstance instance) isBusy;
  final ValueChanged<TaskInstance> onTap;
  final ValueChanged<TaskInstance> onToggle;

  @override
  Widget build(BuildContext context) {
    final sections = <(String, List<TaskInstance>)>[
      for (final group in DueGroupLabel.order)
        if (groups[group]?.isNotEmpty ?? false)
          (
            DueGroupLabel.of(group, AppLocalizations.of(context)!),
            groups[group]!,
          ),
      if (completed.isNotEmpty)
        (AppLocalizations.of(context)!.completed, completed),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSizes.screenHorizontalPadding,
        AppSizes.s8,
        AppSizes.screenHorizontalPadding,
        AppSizes.bottomContentPadding,
      ),
      children: [
        for (final (title, items) in sections)
          TaskGroupSection(
            title: title,
            instances: items,
            now: now,
            isBusy: isBusy,
            onTap: onTap,
            onToggle: onToggle,
          ),
      ],
    );
  }
}
