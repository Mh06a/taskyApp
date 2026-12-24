import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';
import 'package:tasky/presentation/formatters/tasks_tab_label.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_filter_pill.dart';

class TaskStatusTabs extends StatelessWidget {
  const TaskStatusTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TasksTab selected;
  final ValueChanged<TasksTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final tab in TasksTab.values) ...[
          Expanded(
            child: TasksFilterPill(
              label: tab.label(AppLocalizations.of(context)!),
              selected: selected == tab,
              onTap: () => onChanged(tab),
            ),
          ),
          if (tab != TasksTab.values.last) SizedBox(width: AppSizes.s8),
        ],
      ],
    );
  }
}
