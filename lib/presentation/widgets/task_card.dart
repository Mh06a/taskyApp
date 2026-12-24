import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/formatters/task_meta_formatter.dart';
import 'package:tasky/presentation/widgets/important_indicator.dart';
import 'package:tasky/presentation/widgets/task_toggle_action.dart';

/// One row of a task list. Represents a single instance: a one-off task, or
/// one occurrence of a recurring task.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.instance,
    required this.now,
    required this.onTap,
    required this.onToggle,
    this.isBusy = false,
  });

  final TaskInstance instance;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final task = instance.task;
    final isDone = instance.isDone;
    final isOverdue = instance.isOverdue(now);
    final locale = Localizations.localeOf(context).languageCode;

    return Card(
      margin: EdgeInsets.only(bottom: AppSizes.s8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r20),
        child: Padding(
          padding: EdgeInsets.all(AppSizes.s12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TaskToggleAction(
                isDone: isDone,
                onChanged: isBusy ? null : (_) => onToggle(),
              ),
              SizedBox(width: AppSizes.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: AppSizes.s4),
                    Text(
                      TaskMetaFormatter.format(
                        instance,
                        locale: locale,
                        now: now,
                        l10n: AppLocalizations.of(context)!,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isOverdue
                            ? colorScheme.error
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (task.isImportant) ...[
                SizedBox(width: AppSizes.s8),
                ImportantIndicator(isImportant: true, showLabel: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
