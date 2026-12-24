import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/presentation/controllers/task_form_controller.dart';
import 'package:tasky/presentation/formatters/recurrence_formatter.dart';
import 'package:tasky/presentation/formatters/task_date_formatter.dart';
import 'package:tasky/presentation/screens/tasks/widgets/schedule_row.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';

/// The schedule card of the task form: due date, time and repeat.
class TaskScheduleCard extends StatelessWidget {
  const TaskScheduleCard({
    super.key,
    required this.controller,
    required this.onPickDate,
    required this.onPickTime,
    required this.onPickRepeat,
  });

  final TaskFormController controller;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final VoidCallback onPickRepeat;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final dueDate = controller.dueDate;
    final rule = controller.recurrenceRule;
    final hasDate = dueDate != null;

    return GroupedCard(
      children: [
        ScheduleRow(
          icon: const AppSvgIcon(assetPath: AppAssets.dateIcon),
          title: AppLocalizations.of(context)!.dueDate,
          placeholder: AppLocalizations.of(context)!.noDueDate,
          value: hasDate
              ? TaskDateFormatter.formatFullDate(dueDate, locale: locale)
              : null,
          onTap: onPickDate,
          onClear: controller.removeDate,
        ),
        ScheduleRow(
          icon: const AppSvgIcon(assetPath: AppAssets.clockIcon),
          title: AppLocalizations.of(context)!.time,
          placeholder: hasDate
              ? AppLocalizations.of(context)!.noTime
              : AppLocalizations.of(context)!.pickDueDateFirst,
          value: controller.hasDueTime
              ? TaskDateFormatter.formatDueTime(dueDate!, locale: locale)
              : null,
          onTap: hasDate ? onPickTime : null,
          onClear: controller.removeTime,
        ),
        ScheduleRow(
          icon: const Icon(Icons.repeat_rounded),
          title: AppLocalizations.of(context)!.repeat,
          placeholder: hasDate
              ? AppLocalizations.of(context)!.doesNotRepeat
              : AppLocalizations.of(context)!.pickDueDateFirst,
          value: hasDate && rule != null
              ? RecurrenceFormatter.summary(
                  rule,
                  dueDate: dueDate,
                  l10n: AppLocalizations.of(context)!,
                  locale: locale,
                )
              : null,
          onTap: hasDate ? onPickRepeat : null,
          onClear: () => controller.setRecurrenceRule(null),
        ),
      ],
    );
  }
}
