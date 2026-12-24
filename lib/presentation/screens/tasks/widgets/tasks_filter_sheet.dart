import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/enums/task_sort.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';
import 'package:tasky/presentation/formatters/tasks_tab_label.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_filter_pill.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/radio_option_tile.dart';
import 'package:tasky/presentation/widgets/section_label.dart';
import 'package:tasky/presentation/widgets/sheet_header.dart';

/// Bottom sheet to choose the sort order and which tasks to show.
/// The choices are applied only when Apply Filters is pressed.
class TasksFilterSheet extends StatefulWidget {
  const TasksFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    final controller = context.read<TasksController>();

    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider<TasksController>.value(
        value: controller,
        child: const TasksFilterSheet(),
      ),
    );
  }

  @override
  State<TasksFilterSheet> createState() => _TasksFilterSheetState();
}

class _TasksFilterSheetState extends State<TasksFilterSheet> {
  late TaskSort _sort;
  late TasksTab _tab;

  @override
  void initState() {
    super.initState();
    final controller = context.read<TasksController>();
    // "Important first" is not offered by the design; fall back to due date.
    _sort = controller.query.sort == TaskSort.newest
        ? TaskSort.newest
        : TaskSort.dueDate;
    _tab = controller.tab;
  }

  void _apply() {
    context.read<TasksController>().applyFilters(sort: _sort, tab: _tab);
    Navigator.of(context).pop();
  }

  void _reset() {
    context.read<TasksController>().resetFilters();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final sortOptions = <(TaskSort, String)>[
      (TaskSort.dueDate, AppLocalizations.of(context)!.dueDate),
      (TaskSort.newest, AppLocalizations.of(context)!.newestFirst),
    ];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSizes.screenHorizontalPadding,
          AppSizes.s4,
          AppSizes.screenHorizontalPadding,
          AppSizes.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(title: AppLocalizations.of(context)!.sortAndFilter),
            SizedBox(height: AppSizes.s12),
            SectionLabel(AppLocalizations.of(context)!.sortBy),
            for (final (sort, label) in sortOptions)
              RadioOptionTile(
                title: label,
                selected: _sort == sort,
                onTap: () => setState(() => _sort = sort),
              ),
            SizedBox(height: AppSizes.s12),
            SectionLabel(AppLocalizations.of(context)!.show),
            Row(
              children: [
                for (final tab in TasksTab.values) ...[
                  Expanded(
                    child: TasksFilterPill(
                      label: tab.label(AppLocalizations.of(context)!),
                      selected: _tab == tab,
                      onTap: () => setState(() => _tab = tab),
                    ),
                  ),
                  if (tab != TasksTab.values.last) SizedBox(width: AppSizes.s8),
                ],
              ],
            ),
            SizedBox(height: AppSizes.s20),
            AppButton(
              text: AppLocalizations.of(context)!.applyFilters,
              onPressed: _apply,
            ),
            SizedBox(height: AppSizes.s8),
            AppOutlinedButton(
              text: AppLocalizations.of(context)!.resetFilters,
              onPressed: _reset,
            ),
          ],
        ),
      ),
    );
  }
}
