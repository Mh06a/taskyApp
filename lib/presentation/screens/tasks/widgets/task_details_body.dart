import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/formatters/recurrence_formatter.dart';
import 'package:tasky/presentation/formatters/task_date_formatter.dart';
import 'package:tasky/presentation/screens/tasks/widgets/task_status_badge.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';
import 'package:tasky/presentation/widgets/important_indicator.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';

/// Read-only content of the task details screen.
class TaskDetailsBody extends StatelessWidget {
  const TaskDetailsBody({super.key, required this.instance, required this.now});

  final TaskInstance instance;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final task = instance.task;
    final date = instance.date;
    final rule = task.recurrenceRule;
    final isDone = instance.isDone;

    return ListView(
      padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
      children: [
        Row(
          children: [
            TaskStatusBadge(
              label: isDone
                  ? AppLocalizations.of(context)!.done
                  : AppLocalizations.of(context)!.toDo,
              isDone: isDone,
            ),
            if (task.isImportant) ...[
              SizedBox(width: AppSizes.s8),
              const ImportantIndicator(isImportant: true),
            ],
          ],
        ),
        SizedBox(height: AppSizes.s16),
        Text(
          task.title,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            decoration: isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        SizedBox(height: AppSizes.s24),
        Text(
          AppLocalizations.of(context)!.description,
          style: theme.textTheme.titleSmall,
        ),
        SizedBox(height: AppSizes.s4),
        Text(
          task.description.isEmpty
              ? AppLocalizations.of(context)!.noDescription
              : task.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: AppSizes.lineHeightNormal,
          ),
        ),
        SizedBox(height: AppSizes.s24),
        GroupedCard(
          children: [
            NavRow(
              leading: const AppSvgIcon(assetPath: AppAssets.dateIcon),
              title: AppLocalizations.of(context)!.dueDate,
              subtitle: date == null
                  ? AppLocalizations.of(context)!.noDueDate
                  : TaskDateFormatter.formatDueDate(
                      date,
                      locale: locale,
                      now: now,
                      l10n: AppLocalizations.of(context)!,
                    ),
            ),
            if (date != null && task.hasDueTime)
              NavRow(
                leading: const AppSvgIcon(assetPath: AppAssets.clockIcon),
                title: AppLocalizations.of(context)!.time,
                subtitle: TaskDateFormatter.formatDueTime(date, locale: locale),
              ),
            if (rule != null && date != null)
              NavRow(
                leading: const Icon(Icons.repeat_rounded),
                title: AppLocalizations.of(context)!.repeat,
                subtitle: RecurrenceFormatter.summary(
                  rule,
                  dueDate: task.dueDate ?? date,
                  l10n: AppLocalizations.of(context)!,
                  locale: locale,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
