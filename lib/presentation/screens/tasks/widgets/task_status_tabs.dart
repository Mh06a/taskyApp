import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';
import 'package:tasky/presentation/formatters/tasks_tab_label.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_filter_pill.dart';

/// The status pills: one row, or two rows when a large system font would cut
/// their labels.
class TaskStatusTabs extends StatelessWidget {
  const TaskStatusTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const double _maxSingleRowTextScale = 1.2;

  final TasksTab selected;
  final ValueChanged<TasksTab> onChanged;

  @override
  Widget build(BuildContext context) {
    const tabs = TasksTab.values;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final perRow = textScale > _maxSingleRowTextScale ? 2 : tabs.length;

    return Column(
      children: [
        for (var start = 0; start < tabs.length; start += perRow) ...[
          if (start > 0) SizedBox(height: AppSizes.s8),
          Row(
            children: [
              for (final tab in tabs.skip(start).take(perRow)) ...[
                if (tab != tabs[start]) SizedBox(width: AppSizes.s8),
                Expanded(
                  child: TasksFilterPill(
                    label: tab.label(AppLocalizations.of(context)!),
                    selected: selected == tab,
                    onTap: () => onChanged(tab),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
